/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module volume_color;

public float shape_smoke_density(float smoke, float limit, float sharpen) {
    return lerp(smoke, smoothstep(0.00999999978f, 0.0299999993f + 0.25f * (1.0f - limit), smoke), sharpen);
}

float4 sample_gradient(Texture1DArray<float4> gradients, SamplerState sampler_state, float current, float previous, int row, bool high_quality, bool held) {
    if (held) return gradients.Load(int3(int(round(saturate(current) * 255.f)), row, 0));
    if (!high_quality) return gradients.SampleLevel(sampler_state, float2(current, row), 0);
    float low = clamp(min(current, previous), 0.001953125f, 0.994140625f);
    float high = clamp(max(current, previous), 0.005859375f, 0.998046875f);
    float delta = max(high - low, 0.00390625f);
    float4 start_color = gradients.SampleLevel(sampler_state, float2(low, row + 2), 0);
    float4 end_color = gradients.SampleLevel(sampler_state, float2(low + delta, row + 2), 0);
    return (end_color - start_color) / (delta * 256.0f);
}

public struct FireColor {
    public int source;
    public bool has_gradient;
    public bool held;
    public float2 remap;
    public float exponent;
    public bool clamp_remap;
    public float4 color;
    public float3 ramp;
    public float blackbody_scale;
    public float2 translucency;
    public float2 masking;

    float coordinate(float temperature) {
        float value = max(remap.x + remap.y * temperature, 0.0f);
        return pow(clamp_remap ? min(value, 1.0f) : value, exponent);
    }
    public float4 evaluate(Texture1DArray<float4> gradients, SamplerState sampler_state, float previous, float temperature, bool high_quality, float smoke, float flames, float ignore_translucency) {
        float current = coordinate(temperature);
        float4 result = 0;
        switch (source) {
        case 0: {
            float t = max(1.f, temperature * blackbody_scale);
            float3 rgb = float3(938.666687f, 3168.f, 7509.3335f) / (exp(float3(18857.1426f, 28285.7148f, 37714.2852f) / t) - 1.f);
            result = float4(rgb, 1.f);
            break;
        }
        case 1: result = lerp(float4(0, 0, 0, 1), color, pow(current.xxxx, float4(ramp, 1))) * 5.0f; break;
        case 2:
            if (has_gradient) result = sample_gradient(gradients, sampler_state, current, high_quality ? coordinate(previous) : current, 1, high_quality, held);
            break;
        }
        result *= lerp(clamp((temperature - translucency.x) * (-translucency.y), 0.0f, 1.0f), max(0.0f, translucency.x * 9.99999975e-05f), ignore_translucency);
        return result * (masking.x * clamp(smoke, 0.0f, 1.0f) + masking.y * clamp(flames, 0.0f, 1.0f));
    }
};

public struct SmokeColor {
    public int source;
    public bool has_gradient;
    public bool held;
    public bool use_temperature;
    public float2 density_remap;
    public float2 temperature_remap;
    public float exponent;
    public float4 dense;
    public float4 thin;
    public float3 ramp;

    float coordinate(float density, float temperature) {
        float value = use_temperature ? temperature_remap.x + temperature_remap.y * temperature : density_remap.x + density_remap.y * density;
        return pow(1.0f - clamp(value, 0.0f, 1.0f), exponent);
    }
    public float4 evaluate(Texture1DArray<float4> gradients, SamplerState sampler_state, float previous_density, float density, float previous_temperature, float temperature, bool high_quality) {
        float current = coordinate(density, temperature);
        switch (source) {
        case 0: return dense;
        case 1: return lerp(dense, thin, pow(current.xxxx, float4(ramp, 1)));
        case 2:
            if (has_gradient) return sample_gradient(gradients, sampler_state, current, high_quality ? coordinate(previous_density, previous_temperature) : current, 0, high_quality, held);
            break;
        }
        return 0;
    }
};
