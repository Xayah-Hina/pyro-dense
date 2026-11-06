/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    uint reset_alpha : packoffset(c0);
    int vignette_width : packoffset(c0.y);
    int vignette_offset : packoffset(c0.z);
    float vignette_roundness : packoffset(c0.w);
    float vignette_intensity : packoffset(c1);
};
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
[[vk::binding(0, 0)]]
Texture2D<float4> raytrace_sampler : register(t0, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
uint2 image_size(RWTexture2D<float4> tex, out uint param) {
    uint2 ret;
    tex.GetDimensions(ret.x, ret.y);
    param = 0u;
    return ret;
}
void comp_main() {
    int2 index      = int2(dispatch_index.xy);
    int2 writeindex = index;
    uint _327_dummy_parameter;
    float2 image_size = float2(int2(image_size(raytrace_image, _327_dummy_parameter)));
    float4 img_color  = raytrace_sampler.Load(int3(index, 0));
    if (vignette_intensity > 0.0f) {
        float min_half          = min(image_size.x, image_size.y) * 0.5f;
        float2 offset_uv        = (abs(float2(index) - (image_size * 0.5f)) / min_half.xx) - float2((max(0.0f, image_size.x - image_size.y) * 0.5f) / min_half, (max(0.0f, image_size.y - image_size.x) * 0.5f) / min_half);
        offset_uv               = clamp(offset_uv, 0.0f.xx, 1.0f.xx);
        float normalized_width  = float(vignette_width) / min_half;
        float normalized_offset = (2.0f * float(vignette_offset)) / min_half;
        float radius            = (1.0f * (1.0f - normalized_width)) * vignette_roundness;
        float ramp              = 1.0f - (clamp((length_native(max(0.0f.xx, (offset_uv + radius.xx) - (1.0f - normalized_width).xx)) - radius) / normalized_width, 0.0f + normalized_offset, 1.0f + normalized_offset) - normalized_offset);
        float4 _591             = img_color;
        float3 _593             = _591.xyz * lerp(1.0f, smoothstep(0.0f, 1.0f, ramp), vignette_intensity);
        img_color.x             = _593.x;
        img_color.y             = _593.y;
        img_color.z             = _593.z;
    }
    if (reset_alpha != 0u) {
        img_color.w = 1.0f;
    }
    raytrace_image[writeindex] = float4(img_color.xyz, img_color.w);
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
