/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float radius : packoffset(c0);
    float3 occlusion : packoffset(c1);
    float distance_attenuation : packoffset(c1.w);
}
[[vk::binding(0, 0)]]
Texture3D<float4> x_sampler : register(t0, space0);
[[vk::binding(2, 0)]]
Texture3D<float4> x_ext_sampler : register(t2, space0);
[[vk::binding(16, 0)]]
RWTexture3D<float4> x_image : register(u16, space0);
[numthreads(8, 8, 8)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    int3 index             = int3(dispatch_index);
    int sample_radius      = int(round(radius));
    float total_weight     = 0.0f;
    float3 emissive        = 0.0f.xxx;
    float3 local_occlusion = occlusion / radius.xxx;
    float accumulated      = 0.0f;
    for (int i = 0; i <= sample_radius; i++) {
        float weight = smoothstep(radius + 1.0f, 0.0f, float(abs(i))) * radius;
        total_weight += weight;
        float4 sample_value = x_sampler.Load(int4(index + int3(0, 0, i), 0));
        accumulated         = (accumulated * distance_attenuation) + sample_value.x;
        emissive += ((sample_value.yzw * weight) * exp(local_occlusion * (-accumulated)));
    }
    accumulated = 0.0f;
    for (int i = 1; i <= sample_radius; i++) {
        float weight = smoothstep(radius + 1.0f, 0.0f, float(abs(i))) * radius;
        total_weight += weight;
        float4 sample_value = x_sampler.Load(int4(index + int3(0, 0, -i), 0));
        accumulated         = (accumulated * distance_attenuation) + sample_value.x;
        emissive += ((sample_value.yzw * weight) * exp(local_occlusion * (-accumulated)));
    }
    emissive /= total_weight.xxx;
    float density  = x_ext_sampler.Load(int4(index, 0)).x;
    x_image[index] = float4(density, emissive);
}
