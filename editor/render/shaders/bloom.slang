/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module bloom;
struct BloomParameters {
    int frame_count;
    int frame_oddness;
    int level;
};
[[vk::binding(0, 0)]]
Texture2D<float4> input;
[[vk::binding(16, 0), vk::image_format("rgba32f")]]
RWTexture2D<float4> output;
[[vk::binding(30, 0)]]
ConstantBuffer<BloomParameters> settings;
[numthreads(16, 16, 1)] void downsample(uint3 thread : SV_DispatchThreadID) {
    uint width, height;
    output.GetDimensions(width, height);
    if (any(thread.xy >= uint2(width, height))) return;
    int2 index         = int2(thread.xy) * 2;
    float first_weight = 1.0f, second_weight = 1.0f, normalization = 0.25f;
    if (settings.level == 0) {
        first_weight  = 1.0f - float(settings.frame_oddness);
        second_weight = float(settings.frame_oddness);
        normalization = 0.5f;
    }
    float4 color = input.Load(int3(index, 0)) * first_weight;
    color += input.Load(int3(index + int2(1, 0), 0)) * second_weight;
    color += input.Load(int3(index + int2(0, 1), 0)) * second_weight;
    color += input.Load(int3(index + int2(1, 1), 0)) * first_weight;
    output[thread.xy] = color * normalization;
}
float4 blur(int2 index, int2 axis) {
    float4 color = input.Load(int3(index - axis * 2, 0)) * 0.0855f;
    color        = fma(input.Load(int3(index - axis * 3, 0)), 0.0205f.xxxx, color);
    color        = fma(input.Load(int3(index - axis, 0)), 0.232f.xxxx, color);
    color        = fma(input.Load(int3(index, 0)), 0.324f.xxxx, color);
    color        = fma(input.Load(int3(index + axis, 0)), 0.232f.xxxx, color);
    color        = fma(input.Load(int3(index + axis * 2, 0)), 0.0855f.xxxx, color);
    return fma(input.Load(int3(index + axis * 3, 0)), 0.0205f.xxxx, color);
}
[numthreads(16, 16, 1)] void horizontal(uint3 thread : SV_DispatchThreadID) {
    uint width, height;
    output.GetDimensions(width, height);
    if (any(thread.xy >= uint2(width, height))) return;
    output[thread.xy] = blur(int2(thread.xy), int2(1, 0));
}
    [numthreads(16, 16, 1)] void vertical(uint3 thread : SV_DispatchThreadID) {
    uint width, height;
    output.GetDimensions(width, height);
    if (any(thread.xy >= uint2(width, height))) return;
    output[thread.xy] = blur(int2(thread.xy), int2(0, 1));
}
