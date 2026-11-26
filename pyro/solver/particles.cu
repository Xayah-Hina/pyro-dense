/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#include "particles.cuh"
#include "scene_device.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cuda/algorithm>
#include <cuda/launch>
namespace pyro {
    static __device__ __forceinline__ float particle_mod(float a, float b) { return a - b * floorf(a / b); }
    static __device__ __forceinline__ float3 particle_normalize(float3 a) { return a * rsqrtf(__fmaf_rn(a.z, a.z, __fmaf_rn(a.y, a.y, __fmul_rn(a.x, a.x)))); }

    // ============================================================================
    // Particle Random Sampling
    // Use particle-index hashes for independent samples and interpolate group hashes for coherent emission.
    // ============================================================================
    static __device__ __forceinline__ float3 particle_hash(unsigned int q) {
        // ============================================================================
        // Hash One Index into Three Channels
        // Mix the index with three multipliers and XOR their low 32 bits.
        // Remix the combined value and scale each unsigned channel to [0, 1].
        // ============================================================================
        uint3 n        = make_uint3(q * 1597334673u, q * 3812015801u, q * 2798796415u);
        unsigned int v = n.x ^ n.y ^ n.z;
        return make_float3(float(v * 1597334673u), float(v * 3812015801u), float(v * 2798796415u)) * (1.f / float(0xffffffffu));
    }
    static __device__ __forceinline__ float3 particle_noise_hash(float3 p) {
        // ============================================================================
        // Hash One Lattice Point
        // Each channel uses fract(sin(dot(p, seed)) * 43758.5453123).
        // ============================================================================
        p = make_float3(dot(p, make_float3(127.1f, 311.7f, 74.7f)), dot(p, make_float3(269.5f, 183.3f, 246.1f)), dot(p, make_float3(113.5f, 271.9f, 124.6f)));
        return fract(sin(p) * 43758.5453123f);
    }
    static __device__ __forceinline__ float3 particle_noise(float3 x) {
        // ============================================================================
        // Interpolate Lattice Noise
        // p = floor(x), f = fract(x)^2 * (3 - 2 * fract(x)) componentwise.
        // Remap the hashes to [-1, 1], then blend along X, Y, and Z.
        // The positive-Z blends both start at h011. Their other endpoints are h101 and h111.
        // ============================================================================
        float3 p = floor(x), f = fract(x);
        f           = f * f * (3.f - 2.f * f);
        float4 h000 = to_float4(particle_noise_hash(p), 0.f);
        float4 h100 = to_float4(particle_noise_hash(p + make_float3(1, 0, 0)), 0.f);
        float4 h010 = to_float4(particle_noise_hash(p + make_float3(0, 1, 0)), 0.f);
        float4 h110 = to_float4(particle_noise_hash(p + make_float3(1, 1, 0)), 0.f);
        float4 h011 = to_float4(particle_noise_hash(p + make_float3(0, 1, 1)), 0.f);
        float4 h101 = to_float4(particle_noise_hash(p + make_float3(1, 0, 1)), 0.f);
        float4 h111 = to_float4(particle_noise_hash(p + make_float3(1, 1, 1)), 0.f);
        float4 result{};
#pragma unroll
        for (int i = 0; i < 3; ++i) {
            float a              = __fmaf_rn(component(h000, i), 2.f, -1.f);
            float b              = __fmaf_rn(component(h010, i), 2.f, -1.f);
            float c              = __fmaf_rn(component(h011, i), 2.f, -1.f);
            float x0             = __fadd_rn(a, __fmaf_rn(f.x, __fmaf_rn(component(h100, i), 2.f, -a), -f.x));
            float x1             = __fadd_rn(b, __fmaf_rn(f.x, __fmaf_rn(component(h110, i), 2.f, -b), -f.x));
            float x2             = __fadd_rn(c, __fmaf_rn(f.x, __fmaf_rn(component(h101, i), 2.f, -c), -f.x));
            float x3             = __fadd_rn(c, __fmaf_rn(f.x, __fmaf_rn(component(h111, i), 2.f, -c), -f.x));
            float y0             = __fmaf_rn(f.y, __fsub_rn(x1, x0), x0);
            float y1             = __fmaf_rn(f.y, __fsub_rn(x3, x2), x2);
            component(result, i) = __fmaf_rn(f.z, __fsub_rn(y1, y0), y0);
        }
        return to_float3(result);
    }
    static __device__ __forceinline__ float3 catmull_rom_spline(float x, float3 v0, float3 v1, float3 v2, float3 v3) {
        // ============================================================================
        // Evaluate the Catmull-Rom Segment
        // Interpolate from v1 to v2, with endpoint tangents (v2 - v0) / 2 and (v3 - v1) / 2.
        // Evaluate the cubic in Horner form: ((c4 * x + c3) * x + c2) * x + c1.
        // ============================================================================
        float3 c1, c2, c3, c4;
        c1 = (1.0f) * v1;
        c2 = (-0.5f) * v0 + (0.5f) * v2;
        c3 = (1.0f) * v0 + (-2.5f) * v1 + (2.0f) * v2 + (-0.5f) * v3;
        c4 = (-0.5f) * v0 + (1.5f) * v1 + (-1.5f) * v2 + (0.5f) * v3;
        return (((c4 * x + c3) * x + c2) * x + c1);
    }
    static __device__ __forceinline__ float3 continuous_hash(unsigned int n, int group) {
        // ============================================================================
        // Interpolate Across Emission Groups
        // Use four consecutive group hashes as control points.
        // The sample parameter is (n % group) / group.
        // ============================================================================
        unsigned int base = n / group;
        float sub_pos     = float(n % group) / float(group);
        float3 spawn_posa = particle_hash(base);
        float3 spawn_posb = particle_hash(base + 1);
        float3 spawn_posc = particle_hash(base + 2);
        float3 spawn_posd = particle_hash(base + 3);
        return catmull_rom_spline(sub_pos, spawn_posa, spawn_posb, spawn_posc, spawn_posd);
    }
    static __device__ __forceinline__ float3 clump_hash(const ParticleSpawnParameters& params, unsigned int n, int group, unsigned int& clump_id) {
        // ============================================================================
        // Sample Around a Shared Clump Center
        // Hash n / group for the center and n for the direction.
        // Pull the center toward 0.5, then offset by clumped_size / 2.
        // ============================================================================
        unsigned int base    = n / group;
        clump_id             = base;
        float3 spawn_pos     = particle_hash(base);
        float3 spawn_pos_sec = particle_normalize(particle_hash(n) - to_float3(0.5f));
        spawn_pos            = mix(spawn_pos, to_float3(0.5f), params.config.clumped_size);
        return spawn_pos + spawn_pos_sec * params.config.clumped_size * 0.5f;
    }

    // ============================================================================
    // Spawn Geometry and Volume Sampling
    // For the rejection paths, map a unit-cube sample to a shape-specific region and accept signed distance <= 0.
    // ============================================================================
    static __device__ __forceinline__ float signed_distance_rounded_box(const ParticleSpawnParameters& params, float3 pos) {
        // ============================================================================
        // Compute Rounded-Box Distance
        // d = abs(pos) - adjusted_half_size.
        // Add the outside norm and the inside face distance, then subtract twice the bevel.
        // ============================================================================
        float3 b = params.config.emission_box_size - to_float3(params.config.emission_box_bevel * (1.4142135623731f));
        float3 d = abs(pos) - b;
        return length(max(d, 0.0f)) + min(max(d.x, max(d.y, d.z)), 0.0f) - 2 * params.config.emission_box_bevel;
    }
    static __device__ __forceinline__ float signed_distance_capsule_particles(const ParticleSpawnParameters& params, float3 pos, float offset_z = 0.f) {
        // ============================================================================
        // Measure Distance to a Capsule Segment
        // h = clamp(dot(pa, ba) / dot(ba, ba), 0, 1).
        // The distance is |pa - h * ba| - r. offset_z shifts the query for surface gradients.
        // ============================================================================
        float3 a  = make_float3(0, 0, -0.5f * params.config.emission_box_size.x);
        float3 b  = make_float3(0, 0, 0.5f * params.config.emission_box_size.x);
        float r   = params.config.emission_box_size.y;
        float3 pa = make_float3(pos.x, pos.y, __fadd_rn(__fadd_rn(pos.z, __fmul_rn(.5f, params.config.emission_box_size.x)), offset_z)), ba = b - a;
        float h      = clamp(dot(pa, ba) / dot(ba, ba), 0.0f, 1.0f);
        float3 delta = pa - ba * h;
        return length(delta) - r;
    }
    static __device__ __forceinline__ float signed_distance_rounded_cylinder(const ParticleSpawnParameters& params, float3 pos) {
        // ============================================================================
        // Compute Rounded-Cylinder Distance
        // Reduce to radial distance and height. Evaluate a box distance in that plane and subtract the bevel.
        // ============================================================================
        float2 d = abs(make_float2(length(swizzle<0, 1>(pos)), pos.z)) - (swizzle<0, 1>(params.config.emission_box_size) - params.config.emission_box_size.z);
        return min(max(d.x, d.y), 0.0f) + length(max(d, 0.0f)) - params.config.emission_box_size.z;
    }
    static __device__ __forceinline__ float signed_distance_cone(const ParticleSpawnParameters& params, float3 pos) {
        // ============================================================================
        // Compare Cone Cap and Flank Distances
        // Work in the (radial distance, Z) cross-section.
        // ca points from the nearest cap point. cb points from the nearest point on the sloping segment.
        // Take the shorter norm, with a negative sign inside both the flank and cap bounds.
        // ============================================================================
        float r1  = params.config.emission_box_size.x;
        float r2  = params.config.emission_box_size.y;
        float h   = params.config.emission_box_size.z;
        float2 q  = make_float2(length(swizzle<0, 1>(pos)), pos.z);
        float2 k1 = make_float2(r2, h);
        float2 k2 = make_float2(r2 - r1, 2.0f * h);
        float2 ca = make_float2(q.x - min(q.x, (q.y < 0.0f) ? r1 : r2), abs(q.y) - h);
        float2 cb = q - k1 + k2 * clamp(dot(k1 - q, k2) / dot(k2, k2), 0.0f, 1.0f);
        float s   = (cb.x < 0.0f && ca.y < 0.0f) ? -1.0f : 1.0f;
        return s * sqrtf(min(dot(ca, ca), dot(cb, cb)));
    }
    static __device__ __forceinline__ float signed_distance_cone_rounded(const ParticleSpawnParameters& params, float3 pos) {
        // ============================================================================
        // Choose the Rounded-Cone Surface
        // Project the query onto the flank tangent (-b, a).
        // k selects the lower sphere, upper sphere, or the tangent flank between them.
        // ============================================================================
        float r1 = params.config.emission_box_size.x;
        float r2 = params.config.emission_box_size.y;
        float h  = params.config.emission_box_size.z;
        float2 q = make_float2(length(swizzle<0, 1>(pos)), pos.z);
        float b  = (r1 - r2) / h;
        float a  = sqrtf(1.0f - b * b);
        float k  = dot(q, make_float2(-b, a));
        if (k < 0.0f) return length(q) - r1;
        if (k > a * h) return length(q - make_float2(0.0f, h)) - r2;
        return dot(q, make_float2(a, b)) - r1;
    }
    static __device__ __forceinline__ bool get_spawned_pos_rounded_box(const ParticleSpawnParameters& params, float3& spawn_pos, float3 rand3) {
        spawn_pos         = (rand3 - to_float3(0.5f)) * 2.0f;
        float max_dim     = max(params.config.emission_box_size.x, max(params.config.emission_box_size.y, params.config.emission_box_size.z));
        float ratio_bevel = 1.0f - clamp((params.config.emission_box_bevel - max_dim) / (max_dim * 3), 0, 1);
        spawn_pos         = spawn_pos * (params.config.emission_box_size * 2 * ratio_bevel);
        float sd          = signed_distance_rounded_box(params, spawn_pos);
        if (sd <= 0.0f) return true;
        return false;
    }
    static __device__ __forceinline__ bool get_spawned_pos_capsule(const ParticleSpawnParameters& params, float3& spawn_pos, float3 rand3) {
        spawn_pos = (rand3 - to_float3(0.5f)) * 2.0f;
        spawn_pos = spawn_pos * (to_float3(swizzle<0, 0>(params.config.emission_box_size) * 1.5f, (params.config.emission_box_size.x + params.config.emission_box_size.y) * 1.5f));
        float sd  = signed_distance_capsule(spawn_pos, make_float3(0, 0, -0.5f * params.config.emission_box_size.x), make_float3(0, 0, 0.5f * params.config.emission_box_size.x), params.config.emission_box_size.y);
        if (sd <= 0.0f) return true;
        return false;
    }
    static __device__ __forceinline__ bool get_spawned_pos_rounded_cylinder(const ParticleSpawnParameters& params, float3& spawn_pos, float3 rand3) {
        spawn_pos         = (rand3 - to_float3(0.5f)) * 2.0f;
        float max_dim     = max(params.config.emission_box_size.x, params.config.emission_box_size.y);
        float ratio_bevel = 1.0f - clamp((params.config.emission_box_size.z - max_dim) / (max_dim * 2), 0, 1);
        spawn_pos         = spawn_pos * (to_float3(swizzle<0, 0>(params.config.emission_box_size), (params.config.emission_box_size.x + params.config.emission_box_size.y)) * ratio_bevel);
        float sd          = signed_distance_rounded_cylinder(params, spawn_pos);
        if (sd <= 0.0f) return true;
        return false;
    }
    static __device__ __forceinline__ bool get_spawned_pos_cone(const ParticleSpawnParameters& params, float3& spawn_pos, float3 rand3) {
        spawn_pos    = (rand3 - to_float3(0.5f)) * 2.0f;
        float radius = max(params.config.emission_box_size.x, params.config.emission_box_size.y);
        spawn_pos    = spawn_pos * (to_float3(to_float2(radius), (params.config.emission_box_size.z)));
        float sd     = signed_distance_cone(params, spawn_pos);
        if (sd <= 0.0f) return true;
        return false;
    }
    static __device__ __forceinline__ bool get_spawned_pos_cone_rounded(const ParticleSpawnParameters& params, float3& spawn_pos, float3 rand3) {
        spawn_pos     = (rand3 - to_float3(0.5f)) * 2.0f;
        float radius  = max(params.config.emission_box_size.x, params.config.emission_box_size.y);
        float max_dim = max(radius, params.config.emission_box_size.z);
        spawn_pos     = spawn_pos * (to_float3(to_float2(radius), (params.config.emission_box_size.z)) + to_float3(max_dim));
        float sd      = signed_distance_cone_rounded(params, spawn_pos);
        if (sd <= 0.0f) return true;
        return false;
    }

    // ============================================================================
    // Project Samples onto Spawn Surfaces
    // Start at 1.5 * spawn_pos. For five iterations compute the centered distance differences at +/-0.25.
    // Normalize that gradient and apply spawn_pos -= normal * signed_distance.
    // ============================================================================
    static __device__ __forceinline__ void spawn_on_surface_rounded_box(const ParticleSpawnParameters& params, float3& spawn_pos) {
        spawn_pos = spawn_pos * (1.5f);
        for (int i = 0; i < 5; i++) {
            float sd0       = signed_distance_rounded_box(params, spawn_pos);
            const float eps = 0.25f;
            const float2 h  = make_float2(eps, 0.0f);
            float sd_x0     = signed_distance_rounded_box(params, spawn_pos + swizzle<0, 1, 1>(h));
            float sd_x1     = signed_distance_rounded_box(params, spawn_pos - swizzle<0, 1, 1>(h));
            float sd_y0     = signed_distance_rounded_box(params, spawn_pos + swizzle<1, 0, 1>(h));
            float sd_y1     = signed_distance_rounded_box(params, spawn_pos - swizzle<1, 0, 1>(h));
            float sd_z0     = signed_distance_rounded_box(params, spawn_pos + swizzle<1, 1, 0>(h));
            float sd_z1     = signed_distance_rounded_box(params, spawn_pos - swizzle<1, 1, 0>(h));
            float3 normal   = particle_normalize(make_float3(sd_x0 - sd_x1, sd_y0 - sd_y1, sd_z0 - sd_z1));
            spawn_pos -= normal * sd0;
        }
    }
    static __device__ __forceinline__ void spawn_on_surface_capsule(const ParticleSpawnParameters& params, float3& spawn_pos) {
        spawn_pos = spawn_pos * (1.5f);
        for (int i = 0; i < 5; i++) {
            float sd0       = signed_distance_capsule_particles(params, spawn_pos);
            const float eps = 0.25f;
            const float2 h  = make_float2(eps, 0.0f);
            float sd_x0     = signed_distance_capsule_particles(params, spawn_pos + swizzle<0, 1, 1>(h));
            float sd_x1     = signed_distance_capsule_particles(params, spawn_pos - swizzle<0, 1, 1>(h));
            float sd_y0     = signed_distance_capsule_particles(params, spawn_pos + swizzle<1, 0, 1>(h));
            float sd_y1     = signed_distance_capsule_particles(params, spawn_pos - swizzle<1, 0, 1>(h));
            float sd_z0     = signed_distance_capsule_particles(params, spawn_pos, h.x);
            float sd_z1     = signed_distance_capsule_particles(params, spawn_pos, -h.x);
            float3 normal   = particle_normalize(make_float3(sd_x0 - sd_x1, sd_y0 - sd_y1, sd_z0 - sd_z1));
            spawn_pos -= normal * sd0;
        }
    }
    static __device__ __forceinline__ void spawn_on_surface_rounded_cylinder(const ParticleSpawnParameters& params, float3& spawn_pos) {
        spawn_pos = spawn_pos * (1.5f);
        for (int i = 0; i < 5; i++) {
            float sd0       = signed_distance_rounded_cylinder(params, spawn_pos);
            const float eps = 0.25f;
            const float2 h  = make_float2(eps, 0.0f);
            float sd_x0     = signed_distance_rounded_cylinder(params, spawn_pos + swizzle<0, 1, 1>(h));
            float sd_x1     = signed_distance_rounded_cylinder(params, spawn_pos - swizzle<0, 1, 1>(h));
            float sd_y0     = signed_distance_rounded_cylinder(params, spawn_pos + swizzle<1, 0, 1>(h));
            float sd_y1     = signed_distance_rounded_cylinder(params, spawn_pos - swizzle<1, 0, 1>(h));
            float sd_z0     = signed_distance_rounded_cylinder(params, spawn_pos + swizzle<1, 1, 0>(h));
            float sd_z1     = signed_distance_rounded_cylinder(params, spawn_pos - swizzle<1, 1, 0>(h));
            float3 normal   = particle_normalize(make_float3(sd_x0 - sd_x1, sd_y0 - sd_y1, sd_z0 - sd_z1));
            spawn_pos -= normal * sd0;
        }
    }
    static __device__ __forceinline__ void spawn_on_surface_cone(const ParticleSpawnParameters& params, float3& spawn_pos) {
        spawn_pos = spawn_pos * (1.5f);
        for (int i = 0; i < 5; i++) {
            float sd0       = signed_distance_cone(params, spawn_pos);
            const float eps = 0.25f;
            const float2 h  = make_float2(eps, 0.0f);
            float sd_x0     = signed_distance_cone(params, spawn_pos + swizzle<0, 1, 1>(h));
            float sd_x1     = signed_distance_cone(params, spawn_pos - swizzle<0, 1, 1>(h));
            float sd_y0     = signed_distance_cone(params, spawn_pos + swizzle<1, 0, 1>(h));
            float sd_y1     = signed_distance_cone(params, spawn_pos - swizzle<1, 0, 1>(h));
            float sd_z0     = signed_distance_cone(params, spawn_pos + swizzle<1, 1, 0>(h));
            float sd_z1     = signed_distance_cone(params, spawn_pos - swizzle<1, 1, 0>(h));
            float3 normal   = particle_normalize(make_float3(sd_x0 - sd_x1, sd_y0 - sd_y1, sd_z0 - sd_z1));
            spawn_pos -= normal * sd0;
        }
    }
    static __device__ __forceinline__ void spawn_on_surface_cone_rounded(const ParticleSpawnParameters& params, float3& spawn_pos) {
        spawn_pos = spawn_pos * (1.5f);
        for (int i = 0; i < 5; i++) {
            float sd0       = signed_distance_cone_rounded(params, spawn_pos);
            const float eps = 0.25f;
            const float2 h  = make_float2(eps, 0.0f);
            float sd_x0     = signed_distance_cone_rounded(params, spawn_pos + swizzle<0, 1, 1>(h));
            float sd_x1     = signed_distance_cone_rounded(params, spawn_pos - swizzle<0, 1, 1>(h));
            float sd_y0     = signed_distance_cone_rounded(params, spawn_pos + swizzle<1, 0, 1>(h));
            float sd_y1     = signed_distance_cone_rounded(params, spawn_pos - swizzle<1, 0, 1>(h));
            float sd_z0     = signed_distance_cone_rounded(params, spawn_pos + swizzle<1, 1, 0>(h));
            float sd_z1     = signed_distance_cone_rounded(params, spawn_pos - swizzle<1, 1, 0>(h));
            float3 normal   = particle_normalize(make_float3(sd_x0 - sd_x1, sd_y0 - sd_y1, sd_z0 - sd_z1));
            spawn_pos -= normal * sd0;
        }
    }

    // ============================================================================
    // Entangled Spawn Sampling
    // For each control point q, try n / entangled_count + 777 * i + q until a sample passes the shape test.
    // Return the accepted random coordinates so the caller can interpolate them before mapping into the shape.
    // ============================================================================
    static __device__ __forceinline__ void get_spawned_pos_rounded_box_entangled(const ParticleSpawnParameters& params, float3& spawn_pos, int q, int n, bool& keepit) {
        for (int i = 0; i < (1000); i++) {
            unsigned int base = n / params.config.entangled_count + 777 * i + q;
            spawn_pos         = particle_hash(base);
            float3 spawn_pos_internal;
            if (get_spawned_pos_rounded_box(params, spawn_pos_internal, spawn_pos)) {
                keepit = true;
                break;
            }
        }
    }
    static __device__ __forceinline__ void get_spawned_pos_capsule_entangled(const ParticleSpawnParameters& params, float3& spawn_pos, int q, int n, bool& keepit) {
        for (int i = 0; i < (1000); i++) {
            unsigned int base = n / params.config.entangled_count + 777 * i + q;
            spawn_pos         = particle_hash(base);
            float3 spawn_pos_internal;
            if (get_spawned_pos_capsule(params, spawn_pos_internal, spawn_pos)) {
                keepit = true;
                break;
            }
        }
    }
    static __device__ __forceinline__ void get_spawned_pos_rounded_cylinder_entangled(const ParticleSpawnParameters& params, float3& spawn_pos, int q, int n, bool& keepit) {
        for (int i = 0; i < (1000); i++) {
            unsigned int base = n / params.config.entangled_count + 777 * i + q;
            spawn_pos         = particle_hash(base);
            float3 spawn_pos_internal;
            if (get_spawned_pos_rounded_cylinder(params, spawn_pos_internal, spawn_pos)) {
                keepit = true;
                break;
            }
        }
    }
    static __device__ __forceinline__ void get_spawned_pos_cone_entangled(const ParticleSpawnParameters& params, float3& spawn_pos, int q, int n, bool& keepit) {
        for (int i = 0; i < (1000); i++) {
            unsigned int base = n / params.config.entangled_count + 777 * i + q;
            spawn_pos         = particle_hash(base);
            float3 spawn_pos_internal;
            if (get_spawned_pos_cone(params, spawn_pos_internal, spawn_pos)) {
                keepit = true;
                break;
            }
        }
    }
    static __device__ __forceinline__ void get_spawned_pos_cone_rounded_entangled(const ParticleSpawnParameters& params, float3& spawn_pos, int q, int n, bool& keepit) {
        for (int i = 0; i < (1000); i++) {
            unsigned int base = n / params.config.entangled_count + 777 * i + q;
            spawn_pos         = particle_hash(base);
            float3 spawn_pos_internal;
            if (get_spawned_pos_cone_rounded(params, spawn_pos_internal, spawn_pos)) {
                keepit = true;
                break;
            }
        }
    }

    // ============================================================================
    // Particle Spawn Kernel
    // One thread initializes a leader and its contiguous trail slots within the emitter's spawn interval.
    // ============================================================================
    __global__ void spawn_particles_kernel(ParticleSpawnParameters params) {
        int index                 = int(blockIdx.x * blockDim.x + threadIdx.x) * params.config.part_trail_group;
        int first_spawned_dynamic = int(params.config.new_particles_emission_start);
        int last_spawned_dynamic  = int(params.config.new_particles_emission_end);
        if (((index < first_spawned_dynamic)) || (index > last_spawned_dynamic)) return;
        unsigned int clump_id = index;
        int i_index           = index - first_spawned_dynamic;
        if (i_index < 0) i_index += params.config.pool_size;

        // ============================================================================
        // Interpolate Emitter Transform History
        // Use the particle's fractional position in the emission batch to interpolate both pose intervals.
        // The two poses give the same sample's current and previous positions for inherited motion.
        // ============================================================================
        float relative_pos                 = abs(particle_mod(float(i_index) / float(params.config.emission_count), 1.0f));
        float3 spawn_previous_position_adj = mix(params.config.spawn_penultimate_position, params.config.spawn_previous_position, relative_pos);
        float4 spawn_previous_rotation_adj = mix(params.config.spawn_penultimate_rotation, params.config.spawn_previous_rotation, relative_pos);
        float3 spawn_position_adj          = mix(params.config.spawn_previous_position, params.config.spawn_position, relative_pos);
        float4 spawn_rotation_adj          = mix(params.config.spawn_previous_rotation, params.config.spawn_rotation, relative_pos);
        SimulationParticle pt              = params.particles[index];
        int index_rand                     = params.config.new_particles_infinite + index - first_spawned_dynamic + int(int(params.config.time_in_seconds * 60.0f)) + params.config.emitter_seed * 7151;
        float3 spawn_pos                   = to_float3(0.0f);
        float3 prev_spawn_pos              = to_float3(0.0f);
        float3 lspawn_pos                  = to_float3(0.0f);
        float3 per_particle_random1        = particle_hash(index_rand + 10000);
        float3 per_particle_random2        = particle_hash(index_rand + 15000);
        float3 per_particle_random3        = particle_hash(index_rand + 25000);
        float3 per_particle_random4        = particle_hash(index_rand + 35000);
        float3 random_init2                = per_particle_random1;
        per_particle_random1 -= to_float3(0.5f);
        per_particle_random1      = per_particle_random1 * (2.0f);
        float3 velocity_temp      = to_float3(0.0f);

        // ============================================================================
        // Sample the Emission Pattern
        // Select independent hashes with coherent noise, a continuous spline, or clumped samples.
        // ============================================================================
        float3 clumped_random1    = to_float3(0.0f);
        float3 clumped_random2    = to_float3(0.0f);
        float3 clumped_random2bis = to_float3(0.0f);
        int time_offset           = int(params.config.time_in_seconds * 60.0f);
        switch (params.config.emission_style) {
        case (0):
            clumped_random1    = particle_hash(index_rand + 20000 + time_offset);
            clumped_random2    = particle_hash(index_rand + 30000 + time_offset);
            clumped_random2bis = 0.5f + 0.5f * (particle_noise(clumped_random1 * 4.0f));
            break;
        case (1):
            clumped_random1    = continuous_hash(index_rand + 20000 + time_offset, params.config.entangled_count);
            clumped_random2bis = clumped_random2 = continuous_hash(index_rand + 30000 + time_offset, params.config.entangled_count);
            break;
        case (2):
            clumped_random1    = clump_hash(params, index_rand + 20000 + time_offset, params.config.clumped_count, clump_id);
            clumped_random2bis = clumped_random2 = clump_hash(params, index_rand + 30000 + time_offset, params.config.clumped_count, clump_id);
            break;
        }
        float injected_velocity_magnitude = 0.0f;
        bool keepit                       = true;

        // ============================================================================
        // Sample the Spawn Geometry
        // Generate a local point from the selected distribution, then apply the two interpolated poses.
        // ============================================================================
        {
            switch (params.config.emission_type) {
            case (9):
            case (0):
                {
                    spawn_pos      = to_float3(0.0f);
                    lspawn_pos     = spawn_pos;
                    prev_spawn_pos = spawn_pos + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (1):
                {
                    // ============================================================================
                    // Sample the Box Interior or Faces
                    // Map each component to [-1, 1]. On the surface path, snap the dominant component to its signed face.
                    // ============================================================================
                    spawn_pos = (clumped_random1 - to_float3(0.5f)) * 2.0f;
                    if (params.config.emission_surface) {
                        float3 abs_spawn_pos = abs(spawn_pos);
                        if (abs_spawn_pos.x > abs_spawn_pos.y && abs_spawn_pos.x > abs_spawn_pos.z) spawn_pos.x = ((spawn_pos.x > 0.f) ? 1.f : ((spawn_pos.x < 0.f) ? -1.f : 0.f));
                        else if (abs_spawn_pos.y > abs_spawn_pos.x && abs_spawn_pos.y > abs_spawn_pos.z) spawn_pos.y = ((spawn_pos.y > 0.f) ? 1.f : ((spawn_pos.y < 0.f) ? -1.f : 0.f));
                        else spawn_pos.z = ((spawn_pos.z > 0.f) ? 1.f : ((spawn_pos.z < 0.f) ? -1.f : 0.f));
                    }
                    lspawn_pos     = qrot(spawn_pos * params.config.emission_box_size, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos * params.config.emission_box_size, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (2):
                {
                    // ============================================================================
                    // Sample a Spherical Direction and Radius
                    // Normalize the centered random vector. Scale the direction by U^0.33 for the volume path.
                    // ============================================================================
                    spawn_pos       = (clumped_random1 - to_float3(0.5f));
                    float3 norm_pos = particle_normalize(spawn_pos);
                    if (!params.config.emission_surface) norm_pos = norm_pos * (powf(clumped_random2.x, 0.33f));
                    spawn_pos      = norm_pos * params.config.emission_sphere_radius;
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (3):
                {
                    // ============================================================================
                    // Scale a Radial Sample into an Ellipsoid
                    // Apply the three ellipsoid radii independently after the direction and radius are chosen.
                    // ============================================================================
                    spawn_pos       = (clumped_random1 - to_float3(0.5f));
                    float3 norm_pos = particle_normalize(spawn_pos);
                    if (!params.config.emission_surface) norm_pos = norm_pos * (powf(clumped_random2.x, 0.33f));
                    spawn_pos      = norm_pos * params.config.emission_ellipsoid_size;
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = qrot(spawn_pos, spawn_rotation_adj) + spawn_position_adj;
                }
                break;
            case (4):
                {
                    // ============================================================================
                    // Fold the Spherical Sample into a Hemisphere
                    // Reflect the negative-Z half by taking abs(z) before scaling and applying the pose.
                    // ============================================================================
                    spawn_pos       = (clumped_random1 - to_float3(0.5f));
                    float3 norm_pos = particle_normalize(spawn_pos);
                    if (!params.config.emission_surface) norm_pos = norm_pos * (powf(clumped_random2.x, 0.33f));
                    norm_pos.z     = abs(norm_pos.z);
                    spawn_pos      = norm_pos * params.config.emission_sphere_radius;
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (5):
                {
                    // ============================================================================
                    // Sample a Cylinder Section
                    // Normalize an XY direction and use sqrt(U) for the interior radius. Choose height independently.
                    // ============================================================================
                    spawn_pos       = to_float3(swizzle<0, 1>(clumped_random1) - to_float2(0.5f), 0.0f);
                    float height    = clumped_random1.z - 0.5f;
                    float3 norm_pos = particle_normalize(spawn_pos);
                    if (!params.config.emission_surface) norm_pos = norm_pos * (sqrtf(clumped_random2.x));
                    spawn_pos      = norm_pos * params.config.emission_cylinder_radius;
                    spawn_pos.z    = height * params.config.emission_cylinder_height;
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (11):
                {
                    // ============================================================================
                    // Sample the Tube Thickness
                    // In volume mode the radial fraction is linear between (radius - thickness) / radius and 1.
                    // ============================================================================
                    spawn_pos       = to_float3(swizzle<0, 1>(clumped_random1) - to_float2(0.5f), 0.0f);
                    float height    = clumped_random1.z - 0.5f;
                    float3 norm_pos = particle_normalize(spawn_pos);
                    if (!params.config.emission_surface) {
                        float thick_ratio = (params.config.emission_tube_thickness / (params.config.emission_cylinder_radius));
                        float base        = (params.config.emission_cylinder_radius - params.config.emission_tube_thickness) / params.config.emission_cylinder_radius;
                        norm_pos          = norm_pos * (clumped_random2.x * thick_ratio + base);
                    }
                    spawn_pos      = norm_pos * params.config.emission_cylinder_radius;
                    spawn_pos.z    = height * params.config.emission_cylinder_height;
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (6):
                {
                    // ============================================================================
                    // Sample a Pinched Spiral
                    // angle = 2 * pi * revolutions * rel_pos.
                    // radius = emission_spiral_radius * (1 - pinching * rel_pos), and Z grows linearly with rel_pos.
                    // ============================================================================
                    float rel_pos  = clumped_random1.x;
                    float angle    = (6.28318530717958647692f) * params.config.emission_spiral_revolutions * rel_pos;
                    spawn_pos      = make_float3(sinf(angle), cosf(angle), 0.0f) * (params.config.emission_spiral_radius * __fsub_rn(1.f, __fmul_rn(params.config.emission_spiral_pinching, rel_pos)));
                    spawn_pos.z    = params.config.emission_spiral_height * rel_pos;
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                }
                break;
            case (7):
                {
                    // ============================================================================
                    // Sample Torus Angles and Tube Radius
                    // theta runs around the main ring. phi runs around the tube.
                    // The volume path uses minor_radius * sqrt(U). The surface path uses minor_radius.
                    // ============================================================================
                    float theta         = (6.28318530717958647692f) * clumped_random1.x;
                    float phi           = (6.28318530717958647692f) * clumped_random1.y;
                    float random_radius = params.config.emission_surface ? params.config.emission_torus_minor_radius : params.config.emission_torus_minor_radius * sqrtf(clumped_random1.z);
                    spawn_pos.x         = (params.config.emission_torus_major_radius + random_radius * cosf(phi)) * cosf(theta);
                    spawn_pos.y         = (params.config.emission_torus_major_radius + random_radius * cosf(phi)) * sinf(theta);
                    spawn_pos.z         = random_radius * sinf(phi);
                    lspawn_pos          = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos      = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos           = lspawn_pos + spawn_position_adj;
                }
                break;
            case (10):

                // ============================================================================
                // Choose a Rejection-Based Spawn Sample
                // Rounded box, capsule, rounded cylinder, cone, and rounded cone use the same pattern.
                // Random mode rejects outside points, entangled mode splines accepted seeds, and clumped mode offsets an accepted center.
                // For surface emission, project the sampled point onto the zero-distance surface.
                // ============================================================================
                do {
                    switch (params.config.emission_style) {
                    case (0):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                int rnd_seed    = ((index_rand * 7129 + time_offset) * 7151 + i) * 7159 + 20000;
                                clumped_random1 = particle_hash(rnd_seed);
                                if (get_spawned_pos_rounded_box(params, spawn_pos, clumped_random1)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        break;
                    case (1):
                        do {
                            float3 spawn_posa, spawn_posb, spawn_posc, spawn_posd;
                            int n  = index_rand + 20000 + time_offset;
                            keepit = false;
                            get_spawned_pos_rounded_box_entangled(params, spawn_posa, 0, n, keepit);
                            get_spawned_pos_rounded_box_entangled(params, spawn_posb, 1, n, keepit);
                            get_spawned_pos_rounded_box_entangled(params, spawn_posc, 2, n, keepit);
                            get_spawned_pos_rounded_box_entangled(params, spawn_posd, 3, n, keepit);
                            float sub_pos   = float(n % params.config.entangled_count) / float(params.config.entangled_count);
                            clumped_random1 = catmull_rom_spline(sub_pos, spawn_posa, spawn_posb, spawn_posc, spawn_posd);
                            get_spawned_pos_rounded_box(params, spawn_pos, clumped_random1);
                        } while (false);
                        break;
                    case (2):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                float3 rand_base = particle_hash(index_rand / params.config.entangled_count + 20000 + time_offset * 9979 + i * 7787);
                                if (get_spawned_pos_rounded_box(params, spawn_pos, rand_base)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        float3 sub_offset = particle_hash((index_rand % params.config.entangled_count) + 30000 + time_offset * 9979);
                        sub_offset        = particle_normalize(sub_offset - to_float3(0.5f)) * params.config.clumped_size * 2;
                        spawn_pos += sub_offset;
                        break;
                    }
                    if (params.config.emission_surface) {
                        spawn_on_surface_rounded_box(params, spawn_pos);
                    }
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                } while (false);
                break;
            case (12):
                do {
                    switch (params.config.emission_style) {
                    case (0):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                int rnd_seed    = ((index_rand * 7129 + time_offset) * 7151 + i) * 7159 + 20000;
                                clumped_random1 = particle_hash(rnd_seed);
                                if (get_spawned_pos_capsule(params, spawn_pos, clumped_random1)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        break;
                    case (1):
                        do {
                            float3 spawn_posa, spawn_posb, spawn_posc, spawn_posd;
                            int n  = index_rand + 20000 + time_offset;
                            keepit = false;
                            get_spawned_pos_capsule_entangled(params, spawn_posa, 0, n, keepit);
                            get_spawned_pos_capsule_entangled(params, spawn_posb, 1, n, keepit);
                            get_spawned_pos_capsule_entangled(params, spawn_posc, 2, n, keepit);
                            get_spawned_pos_capsule_entangled(params, spawn_posd, 3, n, keepit);
                            float sub_pos   = float(n % params.config.entangled_count) / float(params.config.entangled_count);
                            clumped_random1 = catmull_rom_spline(sub_pos, spawn_posa, spawn_posb, spawn_posc, spawn_posd);
                            get_spawned_pos_capsule(params, spawn_pos, clumped_random1);
                        } while (false);
                        break;
                    case (2):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                float3 rand_base = particle_hash(index_rand / params.config.entangled_count + 20000 + time_offset * 9979 + i * 7787);
                                if (get_spawned_pos_capsule(params, spawn_pos, rand_base)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        float3 sub_offset = particle_hash((index_rand % params.config.entangled_count) + 30000 + time_offset * 9979);
                        sub_offset        = particle_normalize(sub_offset - to_float3(0.5f)) * params.config.clumped_size * 2;
                        spawn_pos += sub_offset;
                        break;
                    }
                    if (params.config.emission_surface) {
                        spawn_on_surface_capsule(params, spawn_pos);
                    }
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                } while (false);
                break;
            case (13):
                do {
                    switch (params.config.emission_style) {
                    case (0):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                int rnd_seed    = ((index_rand * 7129 + time_offset) * 7151 + i) * 7159 + 20000;
                                clumped_random1 = particle_hash(rnd_seed);
                                if (get_spawned_pos_rounded_cylinder(params, spawn_pos, clumped_random1)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        break;
                    case (1):
                        do {
                            float3 spawn_posa, spawn_posb, spawn_posc, spawn_posd;
                            int n  = index_rand + 20000 + time_offset;
                            keepit = false;
                            get_spawned_pos_rounded_cylinder_entangled(params, spawn_posa, 0, n, keepit);
                            get_spawned_pos_rounded_cylinder_entangled(params, spawn_posb, 1, n, keepit);
                            get_spawned_pos_rounded_cylinder_entangled(params, spawn_posc, 2, n, keepit);
                            get_spawned_pos_rounded_cylinder_entangled(params, spawn_posd, 3, n, keepit);
                            float sub_pos   = float(n % params.config.entangled_count) / float(params.config.entangled_count);
                            clumped_random1 = catmull_rom_spline(sub_pos, spawn_posa, spawn_posb, spawn_posc, spawn_posd);
                            get_spawned_pos_rounded_cylinder(params, spawn_pos, clumped_random1);
                        } while (false);
                        break;
                    case (2):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                float3 rand_base = particle_hash(index_rand / params.config.entangled_count + 20000 + time_offset * 9979 + i * 7787);
                                if (get_spawned_pos_rounded_cylinder(params, spawn_pos, rand_base)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        float3 sub_offset = particle_hash((index_rand % params.config.entangled_count) + 30000 + time_offset * 9979);
                        sub_offset        = particle_normalize(sub_offset - to_float3(0.5f)) * params.config.clumped_size * 2;
                        spawn_pos += sub_offset;
                        break;
                    }
                    if (params.config.emission_surface) {
                        spawn_on_surface_rounded_cylinder(params, spawn_pos);
                    }
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                } while (false);
                break;
            case (14):
                do {
                    switch (params.config.emission_style) {
                    case (0):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                int rnd_seed    = ((index_rand * 7129 + time_offset) * 7151 + i) * 7159 + 20000;
                                clumped_random1 = particle_hash(rnd_seed);
                                if (get_spawned_pos_cone(params, spawn_pos, clumped_random1)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        break;
                    case (1):
                        do {
                            float3 spawn_posa, spawn_posb, spawn_posc, spawn_posd;
                            int n  = index_rand + 20000 + time_offset;
                            keepit = false;
                            get_spawned_pos_cone_entangled(params, spawn_posa, 0, n, keepit);
                            get_spawned_pos_cone_entangled(params, spawn_posb, 1, n, keepit);
                            get_spawned_pos_cone_entangled(params, spawn_posc, 2, n, keepit);
                            get_spawned_pos_cone_entangled(params, spawn_posd, 3, n, keepit);
                            float sub_pos   = float(n % params.config.entangled_count) / float(params.config.entangled_count);
                            clumped_random1 = catmull_rom_spline(sub_pos, spawn_posa, spawn_posb, spawn_posc, spawn_posd);
                            get_spawned_pos_cone(params, spawn_pos, clumped_random1);
                        } while (false);
                        break;
                    case (2):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                float3 rand_base = particle_hash(index_rand / params.config.entangled_count + 20000 + time_offset * 9979 + i * 7787);
                                if (get_spawned_pos_cone(params, spawn_pos, rand_base)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        float3 sub_offset = particle_hash((index_rand % params.config.entangled_count) + 30000 + time_offset * 9979);
                        sub_offset        = particle_normalize(sub_offset - to_float3(0.5f)) * params.config.clumped_size * 2;
                        spawn_pos += sub_offset;
                        break;
                    }
                    if (params.config.emission_surface) {
                        spawn_on_surface_cone(params, spawn_pos);
                    }
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                } while (false);
                break;
            case (15):
                do {
                    switch (params.config.emission_style) {
                    case (0):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                int rnd_seed    = ((index_rand * 7129 + time_offset) * 7151 + i) * 7159 + 20000;
                                clumped_random1 = particle_hash(rnd_seed);
                                if (get_spawned_pos_cone_rounded(params, spawn_pos, clumped_random1)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        break;
                    case (1):
                        do {
                            float3 spawn_posa, spawn_posb, spawn_posc, spawn_posd;
                            int n  = index_rand + 20000 + time_offset;
                            keepit = false;
                            get_spawned_pos_cone_rounded_entangled(params, spawn_posa, 0, n, keepit);
                            get_spawned_pos_cone_rounded_entangled(params, spawn_posb, 1, n, keepit);
                            get_spawned_pos_cone_rounded_entangled(params, spawn_posc, 2, n, keepit);
                            get_spawned_pos_cone_rounded_entangled(params, spawn_posd, 3, n, keepit);
                            float sub_pos   = float(n % params.config.entangled_count) / float(params.config.entangled_count);
                            clumped_random1 = catmull_rom_spline(sub_pos, spawn_posa, spawn_posb, spawn_posc, spawn_posd);
                            get_spawned_pos_cone_rounded(params, spawn_pos, clumped_random1);
                        } while (false);
                        break;
                    case (2):
                        do {
                            keepit = false;
                            for (int i = 0; i < (1000); i++) {
                                float3 rand_base = particle_hash(index_rand / params.config.entangled_count + 20000 + time_offset * 9979 + i * 7787);
                                if (get_spawned_pos_cone_rounded(params, spawn_pos, rand_base)) {
                                    keepit = true;
                                    break;
                                }
                            }
                        } while (false);
                        float3 sub_offset = particle_hash((index_rand % params.config.entangled_count) + 30000 + time_offset * 9979);
                        sub_offset        = particle_normalize(sub_offset - to_float3(0.5f)) * params.config.clumped_size * 2;
                        spawn_pos += sub_offset;
                        break;
                    }
                    if (params.config.emission_surface) {
                        spawn_on_surface_cone_rounded(params, spawn_pos);
                    }
                    lspawn_pos     = qrot(spawn_pos, spawn_rotation_adj);
                    prev_spawn_pos = qrot(spawn_pos, spawn_previous_rotation_adj) + spawn_previous_position_adj;
                    spawn_pos      = lspawn_pos + spawn_position_adj;
                } while (false);
                break;
            }

            // ============================================================================
            // Compute Initial Velocity and Filter Emission
            // Inherited motion is the pose displacement scaled into particle units.
            // Add independent position jitter, choose the configured velocity, then evaluate the emission condition.
            // ============================================================================
            float3 injected_velocity = (spawn_pos - prev_spawn_pos) * params.config.units_scale;
            float3 jitter            = (per_particle_random4 - to_float3(0.5f)) * 2.0f;
            float jitter_magnitude   = fract((per_particle_random4.x + per_particle_random4.y + per_particle_random4.z) * 15.0f);
            jitter                   = particle_normalize(jitter) * sqrtf(jitter_magnitude);
            spawn_pos += jitter * params.config.emission_jitter;
            switch (params.config.part_initial_velocity_type) {
            case (1):
                {
                    float3 randomization          = mix(per_particle_random3, clumped_random2bis, params.config.particles_force_rnd_coherent);
                    float3 per_particle_random5_n = params.config.part_extreme_speed ? particle_normalize(randomization) : randomization;
                    velocity_temp                 = params.config.part_min_speed + per_particle_random5_n * (params.config.part_max_speed - params.config.part_min_speed);
                    velocity_temp                 = qrot(velocity_temp * params.config.part_speed_scale, params.config.spawn_rotation);
                }
                break;
            case (2):
                {
                    // ============================================================================
                    // Construct a Cone Velocity
                    // Use cone_cos and the fill controls to select Z, with radial distance sqrt(1 - Z^2).
                    // Rotate the resulting direction through the local cone basis and apply speed.
                    // ============================================================================
                    float randomization = mix(per_particle_random3.x, clumped_random2bis.y, params.config.particles_force_rnd_coherent);
                    float cone_cos      = cosf(params.config.part_cone_spread);
                    float cone_mix      = mix(per_particle_random3.z, per_particle_random3.x, params.config.part_cone_rounding);
                    float filled        = __fmul_rn(cone_mix, params.config.part_cone_filled);
                    float z             = __fmaf_rn(__fmaf_rn(-cone_cos, filled, filled), params.config.part_cone_filled, cone_cos);
                    float phi           = per_particle_random3.y * 2 * (6.28318530717958647692f);
                    float radius        = sqrtf(__fmaf_rn(-z, z, 1.f));
                    float x             = __fmul_rn(radius, cosf(phi));
                    float y             = __fmul_rn(radius, sinf(phi));
                    float speed         = params.config.part_emit_min + randomization * (params.config.part_emit_max - params.config.part_emit_min);
                    float3 cone_dir     = params.config.part_cone_inherited ? injected_velocity : params.config.part_cone_direction;
                    if (length(cone_dir) > 0.0f) {
                        float3 tangent   = cross(cone_dir, make_float3(-cone_dir.z, cone_dir.x, cone_dir.y));
                        float3 bitangent = particle_normalize(cross(cone_dir, tangent));
                        tangent          = cross(cone_dir, bitangent);
                        velocity_temp    = make_float3(__fmaf_rn(z, cone_dir.x, __fmaf_rn(x, tangent.x, __fmul_rn(y, bitangent.x))), __fmaf_rn(z, cone_dir.y, __fmaf_rn(x, tangent.y, __fmul_rn(y, bitangent.y))), __fmaf_rn(z, cone_dir.z, __fmaf_rn(x, tangent.z, __fmul_rn(y, bitangent.z)))) * speed;
                        velocity_temp    = qrot(velocity_temp * params.config.part_speed_scale, params.config.spawn_rotation);
                    } else keepit = false;
                }
                break;
            case (3):
                {
                    if (any(spawn_pos)) {
                        // ============================================================================
                        // Construct a Radial Velocity
                        // Normalize the displacement from pos_force_offset and scale by the sampled speed.
                        // ============================================================================
                        float randomization  = mix(per_particle_random3.x, clumped_random2bis.y, params.config.particles_force_rnd_coherent);
                        float speed          = params.config.part_emit_min + randomization * (params.config.part_emit_max - params.config.part_emit_min);
                        float3 direction     = lspawn_pos - params.config.pos_force_offset;
                        float inverse_length = rsqrtf(dot(direction, direction));
                        float scale          = __fmul_rn(params.config.part_speed_scale, speed);
                        velocity_temp        = make_float3(__fmul_rn(inverse_length, __fmul_rn(scale, direction.x)), __fmul_rn(inverse_length, __fmul_rn(scale, direction.y)), __fmul_rn(inverse_length, __fmul_rn(scale, direction.z)));
                    }
                }
                break;
            }

            // ============================================================================
            // Filter by Motion or Shape
            // Gate by inherited speed or the signed distance to the configured spawn mask.
            // The mask query maps particle positions into voxel coordinates.
            // ============================================================================
            injected_velocity_magnitude = length(injected_velocity);
            switch (params.config.emission_cond) {
            case 0: break;
            case 1: keepit = keepit && injected_velocity_magnitude > params.config.reference_velocity; break;
            case 2: keepit = keepit && injected_velocity_magnitude < params.config.reference_velocity; break;
            case 3:
                {
                    float3 volume_size = to_float3(params.velocity.size);
                    float3 coord       = (spawn_pos - params.config.min_bounds) / (params.config.max_bounds - params.config.min_bounds);
                    coord              = coord * volume_size;
                    float distance     = distance_force_mask(params.queries, coord, params.config.start_shapes, params.config.num_shapes);
                    keepit             = (distance < 0.0f);
                }
                break;
            case 4:
                {
                    float3 volume_size = to_float3(params.velocity.size);
                    float3 coord       = (spawn_pos - params.config.min_bounds) / (params.config.max_bounds - params.config.min_bounds);
                    coord              = coord * volume_size;
                    float distance     = distance_force_mask(params.queries, coord, params.config.start_shapes, params.config.num_shapes);
                    keepit             = (distance > 0.0f);
                }
                break;
            }
            velocity_temp = make_float3(__fmaf_rn(injected_velocity.x, params.config.particles_velocity_transfer, velocity_temp.x), __fmaf_rn(injected_velocity.y, params.config.particles_velocity_transfer, velocity_temp.y), __fmaf_rn(injected_velocity.z, params.config.particles_velocity_transfer, velocity_temp.z));
        }

        // ============================================================================
        // Initialize Particle Attributes
        // Optionally offset the new position along the sampled flow. Pack size, mass, velocity, and injection strengths in half pairs.
        // ============================================================================
        if (params.config.particles_time_rnd > 0.0f) {
            float3 coord        = (spawn_pos - params.config.min_bounds) / (params.config.max_bounds - params.config.min_bounds);
            float4 sim_velocity = sample_linear(params.velocity, coord);
            spawn_pos           = make_float3(__fmaf_rn(__fmul_rn(__fmul_rn(params.config.particles_time_rnd, sim_velocity.x), per_particle_random1.z), .1f, spawn_pos.x), __fmaf_rn(__fmul_rn(__fmul_rn(params.config.particles_time_rnd, sim_velocity.y), per_particle_random1.z), .1f, spawn_pos.y), __fmaf_rn(__fmul_rn(__fmul_rn(params.config.particles_time_rnd, sim_velocity.z), per_particle_random1.z), .1f, spawn_pos.z));
        }
        pt.position                  = spawn_pos;
        pt.previous_position         = spawn_pos;
        pt.size_timeoffset           = pack_half(make_float2(__fmaf_rn(__fmul_rn(per_particle_random1.y, params.config.particles_size_rnd), params.config.particles_size, params.config.particles_size), unpack_half(pt.size_timeoffset).y));
        float mass                   = __fmaf_rn(__fmul_rn(per_particle_random1.y, params.config.particles_mass_rnd), params.config.particles_mass, params.config.particles_mass);
        float physics                = __fmaf_rn(__fmul_rn(per_particle_random1.x, params.config.particles_physics_rnd), params.config.particles_physics, params.config.particles_physics);
        pt.mass_physics              = pack_half(make_float2(mass, physics));
        pt.smoke_flames              = pack_half(make_float2(clamp(params.config.part_inject_smoke, 0.0f, 65000.0f), unpack_half(pt.smoke_flames).y));
        pt.smoke_flames              = pack_half(make_float2(unpack_half(pt.smoke_flames).x, clamp(params.config.part_inject_flames, 0.0f, 65000.0f)));
        pt.temperature_velocityscale = pack_half(make_float2(unpack_half(pt.temperature_velocityscale).x, clamp(params.config.part_inject_velocity, 0.0f, 65000.0f)));
        pt.velocityz_fuel            = pack_half(make_float2(unpack_half(pt.velocityz_fuel).x, clamp(params.config.part_inject_fuel, 0.0f, 65000.0f)));
        float4 init_color            = params.config.particles_initial_color;
        pt.velocity_xy               = pack_half(swizzle<0, 1>(velocity_temp));
        pt.velocityz_fuel            = pack_half(make_float2(velocity_temp.z, unpack_half(pt.velocityz_fuel).y));

        // ============================================================================
        // Sample Initial Temperature and Color
        // Choose each ramp coordinate from random values, noise, time, or inherited speed.
        // Temperature maps the curve sample into the configured injection range. Color can read the emitter's gradient layer.
        // ============================================================================
        {
            float ramp_index = -1;
            switch (params.config.particles_initial_temperature_type) {
            case (0): ramp_index = 0.0f; break;
            case (1): ramp_index = random_init2.z; break;
            case (2): ramp_index = (per_particle_random1.y + 1.0f) * 0.5f; break;
            case (3): ramp_index = (per_particle_random1.x + 1.0f) * 0.5f; break;
            case (4):
                {
                    float3 noise_position = params.config.particles_inv_noise_frequency * spawn_pos;
                    float local_random    = noise_in4_d_out1_d(to_float4(noise_position, params.config.time_in_seconds * params.config.particles_noise_speed));
                    ramp_index            = abs(local_random);
                }
                break;
            case (5):
                {
                    float local_time = fract(params.config.time_in_seconds * params.config.particles_inv_cycle_duration);
                    ramp_index       = local_time;
                }
                break;
            case (6):
                {
                    float local_time = particle_mod(params.config.time_in_seconds * params.config.particles_inv_cycle_duration, 2.0f);
                    local_time       = abs(local_time - 1.0f);
                    ramp_index       = local_time;
                }
                break;
            case (7):
                {
                    float local_speed = clamp(injected_velocity_magnitude / params.config.particles_max_speed, 0.0f, 1.0f);
                    ramp_index        = local_speed;
                }
                break;
            }
            ramp_index                   = clamp(ramp_index, 1 / 256.0f, 255 / 256.0f);
            float value                  = sample_curve(params.curves, ramp_index, params.config.part_inject_temperature_ramp);
            float temperature_tmp        = mix(params.config.part_inject_temperature_min, params.config.part_inject_temperature_max, clamp(value, 0.0f, 1.0f));
            pt.temperature_velocityscale = pack_half(make_float2(temperature_tmp, unpack_half(pt.temperature_velocityscale).y));
        }
        {
            float ramp_index = -1;
            switch (params.config.particles_initial_color_type) {
            case (0): init_color = params.config.particles_initial_color; break;
            case (1): ramp_index = random_init2.z; break;
            case (2): ramp_index = (per_particle_random1.y + 1.0f) * 0.5f; break;
            case (3): ramp_index = (per_particle_random1.x + 1.0f) * 0.5f; break;
            case (4):
                {
                    float3 noise_position = params.config.particles_inv_noise_frequency * spawn_pos;
                    float local_random    = noise_in4_d_out1_d(to_float4(noise_position, params.config.time_in_seconds * params.config.particles_noise_speed));
                    ramp_index            = abs(local_random);
                }
                break;
            case (5):
                {
                    float local_time = fract(params.config.time_in_seconds * params.config.particles_inv_cycle_duration);
                    ramp_index       = local_time;
                }
                break;
            case (6):
                {
                    float local_time = particle_mod(params.config.time_in_seconds * params.config.particles_inv_cycle_duration, 2.0f);
                    local_time       = abs(local_time - 1.0f);
                    ramp_index       = local_time;
                }
                break;
            case (7):
                {
                    float local_speed = clamp(injected_velocity_magnitude / params.config.particles_max_speed, 0.0f, 1.0f);
                    ramp_index        = local_speed;
                }
                break;
            }
            if (params.config.particles_initial_color_type != (0)) {
                init_color = (((params.gradient_flags & (1u << (7u + params.config.emitter_index))) != 0) ? tex1DLayered<float4>(params.gradients, ramp_index, 7 + params.config.emitter_index) : params.config.particles_initial_color);
            }
            pt.color_xy = pack_half(swizzle<0, 1>(to_float4(swizzle<0, 1, 2>(init_color), init_color.w * params.config.particles_alpha)));
            pt.color_zw = pack_half(swizzle<2, 3>(to_float4(swizzle<0, 1, 2>(init_color), init_color.w * params.config.particles_alpha)));
        }

        // ============================================================================
        // Pack Emitter and Contact State
        // Store emitter ID in the low byte, control flags in bits 13..15, and contact coefficients in the upper two bytes.
        // Negative lifetime marks a rejected spawn. Give each trail slot its own ID.
        // ============================================================================
        unsigned int packed_data_tmp = params.config.emitter_index & 0xFF | ((random_init2.x >= params.config.particles_fading_probability) ? (1 << 13) : 0) | ((params.config.inject_components) ? (1 << 14) : 0) | ((params.config.emit_frozen) ? (1 << 15) : 0);
        pt.packed_bounciness_sliding = (pt.packed_bounciness_sliding & 0xFFFF0000) | packed_data_tmp;
        pt.lifetime                  = keepit ? __fmaf_rn(__fmul_rn(per_particle_random1.x, params.config.particles_lifetime_rnd), params.config.particles_lifetime, params.config.particles_lifetime) : -1.0f;
        pt.current_lifetime          = 0;
        float bounciness_tmp         = mix(params.config.particles_bounciness_min, params.config.particles_bounciness_max, per_particle_random2.z);
        pt.packed_bounciness_sliding = (pt.packed_bounciness_sliding & 0xFF00FFFF) | (int(clamp(bounciness_tmp, 0.0f, 1.0f) * 255.0f) << 16);
        float sliding_tmp            = 1.0f - mix(params.config.particles_friction_min, params.config.particles_friction_max, per_particle_random2.y);
        pt.packed_bounciness_sliding = (pt.packed_bounciness_sliding & 0x00FFFFFF) | (int(clamp(sliding_tmp, 0.0f, 1.0f) * 255.0f) << 24);
        pt.size_timeoffset           = pack_half(make_float2(unpack_half(pt.size_timeoffset).x, relative_pos));
        pt.occlusion_displaysize     = pack_half(make_float2(params.config.particles_occlusion, unpack_half(pt.occlusion_displaysize).y));
        pt.display_color_xy          = pack_half(swizzle<0, 1>(to_float4(0.0f)));
        pt.display_color_zw          = pack_half(swizzle<2, 3>(to_float4(0.0f)));
        for (int i = 0; i < params.config.part_trail_group; i++) {
            unsigned int new_id         = 1 + atomicAdd(params.counter, 1u);
            pt.id                       = new_id;
            params.particles[index + i] = pt;
        }
    }

    // ============================================================================
    // Particle Dynamics
    // Advance the group leader, exchange motion with the fluid, and update its trail slots.
    // ============================================================================
    static __device__ __forceinline__ unsigned int particle_hash_uint(unsigned int q) { return ((q * 1597334673u) ^ (q * 3812015801u)) * 1597334673u; }
    static __device__ __forceinline__ float3 particle_bounce_noise(unsigned int n) {
        // ============================================================================
        // Generate Centered Bounce Noise
        // Hash the seed into three 31-bit values and remap each to [-0.5, 0.5].
        // ============================================================================
        n       = (n << 13u) ^ n;
        n       = n * (n * n * 15731u + 789221u) + 1376312589u;
        uint3 k = make_uint3(n * n, n * (n * 16807u), n * (n * 48271u));
        return make_float3(__fmaf_rn(float(k.x & 0x7fffffffu), 1.f / float(0x7fffffffu), -.5f), __fmaf_rn(float(k.y & 0x7fffffffu), 1.f / float(0x7fffffffu), -.5f), __fmaf_rn(float(k.z & 0x7fffffffu), 1.f / float(0x7fffffffu), -.5f));
    }
    static __device__ __forceinline__ float particle_mask(const ParticleDynamicsParameters& params, float3 p, int start, int count) {
        SceneQueries queries = params.queries;
        queries.shape_ops    = params.particle_shapes;
        return distance_force_mask(queries, p, start, count);
    }
    static __device__ __forceinline__ float3 fib_sphere(int i, int count, float radius) {
        // ============================================================================
        // Distribute Trail Samples on a Fibonacci Sphere
        // cos(phi) = 1 - 2 * (i + 0.5) / count, with phi recovered by a polynomial approximation.
        // Advance theta by pi * (1 + sqrt(5)) per sample and scale the Cartesian point by radius.
        // ============================================================================
        float k               = float(i) + 0.5f;
        float cosine          = __fsub_rn(1.f, __fmul_rn(k / float(count), 2.f));
        float absolute_cosine = fabsf(cosine);
        float polynomial      = __fmaf_rn(-0.0187292993f, absolute_cosine, 0.0742610022f);
        polynomial            = __fmaf_rn(polynomial, absolute_cosine, -0.212114394f);
        polynomial            = __fmaf_rn(polynomial, absolute_cosine, 1.57072878f);
        float phi             = __fmul_rn(polynomial, sqrtf(__fsub_rn(1.f, absolute_cosine)));
        float negative        = cosine < 0.f ? 1.f : 0.f;
        phi                   = __fmaf_rn(-__fmul_rn(negative, phi), 2.f, phi);
        phi                   = __fmaf_rn(negative, 3.14159274f, phi);
        float theta           = 3.14159265358979323846f * (1.0f + sqrtf(5.0f)) * k;
        float x               = cosf(theta) * sinf(phi);
        float y               = sinf(theta) * sinf(phi);
        float z               = cosf(phi);
        return make_float3(x, y, z) * radius;
    }
    __global__ void update_particles_kernel(ParticleDynamicsParameters params) {
        int index = int(blockIdx.x * blockDim.x + threadIdx.x) * params.config.part_trail_group;
        if (index >= params.count) return;

        // ============================================================================
        // Integrate the Remaining Birth Step
        // dt_adjusted = dt * (1 - max(0, timeoffset)).
        // Move timeoffset to the negative range so later steps use the full timestep.
        // ============================================================================
        SimulationParticle pt = params.particles[index];
        float adj_delta_time  = params.config.delta_time * (1.0f - max(0.0f, unpack_half(pt.size_timeoffset).y));
        {
            pt.size_timeoffset   = pack_half(make_float2(unpack_half(pt.size_timeoffset).x, -1.0f + fract(unpack_half(pt.size_timeoffset).y)));
            pt.previous_position = pt.position;
        }
        if (pt.lifetime > 0) {
            unsigned int emitter_index   = (pt.packed_bounciness_sliding & 0xFF);
            bool frozen                  = (((pt.packed_bounciness_sliding >> 15) & 1) != 0);
            ParticleEmitter emitter_data = params.emitters[emitter_index];
            int index_rand               = index + int(particle_hash_uint(int(params.config.time_in_seconds * 999) + emitter_data.seed * 7151));
            float mass;
            float physics;
            float2 mass_physics         = unpack_half(pt.mass_physics);
            mass                        = mass_physics.x;
            physics                     = mass_physics.y;
            float3 velocity_temp        = to_float3(swizzle<0, 1>(unpack_half(pt.velocity_xy)), unpack_half(pt.velocityz_fuel).x);
            float current_lifetime_orig = pt.current_lifetime;

            // ============================================================================
            // Apply Gravity, Damping, and Scene Forces
            // Damping removes min(1, damping_rate * dt_adjusted) of the velocity.
            // Gravity scales with mass and physics. The force's 1 - tightness portion changes velocity here.
            // ============================================================================
            {
                float damping      = min(1.f, __fmul_rn(emitter_data.part_velocity_damping, adj_delta_time));
                velocity_temp      = make_float3(__fmaf_rn(-damping, velocity_temp.x, velocity_temp.x), __fmaf_rn(-damping, velocity_temp.y, velocity_temp.y), __fmaf_rn(-damping, velocity_temp.z, velocity_temp.z));
                float gravity_step = __fmul_rn(__fmul_rn(emitter_data.part_gravity_intensity, adj_delta_time), mass);
                velocity_temp.z    = __fmaf_rn(-gravity_step, physics, velocity_temp.z);
                float3 coord       = (pt.position - params.config.min_bounds) / (params.config.max_bounds - params.config.min_bounds);
                float3 volume_size = to_float3(params.velocity.size);
                float3 findex      = coord * volume_size;
                float3 input_mask  = to_float3(0.0f);
                {
                    float velocity = length(velocity_temp);
                    if (velocity > 0.0f) velocity = log2f(velocity + 1.0f);
                    input_mask.z = velocity;
                }
                float4 forces     = sum_forces(params.queries, findex + to_float3(0.5f), 0, params.config.forces_count, params.config.time_in_seconds + fract(unpack_half(pt.size_timeoffset).y) * params.config.delta_time, input_mask);
                float3 force_step = swizzle<0, 1, 2>(forces) * adj_delta_time * physics * params.config.units_scale;
                force_step        = make_float3(__fmaf_rn(-emitter_data.part_tightness, force_step.x, force_step.x), __fmaf_rn(-emitter_data.part_tightness, force_step.y, force_step.y), __fmaf_rn(-emitter_data.part_tightness, force_step.z, force_step.z));
                velocity_temp += force_step;
                if (length(swizzle<0, 1, 2>(forces)) > emitter_data.part_unfreeze_min_particles_force) frozen = false;

                // ============================================================================
                // Resolve Collider Contacts
                // Convert the voxel overlap to particle units and add twice the particle size.
                // Positive overlap triggers contact correction. The outer band applies repulsion.
                // ============================================================================
                for (int collider_id = 0; collider_id < params.collider_count; collider_id++) {
                    Collider e               = params.colliders[collider_id];
                    float width              = 0.75f;
                    int closest              = -1;
                    float3 extra_speed       = to_float3(0.0f);
                    float dist               = collider_closest<2>(params, findex + 0.5f, collider_id, closest, extra_speed);
                    float distance_in_voxels = width - dist;
                    float distance_in_unit   = __fmaf_rn(distance_in_voxels, __frcp_rn(params.config.units_scale), __fmul_rn(unpack_half(pt.size_timeoffset).x, 2.0f));
                    if ((e.collider_active > 0.0f) && ((e.flags & ((1 << 5))) != 0)) {
                        float repulse_distance = emitter_data.part_colliders_repulsion_distance;
                        if (distance_in_unit + repulse_distance > 0) {
                            float3 collider_vel = (collider_velocity(params, findex + 0.5f, collider_id, closest) + extra_speed) * e.velocity_transfer_particle;
                            float3 normal       = collider_gradient<2>(params, findex + 0.5f, collider_id);
                            float3 target_position;
                            float3 target_velocity;
                            if ((e.flags & ((1 << 5))) != 0) {
                                // ============================================================================
                                // Separate Bounce and Slide
                                // bounce = -min(0, dot(normal, v / (|v| + 0.0001))) * normal * |v|.
                                // slide = v + bounce. Combine bounce and slide with their packed coefficients, then add gravity and collider motion.
                                // ============================================================================
                                target_position            = pt.position - ((length(velocity_temp) != 0.0f) ? particle_normalize(velocity_temp) * distance_in_unit * 1.25f : to_float3(0.0f));
                                float velocity_magnitude   = length(velocity_temp);
                                float3 normalized_velocity = velocity_temp / (velocity_magnitude + 0.0001f);
                                float dot_prod             = min(0.0f, dot(normal, normalized_velocity));
                                float3 bounce              = -dot_prod * normal * velocity_magnitude;
                                float3 slide               = velocity_temp + bounce;
                                float bounce_amount        = float((pt.packed_bounciness_sliding >> 16) & 0xFF);
                                float slide_amount         = float((pt.packed_bounciness_sliding >> 24) & 0xFF);
                                target_velocity            = make_float3(__fmul_rn(__fmaf_rn(bounce_amount, bounce.x, __fmul_rn(slide_amount, slide.x)), 1.f / 255.f), __fmul_rn(__fmaf_rn(bounce_amount, bounce.y, __fmul_rn(slide_amount, slide.y)), 1.f / 255.f), __fmul_rn(__fmaf_rn(bounce_amount, bounce.z, __fmul_rn(slide_amount, slide.z)), 1.f / 255.f));
                                target_velocity.z          = __fmaf_rn(-gravity_step, physics, target_velocity.z);
                                target_velocity += collider_vel * 0.1f;
                                if ((emitter_data.flags & (512)) != 0) frozen = false;
                                if (distance_in_unit > 0) {
                                    // ============================================================================
                                    // Perturb the Bounce Direction
                                    // Add centered noise scaled by bounce randomization and speed, then restore the speed after normalization.
                                    // ============================================================================
                                    float velen                = length(target_velocity);
                                    float3 per_particle_random = particle_bounce_noise(index_rand + 7000 + int(pt.lifetime * 4096));
                                    float amplitude            = __fmul_rn(emitter_data.part_bounce_randomization, velen);
                                    float3 to_normalize        = make_float3(__fmaf_rn(2.f, __fmul_rn(per_particle_random.x, amplitude), target_velocity.x), __fmaf_rn(2.f, __fmul_rn(per_particle_random.y, amplitude), target_velocity.y), __fmaf_rn(2.f, __fmul_rn(per_particle_random.z, amplitude), target_velocity.z));
                                    target_velocity            = velen * ((length(to_normalize) != 0.0f) ? particle_normalize(to_normalize) : to_float3(0.0f));
                                    pt.position                = target_position;
                                    velocity_temp              = target_velocity;
                                } else {
                                    float weight = min(abs(distance_in_unit) / (repulse_distance + 0.0001f), 1.0f);
                                    velocity_temp += normal * weight * emitter_data.part_colliders_repulsion_intensity;
                                }
                            }
                        }
                    }
                }

                // ============================================================================
                // Integrate Position and Update Age and Size
                // Advance by velocity * dt_adjusted plus the tightness portion of the force displacement.
                // Evaluate display size from normalized age and mark expired particles with negative lifetime.
                // ============================================================================
                float3 force_displacement = swizzle<0, 1, 2>(forces) * adj_delta_time * emitter_data.part_tightness * physics * params.config.units_scale;
                float3 displacement       = make_float3(__fmaf_rn(velocity_temp.x, adj_delta_time, force_displacement.x), __fmaf_rn(velocity_temp.y, adj_delta_time, force_displacement.y), __fmaf_rn(velocity_temp.z, adj_delta_time, force_displacement.z));
                pt.position += displacement;
                pt.current_lifetime += adj_delta_time;
                if (pt.current_lifetime >= pt.lifetime) pt.lifetime = -1;
                float clp_relative_life  = clamp(pt.current_lifetime / pt.lifetime, 0.0f, 1.0f);
                float display_size_tmp   = unpack_half(pt.size_timeoffset).x * sample_curve(params.curves, clp_relative_life, emitter_data.size_curve);
                pt.occlusion_displaysize = pack_half(make_float2(unpack_half(pt.occlusion_displaysize).x, display_size_tmp));
                if (params.config.part_trail_group > 1) {
                    switch (params.config.part_trail_type) {
                    case (1):
                        {
                            // ============================================================================
                            // Stretch the Spherical Trail Along Motion
                            // Separate each sphere sample into components parallel and perpendicular to displacement.
                            // Use stretch along the motion axis and radius across it.
                            // ============================================================================
                            float radius            = __fmul_rn(params.config.part_trail_sphere_radius, display_size_tmp);
                            float3 delta_dir        = pt.position - pt.previous_position;
                            float len_delta         = length(delta_dir);
                            float3 normal_delta_dir = delta_dir / (len_delta + 0.0001f);
                            float stretch           = radius * max(1.0f, params.config.part_trail_sphere_stretch * len_delta / radius);
                            for (int i = 1; i < params.config.part_trail_group; i++) {
                                SimulationParticle current  = params.particles[index + i];
                                float3 prev_pos             = current.position;
                                current                     = pt;
                                current.previous_position   = prev_pos;
                                float3 random_point         = fib_sphere(i, params.config.part_trail_group, 1.0f);
                                float projection            = dot(normal_delta_dir, random_point);
                                float3 projected_point      = make_float3(__fmaf_rn(-projection, normal_delta_dir.x, random_point.x), __fmaf_rn(-projection, normal_delta_dir.y, random_point.y), __fmaf_rn(-projection, normal_delta_dir.z, random_point.z));
                                float dist                  = dot(normal_delta_dir, random_point);
                                projected_point             = make_float3(__fmaf_rn(projected_point.x, radius, __fmul_rn(__fmul_rn(normal_delta_dir.x, dist), stretch)), __fmaf_rn(projected_point.y, radius, __fmul_rn(__fmul_rn(normal_delta_dir.y, dist), stretch)), __fmaf_rn(projected_point.z, radius, __fmul_rn(__fmul_rn(normal_delta_dir.z, dist), stretch)));
                                current.position            = pt.position + projected_point;
                                params.particles[index + i] = current;
                            }
                        }
                        break;
                    }
                }
            }

            // ============================================================================
            // Couple to the Fluid and Handle Domain Boundaries
            // Inside the domain, blend velocity toward the sampled flow by (1 - physics)^3.
            // Outside, the ground and other faces have separate kill, clamp, and bounce modes.
            // ============================================================================
            float3 coord             = (pt.position - params.config.min_bounds) / (params.config.max_bounds - params.config.min_bounds);
            float3 relative_position = abs(coord - to_float3(0.5f));
            if ((relative_position.x <= .5f && relative_position.y <= .5f && relative_position.z <= .5f)) {
                float4 full_sim_velocity = sample_linear(params.velocity, coord) * params.config.part_simulation_connected;
                float3 sim_velocity      = swizzle<0, 1, 2>(full_sim_velocity);
                if (length(swizzle<0, 1, 2>(sim_velocity)) > emitter_data.part_unfreeze_min_simulation_force) frozen = false;
                float simulation_weight = __fsub_rn(1.f, physics);
                simulation_weight       = __fmaf_rn(-physics, simulation_weight, simulation_weight);
                simulation_weight       = __fmaf_rn(-physics, simulation_weight, simulation_weight);
                velocity_temp           = make_float3(__fmaf_rn(simulation_weight, __fmaf_rn(sim_velocity.x, params.config.units_scale, -velocity_temp.x), velocity_temp.x), __fmaf_rn(simulation_weight, __fmaf_rn(sim_velocity.y, params.config.units_scale, -velocity_temp.y), velocity_temp.y), __fmaf_rn(simulation_weight, __fmaf_rn(sim_velocity.z, params.config.units_scale, -velocity_temp.z), velocity_temp.z));
            } else {
                if (coord.z < 0.0f) {
                    switch (emitter_data.part_ground_type) {
                    case (0): break;
                    case (1):
                        pt.lifetime = -1;
                        pt.position = make_float3(1000000, 1000000, 1000000);
                        break;
                    case (2):
                        if (current_lifetime_orig == 0) {
                            pt.lifetime = -1;
                            pt.position = make_float3(1000000, 1000000, 1000000);
                        } else {
                            pt.position.z = params.config.min_bounds.z;
                            velocity_temp = to_float3(0.0f);
                        }
                        break;
                    case (3):
                        {
                            if (current_lifetime_orig == 0) {
                                pt.lifetime = -1;
                                pt.position = make_float3(1000000, 1000000, 1000000);
                            } else {
                                pt.position.z              = params.config.min_bounds.z;
                                velocity_temp              = velocity_temp * (make_float3(((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 24) & 0xFF)), ((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 24) & 0xFF)), -((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF))));
                                float velen                = length(velocity_temp);
                                float3 per_particle_random = particle_bounce_noise(index_rand + 7000 + int(pt.lifetime * 4096));
                                float amplitude            = __fmul_rn(emitter_data.part_bounce_randomization, velen);
                                float3 noisy_velocity      = make_float3(__fmaf_rn(2.f, __fmul_rn(per_particle_random.x, amplitude), velocity_temp.x), __fmaf_rn(2.f, __fmul_rn(per_particle_random.y, amplitude), velocity_temp.y), __fmaf_rn(2.f, __fmul_rn(per_particle_random.z, amplitude), velocity_temp.z));
                                velocity_temp              = velen * particle_normalize(noisy_velocity);
                            }
                        }
                        break;
                    }
                } else {
                    switch (emitter_data.part_bound_type) {
                    case (0): break;
                    case (1):
                        pt.lifetime = -1;
                        pt.position = make_float3(1000000, 1000000, 1000000);
                        break;
                    case (2):
                        if (current_lifetime_orig == 0) {
                            pt.lifetime = -1;
                            pt.position = make_float3(1000000, 1000000, 1000000);
                        } else {
                            pt.position   = clamp(pt.position, params.config.min_bounds, params.config.max_bounds);
                            velocity_temp = to_float3(0.0f);
                        }
                        break;
                    case (3):
                        {
                            if (current_lifetime_orig == 0) {
                                pt.lifetime = -1;
                                pt.position = make_float3(1000000, 1000000, 1000000);
                            } else {
                                pt.position = clamp(pt.position, params.config.min_bounds, params.config.max_bounds);
                                if (abs(relative_position.x) > 0.5f) velocity_temp = velocity_temp * (make_float3(-((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF)), ((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF)), ((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF))));
                                if (abs(relative_position.y) > 0.5f) velocity_temp = velocity_temp * (make_float3(((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF)), -((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF)), ((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF))));
                                if (abs(relative_position.z) > 0.5f) velocity_temp = velocity_temp * (make_float3(((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF)), ((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF)), -((1.0f / 255.0f) * float((pt.packed_bounciness_sliding >> 16) & 0xFF))));
                                float velen                = length(velocity_temp);
                                float3 per_particle_random = particle_bounce_noise(index_rand + 7000 + int(pt.lifetime * 4096));
                                float amplitude            = __fmul_rn(emitter_data.part_bounce_randomization, velen);
                                float3 noisy_velocity      = make_float3(__fmaf_rn(2.f, __fmul_rn(per_particle_random.x, amplitude), velocity_temp.x), __fmaf_rn(2.f, __fmul_rn(per_particle_random.y, amplitude), velocity_temp.y), __fmaf_rn(2.f, __fmul_rn(per_particle_random.z, amplitude), velocity_temp.z));
                                velocity_temp              = velen * particle_normalize(noisy_velocity);
                            }
                        }
                        break;
                    }
                }
            }

            // ============================================================================
            // Apply the Freeze State
            // A shape mask can release a frozen particle. If still frozen, restore its previous position and velocity state.
            // Age is also restored when the emitter freezes lifetime.
            // ============================================================================
            if (frozen && ((emitter_data.flags & (1024)) != 0)) {
                float3 coord       = (pt.position - params.config.min_bounds) / (params.config.max_bounds - params.config.min_bounds);
                float3 volume_size = to_float3(params.velocity.size);
                coord              = coord * (volume_size);
                float distance     = particle_mask(params, coord, emitter_data.start_shape, emitter_data.num_shapes);
                frozen             = !(distance < 0.0f);
            }
            if (frozen) {
                pt.position          = params.particles[index].position;
                pt.previous_position = params.particles[index].previous_position;
                velocity_temp        = to_float3(swizzle<0, 1>(unpack_half(params.particles[index].velocity_xy)), unpack_half(params.particles[index].velocityz_fuel).x);
                if ((emitter_data.flags & (256)) != 0) {
                    pt.current_lifetime = params.particles[index].current_lifetime;
                    pt.lifetime         = params.particles[index].lifetime;
                }
            } else {
                unsigned int packed_data_tmp = (pt.packed_bounciness_sliding & 0xFFFF) & ~(1 << 15);
                pt.packed_bounciness_sliding = (pt.packed_bounciness_sliding & 0xFFFF0000) | packed_data_tmp;
            }
            pt.velocity_xy          = pack_half(swizzle<0, 1>(velocity_temp));
            pt.velocityz_fuel       = pack_half(make_float2(velocity_temp.z, unpack_half(pt.velocityz_fuel).y));
            params.particles[index] = pt;
        }

        // ============================================================================
        // Update Particle Trails
        // Path trails shift older samples back and interpolate folded subgroups. Sphere trails already have updated positions.
        // Both paths propagate the leader's lifetime.
        // ============================================================================
        if (params.config.part_trail_group > 1) {
            switch (params.config.part_trail_type) {
            case (0):
                {
                    SimulationParticle leader = params.particles[index];
                    int master_group_size     = params.config.part_trail_group;
                    int subgroup_size         = 1;
                    master_group_size         = max(1, params.config.part_trail_group / params.config.part_trail_folding);
                    subgroup_size             = max(1, params.config.part_trail_folding);

                    // ============================================================================
                    // Shift and Resample the Path Trail
                    // Traverse backward to preserve the source slots. Apply inertia to each shifted point.
                    // Fill folded subgroups by interpolating between neighboring points on the shifted path.
                    // ============================================================================
                    for (int i = master_group_size - 1; i > 0; i--) {
                        SimulationParticle previous_one = params.particles[index + i - 1];
                        float fraction                  = float(i) / float(master_group_size);
                        float relative_weight           = __fadd_rn(__fmaf_rn(__fmul_rn(fraction, -params.config.part_trail_inverted_ramp), 2.f, fraction), params.config.part_trail_inverted_ramp);
                        previous_one.position += to_float3(swizzle<0, 1>(unpack_half(previous_one.velocity_xy)), unpack_half(previous_one.velocityz_fuel).x) * relative_weight * params.config.part_trail_inertia * adj_delta_time;
                        params.particles[index + i] = previous_one;
                        float3 lprev_pos            = params.particles[index + min(i + 1, master_group_size - 1)].position;
                        if (i == master_group_size - 1) {
                            lprev_pos -= to_float3(swizzle<0, 1>(unpack_half(previous_one.velocity_xy)), unpack_half(previous_one.velocityz_fuel).x) * adj_delta_time;
                        }
                        float3 lnext_pos = previous_one.position;
                        for (int j = 1; j < subgroup_size; j++) {
                            float sub_pos                                       = float(j) / float(subgroup_size);
                            previous_one.position                               = mix(lprev_pos, lnext_pos, sub_pos);
                            params.particles[index + i + j * master_group_size] = previous_one;
                        }
                    }
                    for (int i = 1; i < params.config.part_trail_group; i++) {
                        params.particles[index + i].lifetime = leader.lifetime;
                    }
                    break;
                }
            case (1):
                {
                    SimulationParticle leader = params.particles[index];
                    for (int i = 1; i < params.config.part_trail_group; i++) {
                        SimulationParticle current  = params.particles[index + i];
                        current.lifetime            = leader.lifetime;
                        params.particles[index + i] = current;
                    }
                }
                break;
            }
        }
    }

    // ============================================================================
    // Compact Live Particle Groups
    // Select groups by leader lifetime, stage their contiguous slots, then write them into the live prefix.
    // ============================================================================
    __global__ void select_particles_kernel(ParticleCompactionParameters params) {
        __shared__ unsigned int indices[1024];
        __shared__ unsigned int subgroup_counts[32];
        __shared__ unsigned int global_offset;
        unsigned int thread = threadIdx.x, wave = thread / 32, lane = thread % 32;

        // ============================================================================
        // Transpose Group Candidates for the Warp Scan
        // Transpose the 1024 group candidates with shared slot = (i % 4) * 256 + i / 4.
        // Each lane then reads four entries from its warp's 128-slot segment.
        // Mark inactive groups with 0xffffffff.
        // ============================================================================
        for (unsigned int i = 0; i < 4; ++i) {
            unsigned int shared_index     = i * 256 + thread;
            unsigned int transposed_index = (shared_index % 4) * 256 + shared_index / 4;
            unsigned int source_index     = blockIdx.x * 1024 + shared_index;
            unsigned int source           = params.start + source_index * params.group_size;
            indices[transposed_index]     = source_index * params.group_size < params.capacity && params.particles[source].lifetime > 0.f ? source : 0xffffffffu;
        }
        __syncthreads();

        // ============================================================================
        // Count and Scan Live Candidates
        // Build a four-bit live mask per lane. Scan the popcounts across each warp.
        // Scan the eight warp totals in the first warp and reserve the block's global output range once.
        // ============================================================================
        unsigned int ballot = 0;
        for (unsigned int i = 0; i < 4; ++i) ballot |= unsigned(indices[wave * 128 + lane + i * 32] != 0xffffffffu) << i;
        unsigned int count = __popc(ballot), sum = count;
        for (unsigned int offset = 1; offset < 32; offset *= 2) {
            unsigned int other = __shfl_up_sync(0xffffffffu, sum, offset);
            if (lane >= offset) sum += other;
        }
        unsigned int prefix = sum - count;
        if (lane == 31) subgroup_counts[wave] = sum;
        __syncthreads();
        if (wave == 0) {
            unsigned int group_count = lane < 8 ? subgroup_counts[lane] : 0;
            unsigned int total       = group_count;
            for (unsigned int offset = 1; offset < 32; offset *= 2) {
                unsigned int other = __shfl_up_sync(0xffffffffu, total, offset);
                if (lane >= offset) total += other;
            }
            subgroup_counts[lane] = total - group_count;
            if (lane == 31) global_offset = atomicAdd(params.counters, total);
        }
        __syncthreads();

        // ============================================================================
        // Write Compact Group Indices
        // target = global_offset + warp_prefix + lane_prefix + live_count_through_i - 1.
        // ============================================================================
        for (unsigned int i = 0; i < 4; ++i) {
            unsigned int cell = indices[wave * 128 + lane + i * 32];
            if (cell != 0xffffffffu) {
                unsigned int target = global_offset + subgroup_counts[wave] + prefix + __popc((0xfu >> (3 - i)) & ballot) - 1;
                if (target < params.capacity) params.indices[target] = cell;
            }
        }
    }
    __global__ void count_particles_kernel(unsigned int* counters) { counters[1] += counters[0]; }
    __global__ void stage_particles_kernel(ParticleCompactionParameters params) {
        // ============================================================================
        // Stage Groups Outside the Live Pool
        // Copy every slot of each selected group to the scratch tail to avoid overlap during compaction.
        // ============================================================================
        unsigned int index = blockIdx.x * 256 + threadIdx.x;
        if (index >= params.capacity) return;
        if (index >= params.counters[0] * params.group_size) return;
        params.particles[params.pool_size + index] = params.particles[params.indices[index / params.group_size] + index % params.group_size];
    }
    __global__ void commit_particles_kernel(ParticleCompactionParameters params) {
        unsigned int index = blockIdx.x * 256 + threadIdx.x;
        if (index >= params.capacity) return;

        // ============================================================================
        // Commit the Compacted Window
        // destination = total_live_slots - selected_slots. Copy from scratch into that range.
        // Mark unused slots with the inactive sentinel.
        // ============================================================================
        unsigned int selected    = params.counters[0] * params.group_size;
        unsigned int total       = params.counters[1] * params.group_size;
        unsigned int destination = total - selected;
        if (params.start + index >= total) {
            params.particles[params.start + index].lifetime = -1.f;
            params.particles[params.start + index].color_xy = __float_as_uint(-1.f);
        }
        if (index >= selected) {
            params.particles[destination + index].lifetime = -1.f;
            params.particles[destination + index].color_xy = __float_as_uint(-1.f);
            return;
        }
        params.particles[destination + index] = params.particles[params.pool_size + index];
    }

    // ============================================================================
    // Pack and Scatter Injection Along Particle Paths
    // Each cell stores two packed words: velocity direction and magnitude, then four scalar or color lanes.
    // ============================================================================
    static __device__ __forceinline__ unsigned int pack_particle_injection(float4 value) {
        // ============================================================================
        // Quantize Four Signed Lanes
        // Each byte holds round(127 * clamp(value, -1, 1)) in two's complement.
        // ============================================================================
        int4 bits = make_int4(__float2int_rn(clamp(value.x, -1.f, 1.f) * 127.f), __float2int_rn(clamp(value.y, -1.f, 1.f) * 127.f), __float2int_rn(clamp(value.z, -1.f, 1.f) * 127.f), __float2int_rn(clamp(value.w, -1.f, 1.f) * 127.f));
        return (unsigned(bits.x) & 255u) | ((unsigned(bits.y) & 255u) << 8) | ((unsigned(bits.z) & 255u) << 16) | ((unsigned(bits.w) & 255u) << 24);
    }
    static __device__ __forceinline__ float4 unpack_particle_injection(unsigned int bits) { return max(make_float4(float(static_cast<signed char>(bits)), float(static_cast<signed char>(bits >> 8)), float(static_cast<signed char>(bits >> 16)), float(static_cast<signed char>(bits >> 24))) * (1.f / 127.f), to_float4(-1.f)); }
    template <bool colored_smoke>
    __global__ void scatter_particle_injection_kernel(ParticleInjectionParameters params) {
        unsigned int index = blockIdx.x * 256 + threadIdx.x;
        if (index >= params.count) return;
        SimulationParticle particle = params.particles[index];
        unsigned int flags          = particle.packed_bounciness_sliding;
        if (particle.lifetime <= 0.f || !(flags & (1u << 14)) || (flags & (1u << 15))) return;

        // ============================================================================
        // Choose Samples Along the Particle Segment
        // Estimate path length in base voxels, cap at 10, and step from current toward previous position.
        // Map each retained sample to the nearest cell. Concurrent particles store directly to the same cell words.
        // ============================================================================
        const ParticleEmitter& emitter      = params.emitters[flags & 255u];
        float steps                         = min(10.f, (length(particle.position - particle.previous_position) / (params.maximum - params.minimum).x) * params.size.x);
        float ratio                         = clamp(1.f / steps, 0.f, 1.f);
        volatile unsigned int* accumulation = params.accumulation;
        for (float i = 0.f; i < 1.f; i += ratio) {
            float3 coord    = (mix(particle.position, particle.previous_position, i) - params.minimum) / (params.maximum - params.minimum);
            float3 relative = abs(coord - .5f);
            if (relative.x >= .5f && relative.y >= .5f && relative.z >= .5f) continue;
            float3 pixel                 = clamp(coord, to_float3(0.f), to_float3(1.f)) * to_float3(params.size - 1);
            int3 cell                    = make_int3(__float2int_rn(pixel.x), __float2int_rn(pixel.y), __float2int_rn(pixel.z));
            unsigned int coordinate      = cell.x + params.size.x * (cell.y + params.size.y * cell.z);

            // ============================================================================
            // Scale Injection by Size and Lifetime
            // Use display size to scale the particle displacement and the scalar payload.
            // Evaluate the lifetime fade curves before packing. Encode density-like lanes with a fourth root.
            // ============================================================================
            float scale                  = clamp(unpack_half(particle.occlusion_displaysize).y * 10.f, 0.f, 1.f);
            float3 velocity              = (particle.position - particle.previous_position) * 60.f * scale;
            float magnitude              = length(velocity);
            float3 direction             = velocity / (magnitude + .001f);
            float life                   = clamp(particle.current_lifetime / particle.lifetime, 0.f, 1.f);
            float velocity_fade          = clamp(sample_curve(params.curves, life, emitter.curve_fade_id + 4), 0.f, 1.f);
            accumulation[2 * coordinate] = pack_particle_injection(to_float4(direction, clamp(magnitude * unpack_half(particle.temperature_velocityscale).y / 16.f * velocity_fade, -1.f, 1.f)));
            float4 components;
            if constexpr (!colored_smoke) {
                float temperature_fade = clamp(sample_curve(params.curves, life, emitter.curve_fade_id), 0.f, 1.f);
                float smoke_fade       = clamp(sample_curve(params.curves, life, emitter.curve_fade_id + 1), 0.f, 1.f);
                float fuel_fade        = clamp(sample_curve(params.curves, life, emitter.curve_fade_id + 2), 0.f, 1.f);
                float flame_fade       = clamp(sample_curve(params.curves, life, emitter.curve_fade_id + 3), 0.f, 1.f);
                float2 smoke_flames    = unpack_half(particle.smoke_flames);
                float4 injected        = make_float4(smoke_flames.x * ratio * smoke_fade, unpack_half(particle.temperature_velocityscale).x * temperature_fade / 8000.f, unpack_half(particle.velocityz_fuel).y * ratio * fuel_fade, smoke_flames.y * ratio * flame_fade) * scale;
                components             = make_float4(powf(injected.x, .25f), powf(injected.y, .25f), powf(injected.z, .25f), powf(injected.w, .25f));
            } else {
                float4 color = to_float4(unpack_half(particle.color_xy), unpack_half(particle.color_zw));
                float3 rgb   = max(to_float3(0.f), to_float3(color));
                rgb          = rgb * (1.f / (max(max(rgb.x, rgb.y), rgb.z) + .00001f));
                components   = make_float4(clamp(powf(unpack_half(particle.smoke_flames).x * color.w * ratio * scale, .25f), 0.f, 1.f), rgb.x, rgb.y, rgb.z);
            }
            accumulation[2 * coordinate + 1] = pack_particle_injection(components);
        }
    }

    // ============================================================================
    // Apply Injection to Grid Fields
    // Decode velocity once per base cell and apply its scalar payload to the base cell and its optional upscaled children.
    // ============================================================================
    template <bool colored_smoke>
    __global__ void apply_particle_injection_kernel(Fields fields, Field<Format::half4> upscaled, const unsigned int* accumulation, int upscale) {
        int3 index = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 4 + threadIdx.z);
        int3 size  = fields.velocity.size;
        if (index.x >= size.x || index.y >= size.y || index.z >= size.z) return;
        unsigned int coordinate    = index.x + size.x * (index.y + size.y * index.z);
        unsigned int velocity_bits = accumulation[2 * coordinate], component_bits = accumulation[2 * coordinate + 1];
        if (velocity_bits + component_bits == 0u) return;

        // ============================================================================
        // Decode the Cell Velocity Impulse
        // The packed xyz lanes give direction. The w lane gives magnitude scaled by 1 / 16.
        // Apply 0.1 * direction * magnitude to the velocity.
        // ============================================================================
        float4 decoded  = unpack_particle_injection(velocity_bits);
        float3 added    = to_float3(decoded) * decoded.w * 16.f;
        float4 velocity = load(fields.velocity, index);
        set_swizzle<0, 1, 2>(velocity, to_float3(velocity) + added * .1f);
        store(fields.velocity, index, velocity);

        // ============================================================================
        // Decode the Scalar or Color Payload
        // Raise smoke, fuel, and flame amounts to the fourth power. Temperature takes the maximum of the old and injected values.
        // In color mode, add smoke and blend RGB using the packed smoke weight.
        // ============================================================================
        float4 injection = unpack_particle_injection(component_bits);
        for (int z = 0; z < upscale; ++z)
            for (int y = 0; y < upscale; ++y)
                for (int x = 0; x < upscale; ++x) {
                    int3 target   = index * upscale + make_int3(x, y, z);
                    float4 values = load(upscaled, target);
                    if constexpr (!colored_smoke) {
                        float4 added = make_float4(__powf(injection.x, 4.f), 0.f, __powf(injection.z, 4.f), __powf(injection.w, 4.f));
                        values += added;
                        values.y = max(values.y, injection.y * 8000.f);
                    } else {
                        float density = values.x;
                        float add     = __powf(injection.x, 4.f);
                        values.x += add;
                        set_swizzle<1, 2, 3>(values, mix(swizzle<1, 2, 3>(values), swizzle<1, 2, 3>(injection), injection.x / (density + injection.x + .0001f)));
                    }
                    store(upscaled, target, values);
                }
        float4 values = load(fields.scalars, index);
        if constexpr (!colored_smoke) {
            float4 added = make_float4(__powf(injection.x, 4.f), 0.f, __powf(injection.z, 4.f), __powf(injection.w, 4.f));
            values += added;
            values.y = max(values.y, injection.y * 8000.f);
        } else {
            float density = values.x;
            float add     = __powf(injection.x, 4.f);
            values.x += add;
            set_swizzle<1, 2, 3>(values, mix(swizzle<1, 2, 3>(values), swizzle<1, 2, 3>(injection), injection.x / (density + injection.x + .0001f)));
        }
        store(fields.scalars, index, values);
    }

    // ============================================================================
    // Particle Pool Lifecycle
    // Inactive slots carry negative lifetime. The pool reserves a separate tail for compaction staging.
    // ============================================================================
    __global__ void initialize_particles_kernel(SimulationParticle* particles, unsigned int first, unsigned int count) {
        unsigned int index = first + blockIdx.x * 256 + threadIdx.x;
        if (index >= count) return;
        particles[index].lifetime = -1.f;
        particles[index].color_xy = __float_as_uint(-1.f);
    }
    Particles::Particles(::cuda::device_memory_pool& memory_pool, ::cuda::stream_ref execution_stream)
        : storage(execution_stream, memory_pool.as_ref()),
          indices(execution_stream, memory_pool.as_ref()),
          counters(::cuda::make_buffer<unsigned int>(execution_stream, memory_pool.as_ref(), 3, ::cuda::no_init)),
          emitters(execution_stream, memory_pool.as_ref()),
          shape_storage(execution_stream, memory_pool.as_ref()),
          accumulation(execution_stream, memory_pool.as_ref()),
          pool(memory_pool),
          stream(execution_stream) {
        reset();
    }
    void Particles::reset() {
        source_states.clear();
        next_window = window_count = total_born = 0;
        spawn_cursor                            = window_size;
        previous_group                          = 1;
        cudaMemsetAsync(counters.data(), 0, counters.size() * sizeof(unsigned int), stream.get());
        if (capacity) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((capacity + 255) / 256)), ::cuda::block_dims<256>()), initialize_particles_kernel, storage.data(), 0u, capacity);
    }
    void Particles::upload_gradients(int2 size, ::cuda::std::span<const float4> values) {
        // ============================================================================
        // Upload Layered Particle Gradients
        // Synchronize before replacing an in-use gradient array. Copy size.x samples into each of size.y layers.
        // Wait for the host span to be consumed before returning.
        // ============================================================================
        if (gradients.size.x != size.x || gradients.size.y != size.y) {
            stream.sync();
            gradients = create_field<Format::float4>(gradient_storage, make_int3(size.x, size.y, 1), false, true);
        }
        cudaMemcpy3DParms copy{};
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<float4*>(values.data()), size.x * sizeof(float4), size.x, 1);
        copy.dstArray = gradient_storage.array;
        copy.extent   = make_cudaExtent(size.x, 1, size.y);
        copy.kind     = cudaMemcpyHostToDevice;
        cudaMemcpy3DAsync(&copy, stream.get());
        stream.sync();
    }

    // ============================================================================
    // Upload Emitters and Inject Volume
    // Upload the current emitter descriptors. Scatter existing particles into the solver fields before particle dynamics.
    // ============================================================================
    void Particles::inject_volume(Grid& grid, const Scene& scene, bool colored_smoke, bool fast_upscaler) {
        if (!enabled) return;
        std::vector<ParticleEmitter> descriptors;
        descriptors.reserve(sources.size());
        for (const auto& source : sources) descriptors.push_back(source.physics);
        if (descriptors.size() > emitters.size()) emitters = ::cuda::make_buffer<ParticleEmitter>(stream, pool.as_ref(), descriptors.size(), ::cuda::no_init);
        if (!descriptors.empty()) ::cuda::copy_bytes(stream, ::cuda::std::span(descriptors.data(), descriptors.size()), ::cuda::std::span(emitters.data(), descriptors.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
        if (inject && capacity) {
            std::size_t words = std::size_t(grid.size.x) * grid.size.y * grid.size.z * 2;
            if (accumulation.size() != words) accumulation = ::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), words, ::cuda::no_init);
            inject_particles({storage.data(), emitters.data(), accumulation.data(), capacity, minimum, maximum, grid.size, colored_smoke, scene.curves}, grid, fast_upscaler, stream);
        }
    }
    void Particles::advance(Grid& grid, const Scene& scene, float fps, float voxel_size, float time) {
        if (!enabled) return;

        // ============================================================================
        // Count Births and Reserve Pool Capacity
        // Carry fractional births between steps and add burst particles on the rising edge.
        // Retain existing slots when resizing and allocate an extra window for compaction staging.
        // ============================================================================
        unsigned int group = dynamics.part_trail_group;

        // ============================================================================
        // Reuse Slots After a Compaction Sweep
        // After the final window, the accumulated live-group count gives the next spawn offset.
        // ============================================================================
        if (capacity > window_size && next_window >= window_count && window_count) {
            unsigned int alive;
            cudaMemcpyAsync(&alive, counters.data() + 1, sizeof(alive), cudaMemcpyDeviceToHost, stream.get());
            stream.sync();
            spawn_cursor = window_size + alive * previous_group;
        }
        std::vector<unsigned int> births(sources.size());
        if (source_states.size() < sources.size()) source_states.resize(sources.size());
        unsigned int count = 0;
        for (std::size_t i = 0; i < sources.size(); ++i) {
            const auto& source = sources[i];
            auto& state        = source_states[i];
            double accumulated = state.fraction + static_cast<double>(source.active ? source.rate / fps : 0.f);
            births[i]          = static_cast<unsigned int>(std::floor(accumulated));
            state.fraction     = accumulated - births[i];
            if (source.burst && !state.burst) births[i] += static_cast<unsigned int>(source.burst_size);
            state.burst = source.burst;
            count += births[i];
        }
        unsigned int first = spawn_cursor;
        spawn_cursor += count;
        total_born += count;
        unsigned int required = std::max(window_size, std::min(0x14ef44bu, std::bit_ceil(spawn_cursor + 2 * count)));
        bool resized          = required != capacity;
        if (resized) {
            window_size = std::max(65536u, required / 64);
            auto next   = ::cuda::make_buffer<SimulationParticle>(stream, pool.as_ref(), required + window_size, ::cuda::no_init);
            cudaMemsetAsync(next.data(), 0, next.size() * sizeof(SimulationParticle), stream.get());
            auto copied = std::min(capacity, required);
            if (copied) cudaMemcpyAsync(next.data(), storage.data(), copied * sizeof(SimulationParticle), cudaMemcpyDeviceToDevice, stream.get());
            if (copied < required) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((required - copied + 255) / 256)), ::cuda::block_dims<256>()), initialize_particles_kernel, next.data(), copied, required);
            storage  = std::move(next);
            capacity = required;
            indices  = ::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), window_size, ::cuda::no_init);
        }

        // ============================================================================
        // Upload Shapes and Spawn Particles
        // Upload the particle shape descriptors, then launch the per-emitter spawn intervals with shared scene queries.
        // ============================================================================
        if (shapes.size() > shape_storage.size()) shape_storage = ::cuda::make_buffer<DistanceOp>(stream, pool.as_ref(), shapes.size(), ::cuda::no_init);
        if (!shapes.empty()) ::cuda::copy_bytes(stream, ::cuda::std::span(shapes.data(), shapes.size()), ::cuda::std::span(shape_storage.data(), shapes.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
        SceneQueries queries;
        queries.shape_ops = scene.emission_storage.data();
        queries.forces    = scene.force_storage.data();
        queries.particles = scene.particle_storage.data();
        queries.time      = time;
        for (std::size_t i = 0; i < sources.size(); ++i) {
            if (births[i]) {
                ParticleSpawnParameters params;
                params.config                              = sources[i].spawn;
                params.config.part_trail_group             = group;
                params.config.pool_size                    = capacity;
                params.config.emission_count               = births[i];
                params.config.new_particles_infinite       = total_born;
                params.config.new_particles_emission_start = first;
                params.config.new_particles_emission_end   = first + births[i] - 1;
                params.config.emitter_index                = static_cast<int>(i);
                params.config.min_bounds                   = minimum;
                params.config.max_bounds                   = maximum;
                params.config.time_in_seconds              = time;
                params.config.units_scale                  = voxel_size * 100.f;
                params.particles                           = storage.data();
                params.counter                             = counters.data() + 2;
                params.queries                             = queries;
                params.queries.shape_ops                   = shape_storage.data();
                params.velocity                            = grid.next.velocity;
                params.curves                              = scene.curves;
                params.gradients                           = gradients.linear;
                params.gradient_flags                      = gradient_flags;
                spawn_particles(params, stream);
                first = params.config.new_particles_emission_end;
            }
        }

        // ============================================================================
        // Compact the Active Pool Window
        // Compact one window per step for large pools. Accumulate live counts across the sweep.
        // Small pools compact in a single pass.
        // ============================================================================
        if (capacity > window_size) {
            if (resized || previous_group != group || next_window >= window_count) {
                next_window    = 0;
                window_count   = std::min(64u, (capacity + window_size - 1) / window_size);
                previous_group = group;
            }
            if (next_window == 0) cudaMemsetAsync(counters.data() + 1, 0, sizeof(unsigned int), stream.get());
            unsigned int start = next_window * window_size;
            compact_particles({storage.data(), indices.data(), counters.data(), std::min(window_size, capacity - start), start, capacity, group}, stream);
            spawn_cursor = std::max(spawn_cursor, (++next_window) * window_size);
        } else {
            window_count = next_window = 0;
            previous_group             = group;
            cudaMemsetAsync(counters.data() + 1, 0, sizeof(unsigned int), stream.get());
            compact_particles({storage.data(), indices.data(), counters.data(), capacity, 0, capacity, group}, stream);
        }

        // ============================================================================
        // Advance Dynamics with Scene Inputs
        // Use the projected velocity and current colliders, particle forces, and curves to update the active slots.
        // ============================================================================
        ParticleDynamicsParameters params;
        params.config                 = dynamics;
        params.config.min_bounds      = minimum;
        params.config.max_bounds      = maximum;
        params.config.delta_time      = 1.f / fps;
        params.config.units_scale     = voxel_size * 100.f;
        params.config.time_in_seconds = time;
        params.config.forces_count    = static_cast<int>(scene.particle_forces.size());
        params.particles              = storage.data();
        params.emitters               = emitters.data();
        params.particle_shapes        = shape_storage.data();
        params.collision_shapes       = scene.collision_storage.data();
        std::copy(scene.colliders.begin(), scene.colliders.end(), params.colliders);
        params.collider_count = scene.collider_count;
        params.count          = capacity;
        params.queries        = queries;
        params.queries.forces = scene.particle_force_storage.data();
        params.velocity       = grid.next.velocity;
        params.curves         = scene.curves;
        update_particles(params, stream);
    }

    void Particles::spawn_particles(const ParticleSpawnParameters& params, ::cuda::stream_ref stream) {
        unsigned int groups = (params.config.new_particles_emission_end / params.config.part_trail_group + 256) / 256;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3(groups)), ::cuda::block_dims<256>()), spawn_particles_kernel, params);
    }
    void Particles::update_particles(const ParticleDynamicsParameters& params, ::cuda::stream_ref stream) {
        unsigned int groups = (params.count / params.config.part_trail_group + 255u) / 256u;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3(groups)), ::cuda::block_dims<256>()), update_particles_kernel, params);
    }
    void Particles::compact_particles(const ParticleCompactionParameters& params, ::cuda::stream_ref stream) {
        // ============================================================================
        // Order the Compaction Passes
        // Reset the per-window count, select and count live groups, then stage before committing.
        // ============================================================================
        cudaMemsetAsync(params.counters, 0, sizeof(unsigned int), stream.get());
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((params.capacity / params.group_size + 1023) / 1024)), ::cuda::block_dims<256>()), select_particles_kernel, params);
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims<1>(), ::cuda::block_dims<1>()), count_particles_kernel, params.counters);
        auto config = ::cuda::make_config(::cuda::grid_dims(dim3((params.capacity + 255) / 256)), ::cuda::block_dims<256>());
        ::cuda::launch(stream, config, stage_particles_kernel, params);
        ::cuda::launch(stream, config, commit_particles_kernel, params);
    }
    void Particles::inject_particles(const ParticleInjectionParameters& params, Grid& grid, bool fast_upscaler, ::cuda::stream_ref stream) {
        // ============================================================================
        // Dispatch Scatter Before Grid Injection
        // Clear the two-word cell buffer, scatter paths, then consume it on the same stream.
        // ============================================================================
        cudaMemsetAsync(params.accumulation, 0, std::size_t(params.size.x) * params.size.y * params.size.z * 2 * sizeof(unsigned int), stream.get());
        auto scatter = ::cuda::make_config(::cuda::grid_dims(dim3((params.count + 255u) / 256u)), ::cuda::block_dims<256>());
        auto apply   = ::cuda::make_config(::cuda::grid_dims(dim3((params.size.x + 7) / 8, (params.size.y + 7) / 8, (params.size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>());
        Fields fields{grid.next.velocity, grid.state.scalars};
        int upscale = fast_upscaler ? 1 : grid.upscale;
        if (params.colored_smoke) {
            ::cuda::launch(stream, scatter, scatter_particle_injection_kernel<true>, params);
            ::cuda::launch(stream, apply, apply_particle_injection_kernel<true>, fields, grid.upscaled_scalars[0], params.accumulation, upscale > 1 ? upscale : 0);
        } else {
            ::cuda::launch(stream, scatter, scatter_particle_injection_kernel<false>, params);
            ::cuda::launch(stream, apply, apply_particle_injection_kernel<false>, fields, grid.upscaled_scalars[0], params.accumulation, upscale > 1 ? upscale : 0);
        }
    }
}
