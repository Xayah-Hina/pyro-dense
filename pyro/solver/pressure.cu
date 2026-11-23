/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-15
 */

#include "grid_device.cuh"
#include "pressure.cuh"
#include <bit>
#include <cub/block/block_reduce.cuh>
#include <cuda/launch>
#include <cuda/std/cstring>
#include <stdexcept>
#include <utility>
namespace pyro {
    // ============================================================================
    // Velocity Hourglass Filter
    // Damp grid-scale alternating modes before assembling the pressure RHS.
    // ============================================================================
    __global__ void hourglass_filter(Field<Format::half4> input, Field<Format::half4> output, float strength) {
        // ============================================================================
        // Stage the Velocity Stencil
        // Load an 8 x 8 x 8 cell tile with a one-cell halo on every side.
        // Clamp halo coordinates at the domain limits.
        // ============================================================================
        __shared__ ushort4 tile[10][10][10];
        int lane    = threadIdx.x + 8 * (threadIdx.y + 8 * threadIdx.z);
        int3 origin = make_int3(8 * blockIdx.x, 8 * blockIdx.y, 8 * blockIdx.z);
        for (int i = lane; i < 1000; i += 512) {
            int3 local                      = make_int3(i % 10, (i / 10) % 10, i / 100);
            auto position                   = min(max(origin + local - 1, make_int3(0, 0, 0)), input.size - 1);
            auto value                      = load(input, position);
            tile[local.z][local.y][local.x] = make_ushort4(__half_as_ushort(__float2half_rn(value.x)), __half_as_ushort(__float2half_rn(value.y)), __half_as_ushort(__float2half_rn(value.z)), 0);
        }
        __syncthreads();
        int3 local    = make_int3(threadIdx.x + 1, threadIdx.y + 1, threadIdx.z + 1);
        int3 position = origin + local - 1;
        if (any(greater_equal(position, input.size))) return;
        auto fetch = [&](int x, int y, int z) {
            auto v = tile[local.z + z][local.y + y][local.x + x];
            return make_float3(__half2float(__ushort_as_half(v.x)), __half2float(__ushort_as_half(v.y)), __half2float(__ushort_as_half(v.z)));
        };

        // ============================================================================
        // Subtract the Hourglass Component
        // correction = (16 * center - 4 * sum(faces) + sum(corners)) / 32.
        // filtered = center - strength * correction.
        // ============================================================================
        auto corners    = ((fetch(-1, -1, -1) + fetch(1, 1, 1)) + (fetch(1, 1, -1) + fetch(-1, -1, 1))) + ((fetch(1, -1, -1) + fetch(-1, 1, 1)) + (fetch(-1, 1, -1) + fetch(1, -1, 1)));
        auto faces      = (fetch(-1, 0, 0) + fetch(1, 0, 0)) + (fetch(0, -1, 0) + fetch(0, 1, 0)) + (fetch(0, 0, -1) + fetch(0, 0, 1));
        auto value      = fetch(0, 0, 0);
        auto correction = (value * 16.f - faces * 4.f + corners) * (1.f / 32.f);
        auto filtered   = make_float3(__fsub_rn(value.x, __fmul_rn(strength, correction.x)), __fsub_rn(value.y, __fmul_rn(strength, correction.y)), __fsub_rn(value.z, __fmul_rn(strength, correction.z)));
        store(output, position, to_float4(filtered, 0.f));
    }

    struct DivergenceParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half1> extra_divergence_input{};
        Field<Format::byte_uint> collision_input{};
        Field<Format::half1> divergence_output{};
        Field<Format::half1> pressure_output{};
        bool is_pre_divergence   = true;
        bool initialize_pressure = true;
        float2* residual_partials{};
    };
    struct GradientParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half1> pressure_input{};
        Field<Format::byte_uint> collision_mask_input{};
        Field<Format::word_uint> wg_collision_mask_8_input{};
        Field<Format::half4> velocity_output{};
        int3 size{};
    };
    struct RestrictParameters {
        Field<Format::half1> r_input{};
        Field<Format::half1> b_output{};
        Field<Format::half1> x_output{};
    };
    struct ProlongateParameters {
        Field<Format::half1> e_input{};
        Field<Format::half1> x_input{};
        Field<Format::half1> x_output{};
        int3 size{};
        unsigned int bbox_collision_mask{};
    };
    template <bool top_level>
    struct CornerSorParameters {
        static constexpr bool is_top_level = top_level;
        Field<Format::half1> x_input{};
        Field<Format::half1> b_input{};
        Field<Format::byte_uint> o_input{};
        Field<Format::word_uint> wg_collision_mask_16_input{};
        Field<Format::half1> x_output{};
        int3 size{};
        float omega = 1.0f;
        uint3 wid_lower{};
        uint3 wid_upper{};
    };
    template <bool top_level>
    struct CornerResidualParameters {
        static constexpr bool is_top_level = top_level;
        Field<Format::half1> x_input{};
        Field<Format::half1> b_input{};
        Field<Format::byte_uint> o_input{};
        Field<Format::word_uint> wg_collision_mask_16_input{};
        Field<Format::half1> x_output{};
        int3 size{};
        uint3 wid_lower{};
        uint3 wid_upper{};
    };
    template <bool top_level>
    struct VertexCorrectionParameters {
        static constexpr bool is_top_level = top_level;
        Field<Format::half1> x_input{};
        Field<Format::half1> b_input{};
        Field<Format::byte_uint> o_input{};
        Field<Format::word_uint> wg_collision_mask_16_input{};
        Field<Format::half1> x_output{};
        uint3 size{};
        uint3 wid_lower{};
        uint3 wid_upper{};
    };

    // ============================================================================
    // Velocity Divergence
    // At each vertex, take the net flux of the eight surrounding cell-centered velocities.
    // The projection RHS is the negative flux plus the local expansion source.
    // ============================================================================
    static __device__ __forceinline__ uint2 divergence_fetch_and_encode(const DivergenceParameters& params, int3 idx) {
        float3 v = to_float3(load(params.velocity_input, idx));
        return make_uint2(pack_half(to_float2(v)), pack_half(make_float2(v.z, 0.0f)));
    }
    static __device__ __forceinline__ uint2 divergence_fetch_and_encode2(const DivergenceParameters& params, int3 idx) {
        float3 v = to_float3(load(params.velocity_input, idx));
        float e  = load(params.extra_divergence_input, idx).x;
        return make_uint2(pack_half(to_float2(v)), pack_half(make_float2(v.z, e)));
    }
    static __device__ __forceinline__ float3 divergence_decode(int3 idx, uint2 (&shared_v)[17][17][17]) {
        uint2 u = shared_v[idx.z][idx.y][idx.x];
        return to_float3(unpack_half(u.x), unpack_half(u.y).x);
    }
    static __device__ __forceinline__ float4 divergence_decode4(int3 idx, uint2 (&shared_v)[17][17][17]) {
        uint2 u = shared_v[idx.z][idx.y][idx.x];
        return to_float4(unpack_half(u.x), unpack_half(u.y));
    }
    struct ResidualReduction {
        __device__ float2 operator()(float2 left, float2 right) const { return make_float2(left.x + right.x, fmaxf(left.y, right.y)); }
    };
    template <bool measure_residual>
    __global__ void divergence(DivergenceParameters params) {
        // ============================================================================
        // Stage the Cell Velocity Tile
        // A 16-cell span of vertices uses a 17-cell span of velocities including the low-side halo.
        // The fourth packed lane carries extra divergence for the current vertex.
        // ============================================================================
        __shared__ uint2 shared_v[17][17][17];
        int3 lid                                              = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid                                              = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex                                            = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
        shared_v[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 0] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 0, 0));
        shared_v[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 8] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 0, 0));
        shared_v[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 0] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 8, 0));
        shared_v[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 8] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 8, 0));
        shared_v[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 0] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 0, 8));
        shared_v[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 8] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 0, 8));
        shared_v[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 0] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 8, 8));
        shared_v[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 8] = divergence_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 8, 8));
        if (lindex < 256) {
            int2 lid_2                            = make_int2(lindex % 16, lindex / 16);
            shared_v[1 + lid_2.y][0][1 + lid_2.x] = divergence_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, -1, lid_2.y));
            shared_v[1 + lid_2.y][1 + lid_2.x][0] = divergence_fetch_and_encode(params, 16 * wid + make_int3(-1, lid_2.x, lid_2.y));
        } else {
            int2 lid_3                            = make_int2(lindex % 16, (lindex / 16) - 16);
            shared_v[0][1 + lid_3.y][1 + lid_3.x] = divergence_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, lid_3.y, -1));
            if (lindex < 256 + 1 * 64) {
                if (lindex < 256 + 0 * 64 + 16) {
                    int lid_4                 = lindex % 16;
                    shared_v[1 + lid_4][0][0] = divergence_fetch_and_encode(params, 16 * wid + make_int3(-1, -1, lid_4));
                }
            } else if (lindex < 256 + 2 * 64) {
                if (lindex < 256 + 1 * 64 + 16) {
                    int lid_5                 = lindex % 16;
                    shared_v[0][1 + lid_5][0] = divergence_fetch_and_encode(params, 16 * wid + make_int3(-1, lid_5, -1));
                }
            } else if (lindex < 256 + 3 * 64) {
                if (lindex < 256 + 2 * 64 + 16) {
                    int lid_6                 = lindex % 16;
                    shared_v[0][0][1 + lid_6] = divergence_fetch_and_encode(params, 16 * wid + make_int3(lid_6, -1, -1));
                }
            } else if (lindex < 256 + 4 * 64) {
                if (lindex < 256 + 3 * 64 + 1) shared_v[0][0][0] = divergence_fetch_and_encode(params, 16 * wid + make_int3(-1, -1, -1));
            }
        }
        __threadfence_block();
        __syncthreads();
        float2 residual{};
        for (int k = 0; k < 2; k++)
            for (int j = 0; j < 2; j++)
                for (int i = 0; i < 2; i++) {
                    int3 lid_7       = lid + 8 * make_int3(i, j, k);
                    int3 index       = 16 * wid + lid_7;
                    float4 v_enu     = (divergence_decode4(1 + lid_7 + make_int3(0, 0, 0), shared_v));
                    float3 v_wnu     = (divergence_decode(1 + lid_7 + make_int3(-1, 0, 0), shared_v));
                    float3 v_esu     = (divergence_decode(1 + lid_7 + make_int3(0, -1, 0), shared_v));
                    float3 v_wsu     = (divergence_decode(1 + lid_7 + make_int3(-1, -1, 0), shared_v));
                    float3 v_end     = (divergence_decode(1 + lid_7 + make_int3(0, 0, -1), shared_v));
                    float3 v_wnd     = (divergence_decode(1 + lid_7 + make_int3(-1, 0, -1), shared_v));
                    float3 v_esd     = (divergence_decode(1 + lid_7 + make_int3(0, -1, -1), shared_v));
                    float3 v_wsd     = (divergence_decode(1 + lid_7 + make_int3(-1, -1, -1), shared_v));

                    // ============================================================================
                    // Evaluate the Vertex Divergence Error
                    // Average four velocities on each face and sum the three opposing-face differences.
                    // b = -(v_e - v_w + v_n - v_s + v_u - v_d) + extra.
                    // Exclude the low faces from statistics. Zero them when writing the RHS. TODO: REVIEW
                    // ============================================================================
                    float v_e        = 0.25f * (v_enu.x + v_esu.x + v_end.x + v_esd.x);
                    float v_w        = 0.25f * (v_wnu.x + v_wsu.x + v_wnd.x + v_wsd.x);
                    float v_n        = 0.25f * (v_enu.y + v_wnu.y + v_end.y + v_wnd.y);
                    float v_s        = 0.25f * (v_esu.y + v_wsu.y + v_esd.y + v_wsd.y);
                    float v_u        = 0.25f * (v_enu.z + v_wnu.z + v_esu.z + v_wsu.z);
                    float v_d        = 0.25f * (v_end.z + v_wnd.z + v_esd.z + v_wsd.z);
                    float divergence = (v_e - v_w) + (v_n - v_s) + (v_u - v_d);
                    float extra      = v_enu.w;
                    divergence       = (-divergence + extra);
                    if constexpr (measure_residual) {
                        if (!any(equal(index, to_int3(0))) && !any(greater_equal(index, params.velocity_input.size))) residual = ResidualReduction{}(residual, make_float2(divergence * divergence, fabsf(divergence)));
                    } else {
                        if (any(equal(index, to_int3(0)))) divergence = 0.0f;
                        if (!params.is_pre_divergence) {
                            unsigned int c = load_uint(params.collision_input, index).x;
                            if ((c & 1) == 0) divergence = 0.0f;
                        }
                        store(params.divergence_output, index, make_float4(divergence, 0.0f, 0.0f, 0.0f));
                        if (params.initialize_pressure) store(params.pressure_output, index, make_float4(8.0f / 9.0f * divergence / 8.0f, 0.0f, 0.0f, 0.0f));
                    }
                }
        if constexpr (measure_residual) {
            using BlockReduction = cub::BlockReduce<float2, 8, cub::BLOCK_REDUCE_WARP_REDUCTIONS, 8, 8>;
            __shared__ BlockReduction::TempStorage reduction;
            auto total = BlockReduction(reduction).Reduce(residual, ResidualReduction{});
            if (lindex == 0) params.residual_partials[blockIdx.x + gridDim.x * (blockIdx.y + gridDim.y * blockIdx.z)] = total;
        }
    }
    __global__ void finalize_residual(float2* partials, std::size_t block_count, float vertex_count) {
        using BlockReduction = cub::BlockReduce<float2, 256>;
        __shared__ BlockReduction::TempStorage reduction;
        float2 residual{};
        for (std::size_t i = threadIdx.x; i < block_count; i += blockDim.x) residual = ResidualReduction{}(residual, partials[i]);
        auto total = BlockReduction(reduction).Reduce(residual, ResidualReduction{});
        if (threadIdx.x == 0) partials[block_count] = make_float2(sqrtf(total.x / vertex_count), total.y);
    }

    // ============================================================================
    // Pressure Gradient and Velocity Update
    // Pressure lives at vertices. The correction is evaluated at the cell center.
    // ============================================================================
    static __device__ __forceinline__ float gradient_fetch_and_encode(const GradientParameters& params, int3 idx) {
        float p = load(params.pressure_input, idx).x;
        return p;
    }
    static __device__ __forceinline__ float gradient_decode(int3 idx, float (&shared_v)[17][17][17]) { return shared_v[idx.z][idx.y][idx.x]; }
    __global__ void gradient(GradientParameters params) {
        // ============================================================================
        // Stage the Vertex Pressure Tile
        // Load 17 vertices per axis for 16 cells, including the high-side faces, edges, and corner.
        // ============================================================================
        __shared__ float shared_v[17][17][17];
        int3 lid                                  = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid                                  = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex                                = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
        shared_v[lid.z + 0][lid.y + 0][lid.x + 0] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 0));
        shared_v[lid.z + 0][lid.y + 0][lid.x + 8] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 0));
        shared_v[lid.z + 0][lid.y + 8][lid.x + 0] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 0));
        shared_v[lid.z + 0][lid.y + 8][lid.x + 8] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 0));
        shared_v[lid.z + 8][lid.y + 0][lid.x + 0] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 8));
        shared_v[lid.z + 8][lid.y + 0][lid.x + 8] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 8));
        shared_v[lid.z + 8][lid.y + 8][lid.x + 0] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 8));
        shared_v[lid.z + 8][lid.y + 8][lid.x + 8] = gradient_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 8));
        if (lindex < 256) {
            int2 lid_2                     = make_int2(lindex % 16, lindex / 16);
            shared_v[lid_2.y][16][lid_2.x] = gradient_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, 16, lid_2.y));
            shared_v[lid_2.y][lid_2.x][16] = gradient_fetch_and_encode(params, 16 * wid + make_int3(16, lid_2.x, lid_2.y));
        } else {
            int2 lid_3                     = make_int2(lindex % 16, (lindex / 16) - 16);
            shared_v[16][lid_3.y][lid_3.x] = gradient_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, lid_3.y, 16));
            if (lindex < 256 + 1 * 64) {
                if (lindex < 256 + 0 * 64 + 16) {
                    int lid_4               = lindex % 16;
                    shared_v[lid_4][16][16] = gradient_fetch_and_encode(params, 16 * wid + make_int3(16, 16, lid_4));
                }
            } else if (lindex < 256 + 2 * 64) {
                if (lindex < 256 + 1 * 64 + 16) {
                    int lid_5               = lindex % 16;
                    shared_v[16][lid_5][16] = gradient_fetch_and_encode(params, 16 * wid + make_int3(16, lid_5, 16));
                }
            } else if (lindex < 256 + 3 * 64) {
                if (lindex < 256 + 2 * 64 + 16) {
                    int lid_6               = lindex % 16;
                    shared_v[16][16][lid_6] = gradient_fetch_and_encode(params, 16 * wid + make_int3(lid_6, 16, 16));
                }
            } else if (lindex < 256 + 4 * 64) {
                if (lindex < 256 + 3 * 64 + 1) shared_v[16][16][16] = gradient_fetch_and_encode(params, 16 * wid + make_int3(16, 16, 16));
            }
        }
        __threadfence_block();
        __syncthreads();
        for (int k = 0; k < 2; k++)
            for (int j = 0; j < 2; j++)
                for (int i = 0; i < 2; i++) {
                    int3 lid_7                     = lid + 8 * make_int3(i, j, k);
                    int3 index                     = 16 * wid + lid_7;

                    // ============================================================================
                    // Gate the Pressure Correction Near Colliders
                    // Only fully fluid cells subtract the gradient, preserving the prepared collider velocities.
                    // ============================================================================
                    unsigned int wg_collision_mask = load_uint(params.wg_collision_mask_8_input, index / 8).x;
                    float collision_mask           = 1.0f;
                    if (wg_collision_mask != 0) collision_mask = load_uint(params.collision_mask_input, index).x == 255 ? 1.0f : 0.0f;
                    {
                        float3 v    = to_float3(load(params.velocity_input, index));
                        float p_wsd = gradient_decode(lid_7 + make_int3(0, 0, 0), shared_v);
                        float p_esd = gradient_decode(lid_7 + make_int3(+1, 0, 0), shared_v);
                        float p_wnd = gradient_decode(lid_7 + make_int3(0, +1, 0), shared_v);
                        float p_end = gradient_decode(lid_7 + make_int3(+1, +1, 0), shared_v);
                        float p_wsu = gradient_decode(lid_7 + make_int3(0, 0, +1), shared_v);
                        float p_esu = gradient_decode(lid_7 + make_int3(+1, 0, +1), shared_v);
                        float p_wnu = gradient_decode(lid_7 + make_int3(0, +1, +1), shared_v);
                        float p_enu = gradient_decode(lid_7 + make_int3(+1, +1, +1), shared_v);

                        // ============================================================================
                        // Set the Outer High-Side Pressure
                        // The far face of the last cell uses zero exterior pressure.
                        // ============================================================================
                        if (index.x == params.size.x - 1) {
                            p_esd = 0.0f;
                            p_end = 0.0f;
                            p_esu = 0.0f;
                            p_enu = 0.0f;
                        }
                        if (index.y == params.size.y - 1) {
                            p_wnd = 0.0f;
                            p_end = 0.0f;
                            p_wnu = 0.0f;
                            p_enu = 0.0f;
                        }
                        if (index.z == params.size.z - 1) {
                            p_wsu = 0.0f;
                            p_esu = 0.0f;
                            p_wnu = 0.0f;
                            p_enu = 0.0f;
                        }

                        // ============================================================================
                        // Subtract Opposing-Face Pressure Differences
                        // Each p_e..p_d is the mean of four vertices on its face.
                        // v -= (p_e - p_w, p_n - p_s, p_u - p_d) * collision_mask.
                        // ============================================================================
                        float p_e = 0.25f * (p_enu + p_esu + p_end + p_esd);
                        float p_w = 0.25f * (p_wnu + p_wsu + p_wnd + p_wsd);
                        float p_n = 0.25f * (p_enu + p_wnu + p_end + p_wnd);
                        float p_s = 0.25f * (p_esu + p_wsu + p_esd + p_wsd);
                        float p_u = 0.25f * (p_enu + p_wnu + p_esu + p_wsu);
                        float p_d = 0.25f * (p_end + p_wnd + p_esd + p_wsd);
                        v         = v - make_float3(p_e - p_w, p_n - p_s, p_u - p_d) * collision_mask;
                        store(params.velocity_output, index, to_float4(v, 0.0f));
                    }
                }
    }

    // ============================================================================
    // Multigrid Restriction
    // Transfer the fine residual to the next coarser RHS with separable full weighting.
    // ============================================================================
    static __device__ __forceinline__ float restrict_fetch_and_encode(const RestrictParameters& params, int3 idx) {
        float x = load(params.r_input, idx).x;
        return x;
    }
    static __device__ __forceinline__ float restrict_decode(int3 idx, float (&shared_r)[17][17][17]) { return shared_r[idx.z][idx.y][idx.x]; }
    __global__ void restrict(RestrictParameters params) {
        // ============================================================================
        // Stage the Fine Residual Stencil
        // A coarse tile has 8 vertices per axis. Its fine stencil covers 17 samples per axis.
        // ============================================================================
        __shared__ float shared_r[17][17][17];
        int3 lid                                              = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid                                              = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex                                            = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
        shared_r[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 0] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 0));
        shared_r[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 8] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 0));
        shared_r[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 0] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 0));
        shared_r[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 8] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 0));
        shared_r[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 0] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 8));
        shared_r[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 8] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 8));
        shared_r[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 0] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 8));
        shared_r[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 8] = restrict_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 8));
        if (lindex < 256) {
            int2 lid_2                            = make_int2(lindex % 16, lindex / 16);
            shared_r[0][1 + lid_2.y][1 + lid_2.x] = restrict_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, lid_2.y, -1));
        } else {
            int2 lid_3                            = make_int2(lindex % 16, (lindex / 16) - 16);
            shared_r[1 + lid_3.y][0][1 + lid_3.x] = restrict_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, -1, lid_3.y));
        }
        if (lindex < 256) {
            int2 lid_4                            = make_int2(lindex % 16, lindex / 16);
            shared_r[1 + lid_4.y][1 + lid_4.x][0] = restrict_fetch_and_encode(params, 16 * wid + make_int3(-1, lid_4.x, lid_4.y));
        } else if (lindex < 256 + 1 * 64) {
            if (lindex < 256 + 0 * 64 + 16) {
                int lid_5                 = lindex % 16;
                shared_r[0][0][1 + lid_5] = restrict_fetch_and_encode(params, 16 * wid + make_int3(lid_5, -1, -1));
            }
        } else if (lindex < 256 + 2 * 64) {
            if (lindex < 256 + 1 * 64 + 16) {
                int lid_6                 = lindex % 16;
                shared_r[0][1 + lid_6][0] = restrict_fetch_and_encode(params, 16 * wid + make_int3(-1, lid_6, -1));
            }
        } else if (lindex < 256 + 3 * 64) {
            if (lindex < 256 + 2 * 64 + 16) {
                int lid_7                 = lindex % 16;
                shared_r[1 + lid_7][0][0] = restrict_fetch_and_encode(params, 16 * wid + make_int3(-1, -1, lid_7));
            }
        } else if (lindex < 256 + 4 * 64) {
            if (lindex < 256 + 3 * 64 + 1) shared_r[0][0][0] = restrict_fetch_and_encode(params, 16 * wid + make_int3(-1, -1, -1));
        }
        __threadfence_block();
        __syncthreads();
        {
            int3 idx    = 8 * wid + lid;
            int3 lid_8  = lid * 2;
            float r_wsd = restrict_decode(1 + lid_8 + make_int3(-1, -1, -1), shared_r);
            float r_wsc = restrict_decode(1 + lid_8 + make_int3(-1, -1, +0), shared_r);
            float r_wsu = restrict_decode(1 + lid_8 + make_int3(-1, -1, +1), shared_r);
            float r_wcd = restrict_decode(1 + lid_8 + make_int3(-1, +0, -1), shared_r);
            float r_wcc = restrict_decode(1 + lid_8 + make_int3(-1, +0, +0), shared_r);
            float r_wcu = restrict_decode(1 + lid_8 + make_int3(-1, +0, +1), shared_r);
            float r_wnd = restrict_decode(1 + lid_8 + make_int3(-1, +1, -1), shared_r);
            float r_wnc = restrict_decode(1 + lid_8 + make_int3(-1, +1, +0), shared_r);
            float r_wnu = restrict_decode(1 + lid_8 + make_int3(-1, +1, +1), shared_r);
            float r_csd = restrict_decode(1 + lid_8 + make_int3(+0, -1, -1), shared_r);
            float r_csc = restrict_decode(1 + lid_8 + make_int3(+0, -1, +0), shared_r);
            float r_csu = restrict_decode(1 + lid_8 + make_int3(+0, -1, +1), shared_r);
            float r_ccd = restrict_decode(1 + lid_8 + make_int3(+0, +0, -1), shared_r);
            float r_ccc = restrict_decode(1 + lid_8 + make_int3(+0, +0, +0), shared_r);
            float r_ccu = restrict_decode(1 + lid_8 + make_int3(+0, +0, +1), shared_r);
            float r_cnd = restrict_decode(1 + lid_8 + make_int3(+0, +1, -1), shared_r);
            float r_cnc = restrict_decode(1 + lid_8 + make_int3(+0, +1, +0), shared_r);
            float r_cnu = restrict_decode(1 + lid_8 + make_int3(+0, +1, +1), shared_r);
            float r_esd = restrict_decode(1 + lid_8 + make_int3(+1, -1, -1), shared_r);
            float r_esc = restrict_decode(1 + lid_8 + make_int3(+1, -1, +0), shared_r);
            float r_esu = restrict_decode(1 + lid_8 + make_int3(+1, -1, +1), shared_r);
            float r_ecd = restrict_decode(1 + lid_8 + make_int3(+1, +0, -1), shared_r);
            float r_ecc = restrict_decode(1 + lid_8 + make_int3(+1, +0, +0), shared_r);
            float r_ecu = restrict_decode(1 + lid_8 + make_int3(+1, +0, +1), shared_r);
            float r_end = restrict_decode(1 + lid_8 + make_int3(+1, +1, -1), shared_r);
            float r_enc = restrict_decode(1 + lid_8 + make_int3(+1, +1, +0), shared_r);
            float r_enu = restrict_decode(1 + lid_8 + make_int3(+1, +1, +1), shared_r);

            // ============================================================================
            // Apply Three-Axis Full Weighting
            // Apply (1, 2, 1) / 4 along Z, Y, then X about the fine vertex at twice the coarse index.
            // Scale the restricted RHS by 4 for the doubled grid spacing. Seed the coarse pressure with RHS / 9.
            // ============================================================================
            float r_ws  = (r_wsd + 2.0f * r_wsc + r_wsu) * 0.25f;
            float r_cs  = (r_csd + 2.0f * r_csc + r_csu) * 0.25f;
            float r_es  = (r_esd + 2.0f * r_esc + r_esu) * 0.25f;
            float r_wc  = (r_wcd + 2.0f * r_wcc + r_wcu) * 0.25f;
            float r_cc  = (r_ccd + 2.0f * r_ccc + r_ccu) * 0.25f;
            float r_ec  = (r_ecd + 2.0f * r_ecc + r_ecu) * 0.25f;
            float r_wn  = (r_wnd + 2.0f * r_wnc + r_wnu) * 0.25f;
            float r_cn  = (r_cnd + 2.0f * r_cnc + r_cnu) * 0.25f;
            float r_en  = (r_end + 2.0f * r_enc + r_enu) * 0.25f;
            float r_w   = (r_ws + 2.0f * r_wc + r_wn) * 0.25f;
            float r_c   = (r_cs + 2.0f * r_cc + r_cn) * 0.25f;
            float r_e   = (r_es + 2.0f * r_ec + r_en) * 0.25f;
            float r     = (r_w + 2.0f * r_c + r_e) * 0.25f;
            r *= 4.0f;
            if (any(equal(idx, to_int3(0)))) r = 0.0f;
            store(params.b_output, idx, make_float4(r, 0.0f, 0.0f, 0.0f));
            store(params.x_output, idx, (8.0f / 9.0f) * (1.0f / 8.0f) * make_float4(r, 0.0f, 0.0f, 0.0f));
        }
    }

    // ============================================================================
    // Multigrid Prolongation
    // Interpolate the coarse error at the fine vertices and add it to the current solution.
    // ============================================================================
    static __device__ __forceinline__ float prolongate_fetch_and_encode(const ProlongateParameters& params, int3 idx) {
        // ============================================================================
        // Extend Coarse Values at Closed Walls
        // Clamp only the sides selected in bbox_collision_mask.
        // ============================================================================
        int3 idx2 = idx;
        if (params.bbox_collision_mask != 0) {
            if ((params.bbox_collision_mask & 0x1) != 0) idx2.z = max(1, idx2.z);
            if ((params.bbox_collision_mask & 0x2) != 0) idx2.z = min(params.size.z - 1, idx2.z);
            if ((params.bbox_collision_mask & 0x4) != 0) idx2.x = max(1, idx2.x);
            if ((params.bbox_collision_mask & 0x8) != 0) idx2.x = min(params.size.x - 1, idx2.x);
            if ((params.bbox_collision_mask & 0x10) != 0) idx2.y = max(1, idx2.y);
            if ((params.bbox_collision_mask & 0x20) != 0) idx2.y = min(params.size.y - 1, idx2.y);
        }
        float x = load(params.e_input, idx2).x;
        return x;
    }
    static __device__ __forceinline__ float prolongate_decode(int3 idx, float (&shared_e)[9][9][9]) { return shared_e[idx.z][idx.y][idx.x]; }
    __global__ void prolongate(ProlongateParameters params) {
        // ============================================================================
        // Stage Coarse Corrections
        // Cache eight coarse samples per axis and one positive halo for the 16-vertex fine tile.
        // ============================================================================
        __shared__ float shared_e[9][9][9];
        int3 lid                      = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid                      = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex                    = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
        shared_e[lid.z][lid.y][lid.x] = prolongate_fetch_and_encode(params, 8 * wid + lid);
        if (lindex < 1 * 64) {
            int2 lid_2                    = make_int2(lindex % 8, lindex / 8);
            shared_e[8][lid_2.y][lid_2.x] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(lid_2.x, lid_2.y, +8));
        } else if (lindex < 2 * 64) {
            int2 lid_3                    = make_int2(lindex % 8, (lindex / 8) - 8);
            shared_e[lid_3.y][8][lid_3.x] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(lid_3.x, +8, lid_3.y));
        } else if (lindex < 3 * 64) {
            int2 lid_4                    = make_int2(lindex % 8, (lindex / 8) - 16);
            shared_e[lid_4.y][lid_4.x][8] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(+8, lid_4.x, lid_4.y));
        } else if (lindex < 4 * 64) {
            if (lindex < 3 * 64 + 8) {
                int lid_5             = lindex % 8;
                shared_e[lid_5][8][8] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(+8, +8, lid_5));
            }
        } else if (lindex < 5 * 64) {
            if (lindex < 4 * 64 + 8) {
                int lid_6             = lindex % 8;
                shared_e[8][lid_6][8] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(+8, lid_6, +8));
            }
        } else if (lindex < 6 * 64) {
            if (lindex < 5 * 64 + 8) {
                int lid_7             = lindex % 8;
                shared_e[8][8][lid_7] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(lid_7, +8, +8));
            }
        } else if (lindex < 7 * 64) {
            if (lindex < 6 * 64 + 1) shared_e[8][8][8] = prolongate_fetch_and_encode(params, 8 * wid + make_int3(+8, +8, +8));
        }
        __threadfence_block();
        __syncthreads();
        for (int k = 0; k < 2; k++)
            for (int j = 0; j < 2; j++)
                for (int i = 0; i < 2; i++) {
                    int3 lid_8 = lid + 8 * make_int3(i, j, k);
                    int3 idx2  = 16 * wid + lid_8;
                    if (any(equal(idx2, to_int3(0)))) continue;

                    // ============================================================================
                    // Interpolate from Fine-Index Parity
                    // Even indices reuse one coarse coordinate. Odd indices average its two neighbors on that axis.
                    // The eight-term mean implements the three axis-wise choices, including duplicated samples.
                    // ============================================================================
                    uint3 idx    = to_uint3(lid_8 / 2);
                    uint3 offset = to_uint3(lid_8 % 2);
                    float e_wsd  = prolongate_decode(make_int3(idx.x, idx.y, idx.z), shared_e);
                    float e_wsu  = prolongate_decode(make_int3(idx.x, idx.y, idx.z + offset.z), shared_e);
                    float e_wnd  = prolongate_decode(make_int3(idx.x, idx.y + offset.y, idx.z), shared_e);
                    float e_wnu  = prolongate_decode(make_int3(idx.x, idx.y + offset.y, idx.z + offset.z), shared_e);
                    float e_esd  = prolongate_decode(make_int3(idx.x + offset.x, idx.y, idx.z), shared_e);
                    float e_esu  = prolongate_decode(make_int3(idx.x + offset.x, idx.y, idx.z + offset.z), shared_e);
                    float e_end  = prolongate_decode(make_int3(idx.x + offset.x, idx.y + offset.y, idx.z), shared_e);
                    float e_enu  = prolongate_decode(make_int3(idx.x + offset.x, idx.y + offset.y, idx.z + offset.z), shared_e);
                    float e      = 0.125f * (e_wsd + e_wsu + e_wnd + e_wnu + e_esd + e_esu + e_end + e_enu);
                    float x      = load(params.x_input, idx2).x;
                    store(params.x_output, idx2, make_float4(x + e, 0.0f, 0.0f, 0.0f));
                }
    }

    // ============================================================================
    // Corner SOR Relaxation
    // The stencil couples the center to eight diagonal vertices at offsets (+/-1, +/-1, +/-1).
    // Each diagonal is weighted by the fully fluid flag of the cell between it and the center.
    // ============================================================================
    template <bool top_level>
    static __device__ __forceinline__ unsigned int corner_sor_fetch_and_encode(const CornerSorParameters<top_level>& params, int3 idx, const bool lower_x, const bool lower_y, const bool lower_z, const bool upper_x, const bool upper_y, const bool upper_z) {
        // ============================================================================
        // Pack Pressure and Occupancy
        // Pack pressure and floor(mask / 255) as two halves.
        // The exterior high halo is represented by zero pressure with unit weight.
        // ============================================================================
        if (upper_x && idx.x >= params.size.x) return pack_half(make_float2(0.0f, 1.0f));
        if (upper_y && idx.y >= params.size.y) return pack_half(make_float2(0.0f, 1.0f));
        if (upper_z && idx.z >= params.size.z) return pack_half(make_float2(0.0f, 1.0f));
        int3 idx2 = idx;
        if (lower_x) idx2.x = max(0, idx2.x);
        if (lower_y) idx2.y = max(0, idx2.y);
        if (lower_z) idx2.z = max(0, idx2.z);
        float x = load(params.x_input, idx2).x;
        float o = floor(unpack_unorm(load_uint(params.o_input, idx2).x).x);
        return pack_half(make_float2(x, o));
    }
    static __device__ __forceinline__ float2 corner_sor_decode(int3 idx, unsigned int (&shared_x)[19][20][20]) { return unpack_half(shared_x[idx.z][idx.y][idx.x]); }
    template <bool top_level>
    static __device__ __forceinline__ unsigned int corner_sor_fetch_and_encode2(const CornerSorParameters<top_level>& params, int3 idx, const bool lower_x, const bool lower_y, const bool lower_z, const bool upper_x, const bool upper_y, const bool upper_z) {
        // ============================================================================
        // Load Pressure for Unobstructed Tiles
        // Use FP32 shared values when all stencil weights are one. The high exterior still reads zero.
        // ============================================================================
        if (upper_x && idx.x >= params.size.x) return 0;
        if (upper_y && idx.y >= params.size.y) return 0;
        if (upper_z && idx.z >= params.size.z) return 0;
        int3 idx2 = idx;
        if (lower_x) idx2.x = max(0, idx2.x);
        if (lower_y) idx2.y = max(0, idx2.y);
        if (lower_z) idx2.z = max(0, idx2.z);
        float x = load(params.x_input, idx2).x;
        return __float_as_uint(x);
    }
    static __device__ __forceinline__ float corner_sor_decode2(int3 idx, unsigned int (&shared_x)[19][20][20]) { return __uint_as_float(shared_x[idx.z][idx.y][idx.x]); }
    static __device__ __forceinline__ float corner_sor_weight(int3 idx, unsigned int (&shared_x)[19][20][20]) {
        unsigned short value;
        ::cuda::std::memcpy(&value, reinterpret_cast<const unsigned char*>(&shared_x[idx.z][idx.y][idx.x]) + sizeof(value), sizeof(value));
        return __half2float(__ushort_as_half(value));
    }
    template <bool top_level>
    static __device__ __forceinline__ void corner_sor_process1(const CornerSorParameters<top_level>& params, int3 wid, int3 lid, const bool write_out, unsigned int (&shared_x)[19][20][20]) {
        int3 index     = 16 * wid + lid;
        float b        = load(params.b_input, index).x;
        float2 x_o_mmm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, -1, -1), shared_x);
        float2 x_o_pmm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, -1, -1), shared_x);
        float2 x_o_mpm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, +1, -1), shared_x);
        float2 x_o_ppm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, +1, -1), shared_x);
        float2 x_o_mmp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, -1, +1), shared_x);
        float2 x_o_pmp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, -1, +1), shared_x);
        float2 x_o_mpp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, +1, +1), shared_x);
        float2 x_o_ppp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, +1, +1), shared_x);
        float o_mm0    = corner_sor_weight(make_int3(2, 2, 1) + lid + make_int3(-1, -1, +0), shared_x);
        float o_m0m    = corner_sor_weight(make_int3(2, 2, 1) + lid + make_int3(-1, +0, -1), shared_x);
        float o_0mm    = corner_sor_weight(make_int3(2, 2, 1) + lid + make_int3(+0, -1, -1), shared_x);
        float o_m00    = corner_sor_weight(make_int3(2, 2, 1) + lid + make_int3(-1, +0, +0), shared_x);
        float o_0m0    = corner_sor_weight(make_int3(2, 2, 1) + lid + make_int3(+0, -1, +0), shared_x);
        float o_00m    = corner_sor_weight(make_int3(2, 2, 1) + lid + make_int3(+0, +0, -1), shared_x);
        float2 x_o_000 = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+0, +0, +0), shared_x);
        float o_mmm    = x_o_mmm.y;
        float o_pmm    = o_0mm;
        float o_mpm    = o_m0m;
        float o_ppm    = o_00m;
        float o_mmp    = o_mm0;
        float o_pmp    = o_0m0;
        float o_mpp    = o_m00;
        float o_ppp    = x_o_000.y;
        float x_mmm    = x_o_mmm.x;
        float x_pmm    = x_o_pmm.x;
        float x_mpm    = x_o_mpm.x;
        float x_ppm    = x_o_ppm.x;
        float x_mmp    = x_o_mmp.x;
        float x_pmp    = x_o_pmp.x;
        float x_mpp    = x_o_mpp.x;
        float x_ppp    = x_o_ppp.x;
        float x_000    = x_o_000.x;

        // ============================================================================
        // Relax an Even Slice with Collision Weights
        // x_target = (4 * b + sum(o_i * x_i)) / sum(o_i).
        // x = mix(x_000, x_target, omega). Update the pressure half while preserving the occupancy half.
        // ============================================================================
        float weight   = (o_mmm + o_pmm + o_mpm + o_ppm + o_mmp + o_pmp + o_mpp + o_ppp);
        float x        = 4.0f * b;
        x += o_ppp * x_ppp;
        x += o_ppm * x_ppm;
        x += o_pmp * x_pmp;
        x += o_pmm * x_pmm;
        x += o_mpp * x_mpp;
        x += o_mpm * x_mpm;
        x += o_mmp * x_mmp;
        x += o_mmm * x_mmm;
        x /= weight;
        x = mix(x_000, x, params.omega);
        if (weight == 0.0f || any(less_equal(index, to_int3(0))) || any(greater_equal(index, params.size))) x = 0.0f;
        x_o_000.x               = x;
        unsigned short pressure = __half_as_ushort(__float2half_rn(x_o_000.x));
        ::cuda::std::memcpy(&shared_x[1 + lid.z][2 + lid.y][2 + lid.x], &pressure, sizeof(pressure));
        if (write_out) {
            float y = corner_sor_decode(make_int3(2, 2, 1) + lid, shared_x).x;
            store(params.x_output, index, make_float4(y, 0.0f, 0.0f, 0.0f));
        }
    }
    template <bool top_level>
    static __device__ __forceinline__ void corner_sor_process2(const CornerSorParameters<top_level>& params, int3 wid, int3 lid, unsigned int (&shared_x)[19][20][20]) {
        int3 index     = 16 * wid + lid;
        float b        = load(params.b_input, index).x;
        float2 x_o_mmm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, -1, -1), shared_x);
        float2 x_o_pmm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, -1, -1), shared_x);
        float2 x_o_mpm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, +1, -1), shared_x);
        float2 x_o_ppm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, +1, -1), shared_x);
        float2 x_o_mmp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, -1, +1), shared_x);
        float2 x_o_pmp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, -1, +1), shared_x);
        float2 x_o_mpp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, +1, +1), shared_x);
        float2 x_o_ppp = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+1, +1, +1), shared_x);
        float2 x_o_mm0 = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, -1, +0), shared_x);
        float2 x_o_m0m = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, +0, -1), shared_x);
        float2 x_o_0mm = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+0, -1, -1), shared_x);
        float2 x_o_m00 = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(-1, +0, +0), shared_x);
        float2 x_o_0m0 = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+0, -1, +0), shared_x);
        float2 x_o_00m = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+0, +0, -1), shared_x);
        float2 x_o_000 = corner_sor_decode(make_int3(2, 2, 1) + lid + make_int3(+0, +0, +0), shared_x);
        float o_mmm    = x_o_mmm.y;
        float o_pmm    = x_o_0mm.y;
        float o_mpm    = x_o_m0m.y;
        float o_ppm    = x_o_00m.y;
        float o_mmp    = x_o_mm0.y;
        float o_pmp    = x_o_0m0.y;
        float o_mpp    = x_o_m00.y;
        float o_ppp    = x_o_000.y;
        float x_mmm    = x_o_mmm.x;
        float x_pmm    = x_o_pmm.x;
        float x_mpm    = x_o_mpm.x;
        float x_ppm    = x_o_ppm.x;
        float x_mmp    = x_o_mmp.x;
        float x_pmp    = x_o_pmp.x;
        float x_mpp    = x_o_mpp.x;
        float x_ppp    = x_o_ppp.x;
        float x_000    = x_o_000.x;

        // ============================================================================
        // Relax an Odd Slice with Collision Weights
        // Use the same weighted stencil with the updated even-slice samples.
        // Write the odd slice directly to the output field.
        // ============================================================================
        float weight   = (o_mmm + o_pmm + o_mpm + o_ppm + o_mmp + o_pmp + o_mpp + o_ppp);
        float x        = 4.0f * b;
        x += o_ppp * x_ppp;
        x += o_ppm * x_ppm;
        x += o_pmp * x_pmp;
        x += o_pmm * x_pmm;
        x += o_mpp * x_mpp;
        x += o_mpm * x_mpm;
        x += o_mmp * x_mmp;
        x += o_mmm * x_mmm;
        x /= weight;
        x = mix(x_000, x, params.omega);
        if (weight == 0.0f || any(less_equal(index, to_int3(0))) || any(greater_equal(index, params.size))) x = 0.0f;
        store(params.x_output, index, make_float4(x, 0.0f, 0.0f, 0.0f));
    }
    template <bool top_level>
    static __device__ __forceinline__ void corner_sor_process3(const CornerSorParameters<top_level>& params, int3 wid, int3 lid, const bool write_out, unsigned int (&shared_x)[19][20][20]) {
        int3 index  = 16 * wid + lid;
        float b     = load(params.b_input, index).x;
        float x_mmm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, -1, -1), shared_x);
        float x_pmm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, -1, -1), shared_x);
        float x_mpm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, +1, -1), shared_x);
        float x_ppm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, +1, -1), shared_x);
        float x_mmp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, -1, +1), shared_x);
        float x_pmp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, -1, +1), shared_x);
        float x_mpp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, +1, +1), shared_x);
        float x_ppp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, +1, +1), shared_x);
        float x_000 = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+0, +0, +0), shared_x);

        // ============================================================================
        // Relax an Even Slice Without Collisions
        // With eight unit weights, x_target = (4 * b + sum(x_i)) / 8.
        // Keep the new value in shared memory for the odd slices.
        // ============================================================================
        float x     = 4.0f * b;
        x += x_ppp;
        x += x_ppm;
        x += x_pmp;
        x += x_pmm;
        x += x_mpp;
        x += x_mpm;
        x += x_mmp;
        x += x_mmm;
        x /= 8.0f;
        x = mix(x_000, x, params.omega);
        if (any(less_equal(index, to_int3(0))) || any(greater_equal(index, params.size))) x = 0.0f;
        x_000                                     = x;
        shared_x[1 + lid.z][2 + lid.y][2 + lid.x] = __float_as_uint(x_000);
        if (write_out) {
            float y = corner_sor_decode2(make_int3(2, 2, 1) + lid, shared_x);
            store(params.x_output, index, make_float4(y, 0.0f, 0.0f, 0.0f));
        }
    }
    template <bool top_level>
    static __device__ __forceinline__ void corner_sor_process4(const CornerSorParameters<top_level>& params, int3 wid, int3 lid, unsigned int (&shared_x)[19][20][20]) {
        int3 index  = 16 * wid + lid;
        float b     = load(params.b_input, index).x;
        float x_mmm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, -1, -1), shared_x);
        float x_pmm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, -1, -1), shared_x);
        float x_mpm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, +1, -1), shared_x);
        float x_ppm = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, +1, -1), shared_x);
        float x_mmp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, -1, +1), shared_x);
        float x_pmp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, -1, +1), shared_x);
        float x_mpp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(-1, +1, +1), shared_x);
        float x_ppp = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+1, +1, +1), shared_x);
        float x_000 = corner_sor_decode2(make_int3(2, 2, 1) + lid + make_int3(+0, +0, +0), shared_x);

        // ============================================================================
        // Relax an Odd Slice Without Collisions
        // Read the updated even slices and write the relaxed result to the output field.
        // ============================================================================
        float x     = 4.0f * b;
        x += x_ppp;
        x += x_ppm;
        x += x_pmp;
        x += x_pmm;
        x += x_mpp;
        x += x_mpm;
        x += x_mmp;
        x += x_mmm;
        x /= 8.0f;
        x = mix(x_000, x, params.omega);
        if (any(less_equal(index, to_int3(0))) || any(greater_equal(index, params.size))) x = 0.0f;
        store(params.x_output, index, make_float4(x, 0.0f, 0.0f, 0.0f));
    }
    template <bool top_level>
    static __device__ __forceinline__ bool corner_sor_has_collisions(const CornerSorParameters<top_level>& params, uint3 wid) {
        if (params.is_top_level) return load_uint(params.wg_collision_mask_16_input, to_int3(wid)).x != 0;
        else return any(greater_equal(wid - params.wid_lower, params.wid_upper));
    }
    template <bool top_level>
    __global__ __maxnreg__(64) void corner_sor(CornerSorParameters<top_level> params) {
        __shared__ unsigned int shared_x[19][20][20];
        int3 lid            = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid            = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        unsigned int lindex = (threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z));

        // ============================================================================
        // Choose the Tile Stencil
        // Use packed occupancy on collision or closed-wall tiles and unit weights elsewhere.
        // The shared halo extends far enough to relax the even neighbors needed by the odd slices.
        // ============================================================================
        if (corner_sor_has_collisions(params, to_uint3(wid))) {
            {
                shared_x[1 + lid.z + 0][2 + lid.y + 0][2 + lid.x + 0] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 0][2 + lid.y + 0][2 + lid.x + 8] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 0][2 + lid.y + 8][2 + lid.x + 0] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 0][2 + lid.y + 8][2 + lid.x + 8] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 0][2 + lid.x + 0] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 8), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 0][2 + lid.x + 8] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 8), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 8][2 + lid.x + 0] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 8), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 8][2 + lid.x + 8] = corner_sor_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 8), false, false, false, false, false, false);
            }
            {
                int3 lid_2                                       = make_int3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), extract_bits(lindex, 8, 1));
                shared_x[1 + lid_2.y][2 + lid_2.x][0 + lid_2.z]  = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_2.z, lid_2.x, lid_2.y) + make_int3(-2, 0, 0), true, false, false, false, false, false);
                shared_x[1 + lid_2.y][2 + lid_2.x][18 + lid_2.z] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_2.z, lid_2.x, lid_2.y) + make_int3(16, 0, 0), false, false, false, true, false, false);
                shared_x[1 + lid_2.y][0 + lid_2.z][2 + lid_2.x]  = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, lid_2.z, lid_2.y) + make_int3(0, -2, 0), false, true, false, false, false, false);
                shared_x[1 + lid_2.y][18 + lid_2.z][2 + lid_2.x] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, lid_2.z, lid_2.y) + make_int3(0, 16, 0), false, false, false, false, true, false);
                shared_x[17 + lid_2.z][2 + lid_2.y][2 + lid_2.x] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, lid_2.y, lid_2.z) + make_int3(0, 0, 16), false, false, false, false, false, true);
            }
            if (lindex < 256) {
                int2 lid_3                            = make_int2(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4));
                shared_x[0][2 + lid_3.y][2 + lid_3.x] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, lid_3.y, -1), false, false, true, false, false, false);
            } else {
                int3 lid_4 = make_int3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1), extract_bits(lindex, 5, 1));
                if (lindex < 5 * 64) shared_x[17 + lid_4.z][0 + lid_4.y][2 + lid_4.x] = 1 * corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_4.x, lid_4.y, lid_4.z) + make_int3(0, -2, 16), false, true, false, false, false, true);
                else if (lindex < 6 * 64) shared_x[17 + lid_4.z][18 + lid_4.y][2 + lid_4.x] = 1 * corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_4.x, lid_4.y, lid_4.z) + make_int3(0, 16, 16), false, false, false, false, true, true);
                else if (lindex < 7 * 64) shared_x[17 + lid_4.z][2 + lid_4.x][0 + lid_4.y] = 1 * corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_4.y, lid_4.x, lid_4.z) + make_int3(-2, 0, 16), true, false, false, false, false, true);
                else if (lindex < 8 * 64) shared_x[17 + lid_4.z][2 + lid_4.x][18 + lid_4.y] = 1 * corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_4.y, lid_4.x, lid_4.z) + make_int3(16, 0, 16), false, false, false, true, false, true);
            }
            if (lindex < 6 * 64) {
                int3 lid_5 = make_int3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1), extract_bits(lindex, 5, 1));
                if (lindex < 1 * 64) shared_x[1 + lid_5.x][0 + lid_5.z][0 + lid_5.y] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_5.y, lid_5.z, lid_5.x) + make_int3(-2, -2, 0), true, true, false, false, false, false);
                else if (lindex < 2 * 64) shared_x[1 + lid_5.x][0 + lid_5.z][18 + lid_5.y] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_5.y, lid_5.z, lid_5.x) + make_int3(16, -2, 0), false, true, false, true, false, false);
                else if (lindex < 3 * 64) shared_x[1 + lid_5.x][18 + lid_5.z][0 + lid_5.y] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_5.y, lid_5.z, lid_5.x) + make_int3(-2, 16, 0), true, false, false, false, true, false);
                else if (lindex < 4 * 64) shared_x[1 + lid_5.x][18 + lid_5.z][18 + lid_5.y] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_5.y, lid_5.z, lid_5.x) + make_int3(16, 16, 0), false, false, false, true, true, false);
                else if (lindex < 5 * 64) shared_x[0][lid_5.y + 18 * lid_5.z][2 + lid_5.x] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_5.x, lid_5.y, 0) + make_int3(0, -2 + 18 * lid_5.z, -1), false, true, true, false, true, false);
                else if (lindex < 6 * 64) shared_x[0][2 + lid_5.x][lid_5.y + 18 * lid_5.z] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(lid_5.y, lid_5.x, 0) + make_int3(-2 + 18 * lid_5.z, 0, -1), true, false, true, true, false, false);
            } else if (lindex < 7 * 64) {
                int3 lid1                                                                              = make_int3(extract_bits(lindex, 0, 1), extract_bits(lindex, 1, 1), extract_bits(lindex, 2, 1));
                int3 lid2                                                                              = make_int3(extract_bits(lindex, 3, 1), extract_bits(lindex, 4, 1), extract_bits(lindex, 5, 1));
                shared_x[max(0, lid2.z * 18 + lid1.z - 1)][lid2.y * 18 + lid1.y][lid2.x * 18 + lid1.x] = corner_sor_fetch_and_encode(params, 16 * wid + make_int3(-2 + 18 * lid2.x + lid1.x, -2 + 18 * lid2.y + lid1.y, max(-1, -2 + lid2.z * 18 + lid1.z)), true, true, true, true, true, true);
            }
            __threadfence_block();
            __syncthreads();

            // ============================================================================
            // Update Even Slices and Their Halo
            // Write the tile interior to the output field and update halo vertices in shared memory only.
            // ============================================================================
            {
                {
                    uint3 lid_6 = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), extract_bits(lindex, 8, 1));
                    if (lid_6.z == 0) {
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 0), true, shared_x);
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 2), true, shared_x);
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 4), true, shared_x);
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 6), true, shared_x);
                    } else {
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 8), true, shared_x);
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 10), true, shared_x);
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 12), true, shared_x);
                        corner_sor_process1(params, wid, make_int3(lid_6.x, lid_6.y, 14), true, shared_x);
                    }
                }
                {
                    uint3 lid_7 = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 3), extract_bits(lindex, 7, 2));
                    if (lid_7.z == 0) corner_sor_process1(params, wid, make_int3(lid_7.x, -1, 2 * lid_7.y), false, shared_x);
                    else if (lid_7.z == 1) corner_sor_process1(params, wid, make_int3(lid_7.x, 16, 2 * lid_7.y), false, shared_x);
                    else if (lid_7.z == 2) corner_sor_process1(params, wid, make_int3(-1, lid_7.x, 2 * lid_7.y), false, shared_x);
                    else if (lid_7.z == 3) corner_sor_process1(params, wid, make_int3(16, lid_7.x, 2 * lid_7.y), false, shared_x);
                }
                if (lindex < 256) {
                    uint3 lid_8 = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), extract_bits(lindex, 8, 1));
                    corner_sor_process1(params, wid, make_int3(lid_8.x, lid_8.y, 16), false, shared_x);
                } else if (lindex >= 256 + 0 * 64 && lindex < 256 + 0 * 64 + 32) {
                    uint3 lid_9 = make_uint3(extract_bits(lindex, 0, 3), extract_bits(lindex, 3, 1), extract_bits(lindex, 4, 1));
                    corner_sor_process1(params, wid, make_int3(-1 + int(lid_9.y) * 17, -1 + int(lid_9.z) * 17, 2 * lid_9.x), false, shared_x);
                } else if (lindex >= 256 + 1 * 64 && lindex < 256 + 1 * 64 + 32) {
                    uint2 lid_10 = make_uint2(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1));
                    corner_sor_process1(params, wid, make_int3(lid_10.x, -1 + int(lid_10.y) * 17, 16), false, shared_x);
                } else if (lindex >= 256 + 2 * 64 && lindex < 256 + 2 * 64 + 32) {
                    uint2 lid_11 = make_uint2(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1));
                    corner_sor_process1(params, wid, make_int3(-1 + int(lid_11.y) * 17, lid_11.x, 16), false, shared_x);
                } else if (lindex >= 256 + 3 * 64 && lindex < 256 + 3 * 64 + 4) {
                    uint2 lid_12 = make_uint2(extract_bits(lindex, 0, 1), extract_bits(lindex, 1, 1));
                    corner_sor_process1(params, wid, make_int3(-1 + int(lid_12.x) * 17, -1 + int(lid_12.y) * 17, 16), false, shared_x);
                }
            }
            __threadfence_block();
            __syncthreads();

            // ============================================================================
            // Update Odd Slices from Shared Pressure
            // After the barrier, all required even slices are ready. The odd slices write directly to the output field.
            // ============================================================================
            {
                corner_sor_process2(params, wid, make_int3(lid.x + 0, lid.y + 0, 2 * lid.z + 1), shared_x);
                corner_sor_process2(params, wid, make_int3(lid.x + 8, lid.y + 0, 2 * lid.z + 1), shared_x);
                corner_sor_process2(params, wid, make_int3(lid.x + 0, lid.y + 8, 2 * lid.z + 1), shared_x);
                corner_sor_process2(params, wid, make_int3(lid.x + 8, lid.y + 8, 2 * lid.z + 1), shared_x);
            }
        } else {
            {
                shared_x[1 + lid.z + 0][2 + lid.y + 0][2 + lid.x + 0] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 0, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 0][2 + lid.y + 0][2 + lid.x + 8] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 0, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 0][2 + lid.y + 8][2 + lid.x + 0] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 8, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 0][2 + lid.y + 8][2 + lid.x + 8] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 8, 0), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 0][2 + lid.x + 0] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 0, 8), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 0][2 + lid.x + 8] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 0, 8), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 8][2 + lid.x + 0] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 8, 8), false, false, false, false, false, false);
                shared_x[1 + lid.z + 8][2 + lid.y + 8][2 + lid.x + 8] = corner_sor_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 8, 8), false, false, false, false, false, false);
            }
            {
                int3 lid_13                                         = make_int3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), extract_bits(lindex, 8, 1));
                shared_x[1 + lid_13.y][2 + lid_13.x][0 + lid_13.z]  = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_13.z, lid_13.x, lid_13.y) + make_int3(-2, 0, 0), true, false, false, false, false, false);
                shared_x[1 + lid_13.y][2 + lid_13.x][18 + lid_13.z] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_13.z, lid_13.x, lid_13.y) + make_int3(16, 0, 0), false, false, false, true, false, false);
                shared_x[1 + lid_13.y][0 + lid_13.z][2 + lid_13.x]  = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_13.x, lid_13.z, lid_13.y) + make_int3(0, -2, 0), false, true, false, false, false, false);
                shared_x[1 + lid_13.y][18 + lid_13.z][2 + lid_13.x] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_13.x, lid_13.z, lid_13.y) + make_int3(0, 16, 0), false, false, false, false, true, false);
                shared_x[17 + lid_13.z][2 + lid_13.y][2 + lid_13.x] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_13.x, lid_13.y, lid_13.z) + make_int3(0, 0, 16), false, false, false, false, false, true);
            }
            if (lindex < 256) {
                int2 lid_14                             = make_int2(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4));
                shared_x[0][2 + lid_14.y][2 + lid_14.x] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_14.x, lid_14.y, -1), false, false, true, false, false, false);
            } else {
                int3 lid_15 = make_int3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1), extract_bits(lindex, 5, 1));
                if (lindex < 5 * 64) shared_x[17 + lid_15.z][0 + lid_15.y][2 + lid_15.x] = 1 * corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_15.x, lid_15.y, lid_15.z) + make_int3(0, -2, 16), false, true, false, false, false, true);
                else if (lindex < 6 * 64) shared_x[17 + lid_15.z][18 + lid_15.y][2 + lid_15.x] = 1 * corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_15.x, lid_15.y, lid_15.z) + make_int3(0, 16, 16), false, false, false, false, true, true);
                else if (lindex < 7 * 64) shared_x[17 + lid_15.z][2 + lid_15.x][0 + lid_15.y] = 1 * corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_15.y, lid_15.x, lid_15.z) + make_int3(-2, 0, 16), true, false, false, false, false, true);
                else if (lindex < 8 * 64) shared_x[17 + lid_15.z][2 + lid_15.x][18 + lid_15.y] = 1 * corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_15.y, lid_15.x, lid_15.z) + make_int3(16, 0, 16), false, false, false, true, false, true);
            }
            if (lindex < 6 * 64) {
                int3 lid_16 = make_int3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1), extract_bits(lindex, 5, 1));
                if (lindex < 1 * 64) shared_x[1 + lid_16.x][0 + lid_16.z][0 + lid_16.y] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_16.y, lid_16.z, lid_16.x) + make_int3(-2, -2, 0), true, true, false, false, false, false);
                else if (lindex < 2 * 64) shared_x[1 + lid_16.x][0 + lid_16.z][18 + lid_16.y] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_16.y, lid_16.z, lid_16.x) + make_int3(16, -2, 0), false, true, false, true, false, false);
                else if (lindex < 3 * 64) shared_x[1 + lid_16.x][18 + lid_16.z][0 + lid_16.y] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_16.y, lid_16.z, lid_16.x) + make_int3(-2, 16, 0), true, false, false, false, true, false);
                else if (lindex < 4 * 64) shared_x[1 + lid_16.x][18 + lid_16.z][18 + lid_16.y] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_16.y, lid_16.z, lid_16.x) + make_int3(16, 16, 0), false, false, false, true, true, false);
                else if (lindex < 5 * 64) shared_x[0][lid_16.y + 18 * lid_16.z][2 + lid_16.x] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_16.x, lid_16.y, 0) + make_int3(0, -2 + 18 * lid_16.z, -1), false, true, true, false, true, false);
                else if (lindex < 6 * 64) shared_x[0][2 + lid_16.x][lid_16.y + 18 * lid_16.z] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(lid_16.y, lid_16.x, 0) + make_int3(-2 + 18 * lid_16.z, 0, -1), true, false, true, true, false, false);
            } else if (lindex < 7 * 64) {
                int3 lid1_2                                                                                        = make_int3(extract_bits(lindex, 0, 1), extract_bits(lindex, 1, 1), extract_bits(lindex, 2, 1));
                int3 lid2_2                                                                                        = make_int3(extract_bits(lindex, 3, 1), extract_bits(lindex, 4, 1), extract_bits(lindex, 5, 1));
                shared_x[max(0, lid2_2.z * 18 + lid1_2.z - 1)][lid2_2.y * 18 + lid1_2.y][lid2_2.x * 18 + lid1_2.x] = corner_sor_fetch_and_encode2(params, 16 * wid + make_int3(-2 + 18 * lid2_2.x + lid1_2.x, -2 + 18 * lid2_2.y + lid1_2.y, max(-1, -2 + lid2_2.z * 18 + lid1_2.z)), true, true, true, true, true, true);
            }
            __threadfence_block();
            __syncthreads();

            // ============================================================================
            // Update Even Slices with Unit Weights
            // Use the same two-phase update without reading collision data.
            // ============================================================================
            {
                {
                    uint3 lid_17 = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), extract_bits(lindex, 8, 1));
                    if (lid_17.z == 0) {
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 0), true, shared_x);
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 2), true, shared_x);
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 4), true, shared_x);
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 6), true, shared_x);
                    } else {
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 8), true, shared_x);
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 10), true, shared_x);
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 12), true, shared_x);
                        corner_sor_process3(params, wid, make_int3(lid_17.x, lid_17.y, 14), true, shared_x);
                    }
                }
                {
                    uint3 lid_18 = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 3), extract_bits(lindex, 7, 2));
                    if (lid_18.z == 0) corner_sor_process3(params, wid, make_int3(lid_18.x, -1, 2 * lid_18.y), false, shared_x);
                    else if (lid_18.z == 1) corner_sor_process3(params, wid, make_int3(lid_18.x, 16, 2 * lid_18.y), false, shared_x);
                    else if (lid_18.z == 2) corner_sor_process3(params, wid, make_int3(-1, lid_18.x, 2 * lid_18.y), false, shared_x);
                    else if (lid_18.z == 3) corner_sor_process3(params, wid, make_int3(16, lid_18.x, 2 * lid_18.y), false, shared_x);
                }
                if (lindex < 256) {
                    uint3 lid_19 = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), extract_bits(lindex, 8, 1));
                    corner_sor_process3(params, wid, make_int3(lid_19.x, lid_19.y, 16), false, shared_x);
                } else if (lindex >= 256 + 0 * 64 && lindex < 256 + 0 * 64 + 32) {
                    uint3 lid_20 = make_uint3(extract_bits(lindex, 0, 3), extract_bits(lindex, 3, 1), extract_bits(lindex, 4, 1));
                    corner_sor_process3(params, wid, make_int3(-1 + int(lid_20.y) * 17, -1 + int(lid_20.z) * 17, 2 * lid_20.x), false, shared_x);
                } else if (lindex >= 256 + 1 * 64 && lindex < 256 + 1 * 64 + 32) {
                    uint2 lid_21 = make_uint2(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1));
                    corner_sor_process3(params, wid, make_int3(lid_21.x, -1 + int(lid_21.y) * 17, 16), false, shared_x);
                } else if (lindex >= 256 + 2 * 64 && lindex < 256 + 2 * 64 + 32) {
                    uint2 lid_22 = make_uint2(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 1));
                    corner_sor_process3(params, wid, make_int3(-1 + int(lid_22.y) * 17, lid_22.x, 16), false, shared_x);
                } else if (lindex >= 256 + 3 * 64 && lindex < 256 + 3 * 64 + 4) {
                    uint2 lid_23 = make_uint2(extract_bits(lindex, 0, 1), extract_bits(lindex, 1, 1));
                    corner_sor_process3(params, wid, make_int3(-1 + int(lid_23.x) * 17, -1 + int(lid_23.y) * 17, 16), false, shared_x);
                }
            }
            __threadfence_block();
            __syncthreads();

            // ============================================================================
            // Finish the Unobstructed Tile
            // The odd slices read the new even values after the block barrier.
            // ============================================================================
            {
                corner_sor_process4(params, wid, make_int3(lid.x + 0, lid.y + 0, 2 * lid.z + 1), shared_x);
                corner_sor_process4(params, wid, make_int3(lid.x + 8, lid.y + 0, 2 * lid.z + 1), shared_x);
                corner_sor_process4(params, wid, make_int3(lid.x + 0, lid.y + 8, 2 * lid.z + 1), shared_x);
                corner_sor_process4(params, wid, make_int3(lid.x + 8, lid.y + 8, 2 * lid.z + 1), shared_x);
            }
        }
    }

    // ============================================================================
    // Corner Residual
    // For the SOR stencil, A(x) = (sum(o_i) * x_000 - sum(o_i * x_i)) / 4.
    // The next multigrid level receives a restricted form of b - A(x).
    // ============================================================================
    template <bool top_level>
    static __device__ __forceinline__ unsigned int corner_residual_fetch_and_encode(const CornerResidualParameters<top_level>& params, int3 idx) {
        float x = load(params.x_input, idx).x;
        float o = floor(unpack_unorm(load_uint(params.o_input, idx).x).x);
        return pack_half(make_float2(x, o));
    }
    static __device__ __forceinline__ float2 corner_residual_decode(int3 idx, unsigned int (&shared_x)[18][18][18]) { return unpack_half(shared_x[idx.z][idx.y][idx.x]); }
    template <bool top_level>
    static __device__ __forceinline__ unsigned int corner_residual_fetch_and_encode2(const CornerResidualParameters<top_level>& params, int3 idx) {
        float x = load(params.x_input, idx).x;
        return __float_as_uint(x);
    }
    static __device__ __forceinline__ float corner_residual_decode2(int3 idx, unsigned int (&shared_x)[18][18][18]) { return __uint_as_float(shared_x[idx.z][idx.y][idx.x]); }
    template <bool top_level>
    static __device__ __forceinline__ bool corner_residual_has_collisions(const CornerResidualParameters<top_level>& params, uint3 wid) {
        if (params.is_top_level) return load_uint(params.wg_collision_mask_16_input, to_int3(wid)).x != 0;
        else return any(greater_equal(wid - params.wid_lower, params.wid_upper));
    }
    template <bool top_level>
    __global__ void corner_residual(CornerResidualParameters<top_level> params) {
        // ============================================================================
        // Stage the Residual Stencil
        // A 16-vertex tile needs one halo on either side of each axis.
        // Collision tiles pack pressure and occupancy together. Other tiles keep pressure as FP32.
        // ============================================================================
        __shared__ unsigned int shared_x[18][18][18];
        int3 lid   = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid   = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
        if (corner_residual_has_collisions(params, to_uint3(wid))) {
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 0] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 8] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 0] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 8] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 0));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 0] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 8] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 0] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 8] = corner_residual_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 8));
            if (lindex < 256) {
                int2 lid_2                            = make_int2(lindex % 16, lindex / 16);
                shared_x[0][1 + lid_2.y][1 + lid_2.x] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, lid_2.y, -1));
                shared_x[1 + lid_2.y][0][1 + lid_2.x] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, -1, lid_2.y));
                shared_x[1 + lid_2.y][1 + lid_2.x][0] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(-1, lid_2.x, lid_2.y));
            } else {
                int2 lid_3                             = make_int2(lindex % 16, (lindex / 16) - 16);
                shared_x[17][1 + lid_3.y][1 + lid_3.x] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, lid_3.y, 16));
                shared_x[1 + lid_3.y][17][1 + lid_3.x] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, 16, lid_3.y));
                shared_x[1 + lid_3.y][1 + lid_3.x][17] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(16, lid_3.x, lid_3.y));
            }
            if (lindex < 3 * 64) {
                int lindex2 = lindex % 64;
                int idx     = lindex2 % 16;
                int idy     = lindex2 / 16;
                if (lindex < 1 * 64) shared_x[17 * (idy / 2)][17 * (idy % 2)][1 + idx] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(0, -1, -1) + make_int3(idx, 0, 0) + 17 * make_int3(0, idy % 2, idy / 2));
                else if (lindex < 2 * 64) shared_x[17 * (idy / 2)][1 + idx][17 * (idy % 2)] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(-1, 0, -1) + make_int3(0, idx, 0) + 17 * make_int3(idy % 2, 0, idy / 2));
                else if (lindex < 3 * 64) shared_x[1 + idx][17 * (idy / 2)][17 * (idy % 2)] = corner_residual_fetch_and_encode(params, 16 * wid + make_int3(-1, -1, 0) + make_int3(0, 0, idx) + 17 * make_int3(idy % 2, idy / 2, 0));
            } else if (lindex < 3 * 64 + 8) {
                int lindex2_2                    = lindex % 8;
                int z                            = lindex2_2 / 4;
                int xy                           = lindex2_2 % 4;
                int x                            = xy % 2;
                int y                            = xy / 2;
                shared_x[17 * z][17 * y][17 * x] = corner_residual_fetch_and_encode(params, 16 * wid + to_int3(-1) + 17 * make_int3(x, y, z));
            }
            __threadfence_block();
            __syncthreads();
            for (int k = 0; k < 2; k++)
                for (int j = 0; j < 2; j++)
                    for (int i = 0; i < 2; i++) {
                        int3 lid_4     = lid + 8 * make_int3(i, j, k);
                        int3 index     = 16 * wid + lid_4;
                        float b        = load(params.b_input, index).x;
                        float2 x_o_mmm = corner_residual_decode(1 + lid_4 + make_int3(-1, -1, -1), shared_x);
                        float2 x_o_pmm = corner_residual_decode(1 + lid_4 + make_int3(+1, -1, -1), shared_x);
                        float2 x_o_mpm = corner_residual_decode(1 + lid_4 + make_int3(-1, +1, -1), shared_x);
                        float2 x_o_ppm = corner_residual_decode(1 + lid_4 + make_int3(+1, +1, -1), shared_x);
                        float2 x_o_mmp = corner_residual_decode(1 + lid_4 + make_int3(-1, -1, +1), shared_x);
                        float2 x_o_pmp = corner_residual_decode(1 + lid_4 + make_int3(+1, -1, +1), shared_x);
                        float2 x_o_mpp = corner_residual_decode(1 + lid_4 + make_int3(-1, +1, +1), shared_x);
                        float2 x_o_ppp = corner_residual_decode(1 + lid_4 + make_int3(+1, +1, +1), shared_x);
                        float2 x_o_mm0 = corner_residual_decode(1 + lid_4 + make_int3(-1, -1, +0), shared_x);
                        float2 x_o_m0m = corner_residual_decode(1 + lid_4 + make_int3(-1, +0, -1), shared_x);
                        float2 x_o_0mm = corner_residual_decode(1 + lid_4 + make_int3(+0, -1, -1), shared_x);
                        float2 x_o_m00 = corner_residual_decode(1 + lid_4 + make_int3(-1, +0, +0), shared_x);
                        float2 x_o_0m0 = corner_residual_decode(1 + lid_4 + make_int3(+0, -1, +0), shared_x);
                        float2 x_o_00m = corner_residual_decode(1 + lid_4 + make_int3(+0, +0, -1), shared_x);
                        float2 x_o_000 = corner_residual_decode(1 + lid_4 + make_int3(+0, +0, +0), shared_x);
                        float o_mmm    = x_o_mmm.y;
                        float o_pmm    = x_o_0mm.y;
                        float o_mpm    = x_o_m0m.y;
                        float o_ppm    = x_o_00m.y;
                        float o_mmp    = x_o_mm0.y;
                        float o_pmp    = x_o_0m0.y;
                        float o_mpp    = x_o_m00.y;
                        float o_ppp    = x_o_000.y;
                        float x_mmm    = x_o_mmm.x;
                        float x_pmm    = x_o_pmm.x;
                        float x_mpm    = x_o_mpm.x;
                        float x_ppm    = x_o_ppm.x;
                        float x_mmp    = x_o_mmp.x;
                        float x_pmp    = x_o_pmp.x;
                        float x_mpp    = x_o_mpp.x;
                        float x_ppp    = x_o_ppp.x;
                        float x_000    = x_o_000.x;
                        if (index.x >= params.size.x - 1) {
                            x_pmm = 0.0f;
                            x_ppm = 0.0f;
                            x_pmp = 0.0f;
                            x_ppp = 0.0f;
                        }
                        if (index.y >= params.size.y - 1) {
                            x_mpm = 0.0f;
                            x_ppm = 0.0f;
                            x_mpp = 0.0f;
                            x_ppp = 0.0f;
                        }
                        if (index.z >= params.size.z - 1) {
                            x_mmp = 0.0f;
                            x_pmp = 0.0f;
                            x_mpp = 0.0f;
                            x_ppp = 0.0f;
                        }

                        // ============================================================================
                        // Evaluate the Weighted Residual
                        // r = b + (sum(o_i * x_i) - sum(o_i) * x_000) / 4.
                        // Suppress the residual when no adjacent cell is fully fluid or the vertex is on a low face.
                        // ============================================================================
                        float weight = (o_mmm + o_pmm + o_mpm + o_ppm + o_mmp + o_pmp + o_mpp + o_ppp);
                        float x_2    = 0.0f;
                        x_2 += o_ppp * x_ppp;
                        x_2 += o_ppm * x_ppm;
                        x_2 += o_pmp * x_pmp;
                        x_2 += o_pmm * x_pmm;
                        x_2 += o_mpp * x_mpp;
                        x_2 += o_mpm * x_mpm;
                        x_2 += o_mmp * x_mmp;
                        x_2 += o_mmm * x_mmm;
                        x_2 -= weight * x_000;
                        x_2 /= 4.0f;
                        x_2 += b;
                        if (weight == 0.0f || any(equal(index, to_int3(0)))) x_2 = 0.0f;
                        store(params.x_output, index, make_float4(x_2, 0.0f, 0.0f, 0.0f));
                    }
        } else {
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 0] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 8] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 0] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 8, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 8] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 8, 0));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 0] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 8] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 0] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(0, 8, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 8] = corner_residual_fetch_and_encode2(params, 16 * wid + lid + make_int3(8, 8, 8));
            if (lindex < 256) {
                int2 lid_5                            = make_int2(lindex % 16, lindex / 16);
                shared_x[0][1 + lid_5.y][1 + lid_5.x] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(lid_5.x, lid_5.y, -1));
                shared_x[1 + lid_5.y][0][1 + lid_5.x] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(lid_5.x, -1, lid_5.y));
                shared_x[1 + lid_5.y][1 + lid_5.x][0] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(-1, lid_5.x, lid_5.y));
            } else {
                int2 lid_6                             = make_int2(lindex % 16, (lindex / 16) - 16);
                shared_x[17][1 + lid_6.y][1 + lid_6.x] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(lid_6.x, lid_6.y, 16));
                shared_x[1 + lid_6.y][17][1 + lid_6.x] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(lid_6.x, 16, lid_6.y));
                shared_x[1 + lid_6.y][1 + lid_6.x][17] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(16, lid_6.x, lid_6.y));
            }
            if (lindex < 3 * 64) {
                int lindex2_3 = lindex % 64;
                int idx_2     = lindex2_3 % 16;
                int idy_2     = lindex2_3 / 16;
                if (lindex < 1 * 64) shared_x[17 * (idy_2 / 2)][17 * (idy_2 % 2)][1 + idx_2] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(0, -1, -1) + make_int3(idx_2, 0, 0) + 17 * make_int3(0, idy_2 % 2, idy_2 / 2));
                else if (lindex < 2 * 64) shared_x[17 * (idy_2 / 2)][1 + idx_2][17 * (idy_2 % 2)] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(-1, 0, -1) + make_int3(0, idx_2, 0) + 17 * make_int3(idy_2 % 2, 0, idy_2 / 2));
                else if (lindex < 3 * 64) shared_x[1 + idx_2][17 * (idy_2 / 2)][17 * (idy_2 % 2)] = corner_residual_fetch_and_encode2(params, 16 * wid + make_int3(-1, -1, 0) + make_int3(0, 0, idx_2) + 17 * make_int3(idy_2 % 2, idy_2 / 2, 0));
            } else if (lindex < 3 * 64 + 8) {
                int lindex2_4                          = lindex % 8;
                int z_2                                = lindex2_4 / 4;
                int xy_2                               = lindex2_4 % 4;
                int x_3                                = xy_2 % 2;
                int y_2                                = xy_2 / 2;
                shared_x[17 * z_2][17 * y_2][17 * x_3] = corner_residual_fetch_and_encode2(params, 16 * wid + to_int3(-1) + 17 * make_int3(x_3, y_2, z_2));
            }
            __threadfence_block();
            __syncthreads();
            for (int k_2 = 0; k_2 < 2; k_2++)
                for (int j_2 = 0; j_2 < 2; j_2++)
                    for (int i_2 = 0; i_2 < 2; i_2++) {
                        int3 lid_7    = lid + 8 * make_int3(i_2, j_2, k_2);
                        int3 index_2  = 16 * wid + lid_7;
                        float b_2     = load(params.b_input, index_2).x;
                        float x_mmm_2 = corner_residual_decode2(1 + lid_7 + make_int3(-1, -1, -1), shared_x);
                        float x_pmm_2 = corner_residual_decode2(1 + lid_7 + make_int3(+1, -1, -1), shared_x);
                        float x_mpm_2 = corner_residual_decode2(1 + lid_7 + make_int3(-1, +1, -1), shared_x);
                        float x_ppm_2 = corner_residual_decode2(1 + lid_7 + make_int3(+1, +1, -1), shared_x);
                        float x_mmp_2 = corner_residual_decode2(1 + lid_7 + make_int3(-1, -1, +1), shared_x);
                        float x_pmp_2 = corner_residual_decode2(1 + lid_7 + make_int3(+1, -1, +1), shared_x);
                        float x_mpp_2 = corner_residual_decode2(1 + lid_7 + make_int3(-1, +1, +1), shared_x);
                        float x_ppp_2 = corner_residual_decode2(1 + lid_7 + make_int3(+1, +1, +1), shared_x);
                        float x_000_2 = corner_residual_decode2(1 + lid_7 + make_int3(+0, +0, +0), shared_x);
                        if (index_2.x >= params.size.x - 1) {
                            x_pmm_2 = 0.0f;
                            x_ppm_2 = 0.0f;
                            x_pmp_2 = 0.0f;
                            x_ppp_2 = 0.0f;
                        }
                        if (index_2.y >= params.size.y - 1) {
                            x_mpm_2 = 0.0f;
                            x_ppm_2 = 0.0f;
                            x_mpp_2 = 0.0f;
                            x_ppp_2 = 0.0f;
                        }
                        if (index_2.z >= params.size.z - 1) {
                            x_mmp_2 = 0.0f;
                            x_pmp_2 = 0.0f;
                            x_mpp_2 = 0.0f;
                            x_ppp_2 = 0.0f;
                        }

                        // ============================================================================
                        // Evaluate the Unit-Weight Residual
                        // r = b + (sum(x_i) - 8 * x_000) / 4.
                        // ============================================================================
                        float weight_2 = 8.0f;
                        float x_4      = 0.0f;
                        x_4 += x_ppp_2;
                        x_4 += x_ppm_2;
                        x_4 += x_pmp_2;
                        x_4 += x_pmm_2;
                        x_4 += x_mpp_2;
                        x_4 += x_mpm_2;
                        x_4 += x_mmp_2;
                        x_4 += x_mmm_2;
                        x_4 -= weight_2 * x_000_2;
                        x_4 /= 4.0f;
                        x_4 += b_2;
                        if (any(equal(index_2, to_int3(0)))) x_4 = 0.0f;
                        store(params.x_output, index_2, make_float4(x_4, 0.0f, 0.0f, 0.0f));
                    }
        }
    }

    // ============================================================================
    // Vertex Correction
    // Apply a damped update with a wider stencil that includes axial, edge, and corner neighbors.
    // ============================================================================
    template <bool top_level>
    static __device__ __forceinline__ unsigned int vertex_correction_fetch_and_encode(const VertexCorrectionParameters<top_level>& params, uint3 idx) {
        if (any(greater_equal(idx, params.size))) return 0;
        float x = load(params.x_input, to_int3(idx)).x;
        float o = floor(unpack_unorm(load_uint(params.o_input, to_int3(idx)).x).x);
        return pack_half(make_float2(x, o));
    }
    static __device__ __forceinline__ float2 vertex_correction_decode(uint3 idx, unsigned int (&shared_x)[18][18][18]) { return unpack_half(shared_x[idx.z][idx.y][idx.x]); }
    template <bool top_level>
    static __device__ __forceinline__ unsigned int vertex_correction_fetch_and_encode2(const VertexCorrectionParameters<top_level>& params, uint3 idx) {
        if (any(greater_equal(idx, params.size))) return 0;
        float x = load(params.x_input, to_int3(idx)).x;
        return __float_as_uint(x);
    }
    static __device__ __forceinline__ float vertex_correction_decode2(uint3 idx, unsigned int (&shared_x)[18][18][18]) { return __uint_as_float(shared_x[idx.z][idx.y][idx.x]); }
    template <bool top_level>
    static __device__ __forceinline__ bool vertex_correction_has_collisions(const VertexCorrectionParameters<top_level>& params, uint3 wid) {
        if (params.is_top_level) return load_uint(params.wg_collision_mask_16_input, to_int3(wid)).x != 0;
        else return any(greater_equal(wid - params.wid_lower, params.wid_upper));
    }
    template <bool top_level>
    __global__ void vertex_correction(VertexCorrectionParameters<top_level> params) {
        // ============================================================================
        // Stage Pressure for the Wider Stencil
        // Read from a fixed input tile. Each thread sweeps eight consecutive vertices along Z.
        // ============================================================================
        __shared__ unsigned int shared_x[18][18][18];
        uint3 lid           = make_uint3(threadIdx.x, threadIdx.y, threadIdx.z);
        uint3 wid           = make_uint3(blockIdx.x, blockIdx.y, blockIdx.z);
        unsigned int lindex = (threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z));
        if (vertex_correction_has_collisions(params, (wid))) {
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 0] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(0, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 8] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(8, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 0] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(0, 8, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 8] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(8, 8, 0));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 0] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(0, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 8] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(8, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 0] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(0, 8, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 8] = vertex_correction_fetch_and_encode(params, 16 * wid + lid + make_uint3(8, 8, 8));
            if (lindex < 256) {
                uint2 lid_2                           = make_uint2(lindex % 16, lindex / 16);
                shared_x[0][1 + lid_2.y][1 + lid_2.x] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(make_int3(lid_2.x, lid_2.y, -1)));
                shared_x[1 + lid_2.y][0][1 + lid_2.x] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(make_int3(lid_2.x, -1, lid_2.y)));
                shared_x[1 + lid_2.y][1 + lid_2.x][0] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(make_int3(-1, lid_2.x, lid_2.y)));
            } else {
                uint2 lid_3                            = make_uint2(lindex % 16, (lindex / 16) - 16);
                shared_x[17][1 + lid_3.y][1 + lid_3.x] = vertex_correction_fetch_and_encode(params, 16 * wid + make_uint3(lid_3.x, lid_3.y, 16));
                shared_x[1 + lid_3.y][17][1 + lid_3.x] = vertex_correction_fetch_and_encode(params, 16 * wid + make_uint3(lid_3.x, 16, lid_3.y));
                shared_x[1 + lid_3.y][1 + lid_3.x][17] = vertex_correction_fetch_and_encode(params, 16 * wid + make_uint3(16, lid_3.x, lid_3.y));
            }
            if (lindex < 3 * 64) {
                unsigned int lindex2 = lindex % 64;
                unsigned int idx     = lindex2 % 16;
                unsigned int idy     = lindex2 / 16;
                if (lindex < 1 * 64) shared_x[17 * (idy / 2)][17 * (idy % 2)][1 + idx] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(make_int3(0, -1, -1)) + make_uint3(idx, 0, 0) + 17 * make_uint3(0, idy % 2, idy / 2));
                else if (lindex < 2 * 64) shared_x[17 * (idy / 2)][1 + idx][17 * (idy % 2)] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(make_int3(-1, 0, -1)) + make_uint3(0, idx, 0) + 17 * make_uint3(idy % 2, 0, idy / 2));
                else if (lindex < 3 * 64) shared_x[1 + idx][17 * (idy / 2)][17 * (idy % 2)] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(make_int3(-1, -1, 0)) + make_uint3(0, 0, idx) + 17 * make_uint3(idy % 2, idy / 2, 0));
            } else if (lindex < 3 * 64 + 8) {
                unsigned int lindex2_2           = lindex % 8;
                unsigned int z                   = lindex2_2 / 4;
                unsigned int xy                  = lindex2_2 % 4;
                unsigned int x                   = xy % 2;
                unsigned int y                   = xy / 2;
                shared_x[17 * z][17 * y][17 * x] = vertex_correction_fetch_and_encode(params, 16 * wid + to_uint3(to_int3(-1)) + 17 * make_uint3(x, y, z));
            }
            __threadfence_block();
            __syncthreads();
            uint3 lid_4    = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), 15 - 0 - 8 * extract_bits(lindex, 8, 1));
            uint3 index    = 16 * wid + lid_4;
            float2 x_o_mmp = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, -1, +1)), shared_x);
            float2 x_o_pmp = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+1, -1, +1)), shared_x);
            float2 x_o_mpp = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, +1, +1)), shared_x);
            float2 x_o_ppp = vertex_correction_decode(1 + lid_4 + make_uint3(+1, +1, +1), shared_x);
            float2 x_o_m0p = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, +0, +1)), shared_x);
            float2 x_o_p0p = vertex_correction_decode(1 + lid_4 + make_uint3(+1, +0, +1), shared_x);
            float2 x_o_0mp = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+0, -1, +1)), shared_x);
            float2 x_o_0pp = vertex_correction_decode(1 + lid_4 + make_uint3(+0, +1, +1), shared_x);
            float2 x_o_00p = vertex_correction_decode(1 + lid_4 + make_uint3(+0, +0, +1), shared_x);
            float x_mmp    = x_o_mmp.x;
            float x_pmp    = x_o_pmp.x;
            float x_mpp    = x_o_mpp.x;
            float x_ppp    = x_o_ppp.x;
            float x_m0p    = x_o_m0p.x;
            float x_p0p    = x_o_p0p.x;
            float x_0mp    = x_o_0mp.x;
            float x_0pp    = x_o_0pp.x;
            float x_00p    = x_o_00p.x;
            float2 x_o_mm0 = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, -1, +0)), shared_x);
            float2 x_o_pm0 = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+1, -1, +0)), shared_x);
            float2 x_o_mp0 = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, +1, +0)), shared_x);
            float2 x_o_pp0 = vertex_correction_decode(1 + lid_4 + make_uint3(+1, +1, +0), shared_x);
            float2 x_o_m00 = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, +0, +0)), shared_x);
            float2 x_o_p00 = vertex_correction_decode(1 + lid_4 + make_uint3(+1, +0, +0), shared_x);
            float2 x_o_0m0 = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+0, -1, +0)), shared_x);
            float2 x_o_0p0 = vertex_correction_decode(1 + lid_4 + make_uint3(+0, +1, +0), shared_x);
            float2 x_o_000 = vertex_correction_decode(1 + lid_4 + make_uint3(+0, +0, +0), shared_x);
            float x_mm0    = x_o_mm0.x;
            float x_pm0    = x_o_pm0.x;
            float x_mp0    = x_o_mp0.x;
            float x_pp0    = x_o_pp0.x;
            float x_m00    = x_o_m00.x;
            float x_p00    = x_o_p00.x;
            float x_0m0    = x_o_0m0.x;
            float x_0p0    = x_o_0p0.x;
            float x_000    = x_o_000.x;
            float o_mmp    = x_o_mm0.y;
            float o_pmp    = x_o_0m0.y;
            float o_mpp    = x_o_m00.y;
            float o_ppp    = x_o_000.y;

            // ============================================================================
            // Slide a Three-Plane Pressure Window
            // Keep the upper and center 3 x 3 planes in registers and load one new lower plane per step.
            // ============================================================================
            for (unsigned int k = 0; k < 8; k++) {
                float b        = load(params.b_input, to_int3(index)).x;
                float2 x_o_mmm = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, -1, -1)), shared_x);
                float2 x_o_pmm = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+1, -1, -1)), shared_x);
                float2 x_o_mpm = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, +1, -1)), shared_x);
                float2 x_o_ppm = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+1, +1, -1)), shared_x);
                float2 x_o_m0m = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(-1, +0, -1)), shared_x);
                float2 x_o_p0m = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+1, +0, -1)), shared_x);
                float2 x_o_0mm = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+0, -1, -1)), shared_x);
                float2 x_o_0pm = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+0, +1, -1)), shared_x);
                float2 x_o_00m = vertex_correction_decode(1 + lid_4 + to_uint3(make_int3(+0, +0, -1)), shared_x);
                float o_mmm    = x_o_mmm.y;
                float o_pmm    = x_o_0mm.y;
                float o_mpm    = x_o_m0m.y;
                float o_ppm    = x_o_00m.y;
                float x_mmm    = x_o_mmm.x;
                float x_pmm    = x_o_pmm.x;
                float x_mpm    = x_o_mpm.x;
                float x_ppm    = x_o_ppm.x;
                float x_m0m    = x_o_m0m.x;
                float x_p0m    = x_o_p0m.x;
                float x_0mm    = x_o_0mm.x;
                float x_0pm    = x_o_0pm.x;
                float x_00m    = x_o_00m.x;

                // ============================================================================
                // Solve the Weighted Vertex Stencil
                // Per adjacent cell, combine 3 * corner + sum(three edge neighbors) - sum(three axial neighbors).
                // x_target = (16 * b + sum(o_i * cell_term_i)) / (3 * sum(o_i)).
                // Blend x_target and x_000 equally. An isolated or low-face vertex is set to zero.
                // ============================================================================
                float weight   = 3.0f * (o_mmm + o_pmm + o_mpm + o_ppm + o_mmp + o_pmp + o_mpp + o_ppp);
                float x_2      = 16.0f * b;
                x_2 += o_ppp * (3 * x_ppp + x_pp0 + x_p0p + x_0pp - x_p00 - x_0p0 - x_00p);
                x_2 += o_ppm * (3 * x_ppm + x_pp0 + x_p0m + x_0pm - x_p00 - x_0p0 - x_00m);
                x_2 += o_pmp * (3 * x_pmp + x_pm0 + x_p0p + x_0mp - x_p00 - x_0m0 - x_00p);
                x_2 += o_pmm * (3 * x_pmm + x_pm0 + x_p0m + x_0mm - x_p00 - x_0m0 - x_00m);
                x_2 += o_mpp * (3 * x_mpp + x_mp0 + x_m0p + x_0pp - x_m00 - x_0p0 - x_00p);
                x_2 += o_mpm * (3 * x_mpm + x_mp0 + x_m0m + x_0pm - x_m00 - x_0p0 - x_00m);
                x_2 += o_mmp * (3 * x_mmp + x_mm0 + x_m0p + x_0mp - x_m00 - x_0m0 - x_00p);
                x_2 += o_mmm * (3 * x_mmm + x_mm0 + x_m0m + x_0mm - x_m00 - x_0m0 - x_00m);
                x_2 /= weight;
                x_2 = mix(x_000, x_2, .5f);
                if (weight == 0.0f || any(equal(index, to_uint3(0)))) x_2 = 0.0f;
                store(params.x_output, to_int3(index), make_float4(x_2, 0.0f, 0.0f, 0.0f));

                // ============================================================================
                // Shift the Window Down One Slice
                // Reuse the input center plane as the upper plane and the input lower plane as the center.
                // ============================================================================
                x_mmp = x_mm0;
                x_pmp = x_pm0;
                x_mpp = x_mp0;
                x_ppp = x_pp0;
                x_m0p = x_m00;
                x_p0p = x_p00;
                x_0mp = x_0m0;
                x_0pp = x_0p0;
                x_00p = x_000;
                o_mmp = o_mmm;
                o_pmp = o_pmm;
                o_mpp = o_mpm;
                o_ppp = o_ppm;
                x_mm0 = x_mmm;
                x_pm0 = x_pmm;
                x_mp0 = x_mpm;
                x_pp0 = x_ppm;
                x_m00 = x_m0m;
                x_p00 = x_p0m;
                x_0m0 = x_0mm;
                x_0p0 = x_0pm;
                x_000 = x_00m;
                lid_4.z -= 1;
                index.z -= 1;
            }
        } else {
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 0] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(0, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 0][1 + lid.x + 8] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(8, 0, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 0] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(0, 8, 0));
            shared_x[1 + lid.z + 0][1 + lid.y + 8][1 + lid.x + 8] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(8, 8, 0));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 0] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(0, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 0][1 + lid.x + 8] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(8, 0, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 0] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(0, 8, 8));
            shared_x[1 + lid.z + 8][1 + lid.y + 8][1 + lid.x + 8] = vertex_correction_fetch_and_encode2(params, 16 * wid + lid + make_uint3(8, 8, 8));
            if (lindex < 256) {
                uint2 lid_5                           = make_uint2(lindex % 16, lindex / 16);
                shared_x[0][1 + lid_5.y][1 + lid_5.x] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(make_int3(lid_5.x, lid_5.y, -1)));
                shared_x[1 + lid_5.y][0][1 + lid_5.x] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(make_int3(lid_5.x, -1, lid_5.y)));
                shared_x[1 + lid_5.y][1 + lid_5.x][0] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(make_int3(-1, lid_5.x, lid_5.y)));
            } else {
                uint2 lid_6                            = make_uint2(lindex % 16, (lindex / 16) - 16);
                shared_x[17][1 + lid_6.y][1 + lid_6.x] = vertex_correction_fetch_and_encode2(params, 16 * wid + make_uint3(lid_6.x, lid_6.y, 16));
                shared_x[1 + lid_6.y][17][1 + lid_6.x] = vertex_correction_fetch_and_encode2(params, 16 * wid + make_uint3(lid_6.x, 16, lid_6.y));
                shared_x[1 + lid_6.y][1 + lid_6.x][17] = vertex_correction_fetch_and_encode2(params, 16 * wid + make_uint3(16, lid_6.x, lid_6.y));
            }
            if (lindex < 3 * 64) {
                unsigned int lindex2_3 = lindex % 64;
                unsigned int idx_2     = lindex2_3 % 16;
                unsigned int idy_2     = lindex2_3 / 16;
                if (lindex < 1 * 64) shared_x[17 * (idy_2 / 2)][17 * (idy_2 % 2)][1 + idx_2] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(make_int3(0, -1, -1)) + make_uint3(idx_2, 0, 0) + 17 * make_uint3(0, idy_2 % 2, idy_2 / 2));
                else if (lindex < 2 * 64) shared_x[17 * (idy_2 / 2)][1 + idx_2][17 * (idy_2 % 2)] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(make_int3(-1, 0, -1)) + make_uint3(0, idx_2, 0) + 17 * make_uint3(idy_2 % 2, 0, idy_2 / 2));
                else if (lindex < 3 * 64) shared_x[1 + idx_2][17 * (idy_2 / 2)][17 * (idy_2 % 2)] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(make_int3(-1, -1, 0)) + make_uint3(0, 0, idx_2) + 17 * make_uint3(idy_2 % 2, idy_2 / 2, 0));
            } else if (lindex < 3 * 64 + 8) {
                unsigned int lindex2_4                 = lindex % 8;
                unsigned int z_2                       = lindex2_4 / 4;
                unsigned int xy_2                      = lindex2_4 % 4;
                unsigned int x_3                       = xy_2 % 2;
                unsigned int y_2                       = xy_2 / 2;
                shared_x[17 * z_2][17 * y_2][17 * x_3] = vertex_correction_fetch_and_encode2(params, 16 * wid + to_uint3(to_int3(-1)) + 17 * make_uint3(x_3, y_2, z_2));
            }
            __threadfence_block();
            __syncthreads();
            uint3 lid_7   = make_uint3(extract_bits(lindex, 0, 4), extract_bits(lindex, 4, 4), 15 - 8 * extract_bits(lindex, 8, 1));
            uint3 index_2 = 16 * wid + lid_7;
            float x_mmp_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, -1, +1)), shared_x);
            float x_pmp_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+1, -1, +1)), shared_x);
            float x_mpp_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, +1, +1)), shared_x);
            float x_ppp_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+1, +1, +1), shared_x);
            float x_m0p_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, +0, +1)), shared_x);
            float x_p0p_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+1, +0, +1), shared_x);
            float x_0mp_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+0, -1, +1)), shared_x);
            float x_0pp_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+0, +1, +1), shared_x);
            float x_00p_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+0, +0, +1), shared_x);
            float x_mm0_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, -1, +0)), shared_x);
            float x_pm0_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+1, -1, +0)), shared_x);
            float x_mp0_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, +1, +0)), shared_x);
            float x_pp0_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+1, +1, +0), shared_x);
            float x_m00_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, +0, +0)), shared_x);
            float x_p00_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+1, +0, +0), shared_x);
            float x_0m0_2 = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+0, -1, +0)), shared_x);
            float x_0p0_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+0, +1, +0), shared_x);
            float x_000_2 = vertex_correction_decode2(1 + lid_7 + make_uint3(+0, +0, +0), shared_x);
            for (unsigned int k_2 = 0; k_2 < 8; k_2++) {
                float b_2      = load(params.b_input, to_int3(index_2)).x;
                float x_mmm_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, -1, -1)), shared_x);
                float x_pmm_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+1, -1, -1)), shared_x);
                float x_mpm_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, +1, -1)), shared_x);
                float x_ppm_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+1, +1, -1)), shared_x);
                float x_m0m_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(-1, +0, -1)), shared_x);
                float x_p0m_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+1, +0, -1)), shared_x);
                float x_0mm_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+0, -1, -1)), shared_x);
                float x_0pm_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+0, +1, -1)), shared_x);
                float x_00m_2  = vertex_correction_decode2(1 + lid_7 + to_uint3(make_int3(+0, +0, -1)), shared_x);

                // ============================================================================
                // Solve the Unit-Weight Vertex Stencil
                // All eight cell contributions have unit weight, so the denominator is 24.
                // Blend halfway toward the update before moving the three-plane window.
                // ============================================================================
                float weight_2 = 24.0f;
                float x_4      = 16.0f * b_2;
                x_4 += (3 * x_ppp_2 + x_pp0_2 + x_p0p_2 + x_0pp_2 - x_p00_2 - x_0p0_2 - x_00p_2);
                x_4 += (3 * x_ppm_2 + x_pp0_2 + x_p0m_2 + x_0pm_2 - x_p00_2 - x_0p0_2 - x_00m_2);
                x_4 += (3 * x_pmp_2 + x_pm0_2 + x_p0p_2 + x_0mp_2 - x_p00_2 - x_0m0_2 - x_00p_2);
                x_4 += (3 * x_pmm_2 + x_pm0_2 + x_p0m_2 + x_0mm_2 - x_p00_2 - x_0m0_2 - x_00m_2);
                x_4 += (3 * x_mpp_2 + x_mp0_2 + x_m0p_2 + x_0pp_2 - x_m00_2 - x_0p0_2 - x_00p_2);
                x_4 += (3 * x_mpm_2 + x_mp0_2 + x_m0m_2 + x_0pm_2 - x_m00_2 - x_0p0_2 - x_00m_2);
                x_4 += (3 * x_mmp_2 + x_mm0_2 + x_m0p_2 + x_0mp_2 - x_m00_2 - x_0m0_2 - x_00p_2);
                x_4 += (3 * x_mmm_2 + x_mm0_2 + x_m0m_2 + x_0mm_2 - x_m00_2 - x_0m0_2 - x_00m_2);
                x_4 /= weight_2;
                x_4 = mix(x_000_2, x_4, .5f);
                if (any(equal(index_2, to_uint3(0)))) x_4 = 0.0f;
                store(params.x_output, to_int3(index_2), make_float4(x_4, 0.0f, 0.0f, 0.0f));
                x_mmp_2 = x_mm0_2;
                x_pmp_2 = x_pm0_2;
                x_mpp_2 = x_mp0_2;
                x_ppp_2 = x_pp0_2;
                x_m0p_2 = x_m00_2;
                x_p0p_2 = x_p00_2;
                x_0mp_2 = x_0m0_2;
                x_0pp_2 = x_0p0_2;
                x_00p_2 = x_000_2;
                x_mm0_2 = x_mmm_2;
                x_pm0_2 = x_pmm_2;
                x_mp0_2 = x_mpm_2;
                x_pp0_2 = x_ppm_2;
                x_m00_2 = x_m0m_2;
                x_p00_2 = x_p0m_2;
                x_0m0_2 = x_0mm_2;
                x_0p0_2 = x_0pm_2;
                x_000_2 = x_00m_2;
                lid_7.z -= 1;
                index_2.z -= 1;
            }
        }
    }
    __global__ void copy_pressure(Field<Format::half1> input, Field<Format::half1> output) {
        int3 index = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 8 + threadIdx.z);
        if (any(greater_equal(index, input.size))) return;
        store(output, index, load(input, index));
    }
    __global__ void accumulate_pressure(Field<Format::half1> input, Field<Format::half1> output) {
        int3 position = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 8 + threadIdx.z);
        if (any(greater_equal(position, input.size))) return;
        store(output, position, make_float4(load(output, position).x + load(input, position).x, 0, 0, 0));
    }

    // ============================================================================
    // Pressure Hierarchy Lifecycle
    // Each level owns two pressure buffers, its RHS, and a byte obstacle field.
    // Round the extent up when halving it for the next level.
    // ============================================================================
    Pressure::Pressure(int3 size, int level_count, ::cuda::stream_ref execution_stream)
        : levels(level_count),
          stream(execution_stream),
          storage(4 * level_count) {
        for (int level = 0; level < level_count; ++level) {
            levels[level] = {create_field<Format::half1>(storage[4 * level], size, true), create_field<Format::half1>(storage[4 * level + 1], size, true), create_field<Format::half1>(storage[4 * level + 2], size, true), create_field<Format::byte_uint>(storage[4 * level + 3], size)};
            size          = (size + 1) / 2;
        }
    }
    Pressure::~Pressure() noexcept {
        for (auto graph : graphs)
            if (graph) cudaGraphExecDestroy(graph);
    }
    void Pressure::reset() {
        solution_parity = false;
        for (auto& level : levels) {
            for (auto field : {level.solution, level.temporary, level.rhs}) clear_field(field, make_float4(0, 0, 0, 0), stream);
            clear_field(level.obstacles, make_float4(255, 255, 255, 255), stream);
        }
    }
    void Pressure::project(Grid& grid, unsigned int boundary_mask, const PressureConfig& config) {
        // ============================================================================
        // Select or Capture the Projection Graph
        // Configuration and boundary changes invalidate the captured graphs.
        // Reuse captured launches by velocity buffer identity and initial pressure parity.
        // ============================================================================
        if (captured_boundary_mask != boundary_mask || captured_config != config) {
            for (auto& graph : graphs) {
                if (graph) cudaGraphExecDestroy(graph);
                graph = nullptr;
            }
            captured_boundary_mask = boundary_mask;
            captured_config        = config;
        }
        if (!first_velocity) first_velocity = grid.next.velocity.surface;
        if (config.projection_iterations > 1 && !accumulated_storage.array) accumulated = create_field<Format::half1>(accumulated_storage, grid.size, true);
        else if (config.projection_iterations <= 1 && accumulated_storage.array) {
            accumulated         = {};
            accumulated_storage = {};
        }

        // ============================================================================
        // Track Pressure Buffer Parity
        // Advance the logical parity by the number of pressure swaps per projection.
        // For multiple projections, parity controls which pressure contributions are accumulated for reuse.
        // ============================================================================
        int last_level      = static_cast<int>(levels.size()) - 1;
        int cycles          = config.prevent_velocity_leakage ? 0 : config.multigrid_cycles;
        int swaps           = (last_level == 0 ? config.solve_iterations * cycles : 2 * cycles) + (config.prevent_velocity_leakage ? 3 : 1) * config.sor_iterations + config.correction_iterations;
        bool first_parity   = solution_parity != (swaps % 2 != 0);
        bool initial_parity = solution_parity;
        solution_parity     = solution_parity != ((swaps * config.projection_iterations) % 2 != 0);
        bool accumulate     = config.projection_iterations > 1 && !solution_parity;
        auto& executable    = graphs[2 * (grid.next.velocity.surface != first_velocity) + (config.projection_iterations > 1 && initial_parity)];
        if (executable) {
            cudaGraphLaunch(executable, stream.get());
            return;
        }
        cudaStreamBeginCapture(stream.get(), cudaStreamCaptureModeThreadLocal);
        int3 size = grid.size;
        dim3 blocks((size.x + 15) / 16, (size.y + 15) / 16, (size.z + 15) / 16);
        uint3 upper   = to_uint3(size / 16);
        auto velocity = grid.next.velocity;
        if (config.hourglass_filter_strength != 0.f) {
            ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), hourglass_filter, velocity, grid.state.velocity, config.hourglass_filter_strength);
            velocity = grid.state.velocity;
        }
        auto extra_divergence = grid.extra_divergence;
        auto collision_groups = grid.collision_groups;
        auto collision_tiles  = grid.collision_tiles;

        // ============================================================================
        // Identify Coarse Boundary Tiles
        // Convert the closed faces into lower and upper tile bounds for the collision-aware stencil.
        // ============================================================================
        auto bounds           = [&](int3 extent) {
            uint3 lower = make_uint3((boundary_mask >> 2) & 1u, (boundary_mask >> 4) & 1u, boundary_mask & 1u);
            uint3 upper = to_uint3(extent / 16) - lower - make_uint3((boundary_mask >> 3) & 1u, (boundary_mask >> 5) & 1u, (boundary_mask >> 1) & 1u);
            return std::pair{lower, upper};
        };
        auto relax = [&]<bool top_level>(Field<Format::half1> input, Field<Format::half1> rhs, Field<Format::byte_uint> obstacles, Field<Format::half1> output, int3 extent, float omega) {
            auto launch         = ::cuda::make_config(::cuda::grid_dims(dim3((extent.x + 15) / 16, (extent.y + 15) / 16, (extent.z + 15) / 16)), ::cuda::block_dims<8, 8, 8>());
            auto [lower, upper] = bounds(extent);
            ::cuda::launch(stream, launch, corner_sor<top_level>, CornerSorParameters<top_level>{input, rhs, obstacles, collision_tiles, output, extent, omega, lower, upper});
        };
        for (int projection = 0; projection < config.projection_iterations; ++projection) {
            // ============================================================================
            // Build the Divergence RHS and Solve for Pressure
            // Seed pressure from the new RHS when reuse is disabled or on later projections.
            // One-level grids use relaxation directly. A hierarchy uses multigrid cycles.
            // ============================================================================
            ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), divergence<false>, DivergenceParameters{velocity, extra_divergence, levels[0].obstacles, levels[0].rhs, levels[0].solution, true, projection > 0 || !config.reuse_solution});
            if (last_level == 0) {
                for (int cycle = 0; cycle < cycles; ++cycle) {
                    auto input  = levels[0].solution;
                    auto output = levels[0].temporary;
                    for (int iteration = 0; iteration < config.solve_iterations; ++iteration) {
                        relax.template operator()<true>(input, levels[0].rhs, levels[0].obstacles, output, size, config.solve_weight);
                        std::swap(input, output);
                    }
                    if (input.surface != levels[0].solution.surface) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_pressure, input, levels[0].solution);
                }
            } else {
                for (int cycle = 0; cycle < cycles; ++cycle) {
                    // ============================================================================
                    // Smooth and Restrict Residuals
                    // Keep the smoothed pressure while computing b - A(x) into the alternate buffer.
                    // Restrict that residual to initialize the next level's error solve.
                    // ============================================================================
                    relax.template operator()<true>(levels[0].solution, levels[0].rhs, levels[0].obstacles, levels[0].temporary, size, config.smooth_weight);
                    ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), corner_residual<true>, CornerResidualParameters<true>{levels[0].temporary, levels[0].rhs, levels[0].obstacles, collision_tiles, levels[0].solution, size, make_uint3(0, 0, 0), upper});
                    ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), restrict, RestrictParameters{levels[0].solution, levels[1].rhs, levels[1].solution});
                    for (int level = 1; level < last_level; ++level) {
                        auto& current = levels[level];
                        int3 size     = current.solution.size;
                        dim3 blocks((size.x + 15) / 16, (size.y + 15) / 16, (size.z + 15) / 16);
                        auto [lower, upper] = bounds(size);
                        relax.template operator()<false>(current.solution, current.rhs, current.obstacles, current.temporary, size, config.smooth_weight);
                        relax.template operator()<false>(current.temporary, current.rhs, current.obstacles, current.solution, size, config.smooth_weight);
                        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), corner_residual<false>, CornerResidualParameters<false>{current.solution, current.rhs, current.obstacles, collision_tiles, current.temporary, size, lower, upper});
                        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), restrict, RestrictParameters{current.temporary, levels[level + 1].rhs, levels[level + 1].solution});
                    }

                    // ============================================================================
                    // Solve on the Coarsest Level
                    // Ping-pong the coarse solution for the configured relaxation count and normalize the final buffer identity.
                    // ============================================================================
                    int3 coarse_size = levels.back().solution.size;
                    dim3 coarse_blocks((coarse_size.x + 15) / 16, (coarse_size.y + 15) / 16, (coarse_size.z + 15) / 16);
                    auto coarse_input  = levels[last_level].solution;
                    auto coarse_output = levels[last_level].temporary;
                    for (int iteration = 0; iteration < config.solve_iterations; ++iteration) {
                        relax.template operator()<false>(coarse_input, levels[last_level].rhs, levels[last_level].obstacles, coarse_output, coarse_size, config.solve_weight);
                        std::swap(coarse_input, coarse_output);
                    }
                    if (coarse_input.surface != levels[last_level].solution.surface) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((coarse_size.x + 7) / 8, (coarse_size.y + 7) / 8, (coarse_size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_pressure, coarse_input, levels[last_level].solution);

                    // ============================================================================
                    // Prolongate Corrections and Post-Smooth
                    // Walk back toward the fine grid. At each level add the interpolated error before relaxing again.
                    // ============================================================================
                    for (int level = last_level - 1; level > 0; --level) {
                        auto& current = levels[level];
                        int3 size     = current.solution.size;
                        dim3 blocks((size.x + 15) / 16, (size.y + 15) / 16, (size.z + 15) / 16);
                        uint3 upper = to_uint3(size / 16);
                        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), prolongate, ProlongateParameters{levels[level + 1].solution, current.solution, current.solution, levels[level + 1].solution.size, boundary_mask});
                        relax.template operator()<false>(current.solution, current.rhs, current.obstacles, current.temporary, size, config.smooth_weight);
                        relax.template operator()<false>(current.temporary, current.rhs, current.obstacles, current.solution, size, config.smooth_weight);
                    }
                    ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), prolongate, ProlongateParameters{levels[1].solution, levels[0].temporary, levels[0].temporary, levels[1].solution.size, boundary_mask});
                    relax.template operator()<true>(levels[0].temporary, levels[0].rhs, levels[0].obstacles, levels[0].solution, size, config.smooth_weight);
                }
            }

            // ============================================================================
            // Fine-Level SOR and Vertex Correction
            // Finish with the configured corner and wider vertex updates, alternating buffers after each pass.
            // ============================================================================
            auto input  = levels[0].solution;
            auto output = levels[0].temporary;
            for (int iteration = 0; iteration < (config.prevent_velocity_leakage ? 3 : 1) * config.sor_iterations; ++iteration) {
                relax.template operator()<true>(input, levels[0].rhs, levels[0].obstacles, output, size, config.sor_weight);
                std::swap(input, output);
            }
            for (int iteration = 0; iteration < config.correction_iterations; ++iteration) {
                ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), vertex_correction<true>, VertexCorrectionParameters<true>{input, levels[0].rhs, levels[0].obstacles, collision_tiles, output, to_uint3(size), make_uint3(0, 0, 0), upper});
                std::swap(input, output);
            }

            // ============================================================================
            // Update Velocity and Accumulate Pressure
            // Subtract the pressure gradient from velocity. The next projection uses this corrected field.
            // When enabled by parity, retain pressure contributions across projections.
            // ============================================================================
            if (accumulate && projection == 0) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_pressure, first_parity ? output : input, accumulated);
            if (input.surface != levels[0].solution.surface) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_pressure, input, levels[0].solution);
            ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), gradient, GradientParameters{velocity, levels[0].solution, levels[0].obstacles, collision_groups, grid.next.velocity, size});
            velocity = grid.next.velocity;
            if (accumulate && projection > 0) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), accumulate_pressure, levels[0].solution, accumulated);
        }

        // ============================================================================
        // Finalize Pressure and Launch the Graph
        // Publish accumulated pressure for the next step, then instantiate and launch the captured projection.
        // ============================================================================
        if (accumulate) ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_pressure, accumulated, levels[0].solution);
        cudaGraph_t captured{};
        cudaStreamEndCapture(stream.get(), &captured);
        cudaGraphInstantiate(&executable, captured, 0);
        cudaGraphDestroy(captured);
        cudaGraphLaunch(executable, stream.get());
    }
    void Pressure::measure_residual(const Grid& grid, float2* destination, ::cuda::device_memory_pool& pool) {
        int3 size = grid.size;
        dim3 blocks((size.x + 15) / 16, (size.y + 15) / 16, (size.z + 15) / 16);
        auto block_count = static_cast<std::size_t>(blocks.x) * blocks.y * blocks.z;
        auto vertex_count = static_cast<float>(static_cast<std::size_t>(size.x - 1) * (size.y - 1) * (size.z - 1));
        if (!residual_storage) residual_storage.emplace(::cuda::make_buffer<float2>(stream, pool.as_ref(), block_count + 1, ::cuda::no_init));
        auto* partials = residual_storage->data();
        DivergenceParameters params{.velocity_input = grid.state.velocity, .extra_divergence_input = grid.extra_divergence, .residual_partials = partials};
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(blocks), ::cuda::block_dims<8, 8, 8>()), divergence<true>, params);
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(1), ::cuda::block_dims<256>()), finalize_residual, partials, block_count, vertex_count);
        if (auto error = cudaMemcpyAsync(destination, partials + block_count, sizeof(float2), cudaMemcpyDeviceToHost, stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
}
