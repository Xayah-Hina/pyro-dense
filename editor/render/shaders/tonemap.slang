/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

static const uint volume_and_particles = 0u;
import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    int hdr_tonemapping_mode : packoffset(c0);
    float exposure : packoffset(c0.y);
    float real_gamma : packoffset(c0.z);
    float color_vibrance : packoffset(c0.w);
    uint checkerboard_rendering : packoffset(c1);
    float bloom_intensity : packoffset(c1.y);
    float bloom_radius : packoffset(c1.z);
    float brightness : packoffset(c1.w);
    float contrast : packoffset(c2);
    float saturation : packoffset(c2.y);
    int frame_oddness : packoffset(c2.z);
    float2 camera_pixel_offset : packoffset(c3);
    float2 image_size : packoffset(c3.z);
};
[[vk::binding(0, 0)]]
Texture2D<float4> raytrace_sampler : register(t0, space0);
[[vk::binding(1, 0)]]
Texture2D<float4> bloom_sampler0 : register(t1, space0);
[[vk::binding(33, 0)]]
SamplerState _bloom_sampler0_sampler : register(s1, space0);
[[vk::binding(2, 0)]]
Texture2D<float4> bloom_sampler1 : register(t2, space0);
[[vk::binding(34, 0)]]
SamplerState _bloom_sampler1_sampler : register(s2, space0);
[[vk::binding(3, 0)]]
Texture2D<float4> bloom_sampler2 : register(t3, space0);
[[vk::binding(35, 0)]]
SamplerState _bloom_sampler2_sampler : register(s3, space0);
[[vk::binding(4, 0)]]
Texture2D<float4> bloom_sampler3 : register(t4, space0);
[[vk::binding(36, 0)]]
SamplerState _bloom_sampler3_sampler : register(s4, space0);
[[vk::binding(5, 0)]]
Texture2D<float4> bloom_sampler4 : register(t5, space0);
[[vk::binding(37, 0)]]
SamplerState _bloom_sampler4_sampler : register(s5, space0);
[[vk::binding(6, 0)]]
Texture2D<float4> bloom_sampler5 : register(t6, space0);
[[vk::binding(38, 0)]]
SamplerState _bloom_sampler5_sampler : register(s6, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
uint2 texture_size(Texture2D<float4> tex, uint level, out uint param) {
    uint2 ret;
    tex.GetDimensions(level, ret.x, ret.y, param);
    return ret;
}
float4 cubic(float v) {
    float4 n = float4(1.0f, 2.0f, 3.0f, 4.0f) - v.xxxx;
    float4 s = (n * n) * n;
    float x  = s.x;
    float y  = s.y - (4.0f * s.x);
    float z  = (s.z - (4.0f * s.y)) + (6.0f * s.x);
    float w  = ((6.0f - x) - y) - z;
    return float4(x, y, z, w) * 0.166666672f;
}
float4 get_bloom(Texture2D<float4> tex, SamplerState _tex_sampler, inout float2 p) {
    uint _654_dummy_parameter;
    float2 size     = float2(int2(texture_size(tex, uint(0), _654_dummy_parameter)));
    float2 inv_size = 1.0f.xx / size;
    p *= size;
    float2 fxy = frac(p);
    p -= fxy;
    float param   = fxy.x;
    float4 xcubic = cubic(param);
    float param_1 = fxy.y;
    float4 ycubic = cubic(param_1);
    float4 c      = p.xxyy + float4(-0.5f, 1.5f, -0.5f, 1.5f);
    float4 s      = float4(xcubic.xz + xcubic.yw, ycubic.xz + ycubic.yw);
    float4 offset = c + (float4(xcubic.yw, ycubic.yw) / s);
    offset *= inv_size.xxyy;
    float4 sample0 = tex.SampleLevel(_tex_sampler, offset.xz, 0.0f);
    float4 sample1 = tex.SampleLevel(_tex_sampler, offset.yz, 0.0f);
    float4 sample2 = tex.SampleLevel(_tex_sampler, offset.xw, 0.0f);
    float4 sample3 = tex.SampleLevel(_tex_sampler, offset.yw, 0.0f);
    float sx       = s.x / (s.x + s.y);
    float sy       = s.z / (s.z + s.w);
    return lerp(lerp(sample3, sample2, sx.xxxx), lerp(sample1, sample0, sx.xxxx), sy.xxxx);
}
float4 tonemap_aces_cheap(float4 hdr_rgba) {
    float3 rgb  = hdr_rgba.xyz;
    float alpha = hdr_rgba.w;
    rgb         = max(0.00100000005f.xxx, rgb);
    rgb         = clamp((rgb * ((rgb * 2.50999999f) + 0.0299999993f.xxx)) / ((rgb * ((rgb * 2.43000007f) + 0.589999974f.xxx)) + 0.140000001f.xxx), 0.0f.xxx, 1.0f.xxx);
    return float4(rgb, alpha);
}
float4 tonemap_hable(float4 x) {
    float3 overexposure = max(0.00100000005f.xxx, x.xyz);
    return float4((((overexposure * ((overexposure * 0.150000006f) + 0.0500000007f.xxx)) + 0.00400000019f.xxx) / ((overexposure * ((overexposure * 0.150000006f) + 0.5f.xxx)) + 0.0599999987f.xxx)) - 0.0666666701f.xxx, x.w);
}
float4 tonemap_reinhard(float4 x) {
    float3 overexposure = max(0.00100000005f.xxx, x.xyz);
    return float4(overexposure / max(0.00999999978f.xxx, 1.0f.xxx + overexposure), x.w);
}
float4 tonemap_reinhard2(float4 x) {
    float3 overexposure = max(0.00100000005f.xxx, x.xyz);
    return float4((overexposure * (1.0f.xxx + (overexposure / 16.0f.xxx))) / max(0.00999999978f.xxx, 1.0f.xxx + overexposure), x.w);
}
float4 tonemap_reinhard_jodie(float4 x) {
    float l   = dot_native(float3(0.298999995f, 0.587000012f, 0.114f), x.xyz);
    float3 tv = x.xyz / (1.0f.xxx + x.xyz);
    return float4(lerp(x.xyz / (1.0f + l).xxx, tv, tv), x.w);
}
float4 tonemap_hejl_burgess(float4 x) {
    float4 vh = float4(x.xyz * 2.5f, 1.0f);
    float4 va = (vh * 1.42499995f) + 0.0500000007f.xxxx;
    float4 vf = (((vh * va) + 0.00400000019f.xxxx) / ((vh * (va + 0.550000012f.xxxx)) + 0.0491000004f.xxxx)) - 0.0820999965f.xxxx;
    return float4(vf.xyz / vf.www, x.w);
}
float4 tonemap_uchimura(float4 x) {
    float3 overexposure = max(0.0f.xxx, x.xyz);
    float3 w0           = 1.0f.xxx - smoothstep(0.0f.xxx, 0.400000006f.xxx, overexposure);
    float3 w2           = step(0.54400003f.xxx, overexposure);
    float3 w1           = (1.0f.xxx - w0) - w2;
    float3 t            = (0.400000006f.xxx * pow(overexposure / 0.400000006f.xxx, 1.33000004f.xxx)) + 0.0f.xxx;
    float3 s            = 1.0f.xxx - (0.456f.xxx * exp((-2.19298244f).xxx * (overexposure - 0.54400003f.xxx)));
    float3 l            = 0.400000006f.xxx + (1.0f.xxx * (overexposure - 0.400000006f.xxx));
    return float4(((t * w0) + (l * w1)) + (s * w2), x.w);
}
float4 tonemap_lottes(float4 x) {
    float3 overexposure = max(0.0f.xxx, x.xyz);
    return float4(pow(overexposure, 1.60000002f.xxx) / ((pow(overexposure, 1.5632f.xxx) * 1.07303977f) + 0.16741994f.xxx), x.w);
}
float3 mul(float3x3 m, float3 v) {
    float x = ((m[0].x * v.x) + (m[0].y * v.y)) + (m[0].z * v.z);
    float y = ((m[1].x * v.y) + (m[1].y * v.y)) + (m[1].z * v.z);
    float z = ((m[2].x * v.y) + (m[2].y * v.y)) + (m[2].z * v.z);
    return float3(x, y, z);
}
float3 rtt_and_odt_fit(float3 v) {
    float3 a = (v * (v + 0.0245785993f.xxx)) - 9.05370034e-05f.xxx;
    float3 b = (v * ((v * 0.983729005f) + 0.432951003f.xxx)) + 0.238080993f.xxx;
    return a / b;
}
float4 tonemap_aces_fitted(float4 x) {
    float3x3 param   = float3x3(float3(0.597190022f, 0.354579985f, 0.0482299998f), float3(0.0759999976f, 0.908339977f, 0.0156599991f), float3(0.0284000002f, 0.133829996f, 0.837769985f));
    float3 param_1   = x.xyz;
    float3 v         = mul(param, param_1);
    float3 param_2   = v;
    v                = rtt_and_odt_fit(param_2);
    float3x3 param_3 = float3x3(float3(1.60475004f, -0.531080008f, -0.0736699998f), float3(-0.102080002f, 1.10812998f, -0.00604999997f), float3(-0.00326999999f, -0.0727600008f, 1.07602f));
    float3 param_4   = v;
    return float4(mul(param_3, param_4), x.w);
}
float4 do_tonemap(float4 color, int hdr_tonemapping_mode) {
    switch (hdr_tonemapping_mode) {
    case 0:
        {
            return clamp(color * float4(0.100000001f, 0.100000001f, 0.100000001f, 1.0f), 0.0f.xxxx, 1.0f.xxxx);
        }
    case 1:
        {
            float4 param = color * float4(0.100000001f, 0.100000001f, 0.100000001f, 1.0f);
            return tonemap_aces_cheap(param);
        }
    case 2:
        {
            float4 param_1 = color * float4(0.400000006f, 0.400000006f, 0.400000006f, 1.0f);
            return tonemap_hable(param_1);
        }
    case 3:
        {
            float4 param_2 = color * float4(0.200000003f, 0.200000003f, 0.200000003f, 1.0f);
            return tonemap_reinhard(param_2);
        }
    case 4:
        {
            float4 param_3 = color * float4(0.200000003f, 0.200000003f, 0.200000003f, 1.0f);
            return tonemap_reinhard2(param_3);
        }
    case 5:
        {
            float4 param_4 = color * float4(0.200000003f, 0.200000003f, 0.200000003f, 1.0f);
            return tonemap_reinhard_jodie(param_4);
        }
    case 6:
        {
            float4 param_5 = color * float4(0.0299999993f, 0.0299999993f, 0.0299999993f, 1.0f);
            return tonemap_hejl_burgess(param_5);
        }
    case 7:
        {
            float4 param_6 = color * float4(0.200000003f, 0.200000003f, 0.200000003f, 1.0f);
            return tonemap_uchimura(param_6);
        }
    case 8:
        {
            float4 param_7 = color * float4(0.100000001f, 0.100000001f, 0.100000001f, 1.0f);
            return tonemap_lottes(param_7);
        }
    case 9:
        {
            float4 param_8 = color * float4(0.200000003f, 0.200000003f, 0.200000003f, 1.0f);
            return tonemap_aces_fitted(param_8);
        }
    default:
        {
            return color;
        }
    }
}
float4 apply_gamma(float4 color, float gamma) { return float4(pow(color.xyz, 1.0f.xxx / gamma.xxx), 1.0f); }
void comp_main() {
    int2 index             = int2(dispatch_index.xy);
    float4 fluid_color     = raytrace_sampler.Load(int3(index, 0));
    float original_alpha   = fluid_color.w;
    float4 fluid_color_1_1 = fluid_color;
    bool _801              = checkerboard_rendering != 0u;
    bool _809;
    if (_801) {
        _809 = !(volume_and_particles != 0u);
    } else {
        _809 = _801;
    }
    if (_809) {
        float4 fluid_color_0_1  = raytrace_sampler.Load(int3(index, 0), int2(-1, 0));
        float4 fluid_color_1_0  = raytrace_sampler.Load(int3(index, 0), int2(0, -1));
        float4 fluid_color_2_1  = raytrace_sampler.Load(int3(index, 0), int2(1, 0));
        float4 fluid_color_1_2  = raytrace_sampler.Load(int3(index, 0), int2(0, 1));
        float4 fluid_colormix   = (((fluid_color_2_1 + fluid_color_1_2) + fluid_color_0_1) + fluid_color_1_0) * 0.25f;
        float4 delta_mix        = ((abs(fluid_color_2_1 - fluid_colormix) + abs(fluid_color_1_2 - fluid_colormix)) + abs(fluid_color_0_1 - fluid_colormix)) + abs(fluid_color_1_0 - fluid_colormix);
        float4 previous_color   = fluid_color;
        float4 delta_prev       = ((abs(fluid_color_2_1 - previous_color) + abs(fluid_color_1_2 - previous_color)) + abs(fluid_color_0_1 - previous_color)) + abs(fluid_color_1_0 - previous_color);
        float delta_mix_weight  = dot_native(float3(0.298999995f, 0.587000012f, 0.114f), delta_mix.xyz);
        float delta_prev_weight = dot_native(float3(0.298999995f, 0.587000012f, 0.114f), delta_prev.xyz);
        fluid_colormix          = lerp(fluid_colormix, previous_color, step(delta_prev_weight, delta_mix_weight).xxxx);
        float checker           = float(((dispatch_index.y + dispatch_index.x) + uint(frame_oddness)) % 2u);
        fluid_color             = lerp(fluid_color, fluid_colormix, checker.xxxx);
    }
    if (bloom_intensity > 0.0f) {
        float2 uv           = (float2(index) + camera_pixel_offset) / image_size;
        float2 param        = uv;
        float4 _947         = get_bloom(bloom_sampler0, _bloom_sampler0_sampler, param);
        float4 bloom_color0 = _947;
        float2 param_1      = uv;
        float4 _952         = get_bloom(bloom_sampler1, _bloom_sampler1_sampler, param_1);
        float4 bloom_color1 = _952;
        float2 param_2      = uv;
        float4 _957         = get_bloom(bloom_sampler2, _bloom_sampler2_sampler, param_2);
        float4 bloom_color2 = _957;
        float2 param_3      = uv;
        float4 _962         = get_bloom(bloom_sampler3, _bloom_sampler3_sampler, param_3);
        float4 bloom_color3 = _962;
        float2 param_4      = uv;
        float4 _967         = get_bloom(bloom_sampler4, _bloom_sampler4_sampler, param_4);
        float4 bloom_color4 = _967;
        float2 param_5      = uv;
        float4 _972         = get_bloom(bloom_sampler5, _bloom_sampler5_sampler, param_5);
        float4 bloom_color5 = _972;
        float4 bloom_color  = (((((bloom_color0 * 0.100000001f) + ((bloom_color1 * 0.200000003f) * clamp(lerp(0.5f, 1.0f, bloom_radius), 0.0f, 1.0f))) + ((bloom_color2 * 0.300000012f) * clamp(lerp(0.0f, 1.0f, bloom_radius), 0.0f, 1.0f))) + ((bloom_color3 * 0.5f) * clamp(lerp(-0.5f, 1.0f, bloom_radius), 0.0f, 1.0f))) + ((bloom_color4 * 0.699999988f) * clamp(lerp(-1.0f, 1.0f, bloom_radius), 0.0f, 1.0f))) + ((bloom_color5 * 1.0f) * clamp(lerp(-1.5f, 1.0f, bloom_radius), 0.0f, 1.0f));
        fluid_color += ((bloom_color * 0.200000003f) * bloom_intensity);
    }
    float4 _1030    = fluid_color;
    float3 _1032    = _1030.xyz * exposure;
    fluid_color.x   = _1032.x;
    fluid_color.y   = _1032.y;
    fluid_color.z   = _1032.z;
    float4 param_6  = fluid_color;
    int param_7     = hdr_tonemapping_mode;
    fluid_color     = do_tonemap(param_6, param_7);
    float sat       = max(fluid_color.x, max(fluid_color.y, fluid_color.z)) - min(fluid_color.x, min(fluid_color.y, fluid_color.z));
    float luminance = dot_native(float3(0.298999995f, 0.587000012f, 0.114f), fluid_color.xyz);
    float4 _1069    = fluid_color;
    float3 _1083    = lerp(luminance.xxx, _1069.xyz, (1.0f + (color_vibrance * (1.0f - (sign(color_vibrance) * sat)))).xxx);
    fluid_color.x   = _1083.x;
    fluid_color.y   = _1083.y;
    fluid_color.z   = _1083.z;
    float4 _1090    = fluid_color;
    float3 _1092    = clamp(_1090.xyz, 0.0f.xxx, 1.0f.xxx);
    fluid_color.x   = _1092.x;
    fluid_color.y   = _1092.y;
    fluid_color.z   = _1092.z;
    float4 _1099    = fluid_color;
    float3 _1113    = (((_1099.xyz - 0.5f.xxx) * (1.0f + contrast)) + 0.5f.xxx) + brightness.xxx;
    fluid_color.x   = _1113.x;
    fluid_color.y   = _1113.y;
    fluid_color.z   = _1113.z;
    float greyscale = dot_native(float3(0.298999995f, 0.587000012f, 0.114f), fluid_color.xyz);
    float4 _1126    = fluid_color;
    float3 _1134    = max(0.0f.xxx, lerp(greyscale.xxx, _1126.xyz, (saturation + 1.0f).xxx));
    fluid_color.x   = _1134.x;
    fluid_color.y   = _1134.y;
    fluid_color.z   = _1134.z;
    if (real_gamma > 0.0f) {
        float4 param_8 = fluid_color;
        float param_9  = real_gamma;
        fluid_color    = apply_gamma(param_8, param_9);
    }
    fluid_color.w         = original_alpha;
    raytrace_image[index] = fluid_color;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
