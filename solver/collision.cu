/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-27
 */

#include "collision.cuh"
#include "grid_device.cuh"
#include "scene_device.cuh"
#include <cuda/launch>
namespace pyro {
    struct WorkgroupCollisionParameters {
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
        Collider collider[8]{};
        int collider_count{};
        const DistanceOp* ops_collide{};
        const Particle* part{};
        float reciprocal_timestep{};
        float time_in_seconds{};
    };
    struct CollisionBoundariesParameters {
        Field<Format::byte_uint> collision_input;
        Field<Format::byte_uint> collision_output;
        Field<Format::half4> velocity_output;
        int offset;
        unsigned int face_mask;
        unsigned int dir_id;
        bool is_top_level;
        bool should_set;
    };
    struct ExtrapolateParameters {
        Field<Format::half4> voxel_input;
        Field<Format::byte_uint> collision_input;
        Field<Format::word_uint> wg_collision_mask_8_input;
        Field<Format::half4> voxel_output;
        int upscale;
        float fudge;
    };

    static __device__ __forceinline__ float workgroup_collision_get_collider_mask(const WorkgroupCollisionParameters& params, float3 p, int col_id) {
        // ============================================================================
        // Reduce the Coarse Collider Shape Stack
        // Push primitive distances, replace the top entry for modifiers, and combine pairs for blends.
        // The integer stack stores the FP32 distance bit patterns.
        // ============================================================================
        float3 extra_speed;
        Collider e = params.collider[col_id];
        unsigned int stack_dist[8];
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;
        for (int i = e.start_shapes; i < e.start_shapes + e.num_shapes; i++) {
            DistanceOp op = params.ops_collide[i];
            if (op.type < 99) {
                float dist            = evaluate_shape_distance(params.part, params.time_in_seconds, false, p, op, extra_speed);
                dist                  = __fadd_rn(__fmaf_rn(-1.0f, 1000.0f, dist), 1000.0f);
                stack_dist[stack_len] = __float_as_uint(dist);
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist           = __uint_as_float(stack_dist[stack_len - 1]);
                float dist_2              = signed_distance_distance_op_modifier(p, op, orig_dist, extra_speed);
                stack_dist[stack_len - 1] = __float_as_uint(dist_2);
            } else if (op.type < 299) {
                float orig_dist0          = __uint_as_float(stack_dist[stack_len - 2]);
                float orig_dist1          = __uint_as_float(stack_dist[stack_len - 1]);
                float dist_3              = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                stack_dist[stack_len - 2] = __float_as_uint(dist_3);
                stack_len--;
            }
        }
        if (stack_len == 0) return dist_all;
        return __uint_as_float(stack_dist[0]);
    }
    static __device__ __forceinline__ float workgroup_collision_min_dist_to_colliders(const WorkgroupCollisionParameters& params, float3 p) {
        // ============================================================================
        // Find the Nearest Coarse Obstacle
        // Take the minimum signed distance to enabled domain planes and volume colliders.
        // ============================================================================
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
            float dist = workgroup_collision_get_collider_mask(params, p, collider_id);
            min_dist   = min(min_dist, dist);
        }
        return min_dist;
    }
    __global__ void workgroup_collision(WorkgroupCollisionParameters params) {
        // ============================================================================
        // Mark Active Collision Groups
        // Sample at 8 * gid + 4. A distance <= 8 enables the group.
        // Pack each group's flag into its parent 16-cell tile at bit x + 2 * y + 4 * z.
        // ============================================================================
        int3 gid   = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        int3 size2 = params.wg_collision_mask_8_output.size;
        if (any(greater_equal(gid, size2))) return;
        float min_dist = workgroup_collision_min_dist_to_colliders(params, (8.0f * to_float3(gid)) + 4.0f);
        if (min_dist <= 8.0f) {
            int3 lid_2 = gid % 2;
            int idx_2  = lid_2.z * 4 + lid_2.y * 2 + lid_2.x;
            store(params.wg_collision_mask_8_output, gid, make_uint4(1, 0, 0, 0));
            image_atomic_or(params.wg_collision_mask_16_output, gid / 2, static_cast<unsigned int>(1 << idx_2));
        }
    }

    static __device__ __forceinline__ float prepare_collision_get_collider_mask_closest(const PrepareCollisionParameters& params, float3 p, int col_id, int& closest, float3& extra_speed, unsigned int (&shared_stack_dist)[512][8]) {
        // ============================================================================
        // Track Distance and Shape Identity
        // Each thread owns a stack of packed half-precision (distance, shape ID) pairs.
        // Keep the winning shape ID through blends so motion can be evaluated for that shape.
        // ============================================================================
        extra_speed            = to_float3(0.0f);
        Collider e             = params.collider[col_id];
        closest                = e.start_shapes;
        unsigned int liid      = (threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z));
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;
        for (int i = e.start_shapes; i < e.start_shapes + e.num_shapes; i++) {
            DistanceOp op = params.ops_collide[i];
            if (op.type < 99) {
                float3 local_extra_speed = to_float3(0.0f);
                float dist               = evaluate_shape_distance(params.part, params.time_in_seconds, false, p, op, local_extra_speed);
                dist                     = __fadd_rn(__fmaf_rn(-1.0f, 1000.0f, dist), 1000.0f);
                extra_speed += local_extra_speed;
                shared_stack_dist[liid][stack_len] = pack_half(make_float2(dist, float(i)));
                stack_len++;
            } else if (op.type < 199) {
                float2 orig_dist_id        = unpack_half(shared_stack_dist[liid][stack_len - 1]);
                float orig_dist            = orig_dist_id.x;
                float3 local_extra_speed_2 = to_float3(0.0f);
                float dist_2               = signed_distance_distance_op_modifier(p, op, orig_dist, local_extra_speed_2);
                extra_speed += local_extra_speed_2;
                shared_stack_dist[liid][stack_len - 1] = pack_half(make_float2(dist_2, orig_dist_id.y));
            } else if (op.type < 299) {
                float2 orig_dist_id0                   = unpack_half(shared_stack_dist[liid][stack_len - 2]);
                float2 orig_dist_id1                   = unpack_half(shared_stack_dist[liid][stack_len - 1]);
                float orig_dist0                       = orig_dist_id0.x;
                float orig_dist1                       = orig_dist_id1.x;
                float dist_3                           = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                int id_index                           = tell_me_which_input_wins(op, orig_dist0, orig_dist1);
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
    static __device__ __forceinline__ float3 prepare_collision_get_collider_velocity(const PrepareCollisionParameters& params, float3 p, int shape_id) {
        // ============================================================================
        // Recover Collider Displacement
        // Undo the current pose and apply the previous pose to the same local point.
        // The difference is motion over one step, converted to a velocity when the mask is written.
        // ============================================================================
        DistanceOp op = params.ops_collide[shape_id];
        if (!op.is_moving) return to_float3(0.0f);
        float3 original_p = p;
        p -= op.pos;
        p /= op.scale;
        p = qrot(p, qconj(op.rot));
        p = qrot(p, op.previous_rot);
        p *= op.previous_scale;
        p += op.previous_pos;
        return (original_p - p);
    }
    static __device__ __forceinline__ uint2 prepare_collision_encode(float4 v) { return make_uint2(pack_half(to_float2(v)), pack_half(swizzle<2, 3>(v))); }
    static __device__ __forceinline__ uint2 prepare_collision_process_collision_voxel(const PrepareCollisionParameters& params, float3 p, unsigned int (&shared_stack_dist)[512][8]) {
        // ============================================================================
        // Gather Corner Contacts
        // Count every volume collider with distance < 0.5.
        // Pack the sum of transferred motion in xyz and the number of contacts in w.
        // ============================================================================
        int num_colliding = 0;
        float3 v          = to_float3(0.0f);
        for (int collider_id = 0; collider_id < params.collider_count; collider_id++) {
            Collider e = params.collider[collider_id];
            if ((e.flags & (1 << 4)) == 0) continue;
            int closest = -1;
            float3 extra_speed;
            float dist = prepare_collision_get_collider_mask_closest(params, p, collider_id, closest, extra_speed, shared_stack_dist);
            if (dist < 0.5f) {
                v += e.velocity_transfer_volume * (e.velocity_transfer_volume * prepare_collision_get_collider_velocity(params, p, closest) + extra_speed);
                num_colliding++;
            }
        }
        return prepare_collision_encode(to_float4(v, num_colliding));
    }
    static __device__ __forceinline__ float4 prepare_collision_decode(int3 lid, uint2 (&shared_collision)[9][9][9]) {
        uint2 m = shared_collision[lid.z][lid.y][lid.x];
        return to_float4(unpack_half(m.x), unpack_half(m.y));
    }

    // ============================================================================
    // Voxel Collision Preparation
    // Inactive groups write an all-fluid mask and skip distance evaluation.
    // ============================================================================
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

        // ============================================================================
        // Stage Collider Samples in Shared Memory
        // Sample the 8-cell tile and its positive faces, edges, and corner in a 9 x 9 x 9 array.
        // Synchronize before each cell reads its eight corner samples.
        // ============================================================================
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

        // ============================================================================
        // Assemble Corner Masks and Collider Velocity
        // Bit x + 2 * y + 4 * z is cleared when the corresponding corner has a contact.
        // Average corner motion with q.w as the weight, then multiply by reciprocal_timestep / 100.
        // ============================================================================
        {
            float4 q000       = prepare_collision_decode(lid + make_int3(+0, +0, 0), shared_collision);
            float4 q100       = prepare_collision_decode(lid + make_int3(+1, +0, 0), shared_collision);
            float4 q010       = prepare_collision_decode(lid + make_int3(+0, +1, 0), shared_collision);
            float4 q110       = prepare_collision_decode(lid + make_int3(+1, +1, 0), shared_collision);
            float4 q001       = prepare_collision_decode(lid + make_int3(+0, +0, 1), shared_collision);
            float4 q101       = prepare_collision_decode(lid + make_int3(+1, +0, 1), shared_collision);
            float4 q011       = prepare_collision_decode(lid + make_int3(+0, +1, 1), shared_collision);
            float4 q111       = prepare_collision_decode(lid + make_int3(+1, +1, 1), shared_collision);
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

    // ============================================================================
    // Domain Boundary Masks
    // Clear the corner bits on the closed side of the selected face.
    // The finest level also zeros velocity on that face.
    // ============================================================================
    __global__ void collision_boundaries(CollisionBoundariesParameters params) {
        int2 gid     = to_int2(to_uint2(make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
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

    // ============================================================================
    // Scalar Extrapolation Near Colliders
    // Copy fully fluid cells through. The collision grid remains at base resolution when scalars are upscaled.
    // ============================================================================
    __global__ void extrapolate(ExtrapolateParameters params) {
        int3 gid                       = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float4 initial_voxel_data      = load(params.voxel_input, gid);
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

        // ============================================================================
        // Extrapolate from Fluid Neighbors
        // Sum the 3 x 3 x 3 samples whose corner mask is 255.
        // Divide by mix(27, max(fluid_neighbor_count, 0.001), fudge).
        // ============================================================================
        float w           = 0.0f;
        float4 voxel_data = to_float4(0.0f);
        for (int k = -1; k <= 1; k++)
            for (int j = -1; j <= 1; j++)
                for (int i = -1; i <= 1; i++) {
                    unsigned int neighbor_collider_mask = load_uint(params.collision_input, (gid + make_int3(i, j, k)) / params.upscale).x;
                    float weight                        = neighbor_collider_mask == 255 ? 1 : 0;
                    w += weight;
                    voxel_data += weight * load(params.voxel_input, gid + make_int3(i, j, k));
                }
        voxel_data /= mix(float((2 * 1 + 1) * (2 * 1 + 1) * (2 * 1 + 1)), max(1.0e-3f, w), params.fudge);
        store(params.voxel_output, gid, voxel_data);
    }
    void Collision::extrapolate_scalars(Grid& grid, Field<Format::byte_uint> obstacles, float collider_removal_amplifier, ::cuda::stream_ref stream) {
        // ============================================================================
        // Prepare Scalar Inputs for Advection
        // Write base and optional upscaled extrapolation to their alternate fields.
        // ============================================================================
        auto launch = ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
        ::cuda::launch(stream, launch, extrapolate,
            ExtrapolateParameters{
                .voxel_input               = grid.state.scalars,
                .collision_input           = obstacles,
                .wg_collision_mask_8_input = grid.collision_groups,
                .voxel_output              = grid.next.scalars,
                .upscale                   = 1,
                .fudge                     = collider_removal_amplifier,
            });
        if (grid.upscale > 1) {
            auto size            = grid.upscaled_scalars[0].size;
            auto upscaled_launch = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
            ::cuda::launch(stream, upscaled_launch, extrapolate,
                ExtrapolateParameters{
                    .voxel_input               = grid.upscaled_scalars[0],
                    .collision_input           = obstacles,
                    .wg_collision_mask_8_input = grid.collision_groups,
                    .voxel_output              = grid.upscaled_scalars[1],
                    .upscale                   = grid.upscale,
                    .fudge                     = collider_removal_amplifier,
                });
        }
    }

    void Collision::prepare(Grid& grid, std::span<PressureLevel> levels, const Scene& scene, float reciprocal_timestep, unsigned int boundary_mask, float time, ::cuda::stream_ref stream) {
        // ============================================================================
        // Build Workgroup and Tile Masks
        // Clear the packed flags before the coarse collision pass sets active bits.
        // ============================================================================
        clear_field(grid.collision_groups, make_float4(0, 0, 0, 0), stream);
        clear_field(grid.collision_tiles, make_float4(0, 0, 0, 0), stream);
        WorkgroupCollisionParameters groups;
        groups.wg_collision_mask_8_output  = grid.collision_groups;
        groups.wg_collision_mask_16_output = grid.collision_tiles;
        groups.collider_count              = scene.collider_count;
        groups.ops_collide                 = scene.collision_storage.data();
        groups.part                        = scene.particle_storage.data();
        groups.size                        = grid.size;
        groups.time_in_seconds             = time;
        groups.bbox_collision_mask         = boundary_mask;
        for (int i = 0; i < scene.collider_count; ++i) groups.collider[i] = scene.colliders[i];
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.collision_groups.size.x + 7) / 8, (grid.collision_groups.size.y + 7) / 8, (grid.collision_groups.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), workgroup_collision, groups);

        // ============================================================================
        // Resolve Voxel Collisions
        // Write the fine pressure obstacles and impose collider motion on grid.next.velocity.
        // ============================================================================
        PrepareCollisionParameters params;
        params.wg_collision_mask_input = grid.collision_groups;
        params.velocity_output         = grid.next.velocity;
        params.collision0_output       = levels[0].obstacles;
        params.collider_count          = scene.collider_count;
        params.ops_collide             = scene.collision_storage.data();
        params.part                    = scene.particle_storage.data();
        params.reciprocal_timestep     = reciprocal_timestep;
        params.time_in_seconds         = time;
        for (int i = 0; i < scene.collider_count; ++i) params.collider[i] = scene.colliders[i];
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), prepare_collision_kernel, params);

        // ============================================================================
        // Apply Domain Boundaries Across Pressure Levels
        // Start coarse masks as all fluid, then close the configured faces on every level.
        // ============================================================================
        for (int level = 0; level < static_cast<int>(levels.size()); ++level) {
            if (level) clear_field(levels[level].obstacles, make_float4(255, 255, 255, 255), stream);
            for (int face = 0; face < 6; ++face) {
                if (!(boundary_mask & (1u << face))) continue;
                int axis      = face < 2 ? 2 : face < 4 ? 0 : 1;
                int3 extent   = levels[level].obstacles.size;
                int dimension = axis == 0 ? extent.x : axis == 1 ? extent.y : extent.z;
                CollisionBoundariesParameters boundary{
                    .collision_input  = levels[level].obstacles,
                    .collision_output = levels[level].obstacles,
                    .velocity_output  = grid.next.velocity,
                    .offset           = face & 1 ? dimension - 1 : 0,
                    .face_mask        = axis == 0 ? (face & 1 ? 0x55u : 0xaau)
                                      : axis == 1 ? (face & 1 ? 0x33u : 0xccu)
                                                  : (face & 1 ? 0x0fu : 0xf0u),
                    .dir_id           = static_cast<unsigned int>(axis),
                    .is_top_level     = level == 0,
                    .should_set       = false,
                };
                int nx = axis == 0 ? extent.y : extent.x;
                int ny = axis == 2 ? extent.y : extent.z;
                ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((nx + 15) / 16, (ny + 15) / 16, 1)), ::cuda::block_dims<16, 16, 1>()), collision_boundaries, boundary);
            }
        }
    }
}
