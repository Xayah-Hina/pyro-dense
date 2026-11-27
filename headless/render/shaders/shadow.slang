/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

struct ShadowParameters {
    float radius;
};
[[vk::binding(0, 0)]]
Texture3D<float4> input;
[[vk::binding(16, 0)]]
RWTexture3D<float4> output;
[[vk::binding(30, 0)]]
ConstantBuffer<ShadowParameters> settings;
void blur(uint3 thread, int3 axis) {
    uint width, height, depth;
    output.GetDimensions(width, height, depth);
    if (any(thread >= uint3(width, height, depth))) return;
    int radius           = int(round(settings.radius));
    float inverse_radius = 1.0f / (float(radius) + 1.0f);
    float4 value         = 0;
    float total          = 0;
    for (int i = -radius; i <= radius; ++i) {
        float relative_position = 1.0f - float(abs(i)) * inverse_radius;
        float weight            = pow(relative_position, 3.0f);
        value += weight * input.Load(int4(int3(thread) + axis * i, 0));
        total += weight;
    }
    output[thread] = value / total;
}
[numthreads(8, 8, 8)] void x_main(uint3 thread : SV_DispatchThreadID) { blur(thread, int3(1, 0, 0)); }
[numthreads(8, 8, 8)] void y_main(uint3 thread : SV_DispatchThreadID) { blur(thread, int3(0, 1, 0)); }
[numthreads(8, 8, 8)] void z_main(uint3 thread : SV_DispatchThreadID) { blur(thread, int3(0, 0, 1)); }
