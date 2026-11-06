/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
static const int3 _71[8] = { int3(-1, -1, -1), int3(1, -1, -1), int3(1, 1, -1), int3(-1, 1, -1), int3(-1, -1, 1), int3(1, -1, 1), int3(1, 1, 1), int3(-1, 1, 1) };
[[vk::binding(0, 0)]]
Texture3D<float4> x_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _x_sampler_sampler : register(s0, space0);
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
    int3 index    = int3(dispatch_index);
    float3 sindex = float3(int3(2, 2, 2) * index) + 1.0f.xxx;
    uint _37_dummy_parameter;
    float3 uv                  = sindex / float3(int3(texture_size(x_sampler, uint(0), _37_dummy_parameter)));
    float max_smoke_and_flames = 0.0f;
    for (int i = 0; i < 8; i++) {
        uint _80_dummy_parameter;
        float4 sample_now    = x_sampler.SampleLevel(_x_sampler_sampler, uv + (float3(_71[i]) / float3(int3(texture_size(x_sampler, uint(0), _80_dummy_parameter)))), 0.0f);
        max_smoke_and_flames = max(max_smoke_and_flames, max(sample_now.x, max(sample_now.z, sample_now.w)));
    }
    x_image[index] = step(1.00000002e-25f, max_smoke_and_flames).xxxx;
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
