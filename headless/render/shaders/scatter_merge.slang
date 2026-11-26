/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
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
uint3 image_size(RWTexture3D<float4> tex, out uint param) {
    uint3 ret;
    tex.GetDimensions(ret.x, ret.y, ret.z);
    param = 0u;
    return ret;
}
[numthreads(8, 8, 8)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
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
