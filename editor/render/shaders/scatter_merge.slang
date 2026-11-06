/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(16, 0)]]
RWTexture3D<float4> x_image : register(u16, space0);
[[vk::binding(0, 0)]]
Texture3D<float4> mip0_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _mip0_sampler_sampler : register(s0, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> mip1_sampler : register(t1, space0);
[[vk::binding(33, 0)]]
SamplerState _mip1_sampler_sampler : register(s1, space0);
[[vk::binding(2, 0)]]
Texture3D<float4> mip2_sampler : register(t2, space0);
[[vk::binding(34, 0)]]
SamplerState _mip2_sampler_sampler : register(s2, space0);
[[vk::binding(3, 0)]]
Texture3D<float4> mip3_sampler : register(t3, space0);
[[vk::binding(35, 0)]]
SamplerState _mip3_sampler_sampler : register(s3, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
uint3 image_size(RWTexture3D<float4> tex, out uint param) {
    uint3 ret;
    tex.GetDimensions(ret.x, ret.y, ret.z);
    param = 0u;
    return ret;
}
float4 sample_tricubic(Texture3D<float4> tex, SamplerState _tex_sampler, float3 tex_coord, float3 texture_resolution) {
    float3 inv_pic_size       = 1.0f.xxx / texture_resolution;
    float3 extended_tex_coord = tex_coord * texture_resolution;
    float3 coord_grid         = extended_tex_coord - 0.5f.xxx;
    float3 index              = floor(coord_grid);
    float3 fraction           = coord_grid - index;
    float3 one_frac           = 1.0f.xxx - fraction;
    float3 one_frac2          = one_frac * one_frac;
    float3 fraction2          = fraction * fraction;
    float3 w0                 = (one_frac2 * 0.166666672f) * one_frac;
    float3 w1                 = 0.666666687f.xxx - ((fraction2 * 0.5f) * (2.0f.xxx - fraction));
    float3 w2                 = 0.666666687f.xxx - ((one_frac2 * 0.5f) * (2.0f.xxx - one_frac));
    float3 w3                 = (fraction2 * 0.166666672f) * fraction;
    float3 g0                 = w0 + w1;
    float3 g1                 = w2 + w3;
    float3 h0                 = ((w1 / g0) - 0.5f.xxx) + index;
    float3 h1                 = ((w3 / g1) + 1.5f.xxx) + index;
    float4 tex000             = tex.SampleLevel(_tex_sampler, h0 * inv_pic_size, 0.0f);
    float4 tex111             = tex.SampleLevel(_tex_sampler, h1 * inv_pic_size, 0.0f);
    float4 tex100             = tex.SampleLevel(_tex_sampler, ((h1 * float3(1.0f, 0.0f, 0.0f)) + (h0 * float3(0.0f, 1.0f, 1.0f))) * inv_pic_size, 0.0f);
    float4 tex011             = tex.SampleLevel(_tex_sampler, ((h0 * float3(1.0f, 0.0f, 0.0f)) + (h1 * float3(0.0f, 1.0f, 1.0f))) * inv_pic_size, 0.0f);
    float4 tex010             = tex.SampleLevel(_tex_sampler, ((h0 * float3(1.0f, 0.0f, 1.0f)) + (h1 * float3(0.0f, 1.0f, 0.0f))) * inv_pic_size, 0.0f);
    float4 tex101             = tex.SampleLevel(_tex_sampler, ((h1 * float3(1.0f, 0.0f, 1.0f)) + (h0 * float3(0.0f, 1.0f, 0.0f))) * inv_pic_size, 0.0f);
    float4 tex110             = tex.SampleLevel(_tex_sampler, ((h1 * float3(1.0f, 1.0f, 0.0f)) + (h0 * float3(0.0f, 0.0f, 1.0f))) * inv_pic_size, 0.0f);
    float4 tex001             = tex.SampleLevel(_tex_sampler, ((h0 * float3(1.0f, 1.0f, 0.0f)) + (h1 * float3(0.0f, 0.0f, 1.0f))) * inv_pic_size, 0.0f);
    tex000                    = lerp(tex010, tex000, g0.y.xxxx);
    tex100                    = lerp(tex110, tex100, g0.y.xxxx);
    tex001                    = lerp(tex011, tex001, g0.y.xxxx);
    tex101                    = lerp(tex111, tex101, g0.y.xxxx);
    tex000                    = lerp(tex100, tex000, g0.x.xxxx);
    tex001                    = lerp(tex101, tex001, g0.x.xxxx);
    return lerp(tex001, tex000, g0.z.xxxx);
}
void comp_main() {
    int3 index = int3(dispatch_index);
    uint _251_dummy_parameter;
    int3 image_size  = int3(image_size(x_image, _251_dummy_parameter));
    float density    = mip0_sampler.Load(int4(index, 0)).x;
    float3 uvw       = float3(float(index.x), float(index.y), float(index.z)) / float3(image_size);
    float3 param     = uvw;
    float3 param_1   = float3(image_size);
    float3 emissive0 = sample_tricubic(mip0_sampler, _mip0_sampler_sampler, param, param_1).yzw;
    float3 param_2   = uvw;
    float3 param_3   = float3(image_size / int3(2, 2, 2));
    float3 emissive1 = sample_tricubic(mip1_sampler, _mip1_sampler_sampler, param_2, param_3).yzw;
    float3 param_4   = uvw;
    float3 param_5   = float3(image_size / int3(4, 4, 4));
    float3 emissive2 = sample_tricubic(mip2_sampler, _mip2_sampler_sampler, param_4, param_5).yzw;
    float3 param_6   = uvw;
    float3 param_7   = float3(image_size / int3(8, 8, 8));
    float3 emissive3 = sample_tricubic(mip3_sampler, _mip3_sampler_sampler, param_6, param_7).yzw;
    float3 emissive  = (((emissive0 * 0.400000006f) + (emissive1 * 0.300000012f)) + (emissive2 * 0.200000003f)) + (emissive3 * 0.100000001f);
    x_image[index]   = float4(density, emissive);
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
