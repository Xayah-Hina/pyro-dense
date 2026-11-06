/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    uint render_volume : packoffset(c0);
    float smoke_r_ramp : packoffset(c0.y);
    float smoke_g_ramp : packoffset(c0.z);
    float smoke_b_ramp : packoffset(c0.w);
    int smoke_coloring_source : packoffset(c1);
    float smoke_remap_offset : packoffset(c1.y);
    float smoke_remap_scale : packoffset(c1.z);
    float smoke_remap_ramp : packoffset(c1.w);
    uint smoke_remap_by_temp : packoffset(c2);
    float smoke_remap_offset_temp : packoffset(c2.y);
    float smoke_remap_scale_temp : packoffset(c2.z);
    float4 color_thin_smoke : packoffset(c3);
    float4 color_dense_smoke : packoffset(c4);
    float3 cam_f : packoffset(c5);
    float3 cam_r : packoffset(c6);
    float3 cam_u : packoffset(c7);
    float3 cam_pos : packoffset(c8);
    uint checkerboard_rendering : packoffset(c8.w);
    float element_smoke_level : packoffset(c9);
    float element_flames_level : packoffset(c9.y);
    float scaling : packoffset(c9.z);
    float3 color_fuel : packoffset(c10);
    float raymarch_step_len : packoffset(c10.w);
    uint raymarch_dithering : packoffset(c11);
    float raymarch_dithering_intensity : packoffset(c11.y);
    float element_fuel_level : packoffset(c11.z);
    uint use_orthographic : packoffset(c11.w);
    float orthographic_width : packoffset(c12);
    uint show_shapes : packoffset(c12.y);
    uint raymarch_hqgradients : packoffset(c12.z);
    float flames_alpha : packoffset(c12.w);
    float flames_remap_offset : packoffset(c13);
    float flames_remap_scale : packoffset(c13.y);
    float flames_remap_ramp : packoffset(c13.z);
    uint flames_remap_clamp : packoffset(c13.w);
    float4 flames_ramp_color : packoffset(c14);
    float flames_masking_by_flames : packoffset(c15);
    float flames_masking_by_density : packoffset(c15.y);
    float flames_r_ramp : packoffset(c15.z);
    float flames_g_ramp : packoffset(c15.w);
    float flames_b_ramp : packoffset(c16);
    float blackbody_scale : packoffset(c16.y);
    float masking_reference : packoffset(c16.z);
    float masking_width : packoffset(c16.w);
    float translucency_min : packoffset(c17);
    float translucency_scale : packoffset(c17.y);
    int flames_coloring_source : packoffset(c17.z);
    int frame_oddness : packoffset(c17.w);
    uint gradient_flags : packoffset(c18);
    float composite_background : packoffset(c18.y);
    float sdf_alpha : packoffset(c18.z);
    float show_volumetric : packoffset(c18.w);
    float volumetric_mask_rgb : packoffset(c19);
    float volumetric_mask_a : packoffset(c19.y);
    int2 pixel_offset : packoffset(c19.z);
    float2 camera_pixel_offset : packoffset(c20);
    float2 image_size : packoffset(c20.z);
    float4 default_background : packoffset(c21);
};
[[vk::binding(0, 0)]]
Texture3D<float4> voxel_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _voxel_sampler_sampler : register(s0, space0);
[[vk::binding(3, 0)]]
Texture3D<float4> mip0_sampler : register(t3, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> shadow_sampler : register(t1, space0);
[[vk::binding(7, 0)]]
Texture1DArray<float4> gradients_sampler : register(t7, space0);
[[vk::binding(39, 0)]]
SamplerState _gradients_sampler_sampler : register(s7, space0);
[[vk::binding(8, 0)]]
Texture2D<float4> background_sampler : register(t8, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
static float3 volume_size;
static float3 ambient_size;
static float3 shadow_size;
static float eps;
uint3 texture_size(Texture3D<float4> tex, uint level, out uint param) {
    uint3 ret;
    tex.GetDimensions(level, ret.x, ret.y, ret.z, param);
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
float bayer(uint2 x) {
    uint2 xy = uint2(x.x ^ x.y, x.y);
    xy       = (xy | (xy << uint2(12u, 12u))) & uint2(61680u, 61680u);
    xy       = (xy | (xy >> uint2(6u, 6u))) & uint2(13107u, 13107u);
    xy       = (xy | (xy << uint2(3u, 3u))) & uint2(43690u, 43690u);
    return float((xy.y >> 1u) | xy.x) * 1.52588e-05f;
}
float3 get_offset_dither(float3 dir) {
    if (raymarch_dithering != 0u) {
        float bayer_value;
        if (checkerboard_rendering != 0u) {
            uint2 param = uint2(dispatch_index.y % 4u, (2u * (dispatch_index.x % 2u)) + (dispatch_index.y % 2u));
            bayer_value = bayer(param);
        } else {
            uint2 param_1 = uint2(dispatch_index.y % 4u, dispatch_index.x % 4u);
            bayer_value   = bayer(param_1);
        }
        return (dir * (bayer_value - 0.5f)) * raymarch_dithering_intensity;
    }
    return 0.0f.xxx;
}
float4 sample_voxel_data(float3 p, float3 size) {
    float3 uvw  = p / size;
    float4 data = voxel_sampler.SampleLevel(_voxel_sampler_sampler, uvw, 0.0f);
    return data;
}
float3 blackbody_color(float temperature) {
    float t = temperature;
    return float3(938.666687f, 3168.0f, 7509.3335f) / (exp(float3(18857.1426f, 28285.7148f, 37714.2852f) / t.xxx) - 1.0f.xxx);
}
float3 direct_sample_fire_color(float temperature) {
    if ((gradient_flags & 2u) != 0u) {
        return gradients_sampler.SampleLevel(_gradients_sampler_sampler, float2(temperature, 1.0f), 0.0f).xyz;
    }
    float param = temperature;
    return blackbody_color(param);
}
float4 get_fire_color(float previous_temperature, float temperature, bool hq_gradients, float smoke, float flames, float ignore_translucency) {
    float adj_temperature = flames_remap_offset + (flames_remap_scale * temperature);
    adj_temperature       = max(adj_temperature, 0.0f);
    if (flames_remap_clamp != 0u) {
        adj_temperature = min(adj_temperature, 1.0f);
    }
    adj_temperature   = pow(adj_temperature, flames_remap_ramp);
    float4 fire_color = 0.0f.xxxx;
    switch (flames_coloring_source) {
    case 0:
        {
            float adj_black_body = (adj_temperature * 4500.0f) * blackbody_scale;
            float param          = adj_black_body;
            fire_color           = float4(direct_sample_fire_color(param), 1.0f);
            break;
        }
    case 1:
        {
            fire_color = lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), flames_ramp_color, pow(adj_temperature.xxxx, float4(flames_r_ramp, flames_g_ramp, flames_b_ramp, 1.0f))) * 5.0f;
            break;
        }
    case 2:
        {
            if ((gradient_flags & 2u) != 0u) {
                float adj_prev_temperature = flames_remap_offset + (flames_remap_scale * previous_temperature);
                adj_prev_temperature       = max(adj_prev_temperature, 0.0f);
                if (flames_remap_clamp != 0u) {
                    adj_prev_temperature = min(adj_prev_temperature, 1.0f);
                }
                adj_prev_temperature   = pow(adj_prev_temperature, flames_remap_ramp);
                float lo_val           = min(adj_temperature, adj_prev_temperature);
                float hi_val           = max(adj_temperature, adj_prev_temperature);
                lo_val                 = clamp(lo_val, 0.001953125f, 0.994140625f);
                hi_val                 = clamp(hi_val, 0.005859375f, 0.998046875f);
                float delta            = max(hi_val - lo_val, 0.00390625f);
                float4 in_smoke_color  = gradients_sampler.SampleLevel(_gradients_sampler_sampler, float2(lo_val, 33.0f), 0.0f);
                float4 out_smoke_color = gradients_sampler.SampleLevel(_gradients_sampler_sampler, float2(lo_val + delta, 33.0f), 0.0f);
                fire_color             = (out_smoke_color - in_smoke_color) / (delta * 256.0f).xxxx;
            } else {
                fire_color = 0.0f.xxxx;
            }
            break;
        }
    }
    fire_color *= lerp(clamp((temperature - translucency_min) * (-translucency_scale), 0.0f, 1.0f), max(0.0f, translucency_min * 9.99999975e-05f), ignore_translucency);
    fire_color *= ((flames_masking_by_density * clamp(smoke, 0.0f, 1.0f)) + (flames_masking_by_flames * clamp(flames, 0.0f, 1.0f)));
    return fire_color;
}
float4 get_smoke_color(float previous_density, float density, float previous_temp, float temp, bool hq_gradients) {
    float adj_density = 0.0f;
    if (smoke_remap_by_temp != 0u) {
        adj_density = smoke_remap_offset_temp + (smoke_remap_scale_temp * temp);
    } else {
        adj_density = smoke_remap_offset + (smoke_remap_scale * density);
    }
    adj_density = 1.0f - clamp(adj_density, 0.0f, 1.0f);
    adj_density = pow(adj_density, smoke_remap_ramp);
    switch (smoke_coloring_source) {
    case 0:
        {
            return color_dense_smoke;
        }
    case 1:
        {
            return lerp(color_dense_smoke, color_thin_smoke, pow(adj_density.xxxx, float4(smoke_r_ramp, smoke_g_ramp, smoke_b_ramp, 1.0f)));
        }
    case 2:
        {
            if ((gradient_flags & 1u) == 0u) {
                return 0.0f.xxxx;
            }
            float prev_adj_density = 0.0f;
            if (smoke_remap_by_temp != 0u) {
                prev_adj_density = smoke_remap_offset_temp + (smoke_remap_scale_temp * previous_temp);
            } else {
                prev_adj_density = smoke_remap_offset + (smoke_remap_scale * previous_density);
            }
            prev_adj_density       = 1.0f - clamp(prev_adj_density, 0.0f, 1.0f);
            prev_adj_density       = pow(prev_adj_density, smoke_remap_ramp);
            float lo_val           = min(adj_density, prev_adj_density);
            float hi_val           = max(adj_density, prev_adj_density);
            lo_val                 = clamp(lo_val, 0.001953125f, 0.994140625f);
            hi_val                 = clamp(hi_val, 0.005859375f, 0.998046875f);
            float delta            = max(hi_val - lo_val, 0.00390625f);
            float4 in_smoke_color  = gradients_sampler.SampleLevel(_gradients_sampler_sampler, float2(lo_val, 32.0f), 0.0f);
            float4 out_smoke_color = gradients_sampler.SampleLevel(_gradients_sampler_sampler, float2(lo_val + delta, 32.0f), 0.0f);
            return (out_smoke_color - in_smoke_color) / (delta * 256.0f).xxxx;
        }
    }
    return 0.0f.xxxx;
}
float4 get_combustion_color(inout float flames, float previous_temperature, float temperature, inout float fuel, float previous_smoke, inout float smoke, float4 feature_mask, float accumulated_density, float light) {
    smoke                   = clamp(smoke, 0.0f, 1.0f);
    float3 smoke_color      = (20.0f.xxx * light) * max(feature_mask.x, feature_mask.y);
    float3 fuel_color       = 20.0f.xxx * max(feature_mask.x, feature_mask.y);
    float3 fuel_color_base  = color_fuel;
    float param             = previous_temperature;
    float param_1           = temperature;
    bool param_2            = raymarch_hqgradients != 0u;
    float param_3           = smoke;
    float param_4           = flames;
    float param_5           = 0.0f;
    float4 fire_color_base  = get_fire_color(param, param_1, param_2, param_3, param_4, param_5);
    float param_6           = previous_smoke;
    float param_7           = smoke;
    float param_8           = previous_temperature;
    float param_9           = temperature;
    bool param_10           = raymarch_hqgradients != 0u;
    float4 smoke_color_base = get_smoke_color(param_6, param_7, param_8, param_9, param_10);
    fuel_color *= (fuel_color_base * element_fuel_level);
    float3 fire_color = (fire_color_base.xyz * element_flames_level) * feature_mask.z;
    smoke_color *= (smoke_color_base.xyz * element_smoke_level);
    smoke *= element_smoke_level;
    fuel *= element_fuel_level;
    flames *= element_flames_level;
    float sum            = max(9.99999975e-05f, smoke + fuel);
    float a1             = smoke / sum;
    float a2             = fuel / sum;
    float fire_luminance = clamp(dot_native(fire_color, float3(0.298999995f, 0.587000012f, 0.143999994f)), 0.0f, 1.0f);
    float4 color         = ((((float4(smoke_color, 1.0f) * smoke) * smoke_color_base.w) * a1) + ((float4(fuel_color, 1.0f) * fuel) * a2)) + float4(fire_color * (1.0f + (((fire_luminance * flames_alpha) * fire_color_base.w) * 200.0f)), clamp((fire_luminance * flames_alpha) * fire_color_base.w, 0.0f, 1.0f));
    color.w              = clamp(color.w, 0.0f, 1.0f);
    return color;
}
float4 get_color_flames(float4 data) {
    float smoke  = data.x;
    float flames = data.w;
    flames       = clamp(flames, 0.0f, 1.0f);
    smoke        = clamp(smoke, 0.0f, 1.0f);
    smoke *= element_smoke_level;
    flames *= element_flames_level;
    return float4(flames, flames, flames, smoke);
}
float linearstep(float low, float high, float value) { return clamp((value - low) / (high - low), 0.0f, 1.0f); }
float4 raymarch(float3 dir, float3 ray_pos, float2 accelerator, float max_distance) {
    float3 param         = dir;
    float3 offset_dither = get_offset_dither(param);
    float3 orig          = ray_pos + ((volume_size * 0.5f) * scaling);
    float3 size          = volume_size * scaling;
    size -= 1.0f.xxx;
    orig -= 0.5f.xxx;
    float3 _sign     = float3(bool3(dir.x >= 0.0f.xxx.x, dir.y >= 0.0f.xxx.y, dir.z >= 0.0f.xxx.z));
    float3 localstep = (_sign * 2.0f) - 1.0f.xxx;
    float3 p_back    = size * (1.0f.xxx - _sign);
    float3 p_front   = size * _sign;
    float3 t_back    = (p_back - orig) / dir;
    float3 t_front   = (p_front - orig) / dir;
    size += 1.0f.xxx;
    orig += 0.5f.xxx;
    float3 _1111   = abs(dir);
    bool3 zero_dir = bool3(_1111.x < 9.99999996e-13f.xxx.x, _1111.y < 9.99999996e-13f.xxx.y, _1111.z < 9.99999996e-13f.xxx.z);
    t_back         = float3(zero_dir.x ? (-999999.0f).xxx.x : t_back.x, zero_dir.y ? (-999999.0f).xxx.y : t_back.y, zero_dir.z ? (-999999.0f).xxx.z : t_back.z);
    t_front        = float3(zero_dir.x ? 999999.0f.xxx.x : t_front.x, zero_dir.y ? 999999.0f.xxx.y : t_front.y, zero_dir.z ? 999999.0f.xxx.z : t_front.z);
    float t_entry  = max(max(t_back.x, t_back.y), t_back.z);
    float t_exit   = min(min(t_front.x, t_front.y), t_front.z);
    float3 p_entry = orig + (dir * t_entry);
    float3 p_exit  = orig + (dir * t_exit);
    if (t_entry > t_exit) {
        return 0.0f.xxxx;
    }
    float3 pos                 = orig + (dir * max(t_entry, 0.0f));
    float3 pos_prev            = pos;
    float3 param_1             = pos_prev + offset_dither;
    float3 param_2             = size;
    float4 d_prev              = sample_voxel_data(param_1, param_2);
    float4 sample_prev         = 0.0f.xxxx;
    float2 s_mask_prev         = 0.0f.xx;
    float flames_prev          = 0.0f;
    float4 shadow_prev         = 0.0f.xxxx;
    float4 feature_mask        = 1.0f.xxxx;
    float param_3              = d_prev.w;
    float param_4              = d_prev.y;
    float param_5              = d_prev.y;
    float param_6              = d_prev.z;
    float param_7              = d_prev.x;
    float param_8              = d_prev.x;
    float4 param_9             = feature_mask;
    float param_10             = 0.0f;
    float param_11             = 0.0f;
    float4 _1212               = get_combustion_color(param_3, param_4, param_5, param_6, param_7, param_8, param_9, param_10, param_11);
    sample_prev                = _1212;
    float4 param_12            = d_prev;
    flames_prev                = get_color_flames(param_12).x;
    float3 t                   = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (localstep * 0.5f)) - orig) / dir;
    float3 delta               = abs(1.0f.xxx / dir);
    float3 original_pos        = pos;
    float initial_distance     = 10000.0f;
    float extra_dist           = length_native(ray_pos - p_entry);
    float transmittance        = 1.0f;
    int clip_num               = 8;
    float4 c                   = 0.0f.xxxx;
    float2 masking             = 0.0f.xx;
    float f                    = 0.0f;
    int steps                  = 0;
    bool initialized           = false;
    float4 prev_data2          = 0.0f.xxxx;
    float4 prev_data3          = 0.0f.xxxx;
    float4 prev_prev_data2     = 0.0f.xxxx;
    float4 prev_prev_data3     = 0.0f.xxxx;
    int init                   = 5;
    float accumulated_density  = 0.0f;
    float accumulated_distance = 0.0f;
    float2 s_mask2;
    float2 s_mask3;
    for (;;) {
        float tmin        = min(min(t.x, t.y), t.z);
        float dist_to_cam = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
        bool _1299        = (length_native(original_pos - pos) >= (t_exit - t_entry)) || (dist_to_cam > max_distance);
        bool _1307;
        if (!_1299) {
            _1307 = c.w >= 0.999899983f;
        } else {
            _1307 = _1299;
        }
        if (_1307) {
            float current_distance = length_native(original_pos - pos) + extra_dist;
            break;
        }
        pos_prev            = pos;
        float step_len      = min(raymarch_step_len, max_distance - dist_to_cam);
        float real_step_len = max(step_len, 0.100000001f);
        pos += (dir * real_step_len);
        float3 mid      = (pos_prev + pos) * 0.5f;
        float dt        = length_native(pos - pos_prev);
        float3 param_13 = mid + offset_dither;
        float3 param_14 = size;
        float4 data2    = sample_voxel_data(param_13, param_14);
        accumulated_density += (real_step_len * data2.x);
        accumulated_distance += real_step_len;
        float4 data3          = data2;
        float3 emissive2      = 0.0f.xxx;
        float3 emissive3      = 0.0f.xxx;
        float ambient_shadow  = 0.0f;
        float3 shadow         = 0.0f.xxx;
        float4 feature_mask_1 = 1.0f.xxxx;
        float4 shadow2        = 0.0f.xxxx;
        float4 shadow3        = 0.0f.xxxx;
        s_mask2.x             = shadow2.w;
        s_mask2.y             = data2.x;
        s_mask3.x             = shadow2.w;
        s_mask3.y             = data3.x;
        shadow                = min(shadow2.xyz, shadow3.xyz);
        float3 uvw            = pos / size;
        float light           = ((length_native(orig - pos) - length_native(ray_pos)) + length_native(size * 0.5f)) * 0.00700000022f;
        light                 = 0.0199999996f + (1.0f * exp(-light));
        float param_15        = data2.w;
        float param_16        = prev_data3.y;
        float param_17        = data2.y;
        float param_18        = data2.z;
        float param_19        = prev_data2.x;
        float param_20        = data2.x;
        float4 param_21       = feature_mask_1;
        float param_22        = accumulated_density;
        float param_23        = light;
        float4 _1445          = get_combustion_color(param_15, param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23);
        float4 s2             = _1445;
        float param_24        = data3.w;
        float param_25        = data2.y;
        float param_26        = data3.y;
        float param_27        = data3.z;
        float param_28        = prev_data3.x;
        float param_29        = data3.x;
        float4 param_30       = feature_mask_1;
        float param_31        = accumulated_density;
        float param_32        = light;
        float4 _1479          = get_combustion_color(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32);
        float4 s3             = _1479;
        float4 param_33       = data2;
        float flames2         = get_color_flames(param_33).x;
        float4 param_34       = data3;
        float flames3         = get_color_flames(param_34).x;
        shadow_prev           = shadow3;
        if (clip_num > 0) {
            float dist2       = dot_native((mid - ((volume_size * 0.5f) * scaling)) - ray_pos, cam_f);
            float dist3       = dot_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos, cam_f);
            float smooth_size = 1.0f;
            s2 *= smoothstep(-smooth_size, smooth_size, dist2);
            s3 *= smoothstep(-smooth_size, smooth_size, dist3);
            clip_num--;
        }
        float4 s1            = sample_prev;
        float2 s_mask1       = s_mask_prev;
        float flames1        = flames_prev;
        sample_prev          = s3;
        flames_prev          = flames3;
        s_mask_prev          = s_mask3;
        float4 color_step_1  = s1 * (1.0f - c.w);
        float4 color_step_2  = s2 * (1.0f - (c.w + ((0.5f * dt) * color_step_1.w)));
        float4 color_step_3  = s2 * (1.0f - (c.w + ((0.5f * dt) * color_step_2.w)));
        float4 color_step_4  = s3 * (1.0f - (c.w + (dt * color_step_3.w)));
        float4 current_color = (((color_step_1 + (color_step_2 * 2.0f)) + (color_step_3 * 2.0f)) + color_step_4) * (dt / 6.0f);
        float flame_step_1   = flames1 * (1.0f - f);
        float flame_step_2   = flames2 * (1.0f - (f + ((0.5f * dt) * flame_step_1)));
        float flame_step_3   = flames2 * (1.0f - (f + ((0.5f * dt) * flame_step_2)));
        float flame_step_4   = flames3 * (1.0f - (f + (dt * flame_step_3)));
        float current_flames = (dt / 6.0f) * (((flame_step_1 + (2.0f * flame_step_2)) + (2.0f * flame_step_3)) + flame_step_4);
        float2 m1            = s_mask1 * (1.0f - masking.y);
        float2 m2            = s_mask2 * (1.0f - (masking.y + ((0.5f * dt) * m1.y)));
        float2 m3            = s_mask2 * (1.0f - (masking.y + ((0.5f * dt) * m2.y)));
        float2 m4            = s_mask3 * (1.0f - (masking.y + (dt * m3.y)));
        float2 current_mask  = (((m1 + (m2 * 2.0f)) + (m3 * 2.0f)) + m4) * (dt / 6.0f);
        masking += current_mask;
        c += current_color;
        f += current_flames;
        transmittance *= (1.0f - current_color.w);
        steps++;
        prev_prev_data2 = prev_data2;
        prev_prev_data3 = prev_data3;
        prev_data2      = data2;
        prev_data3      = data3;
        continue;
    }
    float param_35   = masking_reference - (masking_width * 0.5f);
    float param_36   = masking_reference + (masking_width * 0.5f);
    float param_37   = masking.x * 0.100000001f;
    float remap_mask = 1.0f - linearstep(param_35, param_36, param_37);
    c                = clamp(c, 0.0f.xxxx, float4(1000.0f, 1000.0f, 1000.0f, 1.0f));
    return c;
}
float smin(inout float a, inout float b, float k) {
    a = pow(a, k);
    b = pow(b, k);
    return pow((a * b) / (a + b), 1.0f / k);
}
void comp_main() {
    uint _112_dummy_parameter;
    volume_size = float3(int3(texture_size(voxel_sampler, uint(0), _112_dummy_parameter)));
    uint _118_dummy_parameter;
    ambient_size = float3(int3(texture_size(mip0_sampler, uint(0), _118_dummy_parameter)));
    uint _124_dummy_parameter;
    shadow_size = float3(int3(texture_size(shadow_sampler, uint(0), _124_dummy_parameter)));
    eps         = 9.99999975e-05f;
    int2 index  = pixel_offset + int2(dispatch_index.xy);
    if (checkerboard_rendering != 0u) {
        int checker = int((dispatch_index.y + uint(frame_oddness)) % 2u);
        index.x     = (2 * index.x) + checker;
    }
    float2 uv              = (float2(index) + camera_pixel_offset) / image_size;
    float2 ndc             = (uv * 2.0f) - 1.0f.xx;
    float2 param           = ndc;
    float3 ray_direction   = camera_direction(param);
    float2 param_1         = ndc;
    float3 ray_position    = camera_position(param_1);
    float4 color           = 0.0f.xxxx;
    float4 color_colliders = default_background;
    float max_distance     = 1e+09f;
    if (show_shapes != 0u) {
        color_colliders = background_sampler.Load(int3(index, 0));
        if (color_colliders.w > 50000.0f) {
            color_colliders.w = 0.0f;
            max_distance      = 1e+09f;
        } else {
            max_distance      = color_colliders.w;
            color_colliders.w = sdf_alpha;
            float4 _1915      = color_colliders;
            float3 _1917      = _1915.xyz * sdf_alpha;
            color_colliders.x = _1917.x;
            color_colliders.y = _1917.y;
            color_colliders.z = _1917.z;
        }
    }
    ray_direction     = normalize_native(ray_direction);
    float4 back_color = 0.0f.xxxx;
    if (render_volume != 0u) {
        float3 param_2 = ray_direction;
        float3 param_3 = ray_position;
        float2 param_4 = 0.0f.xx;
        float param_5  = max_distance;
        color          = raymarch(param_2, param_3, param_4, param_5);
    }
    float smoke_alpha = color.w;
    float4 _1946      = color;
    float3 _1948      = _1946.xyz * show_volumetric;
    color.x           = _1948.x;
    color.y           = _1948.y;
    color.z           = _1948.z;
    color_colliders *= (1.0f - (volumetric_mask_a * color.w));
    color                   = lerp(color, float4((color_colliders.xyz * (1.0f - (color.w * volumetric_mask_rgb))) + color.xyz, 1.0f), color_colliders.w.xxxx);
    color.w                 = lerp(color_colliders.w, color.w, show_volumetric);
    float4 final_color      = color;
    float4 background_color = (background_sampler.Load(int3(index, 0)) * composite_background) * (1.0f - (volumetric_mask_a * smoke_alpha));
    float _2033             = color.w;
    float4 _2036            = color;
    float3 _2038            = (background_color.xyz * (1.0f - _2033)) + _2036.xyz;
    color.x                 = _2038.x;
    color.y                 = _2038.y;
    color.z                 = _2038.z;
    color.w                 = min(1.0f, color.w);
    float intensity         = 9.99999975e-05f + dot_native(float3(0.298999995f, 0.587000012f, 0.114f), color.xyz);
    float param_8           = intensity;
    float param_9           = 20.0f;
    float param_10          = 8.0f;
    float _2062             = smin(param_8, param_9, param_10);
    float capped_intensity  = _2062;
    float4 _2069            = color;
    float3 _2071            = _2069.xyz * lerp(1.0f, capped_intensity / intensity, step(1.0f, intensity));
    color.x                 = _2071.x;
    color.y                 = _2071.y;
    color.z                 = _2071.z;
    color.w                 = clamp(color.w, 0.0f, 1.0f);
    float4 _2152            = color;
    float3 _2155            = min(_2152.xyz, 10000.0f.xxx);
    color.x                 = _2155.x;
    color.y                 = _2155.y;
    color.z                 = _2155.z;
    raytrace_image[index]   = color;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
