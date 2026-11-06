/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(0, 0)]]
Texture3D<float4> x_sampler : register(t0, space0);
[[vk::binding(16, 0)]]
RWTexture3D<float4> x_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
void comp_main() {
    int3 index  = int3(dispatch_index);
    float4 avg  = 0.0f.xxxx;
    float count = 0.0f;
    for (int k = 0; k < 2; k++) {
        for (int j = 0; j < 2; j++) {
            for (int i = 0; i < 2; i++) {
                avg += x_sampler.Load(int4((int3(2, 2, 2) * index) + int3(i, j, k), 0));
                count += 1.0f;
            }
        }
    }
    avg /= count.xxxx;
    x_image[index] = avg;
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
