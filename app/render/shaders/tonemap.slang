/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

static const uint volume_and_particles = 0u;
import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float exposure : packoffset(c0);
    float bloom_intensity : packoffset(c0.y);
    float bloom_radius : packoffset(c0.z);
    uint checkerboard_rendering : packoffset(c0.w);
    float2 camera_pixel_offset : packoffset(c1);
    float2 image_size : packoffset(c1.z);
    int frame_oddness : packoffset(c2);
}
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
    float2 size     = float2(int2(texture_dimensions(tex)));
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
[numthreads(16, 16, 1)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    int2 index             = int2(dispatch_index.xy);
    float4 fluid_color     = raytrace_sampler.Load(int3(index, 0));
    float original_alpha   = fluid_color.w;
    bool _801              = checkerboard_rendering != 0u;
    bool _809;
    if (_801) {
        _809 = (volume_and_particles == 0u);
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
    float3 mapped = saturate(tonemap_uchimura(float4(max(0.f.xxx, fluid_color.rgb) * exposure, 1)).rgb);
    float3 srgb = select(mapped <= .0031308f, mapped * 12.92f, 1.055f * pow(mapped, 1.f / 2.4f) - .055f);
    raytrace_image[index] = float4(srgb, original_alpha);
}
