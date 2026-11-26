/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

[[vk::binding(0, 0)]]
Texture2D<float4> input;
[shader("vertex")] float4 vertex_main(uint vertex : SV_VertexID)
    : SV_Position {
    return float4(float2((vertex << 1) & 2, vertex & 2) * 2 - 1, 0, 1);
}
[shader("fragment")] float4 fragment_main(float4 position : SV_Position)
    : SV_Target0 {
    uint width, height;
    input.GetDimensions(width, height);
    return input.Load(int3(int(position.x), int(height) - 1 - int(position.y), 0));
}
