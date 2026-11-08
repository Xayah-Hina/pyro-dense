/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-08
 */

#include "forces.cuh"
#include "scene_device.cuh"
#include <cuda/launch>
namespace pyro {
    struct VelocityReductionParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half4> reduced_velocity_output{};
        float3 reciprocal_size{};
    };
    struct VorticityParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half4> vorticity_output{};
    };
    struct VorticityConfinementParameters {
        Field<Format::half4> vorticity_input{};
        Field<Format::half4> velocity_input{};
        Field<Format::half4> voxel_input{};
        Field<Format::half4> vorticity_small_input{};
        Field<Format::half4> velocity_coarse_input{};
        Field<Format::half4> velocity_output{};
        int3 size{};
        float dt{};
        VorticityConfig config;
    };
    __global__ void velocity_reduction(VelocityReductionParameters params) {
        // ============================================================================
        // Reduce Fine Velocity by Four
        // Average eight trilinear samples at 4 * gid + 1 + 2 * offset, offset in {0, 1}^3.
        // Each sample averages eight fine cells, giving one mean per 4 x 4 x 4 region.
        // ============================================================================
        int3 gid   = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float3 uvw = (to_float3((4 * gid + 1)) * params.reciprocal_size);
        float3 sum = to_float3(0.0f);
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 0, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 0, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 2, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 2, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 0, 2)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 0, 2)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 2, 2)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 2, 2)));
        store(params.reduced_velocity_output, gid, to_float4(sum / 8.0f, 0.0f));
    }
    __global__ void vorticity(VorticityParameters params) {
        // ============================================================================
        // Compute Curl at Grid Vertices
        // For each derivative, subtract the means of the four cells on opposite faces.
        // curl = (dwdy - dvdz, dudz - dwdx, dvdx - dudy).
        // Zero the curl at the low coordinate faces.
        // ============================================================================
        int3 index   = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        int3 upper   = make_int3(index.x, index.y, index.z);
        int3 lower   = upper - 1;
        float3 v_wsd = to_float3(load(params.velocity_input, make_int3(lower.x, lower.y, lower.z)));
        float3 v_esd = to_float3(load(params.velocity_input, make_int3(upper.x, lower.y, lower.z)));
        float3 v_wnd = to_float3(load(params.velocity_input, make_int3(lower.x, upper.y, lower.z)));
        float3 v_end = to_float3(load(params.velocity_input, make_int3(upper.x, upper.y, lower.z)));
        float3 v_wsu = to_float3(load(params.velocity_input, make_int3(lower.x, lower.y, upper.z)));
        float3 v_esu = to_float3(load(params.velocity_input, make_int3(upper.x, lower.y, upper.z)));
        float3 v_wnu = to_float3(load(params.velocity_input, make_int3(lower.x, upper.y, upper.z)));
        float3 v_enu = to_float3(load(params.velocity_input, make_int3(upper.x, upper.y, upper.z)));
        float dvdx   = 0.25f * ((v_esd.y + v_end.y + v_esu.y + v_enu.y) - (v_wsd.y + v_wnd.y + v_wsu.y + v_wnu.y));
        float dwdx   = 0.25f * ((v_esd.z + v_end.z + v_esu.z + v_enu.z) - (v_wsd.z + v_wnd.z + v_wsu.z + v_wnu.z));
        float dudy   = 0.25f * ((v_wnd.x + v_end.x + v_wnu.x + v_enu.x) - (v_wsd.x + v_esd.x + v_wsu.x + v_esu.x));
        float dwdy   = 0.25f * ((v_wnd.z + v_end.z + v_wnu.z + v_enu.z) - (v_wsd.z + v_esd.z + v_wsu.z + v_esu.z));
        float dudz   = 0.25f * ((v_wsu.x + v_esu.x + v_wnu.x + v_enu.x) - (v_wsd.x + v_esd.x + v_wnd.x + v_end.x));
        float dvdz   = 0.25f * ((v_wsu.y + v_esu.y + v_wnu.y + v_enu.y) - (v_wsd.y + v_esd.y + v_wnd.y + v_end.y));
        float3 w     = make_float3(dwdy - dvdz, dudz - dwdx, dvdx - dudy);
        if (any(equal(index, to_int3(0)))) w = to_float3(0.0f);
        store(params.vorticity_output, index, to_float4(w, 0.0f));
    }

    // ============================================================================
    // Vorticity Confinement
    // Apply confinement in the direction cross(grad(|curl|) / (|grad(|curl|)| + epsilon), curl).
    // ============================================================================
    static __device__ __forceinline__ uint2 vorticity_confinement_fetch_and_encode(const VorticityConfinementParameters& params, int3 idx) {
        // ============================================================================
        // Pack Curl and Its Magnitude
        // Clamp to interior vertices and store (curl.x, curl.y, curl.z, |curl|) as two half pairs.
        // ============================================================================
        int3 idx2 = clamp(idx, to_int3(1), params.size - 1);
        float3 w  = to_float3(load(params.vorticity_input, idx2));
        return make_uint2(pack_half(to_float2(w)), pack_half(make_float2(w.z, length(w))));
    }
    static __device__ __forceinline__ float4 vorticity_confinement_decode(int3 idx, uint2 (&shared_v)[17][17][17]) {
        uint2 u = shared_v[idx.z][idx.y][idx.x];
        return to_float4(unpack_half(u.x), unpack_half(u.y));
    }
    __global__ void vorticity_confinement(VorticityConfinementParameters params) {
        // ============================================================================
        // Stage Vertex Curl for a Cell Tile
        // A 16 x 16 x 16 cell tile needs 17 vertices along each axis.
        // Load the positive faces, edges, and corner before synchronizing the block.
        // ============================================================================
        __shared__ uint2 shared_v[17][17][17];
        int3 lid                                  = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid                                  = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex                                = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
        shared_v[lid.z + 0][lid.y + 0][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 0));
        shared_v[lid.z + 0][lid.y + 0][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 0));
        shared_v[lid.z + 0][lid.y + 8][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 0));
        shared_v[lid.z + 0][lid.y + 8][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 0));
        shared_v[lid.z + 8][lid.y + 0][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 8));
        shared_v[lid.z + 8][lid.y + 0][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 8));
        shared_v[lid.z + 8][lid.y + 8][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 8));
        shared_v[lid.z + 8][lid.y + 8][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 8));
        if (lindex < 256) {
            int2 lid_2                     = make_int2(lindex % 16, lindex / 16);
            shared_v[lid_2.y][16][lid_2.x] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, 16, lid_2.y));
            shared_v[lid_2.y][lid_2.x][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, lid_2.x, lid_2.y));
        } else {
            int2 lid_3                     = make_int2(lindex % 16, (lindex / 16) - 16);
            shared_v[16][lid_3.y][lid_3.x] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, lid_3.y, 16));
            if (lindex < 256 + 1 * 64) {
                if (lindex < 256 + 0 * 64 + 16) {
                    int lid_4               = lindex % 16;
                    shared_v[lid_4][16][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, 16, lid_4));
                }
            } else if (lindex < 256 + 2 * 64) {
                if (lindex < 256 + 1 * 64 + 16) {
                    int lid_5               = lindex % 16;
                    shared_v[16][lid_5][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, lid_5, 16));
                }
            } else if (lindex < 256 + 3 * 64) {
                if (lindex < 256 + 2 * 64 + 16) {
                    int lid_6               = lindex % 16;
                    shared_v[16][16][lid_6] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(lid_6, 16, 16));
                }
            } else if (lindex < 256 + 4 * 64) {
                if (lindex < 256 + 3 * 64 + 1) shared_v[16][16][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, 16, 16));
            }
        }
        __threadfence_block();
        __syncthreads();
        for (int k = 0; k < 2; k++)
            for (int j = 0; j < 2; j++)
                for (int i = 0; i < 2; i++) {
                    int3 lid_7            = lid + 8 * make_int3(i, j, k);
                    int3 index            = 16 * wid + lid_7;
                    int3 volume_size      = params.vorticity_input.size;
                    float3 uvw            = ((to_float3(index) + to_float3(0.5f)) / to_float3(volume_size));
                    float4 v              = load(params.velocity_input, index);
                    float coarse_velocity = length(to_float3(sample_linear(params.velocity_coarse_input, uvw)));
                    float4 vox_data       = load(params.voxel_input, index);
                    if (coarse_velocity > 0.0f) coarse_velocity = log2(coarse_velocity + 1.0f);

                    // ============================================================================
                    // Gate Confinement by Local Fields
                    // The mask combines smoke, temperature, and log2(1 + coarse speed).
                    // Smoke and temperature thresholds can suppress both scales.
                    // ============================================================================
                    float vorticity_mask = params.config.vorticity_temperature * vox_data.y * 0.00025f;
                    vorticity_mask       = __fmaf_rn(params.config.vorticity_velocity, coarse_velocity, vorticity_mask);
                    vorticity_mask       = __fmaf_rn(params.config.vorticity_smoke, vox_data.x, vorticity_mask);
                    vorticity_mask += params.config.vorticity_constant;
                    if (vox_data.y < params.config.vorticity_temperature_thresholds.x || vox_data.y > params.config.vorticity_temperature_thresholds.y) vorticity_mask = 0.0f;
                    if (vox_data.x < params.config.vorticity_smoke_thresholds.x || vox_data.x > params.config.vorticity_smoke_thresholds.y) vorticity_mask = 0.0f;
                    if (vorticity_mask != 0.0f) {
                        float3 base_vorticity_vector = to_float3(0.0f);
                        if (params.config.vorticity > 0.0f) {
                            // ============================================================================
                            // Build the Fine Confinement Vector
                            // w is the eight-vertex mean curl. n is the normalized face difference of |curl|.
                            // Optionally ramp n by min(mean(|curl|) * ramp, 1)^3, then take cross(n, w).
                            // ============================================================================
                            float4 w_wsd = vorticity_confinement_decode(lid_7 + make_int3(0, 0, 0), shared_v);
                            float4 w_esd = vorticity_confinement_decode(lid_7 + make_int3(+1, 0, 0), shared_v);
                            float4 w_wnd = vorticity_confinement_decode(lid_7 + make_int3(0, +1, 0), shared_v);
                            float4 w_end = vorticity_confinement_decode(lid_7 + make_int3(+1, +1, 0), shared_v);
                            float4 w_wsu = vorticity_confinement_decode(lid_7 + make_int3(0, 0, +1), shared_v);
                            float4 w_esu = vorticity_confinement_decode(lid_7 + make_int3(+1, 0, +1), shared_v);
                            float4 w_wnu = vorticity_confinement_decode(lid_7 + make_int3(0, +1, +1), shared_v);
                            float4 w_enu = vorticity_confinement_decode(lid_7 + make_int3(+1, +1, +1), shared_v);
                            float4 w_m   = 0.125f * (w_wsd + w_esd + w_wnd + w_end + w_wsu + w_esu + w_wnu + w_enu);
                            float dwdx   = 0.25f * ((w_esd.w + w_end.w + w_esu.w + w_enu.w) - (w_wsd.w + w_wnd.w + w_wsu.w + w_wnu.w));
                            float dwdy   = 0.25f * ((w_wnd.w + w_end.w + w_wnu.w + w_enu.w) - (w_wsd.w + w_esd.w + w_wsu.w + w_esu.w));
                            float dwdz   = 0.25f * ((w_wsu.w + w_esu.w + w_wnu.w + w_enu.w) - (w_wsd.w + w_esd.w + w_wnd.w + w_end.w));
                            float3 w     = to_float3(w_m);
                            float3 n     = make_float3(dwdx, dwdy, dwdz);
                            n            = n / (length(n) + 1.0e-6f);
                            if (params.config.vorticity_ramp <= 1000.0f) {
                                float ramp = min(w_m.w * params.config.vorticity_ramp, 1.0f);
                                n *= (ramp * ramp) * ramp;
                            }
                            base_vorticity_vector = cross(n, w);
                        }
                        float3 large_vorticity_vector = to_float3(0.0f);
                        if (params.config.large_vorticity > 0.0f) {
                            // ============================================================================
                            // Build the Coarse Confinement Vector
                            // Take centered differences of interpolated |curl| at offsets of +/-1 coarse texel.
                            // Normalize the difference and cross it with the interpolated coarse curl.
                            // ============================================================================
                            float3 vorticity_small_volume_size = to_float3(params.vorticity_small_input.size);
                            float3 inv_size                    = to_float3(1.0f) / vorticity_small_volume_size;
                            float3 uvw2                        = uvw + 0.5f * inv_size;
                            float w_w                          = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(-1, 0, 0) * inv_size)));
                            float w_e                          = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(+1, 0, 0) * inv_size)));
                            float w_s                          = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, -1, 0) * inv_size)));
                            float w_n                          = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, +1, 0) * inv_size)));
                            float w_d                          = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, 0, -1) * inv_size)));
                            float w_u                          = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, 0, +1) * inv_size)));
                            float3 n_2                         = make_float3(w_e - w_w, w_n - w_s, w_u - w_d);
                            n_2                                = n_2 / (length(n_2) + 1.0e-6f);
                            float4 w_m_2;
                            set_swizzle<0, 1, 2>(w_m_2, to_float3(sample_linear(params.vorticity_small_input, uvw2)));
                            w_m_2.w    = length(to_float3(w_m_2));
                            float3 w_2 = to_float3(w_m_2);
                            if (params.config.vorticity_ramp <= 1000.0f) {
                                float ramp = min(w_m_2.w * params.config.vorticity_ramp, 1.0f);
                                n_2 *= (ramp * ramp) * ramp;
                            }
                            large_vorticity_vector = cross(n_2, w_2);
                        }

                        // ============================================================================
                        // Apply the Blended Confinement Force
                        // dv = dt * 60 * mask * (vorticity * fine + large_vorticity * coarse) in the interior.
                        // ============================================================================
                        bool is_inside          = all(greater(index, to_int3(0))) && all(less(index, volume_size - 1));
                        float3 combined         = make_float3(__fmaf_rn(params.config.vorticity, base_vorticity_vector.x, __fmul_rn(params.config.large_vorticity, large_vorticity_vector.x)), __fmaf_rn(params.config.vorticity, base_vorticity_vector.y, __fmul_rn(params.config.large_vorticity, large_vorticity_vector.y)), __fmaf_rn(params.config.vorticity, base_vorticity_vector.z, __fmul_rn(params.config.large_vorticity, large_vorticity_vector.z)));
                        float3 vorticity_vector = float(is_inside) * vorticity_mask * combined;
                        set_swizzle<0, 1, 2>(v, to_float3(v) + (vorticity_vector * params.dt * 60.0f));
                        store(params.velocity_output, index, to_float4(to_float3(v), 0.0f));
                    }
                }
    }

    struct InjectionParameters {
        SceneQueries queries;
        Field<Format::half4> velocity_input{};
        Field<Format::half4> voxel_input{};
        Field<Format::half4> velocity_output{};
        Field<Format::half4> voxel_output{};
        Field<Format::half1> extra_divergence_output{};
        Emitter emitter[8]{};
        int emitter_count{};
        int3 num_voxels{};
        float dt{};
        float3 pressure_offset{};
        SourceConfig config;
    };
    static __device__ __forceinline__ float3 inject_noise_continuous_in1_d_out3_d(float p) {
        // ============================================================================
        // Interpolate Three Noise Channels
        // Offset the scalar coordinate by (0, 1, 2) / 3 and hash the two enclosing integers per channel.
        // Use f^2 * (3 - 2 * f) to blend the hashes continuously.
        // ============================================================================
        float3 f  = fract(p + make_float3(0.0f, 1.0f, 2.0f) / 3.0f);
        float3 i  = floor(p + make_float3(0.0f, 1.0f, 2.0f) / 3.0f);
        float3 f2 = f * f;
        float3 f3 = f2 * f;
        f         = make_float3(__fmaf_rn(3.f, f2.x, -2.f * f3.x), __fmaf_rn(3.f, f2.y, -2.f * f3.y), __fmaf_rn(3.f, f2.z, -2.f * f3.z));
        return mix(fract(sin(543.0f * (i + make_float3(0.0f, 71.0f, 153.0f))) * 43758.5453123f), fract(sin(543.0f * (i + make_float3(1.0f, 72.0f, 154.0f))) * 43758.5453123f), f);
    }
    static __device__ __forceinline__ float inject_get_emitter_mask(const InjectionParameters& params, float3 p, int emit_id, int& closest, float3& extra_speed) {
        // ============================================================================
        // Evaluate the Emitter Shape Stack
        // Primitives push distance and shape ID. Modifiers replace the top distance.
        // A binary blend reduces the top pair and retains the winning shape ID.
        // ============================================================================
        Emitter e   = params.emitter[emit_id];
        closest     = -1;
        extra_speed = to_float3(0.0f);
        float stack_dist[2];
        int stack_id[2];
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;
        for (int i = e.start_shapes; i < e.start_shapes + e.num_shapes; i++) {
            DistanceOp op = params.queries.shape_ops[i];
            if (op.type < 99) {
                float3 local_extra_speed = to_float3(0.0f);
                float dist               = evaluate_shape_distance(params.queries, p, op, local_extra_speed);
                extra_speed += local_extra_speed;
                dist                  = __fadd_rn(__fmaf_rn(-1.0f, 1000.0f, dist), 1000.0f);
                stack_dist[stack_len] = dist;
                stack_id[stack_len]   = i;
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist            = stack_dist[stack_len - 1];
                float3 local_extra_speed_2 = to_float3(0.0f);
                float dist_2               = signed_distance_distance_op_modifier(p, op, orig_dist, local_extra_speed_2);
                extra_speed += local_extra_speed_2;
                stack_dist[stack_len - 1] = dist_2;
            } else if (op.type < 299) {
                float orig_dist0          = stack_dist[stack_len - 2];
                float orig_dist1          = stack_dist[stack_len - 1];
                int id0                   = stack_id[stack_len - 2];
                int id1                   = stack_id[stack_len - 1];
                float dist_3              = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                int id_index              = tell_me_which_input_wins(op, orig_dist0, orig_dist1);
                stack_dist[stack_len - 2] = dist_3;
                stack_id[stack_len - 2]   = id_index == 1 ? id1 : id0;
                stack_len--;
            }
        }
        if (stack_len == 0) return 0.0f;
        dist_all = stack_dist[0];
        closest  = stack_id[0];

        // ============================================================================
        // Feather and Pulse the Emitter
        // w = 1 + emission_smoothness. Feather the signed distance across [-w/2, w/2].
        // The phase fract(time / emit_pulse_cycle) gates the mask.
        // ============================================================================
        float w  = 1.0f + e.emission_smoothness;
        float s  = smoothstep(0.0f, -w, dist_all - w * 0.5f);
        s *= step(fract(params.queries.time / e.emit_pulse_cycle), e.emit_pulse_active) * e.emit_active;
        return s;
    }
    static __device__ __forceinline__ float3 inject_get_emitter_velocity(const InjectionParameters& params, float3 p, int emit_id, int shape_id) {
        // ============================================================================
        // Recover Emitter Displacement
        // Map the current world point into shape-local space, then apply the previous pose.
        // Return the current point minus its previous world position.
        // ============================================================================
        DistanceOp op     = params.queries.shape_ops[shape_id];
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

    // ============================================================================
    // Voxel Combustion and Extinction
    // Scalar lanes hold smoke, temperature, fuel, and flames in that order.
    // ============================================================================
    static __device__ __forceinline__ float4 inject_emit_voxel_combustion(const InjectionParameters& params, float4 old_voxel, float4 source, float& additional_divergence) {
        // ============================================================================
        // Dissipate the Previous Scalars and Add Emission
        // Subtract constant loss after multiplying smoke, fuel, and flames by their retention rates.
        // Temperature uses multiplicative cooling.
        // ============================================================================
        float fuel   = max(0.0f, old_voxel.z * params.config.fuel_dissipation_rate - params.config.fuel_dissipation);
        float flames = max(0.0f, old_voxel.w * params.config.flames_dissipation_rate - params.config.flames_dissipation);
        float temp   = mix(0.0f, old_voxel.y, params.config.temperature_cooling);
        float smoke  = max(0.0f, old_voxel.x * params.config.smoke_dissipation_rate - params.config.smoke_dissipation);
        smoke += source.x;
        temp = __fmaf_rn(old_voxel.y, params.config.temperature_cooling, source.y);
        fuel += source.z;
        flames += source.w;

        // ============================================================================
        // Compute Available Oxygen
        // oxygen = clamp(1 - smoke - fuel - flames * flames_oxygen_weight + fuel * fuel_oif, 0, 1).
        // ============================================================================
        float oxygen                              = __fmaf_rn(-flames, params.config.flames_oxygen_weight, -smoke - fuel);
        oxygen                                    = __fmaf_rn(fuel, params.config.fuel_oif, oxygen);
        oxygen                                    = clamp(oxygen + 1.0f, 0.0f, 1.0f);

        // ============================================================================
        // Convert Cool Flames to Smoke
        // Blend a threshold gate with exp(-(temp / extinction_smoke_temperature)^2).
        // Multiply by flames * dt * 60 to scale the flame loss and smoke gain.
        // ============================================================================
        float arg1                                = temp / params.config.extinction_smoke_temperature;
        float temperature_dependence_extinction_p = exp(-(arg1 * arg1));
        float temperature_dependence_extinction_s = step(temp, params.config.extinction_smoke_temperature);
        float temperature_dependence_extinction   = mix(temperature_dependence_extinction_s, temperature_dependence_extinction_p, params.config.combustion_prog_extinction);
        temperature_dependence_extinction *= flames;
        float extinction_change = temperature_dependence_extinction * params.dt * 60.0f;
        flames -= params.config.extinction_flames_loss * extinction_change;
        smoke += params.config.extinction_smoke_gain * extinction_change;
        flames                                    = max(flames, 0.0f);

        // ============================================================================
        // Burn Fuel and Expand the Gas
        // Blend the ignition threshold with exp(-ignition_temperature / max(temp, 0.01)).
        // combustion_change = response * max(0, min(fuel, oxygen)) * dt * 60 when fuel is present.
        // The same change drives fuel loss, heat, flame gain, and the pressure RHS contribution.
        // ============================================================================
        float temperature_dependence_combustion_p = exp(-params.config.combustion_ignition_temperature / max(temp, 0.01f));
        float temperature_dependence_combustion_s = step(params.config.combustion_ignition_temperature, temp);
        float temperature_dependence_combustion   = mix(temperature_dependence_combustion_s, temperature_dependence_combustion_p, params.config.combustion_prog_combustion);
        temperature_dependence_combustion *= step(0.0001f, fuel);
        float combustion_change = temperature_dependence_combustion * max(0.0f, min(fuel, oxygen)) * params.dt * 60.0f;
        fuel -= params.config.combustion_fuel_loss * combustion_change;
        flames += params.config.combustion_flames_gain * combustion_change;
        temp += params.config.combustion_temperature_gain * combustion_change;
        additional_divergence = params.config.combustion_gas_release * combustion_change;
        smoke                 = max(smoke, 0.0f);
        flames                = max(flames, 0.0f);
        temp                  = max(temp, 0.0f);
        fuel                  = max(fuel, 0.0f);
        return make_float4(smoke, temp, fuel, flames);
    }

    template <bool colored_smoke>
    __global__ void inject(InjectionParameters params) {
        // ============================================================================
        // Map Scalars to the Velocity Grid
        // index is the coarse cell. findex is the scalar cell center in coarse voxel units.
        // ============================================================================
        int3 index              = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        int3 original_index     = index;
        float3 volume_size      = to_float3(params.velocity_input.size);
        float3 data_volume_size = to_float3(params.voxel_input.size);
        int upscale             = int(roundf((data_volume_size / volume_size).x));
        if (params.config.advection_mode == 1) upscale = 1;
        float extra_divergence   = 0.0f;
        index                    = index / upscale;
        float3 findex            = ((to_float3(original_index) + 0.5f)) / float(upscale);
        float3 advected_velocity = to_float3(load(params.velocity_input, index));
        float4 advected_voxel    = (load(params.voxel_input, original_index));

        // ============================================================================
        // Apply Wind
        // Integrate the wind direction and space-time noise perturbation over dt.
        // ============================================================================
        {
            if (params.config.wind_speed + params.config.wind_chaos > 0.0f) {
                float3 scaled_pos = ((to_float3(index) + 0.45f)) * 0.025f + params.config.wind_direction * params.queries.time * 0.1f;
                float rnd         = noise_in4_d_out1_d(to_float4(scaled_pos, params.queries.time), false);
                float3 rnd2       = 2.0f * inject_noise_continuous_in1_d_out3_d(params.queries.time) - 1.0f;
                float3 chaos      = make_float3(__fmaf_rn(2.f, rnd2.x * rnd, -rnd2.x), __fmaf_rn(2.f, rnd2.y * rnd, -rnd2.y), __fmaf_rn(2.f, rnd2.z * rnd, -rnd2.z)) * params.config.wind_chaos;
                float3 base       = params.config.wind_direction + params.config.wind_randomization * rnd2;
                float3 direction  = make_float3(__fmaf_rn(base.x, params.config.wind_speed, chaos.x), __fmaf_rn(base.y, params.config.wind_speed, chaos.y), __fmaf_rn(base.z, params.config.wind_speed, chaos.z));
                set_swizzle<0, 1, 2>(advected_velocity, (advected_velocity) + (direction * params.dt));
            }
        }

        // ============================================================================
        // Accumulate Emission and Forces
        // Accumulate weighted source deltas and force impulses before normalizing across emitters.
        // ============================================================================
        {
            set_swizzle<0, 1, 2>(advected_velocity, (advected_velocity) * (params.config.force_dissipation_rate));
            float4 norms      = to_float4(0.0f);
            float4 sums       = to_float4(0.0f);
            float3 sums2      = to_float3(0.0f);
            float3 input_mask = to_float3(0.0f);
            {
                float velocity = length(advected_velocity);
                if (velocity > 0.0f) velocity = log2(velocity + 1.0f);
                input_mask.z = velocity;
            }
            if constexpr (colored_smoke) input_mask.x = advected_voxel.x;
            else set_swizzle<0, 1>(input_mask, to_float2(advected_voxel));
            for (int emit_id = 0; emit_id < params.emitter_count; emit_id++) {
                float3 extra_speed = to_float3(0.0f);
                Emitter e          = params.emitter[emit_id];
                int closest        = 0;
                float4 m           = swizzle<0, 0, 0, 0>(inject_get_emitter_mask(params, findex, emit_id, closest, extra_speed));
                extra_speed *= e.velocity_transfer;
                if (closest >= 0) extra_speed += inject_get_emitter_velocity(params, findex, emit_id, closest) * e.velocity_transfer;
                extra_speed *= m.x;
                m.w                    = 0.0f;
                m                      = min(to_float4(1.0f), m);
                float4 s               = make_float4(e.smoke_strength, e.temperature_strength, e.fuel_strength, 0.0f);
                float4 r               = make_float4(e.smoke_rate, e.temperature_rate, e.fuel_rate, 0.0f);
                float4 t               = make_float4(e.smoke_tightness, e.temperature_tightness, e.fuel_tightness, 0.0f);
                float4 max_voxel       = make_float4(e.smoke_max, e.temperature_max, e.fuel_max, 0.0f);
                float divergence_scale = 1.0f;
                if (e.divergence_rnd_intensity > 0.0f) {
                    float3 scaled_pos_2 = ((to_float3(index) + 0.5f) - params.pressure_offset) * e.divergence_rnd_scale;
                    float noise         = noise_in4_d_out1_d(to_float4(scaled_pos_2, float(e.divergence_rnd_seed) + params.queries.time * e.divergence_rnd_speed), false);
                    float difference    = __fmaf_rn(__fmul_rn(noise, 2.f), 2.f, -3.f);
                    divergence_scale    = __fmaf_rn(e.divergence_rnd_intensity, difference, 1.f);
                }
                extra_divergence += e.divergence_rate * m.x * divergence_scale;

                // ============================================================================
                // Blend Additive and Replacement Emission
                // Interpolate between rate * dt and strength - current by channel tightness.
                // Apply the remaining capacity and emitter coverage before accumulating.
                // ============================================================================
                float4 mixed = m * min(max_voxel - advected_voxel, mix(r * params.dt, s - advected_voxel, t));
                if constexpr (colored_smoke) {
                    sums.x += m.x * mixed.x;
                    sums.y += e.smoke_primary_color.x * mixed.x;
                    sums.z += e.smoke_primary_color.y * mixed.x;
                    sums.w += e.smoke_primary_color.z * mixed.x;
                    norms += make_float4(m.x, mixed.x, mixed.x, mixed.x);
                } else {
                    sums += m * mixed;
                    norms += m;
                }
                if (m.x > 0.0f) {
                    float4 forces_and_divergence = sum_forces(params.queries, to_float3(index) + to_float3(0.5f), e.start_forces, e.num_forces, params.queries.time, input_mask);
                    float3 f                     = to_float3(forces_and_divergence) + extra_speed;
                    extra_divergence += m.x * forces_and_divergence.w;
                    float3 mixed2 = swizzle<0, 0, 0>(m) * f * params.dt;
                    sums2 += mixed2;
                }
            }

            // ============================================================================
            // Normalize Overlapping Emitters
            // Divide each accumulated scalar lane by its weight sum. Force uses the smoke mask sum.
            // Scene-wide forces are then applied independently of emitter coverage.
            // ============================================================================
            float4 source  = make_float4(abs(component(sums, 0) * component(norms, 0)) > 0 ? component(sums, 0) / component(norms, 0) : 0.0f, abs(component(sums, 1) * component(norms, 1)) > 0 ? component(sums, 1) / component(norms, 1) : 0.0f, abs(component(sums, 2) * component(norms, 2)) > 0 ? component(sums, 2) / component(norms, 2) : 0.0f, abs(component(sums, 3) * component(norms, 3)) > 0 ? component(sums, 3) / component(norms, 3) : 0.0f);
            float3 source2 = make_float3(abs(component(sums2, 0) * component(norms, 0)) > 0 ? component(sums2, 0) / component(norms, 0) : 0.0f, abs(component(sums2, 1) * component(norms, 0)) > 0 ? component(sums2, 1) / component(norms, 0) : 0.0f, abs(component(sums2, 2) * component(norms, 0)) > 0 ? component(sums2, 2) / component(norms, 0) : 0.0f);
            if (params.config.num_forces > 0) {
                float4 forces_and_divergence2 = sum_forces(params.queries, to_float3(index) + to_float3(0.5f), params.config.start_forces, params.config.num_forces, params.queries.time, input_mask);
                float3 f2                     = to_float3(forces_and_divergence2);
                extra_divergence += forces_and_divergence2.w;
                source2 += mix(f2 * params.dt, f2 - (advected_velocity), params.config.force_tightness);
            }
            float4 channel_mask = to_float4(0.0f);

            // ============================================================================
            // Update Color or Combustion Fields
            // Color blends by the new smoke fraction. Combustion uses the other three lanes for thermochemical state.
            // ============================================================================
            if constexpr (colored_smoke) {
                float smoke    = max(0.f, advected_voxel.x * params.config.smoke_dissipation_rate - params.config.smoke_dissipation);
                smoke          = max(smoke + source.x, 0.f);
                float weight   = clamp(source.x / (advected_voxel.x + source.x), 0.f, 1.f);
                auto color     = mix(swizzle<1, 2, 3>(advected_voxel), swizzle<1, 2, 3>(source), weight);
                advected_voxel = make_float4(smoke, color.x, color.y, color.z);
            } else {
                float additional_divergence;
                advected_voxel = inject_emit_voxel_combustion(params, advected_voxel, source, additional_divergence);
                extra_divergence += additional_divergence;
            }
            set_swizzle<0, 1, 2>(advected_velocity, (advected_velocity) + (source2));
        }

        // ============================================================================
        // Apply Flame Shredding
        // Scale velocity up above the hot threshold and down below the cool threshold.
        // Both adjustments are weighted by the flame amount.
        // ============================================================================
        if constexpr (!colored_smoke) {
            float temperature = advected_voxel.y;
            float flames      = advected_voxel.w;
            float threshold   = params.config.shredding_temp_threshold;
            float width       = params.config.shredding_threshold_width;
            float intensity   = params.config.shredding_intensity;
            if (intensity != 0.0f) {
                intensity           = (intensity * clamp(flames * 5.0f, 0.0f, 1.0f)) * 0.05f;
                float strech        = smoothstep(threshold - width, threshold - width - 0.0005f, temperature);
                float squash        = smoothstep(threshold + width, threshold + width + 0.0005f, temperature);
                float grow          = squash * intensity;
                float shrink        = -strech * intensity;
                advected_velocity.x = __fmaf_rn(grow, advected_velocity.x, advected_velocity.x);
                advected_velocity.y = __fmaf_rn(grow, advected_velocity.y, advected_velocity.y);
                advected_velocity.z = __fmaf_rn(grow, advected_velocity.z, advected_velocity.z);
                advected_velocity.x = __fmaf_rn(shrink, advected_velocity.x, advected_velocity.x);
                advected_velocity.y = __fmaf_rn(shrink, advected_velocity.y, advected_velocity.y);
                advected_velocity.z = __fmaf_rn(shrink, advected_velocity.z, advected_velocity.z);
            }
        }

        // ============================================================================
        // Apply Buoyancy and Gravity
        // dv.z = (buoyancy - weight) * overall_gravity * dt * 60.
        // Smoke drives buoyancy in color mode. Temperature drives it in combustion mode.
        // ============================================================================
        {
            float smoke_weight    = params.config.smoke_weight;
            float fuel_weight     = params.config.fuel_weight;
            float buoyancy        = params.config.buoyancy;
            float overall_gravity = params.config.overall_gravity;
            float dt              = params.dt;
            float smoke           = advected_voxel.x;
            float temperature_2   = advected_voxel.y;
            float fuel            = advected_voxel.z;
            float flames_2        = advected_voxel.w;
            float plus            = 0.0f;
            float minus           = 0.0f;
            if constexpr (colored_smoke) {
                minus = __fmul_rn(smoke_weight, smoke);
                plus  = __fmul_rn(smoke, buoyancy);
            } else {
                float smoke_force = smoke_weight * smoke;
                float difference  = __fmaf_rn(fuel_weight, fuel, -smoke_force);
                minus += __fmaf_rn(fuel / max(0.00001f, fuel + smoke + flames_2), difference, smoke_force);
                plus += (temperature_2 * buoyancy) * .001f;
            }
            plus = max(0.0f, plus);
            if constexpr (colored_smoke) advected_velocity.z = __fmaf_rn((__fmaf_rn(-smoke, smoke_weight, plus) * overall_gravity) * dt, 60.f, advected_velocity.z);
            else advected_velocity.z = __fmaf_rn(((plus - minus) * overall_gravity) * dt, 60.f, advected_velocity.z);
        }

        // ============================================================================
        // Apply Volume Mask and Write Fields
        // Fade scalars using the analytic mask in domain-normalized coordinates.
        // The write bits select velocity and divergence, scalars, or both.
        // ============================================================================
        {
            float mask_intensity = params.config.mask_intensity;
            int3 num_voxels      = params.num_voxels;
            int mask_shape       = params.config.mask_shape;
            float mask_distance  = params.config.mask_distance;
            float dt_2           = params.dt;
            if (mask_intensity > 0.0f) {
                float3 normalized_position = (((to_float3(index) + 0.5f)) / to_float3(num_voxels)) - 0.5f;
                float normalized_size      = 0.5f;
                float distance             = 1.0f;
                if (mask_shape == 0) distance = signed_distance_sphere(normalized_position, normalized_size);
                else if (mask_shape == 1) distance = signed_distance_box(normalized_position, swizzle<0, 0, 0>(normalized_size));
                else if (mask_shape == 2) distance = signed_distance_cylinder(normalized_position, swizzle<0, 0>(normalized_size));
                float mask       = smoothstep(0.0f, 0.5f * mask_distance, -distance);
                float scale      = (mask_intensity * dt_2) * 60.f;
                float factor     = __fmaf_rn(pow(mask, 0.1f), scale, -scale);
                advected_voxel.x = __fmaf_rn(factor, advected_voxel.x, advected_voxel.x);
                advected_voxel.y = __fmaf_rn(factor, advected_voxel.y, advected_voxel.y);
                advected_voxel.z = __fmaf_rn(factor, advected_voxel.z, advected_voxel.z);
                advected_voxel.w = __fmaf_rn(factor, advected_voxel.w, advected_voxel.w);
            }
        }
        {
            if (((params.config.advection_mode & 1) == 1)) {
                store(params.extra_divergence_output, index, swizzle<0, 0, 0, 0>(extra_divergence) * params.dt * 60.0f);
                store(params.velocity_output, index, to_float4(advected_velocity, 0.0f));
            }
            if (((params.config.advection_mode & 2) == 2)) store(params.voxel_output, original_index, advected_voxel);
        }
    }

    // ============================================================================
    // Source Injection Dispatch
    // Apply the base source pass in place. A separately evolved upscaled field gets a scalar-only pass.
    // ============================================================================
    void Forces::apply_sources(Grid& grid, const Scene& scene, const SourceConfig& config, float timestep, float time, bool fast_upscaler, ::cuda::stream_ref stream) {
        InjectionParameters params;
        params.velocity_input          = grid.next.velocity;
        params.voxel_input             = grid.state.scalars;
        params.velocity_output         = grid.next.velocity;
        params.voxel_output            = grid.state.scalars;
        params.extra_divergence_output = grid.extra_divergence;
        for (int i = 0; i < scene.emitter_count; ++i) params.emitter[i] = scene.emitters[i];
        params.emitter_count     = scene.emitter_count;
        params.queries.shape_ops = scene.emission_storage.data();
        params.queries.forces    = scene.force_storage.data();
        params.queries.particles = scene.particle_storage.data();
        params.num_voxels        = grid.size;
        params.dt                = timestep;
        params.queries.time      = time;
        params.pressure_offset   = config.pressure_offset;
        params.config            = config;
        if (config.colored_smoke_mode) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>()), inject<true>, params);
        else ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>()), inject<false>, params);
        if (grid.upscale > 1 && !fast_upscaler) {
            params.voxel_input = params.voxel_output = grid.upscaled_scalars[0];
            params.config.advection_mode             = 2;
            auto size                                = params.voxel_output.size;
            if (config.colored_smoke_mode) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>()), inject<true>, params);
            else ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>()), inject<false>, params);
        }
    }

    // ============================================================================
    // Vorticity Dispatch
    // Reduce velocity, compute curl on both grids, and apply confinement to grid.next.velocity.
    // ============================================================================
    void Forces::apply_vorticity(Grid& grid, const VorticityConfig& config, float timestep, ::cuda::stream_ref stream) {
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.velocity_coarse.size.x + 7) / 8, (grid.velocity_coarse.size.y + 7) / 8, (grid.velocity_coarse.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), velocity_reduction, VelocityReductionParameters{grid.next.velocity, grid.velocity_coarse, to_float3(1.f) / to_float3(grid.size)});
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.velocity_coarse.size.x + 7) / 8, (grid.velocity_coarse.size.y + 7) / 8, (grid.velocity_coarse.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), vorticity, VorticityParameters{grid.velocity_coarse, grid.vorticity_coarse});
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), vorticity, VorticityParameters{grid.next.velocity, grid.state.velocity});
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 15) / 16, (grid.size.y + 15) / 16, (grid.size.z + 15) / 16)), ::cuda::block_dims<8, 8, 8>()), vorticity_confinement, VorticityConfinementParameters{grid.state.velocity, grid.next.velocity, grid.state.scalars, grid.vorticity_coarse, grid.velocity_coarse, grid.next.velocity, grid.size, timestep, config});
    }
}
