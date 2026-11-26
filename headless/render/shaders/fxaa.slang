/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    uint enable_fxaa : packoffset(c0);
}
[[vk::binding(0, 0)]]
Texture2D<float4> raytrace_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _raytrace_sampler_sampler : register(s0, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
float fxaa_luma_better(float4 rgba) { return dot_native(rgba.xyz, float3(0.298999995f, 0.587000012f, 0.114f)) * 2.96321082f; }
float4 fxaa_tex_off(Texture2D<float4> tex, SamplerState _tex_sampler, float2 pos, int2 off, float2 rcp_frame) {
    float x    = pos.x + (float(off.x) * rcp_frame.x);
    float y    = pos.y + (float(off.y) * rcp_frame.y);
    float4 res = tex.SampleLevel(_tex_sampler, float2(x, y), 0.0f);
    res.w      = abs(res.w);
    return res;
}
float4 texture2_d_bilinear(Texture2D<float4> tex, SamplerState _tex_sampler, float2 tex_coord, float2 tex_size) {
    float2 unit_texel       = 1.0f.xx / tex_size;
    float2 unnorm_tex_coord = (tex_coord * tex_size) - 0.5f.xx;
    float2 f                = frac(unnorm_tex_coord);
    float2 snap_tex_coord   = (floor(unnorm_tex_coord) + 0.5f.xx) / tex_size;
    float4 s1               = tex.SampleLevel(_tex_sampler, snap_tex_coord, 0.0f);
    float4 s2               = tex.SampleLevel(_tex_sampler, snap_tex_coord + float2(unit_texel.x, 0.0f), 0.0f);
    float4 s3               = tex.SampleLevel(_tex_sampler, snap_tex_coord + float2(0.0f, unit_texel.y), 0.0f);
    float4 s4               = tex.SampleLevel(_tex_sampler, snap_tex_coord + unit_texel, 0.0f);
    s1.w                    = abs(s1.w);
    s2.w                    = abs(s2.w);
    s3.w                    = abs(s3.w);
    s4.w                    = abs(s4.w);
    float4 res              = lerp(lerp(s1, s2, f.x.xxxx), lerp(s3, s4, f.x.xxxx), f.y.xxxx);
    return res;
}
float4 fxaa_lerp3(float4 a, float4 b, float amount_of_a) { return ((-amount_of_a).xxxx * b) + ((a * amount_of_a.xxxx) + b); }
float4 fxaa_pixel_shader(float2 pos, Texture2D<float4> tex, SamplerState _tex_sampler, float2 rcp_frame, float2 tex_size) {
    float2 param    = pos;
    int2 param_1    = int2(0, -1);
    float2 param_2  = rcp_frame;
    float4 rgb_n    = fxaa_tex_off(tex, _tex_sampler, param, param_1, param_2);
    float2 param_3  = pos;
    int2 param_4    = int2(-1, 0);
    float2 param_5  = rcp_frame;
    float4 rgb_w    = fxaa_tex_off(tex, _tex_sampler, param_3, param_4, param_5);
    float2 param_6  = pos;
    int2 param_7    = int2(0, 0);
    float2 param_8  = rcp_frame;
    float4 rgb_m    = fxaa_tex_off(tex, _tex_sampler, param_6, param_7, param_8);
    float2 param_9  = pos;
    int2 param_10   = int2(1, 0);
    float2 param_11 = rcp_frame;
    float4 rgb_e    = fxaa_tex_off(tex, _tex_sampler, param_9, param_10, param_11);
    float2 param_12 = pos;
    int2 param_13   = int2(0, 1);
    float2 param_14 = rcp_frame;
    float4 rgb_s    = fxaa_tex_off(tex, _tex_sampler, param_12, param_13, param_14);
    float4 param_15 = rgb_n;
    float luma_n    = fxaa_luma_better(param_15);
    float4 param_16 = rgb_w;
    float luma_w    = fxaa_luma_better(param_16);
    float4 param_17 = rgb_m;
    float luma_m    = fxaa_luma_better(param_17);
    float4 param_18 = rgb_e;
    float luma_e    = fxaa_luma_better(param_18);
    float4 param_19 = rgb_s;
    float luma_s    = fxaa_luma_better(param_19);
    float range_min = min(luma_m, min(min(luma_n, luma_w), min(luma_s, luma_e)));
    float range_max = max(luma_m, max(max(luma_n, luma_w), max(luma_s, luma_e)));
    float range     = range_max - range_min;
    if (range < max(0.015625f, range_max * 0.015625f)) return rgb_m;
    float4 rgb_l    = (((rgb_n + rgb_w) + rgb_m) + rgb_e) + rgb_s;
    float luma_l    = (((luma_n + luma_w) + luma_e) + luma_s) * 0.25f;
    float range_l   = abs(luma_l - luma_m);
    float blend_l   = max(0.0f, (range_l / range) - 0.25f) * 1.33333337f;
    blend_l         = min(0.75f, blend_l);
    float2 param_20 = pos;
    int2 param_21   = int2(-1, -1);
    float2 param_22 = rcp_frame;
    float4 rgb_nw   = fxaa_tex_off(tex, _tex_sampler, param_20, param_21, param_22);
    float2 param_23 = pos;
    int2 param_24   = int2(1, -1);
    float2 param_25 = rcp_frame;
    float4 rgb_ne   = fxaa_tex_off(tex, _tex_sampler, param_23, param_24, param_25);
    float2 param_26 = pos;
    int2 param_27   = int2(-1, 1);
    float2 param_28 = rcp_frame;
    float4 rgb_sw   = fxaa_tex_off(tex, _tex_sampler, param_26, param_27, param_28);
    float2 param_29 = pos;
    int2 param_30   = int2(1, 1);
    float2 param_31 = rcp_frame;
    float4 rgb_se   = fxaa_tex_off(tex, _tex_sampler, param_29, param_30, param_31);
    rgb_l += (((rgb_nw + rgb_ne) + rgb_sw) + rgb_se);
    rgb_l *= 0.111111112f.xxxx;
    float4 param_32 = rgb_nw;
    float luma_nw   = fxaa_luma_better(param_32);
    float4 param_33 = rgb_ne;
    float luma_ne   = fxaa_luma_better(param_33);
    float4 param_34 = rgb_sw;
    float luma_sw   = fxaa_luma_better(param_34);
    float4 param_35 = rgb_se;
    float luma_se   = fxaa_luma_better(param_35);
    float edge_vert = (abs(((0.25f * luma_nw) + ((-0.5f) * luma_n)) + (0.25f * luma_ne)) + abs(((0.5f * luma_w) + ((-1.0f) * luma_m)) + (0.5f * luma_e))) + abs(((0.25f * luma_sw) + ((-0.5f) * luma_s)) + (0.25f * luma_se));
    float edge_horz = (abs(((0.25f * luma_nw) + ((-0.5f) * luma_w)) + (0.25f * luma_sw)) + abs(((0.5f * luma_n) + ((-1.0f) * luma_m)) + (0.5f * luma_s))) + abs(((0.25f * luma_ne) + ((-0.5f) * luma_e)) + (0.25f * luma_se));
    bool horz_span  = edge_horz >= edge_vert;
    float _460;
    if (horz_span) {
        _460 = -rcp_frame.y;
    } else {
        _460 = -rcp_frame.x;
    }
    float length_sign = _460;
    if (!horz_span) {
        luma_n = luma_w;
        luma_s = luma_e;
    }
    float gradient_n = abs(luma_n - luma_m);
    float gradient_s = abs(luma_s - luma_m);
    luma_n           = (luma_n + luma_m) * 0.5f;
    luma_s           = (luma_s + luma_m) * 0.5f;
    if (gradient_n < gradient_s) {
        luma_n     = luma_s;
        luma_n     = luma_s;
        gradient_n = gradient_s;
        length_sign *= (-1.0f);
    }
    float _509;
    if (horz_span) {
        _509 = 0.0f;
    } else {
        _509 = length_sign * 0.5f;
    }
    float2 pos_n;
    pos_n.x = pos.x + _509;
    float _521;
    if (horz_span) {
        _521 = length_sign * 0.5f;
    } else {
        _521 = 0.0f;
    }
    pos_n.y = pos.y + _521;
    gradient_n *= 0.25f;
    float2 pos_p = pos_n;
    float2 _536;
    if (horz_span) {
        _536 = float2(rcp_frame.x, 0.0f);
    } else {
        _536 = float2(0.0f, rcp_frame.y);
    }
    float2 off_np    = _536;
    float luma_end_n = luma_n;
    float luma_end_p = luma_n;
    bool done_n      = false;
    bool done_p      = false;
    pos_n += (off_np * (-1.0f).xx);
    pos_p += (off_np * 1.0f.xx);
    for (int i = 0; i < 32; i++) {
        if (!done_n) {
            float4 param_36 = tex.SampleLevel(_tex_sampler, pos_n, 0.0f);
            luma_end_n      = fxaa_luma_better(param_36);
        }
        if (!done_p) {
            float4 param_37 = tex.SampleLevel(_tex_sampler, pos_p, 0.0f);
            luma_end_p      = fxaa_luma_better(param_37);
        }
        bool _601;
        if (!done_n) {
            _601 = abs(luma_end_n - luma_n) >= gradient_n;
        } else {
            _601 = done_n;
        }
        done_n = _601;
        bool _612;
        if (!done_p) {
            _612 = abs(luma_end_p - luma_n) >= gradient_n;
        } else {
            _612 = done_p;
        }
        done_p = _612;
        if (done_n && done_p) break;
        if (!done_n) {
            pos_n -= off_np;
        }
        if (!done_p) {
            pos_p += off_np;
        }
    }
    float _637;
    if (horz_span) {
        _637 = pos.x - pos_n.x;
    } else {
        _637 = pos.y - pos_n.y;
    }
    float dst_n = _637;
    float _654;
    if (horz_span) {
        _654 = pos_p.x - pos.x;
    } else {
        _654 = pos_p.y - pos.y;
    }
    float dst_p      = _654;
    bool direction_n = dst_n < dst_p;
    luma_end_n       = direction_n ? luma_end_n : luma_end_p;
    if (((luma_m - luma_n) < 0.0f) == ((luma_end_n - luma_n) < 0.0f)) {
        length_sign = 0.0f;
    }
    float span_length      = dst_p + dst_n;
    dst_n                  = direction_n ? dst_n : dst_p;
    float sub_pixel_offset = (0.5f + (dst_n * ((-1.0f) / span_length))) * length_sign;
    float2 param_38        = float2(pos.x + (horz_span ? 0.0f : sub_pixel_offset), pos.y + (horz_span ? sub_pixel_offset : 0.0f));
    float2 param_39        = tex_size;
    float4 rgb_f           = texture2_d_bilinear(tex, _tex_sampler, param_38, param_39);
    float4 param_40        = rgb_l;
    float4 param_41        = rgb_f;
    float param_42         = blend_l;
    return fxaa_lerp3(param_40, param_41, param_42);
}
[numthreads(16, 16, 1)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    int2 index = int2(dispatch_index.xy);
    float4 color = raytrace_sampler.Load(int3(index, 0));
    if (enable_fxaa != 0u && (asuint(color.w) & 0x80000000u) != 0u) {
        uint width, height;
        raytrace_sampler.GetDimensions(width, height);
        float2 size = float2(width, height);
        color = fxaa_pixel_shader((float2(index) + 0.5f) / size, raytrace_sampler, _raytrace_sampler_sampler, 1.0f / size, size);
    } else {
        color.w = abs(color.w);
    }
    raytrace_image[index] = color;
}
