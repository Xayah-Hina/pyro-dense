/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-29
 */

#ifndef PYRO_SHAPE_CUH
#define PYRO_SHAPE_CUH
#include "math.cuh"
#include "scene.cuh"
namespace pyro {
    __device__ __forceinline__ float hash_in4_d_out1_d(uint4 q) {
        q *= make_uint4(1597334673U, 3812015801U, 2798796415U, 16807U);
        unsigned int n = (q.x ^ q.y ^ q.z ^ q.w) * 1597334673U;
        return float(n) * (1.0f / float(0xffffffffU));
    }
    __device__ __forceinline__ float noise_in4_d_out1_d(float4 x, bool signed_output = true) {
        uint4 p  = to_uint4(to_int4(floor(x)));
        float4 f = fract(x);
        set_swizzle<0, 1, 2>(f, to_float3(f) * to_float3(f) * (3.0f - 2.0f * to_float3(f)));
        float n1 = mix(mix(mix(hash_in4_d_out1_d(p + make_uint4(0, 0, 0, 0)), hash_in4_d_out1_d(p + make_uint4(1, 0, 0, 0)), f.x), mix(hash_in4_d_out1_d(p + make_uint4(0, 1, 0, 0)), hash_in4_d_out1_d(p + make_uint4(1, 1, 0, 0)), f.x), f.y), mix(mix(hash_in4_d_out1_d(p + make_uint4(0, 0, 1, 0)), hash_in4_d_out1_d(p + make_uint4(1, 0, 1, 0)), f.x), mix(hash_in4_d_out1_d(p + make_uint4(0, 1, 1, 0)), hash_in4_d_out1_d(p + make_uint4(1, 1, 1, 0)), f.x), f.y), f.z);
        float n2 = mix(mix(mix(hash_in4_d_out1_d(p + make_uint4(0, 0, 0, 1)), hash_in4_d_out1_d(p + make_uint4(1, 0, 0, 1)), f.x), mix(hash_in4_d_out1_d(p + make_uint4(0, 1, 0, 1)), hash_in4_d_out1_d(p + make_uint4(1, 1, 0, 1)), f.x), f.y), mix(mix(hash_in4_d_out1_d(p + make_uint4(0, 0, 1, 1)), hash_in4_d_out1_d(p + make_uint4(1, 0, 1, 1)), f.x), mix(hash_in4_d_out1_d(p + make_uint4(0, 1, 1, 1)), hash_in4_d_out1_d(p + make_uint4(1, 1, 1, 1)), f.x), f.y), f.z);
        float n  = mix(n1, n2, f.w);
        return signed_output ? -1.0f + 2.0f * n : n;
    }
    __device__ __forceinline__ float4 qconj(float4 q) { return to_float4(-to_float3(q), q.w); }
    __device__ __forceinline__ float3 qrot(float3 p, float4 q) {
        float3 t = make_float3(__fmaf_rn(q.y, p.z, -__fmul_rn(q.z, p.y)), __fmaf_rn(q.z, p.x, -__fmul_rn(q.x, p.z)), __fmaf_rn(q.x, p.y, -__fmul_rn(q.y, p.x)));
        t        = make_float3(__fmaf_rn(q.w, p.x, t.x), __fmaf_rn(q.w, p.y, t.y), __fmaf_rn(q.w, p.z, t.z));
        float3 v = make_float3(__fmaf_rn(q.y, t.z, -__fmul_rn(q.z, t.y)), __fmaf_rn(q.z, t.x, -__fmul_rn(q.x, t.z)), __fmaf_rn(q.x, t.y, -__fmul_rn(q.y, t.x)));
        return make_float3(__fmaf_rn(2.f, v.x, p.x), __fmaf_rn(2.f, v.y, p.y), __fmaf_rn(2.f, v.z, p.z));
    }
    __device__ __forceinline__ float signed_distance_box(float3 p, float3 b) {
        float3 d = abs(p) - b;
        return length(max(d, 0.0f)) + min(max(d.x, max(d.y, d.z)), 0.0f);
    }
    __device__ __forceinline__ float signed_distance_capped_cone(float3 p, float r1, float r2, float h) {
        float2 q  = make_float2(sqrtf(dot(xy(p), xy(p))), p.z);
        float2 k1 = make_float2(r2, h), k2 = make_float2(r2 - r1, 2.f * h);
        float2 ca    = make_float2(q.x - min(q.x, q.y < 0.f ? r1 : r2), fabsf(q.y) - h);
        float2 delta = k1 - q;
        float t      = __saturatef(__fdividef(dot(delta, k2), dot(k2, k2)));
        float2 cb    = make_float2(__fsub_rn(__fmul_rn(k2.x, t), delta.x), __fmaf_rn(k2.y, t, -delta.y));
        float s      = cb.x < 0.f && ca.y < 0.f ? -1.f : 1.f;
        return s * sqrtf(min(dot(ca, ca), dot(cb, cb)));
    }
    __device__ __forceinline__ float signed_distance_capsule(float3 p, float3 a, float3 b, float r) {
        float3 pa = p - a, ba = b - a;
        float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0f, 1.0f);
        return length(pa - ba * h) - r;
    }
    __device__ __forceinline__ float signed_distance_cutsphere(float3 p, float r, float h) {
        float w  = sqrtf(r * r - h * h);
        float2 q = make_float2(length(to_float2(p)), p.z);
        float s  = max((h - r) * q.x * q.x + w * w * (h + r - 2.0f * q.y), h * q.x - w * q.y);
        return (s < 0.0f) ? length(q) - r : (q.x < w) ? h - q.y : length(q - make_float2(w, h));
    }
    __device__ __forceinline__ float signed_distance_cylinder(float3 p, float2 h) {
        float2 d = abs(make_float2(length(to_float2(p)), p.z)) - h;
        return min(max(d.x, d.y), 0.0f) + length(max(d, 0.0f));
    }
    __device__ __forceinline__ float signed_distance_distance_op_blend(DistanceOp op, float input1, float input2) {
        float dist = 10000.0f;
        if (op.type == 200) {
            dist = min(input1, input2);
        } else if (op.type == 201) {
            float d1 = input1;
            float d2 = input2;
            float k  = op.params[0];
            float h  = max(k - abs(d1 - d2), 0.0f);
            dist     = __fmaf_rn(__fmul_rn(h, h) / k, -0.25f, min(d1, d2));
        } else if (op.type == 202) {
            dist = max(-input2 + 3.0f + op.params[3], input1);
        } else if (op.type == 203) {
            float d1_2 = input2 - 3.0f - op.params[3];
            float d2_2 = input1;
            float k_2  = op.params[0];
            float h_2  = max(k_2 - abs(-d1_2 - d2_2), 0.0f);
            dist       = __fmaf_rn(__fmul_rn(h_2, h_2) / k_2, 0.25f, max(-d1_2, d2_2));
        } else if (op.type == 204) {
            dist = max(input1, input2);
        } else if (op.type == 205) {
            float d1_3 = input1;
            float d2_3 = input2;
            float k_3  = op.params[0];
            float h_3  = max(k_3 - abs(d1_3 - d2_3), 0.0f);
            dist       = __fmaf_rn(__fmul_rn(h_3, h_3) / k_3, 0.25f, max(d1_3, d2_3));
        } else if (op.type == 206) {
            dist = input1 - (smoothstep(-op.params[0] * 0.5f, op.params[0] * 0.5f, input2 + op.params[3]) - 0.5f) * op.params[2];
        } else if (op.type == 207) {
            dist = mix(input1, input2, op.params[3]);
        }
        return dist;
    }
    __device__ __forceinline__ float signed_distance_sphere(float3 p, float r) { return length(p) - r; }
    __device__ __forceinline__ float signed_distance_rounded_cone(float3 p, float r1, float r2, float h) {
        float2 q = make_float2(length(to_float2(p)), p.z);
        float b  = (r1 - r2) / h;
        float a  = sqrtf(1.0f - b * b);
        float k  = dot(q, make_float2(-b, a));
        if (k < 0.0f) return length(q) - r1;
        if (k > a * h) return length(q - make_float2(0.0f, h)) - r2;
        return dot(q, make_float2(a, b)) - r1;
    }
    __device__ __forceinline__ float signed_distance_distance_op_modifier(float3 p, DistanceOp op, float input1, float3& extra_speed) {
        extra_speed = to_float3(0.0f);
        float dist  = 10000.0f;
        if (op.type == 100) {
            dist = input1 - op.params[0];
        } else if (op.type == 101) {
            float freq = op.params[1] * 0.01f;
            float disp = abs(sinf(freq * p.x) * sinf(freq * p.y) * sinf(freq * p.z)) * op.params[2];
            dist       = input1 + disp;
        } else if (op.type == 102) {
            dist = -input1 - op.params[3];
        } else if (op.type == 103) {
            dist = abs(input1 - op.params[4]) - op.params[3];
        } else if (op.type == 110) {
            float4 size = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
            p -= op.pos;
            p /= op.scale;
            p    = qrot(p, qconj(op.rot));
            dist = min(input1, signed_distance_sphere(p, size.x));
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 111) {
            float4 size_2 = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
            p -= op.pos;
            p /= op.scale;
            p    = qrot(p, qconj(op.rot));
            dist = min(input1, signed_distance_cylinder(p, to_float2(size_2)));
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 112) {
            float4 size_3 = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
            p -= op.pos;
            p /= op.scale;
            p           = qrot(p, qconj(op.rot));
            float dist1 = signed_distance_cylinder(p, to_float2(size_3));
            float dist2 = signed_distance_cylinder(p, make_float2(size_3.x - size_3.z, size_3.y + 5.0f));
            dist        = min(input1, max(-dist2, dist1));
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 113) {
            float4 size_4 = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
            p -= op.pos;
            p /= op.scale;
            p             = qrot(p, qconj(op.rot));
            float dist1_2 = signed_distance_sphere(p, size_4.x);
            float dist2_2 = signed_distance_sphere(p, size_4.x - size_4.z);
            dist          = min(input1, max(-dist2_2, dist1_2));
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 114) {
            float4 size_5 = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
            p -= op.pos;
            p /= op.scale;
            p    = qrot(p, qconj(op.rot));
            dist = min(input1, signed_distance_rounded_cone(p - make_float3(0.0f, 0.0f, size_5.x * 0.05f), size_5.y, 0.0f, size_5.x * 0.95f));
            if (dist < 0.0f) {
                extra_speed = make_float3(0.0f, 0.0f, 1.0f) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        }
        return dist;
    }
    __device__ __forceinline__ float signed_distance_ellipsoid(float3 p, float3 r) {
        float3 q  = p * make_float3(native_reciprocal(r.x), native_reciprocal(r.y), native_reciprocal(r.z));
        float k0  = sqrtf(dot(q, q));
        if (k0 == 0.f) return -min(r.x, min(r.y, r.z));
        float n   = __fmaf_rn(k0, k0, -k0);
        float3 rr = r * r;
        float3 t  = p * make_float3(native_reciprocal(rr.x), native_reciprocal(rr.y), native_reciprocal(rr.z));
        return n * rsqrtf(dot(t, t));
    }
    __device__ __forceinline__ float signed_distance_spiral(float3 p, float radius, float revolutions, float height, float pinch) {
        float a0 = fract(__fmaf_rn(-native_atan2(p.y, p.x), 1.f / 6.28318f, 1.25f));
        float d  = 1e9f;
        for (float i = 0.f; i <= revolutions; ++i) {
            float sub       = __saturatef(__fmaf_rn(a0, native_reciprocal(revolutions), __fdividef(i, revolutions)));
            float radial    = sqrtf(dot(xy(p), xy(p)));
            float radius_at = __fmaf_rn(radius, __fmul_rn(-sub, pinch), radius);
            d               = min(d, fabsf(__fmaf_rn(-sub, height, p.z)) + fabsf(radial - radius_at));
        }
        return d - .5f;
    }
    __device__ __forceinline__ float signed_distance_torus(float3 p, float2 t) {
        float2 q = make_float2(length(to_float2(p)) - t.x, p.z);
        return length(q) - t.y;
    }
    __device__ __forceinline__ float signed_distance_tube(float3 p, float2 h, float caps, float thickness) {
        float cap1          = step(1.5f, caps);
        float cap2          = step(0.5f, mod(caps, 2.0f));
        float thickness_adj = thickness + 0.5f;
        float d1            = signed_distance_cylinder(p, h);
        float hole_height   = h.y - thickness_adj * 2 + thickness_adj * 2 * (1.0f - cap1) + thickness_adj * 2 * (1.0f - cap2);
        float3 hole_p       = p + make_float3(0.0f, 0.0f, cap1 * thickness_adj * 2 - cap2 * thickness_adj * 2);
        float d2            = signed_distance_cylinder(hole_p, make_float2(h.x - thickness, hole_height));
        return max(-d2, d1);
    }
    __device__ __forceinline__ int tell_me_which_input_wins(DistanceOp op, float input1, float input2) {
        int shape_id_wins = 2;
        if ((op.type == 200) || (op.type == 201) || (op.type == 206) || (op.type == 207)) shape_id_wins = (input1 < input2) ? 0 : 1;
        else if ((op.type == 204) || (op.type == 205)) shape_id_wins = (input1 < input2) ? 1 : 0;
        else if ((op.type == 202) || (op.type == 203)) shape_id_wins = 0;
        return shape_id_wins;
    }
}
#endif
