/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module math;
public
float acos_native(float x) {
    float magnitude = abs(x);
    float value     = fma(-0.0187293f, magnitude, 0.0742610f);
    value           = fma(value, magnitude, -0.2121144f);
    value           = fma(value, magnitude, 1.5707288f);
    value *= sqrt(1.0f - magnitude);
    return x < 0.0f ? 3.14159265358979323846f - value : value;
}
public
float dot_native(float2 a, float2 b) { return fma(a.y, b.y, a.x * b.x); }
public
float dot_native(float3 a, float3 b) { return fma(a.z, b.z, fma(a.y, b.y, a.x * b.x)); }
public
float dot_native(float4 a, float4 b) { return fma(a.w, b.w, fma(a.z, b.z, fma(a.y, b.y, a.x * b.x))); }
public
float length_native(float2 value) { return sqrt(dot_native(value, value)); }
public
float length_native(float3 value) { return sqrt(dot_native(value, value)); }
public
float normalize_native(float value) { return value * rsqrt(value * value); }
public
float2 normalize_native(float2 value) { return value * rsqrt(dot_native(value, value)); }
public
float3 normalize_native(float3 value) { return value * rsqrt(dot_native(value, value)); }
public
float4 normalize_native(float4 value) { return value * rsqrt(dot_native(value, value)); }
public
float3 camera_direction(float2 normalized_device_coordinate, uint use_orthographic, float3 cam_f, float3 cam_r, float3 cam_u) {
    if (use_orthographic != 0u) return cam_f;
    return normalize_native((cam_f + (cam_r * normalized_device_coordinate.x)) + (cam_u * normalized_device_coordinate.y));
}
public
float3 camera_position(float2 normalized_device_coordinate, uint use_orthographic, float3 cam_pos, float3 cam_r, float3 cam_u, float orthographic_width) {
    if (use_orthographic == 0u) return cam_pos;
    return (cam_pos + ((cam_r * normalized_device_coordinate.x) * orthographic_width)) + ((cam_u * normalized_device_coordinate.y) * orthographic_width);
}
public float2 camera_pixel_ndc(uint2 dispatch_pixel, int2 offset, uint checkerboard, int parity,
                               float2 pixel_center, float2 image_size, out int2 pixel) {
    pixel = offset + int2(dispatch_pixel);
    if (checkerboard != 0u) pixel.x = 2 * pixel.x + int((dispatch_pixel.y + uint(parity)) % 2u);
    return ((float2(pixel) + pixel_center) / image_size) * 2.0f - 1.0f;
}

public float2 box_intersection(float3 origin, float3 direction, float3 radius) {
    float3 inverse = 1.0f / direction;
    float3 center = -inverse * origin;
    float3 span = abs(inverse) * radius;
    bool3 parallel = abs(direction) < 1.0e-12f;
    float3 entry = select(parallel, -999999.0f.xxx, center - span);
    float3 exit = select(parallel, 999999.0f.xxx, center + span);
    return float2(max(max(entry.x, entry.y), entry.z), min(min(exit.x, exit.y), exit.z));
}

public struct VoxelRay {
    public float3 origin;
    public float3 dimensions;
    public float3 cell_step;
    public float entry;
    public float exit;
};

struct CameraClipping {
    float4 forward_and_near;
    float4 far_plane;
};
[[vk::push_constant]] ConstantBuffer<CameraClipping> camera_clipping;

public VoxelRay intersect_voxel_grid(float3 grid_origin, float3 direction, float3 dimensions) {
    // Intersect the first and last voxel centers, then march in grid coordinates.
    float3 positive = float3(direction >= 0.0f);
    float3 last_center = dimensions - 1.0f;
    float3 from_first_center = grid_origin - 0.5f;
    bool3 parallel = abs(direction) < 1.0e-12f;
    float3 entry = select(parallel, -999999.0f.xxx, (last_center * (1.0f - positive) - from_first_center) / direction);
    float3 exit = select(parallel, 999999.0f.xxx, (last_center * positive - from_first_center) / direction);
    VoxelRay ray = {from_first_center + 0.5f, last_center + 1.0f, positive * 2.0f - 1.0f,
                    max(max(entry.x, entry.y), entry.z), min(min(exit.x, exit.y), exit.z)};
    float cosine = dot(direction, camera_clipping.forward_and_near.xyz);
    ray.entry = max(ray.entry, camera_clipping.forward_and_near.w / cosine);
    ray.exit = min(ray.exit, camera_clipping.far_plane.x / cosine);
    return ray;
}

public
float bayer(uint2 x) {
    uint2 xy = uint2(x.x ^ x.y, x.y);
    xy       = (xy | (xy << uint2(12u, 12u))) & uint2(61680u, 61680u);
    xy       = (xy | (xy >> uint2(6u, 6u))) & uint2(13107u, 13107u);
    xy       = (xy | (xy << uint2(3u, 3u))) & uint2(43690u, 43690u);
    return float((xy.y >> 1u) | xy.x) * 1.52588e-05f;
}
public
float3 get_offset_dither(uint2 dispatch_pixel, float3 dir, uint raymarch_dithering, uint checkerboard_rendering, float raymarch_dithering_intensity) {
    if (raymarch_dithering != 0u) {
        float bayer_value;
        if (checkerboard_rendering != 0u) {
            uint2 param = uint2(dispatch_pixel.y % 4u, (2u * (dispatch_pixel.x % 2u)) + (dispatch_pixel.y % 2u));
            bayer_value = bayer(param);
        } else {
            uint2 param_1 = uint2(dispatch_pixel.y % 4u, dispatch_pixel.x % 4u);
            bayer_value   = bayer(param_1);
        }
        return (dir * (bayer_value - 0.5f)) * raymarch_dithering_intensity;
    }
    return 0.0f.xxx;
}
public
float4 sample_tricubic(Texture3D<float4> tex, SamplerState _tex_sampler, float3 tex_coord, float3 texture_resolution) {
    float3 inv_pic_size       = 1.0f.xxx / texture_resolution;
    float3 extended_tex_coord = tex_coord * texture_resolution;
    float3 coord_grid         = extended_tex_coord - 0.5f.xxx;
    float3 index              = floor(coord_grid);
    float3 fraction           = coord_grid - index;
    float3 one_frac           = 1.0f.xxx - fraction;
    float3 one_frac2          = one_frac * one_frac;
    float3 fraction2          = fraction * fraction;
    float3 w0                 = (one_frac2 * 0.166666672f) * one_frac;
    float3 w1                 = 0.666666687f.xxx - ((fraction2 * 0.5f) * (2.0f.xxx - fraction));
    float3 w2                 = 0.666666687f.xxx - ((one_frac2 * 0.5f) * (2.0f.xxx - one_frac));
    float3 w3                 = (fraction2 * 0.166666672f) * fraction;
    float3 g0                 = w0 + w1;
    float3 g1                 = w2 + w3;
    float3 h0                 = ((w1 / g0) - 0.5f.xxx) + index;
    float3 h1                 = ((w3 / g1) + 1.5f.xxx) + index;
    float4 tex000             = tex.SampleLevel(_tex_sampler, h0 * inv_pic_size, 0.0f);
    float4 tex111             = tex.SampleLevel(_tex_sampler, h1 * inv_pic_size, 0.0f);
    float4 tex100             = tex.SampleLevel(_tex_sampler, ((h1 * float3(1.0f, 0.0f, 0.0f)) + (h0 * float3(0.0f, 1.0f, 1.0f))) * inv_pic_size, 0.0f);
    float4 tex011             = tex.SampleLevel(_tex_sampler, ((h0 * float3(1.0f, 0.0f, 0.0f)) + (h1 * float3(0.0f, 1.0f, 1.0f))) * inv_pic_size, 0.0f);
    float4 tex010             = tex.SampleLevel(_tex_sampler, ((h0 * float3(1.0f, 0.0f, 1.0f)) + (h1 * float3(0.0f, 1.0f, 0.0f))) * inv_pic_size, 0.0f);
    float4 tex101             = tex.SampleLevel(_tex_sampler, ((h1 * float3(1.0f, 0.0f, 1.0f)) + (h0 * float3(0.0f, 1.0f, 0.0f))) * inv_pic_size, 0.0f);
    float4 tex110             = tex.SampleLevel(_tex_sampler, ((h1 * float3(1.0f, 1.0f, 0.0f)) + (h0 * float3(0.0f, 0.0f, 1.0f))) * inv_pic_size, 0.0f);
    float4 tex001             = tex.SampleLevel(_tex_sampler, ((h0 * float3(1.0f, 1.0f, 0.0f)) + (h1 * float3(0.0f, 0.0f, 1.0f))) * inv_pic_size, 0.0f);
    tex000                    = lerp(tex010, tex000, g0.y.xxxx);
    tex100                    = lerp(tex110, tex100, g0.y.xxxx);
    tex001                    = lerp(tex011, tex001, g0.y.xxxx);
    tex101                    = lerp(tex111, tex101, g0.y.xxxx);
    tex000                    = lerp(tex100, tex000, g0.x.xxxx);
    tex001                    = lerp(tex101, tex001, g0.x.xxxx);
    return lerp(tex001, tex000, g0.z.xxxx);
}
public uint2 texture_dimensions(Texture2D<float4> image) {
    uint2 size;
    image.GetDimensions(size.x, size.y);
    return size;
}
public uint2 storage_dimensions(RWTexture2D<float4> image) {
    uint2 size;
    image.GetDimensions(size.x, size.y);
    return size;
}
public uint3 texture_dimensions(Texture3D<float4> image) {
    uint3 size;
    image.GetDimensions(size.x, size.y, size.z);
    return size;
}
public uint3 storage_dimensions(RWTexture3D<float4> image) {
    uint3 size;
    image.GetDimensions(size.x, size.y, size.z);
    return size;
}
public float fxaa_luma_better(float4 rgba) { return dot_native(rgba.xyz, float3(0.298999995f, 0.587000012f, 0.114f)) * 2.96321082f; }
public float3 soft_max_vec3_10(float3 a, float3 b) { return log(exp(a * 10.0f) + exp(b * 10.0f)) * 0.100000001f; }
public float linearstep(float low, float high, float value) { return clamp((value - low) / (high - low), 0.0f, 1.0f); }
public float smin(inout float a, inout float b, float k) {
    a = pow(a, k);
    b = pow(b, k);
    return pow((a * b) / (a + b), 1.0f / k);
}
