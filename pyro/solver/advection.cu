/*
 * Last Review: 2026-11-08
 * Last Update: 2026-11-08
 */

#include "advection.cuh"
#include "grid_device.cuh"
#include <cmath>
#include <cuda/launch>
namespace pyro {
    struct AdvectParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half4> voxel_input{};
        Field<Format::half4> velocity_output{};
        Field<Format::half4> voxel_output{};
        int3 num_velocity_voxels{};
        int3 num_voxel_voxels{};
        float dt{};
        float3 dt_scaled{};
        float3 advection_offset_scaled{};
        float3 uvw_scale{};
        float upscale_scale{1.f};
        float inverse_upscale_scale{1.f};
        AdvectionConfig config;
    };

    // ============================================================================
    // Componentwise FMA
    // result = a * b + c, with one round-to-nearest-even step per component.
    // ============================================================================
    __device__ __forceinline__ float3 multiply_add(float3 a, float3 b, float3 c) { return make_float3(__fmaf_rn(a.x, b.x, c.x), __fmaf_rn(a.y, b.y, c.y), __fmaf_rn(a.z, b.z, c.z)); }

    __device__ __forceinline__ void cubic_weights(float3 t, float3& wm, float3& w0, float3& w1, float3& w2) {
        // ============================================================================
        // Weight at Offset -1
        // t holds fractional coordinates. All formulas are componentwise.
        // I = {-1, 0, 1, 2}
        // w_i(t) = prod[(t - j) / (i - j)] over j in I, j != i
        // w_i(i) = 1, w_i(j) = 0 for j in I, j != i
        // a = -(t - 2) / 6
        // wm = t * a * (t - 1)
        // ============================================================================
        float3 a = (-1.f / 6.f) * (t - 2.f);
        wm       = t * multiply_add(t, a, -a);

        // ============================================================================
        // Weight at Offset 0
        // b = (t - 2) / 2
        // b *= t - 1
        // w0 = b * (t + 1)
        // ============================================================================
        float3 b = .5f * (t - 2.f);
        b        = multiply_add(t, b, -b);
        w0       = multiply_add(t, b, b);

        // ============================================================================
        // Weight at Offset +1
        // c = -t * (t - 2) / 2
        // w1 = c * (t + 1)
        // ============================================================================
        float3 c = -.5f * ((t - 2.f) * t);
        w1       = multiply_add(t, c, c);

        // ============================================================================
        // Weight at Offset +2
        // d = t * (t - 1) / 6
        // w2 = d * (t + 1)
        // ============================================================================
        float3 d = t * multiply_add(t, to_float3(1.f / 6.f), to_float3(-1.f / 6.f));
        w2       = multiply_add(t, d, d);
    }
    template <typename T>
    __device__ __forceinline__ T cubic_blend(float wm, float w0, float w1, float w2, T qm, T q0, T q1, T q2) {
        // ============================================================================
        // Cubic Weighted Sum
        // Offsets = (-1,  0,  1,  2)
        // Samples = (qm, q0, q1, q2)
        // Weights = (wm, w0, w1, w2)
        // result = wm * qm + w0 * q0 + w1 * q1 + w2 * q2
        // Start with w0 * q0, then accumulate the wm, w1, and w2 terms using FMA.
        // ============================================================================
        T result;
        result.x = __fmaf_rn(w2, q2.x, __fmaf_rn(w1, q1.x, __fmaf_rn(wm, qm.x, __fmul_rn(w0, q0.x))));
        result.y = __fmaf_rn(w2, q2.y, __fmaf_rn(w1, q1.y, __fmaf_rn(wm, qm.y, __fmul_rn(w0, q0.y))));
        if constexpr (requires { result.z; }) result.z = __fmaf_rn(w2, q2.z, __fmaf_rn(w1, q1.z, __fmaf_rn(wm, qm.z, __fmul_rn(w0, q0.z))));
        if constexpr (requires { result.w; }) result.w = __fmaf_rn(w2, q2.w, __fmaf_rn(w1, q1.w, __fmaf_rn(wm, qm.w, __fmul_rn(w0, q0.w))));
        return result;
    }

    __device__ __forceinline__ float3 advect_resample_velocity_cubic_texture(const AdvectParameters& params, float3 uvw) {
        // ============================================================================
        // Sampling Coordinates and Weights
        // Subtract half a voxel from p to put voxel centers at integer coordinates.
        // p - 0.5 = start + t, with start integer and 0 <= t < 1 per axis.
        // ============================================================================
        float3 p   = (uvw * params.num_velocity_voxels);
        int3 start = to_int3(floor(p - 0.5f));
        float3 t   = (fract(p - 0.5f));
        float3 wm, w0, w1, w2;
        cubic_weights(t, wm, w0, w1, w2);

        // ============================================================================
        // Cubic Samples and X Blend
        // i, j, and k are x, y, and z offsets in {-1, 0, 1, 2}. The suffix m means -1.
        // qijk = xyz(load_clamped(velocity_input, start + (i, j, k)))
        // qjk  = sum_i w_i(t.x) * qijk
        // Each z slice loads 16 samples and blends four rows along x.
        // ============================================================================
        float3 qmmm = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, -1, -1))));
        float3 q0mm = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, -1, -1))));
        float3 q1mm = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, -1, -1))));
        float3 q2mm = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, -1, -1))));
        float3 qm0m = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +0, -1))));
        float3 q00m = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +0, -1))));
        float3 q10m = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +0, -1))));
        float3 q20m = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +0, -1))));
        float3 qm1m = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +1, -1))));
        float3 q01m = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +1, -1))));
        float3 q11m = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +1, -1))));
        float3 q21m = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +1, -1))));
        float3 qm2m = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +2, -1))));
        float3 q02m = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +2, -1))));
        float3 q12m = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +2, -1))));
        float3 q22m = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +2, -1))));
        float3 qmm  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmmm, q0mm, q1mm, q2mm));
        float3 q0m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm0m, q00m, q10m, q20m));
        float3 q1m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm1m, q01m, q11m, q21m));
        float3 q2m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm2m, q02m, q12m, q22m));

        float3 qmm0 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, -1, +0))));
        float3 q0m0 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, -1, +0))));
        float3 q1m0 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, -1, +0))));
        float3 q2m0 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, -1, +0))));
        float3 qm00 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +0, +0))));
        float3 q000 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +0, +0))));
        float3 q100 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +0, +0))));
        float3 q200 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +0, +0))));
        float3 qm10 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +1, +0))));
        float3 q010 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +1, +0))));
        float3 q110 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +1, +0))));
        float3 q210 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +1, +0))));
        float3 qm20 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +2, +0))));
        float3 q020 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +2, +0))));
        float3 q120 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +2, +0))));
        float3 q220 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +2, +0))));
        float3 qm0  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm0, q0m0, q1m0, q2m0));
        float3 q00  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm00, q000, q100, q200));
        float3 q10  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm10, q010, q110, q210));
        float3 q20  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm20, q020, q120, q220));

        float3 qmm1 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, -1, +1))));
        float3 q0m1 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, -1, +1))));
        float3 q1m1 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, -1, +1))));
        float3 q2m1 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, -1, +1))));
        float3 qm01 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +0, +1))));
        float3 q001 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +0, +1))));
        float3 q101 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +0, +1))));
        float3 q201 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +0, +1))));
        float3 qm11 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +1, +1))));
        float3 q011 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +1, +1))));
        float3 q111 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +1, +1))));
        float3 q211 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +1, +1))));
        float3 qm21 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +2, +1))));
        float3 q021 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +2, +1))));
        float3 q121 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +2, +1))));
        float3 q221 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +2, +1))));
        float3 qm1  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm1, q0m1, q1m1, q2m1));
        float3 q01  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm01, q001, q101, q201));
        float3 q11  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm11, q011, q111, q211));
        float3 q21  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm21, q021, q121, q221));

        float3 qmm2 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, -1, +2))));
        float3 q0m2 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, -1, +2))));
        float3 q1m2 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, -1, +2))));
        float3 q2m2 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, -1, +2))));
        float3 qm02 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +0, +2))));
        float3 q002 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +0, +2))));
        float3 q102 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +0, +2))));
        float3 q202 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +0, +2))));
        float3 qm12 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +1, +2))));
        float3 q012 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +1, +2))));
        float3 q112 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +1, +2))));
        float3 q212 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +1, +2))));
        float3 qm22 = (xyz(load_clamped(params.velocity_input, start + make_int3(-1, +2, +2))));
        float3 q022 = (xyz(load_clamped(params.velocity_input, start + make_int3(+0, +2, +2))));
        float3 q122 = (xyz(load_clamped(params.velocity_input, start + make_int3(+1, +2, +2))));
        float3 q222 = (xyz(load_clamped(params.velocity_input, start + make_int3(+2, +2, +2))));
        float3 qm2  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm2, q0m2, q1m2, q2m2));
        float3 q02  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm02, q002, q102, q202));
        float3 q12  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm12, q012, q112, q212));
        float3 q22  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm22, q022, q122, q222));

        // ============================================================================
        // Blend Along Y and Z
        // qk = sum_j w_j(t.y) * qjk
        // q  = sum_k w_k(t.z) * qk
        // ============================================================================
        float3 qm   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qmm, q0m, q1m, q2m));
        float3 q0   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm0, q00, q10, q20));
        float3 q1   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm1, q01, q11, q21));
        float3 q2   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm2, q02, q12, q22));
        float3 q    = (cubic_blend(wm.z, w0.z, w1.z, w2.z, qm, q0, q1, q2));

        // ============================================================================
        // Limit Velocity Overshoot
        // min_q and max_q are componentwise extrema of qijk at offsets in {0, 1}^3.
        // ============================================================================
        if (params.config.limit_velocity) {
            float3 max_q = (max(max(max(q000, q100), max(q010, q110)), max(max(q001, q101), max(q011, q111))));
            float3 min_q = (min(min(min(q000, q100), min(q010, q110)), min(min(q001, q101), min(q011, q111))));
            return clamp(q, min_q, max_q);
        } else {
            return q;
        }
    }
    __device__ __forceinline__ float4 advect_resample_voxel_cubic_texture(const AdvectParameters& params, float3 uvw) {
        // ============================================================================
        // Sampling Coordinates and Weights
        // Subtract half a voxel from p to put voxel centers at integer coordinates.
        // p - 0.5 = start + t, with start integer and 0 <= t < 1 per axis.
        // ============================================================================
        float3 p   = (uvw * params.num_voxel_voxels);
        int3 start = to_int3(floor(p - 0.5f));
        float3 t   = (fract(p - 0.5f));
        float3 wm, w0, w1, w2;
        cubic_weights(t, wm, w0, w1, w2);

        // ============================================================================
        // Cubic Samples and X Blend
        // i, j, and k are x, y, and z offsets in {-1, 0, 1, 2}. The suffix m means -1.
        // qijk = load(voxel_input, start + (i, j, k)), with zero outside the scalar grid.
        // qjk  = sum_i w_i(t.x) * qijk
        // ============================================================================
        float4 qmmm = (load(params.voxel_input, start + make_int3(-1, -1, -1)));
        float4 q0mm = (load(params.voxel_input, start + make_int3(+0, -1, -1)));
        float4 q1mm = (load(params.voxel_input, start + make_int3(+1, -1, -1)));
        float4 q2mm = (load(params.voxel_input, start + make_int3(+2, -1, -1)));
        float4 qm0m = (load(params.voxel_input, start + make_int3(-1, +0, -1)));
        float4 q00m = (load(params.voxel_input, start + make_int3(+0, +0, -1)));
        float4 q10m = (load(params.voxel_input, start + make_int3(+1, +0, -1)));
        float4 q20m = (load(params.voxel_input, start + make_int3(+2, +0, -1)));
        float4 qm1m = (load(params.voxel_input, start + make_int3(-1, +1, -1)));
        float4 q01m = (load(params.voxel_input, start + make_int3(+0, +1, -1)));
        float4 q11m = (load(params.voxel_input, start + make_int3(+1, +1, -1)));
        float4 q21m = (load(params.voxel_input, start + make_int3(+2, +1, -1)));
        float4 qm2m = (load(params.voxel_input, start + make_int3(-1, +2, -1)));
        float4 q02m = (load(params.voxel_input, start + make_int3(+0, +2, -1)));
        float4 q12m = (load(params.voxel_input, start + make_int3(+1, +2, -1)));
        float4 q22m = (load(params.voxel_input, start + make_int3(+2, +2, -1)));
        float4 qmm  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmmm, q0mm, q1mm, q2mm));
        float4 q0m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm0m, q00m, q10m, q20m));
        float4 q1m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm1m, q01m, q11m, q21m));
        float4 q2m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm2m, q02m, q12m, q22m));

        float4 qmm0 = (load(params.voxel_input, start + make_int3(-1, -1, +0)));
        float4 q0m0 = (load(params.voxel_input, start + make_int3(+0, -1, +0)));
        float4 q1m0 = (load(params.voxel_input, start + make_int3(+1, -1, +0)));
        float4 q2m0 = (load(params.voxel_input, start + make_int3(+2, -1, +0)));
        float4 qm00 = (load(params.voxel_input, start + make_int3(-1, +0, +0)));
        float4 q000 = (load(params.voxel_input, start + make_int3(+0, +0, +0)));
        float4 q100 = (load(params.voxel_input, start + make_int3(+1, +0, +0)));
        float4 q200 = (load(params.voxel_input, start + make_int3(+2, +0, +0)));
        float4 qm10 = (load(params.voxel_input, start + make_int3(-1, +1, +0)));
        float4 q010 = (load(params.voxel_input, start + make_int3(+0, +1, +0)));
        float4 q110 = (load(params.voxel_input, start + make_int3(+1, +1, +0)));
        float4 q210 = (load(params.voxel_input, start + make_int3(+2, +1, +0)));
        float4 qm20 = (load(params.voxel_input, start + make_int3(-1, +2, +0)));
        float4 q020 = (load(params.voxel_input, start + make_int3(+0, +2, +0)));
        float4 q120 = (load(params.voxel_input, start + make_int3(+1, +2, +0)));
        float4 q220 = (load(params.voxel_input, start + make_int3(+2, +2, +0)));
        float4 qm0  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm0, q0m0, q1m0, q2m0));
        float4 q00  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm00, q000, q100, q200));
        float4 q10  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm10, q010, q110, q210));
        float4 q20  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm20, q020, q120, q220));

        float4 qmm1 = (load(params.voxel_input, start + make_int3(-1, -1, +1)));
        float4 q0m1 = (load(params.voxel_input, start + make_int3(+0, -1, +1)));
        float4 q1m1 = (load(params.voxel_input, start + make_int3(+1, -1, +1)));
        float4 q2m1 = (load(params.voxel_input, start + make_int3(+2, -1, +1)));
        float4 qm01 = (load(params.voxel_input, start + make_int3(-1, +0, +1)));
        float4 q001 = (load(params.voxel_input, start + make_int3(+0, +0, +1)));
        float4 q101 = (load(params.voxel_input, start + make_int3(+1, +0, +1)));
        float4 q201 = (load(params.voxel_input, start + make_int3(+2, +0, +1)));
        float4 qm11 = (load(params.voxel_input, start + make_int3(-1, +1, +1)));
        float4 q011 = (load(params.voxel_input, start + make_int3(+0, +1, +1)));
        float4 q111 = (load(params.voxel_input, start + make_int3(+1, +1, +1)));
        float4 q211 = (load(params.voxel_input, start + make_int3(+2, +1, +1)));
        float4 qm21 = (load(params.voxel_input, start + make_int3(-1, +2, +1)));
        float4 q021 = (load(params.voxel_input, start + make_int3(+0, +2, +1)));
        float4 q121 = (load(params.voxel_input, start + make_int3(+1, +2, +1)));
        float4 q221 = (load(params.voxel_input, start + make_int3(+2, +2, +1)));
        float4 qm1  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm1, q0m1, q1m1, q2m1));
        float4 q01  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm01, q001, q101, q201));
        float4 q11  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm11, q011, q111, q211));
        float4 q21  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm21, q021, q121, q221));

        float4 qmm2 = (load(params.voxel_input, start + make_int3(-1, -1, +2)));
        float4 q0m2 = (load(params.voxel_input, start + make_int3(+0, -1, +2)));
        float4 q1m2 = (load(params.voxel_input, start + make_int3(+1, -1, +2)));
        float4 q2m2 = (load(params.voxel_input, start + make_int3(+2, -1, +2)));
        float4 qm02 = (load(params.voxel_input, start + make_int3(-1, +0, +2)));
        float4 q002 = (load(params.voxel_input, start + make_int3(+0, +0, +2)));
        float4 q102 = (load(params.voxel_input, start + make_int3(+1, +0, +2)));
        float4 q202 = (load(params.voxel_input, start + make_int3(+2, +0, +2)));
        float4 qm12 = (load(params.voxel_input, start + make_int3(-1, +1, +2)));
        float4 q012 = (load(params.voxel_input, start + make_int3(+0, +1, +2)));
        float4 q112 = (load(params.voxel_input, start + make_int3(+1, +1, +2)));
        float4 q212 = (load(params.voxel_input, start + make_int3(+2, +1, +2)));
        float4 qm22 = (load(params.voxel_input, start + make_int3(-1, +2, +2)));
        float4 q022 = (load(params.voxel_input, start + make_int3(+0, +2, +2)));
        float4 q122 = (load(params.voxel_input, start + make_int3(+1, +2, +2)));
        float4 q222 = (load(params.voxel_input, start + make_int3(+2, +2, +2)));
        float4 qm2  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm2, q0m2, q1m2, q2m2));
        float4 q02  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm02, q002, q102, q202));
        float4 q12  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm12, q012, q112, q212));
        float4 q22  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm22, q022, q122, q222));

        // ============================================================================
        // Blend Along Y and Z
        // qk = sum_j w_j(t.y) * qjk
        // q  = sum_k w_k(t.z) * qk
        // ============================================================================
        float4 qm   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qmm, q0m, q1m, q2m));
        float4 q0   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm0, q00, q10, q20));
        float4 q1   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm1, q01, q11, q21));
        float4 q2   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm2, q02, q12, q22));
        float4 q    = (cubic_blend(wm.z, w0.z, w1.z, w2.z, qm, q0, q1, q2));

        // ============================================================================
        // Limit Scalar Overshoot
        // The lower bound is zero per channel.
        // max_q = componentwise max of qijk at offsets in {0, 1}^3 when limit_voxels is set.
        // ============================================================================
        if (params.config.limit_voxels) {
            float4 max_q = (max(max(max(q000, q100), max(q010, q110)), max(max(q001, q101), max(q011, q111))));
            return clamp(q, to_float4(0.0f), max_q);
        } else {
            return max(q, to_float4(0.0f));
        }
    }

    // ============================================================================
    // Trilinear Scalar Sampling
    // uvw is normalized. The linear texture interpolates each of the four channels.
    // ============================================================================
    __device__ __forceinline__ float4 advect_resample_voxel_linear_texture(const AdvectParameters& params, float3 uvw) { return sample_linear(params.voxel_input, uvw); }

    __device__ __forceinline__ float2 advect_unpack_b(unsigned int shared_inputs2[(8 * 512 - 4)], int idx) {
        // ============================================================================
        // Unpack the Second Sample Pair
        // shared_inputs2[idx] stores two FP16 values in its low and high 16-bit halves.
        // The combustion tile stores (smoke, flames) in this pair.
        // ============================================================================
        float2 b = (unpack_half(shared_inputs2[idx]));
        return b;
    }
    __device__ __forceinline__ float3 advect_unpack_ab3(unsigned int shared_inputs1[(8 * 512 - 4)], unsigned int shared_inputs2[(8 * 512 - 4)], int idx) {
        // ============================================================================
        // Unpack Velocity Components
        // a = (vx, vy), b = (vz, 0)
        // result = (a.x, a.y, b.x)
        // ============================================================================
        float2 a = (unpack_half(shared_inputs1[idx]));
        float2 b = (unpack_half(shared_inputs2[idx]));
        return to_float3(a, b.x);
    }
    __device__ __forceinline__ float4 advect_unpack_ab(unsigned int shared_inputs1[(8 * 512 - 4)], unsigned int shared_inputs2[(8 * 512 - 4)], int idx) {
        // ============================================================================
        // Unpack Scalar Components
        // a = (y, z), b = (x, w) in original field channels
        // result = (y, z, x, w)
        // ============================================================================
        float2 a = (unpack_half(shared_inputs1[idx]));
        float2 b = (unpack_half(shared_inputs2[idx]));
        return to_float4(a, b);
    }
    __device__ __forceinline__ float2 advect_resample_smoke_flames_cubic_shared(const AdvectParameters& params, unsigned int shared_inputs2[(8 * 512 - 4)], int idx, float3 t, int3 s) {
        // ============================================================================
        // Smoke and Flame Stencil
        // idx is the base sample index, s is the tile size, and t is fractional.
        // i, j, and k are x, y, and z offsets in {-1, 0, 1, 2}. The suffix m means -1.
        // qijk uses tile index idx + i + j * s.x + k * s.x * s.y.
        // Unpack the (smoke, flames) pair from shared_inputs2.
        // qjk = sum_i w_i(t.x) * qijk
        // ============================================================================
        float3 wm, w0, w1, w2;
        cubic_weights(t, wm, w0, w1, w2);
        float2 qmmm = (advect_unpack_b(shared_inputs2, idx - 1 - 1 * s.x - 1 * s.x * s.y));
        float2 q0mm = (advect_unpack_b(shared_inputs2, idx + 0 - 1 * s.x - 1 * s.x * s.y));
        float2 q1mm = (advect_unpack_b(shared_inputs2, idx + 1 - 1 * s.x - 1 * s.x * s.y));
        float2 q2mm = (advect_unpack_b(shared_inputs2, idx + 2 - 1 * s.x - 1 * s.x * s.y));
        float2 qm0m = (advect_unpack_b(shared_inputs2, idx - 1 + 0 * s.x - 1 * s.x * s.y));
        float2 q00m = (advect_unpack_b(shared_inputs2, idx + 0 + 0 * s.x - 1 * s.x * s.y));
        float2 q10m = (advect_unpack_b(shared_inputs2, idx + 1 + 0 * s.x - 1 * s.x * s.y));
        float2 q20m = (advect_unpack_b(shared_inputs2, idx + 2 + 0 * s.x - 1 * s.x * s.y));
        float2 qm1m = (advect_unpack_b(shared_inputs2, idx - 1 + 1 * s.x - 1 * s.x * s.y));
        float2 q01m = (advect_unpack_b(shared_inputs2, idx + 0 + 1 * s.x - 1 * s.x * s.y));
        float2 q11m = (advect_unpack_b(shared_inputs2, idx + 1 + 1 * s.x - 1 * s.x * s.y));
        float2 q21m = (advect_unpack_b(shared_inputs2, idx + 2 + 1 * s.x - 1 * s.x * s.y));
        float2 qm2m = (advect_unpack_b(shared_inputs2, idx - 1 + 2 * s.x - 1 * s.x * s.y));
        float2 q02m = (advect_unpack_b(shared_inputs2, idx + 0 + 2 * s.x - 1 * s.x * s.y));
        float2 q12m = (advect_unpack_b(shared_inputs2, idx + 1 + 2 * s.x - 1 * s.x * s.y));
        float2 q22m = (advect_unpack_b(shared_inputs2, idx + 2 + 2 * s.x - 1 * s.x * s.y));
        float2 qmm  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmmm, q0mm, q1mm, q2mm));
        float2 q0m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm0m, q00m, q10m, q20m));
        float2 q1m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm1m, q01m, q11m, q21m));
        float2 q2m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm2m, q02m, q12m, q22m));

        float2 qmm0 = (advect_unpack_b(shared_inputs2, idx - 1 - 1 * s.x + 0 * s.x * s.y));
        float2 q0m0 = (advect_unpack_b(shared_inputs2, idx + 0 - 1 * s.x + 0 * s.x * s.y));
        float2 q1m0 = (advect_unpack_b(shared_inputs2, idx + 1 - 1 * s.x + 0 * s.x * s.y));
        float2 q2m0 = (advect_unpack_b(shared_inputs2, idx + 2 - 1 * s.x + 0 * s.x * s.y));
        float2 qm00 = (advect_unpack_b(shared_inputs2, idx - 1 + 0 * s.x + 0 * s.x * s.y));
        float2 q000 = (advect_unpack_b(shared_inputs2, idx + 0 + 0 * s.x + 0 * s.x * s.y));
        float2 q100 = (advect_unpack_b(shared_inputs2, idx + 1 + 0 * s.x + 0 * s.x * s.y));
        float2 q200 = (advect_unpack_b(shared_inputs2, idx + 2 + 0 * s.x + 0 * s.x * s.y));
        float2 qm10 = (advect_unpack_b(shared_inputs2, idx - 1 + 1 * s.x + 0 * s.x * s.y));
        float2 q010 = (advect_unpack_b(shared_inputs2, idx + 0 + 1 * s.x + 0 * s.x * s.y));
        float2 q110 = (advect_unpack_b(shared_inputs2, idx + 1 + 1 * s.x + 0 * s.x * s.y));
        float2 q210 = (advect_unpack_b(shared_inputs2, idx + 2 + 1 * s.x + 0 * s.x * s.y));
        float2 qm20 = (advect_unpack_b(shared_inputs2, idx - 1 + 2 * s.x + 0 * s.x * s.y));
        float2 q020 = (advect_unpack_b(shared_inputs2, idx + 0 + 2 * s.x + 0 * s.x * s.y));
        float2 q120 = (advect_unpack_b(shared_inputs2, idx + 1 + 2 * s.x + 0 * s.x * s.y));
        float2 q220 = (advect_unpack_b(shared_inputs2, idx + 2 + 2 * s.x + 0 * s.x * s.y));
        float2 qm0  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm0, q0m0, q1m0, q2m0));
        float2 q00  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm00, q000, q100, q200));
        float2 q10  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm10, q010, q110, q210));
        float2 q20  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm20, q020, q120, q220));

        float2 qmm1 = (advect_unpack_b(shared_inputs2, idx - 1 - 1 * s.x + 1 * s.x * s.y));
        float2 q0m1 = (advect_unpack_b(shared_inputs2, idx + 0 - 1 * s.x + 1 * s.x * s.y));
        float2 q1m1 = (advect_unpack_b(shared_inputs2, idx + 1 - 1 * s.x + 1 * s.x * s.y));
        float2 q2m1 = (advect_unpack_b(shared_inputs2, idx + 2 - 1 * s.x + 1 * s.x * s.y));
        float2 qm01 = (advect_unpack_b(shared_inputs2, idx - 1 + 0 * s.x + 1 * s.x * s.y));
        float2 q001 = (advect_unpack_b(shared_inputs2, idx + 0 + 0 * s.x + 1 * s.x * s.y));
        float2 q101 = (advect_unpack_b(shared_inputs2, idx + 1 + 0 * s.x + 1 * s.x * s.y));
        float2 q201 = (advect_unpack_b(shared_inputs2, idx + 2 + 0 * s.x + 1 * s.x * s.y));
        float2 qm11 = (advect_unpack_b(shared_inputs2, idx - 1 + 1 * s.x + 1 * s.x * s.y));
        float2 q011 = (advect_unpack_b(shared_inputs2, idx + 0 + 1 * s.x + 1 * s.x * s.y));
        float2 q111 = (advect_unpack_b(shared_inputs2, idx + 1 + 1 * s.x + 1 * s.x * s.y));
        float2 q211 = (advect_unpack_b(shared_inputs2, idx + 2 + 1 * s.x + 1 * s.x * s.y));
        float2 qm21 = (advect_unpack_b(shared_inputs2, idx - 1 + 2 * s.x + 1 * s.x * s.y));
        float2 q021 = (advect_unpack_b(shared_inputs2, idx + 0 + 2 * s.x + 1 * s.x * s.y));
        float2 q121 = (advect_unpack_b(shared_inputs2, idx + 1 + 2 * s.x + 1 * s.x * s.y));
        float2 q221 = (advect_unpack_b(shared_inputs2, idx + 2 + 2 * s.x + 1 * s.x * s.y));
        float2 qm1  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm1, q0m1, q1m1, q2m1));
        float2 q01  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm01, q001, q101, q201));
        float2 q11  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm11, q011, q111, q211));
        float2 q21  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm21, q021, q121, q221));

        float2 qmm2 = (advect_unpack_b(shared_inputs2, idx - 1 - 1 * s.x + 2 * s.x * s.y));
        float2 q0m2 = (advect_unpack_b(shared_inputs2, idx + 0 - 1 * s.x + 2 * s.x * s.y));
        float2 q1m2 = (advect_unpack_b(shared_inputs2, idx + 1 - 1 * s.x + 2 * s.x * s.y));
        float2 q2m2 = (advect_unpack_b(shared_inputs2, idx + 2 - 1 * s.x + 2 * s.x * s.y));
        float2 qm02 = (advect_unpack_b(shared_inputs2, idx - 1 + 0 * s.x + 2 * s.x * s.y));
        float2 q002 = (advect_unpack_b(shared_inputs2, idx + 0 + 0 * s.x + 2 * s.x * s.y));
        float2 q102 = (advect_unpack_b(shared_inputs2, idx + 1 + 0 * s.x + 2 * s.x * s.y));
        float2 q202 = (advect_unpack_b(shared_inputs2, idx + 2 + 0 * s.x + 2 * s.x * s.y));
        float2 qm12 = (advect_unpack_b(shared_inputs2, idx - 1 + 1 * s.x + 2 * s.x * s.y));
        float2 q012 = (advect_unpack_b(shared_inputs2, idx + 0 + 1 * s.x + 2 * s.x * s.y));
        float2 q112 = (advect_unpack_b(shared_inputs2, idx + 1 + 1 * s.x + 2 * s.x * s.y));
        float2 q212 = (advect_unpack_b(shared_inputs2, idx + 2 + 1 * s.x + 2 * s.x * s.y));
        float2 qm22 = (advect_unpack_b(shared_inputs2, idx - 1 + 2 * s.x + 2 * s.x * s.y));
        float2 q022 = (advect_unpack_b(shared_inputs2, idx + 0 + 2 * s.x + 2 * s.x * s.y));
        float2 q122 = (advect_unpack_b(shared_inputs2, idx + 1 + 2 * s.x + 2 * s.x * s.y));
        float2 q222 = (advect_unpack_b(shared_inputs2, idx + 2 + 2 * s.x + 2 * s.x * s.y));
        float2 qm2  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm2, q0m2, q1m2, q2m2));
        float2 q02  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm02, q002, q102, q202));
        float2 q12  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm12, q012, q112, q212));
        float2 q22  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm22, q022, q122, q222));

        // ============================================================================
        // Blend Along Y and Z
        // qk = sum_j w_j(t.y) * qjk
        // q  = sum_k w_k(t.z) * qk
        // ============================================================================
        float2 qm   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qmm, q0m, q1m, q2m));
        float2 q0   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm0, q00, q10, q20));
        float2 q1   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm1, q01, q11, q21));
        float2 q2   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm2, q02, q12, q22));
        float2 q    = (cubic_blend(wm.z, w0.z, w1.z, w2.z, qm, q0, q1, q2));

        // ============================================================================
        // Limit Scalar Overshoot
        // The lower bound is zero per channel.
        // max_q = componentwise max of qijk at offsets in {0, 1}^3 when limit_voxels is set.
        // ============================================================================
        if (params.config.limit_voxels) {
            float2 max_q = (max(max(max(q000, q100), max(q010, q110)), max(max(q001, q101), max(q011, q111))));
            return clamp(q, to_float2(0.0f), max_q);
        } else {
            return max(q, to_float2(0.0f));
        }
    }
    __device__ __forceinline__ float3 advect_resample_velocity_cubic_shared(const AdvectParameters& params, unsigned int shared_inputs1[(8 * 512 - 4)], unsigned int shared_inputs2[(8 * 512 - 4)], int idx, float3 t, int3 s) {
        // ============================================================================
        // Velocity Stencil
        // idx is the base sample index, s is the tile size, and t is fractional.
        // i, j, and k are x, y, and z offsets in {-1, 0, 1, 2}. The suffix m means -1.
        // qijk uses tile index idx + i + j * s.x + k * s.x * s.y.
        // Unpack (vx, vy, vz) from the two shared arrays.
        // qjk = sum_i w_i(t.x) * qijk
        // ============================================================================
        float3 wm, w0, w1, w2;
        cubic_weights(t, wm, w0, w1, w2);
        float3 qmmm = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x - 1 * s.x * s.y));
        float3 q0mm = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x - 1 * s.x * s.y));
        float3 q1mm = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x - 1 * s.x * s.y));
        float3 q2mm = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x - 1 * s.x * s.y));
        float3 qm0m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x - 1 * s.x * s.y));
        float3 q00m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x - 1 * s.x * s.y));
        float3 q10m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x - 1 * s.x * s.y));
        float3 q20m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x - 1 * s.x * s.y));
        float3 qm1m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x - 1 * s.x * s.y));
        float3 q01m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x - 1 * s.x * s.y));
        float3 q11m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x - 1 * s.x * s.y));
        float3 q21m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x - 1 * s.x * s.y));
        float3 qm2m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x - 1 * s.x * s.y));
        float3 q02m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x - 1 * s.x * s.y));
        float3 q12m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x - 1 * s.x * s.y));
        float3 q22m = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x - 1 * s.x * s.y));
        float3 qmm  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmmm, q0mm, q1mm, q2mm));
        float3 q0m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm0m, q00m, q10m, q20m));
        float3 q1m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm1m, q01m, q11m, q21m));
        float3 q2m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm2m, q02m, q12m, q22m));

        float3 qmm0 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x + 0 * s.x * s.y));
        float3 q0m0 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x + 0 * s.x * s.y));
        float3 q1m0 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x + 0 * s.x * s.y));
        float3 q2m0 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x + 0 * s.x * s.y));
        float3 qm00 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x + 0 * s.x * s.y));
        float3 q000 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x + 0 * s.x * s.y));
        float3 q100 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x + 0 * s.x * s.y));
        float3 q200 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x + 0 * s.x * s.y));
        float3 qm10 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x + 0 * s.x * s.y));
        float3 q010 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x + 0 * s.x * s.y));
        float3 q110 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x + 0 * s.x * s.y));
        float3 q210 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x + 0 * s.x * s.y));
        float3 qm20 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x + 0 * s.x * s.y));
        float3 q020 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x + 0 * s.x * s.y));
        float3 q120 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x + 0 * s.x * s.y));
        float3 q220 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x + 0 * s.x * s.y));
        float3 qm0  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm0, q0m0, q1m0, q2m0));
        float3 q00  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm00, q000, q100, q200));
        float3 q10  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm10, q010, q110, q210));
        float3 q20  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm20, q020, q120, q220));

        float3 qmm1 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x + 1 * s.x * s.y));
        float3 q0m1 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x + 1 * s.x * s.y));
        float3 q1m1 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x + 1 * s.x * s.y));
        float3 q2m1 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x + 1 * s.x * s.y));
        float3 qm01 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x + 1 * s.x * s.y));
        float3 q001 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x + 1 * s.x * s.y));
        float3 q101 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x + 1 * s.x * s.y));
        float3 q201 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x + 1 * s.x * s.y));
        float3 qm11 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x + 1 * s.x * s.y));
        float3 q011 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x + 1 * s.x * s.y));
        float3 q111 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x + 1 * s.x * s.y));
        float3 q211 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x + 1 * s.x * s.y));
        float3 qm21 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x + 1 * s.x * s.y));
        float3 q021 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x + 1 * s.x * s.y));
        float3 q121 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x + 1 * s.x * s.y));
        float3 q221 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x + 1 * s.x * s.y));
        float3 qm1  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm1, q0m1, q1m1, q2m1));
        float3 q01  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm01, q001, q101, q201));
        float3 q11  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm11, q011, q111, q211));
        float3 q21  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm21, q021, q121, q221));

        float3 qmm2 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x + 2 * s.x * s.y));
        float3 q0m2 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x + 2 * s.x * s.y));
        float3 q1m2 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x + 2 * s.x * s.y));
        float3 q2m2 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x + 2 * s.x * s.y));
        float3 qm02 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x + 2 * s.x * s.y));
        float3 q002 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x + 2 * s.x * s.y));
        float3 q102 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x + 2 * s.x * s.y));
        float3 q202 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x + 2 * s.x * s.y));
        float3 qm12 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x + 2 * s.x * s.y));
        float3 q012 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x + 2 * s.x * s.y));
        float3 q112 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x + 2 * s.x * s.y));
        float3 q212 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x + 2 * s.x * s.y));
        float3 qm22 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x + 2 * s.x * s.y));
        float3 q022 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x + 2 * s.x * s.y));
        float3 q122 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x + 2 * s.x * s.y));
        float3 q222 = (advect_unpack_ab3(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x + 2 * s.x * s.y));
        float3 qm2  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm2, q0m2, q1m2, q2m2));
        float3 q02  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm02, q002, q102, q202));
        float3 q12  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm12, q012, q112, q212));
        float3 q22  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm22, q022, q122, q222));

        // ============================================================================
        // Blend Along Y and Z
        // qk = sum_j w_j(t.y) * qjk
        // q  = sum_k w_k(t.z) * qk
        // ============================================================================
        float3 qm   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qmm, q0m, q1m, q2m));
        float3 q0   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm0, q00, q10, q20));
        float3 q1   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm1, q01, q11, q21));
        float3 q2   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm2, q02, q12, q22));
        float3 q    = (cubic_blend(wm.z, w0.z, w1.z, w2.z, qm, q0, q1, q2));

        // ============================================================================
        // Limit Velocity Overshoot
        // min_q and max_q are componentwise extrema of qijk at offsets in {0, 1}^3.
        // ============================================================================
        if (params.config.limit_velocity) {
            float3 max_q = (max(max(max(q000, q100), max(q010, q110)), max(max(q001, q101), max(q011, q111))));
            float3 min_q = (min(min(min(q000, q100), min(q010, q110)), min(min(q001, q101), min(q011, q111))));
            return clamp(q, min_q, max_q);
        } else {
            return q;
        }
    }
    __device__ __forceinline__ float4 advect_resample_voxel_cubic_shared(const AdvectParameters& params, unsigned int shared_inputs1[(8 * 512 - 4)], unsigned int shared_inputs2[(8 * 512 - 4)], int idx, float3 t, int3 s) {
        // ============================================================================
        // Four-Channel Scalar Stencil
        // idx is the base sample index, s is the tile size, and t is fractional.
        // i, j, and k are x, y, and z offsets in {-1, 0, 1, 2}. The suffix m means -1.
        // qijk uses tile index idx + i + j * s.x + k * s.x * s.y.
        // Unpack all four channels in tile order (y, z, x, w).
        // qjk = sum_i w_i(t.x) * qijk
        // ============================================================================
        float3 wm, w0, w1, w2;
        cubic_weights(t, wm, w0, w1, w2);
        float4 qmmm = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x - 1 * s.x * s.y));
        float4 q0mm = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x - 1 * s.x * s.y));
        float4 q1mm = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x - 1 * s.x * s.y));
        float4 q2mm = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x - 1 * s.x * s.y));
        float4 qm0m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x - 1 * s.x * s.y));
        float4 q00m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x - 1 * s.x * s.y));
        float4 q10m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x - 1 * s.x * s.y));
        float4 q20m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x - 1 * s.x * s.y));
        float4 qm1m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x - 1 * s.x * s.y));
        float4 q01m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x - 1 * s.x * s.y));
        float4 q11m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x - 1 * s.x * s.y));
        float4 q21m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x - 1 * s.x * s.y));
        float4 qm2m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x - 1 * s.x * s.y));
        float4 q02m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x - 1 * s.x * s.y));
        float4 q12m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x - 1 * s.x * s.y));
        float4 q22m = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x - 1 * s.x * s.y));
        float4 qmm  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmmm, q0mm, q1mm, q2mm));
        float4 q0m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm0m, q00m, q10m, q20m));
        float4 q1m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm1m, q01m, q11m, q21m));
        float4 q2m  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm2m, q02m, q12m, q22m));

        float4 qmm0 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x + 0 * s.x * s.y));
        float4 q0m0 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x + 0 * s.x * s.y));
        float4 q1m0 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x + 0 * s.x * s.y));
        float4 q2m0 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x + 0 * s.x * s.y));
        float4 qm00 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x + 0 * s.x * s.y));
        float4 q000 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x + 0 * s.x * s.y));
        float4 q100 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x + 0 * s.x * s.y));
        float4 q200 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x + 0 * s.x * s.y));
        float4 qm10 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x + 0 * s.x * s.y));
        float4 q010 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x + 0 * s.x * s.y));
        float4 q110 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x + 0 * s.x * s.y));
        float4 q210 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x + 0 * s.x * s.y));
        float4 qm20 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x + 0 * s.x * s.y));
        float4 q020 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x + 0 * s.x * s.y));
        float4 q120 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x + 0 * s.x * s.y));
        float4 q220 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x + 0 * s.x * s.y));
        float4 qm0  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm0, q0m0, q1m0, q2m0));
        float4 q00  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm00, q000, q100, q200));
        float4 q10  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm10, q010, q110, q210));
        float4 q20  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm20, q020, q120, q220));

        float4 qmm1 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x + 1 * s.x * s.y));
        float4 q0m1 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x + 1 * s.x * s.y));
        float4 q1m1 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x + 1 * s.x * s.y));
        float4 q2m1 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x + 1 * s.x * s.y));
        float4 qm01 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x + 1 * s.x * s.y));
        float4 q001 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x + 1 * s.x * s.y));
        float4 q101 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x + 1 * s.x * s.y));
        float4 q201 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x + 1 * s.x * s.y));
        float4 qm11 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x + 1 * s.x * s.y));
        float4 q011 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x + 1 * s.x * s.y));
        float4 q111 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x + 1 * s.x * s.y));
        float4 q211 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x + 1 * s.x * s.y));
        float4 qm21 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x + 1 * s.x * s.y));
        float4 q021 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x + 1 * s.x * s.y));
        float4 q121 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x + 1 * s.x * s.y));
        float4 q221 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x + 1 * s.x * s.y));
        float4 qm1  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm1, q0m1, q1m1, q2m1));
        float4 q01  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm01, q001, q101, q201));
        float4 q11  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm11, q011, q111, q211));
        float4 q21  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm21, q021, q121, q221));

        float4 qmm2 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 - 1 * s.x + 2 * s.x * s.y));
        float4 q0m2 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 - 1 * s.x + 2 * s.x * s.y));
        float4 q1m2 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 - 1 * s.x + 2 * s.x * s.y));
        float4 q2m2 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 - 1 * s.x + 2 * s.x * s.y));
        float4 qm02 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 0 * s.x + 2 * s.x * s.y));
        float4 q002 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 0 * s.x + 2 * s.x * s.y));
        float4 q102 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 0 * s.x + 2 * s.x * s.y));
        float4 q202 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 0 * s.x + 2 * s.x * s.y));
        float4 qm12 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 1 * s.x + 2 * s.x * s.y));
        float4 q012 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 1 * s.x + 2 * s.x * s.y));
        float4 q112 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 1 * s.x + 2 * s.x * s.y));
        float4 q212 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 1 * s.x + 2 * s.x * s.y));
        float4 qm22 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx - 1 + 2 * s.x + 2 * s.x * s.y));
        float4 q022 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 0 + 2 * s.x + 2 * s.x * s.y));
        float4 q122 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 1 + 2 * s.x + 2 * s.x * s.y));
        float4 q222 = (advect_unpack_ab(shared_inputs1, shared_inputs2, idx + 2 + 2 * s.x + 2 * s.x * s.y));
        float4 qm2  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qmm2, q0m2, q1m2, q2m2));
        float4 q02  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm02, q002, q102, q202));
        float4 q12  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm12, q012, q112, q212));
        float4 q22  = (cubic_blend(wm.x, w0.x, w1.x, w2.x, qm22, q022, q122, q222));

        // ============================================================================
        // Blend Along Y and Z
        // qk = sum_j w_j(t.y) * qjk
        // q  = sum_k w_k(t.z) * qk
        // ============================================================================
        float4 qm   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qmm, q0m, q1m, q2m));
        float4 q0   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm0, q00, q10, q20));
        float4 q1   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm1, q01, q11, q21));
        float4 q2   = (cubic_blend(wm.y, w0.y, w1.y, w2.y, qm2, q02, q12, q22));
        float4 q    = (cubic_blend(wm.z, w0.z, w1.z, w2.z, qm, q0, q1, q2));

        // ============================================================================
        // Limit Scalar Overshoot
        // The lower bound is zero per channel.
        // max_q = componentwise max of qijk at offsets in {0, 1}^3 when limit_voxels is set.
        // ============================================================================
        if (params.config.limit_voxels) {
            float4 max_q = (max(max(max(q000, q100), max(q010, q110)), max(max(q001, q101), max(q011, q111))));
            return clamp(q, to_float4(0.0f), max_q);
        } else {
            return max(q, to_float4(0.0f));
        }
    }

    __device__ __forceinline__ float advect_boundary_damping(const AdvectParameters& params, float3 uvw) {
        // ============================================================================
        // Signed Distance and Damping
        // Box = [0.5, num_velocity_voxels - 0.5] in voxel units.
        // q is the per-axis signed offset from that interval, positive outside.
        // Outside distance       = length(max(q, 0))
        // Signed inside distance = max(q.x, q.y, q.z)
        // The caller retains 1 - smoothstep(0, 0.05, dist) of the sampled velocity.
        // ============================================================================
        float3 q   = (params.num_velocity_voxels * (abs(uvw - 0.5f) - 0.5f) + 0.5f);
        float dist = length(max(q, 0.0f)) + min(max(q.x, max(q.y, q.z)), 0.0f);
        return smoothstep(0.0f, 0.05f, dist);
    }
    template <bool velocity_cubic, bool voxel_cubic, bool upscaling = false>
    __device__ __forceinline__ void advect_texture(const AdvectParameters& params, int3 index, float3 base_uvw, float3 v) {
        // ============================================================================
        // Sample and Damp Velocity
        // base_uvw - v * dt_scaled is the normalized departure point.
        // The base pass stores sampled velocity scaled by 1 - boundary damping.
        // ============================================================================
        if constexpr (!upscaling) {
            float3 advected_velocity;
            if constexpr (velocity_cubic) advected_velocity = advect_resample_velocity_cubic_texture(params, base_uvw - (1.0f * v * params.dt_scaled));
            else advected_velocity = to_float3(sample_linear(params.velocity_input, base_uvw - (1.0f * v * params.dt_scaled)));
            advected_velocity = multiply_add(to_float3(-advect_boundary_damping(params, base_uvw - (1.0f * v * params.dt_scaled))), advected_velocity, advected_velocity);
            store(params.velocity_output, index, to_float4(advected_velocity, 0.0f));
        }

        // ============================================================================
        // Select Scalar Channels
        // Linear                 xyzw from the linear texture
        // Cubic, colored smoke   xyzw from cubic interpolation
        // Cubic, combustion      xw from cubic interpolation, yz from the linear texture
        // The combustion path uses cubic interpolation to preserve smoke and flame detail.
        // ============================================================================
        float4 advected_voxel;
        if constexpr (!voxel_cubic) advected_voxel = advect_resample_voxel_linear_texture(params, base_uvw - (1.0f * v * params.dt_scaled));
        else if (params.config.colored_smoke_mode) {
            advected_voxel = advect_resample_voxel_cubic_texture(params, base_uvw - (1.0f * v * params.dt_scaled));
        } else {
            {
                auto selected    = xw(advect_resample_voxel_cubic_texture(params, base_uvw - (1.0f * v * params.dt_scaled)));
                advected_voxel.x = selected.x;
                advected_voxel.w = selected.y;
            }
            {
                auto selected    = yz(advect_resample_voxel_linear_texture(params, base_uvw - (1.0f * v * params.dt_scaled)));
                advected_voxel.y = selected.x;
                advected_voxel.z = selected.y;
            }
        }
        store(params.voxel_output, index, advected_voxel);
    }

    // ============================================================================
    // Tiled Semi-Lagrangian Advection
    // ============================================================================
    template <bool velocity_cubic, bool voxel_cubic, int backtrace_order, bool upscaling = false>
    __global__ __launch_bounds__(512) void advect_kernel(AdvectParameters params) {
        // ============================================================================
        // Initialize Shared Bounds
        // The first barrier completes initialization before the atomic min/max updates.
        // Each shared word holds one packed half pair for a tile voxel.
        // ============================================================================
        __shared__ int3 min_bounds;
        __shared__ int3 max_bounds;
        __shared__ unsigned int shared_inputs1[(8 * 512 - 4)];
        __shared__ unsigned int shared_inputs2[(8 * 512 - 4)];
        if (threadIdx.x == 0 && threadIdx.y == 0 && threadIdx.z == 0) {
            min_bounds = to_int3(10000);
            max_bounds = to_int3(-10000);
        }
        __syncthreads();

        // ============================================================================
        // Backtrace Through the Velocity Field
        // base_uvw is the destination center in base-grid UVW plus the advection offset.
        // D(v) = v * dt_scaled, the normalized displacement for one time step.
        // trace_v1 is the trilinear velocity sample at base_uvw.
        // 0 Euler  v = trace_v1
        // 1 Heun   trace_v2 at base_uvw - D(trace_v1)
        //          v = (trace_v1 + trace_v2) / 2
        // 2 RK4    trace_v2, trace_v3, trace_v4 at backward displacements from base_uvw
        //          D(trace_v1) / 2, D(trace_v2) / 2, D(trace_v3)
        //          v = (trace_v1 + 2 * trace_v2 + 2 * trace_v3 + trace_v4) / 6
        // Departure point = base_uvw - D(v).
        // ============================================================================
        int3 index      = to_int3(xyz(make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float3 base_uvw = ((index + 0.5f) * params.inverse_upscale_scale * params.uvw_scale + params.advection_offset_scaled);
        float3 trace_v1 = (xyz(sample_linear(params.velocity_input, base_uvw)));
        if constexpr (upscaling && !velocity_cubic && !voxel_cubic && backtrace_order != 0) {
            // ============================================================================
            // Linear Upscaling Backtrace
            // position = base_uvw - weight * (sum * dt_scaled)
            // This branch computes the departure point with an explicit FMA sequence and stores scalars directly.
            // ============================================================================
            float3 sum;
            float weight;
            if constexpr (backtrace_order == 1) {
                auto position = make_float3(__fmaf_rn(-trace_v1.x, params.dt_scaled.x, base_uvw.x), __fmaf_rn(-trace_v1.y, params.dt_scaled.y, base_uvw.y), __fmaf_rn(-trace_v1.z, params.dt_scaled.z, base_uvw.z));
                auto trace_v2 = xyz(sample_linear(params.velocity_input, position));
                sum           = trace_v1 + trace_v2;
                weight        = .5f;
            } else {
                auto midpoint = [&](float3 velocity) { return make_float3(__fmaf_rn(-.5f, __fmul_rn(velocity.x, params.dt_scaled.x), base_uvw.x), __fmaf_rn(-.5f, __fmul_rn(velocity.y, params.dt_scaled.y), base_uvw.y), __fmaf_rn(-.5f, __fmul_rn(velocity.z, params.dt_scaled.z), base_uvw.z)); };
                auto trace_v2 = xyz(sample_linear(params.velocity_input, midpoint(trace_v1)));
                auto trace_v3 = xyz(sample_linear(params.velocity_input, midpoint(trace_v2)));
                auto position = make_float3(__fmaf_rn(-trace_v3.x, params.dt_scaled.x, base_uvw.x), __fmaf_rn(-trace_v3.y, params.dt_scaled.y, base_uvw.y), __fmaf_rn(-trace_v3.z, params.dt_scaled.z, base_uvw.z));
                auto trace_v4 = xyz(sample_linear(params.velocity_input, position));
                sum           = make_float3(__fadd_rn(__fmaf_rn(trace_v3.x, 2.f, __fmaf_rn(trace_v2.x, 2.f, trace_v1.x)), trace_v4.x), __fadd_rn(__fmaf_rn(trace_v3.y, 2.f, __fmaf_rn(trace_v2.y, 2.f, trace_v1.y)), trace_v4.y), __fadd_rn(__fmaf_rn(trace_v3.z, 2.f, __fmaf_rn(trace_v2.z, 2.f, trace_v1.z)), trace_v4.z));
                weight        = 1.f / 6.f;
            }
            auto position = make_float3(__fmaf_rn(-weight, __fmul_rn(sum.x, params.dt_scaled.x), base_uvw.x), __fmaf_rn(-weight, __fmul_rn(sum.y, params.dt_scaled.y), base_uvw.y), __fmaf_rn(-weight, __fmul_rn(sum.z, params.dt_scaled.z), base_uvw.z));
            store(params.voxel_output, index, advect_resample_voxel_linear_texture(params, position));
            return;
        }
        float3 v = trace_v1;
        if constexpr (backtrace_order != 0) {
            if constexpr (backtrace_order == 1) {
                auto trace_v2 = xyz(sample_linear(params.velocity_input, base_uvw - (1.f * trace_v1 * params.dt_scaled)));
                v             = (trace_v1 + trace_v2) / 2.f;
            } else {
                float3 trace_v2 = (xyz(sample_linear(params.velocity_input, multiply_add(to_float3(-.5f), multiply_add(trace_v1, params.dt_scaled, to_float3(0.f)), base_uvw))));
                float3 trace_v3 = (xyz(sample_linear(params.velocity_input, multiply_add(to_float3(-.5f), multiply_add(trace_v2, params.dt_scaled, to_float3(0.f)), base_uvw))));
                float3 trace_v4 = (xyz(sample_linear(params.velocity_input, base_uvw - (1.0f * trace_v3 * params.dt_scaled))));
                v               = ((trace_v1 + 2 * trace_v2 + 2 * trace_v3 + trace_v4) / 6.0f);
            }
        }

        // ============================================================================
        // Bound the Cubic Sampling Tile
        // tracing_offset = threadIdx - upscale_scale * v * dt + config.advection_offset
        // start = floor(tracing_offset) in block-local voxel coordinates.
        // [min_bounds - 1, max_bounds + 2] covers the four cubic offsets per axis.
        // s = max_bounds - min_bounds + 4, c = s.x * s.y * s.z
        // ============================================================================
        if constexpr (velocity_cubic || voxel_cubic) {
            float3 tracing_offset = (to_float3(xyz(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z))) - params.upscale_scale * v * params.dt + params.config.advection_offset);
            int3 start            = to_int3(floor(tracing_offset));
            atomicMin(&min_bounds.x, start.x);
            atomicMin(&min_bounds.y, start.y);
            atomicMin(&min_bounds.z, start.z);
            atomicMax(&max_bounds.x, start.x);
            atomicMax(&max_bounds.y, start.y);
            atomicMax(&max_bounds.z, start.z);
            __syncthreads();
            int3 s = ((max_bounds + 2) - (min_bounds - 1) + 1);
            int c  = s.x * s.y * s.z;
            if (c <= (8 * 512 - 4)) {
                // ============================================================================
                // Index the Shared Tile
                // t = fract(tracing_offset), id = start - (min_bounds - 1)
                // idx = id.x + s.x * (id.y + s.y * id.z)
                // ============================================================================
                int3 actual_min_bounds = (min_bounds - 1);
                float rxy              = 1.0f / float(s.x * s.y);
                float rx               = 1.0f / float(s.x);
                float3 tracing_offset  = (to_float3(xyz(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z))) - params.upscale_scale * v * params.dt + params.config.advection_offset);
                int3 start             = to_int3(floor(tracing_offset));
                float3 t               = (fract(tracing_offset));
                int3 id                = (start - (min_bounds - 1));
                int idx                = id.z * s.x * s.y + id.y * s.x + id.x;

                // ============================================================================
                // Advect Velocity
                // Each loader processes iter * 512 + linear thread ID in x-major tile order.
                // The velocity tile stores (vx, vy) and (vz, 0) in its two shared arrays.
                // For cubic velocity, synchronize after loading and again before the scalar path reuses the tile.
                // ============================================================================
                if constexpr (!upscaling) {
                    if constexpr (velocity_cubic) {
                        for (int iter = 0; iter < 8; iter++) {
                            int idx = iter * 512 + int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
                            if (idx < c) {
                                int z               = int((idx + 0.5f) * rxy);
                                int plane_xy        = idx - s.x * s.y * z;
                                int y               = int((plane_xy + 0.5f) * rx);
                                int x               = plane_xy - s.x * y;
                                int3 local_index    = (actual_min_bounds + make_int3(x, y, z));
                                int3 voxel_coord    = (8 * (index / 8) + local_index);
                                float3 q            = (xyz(load_clamped(params.velocity_input, voxel_coord)));
                                shared_inputs1[idx] = pack_half(xy(q));
                                shared_inputs2[idx] = pack_half(make_float2(q.z, 0.0f));
                            }
                        }
                        __syncthreads();
                        float3 advected_velocity = (advect_resample_velocity_cubic_shared(params, shared_inputs1, shared_inputs2, idx, t, s));
                        advected_velocity        = multiply_add(to_float3(-advect_boundary_damping(params, base_uvw - (1.0f * v * params.dt_scaled))), advected_velocity, advected_velocity);
                        store(params.velocity_output, index, to_float4(advected_velocity, 0.0f));
                        __syncthreads();
                    } else {
                        auto velocity = to_float3(sample_linear(params.velocity_input, base_uvw - (1.0f * v * params.dt_scaled)));
                        velocity      = multiply_add(to_float3(-advect_boundary_damping(params, base_uvw - (1.0f * v * params.dt_scaled))), velocity, velocity);
                        store(params.velocity_output, index, to_float4(velocity, 0.f));
                    }
                }

                // ============================================================================
                // Advect Scalar Channels
                // Reuse the shared arrays for (y, z) and (x, w). Samples outside the scalar grid are zero.
                // Colored smoke blends both pairs cubically. Combustion blends xw cubically and samples yz linearly.
                // Synchronize after cubic loads so every thread sees the packed samples.
                // ============================================================================
                if constexpr (voxel_cubic) {
                    for (int iter = 0; iter < 8; iter++) {
                        int idx = iter * 512 + int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));
                        if (idx < c) {
                            int z            = int((idx + 0.5f) * rxy);
                            int plane_xy     = idx - s.x * s.y * z;
                            int y            = int((plane_xy + 0.5f) * rx);
                            int x            = plane_xy - s.x * y;
                            int3 local_index = (actual_min_bounds + make_int3(x, y, z));
                            int3 voxel_coord = (8 * (index / 8) + local_index);
                            float4 q         = (load(params.voxel_input, voxel_coord));
                            if (any(less(voxel_coord, to_int3(0))) || any(greater_equal(voxel_coord, params.num_voxel_voxels))) q = to_float4(0.0f);
                            shared_inputs1[idx] = pack_half(yz(q));
                            shared_inputs2[idx] = pack_half(xw(q));
                        }
                    }
                    __syncthreads();
                    float4 advected_voxel;
                    if (params.config.colored_smoke_mode) {
                        advected_voxel = zxyw(advect_resample_voxel_cubic_shared(params, shared_inputs1, shared_inputs2, idx, t, s));
                    } else {
                        {
                            auto selected    = advect_resample_smoke_flames_cubic_shared(params, shared_inputs2, idx, t, s);
                            advected_voxel.x = selected.x;
                            advected_voxel.w = selected.y;
                        }
                        {
                            auto selected    = yz(advect_resample_voxel_linear_texture(params, base_uvw - (1.0f * v * params.dt_scaled)));
                            advected_voxel.y = selected.x;
                            advected_voxel.z = selected.y;
                        }
                    }
                    store(params.voxel_output, index, advected_voxel);
                } else {
                    store(params.voxel_output, index, advect_resample_voxel_linear_texture(params, base_uvw - (1.0f * v * params.dt_scaled)));
                }
            } else {
                // ============================================================================
                // Sample an Oversized Tile From Textures
                // The tile exceeds shared-memory capacity. Keep the interpolation settings and fetch from textures.
                // ============================================================================
                advect_texture<velocity_cubic, voxel_cubic, upscaling>(params, index, base_uvw, v);
            }
        } else {
            advect_texture<false, false, upscaling>(params, index, base_uvw, v);
        }
    }

    void Advection::apply(Grid& grid, const AdvectionConfig& config, float timestep, float voxel_size, bool fast_upscaler, ::cuda::stream_ref stream) {
        // ============================================================================
        // Bind Base Fields and Coordinates
        // Velocity  grid.state.velocity -> grid.next.velocity
        // Scalars   grid.next.scalars (extrapolated) -> grid.state.scalars
        // dt = 100 * timestep, offset = advection_offset * timestep / voxel_size
        // dt_scaled = dt / grid.size, advection_offset_scaled = offset / grid.size
        // ============================================================================
        AdvectParameters params;
        params.velocity_input      = grid.state.velocity;
        params.voxel_input         = grid.next.scalars;
        params.velocity_output     = grid.next.velocity;
        params.voxel_output        = grid.state.scalars;
        params.num_velocity_voxels = grid.size;
        params.num_voxel_voxels    = grid.size;
        double dt_scaled           = static_cast<double>(timestep) * 100.0;
        std::array<double, 3> offset{static_cast<double>(config.advection_offset.x) * timestep / voxel_size, static_cast<double>(config.advection_offset.y) * timestep / voxel_size, static_cast<double>(config.advection_offset.z) * timestep / voxel_size};
        params.dt                      = static_cast<float>(dt_scaled);
        params.dt_scaled               = make_float3(static_cast<float>(dt_scaled * (1.0 / grid.size.x)), static_cast<float>(dt_scaled * (1.0 / grid.size.y)), static_cast<float>(dt_scaled * (1.0 / grid.size.z)));
        params.uvw_scale               = make_float3(static_cast<float>(1.0 / grid.size.x), static_cast<float>(1.0 / grid.size.y), static_cast<float>(1.0 / grid.size.z));
        params.advection_offset_scaled = make_float3(static_cast<float>(offset[0] / grid.size.x), static_cast<float>(offset[1] / grid.size.y), static_cast<float>(offset[2] / grid.size.z));
        params.config                  = config;
        params.config.advection_offset = make_float3(static_cast<float>(offset[0]), static_cast<float>(offset[1]), static_cast<float>(offset[2]));

        // ============================================================================
        // Select the Kernel Specialization
        // Block dimensions = (8, 8, 8), grid dimensions = ceil(num_voxel_voxels / 8).
        // backtrace_order selects Euler (0), Heun (1), or RK4 (2).
        // An interpolation setting of 1 selects cubic sampling.
        // ============================================================================
        auto launch                    = [&]<bool velocity_cubic, bool voxel_cubic, bool upscaling>() {
            auto configuration = ::cuda::make_config(::cuda::grid_dims(dim3((params.num_voxel_voxels.x + 7) / 8, (params.num_voxel_voxels.y + 7) / 8, (params.num_voxel_voxels.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
            switch (config.backtrace_order) {
            case 0: ::cuda::launch(stream, configuration, advect_kernel<velocity_cubic, voxel_cubic, 0, upscaling>, params); break;
            case 1: ::cuda::launch(stream, configuration, advect_kernel<velocity_cubic, voxel_cubic, 1, upscaling>, params); break;
            case 2: ::cuda::launch(stream, configuration, advect_kernel<velocity_cubic, voxel_cubic, 2, upscaling>, params); break;
            }
        };
        auto dispatch = [&]<bool upscaling>() {
            if (config.velocity_interpolation == 1) {
                if (config.voxel_interpolation == 1) launch.template operator()<true, true, upscaling>();
                else launch.template operator()<true, false, upscaling>();
            } else {
                if (config.voxel_interpolation == 1) launch.template operator()<false, true, upscaling>();
                else launch.template operator()<false, false, upscaling>();
            }
        };

        // ============================================================================
        // Advect Base and Upscaled Fields
        // The base pass writes velocity and scalars.
        // Upscaled scalars  grid.upscaled_scalars[1] -> grid.upscaled_scalars[0]
        // Use upscaled dimensions and scale the tile-space offset, retaining the base-grid UVW factors.
        // ============================================================================
        dispatch.template operator()<false>();
        if (grid.upscale > 1 && !fast_upscaler) {
            params.voxel_input             = grid.upscaled_scalars[1];
            params.voxel_output            = grid.upscaled_scalars[0];
            params.num_voxel_voxels        = grid.upscaled_scalars[0].size;
            params.upscale_scale           = static_cast<float>(grid.upscale);
            params.inverse_upscale_scale   = 1.f / params.upscale_scale;
            params.config.advection_offset = make_float3(static_cast<float>(grid.upscale * offset[0]), static_cast<float>(grid.upscale * offset[1]), static_cast<float>(grid.upscale * offset[2]));
            dispatch.template operator()<true>();
        }
    }
}
