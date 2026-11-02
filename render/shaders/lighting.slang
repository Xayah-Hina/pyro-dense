import view;
[[vk::binding(0, 0)]] Texture3D<float4> volume;
[[vk::binding(1, 0)]] SamplerState linear_sampler;
[[vk::binding(2, 0), vk::image_format("rg16f")]] RWTexture3D<float2> lighting;

[[vk::push_constant]] ConstantBuffer<Lighting> settings;

groupshared float occupancy[34 * 34 * 10];

[numthreads(8, 8, 2)]
void main(uint3 index : SV_DispatchThreadID, uint3 group : SV_GroupID, uint3 local : SV_GroupThreadID, uint lane : SV_GroupIndex) {
    uint volume_width, volume_height, volume_depth;
    volume.GetDimensions(volume_width, volume_height, volume_depth);
    uint3 volume_size = uint3(volume_width, volume_height, volume_depth);
    float voxel_size = settings.domain.minimum.w;
    [loop]
    for (uint offset = lane; offset < 34 * 34 * 10; offset += 128) {
        int3 p = int3(group * uint3(32, 32, 8)) + int3(offset % 34, (offset / 34) % 34, offset / (34 * 34)) - 1;
        p = clamp(p, int3(0), int3(volume_size) - 1);
        float4 v = volume.Load(int4(p, 0));
        occupancy[offset] = settings.domain.colored_smoke != 0 ? v.x : max(v.x, v.w);
    }
    GroupMemoryBarrierWithGroupSync();
    uint width, height, depth;
    lighting.GetDimensions(width, height, depth);
    if (any(index >= uint3(width, height, depth))) return;
    float3 uv = (float3(index) * 4.0 + 2.0) / float3(volume_size);
    float maximum = 0;
    [loop]
    for (int z = 0; z < 6; ++z)
        [loop]
        for (int y = 0; y < 6; ++y)
            [loop]
            for (int x = 0; x < 6; ++x) {
                uint3 p = local * 4 + uint3(x, y, z);
                maximum = max(maximum, occupancy[p.x + 34 * (p.y + 34 * p.z)]);
            }
    float3 direction = normalize(settings.sun.xyz);
    float3 step_uv = direction * (4.0 * voxel_size) / settings.domain.size;
    float tau = 0;
    [loop]
    for (int sample = 1; sample <= 24; ++sample) {
        float3 p = uv + step_uv * sample;
        if (any(p < 0) || any(p > 1)) break;
        tau += volume.SampleLevel(linear_sampler, p, 0).x * (settings.optics.x * 4.0 * voxel_size);
        if (tau > 9) break;
    }
    lighting[index] = float2(exp(-tau) * settings.sun.w, maximum);
}
