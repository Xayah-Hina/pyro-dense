/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#include "runtime.cuh"
#include "volume_process.cuh"
#include <algorithm>
#include <cuda/algorithm>
#include <cuda/launch>
#include <math.cuh>
#include <scene_device.cuh>
namespace pyro::volume_kernels {
    struct OutputParameters {
        Field<Format::half4> x_input{};
        Field<Format::half4> velocity_input{};
        Field<Format::half4> x_output{};
        Field<Format::float1> curves_texture{};
        const DistanceOp* ops_masks{};
        const Particle* part{};
        float dt{};
        float time_in_seconds{};
        float upscale{1.f};
        editor::OutputConfig config;

        __device__ __forceinline__ float shape_distance(float3 p, DistanceOp op, float3& extra_speed) const;
        __device__ __forceinline__ float mask_distance(float3 p) const;
        __device__ __forceinline__ float modulation_noise(int3 index, int i) const;
        __device__ __forceinline__ float4 sample_input_tricubic(float3 uvw, float3 resolution) const;
    };

    // ============================================================================
    // Output Mask Shape Queries
    // The shape stack returns a signed distance in base-grid units.
    // ============================================================================
    static __device__ const Matrix3 mask_random_helper_rotation = Matrix3(0.00f, 0.80f, 0.60f, -0.80f, 0.36f, -0.48f, -0.60f, -0.48f, 0.64f);
    __device__ __forceinline__ float OutputParameters::shape_distance(float3 p, DistanceOp op, float3& extra_speed) const {
        // ============================================================================
        // Evaluate an Output Mask Primitive
        // Transform analytic shapes into local space. Particle-derived distances use grid space.
        // Scale the final distance back into grid units.
        // ============================================================================
        extra_speed = to_float3(0.0f);
        float4 size = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
        if ((op.type != 13) && (op.type != 14) && (op.type != 17)) {
            p -= op.pos;
            p /= op.scale;
            p = qrot(p, qconj(op.rot));
        }
        float dist = 10000.0f;
        if (op.type == 0) {
            dist = signed_distance_sphere(p, size.x);
        } else if (op.type == 1) {
            dist = signed_distance_box(p, 0.5f * to_float3(size));
        } else if (op.type == 2) {
            dist = signed_distance_box(p, 0.5f * (to_float3(size) - size.w * 1.4142135623731f)) - size.w;
        } else if (op.type == 3) {
            dist = signed_distance_capsule(p, make_float3(0, 0, -0.5f * size.x), make_float3(0, 0, 0.5f * size.x), size.y);
        } else if (op.type == 4) {
            dist = signed_distance_torus(p, to_float2(size));
        } else if (op.type == 5) {
            dist = signed_distance_cylinder(p, to_float2(size));
        } else if (op.type == 6) {
            dist = signed_distance_cylinder(p, to_float2(size) - size.w) - size.w;
        } else if (op.type == 7) {
            dist = signed_distance_tube(p, to_float2(size), size.z, size.w);
        } else if (op.type == 8) {
            dist = signed_distance_capped_cone(p, size.x, size.y, size.z);
        } else if (op.type == 9) {
            dist = signed_distance_rounded_cone(p, size.x, size.y, size.z);
        } else if (op.type == 10) {
            dist = signed_distance_ellipsoid(p, to_float3(size));
        } else if (op.type == 11) {
            dist = signed_distance_cutsphere(p, size.x, 0.0f);
        } else if (op.type == 12) {
            dist = signed_distance_spiral(p, size.x, max(0.01f, size.y), size.z, size.w);
        } else if (op.type == 13) {
            dist = distance_particles_with_velocity(part, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed);
            extra_speed *= op.params[5];
        } else if (op.type == 14) {
            dist = distance_particle_capsules_with_velocity(part, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed, op.params[6]);
            extra_speed *= op.params[5];
        } else if (op.type == 17) {
            dist = distance_particle_impacts(part, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
            extra_speed *= op.params[5];
        } else if (op.type == 22) {
            float dist1 = signed_distance_cylinder(p, to_float2(size));
            float dist2 = signed_distance_cylinder(p, make_float2(size.x - size.z, size.y + 5.0f));
            dist        = max(-dist2, dist1);
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 23) {
            float dist1_2 = signed_distance_sphere(p, size.x);
            float dist2_2 = signed_distance_sphere(p, size.x - size.z);
            dist          = max(-dist2_2, dist1_2);
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        }
        if (op.type == 20) {
            dist = signed_distance_sphere(p, size.x);
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 21) {
            dist = signed_distance_cylinder(p, to_float2(size));
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 24) {
            dist = signed_distance_rounded_cone(p - make_float3(0.0f, 0.0f, size.x * 0.05f), size.y, 0.0f, size.x * 0.95f);
            if (dist < 0.0f) {
                extra_speed = make_float3(0.0f, 0.0f, 1.0f) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 15) {
            unsigned int packed_float = __float_as_uint(op.params[0]);
            unsigned int seed         = packed_float & 0xFFFF;
            unsigned int octaves      = (packed_float >> 24);
            float lacunarity          = op.params[1];
            float gain                = op.params[2];
            float amplitude           = op.params[3];
            float bias                = op.params[4];
            float frequency           = 1.0f;
            dist                      = 0.0f;
            float anim_time           = time_in_seconds * op.params[5];
            float phase               = 1.0f;
            for (unsigned int i = 0; i < octaves; i++) {
                p       = mask_random_helper_rotation * p;
                float n = noise_in4_d_out1_d(to_float4(frequency * p, float(seed) + anim_time * phase), false);
                dist    = __fadd_rn(dist, __fmaf_rn(__fmul_rn(n, amplitude), 2.f, -amplitude));
                frequency *= lacunarity;
                amplitude *= gain;
                phase -= 0.01f;
            }
            dist += bias;
        }
        return dist * op.scale;
    }
    __device__ __forceinline__ float OutputParameters::mask_distance(float3 p) const {
        // ============================================================================
        // Reduce the Mask Shape Stack
        // Primitives push a distance. Modifiers update the top entry. Blends reduce the top two entries.
        // ============================================================================
        float3 extra_speed;
        float stack_dist[2];
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;
        for (int i = config.start_shapes; i < config.start_shapes + config.num_shapes; i++) {
            DistanceOp op = ops_masks[i];
            if (op.type < 99) {
                float dist            = shape_distance(p, op, extra_speed);
                dist                  = __fadd_rn(__fmaf_rn(-1.0f, 1000.0f, dist), 1000.0f);
                stack_dist[stack_len] = dist;
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist           = stack_dist[stack_len - 1];
                float dist_2              = signed_distance_distance_op_modifier(p, op, orig_dist, extra_speed);
                stack_dist[stack_len - 1] = dist_2;
            } else if (op.type < 299) {
                float orig_dist0          = stack_dist[stack_len - 2];
                float orig_dist1          = stack_dist[stack_len - 1];
                float dist_3              = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                stack_dist[stack_len - 2] = dist_3;
                stack_len--;
            }
        }
        if (stack_len == 0) return dist_all;
        dist_all = stack_dist[0];
        return dist_all;
    }

    // ============================================================================
    // Noise Modulation
    // Evaluate each octave through its curve, then multiply the centered octave factors.
    // ============================================================================
    __device__ __forceinline__ float OutputParameters::modulation_noise(int3 index, int i) const {
        float3 uvwadv      = to_float3(0.0f);
        float3 coordinates = to_float3(config.modulation_noise_position[i]) + ((mix(to_float3(index), (uvwadv * 4096.0f - to_float3(1024.0f)), swizzle<0, 0, 0>(component(config.modulation_noise_adv, i)))) / upscale);
        float time_offset  = (float(component(config.modulation_noise_seed, i) & 0xFFFF));
        float frequency    = 1.0f;
        float amplitude    = 1.0f;
        int octaves        = component(config.modulation_noise_octaves, i);
        float phase        = 1.0f;
        float noise        = 1.0f;

        // ============================================================================
        // Compose Noise Octaves
        // noise *= 1 + amplitude * (2 * curve(sample) - 1), starting at 1.
        // Rotate and translate the sample coordinates between octaves. Scale frequency and amplitude independently.
        // ============================================================================
        for (float oi = 0; oi < octaves; oi++) {
            coordinates     = mask_random_helper_rotation * coordinates;
            float new_value = noise_in4_d_out1_d(to_float4(coordinates * frequency * component(config.modulation_noise_size, i), (time_offset + time_in_seconds * phase) * component(config.modulation_noise_speed, i) * frequency), false);
            float curve     = sample_curve(curves_texture, clamp(new_value, 0.0f, 1.0f), component(config.modulation_per_octave_ramp, i));
            new_value       = __fmaf_rn(__fmul_rn(curve, amplitude), 2.f, -amplitude);
            noise           = __fmaf_rn(noise, new_value, noise);
            amplitude *= component(config.modulation_noise_gain, i);
            frequency *= component(config.modulation_noise_lacunarity, i);
            phase -= 0.01f;
            coordinates += make_float3(10.0f, -8.0f, 6.0f);
        }
        noise *= 0.5f;
        return noise;
    }

    // ============================================================================
    // Tricubic Upscaling
    // Evaluate a separable cubic B-spline using two trilinear sample positions per axis.
    // ============================================================================
    __device__ __forceinline__ float4 OutputParameters::sample_input_tricubic(float3 uvw, float3 resolution) const {
        // ============================================================================
        // Locate the Spline Stencil
        // grid = uvw * resolution - 0.5. The four texels per axis are floor(grid) + {-1, 0, 1, 2}.
        // ============================================================================
        float3 inverse     = 1.f / resolution;
        float3 grid        = make_float3(__fmaf_rn(uvw.x, resolution.x, -.5f), __fmaf_rn(uvw.y, resolution.y, -.5f), __fmaf_rn(uvw.z, resolution.z, -.5f));
        float3 index       = floor(grid);
        float3 fraction    = grid - index;
        float3 one         = 1.f - fraction;
        float3 one_squared = one * one;
        float3 squared     = fraction * fraction;

        // ============================================================================
        // Combine Adjacent Spline Weights
        // For t = fraction and u = 1 - t, the weights in increasing texel order are:
        // w0 = u^3 / 6, w1 = 2/3 - t^2 * (2 - t) / 2.
        // w2 = 2/3 - u^2 * (2 - u) / 2, w3 = t^3 / 6.
        // g0 = w0 + w1 and g1 = w2 + w3.
        // h0 = index - 0.5 + w1 / g0 and h1 = index + 1.5 + w3 / g1 in texture space.
        // ============================================================================
        float3 g0, g1, h0, h1;
#pragma unroll
        for (int i = 0; i < 3; ++i) {
            float w1         = __fmaf_rn(-.5f, __fmul_rn(component(squared, i), 2.f - component(fraction, i)), 2.f / 3.f);
            float w3         = __fmul_rn(1.f / 6.f, __fmul_rn(component(squared, i), component(fraction, i)));
            component(g0, i) = __fmaf_rn(__fmul_rn(component(one_squared, i), component(one, i)), 1.f / 6.f, w1);
            component(g1, i) = __fadd_rn(__fmaf_rn(-.5f, __fmul_rn(component(one_squared, i), 2.f - component(one, i)), w3), 2.f / 3.f);
            component(h0, i) = __fadd_rn(__fmaf_rn(w1, native_reciprocal(component(g0, i)), component(index, i)), -.5f);
            component(h1, i) = __fadd_rn(__fmaf_rn(w3, native_reciprocal(component(g1, i)), component(index, i)), 1.5f);
        }

        // ============================================================================
        // Recombine the Eight Trilinear Samples
        // Sample all combinations of h0 and h1, then blend along Y, X, and Z using g0 and g1.
        // ============================================================================
        float4 v000 = sample_linear(x_input, h0 * inverse);
        float4 v111 = sample_linear(x_input, h1 * inverse);
        float4 v100 = sample_linear(x_input, make_float3(h1.x, h0.y, h0.z) * inverse);
        float4 v011 = sample_linear(x_input, make_float3(h0.x, h1.y, h1.z) * inverse);
        float4 v010 = sample_linear(x_input, make_float3(h0.x, h1.y, h0.z) * inverse);
        float4 v101 = sample_linear(x_input, make_float3(h1.x, h0.y, h1.z) * inverse);
        float4 v110 = sample_linear(x_input, make_float3(h1.x, h1.y, h0.z) * inverse);
        float4 v001 = sample_linear(x_input, make_float3(h0.x, h0.y, h1.z) * inverse);
        v000        = mix(v010, v000, g0.y);
        v100        = mix(v110, v100, g0.y);
        v001        = mix(v011, v001, g0.y);
        v101        = mix(v111, v101, g0.y);
        v000        = mix(v100, v000, g0.x);
        v001        = mix(v101, v001, g0.x);
        return mix(v001, v000, g0.z);
    }

    // ============================================================================
    // Volume Output Kernel
    // Read a scalar sample, apply the selected filter and ordered modulation, then write the display field.
    // ============================================================================
    template <bool fast_upscaling>
    __global__ void mask(OutputParameters params) {
        float3 volume_size          = to_float3(params.x_input.size);
        float3 original_volume_size = volume_size;
        int3 index                  = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float3 uvw;
        float4 val;

        // ============================================================================
        // Choose the Scalar Sampling Grid
        // Fast upscaling reconstructs from the base field. The regular path reads the supplied grid directly.
        // ============================================================================
        if constexpr (fast_upscaling) {
            volume_size *= params.upscale;
            uvw = (to_float3(index) + .5f * params.upscale) / volume_size;
            val = params.sample_input_tricubic(uvw, original_volume_size);
        } else {
            original_volume_size = volume_size / params.upscale;
            uvw                  = (to_float3(index) + .5f) / volume_size;
            val                  = load(params.x_input, index);
        }
        float4 pre_processed_val = val;
        switch (params.config.volume_post_process) {
        case 0: break;

        // ============================================================================
        // Motion Blur
        // Sample eight pairs along opposite velocity offsets plus the center.
        // Blend the box, neighbor maximum, and Gaussian responses in that order.
        // ============================================================================
        case 1:
            {
                float gaussian[9]      = {0.08745f, 0.085724f, 0.080748f, 0.073088f, 0.06357f, 0.05313f, 0.042669f, 0.032928f, 0.024418f};
                float count            = 8;
                float weight           = 1.0f / (1 + 2 * count);
                float4 sumval          = val;
                float4 sumval_weighted = make_float4(__fmul_rn(val.x, gaussian[0]), __fmul_rn(val.y, gaussian[0]), __fmul_rn(val.z, gaussian[0]), __fmul_rn(val.w, gaussian[0]));
                float4 maxval          = to_float4(0.0f);
                float3 velocity        = to_float3(sample_linear(params.velocity_input, uvw)) * params.config.motionblur_intensity;
                velocity *= 1.0f / 17.0f;
                for (int i = 1; i < count + 1; i++) {
                    float4 val1     = sample_linear(params.x_input, uvw + params.dt * velocity * float(i));
                    float4 val2     = sample_linear(params.x_input, uvw - params.dt * velocity * float(i));
                    float4 pair     = val1 + val2;
                    sumval_weighted = make_float4(__fmaf_rn(pair.x, gaussian[i], sumval_weighted.x), __fmaf_rn(pair.y, gaussian[i], sumval_weighted.y), __fmaf_rn(pair.z, gaussian[i], sumval_weighted.z), __fmaf_rn(pair.w, gaussian[i], sumval_weighted.w));
                    sumval += val1 + val2;
                    maxval = max(max(maxval, val1), val2);
                }
                val = mix(val, sumval * weight, params.config.weight_box);
                val = mix(val, maxval, params.config.weight_max);
                val = mix(val, sumval_weighted, params.config.weight_gaussian);
            }
            break;

        // ============================================================================
        // Sharpening
        // Blend toward a normalized blur and clamp to zero. A negative blend weight sharpens.
        // Fast upscaling uses a 27-tap stencil. The regular path uses six off-axis taps and the center.
        // ============================================================================
        case 2:
            if constexpr (fast_upscaling) {
                float3 pixel_size = 2.0f / original_volume_size;
                float4 blurred    = val * 3.0f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, 0, 0)) * 2.25f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, 0, 0)) * 2.25f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, pixel_size.y, 0)) * 2.25f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, -pixel_size.y, 0)) * 2.25f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, 0, pixel_size.z)) * 2.25f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, 0, -pixel_size.z)) * 2.25f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, 0, pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, 0, pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, pixel_size.y, pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, -pixel_size.y, pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, pixel_size.y, 0)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, pixel_size.y, 0)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, -pixel_size.y, 0)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, -pixel_size.y, 0)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, 0, -pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, 0, -pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, pixel_size.y, -pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(0, -pixel_size.y, -pixel_size.z)) * 1.5f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, pixel_size.y, pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, pixel_size.y, pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, -pixel_size.y, pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, -pixel_size.y, pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, pixel_size.y, -pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, pixel_size.y, -pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(pixel_size.x, -pixel_size.y, -pixel_size.z)) * .75f;
                blurred += sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, -pixel_size.y, -pixel_size.z)) * .75f;
                blurred /= (0.75f * 8 + 1.5f * 12 + 6 * 2.25f + 3.0f);
                val = max(to_float4(0.f), mix(val, blurred, params.config.weight_sharpen));
            } else {
                {
                    float3 pixel_size = 1.0f / original_volume_size;
                    float3 coords     = make_float3(1.41f, 1.168f, 1.168f) * pixel_size;
                    float4 blurred    = val * 3.4641f;
                    blurred += sample_linear(params.x_input, uvw + make_float3(coords.x, coords.y, coords.z)) * 1.91f;
                    blurred += sample_linear(params.x_input, uvw + make_float3(-coords.x, -coords.y, -coords.z)) * 1.91f;
                    blurred += sample_linear(params.x_input, uvw + make_float3(-coords.y, coords.x, coords.z)) * 1.91f;
                    blurred += sample_linear(params.x_input, uvw + make_float3(coords.y, -coords.x, -coords.z)) * 1.91f;
                    blurred += sample_linear(params.x_input, uvw + make_float3(coords.z, -coords.y, coords.x)) * 1.91f;
                    blurred += sample_linear(params.x_input, uvw + make_float3(-coords.z, coords.y, -coords.x)) * 1.91f;
                    blurred /= (3.4641f + 6.0f * 1.91f);
                    val = max(to_float4(0.0f), mix(val, blurred, params.config.weight_sharpen / params.upscale));
                }
            }
            break;

        // ============================================================================
        // Dilation
        // Take a per-channel neighborhood maximum and blend it with the center value.
        // The regular path attenuates farther taps according to softness.
        // ============================================================================
        case 3:
            {
                float4 mval         = val;
                float3 pixel_size_2 = 1.0f / volume_size;
                if constexpr (fast_upscaling) {
                    for (float3 offset : {make_float3(1.0575f, .876f, .876f), make_float3(1.76249993f, 1.46000004f, 1.46000004f)}) {
                        float3 coordinates = offset * pixel_size_2;
                        mval               = max(mval, params.sample_input_tricubic(uvw + coordinates, original_volume_size));
                        mval               = max(mval, params.sample_input_tricubic(uvw - coordinates, original_volume_size));
                        mval               = max(mval, params.sample_input_tricubic(uvw + make_float3(-coordinates.y, coordinates.x, coordinates.z), original_volume_size));
                        mval               = max(mval, params.sample_input_tricubic(uvw + make_float3(coordinates.y, -coordinates.x, -coordinates.z), original_volume_size));
                        mval               = max(mval, params.sample_input_tricubic(uvw + make_float3(coordinates.z, -coordinates.y, coordinates.x), original_volume_size));
                        mval               = max(mval, params.sample_input_tricubic(uvw + make_float3(-coordinates.z, coordinates.y, -coordinates.x), original_volume_size));
                    }
                } else {
                    float weight_diag    = max(0, mix(1.0f, .75f, params.config.dilate_softness));
                    float weight_n_neigh = max(0, mix(1.0f, .5f, params.config.dilate_softness));
                    mval                 = max(mval, load(params.x_input, index + make_int3(1, 0, 0)));
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, 1, 0)));
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, -1, 0)));
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, 0, 1)));
                    mval                 = max(mval, load(params.x_input, index + make_int3(-1, 0, 0)));
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, 0, -1)));
                    mval                 = max(mval, load(params.x_input, index + make_int3(1, 1, 1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(-1, 1, 1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(1, -1, 1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(-1, -1, 1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(1, 1, -1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(-1, 1, -1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(1, -1, -1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(-1, -1, -1)) * weight_diag);
                    mval                 = max(mval, load(params.x_input, index + make_int3(2, 0, 0)) * weight_n_neigh);
                    mval                 = max(mval, load(params.x_input, index + make_int3(-2, 0, 0)) * weight_n_neigh);
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, 2, 0)) * weight_n_neigh);
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, -2, 0)) * weight_n_neigh);
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, 0, 2)) * weight_n_neigh);
                    mval                 = max(mval, load(params.x_input, index + make_int3(0, 0, -2)) * weight_n_neigh);
                }
                val = max(mix(val, mval, params.config.weight_dilate), to_float4(0.0f));
            }
            break;
        }

        // ============================================================================
        // Build Border and Shape Masks
        // Multiply six linear face ramps and raise the result to border_mask_ramp.
        // The separate shape mask maps signed distance from +10 to -10 onto [0, 1].
        // ============================================================================
        float4 mask = to_float4(1.0f);
        {
            const float epsilon_thickness = 0.01f;
            float thickness               = epsilon_thickness;
            float local_mask              = 1.0f;
            thickness                     = params.config.x_minus_width + epsilon_thickness;
            local_mask *= clamp((uvw.x - params.config.x_minus_border) / thickness, 0.f, 1.f);
            thickness = params.config.y_minus_width + epsilon_thickness;
            local_mask *= clamp((uvw.y - params.config.y_minus_border) / thickness, 0.f, 1.f);
            thickness = params.config.z_minus_width + epsilon_thickness;
            local_mask *= clamp((uvw.z - params.config.z_minus_border) / thickness, 0.f, 1.f);
            thickness           = params.config.x_plus_width + epsilon_thickness;
            float inverse_width = native_reciprocal(thickness);
            local_mask *= clamp(__fmaf_rn(-uvw.x - params.config.x_plus_border, inverse_width, inverse_width), 0.f, 1.f);
            thickness     = params.config.y_plus_width + epsilon_thickness;
            inverse_width = native_reciprocal(thickness);
            local_mask *= clamp(__fmaf_rn(-uvw.y - params.config.y_plus_border, inverse_width, inverse_width), 0.f, 1.f);
            thickness     = params.config.z_plus_width + epsilon_thickness;
            inverse_width = native_reciprocal(thickness);
            local_mask *= clamp(__fmaf_rn(-uvw.z - params.config.z_plus_border, inverse_width, inverse_width), 0.f, 1.f);
            mask = swizzle<0, 0, 0, 0>(pow(local_mask, params.config.border_mask_ramp));
        }
        float modulation_mask = 1.0f;
        int3 sindex           = to_int3((to_float3(index) + to_float3(0.5f)) / params.upscale);
        if (params.config.num_shapes > 0) {
            float sd_fmask = params.mask_distance(to_float3(sindex));
            modulation_mask *= clamp((sd_fmask - 10.0f) / -20.0f, 0.0f, 1.0f);
        }
        mask.y = mix(1.0f, mask.y, params.config.colored_smoke_mode);

        // ============================================================================
        // Modulate Output Channels
        // Mask and source inputs may read the current value, the value before modulation, or the unfiltered sample.
        // ============================================================================
        float velocity_magnitude  = 0.0f;
        float vorticity_magnitude = 0.0f;
        if (params.config.modulation_count > 0) {
            // ============================================================================
            // Measure Speed and Vorticity
            // Speed is |velocity|. Vorticity is half the norm of the curl built from opposite-neighbor differences.
            // ============================================================================
            float4 full_velocity = sample_linear(params.velocity_input, uvw);
            velocity_magnitude   = length(to_float3(full_velocity));
            float3 dx            = to_float3(sample_offset(params.velocity_input, uvw, make_int3(+1, 0, 0))) - to_float3(sample_offset(params.velocity_input, uvw, make_int3(-1, 0, 0)));
            float3 dy            = to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, +1, 0))) - to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, -1, 0)));
            float3 dz            = to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 0, +1))) - to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 0, -1)));
            float3 curl          = make_float3(dy.z - dz.y, dz.x - dx.z, dx.y - dy.x);
            vorticity_magnitude  = 0.5f * length(curl);
        }
        float4 original_val   = val;
        float next_modulation = 1.0f;
        for (int i_2 = 0; i_2 < params.config.modulation_count; i_2++) {
            float modulation         = 0.0f;
            int source               = component(params.config.modulation_source_combustion, i_2);
            int mask_2               = component(params.config.modulation_mask_source, i_2);
            float constant_amplitude = component(params.config.modulation_constant_amplitude, i_2);
            float masking            = 1.0f;
            float noise              = 1.0f;
            if (mask_2 == 17 || source == 16) noise = params.modulation_noise(index, i_2);
            switch (mask_2) {
            case 0: break;
            case 1: masking = val.x; break;
            case 2: masking = val.y / params.config.max_temperature; break;
            case 3: masking = val.z; break;
            case 4: masking = val.w; break;
            case 5: masking = velocity_magnitude; break;
            case 6: masking = vorticity_magnitude; break;
            case 7: masking = uvw.z; break;
            case 8: masking = original_val.x; break;
            case 9: masking = original_val.y / params.config.max_temperature; break;
            case 10: masking = original_val.z; break;
            case 11: masking = original_val.w; break;
            case 12: masking = pre_processed_val.x; break;
            case 13: masking = pre_processed_val.y / params.config.max_temperature; break;
            case 14: masking = pre_processed_val.z; break;
            case 15: masking = pre_processed_val.w; break;
            case 16: masking = modulation_mask; break;
            case 17: masking = noise; break;
            }

            // ============================================================================
            // Normalize and Remap the Mask
            // Map the configured range onto [0, 1], then evaluate the mask curve.
            // ============================================================================
            masking = clamp((masking - component(params.config.modulation_mask_min, i_2)) / (component(params.config.modulation_mask_max, i_2) - component(params.config.modulation_mask_min, i_2)), 0.0f, 1.0f);
            masking = mask_2 == 0 ? 1.0f : sample_curve(params.curves_texture, masking, component(params.config.modulation_mask_ramp, i_2));
            switch (source) {
            case 0: modulation = val.x; break;
            case 1: modulation = val.y / params.config.max_temperature; break;
            case 2: modulation = val.z; break;
            case 3: modulation = val.w; break;
            case 4: modulation = velocity_magnitude; break;
            case 5: modulation = vorticity_magnitude; break;
            case 6: modulation = uvw.z; break;
            case 7: modulation = original_val.x; break;
            case 8: modulation = original_val.y / params.config.max_temperature; break;
            case 9: modulation = original_val.z; break;
            case 10: modulation = original_val.w; break;
            case 11: modulation = pre_processed_val.x; break;
            case 12: modulation = pre_processed_val.y / params.config.max_temperature; break;
            case 13: modulation = pre_processed_val.z; break;
            case 14: modulation = pre_processed_val.w; break;
            case 15: modulation = modulation_mask; break;
            case 16: modulation = noise; break;
            case 17: modulation = constant_amplitude; break;
            }

            // ============================================================================
            // Remap the Source and Blend Its Target
            // Remap the source through its curve and intensity range, then apply the target operation.
            // val = mix(before_val, modified_val, masking), using the remapped target mask.
            // ============================================================================
            modulation        = clamp((modulation - component(params.config.modulation_source_min, i_2)) / (component(params.config.modulation_source_max, i_2) - component(params.config.modulation_source_min, i_2)), 0.0f, 1.0f);
            float base_value  = sample_curve(params.curves_texture, modulation, component(params.config.modulation_source_ramp, i_2));
            modulation        = next_modulation * base_value;
            modulation        = component(params.config.modulation_min_intensity, i_2) + (component(params.config.modulation_max_intensity, i_2) - component(params.config.modulation_min_intensity, i_2)) * modulation;
            next_modulation   = 1.0f;
            int target        = component(params.config.modulation_target_combustion, i_2);
            float4 before_val = val;
            switch (target) {
            case 0: val.x = modulation; break;
            case 1: val.y = modulation * params.config.max_temperature; break;
            case 2: val.w = modulation; break;
            case 3: val.z = modulation; break;
            case 4: set_swizzle<0, 3>(val, swizzle<0, 0>(modulation)); break;
            case 5: val = swizzle<0, 0, 0, 0>(modulation); break;
            case 10: val.x += modulation; break;
            case 11: val.y += modulation * params.config.max_temperature; break;
            case 12: val.w += modulation; break;
            case 13: val.z += modulation; break;
            case 14: set_swizzle<0, 3>(val, swizzle<0, 3>(val) + (swizzle<0, 0>(modulation))); break;
            case 15: val += swizzle<0, 0, 0, 0>(modulation); break;
            case 20: val.x = min(modulation, val.x); break;
            case 21: val.y = min(modulation * params.config.max_temperature, val.y); break;
            case 22: val.w = min(modulation, val.w); break;
            case 23: val.z = min(modulation, val.z); break;
            case 24: set_swizzle<0, 3>(val, min(swizzle<0, 0>(modulation), swizzle<0, 3>(val))); break;
            case 25: val = min(swizzle<0, 0, 0, 0>(modulation), val); break;
            case 30: val.x = max(modulation, val.x); break;
            case 31: val.y = max(modulation * params.config.max_temperature, val.y); break;
            case 32: val.w = max(modulation, val.w); break;
            case 33: val.z = max(modulation, val.z); break;
            case 34: set_swizzle<0, 3>(val, max(swizzle<0, 0>(modulation), swizzle<0, 3>(val))); break;
            case 35: val = max(swizzle<0, 0, 0, 0>(modulation), val); break;
            case 40: val.x *= modulation; break;
            case 41: val.y *= modulation; break;
            case 42: val.w *= modulation; break;
            case 43: val.z *= modulation; break;
            case 44: set_swizzle<0, 3>(val, swizzle<0, 3>(val) * (modulation)); break;
            case 45: val *= modulation; break;
            }
            masking = component(params.config.modulation_target_mask_min, i_2) + masking * (component(params.config.modulation_target_mask_max, i_2) - component(params.config.modulation_target_mask_min, i_2));
            val     = mix(before_val, val, masking);
        }

        // ============================================================================
        // Scale Densities and Write Output
        // Apply per-channel scale and minimum, then mask the result or show the mask as smoke.
        // ============================================================================
        val   = max(to_float4(0.0f), val);
        val.x = clamp(val.x * params.config.smoke_density_scale - params.config.smoke_density_min, 0.0f, params.config.smoke_density_clamp);
        val.z = max(0.0f, val.z * params.config.fuel_density_scale - params.config.fuel_density_min);
        val.w = max(0.0f, val.w * params.config.flames_density_scale - params.config.flames_density_min);
        if (params.config.show_masking_shapes) {
            val = make_float4(mask.x * 0.25f, 0.0f, 0.0f, 0.0f);
        } else {
            val *= mask;
            val = max(to_float4(0.0f), val);
        }
        store(params.x_output, index, val);
    }
}

namespace editor {
    VolumeProcess::VolumeProcess(pyro::Solver& solver)
        : mask_storage(solver.stream, solver.pool.as_ref()) {
        for (int row = 0; row < 12; ++row)
            for (int x = 0; x < 256; ++x) samples[row * 256 + x] = static_cast<float>(x / 255.0);
    }

    void VolumeProcess::configure(const node::Graph& graph, const Runtime& runtime, bool bake_curves) {
        const auto& plan         = runtime.plan;
        const auto& values       = runtime.values;
        const bool colored_smoke = runtime.solver.config.advection.colored_smoke_mode;
        const double voxel_size  = runtime.domain.voxel_size;
        auto& output             = config;
        auto start               = output.start_shapes;
        auto count               = output.num_shapes;
        output                   = default_output_config;

        // ============================================================================
        // Prepare Volume Curves and Output Settings
        // ============================================================================
        if (bake_curves) {
            for (int row = 0; row < 12; ++row)
                for (int x = 0; x < 256; ++x) samples[row * 256 + x] = static_cast<float>(x / 255.0);
            curves_dirty = true;
        }
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (item.kind != node::Kind::output || !item.enabled) continue;
            auto read                  = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            auto number                = [&](std::string_view key) { return std::get<double>(read(key)); };
            output                     = default_output_config;
            output.colored_smoke_mode  = colored_smoke;
            output.volume_post_process = std::get<int>(read("volume_post_process"));
            output.border_mask_ramp    = static_cast<float>(number("border_mask_ramp"));
            constexpr std::string_view borders[]{"x_minus_border", "x_plus_border", "y_minus_border", "y_plus_border", "z_minus_border", "z_plus_border", "x_minus_width", "x_plus_width", "y_minus_width", "y_plus_width", "z_minus_width", "z_plus_width"};
            float* fields[]{&output.x_minus_border, &output.x_plus_border, &output.y_minus_border, &output.y_plus_border, &output.z_minus_border, &output.z_plus_border, &output.x_minus_width, &output.x_plus_width, &output.y_minus_width, &output.y_plus_width, &output.z_minus_width, &output.z_plus_width};
            for (int i = 0; i < 12; ++i) *fields[i] = static_cast<float>(number(borders[i]) * .01);
            output.motionblur_intensity = static_cast<float>(number("motionblur_intensity") * .01);
            output.dilate_softness      = static_cast<float>(number("dilate_softness") * .01);
            output.weight_box = output.weight_max = output.weight_gaussian = {};
            constexpr std::string_view channels[]{"smoke", "temperature", "fuel", "flames"};
            for (int c = 0; c < 4; ++c) {
                std::string channel(colored_smoke && c != 0 ? "colored_smoke" : channels[c]);
                int style = std::get<int>(read(channel + "_mb_style"));
                if (output.volume_post_process == 1 || c == 0) {
                    pyro::component(output.weight_box, c)      = style == 1 ? 1.f : 0.f;
                    pyro::component(output.weight_gaussian, c) = style == 2 ? 1.f : 0.f;
                    pyro::component(output.weight_max, c)      = style == 3 ? 1.f : 0.f;
                }
                if (output.volume_post_process == 2) pyro::component(output.weight_sharpen, c) = -static_cast<float>(number("sharpen_" + channel + "_intensity") * .01);
                if (output.volume_post_process == 3) pyro::component(output.weight_dilate, c) = static_cast<float>(number("dilate_" + channel) * .01);
            }
            for (int slot = 0; slot < 4; ++slot) {
                std::string prefix = "modulations." + std::to_string(slot) + ".";
                if (!std::get<bool>(read(prefix + "active"))) continue;
                int modulation = output.modulation_count++;
                int source     = std::get<int>(read(prefix + "source_combustion"));
                int mask       = std::get<int>(read(prefix + "mask_source"));
                int target     = std::get<int>(read(prefix + "target_combustion")) + std::get<int>(read(prefix + "operator_combustion")) * 10;
                if (colored_smoke && ((mask < 12 && ((0xe1c >> mask) & 1)) || (source < 11 && ((0x70e >> source) & 1)) || static_cast<unsigned int>(target - 1) < 5 || (source < 46 && ((0x3e0f83e0f800ull >> source) & 1)))) target = 1000;
                pyro::component(output.modulation_source_combustion, modulation) = source;
                pyro::component(output.modulation_mask_source, modulation)       = mask;
                pyro::component(output.modulation_target_combustion, modulation) = target;
                constexpr std::string_view ranges[]{"source_range", "target_range", "mask_source_range", "mask_target_range"};
                float4* minima[]{&output.modulation_source_min, &output.modulation_min_intensity, &output.modulation_mask_min, &output.modulation_target_mask_min};
                float4* maxima[]{&output.modulation_source_max, &output.modulation_max_intensity, &output.modulation_mask_max, &output.modulation_target_mask_max};
                for (int i = 0; i < 4; ++i) {
                    auto range                              = std::get<std::array<double, 2>>(read(prefix + std::string(ranges[i])));
                    pyro::component(*minima[i], modulation) = static_cast<float>(range[0] * .01);
                    pyro::component(*maxima[i], modulation) = static_cast<float>(range[1] * .01);
                }
                auto position                                                     = std::get<std::array<double, 3>>(read(prefix + "noise_position"));
                output.modulation_noise_position[modulation]                      = make_float4(static_cast<float>(position[0] / voxel_size), static_cast<float>(position[1] / voxel_size), static_cast<float>(position[2] / voxel_size), 0);
                pyro::component(output.modulation_noise_size, modulation)         = 1.f / static_cast<float>(number(prefix + "noise_size"));
                pyro::component(output.modulation_noise_adv, modulation)          = 0.f;
                pyro::component(output.modulation_noise_speed, modulation)        = static_cast<float>(number(prefix + "noise_speed"));
                pyro::component(output.modulation_noise_octaves, modulation)      = static_cast<int>(std::round(number(prefix + "noise_octaves")));
                pyro::component(output.modulation_noise_seed, modulation)         = static_cast<int>(std::round(number(prefix + "noise_seed")));
                pyro::component(output.modulation_noise_lacunarity, modulation)   = static_cast<float>(number(prefix + "noise_lacunarity"));
                pyro::component(output.modulation_noise_gain, modulation)         = static_cast<float>(number(prefix + "noise_gain"));
                pyro::component(output.modulation_constant_amplitude, modulation) = static_cast<float>(number(prefix + "constant_amplitude"));
                pyro::component(output.modulation_per_octave_ramp, modulation)    = modulation * 3;
                pyro::component(output.modulation_source_ramp, modulation)        = modulation * 3 + 1;
                pyro::component(output.modulation_mask_ramp, modulation)          = modulation * 3 + 2;
            }
            if (bake_curves)
                for (std::size_t curve = 0; curve < item.curves.size(); ++curve) {
                    auto row = item.curves[curve].samples();
                    std::copy(row.begin(), row.end(), samples.begin() + curve * 256);
                }
        }

        // ============================================================================
        // Apply Mask Ranges and Shading Density
        // ============================================================================
        output.start_shapes       = start;
        output.num_shapes         = count;
        output.colored_smoke_mode = colored_smoke;
        for (auto index : plan.order)
            if (graph.nodes[index].kind == node::Kind::shading && graph.nodes[index].enabled) {
                const auto& item            = graph.nodes[index];
                auto read                   = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
                auto number                 = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))) * .01f; };
                output.smoke_density_scale  = number("smoke_density_scale");
                output.smoke_density_min    = number("smoke_density_min");
                output.smoke_density_clamp  = number("smoke_density_clamp");
                output.flames_density_scale = number("flames_density_scale");
                output.flames_density_min   = number("flames_density_min");
                output.fuel_density_scale   = std::get<bool>(read("element_fuel_level")) ? number("fuel_density_scale") : 0.f;
                output.fuel_density_min     = number("fuel_density_min");
            }
        revision = graph.volume_revision;
    }

    // ============================================================================
    // Dispatch Base and Upscaled Output
    // Write output into the alternate scalar fields so display processing stays separate from solver state.
    // Fast upscaling reads base scalars again for the high-resolution output.
    // ============================================================================
    void VolumeProcess::process(pyro::Solver& solver) {
        if (!dirty) return;
        auto& grid   = solver.grid;
        auto& stream = solver.stream;
        if (curves_dirty && config.modulation_count) {
            curves.upload(make_int2(256, 12), samples, stream);
            curves_dirty = false;
        }
        if (masks.size() > mask_storage.size()) mask_storage = ::cuda::make_buffer<pyro::DistanceOp>(stream, solver.pool.as_ref(), masks.size(), ::cuda::no_init);
        if (!masks.empty()) ::cuda::copy_bytes(stream, ::cuda::std::span(masks.data(), masks.size()), ::cuda::std::span(mask_storage.data(), masks.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});

        pyro::volume_kernels::OutputParameters params;
        params.x_input         = grid.state.scalars;
        params.velocity_input  = grid.state.velocity;
        params.x_output        = grid.next.scalars;
        params.curves_texture  = curves.field;
        params.ops_masks       = mask_storage.data();
        params.part            = solver.scene.particle_storage.data();
        params.dt              = 1.f / static_cast<float>(1.0 / solver.config.timestep);
        params.time_in_seconds = static_cast<float>(solver.time);
        params.config          = config;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), pyro::volume_kernels::mask<false>, params);
        if (grid.upscale > 1) {
            params.x_input  = grid.upscaled_scalars[0];
            params.x_output = grid.upscaled_scalars[1];
            params.upscale  = static_cast<float>(grid.upscale);
            auto size       = params.x_output.size;
            auto launch     = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
            if (solver.config.fast_upscaler) {
                params.x_input = grid.state.scalars;
                ::cuda::launch(stream, launch, pyro::volume_kernels::mask<true>, params);
            } else ::cuda::launch(stream, launch, pyro::volume_kernels::mask<false>, params);
        }
        dirty = false;
    }
}
