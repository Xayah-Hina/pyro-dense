/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

module math;
public float acos_native(float x) {
    float magnitude = abs(x);
    float value     = fma(-0.0187293f, magnitude, 0.0742610f);
    value           = fma(value, magnitude, -0.2121144f);
    value           = fma(value, magnitude, 1.5707288f);
    value *= sqrt(1.0f - magnitude);
    return x < 0.0f ? 3.14159265358979323846f - value : value;
}
public float dot_native(float2 a, float2 b) { return fma(a.y, b.y, a.x * b.x); }
public float dot_native(float3 a, float3 b) { return fma(a.z, b.z, fma(a.y, b.y, a.x * b.x)); }
public float dot_native(float4 a, float4 b) { return fma(a.w, b.w, fma(a.z, b.z, fma(a.y, b.y, a.x * b.x))); }
public float length_native(float2 value) { return sqrt(dot_native(value, value)); }
public float length_native(float3 value) { return sqrt(dot_native(value, value)); }
public float normalize_native(float value) { return value * rsqrt(value * value); }
public float2 normalize_native(float2 value) { return value * rsqrt(dot_native(value, value)); }
public float3 normalize_native(float3 value) { return value * rsqrt(dot_native(value, value)); }
public float4 normalize_native(float4 value) { return value * rsqrt(dot_native(value, value)); }
