/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float radius : packoffset(c0);
    float3 occlusion : packoffset(c1);
    float distance_attenuation : packoffset(c1.w);
};
[[vk::binding(0, 0)]]
Texture3D<float4> x_sampler : register(t0, space0);
[[vk::binding(2, 0)]]
Texture3D<float4> x_ext_sampler : register(t2, space0);
[[vk::binding(16, 0)]]
RWTexture3D<float4> x_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
uint3 texture_size(Texture3D<float4> tex, uint level, out uint param) {
    uint3 ret;
    tex.GetDimensions(level, ret.x, ret.y, ret.z, param);
    return ret;
}
void comp_main() {
    int3 index         = int3(dispatch_index);
    int iradius        = int(round(radius));
    float total_weight = 0.0f;
    float3 emissive    = 0.0f.xxx;
    uint _43_dummy_parameter;
    float3 sampler_size    = 1.0f.xxx / float3(int3(texture_size(x_sampler, uint(0), _43_dummy_parameter)));
    float3 local_occlusion = occlusion / radius.xxx;
    float accumulated      = 0.0f;
    for (int i = 0; i <= iradius; i++) {
        float weight = smoothstep(radius + 1.0f, 0.0f, float(abs(i))) * radius;
        total_weight += weight;
        float4 full_data = x_sampler.Load(int4(index + int3(0, 0, i), 0));
        float density    = full_data.x;
        accumulated      = (accumulated * distance_attenuation) + density;
        emissive += ((full_data.yzw * weight) * exp(local_occlusion * (-accumulated)));
    }
    accumulated = 0.0f;
    for (int i_1 = 1; i_1 <= iradius; i_1++) {
        float weight_1 = smoothstep(radius + 1.0f, 0.0f, float(abs(i_1))) * radius;
        total_weight += weight_1;
        float4 full_data_1 = x_sampler.Load(int4(index + int3(0, 0, -i_1), 0));
        float density_1    = full_data_1.x;
        accumulated        = (accumulated * distance_attenuation) + density_1;
        emissive += ((full_data_1.yzw * weight_1) * exp(local_occlusion * (-accumulated)));
    }
    emissive /= total_weight.xxx;
    float density_2 = x_ext_sampler.Load(int4(index, 0)).x;
    x_image[index]  = float4(density_2, emissive);
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
