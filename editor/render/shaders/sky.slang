/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-09
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    int2 pixel_offset : packoffset(c0);
    float light_azimuth : packoffset(c0.z);
    float light_elevation : packoffset(c0.w);
    uint has_sun : packoffset(c1);
    float3 background_secondary_color : packoffset(c2);
    int background_style : packoffset(c2.w);
    float3 background_color : packoffset(c3);
    float background_intensity : packoffset(c3.w);
    float background_atm_rayleigh : packoffset(c4);
    float3 background_atm_color : packoffset(c5);
    float background_atm_mie : packoffset(c5.w);
    float background_shade_min : packoffset(c6);
    float background_shade_max : packoffset(c6.y);
    float3 cam_f : packoffset(c7);
    float3 cam_r : packoffset(c8);
    float3 cam_u : packoffset(c9);
    float3 cam_pos : packoffset(c10);
    uint checkerboard_rendering : packoffset(c10.w);
    uint use_orthographic : packoffset(c11);
    float orthographic_width : packoffset(c11.y);
    float3 precomputed_light_dir : packoffset(c12);
    uint use_precomputed_light_dir : packoffset(c12.w);
    int frame_oddness : packoffset(c13);
    uint initialize_palette : packoffset(c13.y);
};
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
[[vk::binding(0, 0)]]
Texture2D<float4> skypalette : register(t0, space0);
[[vk::binding(17, 0)]]
RWTexture2D<float4> skypalette_image : register(u17, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
static float hr;
static float hm;
static float3 b_r;
uint2 image_size(RWTexture2D<float4> tex, out uint param) {
    uint2 ret;
    tex.GetDimensions(ret.x, ret.y);
    param = 0u;
    return ret;
}
float3 camera_direction(float2 normalized_device_coordinate) {
    if (use_orthographic != 0u) {
        return cam_f;
    }
    return normalize_native((cam_f + (cam_r * normalized_device_coordinate.x)) + (cam_u * normalized_device_coordinate.y));
}
float3 camera_position(float2 normalized_device_coordinate) {
    if (!(use_orthographic != 0u)) {
        return cam_pos;
    }
    return (cam_pos + ((cam_r * normalized_device_coordinate.x) * orthographic_width)) + ((cam_u * normalized_device_coordinate.y) * orthographic_width);
}
float escape(float3 p, float3 d, float r) {
    float3 v   = p - float3(0.0f, 0.0f, -600000.0f);
    float b    = dot_native(v, d);
    float c    = dot_native(v, v) - (r * r);
    float det2 = (b * b) - c;
    if (det2 < 0.0f) {
        return -1.0f;
    }
    float det = sqrt(det2);
    float t1  = (-b) - det;
    float t2  = (-b) + det;
    return (t1 >= 0.0f) ? t1 : t2;
}
void densities(float3 pos, out float rayleigh, out float mie) {
    float h  = max(-10000.0f, length_native(pos - float3(0.0f, 0.0f, -600000.0f)) - 600000.0f);
    rayleigh = exp((-h) / hr);
    mie      = exp((-h) / hm);
}
float3 scatter(inout float3 o, float3 d, float3 ds) {
    o.z            = max(o.z, 0.0f);
    float3 param   = o;
    float3 param_1 = d;
    float param_2  = 670000.0f;
    float l        = escape(param, param_1, param_2);
    float mu       = dot_native(d, ds);
    float opmu2    = 1.0f + (mu * mu);
    float phase_r  = 0.0596830994f * opmu2;
    float phase_m  = (0.0504202843f * opmu2) / (2.5776f * pow(1.5776f - (1.51999998f * mu), 1.5f));
    float depth_r  = 0.0f;
    float depth_m  = 0.0f;
    float3 r       = 0.0f.xxx;
    float3 m       = 0.0f.xxx;
    float u0       = (-(l - 100.0f)) / (-31.0f);
    float param_4;
    float param_5;
    float param_10;
    float param_11;
    for (int i = 0; i < 5; i++) {
        float dl       = u0 * exp2(float(i));
        float l        = (-u0) * (1.0f - exp2(float(i + 1)));
        float3 p       = o + (d * l);
        float3 param_3 = p;
        densities(param_3, param_4, param_5);
        float d_r = param_4;
        float d_m = param_5;
        d_r *= dl;
        d_m *= dl;
        depth_r += d_r;
        depth_m += d_m;
        float3 param_6 = p;
        float3 param_7 = ds;
        float param_8  = 670000.0f;
        float ls       = escape(param_6, param_7, param_8);
        if (ls > 0.0f) {
            float dls      = ls / 3.0f;
            float depth_rs = 0.0f;
            float depth_ms = 0.0f;
            for (int j = 0; j < 3; j++) {
                float ls       = float(j) * dls;
                float3 ps      = p + (ds * ls);
                float3 param_9 = ps;
                densities(param_9, param_10, param_11);
                float d_rs = param_10;
                float d_ms = param_11;
                depth_rs += d_rs;
                depth_ms += d_ms;
            }
            depth_rs *= dls;
            depth_ms *= dls;
            float3 a = exp(-((b_r * (depth_rs + depth_r)) + (3.09999996e-05f.xxx * (depth_ms + depth_m))));
            r += (a * d_r);
            m += (a * d_m);
        } else {
            return 0.0f.xxx;
        }
    }
    return 50.0f.xxx * (((r * b_r) * phase_r) + ((m * 3.09999996e-05f.xxx) * phase_m));
}
float3 get_atmospheric_scattering(float3 ray_direction, float3 ray_position, float3 light_dir, float mirror) {
    if (background_style == 0) {
        return 0.0f.xxx;
    } else {
        bool _436 = background_style == 1;
        bool _443;
        if (!_436) {
            _443 = background_style == 0;
        } else {
            _443 = _436;
        }
        if (_443) {
            return background_color * background_intensity;
        } else if (background_style == 3) {
            float pos_val     = (dot_native(ray_direction, float3(0.0f, 0.0f, 1.0f)) + 1.0f) * 0.5f;
            float remap       = clamp((pos_val - background_shade_min) / (background_shade_max - background_shade_min), 0.0f, 1.0f);
            float3 back_color = lerp(background_color, background_secondary_color, remap.xxx) * background_intensity;
            return back_color;
        } else if (background_style == 2) {
            if (!(has_sun != 0u)) {
                return 0.0f.xxx;
            }
            float3 param         = ray_position;
            float3 param_1       = lerp(ray_direction, float3(ray_direction.xy, abs(ray_direction.z)), mirror.xxx);
            float3 param_2       = light_dir;
            float3 _528          = scatter(param, param_1, param_2);
            float3 scatter_color = _528;
            scatter_color *= (1.0f + (8.0f * background_intensity));
            float3 sun_color = float3(15.0f, 8.5f, 6.0f);
            sun_color *= smoothstep(0.999499977f, 0.999800026f, dot_native(light_dir, ray_direction));
            sun_color *= smoothstep(0.0f, 0.00999999978f, ray_direction.z);
            return scatter_color + sun_color;
        } else {
            return 0.0f.xxx;
        }
    }
}
float4 get_background(float2 ndc, float3 ray_position, float3 ray_direction, float2 invdim, float3 light_dir) {
    float3 param   = ray_direction;
    float3 param_1 = ray_position;
    float3 param_2 = light_dir;
    float param_3  = 1.0f;
    float3 color   = get_atmospheric_scattering(param, param_1, param_2, param_3);
    return float4(color, 1.0f);
}
void comp_main() {
    hr         = 20000.0f * background_atm_rayleigh;
    hm         = 20000.0f * background_atm_mie;
    b_r        = background_atm_color * 3.30000003e-05f;
    int2 index = pixel_offset + int2(dispatch_index.xy);
    uint _596_dummy_parameter;
    float2 image_size = float2(int2(image_size(raytrace_image, _596_dummy_parameter)));
    float2 invdim     = 1.0f.xx / image_size;
    if (checkerboard_rendering != 0u) {
        int checker = int((dispatch_index.y + uint(frame_oddness)) % 2u);
        index.x     = (2 * index.x) + checker;
    }
    float2 uv              = (float2(index) + 0.5f.xx) * invdim;
    float2 ndc             = (uv * 2.0f) - 1.0f.xx;
    float2 param           = ndc;
    float3 ray_direction   = camera_direction(param);
    float2 param_1         = ndc;
    float3 ray_position    = camera_position(param_1);
    float4 color           = 0.0f.xxxx;
    float4 color_colliders = 0.0f.xxxx;
    float max_distance     = 1e+09f;
    float4 final_color     = color;
    float3 light_dir       = precomputed_light_dir;
    if (!(use_precomputed_light_dir != 0u)) {
        float sin_az = sin(light_azimuth * 0.0174532924f);
        float cos_az = cos(light_azimuth * 0.0174532924f);
        float sin_el = sin((light_elevation * 0.99000001f) * 0.0174532924f);
        float cos_el = cos((light_elevation * 0.99000001f) * 0.0174532924f);
        light_dir    = float3(sin_az * cos_el, cos_az * cos_el, sin_el);
    }
    float2 param_2          = ndc;
    float3 param_3          = ray_position;
    float3 param_4          = ray_direction;
    float2 param_5          = invdim;
    float3 param_6          = light_dir;
    float4 background_color = get_background(param_2, param_3, param_4, param_5, param_6);
    float _714              = color.w;
    float4 _717             = color;
    float3 _719             = (background_color.xyz * (1.0f - _714)) + _717.xyz;
    color.x                 = _719.x;
    color.y                 = _719.y;
    color.z                 = _719.z;
    color.w                 = 0.0f;
    if (all(dispatch_index.xy == 0u.xx)) {
        float4 sun_color     = 0.0f.xxxx;
        float4 average_color = 0.0f.xxxx;
        for (float i = -4.0f; i <= 4.0f; i += 1.0f) {
            float3 right   = normalize_native(cross(-light_dir, float3(0.0f, 0.0f, 1.0f)));
            float3 param_7 = normalize_native(light_dir + ((right * i) * 0.00999999978f));
            float3 param_8 = ray_position;
            float3 param_9 = light_dir;
            float param_10 = 0.0f;
            float4 _765    = sun_color;
            float3 _767    = _765.xyz + get_atmospheric_scattering(param_7, param_8, param_9, param_10);
            sun_color.x    = _767.x;
            sun_color.y    = _767.y;
            sun_color.z    = _767.z;
        }
        sun_color /= 9.0f.xxxx;
        sun_color                    = max(0.0f.xxxx, sun_color);
        float4 old_sun               = skypalette.Load(int3(int2(0, 0), 0));
        float4 new_sun               = lerp(old_sun, sun_color * 0.300000012f, (initialize_palette != 0u ? 1.0f : 0.15f).xxxx);
        skypalette_image[int2(0, 0)] = new_sun;
        float count                  = 0.0f;
        for (float i_1 = -4.0f; i_1 <= 4.0f; i_1 += 1.0f) {
            for (float j = -4.0f; j <= 4.0f; j += 1.0f) {
                count += 1.0f;
                float3 direction = normalize_native(float3(i_1 * 0.5f, j * 0.5f, 1.0f));
                float3 param_11  = direction;
                float3 param_12  = ray_position;
                float3 param_13  = light_dir;
                float param_14   = 0.0f;
                float4 _835      = average_color;
                float3 _837      = _835.xyz + get_atmospheric_scattering(param_11, param_12, param_13, param_14);
                average_color.x  = _837.x;
                average_color.y  = _837.y;
                average_color.z  = _837.z;
            }
        }
        average_color /= count.xxxx;
        average_color                = max(0.0f.xxxx, average_color);
        float4 old_ambient           = skypalette.Load(int3(int2(1, 0), 0));
        float4 new_ambient           = lerp(old_ambient, average_color * 2.0f, (initialize_palette != 0u ? 1.0f : 0.15f).xxxx);
        skypalette_image[int2(1, 0)] = new_ambient;
    }
    raytrace_image[index] = color;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
