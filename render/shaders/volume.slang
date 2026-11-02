import view;
[[vk::binding(0, 0)]] Texture3D<float4> volume;
[[vk::binding(1, 0)]] SamplerState linear_sampler;
[[vk::binding(2, 0)]] Texture3D<float2> lighting;
[[vk::binding(3, 0), vk::image_format("rgba16f")]] RWTexture2D<float4> output;

[[vk::push_constant]] ConstantBuffer<View> view;

[numthreads(8, 8, 1)]
void main(uint3 index : SV_DispatchThreadID) {
    uint width, height;
    output.GetDimensions(width, height);
    if (any(index.xy >= uint2(width, height))) return;
    float2 viewport_origin = float2(view.camera.eye.w, view.camera.forward.w);
    float2 viewport_size = float2(view.camera.right.w, view.camera.up.w);
    float2 pixel = float2(index.xy) - viewport_origin;
    if (any(pixel < 0) || any(pixel >= viewport_size)) {
        output[index.xy] = float4(0.010, 0.012, 0.017, 1);
        return;
    }
    float2 screen = (pixel + 0.5) / viewport_size * 2 - 1;
    screen.y = -screen.y;
    float3 origin = view.camera.eye.xyz;
    float3 direction = normalize(view.camera.forward.xyz + screen.x * view.camera.right.xyz + screen.y * view.camera.up.xyz);
    float3 lower = view.domain.minimum.xyz;
    float3 size = view.domain.size;
    float voxel_size = view.domain.minimum.w;
    uint volume_width, volume_height, volume_depth;
    uint lighting_width, lighting_height, lighting_depth;
    volume.GetDimensions(volume_width, volume_height, volume_depth);
    lighting.GetDimensions(lighting_width, lighting_height, lighting_depth);
    float3 volume_size = float3(volume_width, volume_height, volume_depth);
    uint3 lighting_size = uint3(lighting_width, lighting_height, lighting_depth);
    float3 inverse_direction = (step(0.0, direction) * 2 - 1) / max(abs(direction), 1e-7);
    float3 a = (lower - origin) * inverse_direction;
    float3 b = (lower + size - origin) * inverse_direction;
    float3 near_axis = min(a, b);
    float3 far_axis = max(a, b);
    float near_distance = max(0, max(near_axis.x, max(near_axis.y, near_axis.z)));
    float far_distance = min(far_axis.x, min(far_axis.y, far_axis.z));

    float3 background = view.background.xyz;
    float3 radiance = 0;
    float transmission = 1;
    float distance = near_distance;
    uint max_iterations = uint(ceil(length(size) / (0.75 * voxel_size))) + 3;
    [loop]
    for (uint iteration = 0; iteration < max_iterations && distance < far_distance && transmission > 0.002; ++iteration) {
        float3 position = origin + direction * distance;
        float3 uv = (position - lower) / size;
        int3 tile = clamp(int3(uv * volume_size / 4.0), int3(0), int3(lighting_size) - 1);
        if (lighting.Load(int4(tile, 0)).y == 0) {
            float3 edge = lower + (float3(tile) + step(float3(0), direction)) * (4.0 * voxel_size);
            float3 jump = (edge - position) * inverse_direction;
            distance += max(0.0001, min(jump.x, min(jump.y, jump.z))) + 0.00005;
            continue;
        }
        float ds = 0.75 * voxel_size;
        float4 field = max(volume.SampleLevel(linear_sampler, uv, 0), 0);
        float shadow = lighting.SampleLevel(linear_sampler, uv * volume_size / (4.0 * float3(lighting_size)), 0).x;
        float edge_fade = smoothstep(0.0, view.optics.z, 1.0 - uv.z);
        float sigma = field.x * view.optics.x * edge_fade + (view.domain.colored_smoke != 0 ? 0 : field.w * 0.4);
        float alpha = 1 - exp(-sigma * ds);
        float3 scatter = float3(0.055, 0.07, 0.10) + shadow * float3(0.65, 0.62, 0.59);
        if (view.domain.colored_smoke != 0) scatter *= field.yzw;
        float heat = saturate((field.y - 700) / 4500);
        float3 fire = lerp(float3(1, 0.055, 0.003), float3(1, 0.34, 0.022), heat);
        fire = lerp(fire, float3(1.0, 0.94, 0.77), saturate((heat - 0.85) * 3.0));
        float emission = view.domain.colored_smoke != 0 ? 0 : field.w * view.optics.y * heat * heat * edge_fade;
        radiance += transmission * (scatter * alpha * view.optics.w + fire * emission * (sigma > 0.0001 ? alpha / sigma : ds));
        transmission *= 1 - alpha;
        distance += ds;
    }
    output[index.xy] = float4(radiance + transmission * background, 1);
}
