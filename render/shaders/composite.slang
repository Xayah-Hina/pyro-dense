[[vk::binding(0, 0)]] Texture2D<float4> input;
[[vk::binding(1, 0)]] SamplerState linear_sampler;
struct PostProcess {
    float exposure;
};
[[vk::push_constant]] ConstantBuffer<PostProcess> settings;
[shader("vertex")]
float4 vertex_main(uint vertex : SV_VertexID) : SV_Position {
    return float4(float2((vertex << 1) & 2, vertex & 2) * 2 - 1, 0, 1);
}

[shader("fragment")]
float4 fragment_main(float4 position : SV_Position) : SV_Target0 {
    uint2 index = uint2(position.xy);
    uint width, height;
    input.GetDimensions(width, height);
    float2 uv = (float2(index) + 0.5) / float2(width, height);
    float3 color = input.Load(int3(index, 0)).rgb;
    float3 glow = 0;
    [unroll]
    for (int y = -1; y <= 1; ++y)
        [unroll]
        for (int x = -1; x <= 1; ++x) {
            float weight = (x == 0 ? 2 : 1) * (y == 0 ? 2 : 1) / 16.0;
            glow += max(input.SampleLevel(linear_sampler, uv + float2(x, y) * 5.0 / float2(width, height), 0).rgb - 1, 0) * weight;
        }
    color = (color + glow * 0.10) * settings.exposure;
    color = saturate((color * (2.51 * color + 0.03)) / (color * (2.43 * color + 0.59) + 0.14));
    color = pow(color, 1.0 / 2.2);
    return float4(color, 1);
}
