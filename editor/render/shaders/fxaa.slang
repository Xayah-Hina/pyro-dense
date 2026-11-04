import math;

[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0)
{
    uint enable_fxaa : packoffset(c0);
    uint enable_fxaa_export : packoffset(c0.y);
    uint force_fxaa_always : packoffset(c0.z);
    float upscale : packoffset(c0.w);
    uint sdf_raster : packoffset(c1);
};

[[vk::binding(0, 0)]]
Texture2D<float4> raytrace_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _raytrace_sampler_sampler : register(s0, space0);
[[vk::binding(1, 0)]]
Texture2D<float4> sdf_sampler : register(t1, space0);

[[vk::binding(2, 0)]]
Texture2D<float4> sdf_raster_sampler : register(t2, space0);

[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);

static uint3 dispatch_index;
struct ComputeInput
{
    uint3 dispatch_index : SV_DispatchThreadID;
};

uint2 texture_size(Texture2D<float4> tex, uint level, out uint param)
{
    uint2 ret;
    tex.GetDimensions(level, ret.x, ret.y, param);
    return ret;
}

float fxaa_luma_better(float4 rgba)
{
    return dot_native(rgba.xyz, float3(0.298999995f, 0.587000012f, 0.114f)) * 2.96321082f;
}

float4 fxaa_tex_off(Texture2D<float4> tex, SamplerState _tex_sampler, float2 pos, int2 off, float2 rcp_frame)
{
    float x = pos.x + (float(off.x) * rcp_frame.x);
    float y = pos.y + (float(off.y) * rcp_frame.y);
    float4 res = tex.SampleLevel(_tex_sampler, float2(x, y), 0.0f);
    res.w = abs(res.w);
    return res;
}

float4 texture2_d_bilinear(Texture2D<float4> tex, SamplerState _tex_sampler, float2 tex_coord, float2 tex_size)
{
    float2 unit_texel = 1.0f.xx / tex_size;
    float2 unnorm_tex_coord = (tex_coord * tex_size) - 0.5f.xx;
    float2 f = frac(unnorm_tex_coord);
    float2 snap_tex_coord = (floor(unnorm_tex_coord) + 0.5f.xx) / tex_size;
    float4 s1 = tex.SampleLevel(_tex_sampler, snap_tex_coord, 0.0f);
    float4 s2 = tex.SampleLevel(_tex_sampler, snap_tex_coord + float2(unit_texel.x, 0.0f), 0.0f);
    float4 s3 = tex.SampleLevel(_tex_sampler, snap_tex_coord + float2(0.0f, unit_texel.y), 0.0f);
    float4 s4 = tex.SampleLevel(_tex_sampler, snap_tex_coord + unit_texel, 0.0f);
    s1.w = abs(s1.w);
    s2.w = abs(s2.w);
    s3.w = abs(s3.w);
    s4.w = abs(s4.w);
    float4 res = lerp(lerp(s1, s2, f.x.xxxx), lerp(s3, s4, f.x.xxxx), f.y.xxxx);
    return res;
}

float4 fxaa_lerp3(float4 a, float4 b, float amount_of_a)
{
    return ((-amount_of_a).xxxx * b) + ((a * amount_of_a.xxxx) + b);
}

float4 fxaa_pixel_shader(float2 pos, Texture2D<float4> tex, SamplerState _tex_sampler, float2 rcp_frame, float2 tex_size)
{
    float2 param = pos;
    int2 param_1 = int2(0, -1);
    float2 param_2 = rcp_frame;
    float4 rgb_n = fxaa_tex_off(tex, _tex_sampler, param, param_1, param_2);
    float2 param_3 = pos;
    int2 param_4 = int2(-1, 0);
    float2 param_5 = rcp_frame;
    float4 rgb_w = fxaa_tex_off(tex, _tex_sampler, param_3, param_4, param_5);
    float2 param_6 = pos;
    int2 param_7 = int2(0, 0);
    float2 param_8 = rcp_frame;
    float4 rgb_m = fxaa_tex_off(tex, _tex_sampler, param_6, param_7, param_8);
    float2 param_9 = pos;
    int2 param_10 = int2(1, 0);
    float2 param_11 = rcp_frame;
    float4 rgb_e = fxaa_tex_off(tex, _tex_sampler, param_9, param_10, param_11);
    float2 param_12 = pos;
    int2 param_13 = int2(0, 1);
    float2 param_14 = rcp_frame;
    float4 rgb_s = fxaa_tex_off(tex, _tex_sampler, param_12, param_13, param_14);
    float4 param_15 = rgb_n;
    float luma_n = fxaa_luma_better(param_15);
    float4 param_16 = rgb_w;
    float luma_w = fxaa_luma_better(param_16);
    float4 param_17 = rgb_m;
    float luma_m = fxaa_luma_better(param_17);
    float4 param_18 = rgb_e;
    float luma_e = fxaa_luma_better(param_18);
    float4 param_19 = rgb_s;
    float luma_s = fxaa_luma_better(param_19);
    float range_min = min(luma_m, min(min(luma_n, luma_w), min(luma_s, luma_e)));
    float range_max = max(luma_m, max(max(luma_n, luma_w), max(luma_s, luma_e)));
    float range = range_max - range_min;
    if (range < max(0.015625f, range_max * 0.015625f))
    {
        return rgb_m;
    }
    float4 rgb_l = (((rgb_n + rgb_w) + rgb_m) + rgb_e) + rgb_s;
    float luma_l = (((luma_n + luma_w) + luma_e) + luma_s) * 0.25f;
    float range_l = abs(luma_l - luma_m);
    float blend_l = max(0.0f, (range_l / range) - 0.25f) * 1.33333337f;
    blend_l = min(0.75f, blend_l);
    float2 param_20 = pos;
    int2 param_21 = int2(-1, -1);
    float2 param_22 = rcp_frame;
    float4 rgb_nw = fxaa_tex_off(tex, _tex_sampler, param_20, param_21, param_22);
    float2 param_23 = pos;
    int2 param_24 = int2(1, -1);
    float2 param_25 = rcp_frame;
    float4 rgb_ne = fxaa_tex_off(tex, _tex_sampler, param_23, param_24, param_25);
    float2 param_26 = pos;
    int2 param_27 = int2(-1, 1);
    float2 param_28 = rcp_frame;
    float4 rgb_sw = fxaa_tex_off(tex, _tex_sampler, param_26, param_27, param_28);
    float2 param_29 = pos;
    int2 param_30 = int2(1, 1);
    float2 param_31 = rcp_frame;
    float4 rgb_se = fxaa_tex_off(tex, _tex_sampler, param_29, param_30, param_31);
    rgb_l += (((rgb_nw + rgb_ne) + rgb_sw) + rgb_se);
    rgb_l *= 0.111111112f.xxxx;
    float4 param_32 = rgb_nw;
    float luma_nw = fxaa_luma_better(param_32);
    float4 param_33 = rgb_ne;
    float luma_ne = fxaa_luma_better(param_33);
    float4 param_34 = rgb_sw;
    float luma_sw = fxaa_luma_better(param_34);
    float4 param_35 = rgb_se;
    float luma_se = fxaa_luma_better(param_35);
    float edge_vert = (abs(((0.25f * luma_nw) + ((-0.5f) * luma_n)) + (0.25f * luma_ne)) + abs(((0.5f * luma_w) + ((-1.0f) * luma_m)) + (0.5f * luma_e))) + abs(((0.25f * luma_sw) + ((-0.5f) * luma_s)) + (0.25f * luma_se));
    float edge_horz = (abs(((0.25f * luma_nw) + ((-0.5f) * luma_w)) + (0.25f * luma_sw)) + abs(((0.5f * luma_n) + ((-1.0f) * luma_m)) + (0.5f * luma_s))) + abs(((0.25f * luma_ne) + ((-0.5f) * luma_e)) + (0.25f * luma_se));
    bool horz_span = edge_horz >= edge_vert;
    float _460;
    if (horz_span)
    {
        _460 = -rcp_frame.y;
    }
    else
    {
        _460 = -rcp_frame.x;
    }
    float length_sign = _460;
    if (!horz_span)
    {
        luma_n = luma_w;
        luma_s = luma_e;
    }
    float gradient_n = abs(luma_n - luma_m);
    float gradient_s = abs(luma_s - luma_m);
    luma_n = (luma_n + luma_m) * 0.5f;
    luma_s = (luma_s + luma_m) * 0.5f;
    if (gradient_n < gradient_s)
    {
        luma_n = luma_s;
        luma_n = luma_s;
        gradient_n = gradient_s;
        length_sign *= (-1.0f);
    }
    float _509;
    if (horz_span)
    {
        _509 = 0.0f;
    }
    else
    {
        _509 = length_sign * 0.5f;
    }
    float2 pos_n;
    pos_n.x = pos.x + _509;
    float _521;
    if (horz_span)
    {
        _521 = length_sign * 0.5f;
    }
    else
    {
        _521 = 0.0f;
    }
    pos_n.y = pos.y + _521;
    gradient_n *= 0.25f;
    float2 pos_p = pos_n;
    float2 _536;
    if (horz_span)
    {
        _536 = float2(rcp_frame.x, 0.0f);
    }
    else
    {
        _536 = float2(0.0f, rcp_frame.y);
    }
    float2 off_np = _536;
    float luma_end_n = luma_n;
    float luma_end_p = luma_n;
    bool done_n = false;
    bool done_p = false;
    pos_n += (off_np * (-1.0f).xx);
    pos_p += (off_np * 1.0f.xx);
    for (int i = 0; i < 32; i++)
    {
        if (!done_n)
        {
            float4 param_36 = tex.SampleLevel(_tex_sampler, pos_n, 0.0f);
            luma_end_n = fxaa_luma_better(param_36);
        }
        if (!done_p)
        {
            float4 param_37 = tex.SampleLevel(_tex_sampler, pos_p, 0.0f);
            luma_end_p = fxaa_luma_better(param_37);
        }
        bool _601;
        if (!done_n)
        {
            _601 = abs(luma_end_n - luma_n) >= gradient_n;
        }
        else
        {
            _601 = done_n;
        }
        done_n = _601;
        bool _612;
        if (!done_p)
        {
            _612 = abs(luma_end_p - luma_n) >= gradient_n;
        }
        else
        {
            _612 = done_p;
        }
        done_p = _612;
        if (done_n && done_p)
        {
            break;
        }
        if (!done_n)
        {
            pos_n -= off_np;
        }
        if (!done_p)
        {
            pos_p += off_np;
        }
    }
    float _637;
    if (horz_span)
    {
        _637 = pos.x - pos_n.x;
    }
    else
    {
        _637 = pos.y - pos_n.y;
    }
    float dst_n = _637;
    float _654;
    if (horz_span)
    {
        _654 = pos_p.x - pos.x;
    }
    else
    {
        _654 = pos_p.y - pos.y;
    }
    float dst_p = _654;
    bool direction_n = dst_n < dst_p;
    luma_end_n = direction_n ? luma_end_n : luma_end_p;
    if (((luma_m - luma_n) < 0.0f) == ((luma_end_n - luma_n) < 0.0f))
    {
        length_sign = 0.0f;
    }
    float span_length = dst_p + dst_n;
    dst_n = direction_n ? dst_n : dst_p;
    float sub_pixel_offset = (0.5f + (dst_n * ((-1.0f) / span_length))) * length_sign;
    float2 param_38 = float2(pos.x + (horz_span ? 0.0f : sub_pixel_offset), pos.y + (horz_span ? sub_pixel_offset : 0.0f));
    float2 param_39 = tex_size;
    float4 rgb_f = texture2_d_bilinear(tex, _tex_sampler, param_38, param_39);
    float4 param_40 = rgb_l;
    float4 param_41 = rgb_f;
    float param_42 = blend_l;
    return fxaa_lerp3(param_40, param_41, param_42);
}

void comp_main()
{
    int2 index = int2(dispatch_index.xy);
    float4 fluid_color;
    if (enable_fxaa != 0u)
    {
        uint _752_dummy_parameter;
        float2 tex_size = float2(int2(texture_size(raytrace_sampler, uint(0), _752_dummy_parameter)));
        int2 tex_size_i = int2(tex_size);
        float luma_range = 0.0f;
        if (enable_fxaa_export != 0u)
        {
            float alpha = raytrace_sampler.Load(int3(index, 0)).w;
            luma_range = ((asint(alpha) & int(0x80000000)) != 0) ? 0.3125f : 0.0f;
        }
        else
        {
            int2 index0 = clamp(index + int2(0, -1), int2(0, 0), tex_size_i);
            int2 index1 = clamp(index + int2(0, 1), int2(0, 0), tex_size_i);
            int2 index2 = clamp(index + int2(-1, 0), int2(0, 0), tex_size_i);
            int2 index3 = clamp(index + int2(1, 0), int2(0, 0), tex_size_i);
            float4 sdf_m = sdf_sampler.Load(int3(index, 0));
            float4 sdf0 = sdf_sampler.Load(int3(index0, 0));
            float4 sdf1 = sdf_sampler.Load(int3(index1, 0));
            float4 sdf2 = sdf_sampler.Load(int3(index2, 0));
            float4 sdf3 = sdf_sampler.Load(int3(index3, 0));
            bool _828 = sdf_m.w < 10000.0f;
            bool _835;
            if (!_828)
            {
                _835 = sdf0.w < 10000.0f;
            }
            else
            {
                _835 = _828;
            }
            bool _842;
            if (!_835)
            {
                _842 = sdf1.w < 10000.0f;
            }
            else
            {
                _842 = _835;
            }
            bool _849;
            if (!_842)
            {
                _849 = sdf2.w < 10000.0f;
            }
            else
            {
                _849 = _842;
            }
            bool _856;
            if (!_849)
            {
                _856 = sdf3.w < 10000.0f;
            }
            else
            {
                _856 = _849;
            }
            bool any_sdf = _856;
            bool _860 = sdf_m.w >= 10000.0f;
            bool _867;
            if (!_860)
            {
                _867 = sdf0.w >= 10000.0f;
            }
            else
            {
                _867 = _860;
            }
            bool _874;
            if (!_867)
            {
                _874 = sdf1.w >= 10000.0f;
            }
            else
            {
                _874 = _867;
            }
            bool _881;
            if (!_874)
            {
                _881 = sdf2.w >= 10000.0f;
            }
            else
            {
                _881 = _874;
            }
            bool _888;
            if (!_881)
            {
                _888 = sdf3.w >= 10000.0f;
            }
            else
            {
                _888 = _881;
            }
            bool any_nonsdf = _888;
            float sdf_min = min(sdf_m.w, min(sdf0.w, min(sdf1.w, min(sdf2.w, sdf3.w))));
            float sdf_max = max(sdf_m.w, max(sdf0.w, max(sdf1.w, max(sdf2.w, sdf3.w))));
            bool _921;
            if (any_nonsdf)
            {
                _921 = false;
            }
            else
            {
                _921 = (sdf_max - sdf_min) > 20.0f;
            }
            bool any_large_sdf_changes = _921;
            float4 param = sdf_m;
            float luma_m = fxaa_luma_better(param);
            float4 param_1 = sdf0;
            float luma0 = fxaa_luma_better(param_1);
            float4 param_2 = sdf1;
            float luma1 = fxaa_luma_better(param_2);
            float4 param_3 = sdf2;
            float luma2 = fxaa_luma_better(param_3);
            float4 param_4 = sdf3;
            float luma3 = fxaa_luma_better(param_4);
            float min_luma = min(luma_m, min(luma0, min(luma1, min(luma2, luma3))));
            float max_luma = max(luma_m, max(luma0, max(luma1, max(luma2, luma3))));
            float _972;
            if (any_sdf)
            {
                _972 = max_luma - min_luma;
            }
            else
            {
                _972 = 0.0f;
            }
            luma_range = _972;
            luma_range = ((any_sdf && any_nonsdf) || any_large_sdf_changes) ? 1.5625f : luma_range;
        }
        float luma_raster_range = 0.0f;
        bool any_sdf_raster = false;
        bool any_nonsdf_raster = false;
        if (sdf_raster != 0u)
        {
            int2 index0_1 = clamp(index + int2(0, -3), int2(0, 0), tex_size_i);
            int2 index1_1 = clamp(index + int2(0, 3), int2(0, 0), tex_size_i);
            int2 index2_1 = clamp(index + int2(-3, 0), int2(0, 0), tex_size_i);
            int2 index3_1 = clamp(index + int2(3, 0), int2(0, 0), tex_size_i);
            float4 sdf_raster_m = sdf_raster_sampler.Load(int3(index * int(upscale).xx, 0));
            float4 sdf_raster0 = sdf_raster_sampler.Load(int3(index0_1 * int(upscale).xx, 0));
            float4 sdf_raster1 = sdf_raster_sampler.Load(int3(index1_1 * int(upscale).xx, 0));
            float4 sdf_raster2 = sdf_raster_sampler.Load(int3(index2_1 * int(upscale).xx, 0));
            float4 sdf_raster3 = sdf_raster_sampler.Load(int3(index3_1 * int(upscale).xx, 0));
            bool _1078 = sdf_raster_m.w != 0.0f;
            bool _1085;
            if (!_1078)
            {
                _1085 = sdf_raster0.w != 0.0f;
            }
            else
            {
                _1085 = _1078;
            }
            bool _1092;
            if (!_1085)
            {
                _1092 = sdf_raster1.w != 0.0f;
            }
            else
            {
                _1092 = _1085;
            }
            bool _1099;
            if (!_1092)
            {
                _1099 = sdf_raster2.w != 0.0f;
            }
            else
            {
                _1099 = _1092;
            }
            bool _1106;
            if (!_1099)
            {
                _1106 = sdf_raster3.w != 0.0f;
            }
            else
            {
                _1106 = _1099;
            }
            any_sdf_raster = _1106;
            bool _1109 = sdf_raster_m.w == 0.0f;
            bool _1116;
            if (!_1109)
            {
                _1116 = sdf_raster0.w == 0.0f;
            }
            else
            {
                _1116 = _1109;
            }
            bool _1123;
            if (!_1116)
            {
                _1123 = sdf_raster1.w == 0.0f;
            }
            else
            {
                _1123 = _1116;
            }
            bool _1130;
            if (!_1123)
            {
                _1130 = sdf_raster2.w == 0.0f;
            }
            else
            {
                _1130 = _1123;
            }
            bool _1137;
            if (!_1130)
            {
                _1137 = sdf_raster3.w == 0.0f;
            }
            else
            {
                _1137 = _1130;
            }
            any_nonsdf_raster = _1137;
            float min_luma_raster = 1e+09f;
            float max_luma_raster = 0.0f;
            if (sdf_raster_m.w != 1.0f)
            {
                float4 param_5 = sdf_raster_m;
                float luma = fxaa_luma_better(param_5);
                min_luma_raster = min(min_luma_raster, luma);
                max_luma_raster = max(max_luma_raster, luma);
            }
            if (sdf_raster0.w != 1.0f)
            {
                float4 param_6 = sdf_raster0;
                float luma_1 = fxaa_luma_better(param_6);
                min_luma_raster = min(min_luma_raster, luma_1);
                max_luma_raster = max(max_luma_raster, luma_1);
            }
            if (sdf_raster1.w != 1.0f)
            {
                float4 param_7 = sdf_raster1;
                float luma_2 = fxaa_luma_better(param_7);
                min_luma_raster = min(min_luma_raster, luma_2);
                max_luma_raster = max(max_luma_raster, luma_2);
            }
            if (sdf_raster2.w != 1.0f)
            {
                float4 param_8 = sdf_raster2;
                float luma_3 = fxaa_luma_better(param_8);
                min_luma_raster = min(min_luma_raster, luma_3);
                max_luma_raster = max(max_luma_raster, luma_3);
            }
            if (sdf_raster3.w != 1.0f)
            {
                float4 param_9 = sdf_raster3;
                float luma_4 = fxaa_luma_better(param_9);
                min_luma_raster = min(min_luma_raster, luma_4);
                max_luma_raster = max(max_luma_raster, luma_4);
            }
            float _1217;
            if (any_sdf_raster)
            {
                _1217 = max_luma_raster - min_luma_raster;
            }
            else
            {
                _1217 = 0.0f;
            }
            luma_raster_range = _1217;
        }
        float sdf_depth_range_final = max(step(0.15625f, luma_range), step(0.15625f, luma_raster_range));
        sdf_depth_range_final = (any_sdf_raster && any_nonsdf_raster) ? 1.0f : sdf_depth_range_final;
        if ((sdf_depth_range_final != 0.0f) || (force_fxaa_always != 0u))
        {
            float2 param_10 = (float2(index) + 0.5f.xx) / tex_size;
            float2 param_11 = float2(1.0f / tex_size.x, 1.0f / tex_size.y);
            float2 param_12 = tex_size;
            fluid_color = fxaa_pixel_shader(param_10, raytrace_sampler, _raytrace_sampler_sampler, param_11, param_12);
        }
        else
        {
            fluid_color = raytrace_sampler.Load(int3(index, 0));
            fluid_color.w = abs(fluid_color.w);
        }
    }
    else
    {
        fluid_color = raytrace_sampler.Load(int3(index, 0));
        fluid_color.w = abs(fluid_color.w);
    }
    raytrace_image[index] = fluid_color;
}

[numthreads(16, 16, 1)]
void main(ComputeInput stage_input)
{
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
