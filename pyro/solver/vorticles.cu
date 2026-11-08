/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-08
 */

#include "grid_device.cuh"
#include "vorticles.cuh"
#include <cuda/launch>
namespace pyro {
    __device__ float3 vorticle_hash(unsigned int n) {
        // ============================================================================
        // Generate Repeatable Random Channels
        // Hash the seed with unsigned integer wraparound.
        // Each channel maps its low 31 bits to [0, 1].
        // ============================================================================
        n      = (n << 13) ^ n;
        n      = n * (n * n * 15731u + 789221u) + 1376312589u;
        auto x = n * n, y = n * (n * 16807u), z = n * (n * 48271u);
        return make_float3(float(x & 0x7fffffffu), float(y & 0x7fffffffu), float(z & 0x7fffffffu)) / float(0x7fffffffu);
    }
    __device__ float vorticle_length(float3 v) { return sqrtf(dot(v, v)); }
    __device__ float3 vorticle_normalize(float3 v) { return v * rsqrtf(dot(v, v)); }
    __device__ float3 vorticle_cross(float3 a, float3 b) { return make_float3(__fmaf_rn(a.y, b.z, -__fmul_rn(a.z, b.y)), __fmaf_rn(a.z, b.x, -__fmul_rn(a.x, b.z)), __fmaf_rn(a.x, b.y, -__fmul_rn(a.y, b.x))); }
    __device__ float3 vorticle_rotate(float3 p, float4 q) {
        // ============================================================================
        // Rotate by a Unit Quaternion
        // inner = q.xyz cross p + q.w * p.
        // rotated = p + 2 * (q.xyz cross inner).
        // ============================================================================
        auto inner = make_float3(__fmaf_rn(p.z, q.y, -__fmul_rn(p.y, q.z)), __fmaf_rn(p.x, q.z, -__fmul_rn(p.z, q.x)), __fmaf_rn(p.y, q.x, -__fmul_rn(p.x, q.y)));
        inner      = make_float3(__fmaf_rn(p.x, q.w, inner.x), __fmaf_rn(p.y, q.w, inner.y), __fmaf_rn(p.z, q.w, inner.z));
        auto outer = make_float3(__fmaf_rn(inner.z, q.y, -__fmul_rn(inner.y, q.z)), __fmaf_rn(inner.x, q.z, -__fmul_rn(inner.z, q.x)), __fmaf_rn(inner.y, q.x, -__fmul_rn(inner.x, q.y)));
        return make_float3(__fmaf_rn(outer.x, 2.f, p.x), __fmaf_rn(outer.y, 2.f, p.y), __fmaf_rn(outer.z, 2.f, p.z));
    }

    // ============================================================================
    // Vorticle Initialization and Update
    // current_lifetime = 1 marks a slot for respawn on the next update.
    // ============================================================================
    __global__ void initialize_vorticles(Vorticle* values) {
        Vorticle value{};
        value.lifetime                                = -1;
        value.current_lifetime                        = 1;
        values[blockIdx.x * blockDim.x + threadIdx.x] = value;
    }
    __global__ void update_vorticles(Vorticle* values, Field<Format::half4> velocity, VorticleConfig config, int frame_count, float timestep) {
        int index   = blockIdx.x * blockDim.x + threadIdx.x;
        Vorticle vt = values[index];
        if (vt.current_lifetime >= 1.0f) {
            // ============================================================================
            // Choose Spawn Position and Size
            // Use the frame and slot to seed independent position, size, and orientation samples.
            // Spawn in grid or shape-local coordinates. Shape paths then apply the configured pose.
            // ============================================================================
            float3 rnd1     = vorticle_hash((frame_count * 64 + index) % 50000);
            float3 rnd2     = vorticle_hash(50001 + ((frame_count * 64 + index) % 50000));
            float3 rnd3     = vorticle_hash(100001 + ((frame_count * 64 + index) % 50000));
            float3 prim_rot = make_float3(1.0f, 0.0f, 0.0f);
            float3 seco_rot = make_float3(0.0f, 1.0f, 0.0f);
            float3 tert_rot = make_float3(0.0f, 0.0f, 1.0f);
            float3 t_pos    = to_float3(1.0f);
            switch (config.spawn_position_type) {
            case 0:
                {
                    vt.position = rnd1 * to_float3(velocity.size);
                    t_pos       = vt.position;
                    prim_rot    = vorticle_normalize(t_pos);
                    seco_rot    = vorticle_cross(make_float3(0.0f, 0.0f, 1.0f), prim_rot);
                    tert_rot    = vorticle_cross(prim_rot, seco_rot);
                    vt.size     = mix(config.min_size, config.max_size, rnd2.x);
                }
                break;
            case 1:
                {
                    vt.position = ((rnd1 - to_float3(0.5f)) * 2.0f);
                    prim_rot    = vorticle_normalize(vt.position);
                    seco_rot    = vorticle_cross(make_float3(0.0f, 0.0f, 1.0f), prim_rot);
                    tert_rot    = vorticle_cross(prim_rot, seco_rot);
                    if (config.surface) {
                        if (abs(vt.position.x) > abs(vt.position.y) && abs(vt.position.x) > abs(vt.position.z)) {
                            vt.position.x = copysignf(1.f, vt.position.x);
                            prim_rot      = make_float3(vt.position.x, 0.0f, 0.0f);
                            seco_rot      = make_float3(0.0f, vt.position.x, 0.0f);
                            tert_rot      = make_float3(0.0f, 0.0f, vt.position.x);
                        } else if (abs(vt.position.y) > abs(vt.position.x) && abs(vt.position.y) > abs(vt.position.z)) {
                            vt.position.y = copysignf(1.f, vt.position.y);
                            tert_rot      = make_float3(vt.position.y, 0.0f, 0.0f);
                            prim_rot      = make_float3(0.0f, vt.position.y, 0.0f);
                            seco_rot      = make_float3(0.0f, 0.0f, vt.position.y);
                        } else if (abs(vt.position.z) > abs(vt.position.x) && abs(vt.position.z) > abs(vt.position.y)) {
                            vt.position.z = copysignf(1.f, vt.position.z);
                            seco_rot      = make_float3(vt.position.z, 0.0f, 0.0f);
                            tert_rot      = make_float3(0.0f, vt.position.z, 0.0f);
                            prim_rot      = make_float3(0.0f, 0.0f, vt.position.z);
                        }
                    }
                    vt.position = vt.position * make_float3(config.param0, config.param1, config.param2);
                    if (vorticle_length(config.randomize_position) > 0.0f) {
                        float3 rnd4 = vorticle_hash(150001 + ((frame_count * 64 + index) % 50000)) - to_float3(0.5f);
                        vt.position = make_float3(__fmaf_rn(__fmul_rn(rnd4.x, config.randomize_position.x), 2.f, vt.position.x), __fmaf_rn(__fmul_rn(rnd4.y, config.randomize_position.y), 2.f, vt.position.y), __fmaf_rn(__fmul_rn(rnd4.z, config.randomize_position.z), 2.f, vt.position.z));
                    }
                    t_pos       = vt.position;
                    vt.position = vorticle_rotate(vt.position, config.rotation) + config.position;
                    vt.size     = mix(config.min_size, config.max_size, rnd2.x);
                }
                break;
            case 2:
                {
                    vt.position     = ((rnd1 - to_float3(0.5f)) * 2.0f);
                    float3 norm_pos = vorticle_normalize(vt.position);
                    if (!config.surface) norm_pos *= powf(rnd3.x, 0.33f);
                    vt.position = norm_pos * config.param0;
                    t_pos       = vt.position;
                    prim_rot    = vorticle_normalize(t_pos);
                    seco_rot    = vorticle_normalize(vorticle_cross(make_float3(0.0f, 0.0f, 1.0f), prim_rot));
                    tert_rot    = vorticle_normalize(vorticle_cross(prim_rot, seco_rot));
                    vt.position = vorticle_rotate(vt.position, config.rotation) + config.position;
                    if (vorticle_length(config.randomize_position) > 0.0f) {
                        float3 rnd4 = vorticle_hash(150001 + ((frame_count * 64 + index) % 50000)) - to_float3(0.5f);
                        vt.position = make_float3(__fmaf_rn(__fmul_rn(rnd4.x, config.randomize_position.x), 2.f, vt.position.x), __fmaf_rn(__fmul_rn(rnd4.y, config.randomize_position.y), 2.f, vt.position.y), __fmaf_rn(__fmul_rn(rnd4.z, config.randomize_position.z), 2.f, vt.position.z));
                    }
                    vt.size = mix(config.min_size, config.max_size, rnd2.x);
                }
                break;
            case 3:
                {
                    float rel_pos   = float(index) / float(config.count);
                    vt.position     = make_float3(0.0f, 0.0f, rel_pos * config.param0);
                    t_pos           = vt.position;
                    prim_rot        = make_float3(0.0f, 0.0f, 1.0f);
                    seco_rot        = make_float3(0.0f, 1.0f, 0.0f);
                    tert_rot        = make_float3(1.0f, 0.0f, 0.0f);
                    float ref_value = 0.0f;
                    switch (config.size_spreading) {
                    case 0: ref_value = rnd2.x; break;
                    case 1: ref_value = rel_pos; break;
                    case 2: ref_value = 1.0f - rel_pos; break;
                    case 3: ref_value = 1.0f - (abs(rel_pos * 2.0f - 1.0f)); break;
                    case 4: ref_value = abs(rel_pos * 2.0f - 1.0f); break;
                    }
                    vt.size     = mix(config.min_size, config.max_size, ref_value);
                    vt.position = vorticle_rotate(vt.position, config.rotation) + config.position;
                    if (vorticle_length(config.randomize_position) > 0.0f) {
                        float3 rnd4 = vorticle_hash(150001 + ((frame_count * 64 + index) % 50000)) - to_float3(0.5f);
                        vt.position = make_float3(__fmaf_rn(__fmul_rn(rnd4.x, config.randomize_position.x), 2.f, vt.position.x), __fmaf_rn(__fmul_rn(rnd4.y, config.randomize_position.y), 2.f, vt.position.y), __fmaf_rn(__fmul_rn(rnd4.z, config.randomize_position.z), 2.f, vt.position.z));
                    }
                }
                break;
            case 4:
                {
                    // ============================================================================
                    // Lay Out a Spiral
                    // rel_pos = index / count, angle = 2 * pi * turns * rel_pos.
                    // radius = start_radius * (1 - shrink * rel_pos).
                    // The primary axis follows the difference from the previous angle at the same radius.
                    // ============================================================================
                    float rel_pos   = float(index) / float(config.count);
                    float angle     = __fmul_rn(__fmul_rn(rel_pos, config.param1), 6.2831853071795864769f);
                    float angle_old = __fmul_rn(__fdividef(__fmul_rn(float(index - 1), config.param1), float(config.count)), 6.2831853071795864769f);
                    float radius    = __fmaf_rn(__fmul_rn(rel_pos, -config.param3), config.param0, config.param0);
                    vt.position     = make_float3(__fmul_rn(sinf(angle), radius), __fmul_rn(cosf(angle), radius), 0.f);
                    auto tangent    = make_float3(__fmaf_rn(radius, -sinf(angle_old), vt.position.x), __fmaf_rn(radius, -cosf(angle_old), vt.position.y), 0.f);
                    prim_rot = seco_rot = tert_rot = vorticle_normalize(tangent);
                    seco_rot                       = vorticle_normalize(vorticle_cross(make_float3(0.0f, 0.0f, 1.0f), prim_rot));
                    tert_rot                       = vorticle_normalize(vorticle_cross(prim_rot, seco_rot));
                    vt.position.z                  = config.param2 * float(index) / float(config.count);
                    if (vorticle_length(config.randomize_position) > 0.0f) {
                        float3 rnd4 = vorticle_hash(150001 + ((frame_count * 64 + index) % 50000)) - to_float3(0.5f);
                        vt.position = make_float3(__fmaf_rn(__fmul_rn(rnd4.x, config.randomize_position.x), 2.f, vt.position.x), __fmaf_rn(__fmul_rn(rnd4.y, config.randomize_position.y), 2.f, vt.position.y), __fmaf_rn(__fmul_rn(rnd4.z, config.randomize_position.z), 2.f, vt.position.z));
                    }
                    t_pos           = vt.position;
                    vt.position     = vorticle_rotate(vt.position, config.rotation) + config.position;
                    float ref_value = 0.0f;
                    switch (config.size_spreading) {
                    case 0: ref_value = rnd2.x; break;
                    case 1: ref_value = rel_pos; break;
                    case 2: ref_value = 1.0f - rel_pos; break;
                    case 3: ref_value = 1.0f - (abs(rel_pos * 2.0f - 1.0f)); break;
                    case 4: ref_value = abs(rel_pos * 2.0f - 1.0f); break;
                    }
                    vt.size = mix(config.min_size, config.max_size, ref_value);
                }
                break;
            }

            // ============================================================================
            // Initialize Rotation, Push, and Lifetime
            // Select a spawn axis, apply optional sign and orientation changes, then rotate to grid space.
            // Spin and push are divided by size + 0.01. Age starts at zero.
            // ============================================================================
            vt.rotation_axis = make_float3(1.0f, 0.0f, 0.0f);
            float len;
            switch (config.spawn_rotation_type) {
            case 0:
                len      = vorticle_length(config.orientation_const) + 0.01f;
                prim_rot = seco_rot = tert_rot = config.orientation_const / len;
                break;
            case 2:
                len      = vorticle_length(t_pos) + 0.01f;
                prim_rot = t_pos / len;
                seco_rot = vorticle_cross(make_float3(0.0f, 0.0f, 1.0f), prim_rot);
                len      = vorticle_length(seco_rot) + 0.01f;
                seco_rot /= len;
                tert_rot = vorticle_cross(prim_rot, seco_rot);
                len      = vorticle_length(tert_rot) + 0.01f;
                tert_rot /= len;
                break;
            case 3:
                prim_rot = rnd3 - to_float3(0.5f);
                len      = vorticle_length(prim_rot) + 0.01f;
                seco_rot = tert_rot = prim_rot = prim_rot / len;
                break;
            }
            switch (config.spawn_rotation_axis) {
            case 0: vt.rotation_axis = prim_rot; break;
            case 1: vt.rotation_axis = seco_rot; break;
            case 2: vt.rotation_axis = tert_rot; break;
            }
            bool invert_axis = config.invert_rotation_axis;
            if (config.randomize_rotation_axis && (rnd1.x + rnd1.y + rnd1.z) < 1.5f) invert_axis = !invert_axis;
            if (invert_axis) vt.rotation_axis *= -1.0f;
            if (config.randomize_orientation > 0.0f) {
                float3 rnd5      = vorticle_hash(200001 + ((frame_count * 64 + index) % 50000)) - to_float3(0.5f);
                vt.rotation_axis = vorticle_normalize(make_float3(__fmaf_rn(__fmul_rn(rnd5.x, config.randomize_orientation), -2.f, vt.rotation_axis.x), __fmaf_rn(__fmul_rn(rnd5.y, config.randomize_orientation), -2.f, vt.rotation_axis.y), __fmaf_rn(__fmul_rn(rnd5.z, config.randomize_orientation), -2.f, vt.rotation_axis.z)));
            }
            vt.rotation_axis       = vorticle_rotate(vt.rotation_axis, config.rotation);
            vt.rotation_velocity   = mix(config.min_velocity, config.max_velocity, rnd2.y) / (vt.size + 0.01f);
            auto push              = __fmaf_rn(__fmul_rn((rnd3.x + rnd3.y) + rnd3.z, config.max_push_velocity - config.min_push_velocity), .333f, config.min_push_velocity);
            vt.push_velocity       = push / (vt.size + 0.01f);
            vt.lifetime            = mix(config.min_life, config.max_life, rnd2.z);
            vt.current_lifetime    = 0.0f;
            vt.advection_intensity = config.advection;
        } else {
            // ============================================================================
            // Advect, Track Local Curl, and Age
            // Use six samples at offsets of half_radius along the grid axes.
            // position += sum(samples) * advection * timestep * 10.
            // Blend the axis toward the discrete curl numerator by 1 - damping. Age advances by timestep / lifetime.
            // ============================================================================
            int3 pos          = to_int3(vt.position + to_float3(0.5f));
            int half_radius   = max(1, int(vt.size / 2.0f));
            float3 velocity_e = xyz(load(velocity, pos + make_int3(half_radius, 0, 0)));
            float3 velocity_w = xyz(load(velocity, pos + make_int3(-half_radius, 0, 0)));
            float3 velocity_n = xyz(load(velocity, pos + make_int3(0, half_radius, 0)));
            float3 velocity_s = xyz(load(velocity, pos + make_int3(0, -half_radius, 0)));
            float3 velocity_u = xyz(load(velocity, pos + make_int3(0, 0, half_radius)));
            float3 velocity_d = xyz(load(velocity, pos + make_int3(0, 0, -half_radius)));
            float3 velocity   = velocity_e + velocity_w + velocity_n + velocity_s + velocity_u + velocity_d;
            vt.position       = make_float3(__fmaf_rn(__fmul_rn(__fmul_rn(velocity.x, config.advection), timestep), 10.f, vt.position.x), __fmaf_rn(__fmul_rn(__fmul_rn(velocity.y, config.advection), timestep), 10.f, vt.position.y), __fmaf_rn(__fmul_rn(__fmul_rn(velocity.z, config.advection), timestep), 10.f, vt.position.z));
            float3 axis       = make_float3((velocity_n.z - velocity_s.z) - (velocity_u.y - velocity_d.y), (velocity_u.x - velocity_d.x) - (velocity_e.z - velocity_w.z), (velocity_e.y - velocity_w.y) - (velocity_n.x - velocity_s.x));
            auto delta        = axis - vt.rotation_axis;
            vt.rotation_axis  = make_float3(__fadd_rn(vt.rotation_axis.x, __fmaf_rn(delta.x, -config.damping, delta.x)), __fadd_rn(vt.rotation_axis.y, __fmaf_rn(delta.y, -config.damping, delta.y)), __fadd_rn(vt.rotation_axis.z, __fmaf_rn(delta.z, -config.damping, delta.z)));
            vt.current_lifetime += timestep / vt.lifetime;
        }
        values[index] = vt;
    }

    // ============================================================================
    // Fixed-Point Velocity Accumulation
    // The accumulator represents hi * 2^8 + lo / 2^24.
    // Unsigned low-word wrap carries or borrows one high-word unit.
    // ============================================================================
    __device__ void accumulate_vorticle(unsigned int& lo, int& hi, float x) {
        int new_hi          = int(x / float(1 << 8));
        unsigned int new_lo = static_cast<unsigned int>(fabsf(x) * float(1 << 24));
        hi += new_hi;
        unsigned int old_lo = lo;
        if (x >= 0.f) {
            lo += new_lo;
            if (old_lo + new_lo < old_lo) hi += 1;
        } else {
            lo -= new_lo;
            if (old_lo - new_lo > old_lo) hi -= 1;
        }
    }

    // ============================================================================
    // Vorticle Tile Culling and Injection
    // For each 8 x 8 x 8 tile, compact vorticles within 7 + size of its center into shared memory.
    // The block synchronizes before voxel threads read the compact list.
    // ============================================================================
    __global__ void inject_vorticles(const Vorticle* values, Field<Format::half4> velocity, VorticleConfig config) {
        __shared__ unsigned int shared_vorticles_count;
        __shared__ float4 shared_vorticles_position_size[512];
        __shared__ float4 shared_vorticles_rotational_axis_rotational_velocity[512];
        __shared__ float2 shared_vorticles_rotational_lifetime_push_velocity[512];
        if (threadIdx.x == 0 && threadIdx.y == 0 && threadIdx.z == 0) shared_vorticles_count = 0;
        __syncthreads();
        unsigned int lindex = threadIdx.x + 8 * (threadIdx.y + 8 * threadIdx.z);
        if (lindex < config.count) {
            int3 wid             = make_int3(blockIdx.x, blockIdx.y, blockIdx.z);
            float4 position_size = to_float4(values[lindex].position, values[lindex].size);
            float3 position      = xyz(position_size);
            float size           = position_size.w;
            if (vorticle_length(position - to_float3(8 * wid + 4)) < 7 + size) {
                unsigned int old_vorticles_count                                          = atomicAdd(&shared_vorticles_count, 1u);
                shared_vorticles_position_size[old_vorticles_count]                       = position_size;
                shared_vorticles_rotational_axis_rotational_velocity[old_vorticles_count] = to_float4(values[lindex].rotation_axis, values[lindex].rotation_velocity);
                shared_vorticles_rotational_lifetime_push_velocity[old_vorticles_count]   = make_float2(values[lindex].current_lifetime, values[lindex].push_velocity);
            }
        }
        __syncthreads();

        // ============================================================================
        // Accumulate Spin and Push
        // Inside the radius, weight = (1 - dist / (size + 0.001))^ramp.
        // A lifetime envelope fades the contribution at both ends.
        // Add tangential spin and axial push in fixed point before updating velocity.
        // ============================================================================
        if (shared_vorticles_count > 0) {
            int3 gid = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 8 + threadIdx.z);
            uint3 lv = make_uint3(0, 0, 0);
            int3 uv  = make_int3(0, 0, 0);
            for (int i = 0; i < shared_vorticles_count; i++) {
                float3 position = xyz(shared_vorticles_position_size[i]);
                float size      = shared_vorticles_position_size[i].w;
                float3 delta    = (to_float3(gid) - position) + 0.5f;
                float dist      = vorticle_length(delta);
                if (dist < size) {
                    float3 rotation_axis    = xyz(shared_vorticles_rotational_axis_rotational_velocity[i]);
                    float rotation_velocity = shared_vorticles_rotational_axis_rotational_velocity[i].w;
                    float current_lifetime  = shared_vorticles_rotational_lifetime_push_velocity[i].x;
                    float push_velocity     = shared_vorticles_rotational_lifetime_push_velocity[i].y;
                    float weight            = powf(__fmaf_rn(-dist, native_reciprocal(size + .001f), 1.f), config.ramp);
                    float life_weight       = clamp((0.5f - abs(current_lifetime - 0.5f)) * 6.0f, 0.0f, 1.0f);
                    float intensity         = min(1.0f, vorticle_length(rotation_axis)) * life_weight;
                    float3 spin_direction   = vorticle_normalize(vorticle_cross(rotation_axis + to_float3(0.0001f), delta + to_float3(0.0001f)));
                    float3 dv               = make_float3(__fmaf_rn(rotation_axis.x, push_velocity, __fmul_rn(spin_direction.x, rotation_velocity)), __fmaf_rn(rotation_axis.y, push_velocity, __fmul_rn(spin_direction.y, rotation_velocity)), __fmaf_rn(rotation_axis.z, push_velocity, __fmul_rn(spin_direction.z, rotation_velocity))) * intensity * weight;
                    accumulate_vorticle(lv.x, uv.x, dv.x);
                    accumulate_vorticle(lv.y, uv.y, dv.y);
                    accumulate_vorticle(lv.z, uv.z, dv.z);
                }
            }
            float3 v = xyz(load(velocity, gid));
            v += to_float3(uv) * (1 << 8) + to_float3(lv) / (1 << 24);
            store(velocity, gid, to_float4(v, 0.f));
        }
    }

    // ============================================================================
    // Vorticle Storage and Dispatch
    // The update owns 512 slots. The injection kernel culls the configured prefix per tile.
    // ============================================================================
    Vorticles::Vorticles(std::uint64_t identity, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool)
        : id(identity),
          values(::cuda::make_buffer<Vorticle>(stream, pool.as_ref(), 512, ::cuda::no_init)) {
        reset(stream);
    }
    void Vorticles::reset(::cuda::stream_ref stream) { ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims<2>(), ::cuda::block_dims<256>()), initialize_vorticles, values.data()); }
    void Vorticles::update(Field<Format::half4> velocity, int frame, float timestep, ::cuda::stream_ref stream) { ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims<2>(), ::cuda::block_dims<256>()), update_vorticles, values.data(), velocity, config, frame + config.seed, timestep); }
    void Vorticles::inject(Field<Format::half4> velocity, ::cuda::stream_ref stream) {
        auto size = velocity.size;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), inject_vorticles, values.data(), velocity, config);
    }
}
