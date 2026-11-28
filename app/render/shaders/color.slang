/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    int vignette_width : packoffset(c0);
    int vignette_offset : packoffset(c0.y);
    float vignette_roundness : packoffset(c0.z);
    float vignette_intensity : packoffset(c0.w);
}
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
[[vk::binding(0, 0)]]
Texture2D<float4> raytrace_sampler : register(t0, space0);
[numthreads(16, 16, 1)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    int2 index      = int2(dispatch_index.xy);
    uint width, height;
    raytrace_image.GetDimensions(width, height);
    float2 image_size = float2(width, height);
    float4 img_color  = raytrace_sampler.Load(int3(index, 0));
    if (vignette_intensity > 0.0f) {
        float min_half          = min(image_size.x, image_size.y) * 0.5f;
        float2 offset_uv        = (abs(float2(index) - (image_size * 0.5f)) / min_half.xx) - float2((max(0.0f, image_size.x - image_size.y) * 0.5f) / min_half, (max(0.0f, image_size.y - image_size.x) * 0.5f) / min_half);
        offset_uv               = clamp(offset_uv, 0.0f.xx, 1.0f.xx);
        float normalized_width  = float(vignette_width) / min_half;
        float normalized_offset = (2.0f * float(vignette_offset)) / min_half;
        float radius            = (1.0f * (1.0f - normalized_width)) * vignette_roundness;
        float ramp              = 1.0f - (clamp((length_native(max(0.0f.xx, (offset_uv + radius.xx) - (1.0f - normalized_width).xx)) - radius) / normalized_width, 0.0f + normalized_offset, 1.0f + normalized_offset) - normalized_offset);
        img_color.xyz *= lerp(1.0f, smoothstep(0.0f, 1.0f, ramp), vignette_intensity);
    }
    raytrace_image[index] = float4(img_color.xyz, 1.0f);
}
