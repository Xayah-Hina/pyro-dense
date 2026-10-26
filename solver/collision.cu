#include "collision.cuh"
#include <cuda/launch>

#include "shape.cuh"
namespace pyro {
    struct CollisionReduceParameters {
        Field<Format::unorm1> input_2x2x2_input{};
        Field<Format::unorm1> output_8x8x8_output{};

        float3 isize{};
    };

    struct WorkgroupCollisionParameters {
        Field<Format::unorm1> voxelization_collider_mask_8_input{};

        Field<Format::word_uint> wg_collision_mask_8_output{};
        Field<Format::word_uint> wg_collision_mask_16_output{};

        Collider collider[8]{};
        int collider_count{};
        const DistanceOp* ops_collide{};
        const Particle* part{};

        int3 size{};
        float time_in_seconds{};
        unsigned int bbox_collision_mask{};
    };

    struct PrepareCollisionParameters {
        Field<Format::word_uint> wg_collision_mask_input{};

        Field<Format::half4> velocity_output{};
        Field<Format::byte_uint> collision0_output{};

        Field<Format::half4> animation_sdf_velocity0{};
        Field<Format::half4> animation_sdf_velocity1{};
        Field<Format::half4> animation_sdf_velocity2{};
        Field<Format::half4> animation_sdf_velocity3{};
        Field<Format::unorm4> animation_mask0{};
        Field<Format::unorm4> animation_mask1{};
        Field<Format::unorm4> animation_mask2{};
        Field<Format::unorm4> animation_mask3{};

        Collider collider[8]{};
        int collider_count{};
        const DistanceOp* ops_collide{};
        const Particle* part{};

        float reciprocal_timestep{};
        float time_in_seconds{};
    };

    struct CollisionBoundariesParameters {
        Field<Format::byte_uint> collision_input{};

        Field<Format::byte_uint> collision_output{};
        Field<Format::half4> velocity_output{};

        int offset{};
        unsigned int face_mask = 0x000000ffu;
        unsigned int dir_id{};
        bool is_top_level{};
        bool should_set = true;
    };

    struct ExtrapolateParameters {
        Field<Format::half4> voxel_input{};
        Field<Format::byte_uint> collision_input{};
        Field<Format::word_uint> wg_collision_mask_8_input{};

        Field<Format::half4> voxel_output{};

        int upscale = 1;
        float fudge = 0.860000014f;
    };

    __global__ void collision_reduce(CollisionReduceParameters params) {

        uint3 gid  = (make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z));
        float mask = 0.0f;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(0, 0, 0)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(1, 0, 0)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(0, 1, 0)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(1, 1, 0)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(0, 0, 1)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(1, 0, 1)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(0, 1, 1)) * params.isize).x;
        mask += sample_linear(params.input_2x2x2_input, to_float3(gid + make_uint3(1, 1, 1)) * params.isize).x;

        if (mask != 0.0f) store(params.output_8x8x8_output, to_int3(gid / 2), make_float4(1, 0, 0, 0));
    }

    static __device__ const Matrix3 workgroup_collision_random_helper_rotation = Matrix3(0.00f, 0.80f, 0.60f, -0.80f, 0.36f, -0.48f, -0.60f, -0.48f, 0.64f);

    static __device__ __forceinline__ float workgroup_collision_signed_distance_particles_impact(const WorkgroupCollisionParameters& params, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            if (params.part[i].impact_size <= 0.0f) continue;
            float3 part_pos = params.part[i].impact_position;
            dist            = min(dist, length(part_pos - p) - params.part[i].impact_size);
        }
        return dist;
    }
    static __device__ __forceinline__ float workgroup_collision_signed_distance_particles(const WorkgroupCollisionParameters& params, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos = params.part[i].position;

            dist = min(dist, length(part_pos - p) - params.part[i].size);
        }
        return dist;
    }
    static __device__ __forceinline__ float workgroup_collision_signed_distance_particles_capsule(const WorkgroupCollisionParameters& params, float3 p, int part_offset, int part_count, float stretching) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float3 part_pos2 = part_pos - params.part[i].velocity * stretching;
            dist             = min(dist, signed_distance_capsule(p, part_pos, part_pos2, params.part[i].size));
        }

        return dist;
    }
    static __device__ __forceinline__ float workgroup_collision_signed_distance_particles_and_speed(const WorkgroupCollisionParameters& params, float3 p, int part_offset, int part_count, float3& extra_speed) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        float dist_check     = 1.0f;
        float inv_dist_check = 1.0f / dist_check;

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float local_dist = length(part_pos - p) - params.part[i].size;

            float local_influence = 1.0f - clamp(local_dist, 0.0f, dist_check) * inv_dist_check;
            extra_speed += local_influence * ((params.part[i].velocity + qrot(part_pos - p, params.part[i].rotational_speed)) - (part_pos - p));

            dist = min(dist, local_dist);
        }
        return dist;
    }
    static __device__ __forceinline__ float workgroup_collision_signed_distance_particles_capsule_and_speed(const WorkgroupCollisionParameters& params, float3 p, int part_offset, int part_count, float3& extra_speed, float stretching) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        float dist_check     = 1.0f;
        float inv_dist_check = 1.0f / dist_check;

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float local_dist = signed_distance_capsule(p, part_pos, part_pos - params.part[i].velocity * stretching, params.part[i].size);

            float local_influence = 1.0f - clamp(local_dist, 0.0f, dist_check) * inv_dist_check;
            extra_speed += local_influence * ((params.part[i].velocity + qrot(part_pos - p, params.part[i].rotational_speed)) - (part_pos - p));
            dist = min(dist, local_dist);
        }
        return dist;
    }

    static __device__ __forceinline__ float workgroup_collision_signed_distance_distance_op(const WorkgroupCollisionParameters& params, float3 p, DistanceOp op, bool get_speed, float3& extra_speed, float& extra_mask_weight) {
        extra_mask_weight = 1.0f;
        extra_speed       = to_float3(0.0f);
        float4 size       = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);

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
            dist = get_speed ? workgroup_collision_signed_distance_particles_and_speed(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed) : workgroup_collision_signed_distance_particles(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
            extra_speed *= op.params[5];
        } else if (op.type == 14) {
            dist = get_speed ? workgroup_collision_signed_distance_particles_capsule_and_speed(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed, op.params[6]) : workgroup_collision_signed_distance_particles_capsule(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, op.params[6]);
            extra_speed *= op.params[5];
        } else if (op.type == 17) {
            dist = workgroup_collision_signed_distance_particles_impact(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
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
            float anim_time           = params.time_in_seconds * op.params[5];
            float phase               = 1.0f;

            for (unsigned int i = 0; i < octaves; i++) {
                p = workgroup_collision_random_helper_rotation * p;

                float n = noise_in4_d_out1_d(to_float4(frequency * p, float(seed) + anim_time * phase), false);
                dist    = __fadd_rn(dist, __fmaf_rn(__fmul_rn(n, amplitude), 2.f, -amplitude));
                frequency *= lacunarity;
                amplitude *= gain;
                phase -= 0.01f;
            }
            dist += bias;
        } else if (op.type == 16) {
        }

        return dist * op.scale;
    }
    static __device__ __forceinline__ float workgroup_collision_get_collider_mask(const WorkgroupCollisionParameters& params, float3 p, int col_id, float& extra_mask_weight) {
        extra_mask_weight = 1.0f;
        float3 extra_speed;
        Collider e = params.collider[col_id];

        unsigned int stack_dist[8];

        unsigned int stack_len = 0;
        float dist_all         = 1e9f;

        for (int i = e.start_shapes; i < e.start_shapes + e.num_shapes; i++) {
            DistanceOp op = params.ops_collide[i];

            if (op.type < 99) {
                float local_extra_mask_weight = 1.0f;
                float dist                    = workgroup_collision_signed_distance_distance_op(params, p, op, true, extra_speed, local_extra_mask_weight);
                dist                          = __fadd_rn(__fmaf_rn(-local_extra_mask_weight, 1000.0f, dist), 1000.0f);
                stack_dist[stack_len]         = __float_as_uint(dist);
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist           = __uint_as_float(stack_dist[stack_len - 1]);
                float dist_2              = signed_distance_distance_op_modifier(p, op, orig_dist, extra_speed);
                stack_dist[stack_len - 1] = __float_as_uint(dist_2);
            } else if (op.type < 299) {
                float orig_dist0 = __uint_as_float(stack_dist[stack_len - 2]);
                float orig_dist1 = __uint_as_float(stack_dist[stack_len - 1]);

                float dist_3              = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                stack_dist[stack_len - 2] = __float_as_uint(dist_3);
                stack_len--;
            }
        }

        if (stack_len == 0) return dist_all;

        return __uint_as_float(stack_dist[0]);
    }
    static __device__ __forceinline__ float workgroup_collision_min_dist_to_colliders(const WorkgroupCollisionParameters& params, float3 p) {
        float min_dist = 1.0e9f;

        if (params.bbox_collision_mask != 0) {
            if ((params.bbox_collision_mask & 1) != 0) min_dist = min(min_dist, p.z - 0.5f);
            if ((params.bbox_collision_mask & 2) != 0) min_dist = min(min_dist, -(p.z - (params.size.z - 0.5f)));
            if ((params.bbox_collision_mask & 4) != 0) min_dist = min(min_dist, p.x - 0.5f);
            if ((params.bbox_collision_mask & 8) != 0) min_dist = min(min_dist, -(p.x - (params.size.x - 0.5f)));
            if ((params.bbox_collision_mask & 16) != 0) min_dist = min(min_dist, p.y - 0.5f);
            if ((params.bbox_collision_mask & 32) != 0) min_dist = min(min_dist, -(p.y - (params.size.y - 0.5f)));
        }

        for (int collider_id = 0; collider_id < params.collider_count; collider_id++) {
            Collider e = params.collider[collider_id];
            if ((e.flags & (1 << 4)) == 0) continue;

            float local_mask;
            float dist = workgroup_collision_get_collider_mask(params, p, collider_id, local_mask);
            min_dist   = min(min_dist, dist);
        }
        return min_dist;
    }
    __global__ void workgroup_collision(WorkgroupCollisionParameters params) {

        int3 gid   = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        int3 size2 = params.wg_collision_mask_8_output.size;
        if (any(greater_equal(gid, size2))) return;

        float voxelization_mask = load(params.voxelization_collider_mask_8_input, gid).x;
        if (voxelization_mask != 0.0f) {
            int3 lid = gid % 2;
            int idx  = lid.z * 4 + lid.y * 2 + lid.x;
            store(params.wg_collision_mask_8_output, gid, make_uint4(1, 0, 0, 0));
            image_atomic_or(params.wg_collision_mask_16_output, gid / 2, static_cast<unsigned int>(1 << idx));
            return;
        }

        float min_dist = workgroup_collision_min_dist_to_colliders(params, (8.0f * to_float3(gid)) + 4.0f);
        if (min_dist <= 8.0f) {
            int3 lid_2 = gid % 2;
            int idx_2  = lid_2.z * 4 + lid_2.y * 2 + lid_2.x;

            store(params.wg_collision_mask_8_output, gid, make_uint4(1, 0, 0, 0));
            image_atomic_or(params.wg_collision_mask_16_output, gid / 2, static_cast<unsigned int>(1 << idx_2));
        }
    }

    static __device__ const Matrix3 prepare_collision_random_helper_rotation = Matrix3(0.00f, 0.80f, 0.60f, -0.80f, 0.36f, -0.48f, -0.60f, -0.48f, 0.64f);

    static __device__ __forceinline__ float prepare_collision_signed_distance_particles_impact(const PrepareCollisionParameters& params, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            if (params.part[i].impact_size <= 0.0f) continue;
            float3 part_pos = params.part[i].impact_position;
            dist            = min(dist, length(part_pos - p) - params.part[i].impact_size);
        }
        return dist;
    }
    static __device__ __forceinline__ float prepare_collision_signed_distance_particles(const PrepareCollisionParameters& params, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos = params.part[i].position;

            dist = min(dist, length(part_pos - p) - params.part[i].size);
        }
        return dist;
    }
    static __device__ __forceinline__ float prepare_collision_signed_distance_particles_capsule(const PrepareCollisionParameters& params, float3 p, int part_offset, int part_count, float stretching) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float3 part_pos2 = part_pos - params.part[i].velocity * stretching;
            dist             = min(dist, signed_distance_capsule(p, part_pos, part_pos2, params.part[i].size));
        }

        return dist;
    }
    static __device__ __forceinline__ float prepare_collision_signed_distance_particles_and_speed(const PrepareCollisionParameters& params, float3 p, int part_offset, int part_count, float3& extra_speed) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        float dist_check     = 1.0f;
        float inv_dist_check = 1.0f / dist_check;

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float local_dist = length(part_pos - p) - params.part[i].size;

            float local_influence = 1.0f - clamp(local_dist, 0.0f, dist_check) * inv_dist_check;
            extra_speed += local_influence * ((params.part[i].velocity + qrot(part_pos - p, params.part[i].rotational_speed)) - (part_pos - p));

            dist = min(dist, local_dist);
        }
        return dist;
    }
    static __device__ __forceinline__ float prepare_collision_signed_distance_particles_capsule_and_speed(const PrepareCollisionParameters& params, float3 p, int part_offset, int part_count, float3& extra_speed, float stretching) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        float dist_check     = 1.0f;
        float inv_dist_check = 1.0f / dist_check;

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float local_dist = signed_distance_capsule(p, part_pos, part_pos - params.part[i].velocity * stretching, params.part[i].size);

            float local_influence = 1.0f - clamp(local_dist, 0.0f, dist_check) * inv_dist_check;
            extra_speed += local_influence * ((params.part[i].velocity + qrot(part_pos - p, params.part[i].rotational_speed)) - (part_pos - p));
            dist = min(dist, local_dist);
        }
        return dist;
    }

    static __device__ __forceinline__ float prepare_collision_signed_distance_distance_op(const PrepareCollisionParameters& params, float3 p, DistanceOp op, bool get_speed, float3& extra_speed, float& extra_mask_weight) {
        extra_mask_weight = 1.0f;
        extra_speed       = to_float3(0.0f);
        float4 size       = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
        float3 original_p = p;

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
            dist = get_speed ? prepare_collision_signed_distance_particles_and_speed(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed) : prepare_collision_signed_distance_particles(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
            extra_speed *= op.params[5];
        } else if (op.type == 14) {
            dist = get_speed ? prepare_collision_signed_distance_particles_capsule_and_speed(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed, op.params[6]) : prepare_collision_signed_distance_particles_capsule(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, op.params[6]);
            extra_speed *= op.params[5];
        } else if (op.type == 17) {
            dist = prepare_collision_signed_distance_particles_impact(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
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
            float anim_time           = params.time_in_seconds * op.params[5];
            float phase               = 1.0f;

            for (unsigned int i = 0; i < octaves; i++) {
                p = prepare_collision_random_helper_rotation * p;

                float n = noise_in4_d_out1_d(to_float4(frequency * p, float(seed) + anim_time * phase), false);
                dist    = __fadd_rn(dist, __fmaf_rn(__fmul_rn(n, amplitude), 2.f, -amplitude));
                frequency *= lacunarity;
                amplitude *= gain;
                phase -= 0.01f;
            }
            dist += bias;
        } else if (op.type == 16) {

            int mask_index    = __float_as_int(op.params[3]);
            int texture_index = __float_as_int(op.params[4]);

            float4 velocity_density = to_float4(0.0f);
            float mask              = 1.0f;
            float3 image_size, uvw;

            switch (texture_index) {
            case 0:
                image_size       = to_float3(params.animation_sdf_velocity0.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity0, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask0, uvw), mask_index);
                break;
            case 1:
                image_size       = to_float3(params.animation_sdf_velocity1.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity1, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask1, uvw), mask_index);
                break;
            case 2:
                image_size       = to_float3(params.animation_sdf_velocity2.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity2, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask2, uvw), mask_index);
                break;
            case 3:
                image_size       = to_float3(params.animation_sdf_velocity3.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity3, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask3, uvw), mask_index);
                break;
            }

            float3 velocity = to_float3(velocity_density);
            float density   = velocity_density.w;

            dist = density;

            dist = dist - op.params[0];

            extra_mask_weight = mask;
            extra_speed       = velocity;
            op.scale          = 1.0f;
        }

        return dist * op.scale;
    }
    static __device__ __forceinline__ float prepare_collision_get_collider_mask_closest(const PrepareCollisionParameters& params, float3 p, int col_id, int& closest, float3& extra_speed, float& extra_mask_weight, unsigned int (&shared_stack_dist)[512][8]) {
        extra_mask_weight = 1.0f;
        extra_speed       = to_float3(0.0f);
        Collider e        = params.collider[col_id];
        closest           = e.start_shapes;

        unsigned int liid = (threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z));

        unsigned int stack_len = 0;
        float dist_all         = 1e9f;

        for (int i = e.start_shapes; i < e.start_shapes + e.num_shapes; i++) {
            DistanceOp op = params.ops_collide[i];

            if (op.type < 99) {
                float local_extra_mask_weight = 1.0f;
                float3 local_extra_speed      = to_float3(0.0f);
                float dist                    = prepare_collision_signed_distance_distance_op(params, p, op, true, local_extra_speed, local_extra_mask_weight);
                dist                          = __fadd_rn(__fmaf_rn(-local_extra_mask_weight, 1000.0f, dist), 1000.0f);
                extra_speed += local_extra_speed * local_extra_mask_weight;

                shared_stack_dist[liid][stack_len] = pack_half(make_float2(dist, float(i)));
                stack_len++;
            } else if (op.type < 199) {
                float2 orig_dist_id        = unpack_half(shared_stack_dist[liid][stack_len - 1]);
                float orig_dist            = orig_dist_id.x;
                float3 local_extra_speed_2 = to_float3(0.0f);

                float dist_2 = signed_distance_distance_op_modifier(p, op, orig_dist, local_extra_speed_2);
                extra_speed += local_extra_speed_2;

                shared_stack_dist[liid][stack_len - 1] = pack_half(make_float2(dist_2, orig_dist_id.y));
            } else if (op.type < 299) {
                float2 orig_dist_id0 = unpack_half(shared_stack_dist[liid][stack_len - 2]);
                float2 orig_dist_id1 = unpack_half(shared_stack_dist[liid][stack_len - 1]);
                float orig_dist0     = orig_dist_id0.x;
                float orig_dist1     = orig_dist_id1.x;

                float dist_3 = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                int id_index = tell_me_which_input_wins(op, orig_dist0, orig_dist1);

                shared_stack_dist[liid][stack_len - 2] = pack_half(make_float2(dist_3, id_index == 1 ? orig_dist_id1.y : orig_dist_id0.y));
                stack_len--;
            }
        }

        if (stack_len == 0) return dist_all;

        float2 dist_id = unpack_half(shared_stack_dist[liid][0]);
        dist_all       = dist_id.x;
        closest        = int(dist_id.y);

        return dist_all;
    }
    static __device__ __forceinline__ float3 prepare_collision_get_collider_velocity(const PrepareCollisionParameters& params, float3 p, int emit_id, int shape_id) {
        DistanceOp op = params.ops_collide[shape_id];
        if (!op.is_moving) return to_float3(0.0f);

        float3 spd        = to_float3(0.0f);
        float3 original_p = p;

        p -= op.pos;
        p /= op.scale;
        p = qrot(p, qconj(op.rot));

        p = qrot(p, op.previous_rot);
        p *= op.previous_scale;
        p += op.previous_pos;

        return (original_p - p);
    }
    static __device__ __forceinline__ uint2 prepare_collision_encode(float4 v) {
        return make_uint2(pack_half(to_float2(v)), pack_half(swizzle<2, 3>(v)));
    }
    static __device__ __forceinline__ uint2 prepare_collision_process_collision_voxel(const PrepareCollisionParameters& params, float3 p, unsigned int (&shared_stack_dist)[512][8]) {
        int num_colliding = 0;
        float3 v          = to_float3(0.0f);
        for (int collider_id = 0; collider_id < params.collider_count; collider_id++) {
            Collider e = params.collider[collider_id];
            if ((e.flags & (1 << 4)) == 0) continue;

            int closest = -1;
            float3 extra_speed;
            float local_mask;
            float dist = prepare_collision_get_collider_mask_closest(params, p, collider_id, closest, extra_speed, local_mask, shared_stack_dist);

            if (dist < 0.5f) {
                v += e.velocity_transfer_volume * (e.velocity_transfer_volume * prepare_collision_get_collider_velocity(params, p, collider_id, closest) + extra_speed);
                num_colliding++;
            }
        }

        return prepare_collision_encode(to_float4(v, num_colliding));
    }
    static __device__ __forceinline__ float4 prepare_collision_decode(int3 lid, uint2 (&shared_collision)[9][9][9]) {
        uint2 m = shared_collision[lid.z][lid.y][lid.x];
        return to_float4(unpack_half(m.x), unpack_half(m.y));
    }
    __global__ void prepare_collision_kernel(PrepareCollisionParameters params) {
        __shared__ unsigned int shared_stack_dist[512][8];
        __shared__ uint2 shared_collision[9][9][9];
        int3 wid                       = to_int3((make_uint3(blockIdx.x, blockIdx.y, blockIdx.z)));
        int3 gid                       = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        unsigned int wg_collision_mask = load_uint(params.wg_collision_mask_input, wid).x;
        if (wg_collision_mask == 0) {
            store(params.collision0_output, gid, to_uint4(255));
            return;
        }

        int3 lid   = to_int3((make_uint3(threadIdx.x, threadIdx.y, threadIdx.z)));
        int lindex = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));

        {
            shared_collision[lid.z][lid.y][lid.x] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(lid.x, lid.y, lid.z)), shared_stack_dist);
        }

        if (lindex < 1 * 64) shared_collision[8][lid.y][lid.x] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(lid.x, lid.y, 8)), shared_stack_dist);
        else if (lindex < 2 * 64) shared_collision[lid.y][8][lid.x] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(lid.x, 8, lid.y)), shared_stack_dist);
        else if (lindex < 3 * 64) shared_collision[lid.y][lid.x][8] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(8, lid.x, lid.y)), shared_stack_dist);
        else if (lindex < 4 * 64 && lindex < 3 * 64 + 8) shared_collision[8][8][lid.x] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(lid.x, 8, 8)), shared_stack_dist);
        else if (lindex < 5 * 64 && lindex < 4 * 64 + 8) shared_collision[8][lid.x][8] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(8, lid.x, 8)), shared_stack_dist);
        else if (lindex < 6 * 64 && lindex < 5 * 64 + 8) shared_collision[lid.x][8][8] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(8, 8, lid.x)), shared_stack_dist);
        else if (lindex < 7 * 64 && lindex < 6 * 64 + 1) shared_collision[8][8][8] = prepare_collision_process_collision_voxel(params, to_float3(8 * wid + make_int3(8, 8, 8)), shared_stack_dist);

        __threadfence_block();
        __syncthreads();

        {
            float4 q000 = prepare_collision_decode(lid + make_int3(+0, +0, 0), shared_collision);
            float4 q100 = prepare_collision_decode(lid + make_int3(+1, +0, 0), shared_collision);
            float4 q010 = prepare_collision_decode(lid + make_int3(+0, +1, 0), shared_collision);
            float4 q110 = prepare_collision_decode(lid + make_int3(+1, +1, 0), shared_collision);
            float4 q001 = prepare_collision_decode(lid + make_int3(+0, +0, 1), shared_collision);
            float4 q101 = prepare_collision_decode(lid + make_int3(+1, +0, 1), shared_collision);
            float4 q011 = prepare_collision_decode(lid + make_int3(+0, +1, 1), shared_collision);
            float4 q111 = prepare_collision_decode(lid + make_int3(+1, +1, 1), shared_collision);

            float num         = 0.0f;
            float3 v          = to_float3(0.0f);
            unsigned int mask = 255;
            if (q000.w > 0.0f) {
                num += q000.w;
                v += to_float3(q000) * q000.w;
                mask &= 0xFE;
            }
            if (q100.w > 0.0f) {
                num += q100.w;
                v += to_float3(q100) * q100.w;
                mask &= 0xFD;
            }
            if (q010.w > 0.0f) {
                num += q010.w;
                v += to_float3(q010) * q010.w;
                mask &= 0xFB;
            }
            if (q110.w > 0.0f) {
                num += q110.w;
                v += to_float3(q110) * q110.w;
                mask &= 0xF7;
            }
            if (q001.w > 0.0f) {
                num += q001.w;
                v += to_float3(q001) * q001.w;
                mask &= 0xEF;
            }
            if (q101.w > 0.0f) {
                num += q101.w;
                v += to_float3(q101) * q101.w;
                mask &= 0xDF;
            }
            if (q011.w > 0.0f) {
                num += q011.w;
                v += to_float3(q011) * q011.w;
                mask &= 0xBF;
            }
            if (q111.w > 0.0f) {
                num += q111.w;
                v += to_float3(q111) * q111.w;
                mask &= 0x7F;
            }
            v /= num;

            if (mask != 255) store(params.velocity_output, gid, to_float4(v * params.reciprocal_timestep / 100.0f, 0.0f));
            store(params.collision0_output, gid, to_uint4(mask));
        }
    }

    __global__ void collision_boundaries(CollisionBoundariesParameters params) {

        int2 gid = to_int2(to_uint2(make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));

        int3 idxs[3] = {swizzle<2, 0, 1>(to_int3(gid, params.offset)), swizzle<0, 2, 1>(to_int3(gid, params.offset)), (to_int3(gid, params.offset))};
        int3 idx     = idxs[params.dir_id];

        if (params.should_set) {
            store(params.collision_output, idx, to_uint4(params.face_mask, to_uint3(0)));
        } else {
            unsigned int mask = load_uint(params.collision_input, idx).x & params.face_mask;
            store(params.collision_output, idx, to_uint4(mask, to_uint3(0)));
            if (params.is_top_level) store(params.velocity_output, idx, to_float4(0.0f));
        }
    }

    __global__ void extrapolate(ExtrapolateParameters params) {

        int3 gid                  = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float4 initial_voxel_data = load(params.voxel_input, gid);

        unsigned int wg_collision_mask = load_uint(params.wg_collision_mask_8_input, (gid / 8) / params.upscale).x;
        if (wg_collision_mask == 0) {

            store(params.voxel_output, gid, initial_voxel_data);
            return;
        }

        unsigned int voxel_collider_mask = load_uint(params.collision_input, gid / params.upscale).x;
        if (voxel_collider_mask == 255) {

            store(params.voxel_output, gid, initial_voxel_data);
            return;
        }

        float w           = 0.0f;
        float4 voxel_data = to_float4(0.0f);
        for (int k = -1; k <= 1; k++)
            for (int j = -1; j <= 1; j++)
                for (int i = -1; i <= 1; i++) {
                    unsigned int neighbor_collider_mask = load_uint(params.collision_input, (gid + make_int3(i, j, k)) / params.upscale).x;

                    float weight = neighbor_collider_mask == 255 ? 1 : 0;
                    w += weight;
                    voxel_data += weight * load(params.voxel_input, gid + make_int3(i, j, k));
                }
        voxel_data /= mix(float((2 * 1 + 1) * (2 * 1 + 1) * (2 * 1 + 1)), max(1.0e-3f, w), params.fudge);

        store(params.voxel_output, gid, voxel_data);
    }

    void reduce_collision(Grid& grid, ::cuda::stream_ref stream) {
        clear_field(grid.voxelization_groups, make_float4(0, 0, 0, 0), stream);
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.velocity_coarse.size.x + 7) / 8, (grid.velocity_coarse.size.y + 7) / 8, (grid.velocity_coarse.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), collision_reduce, CollisionReduceParameters{grid.voxelization_mask, grid.voxelization_groups, to_float3(1.f) / to_float3((grid.size + 3) / 4)});
    }
    void extrapolate_scalars(Grid& grid, Field<Format::byte_uint> obstacles, ::cuda::stream_ref stream) {
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), extrapolate, ExtrapolateParameters{grid.state.scalars, obstacles, grid.collision_groups, grid.next.scalars, 1, .86f});
    }
    void prepare_collision(Grid& grid, std::span<PressureLevel> levels, const Scene& scene, float reciprocal_timestep, unsigned int boundary_mask, float time, ::cuda::stream_ref stream) {
        clear_field(grid.collision_groups, make_float4(0, 0, 0, 0), stream);
        clear_field(grid.collision_tiles, make_float4(0, 0, 0, 0), stream);
        WorkgroupCollisionParameters groups;
        groups.voxelization_collider_mask_8_input = grid.voxelization_groups;
        groups.wg_collision_mask_8_output         = grid.collision_groups;
        groups.wg_collision_mask_16_output        = grid.collision_tiles;
        groups.collider_count                     = scene.collider_count;
        groups.ops_collide                        = scene.collision_storage.data();
        groups.part                               = scene.particle_storage.data();
        groups.size                               = grid.size;
        groups.time_in_seconds                    = time;
        groups.bbox_collision_mask                = boundary_mask;
        for (int i = 0; i < scene.collider_count; ++i) groups.collider[i] = scene.colliders[i];
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.collision_groups.size.x + 7) / 8, (grid.collision_groups.size.y + 7) / 8, (grid.collision_groups.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), workgroup_collision, groups);
        PrepareCollisionParameters params;
        params.wg_collision_mask_input = grid.collision_groups;
        params.velocity_output         = grid.next.velocity;
        params.collision0_output       = levels[0].obstacles;
        params.animation_sdf_velocity0 = scene.animation_velocity[0];
        params.animation_mask0         = scene.animation_mask[0];
        params.animation_sdf_velocity1 = scene.animation_velocity[1];
        params.animation_mask1         = scene.animation_mask[1];
        params.animation_sdf_velocity2 = scene.animation_velocity[2];
        params.animation_mask2         = scene.animation_mask[2];
        params.animation_sdf_velocity3 = scene.animation_velocity[3];
        params.animation_mask3         = scene.animation_mask[3];
        params.collider_count          = scene.collider_count;
        params.ops_collide             = scene.collision_storage.data();
        params.part                    = scene.particle_storage.data();
        params.reciprocal_timestep     = reciprocal_timestep;
        params.time_in_seconds         = time;
        for (int i = 0; i < scene.collider_count; ++i) params.collider[i] = scene.colliders[i];
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), prepare_collision_kernel, params);
        for (int level = 0; level < static_cast<int>(levels.size()); ++level) {
            if (level) clear_field(levels[level].obstacles, make_float4(255, 255, 255, 255), stream);
            for (int face = 0; face < 6; ++face) {
                if (!(boundary_mask & (1u << face))) continue;
                int axis      = face < 2 ? 2 : face < 4 ? 0 : 1;
                int3 extent   = levels[level].obstacles.size;
                int dimension = axis == 0 ? extent.x : axis == 1 ? extent.y : extent.z;
                CollisionBoundariesParameters boundary;
                boundary.collision_input  = levels[level].obstacles;
                boundary.collision_output = levels[level].obstacles;
                boundary.velocity_output  = grid.next.velocity;
                boundary.offset           = face & 1 ? dimension - 1 : 0;
                boundary.face_mask        = axis == 0 ? (face & 1 ? 0x55u : 0xaau) : axis == 1 ? (face & 1 ? 0x33u : 0xccu) : (face & 1 ? 0x0fu : 0xf0u);
                boundary.dir_id           = axis;
                boundary.is_top_level     = level == 0;
                boundary.should_set       = false;
                int nx                    = axis == 0 ? extent.y : extent.x;
                int ny                    = axis == 2 ? extent.y : extent.z;
                ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((nx + 15) / 16, (ny + 15) / 16, 1)), ::cuda::block_dims<16, 16, 1>()), collision_boundaries, boundary);
            }
        }
    }

}
