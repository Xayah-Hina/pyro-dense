/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float3 cam_f : packoffset(c0);
    float3 cam_r : packoffset(c1);
    float3 cam_u : packoffset(c2);
    float3 cam_pos : packoffset(c3);
    uint checkerboard_rendering : packoffset(c3.w);
    float scaling : packoffset(c4);
    uint raymarch_dithering : packoffset(c4.y);
    float raymarch_dithering_intensity : packoffset(c4.z);
    uint use_orthographic : packoffset(c4.w);
    float orthographic_width : packoffset(c5);
    float scattering_intensity_ground : packoffset(c5.y);
    float3 precomputed_light_dir : packoffset(c6);
    uint use_precomputed_light_dir : packoffset(c6.w);
    int frame_oddness : packoffset(c7);
    int2 pixel_offset : packoffset(c7.z);
    int light_mode : packoffset(c8);
    float3 light_position : packoffset(c9);
    float3 light_dir : packoffset(c10);
    float3 light_color : packoffset(c11);
    float light_cone_ramp : packoffset(c11.w);
    float light_bulb_size : packoffset(c12);
    float light_inherit_sun : packoffset(c12.y);
    float opening_angle : packoffset(c12.z);
    float opening_angle_pen : packoffset(c12.w);
    float3 ambient_color : packoffset(c13);
    float ambient_inherit_sky : packoffset(c13.w);
    float3 ground_grid_color : packoffset(c14);
    float3 ground_primary : packoffset(c15);
    float3 ground_secondary : packoffset(c16);
    float3 ground_major_grid : packoffset(c17);
    float3 ground_minor_grid : packoffset(c18);
    float3 ground_axis_x : packoffset(c19);
    float3 ground_axis_y : packoffset(c20);
    float ground_axis_thickness : packoffset(c20.w);
    float ground_major_thickness : packoffset(c21);
    float ground_minor_thickness : packoffset(c21.y);
    float ground_grid_smoothing : packoffset(c21.z);
    float ground_distance : packoffset(c21.w);
    float ground_scale : packoffset(c22);
    float ground_shadow : packoffset(c22.y);
    int ground_style : packoffset(c22.z);
    float3 light_counter_offset : packoffset(c23);
    float ground_lit_radius : packoffset(c23.w);
    uint unlit : packoffset(c24);
    int shadow_pass : packoffset(c24.y);
};
[[vk::binding(0, 0)]]
Texture3D<float4> voxel_sampler : register(t0, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> mip0_sampler : register(t1, space0);
[[vk::binding(33, 0)]]
SamplerState _mip0_sampler_sampler : register(s1, space0);
[[vk::binding(2, 0)]]
Texture3D<float4> mip1_sampler : register(t2, space0);
[[vk::binding(34, 0)]]
SamplerState _mip1_sampler_sampler : register(s2, space0);
[[vk::binding(4, 0)]]
Texture2D<float4> sky_palette : register(t4, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
[[vk::binding(3, 0)]]
Texture2D<float4> background_sampler : register(t3, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
static float3 volume_size;
static float3 ambient_size;
float mod(float x, float y) { return x - y * floor(x / y); }
float2 mod(float2 x, float2 y) { return x - y * floor(x / y); }
float3 mod(float3 x, float3 y) { return x - y * floor(x / y); }
float4 mod(float4 x, float4 y) { return x - y * floor(x / y); }
uint3 texture_size(Texture3D<float4> tex, uint level, out uint param) {
    uint3 ret;
    tex.GetDimensions(level, ret.x, ret.y, ret.z, param);
    return ret;
}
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
float2 box_intersection(float3 ro, float3 rd, float3 rad) {
    float3 m       = 1.0f.xxx / rd;
    float3 n       = m * ro;
    float3 k       = abs(m) * rad;
    float3 t1      = (-n) - k;
    float3 t2      = (-n) + k;
    float3 _263    = abs(rd);
    bool3 zero_dir = bool3(_263.x < 9.99999996e-13f.xxx.x, _263.y < 9.99999996e-13f.xxx.y, _263.z < 9.99999996e-13f.xxx.z);
    t1             = float3(zero_dir.x ? (-999999.0f).xxx.x : t1.x, zero_dir.y ? (-999999.0f).xxx.y : t1.y, zero_dir.z ? (-999999.0f).xxx.z : t1.z);
    t2             = float3(zero_dir.x ? 999999.0f.xxx.x : t2.x, zero_dir.y ? 999999.0f.xxx.y : t2.y, zero_dir.z ? 999999.0f.xxx.z : t2.z);
    float t_near   = max(max(t1.x, t1.y), t1.z);
    float t_far    = min(min(t2.x, t2.y), t2.z);
    return float2(t_near, t_far);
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
float get_lighting_shadow(float3 pos1, float3 dir, float max_distance) {
    float3 pos                 = pos1 + light_counter_offset;
    float ndot_l               = clamp(dot_native(dir, float3(0.0f, 0.0f, 1.0f)), 0.0f, 1.0f);
    int3 size                  = int3(volume_size * scaling);
    float3 param               = pos;
    float3 param_1             = dir;
    float3 param_2             = (float3(size) + 1.0f.xxx) / 2.0f.xxx;
    float2 intersect           = box_intersection(param, param_1, param_2);
    float distance_attenuation = 1.0f;
    float distance_to_light    = length_native(pos - (light_position - float3(int3((volume_size * scaling) * 0.5f))));
    if (light_mode == 0) {
        distance_to_light = 1e+09f;
    } else {
        distance_to_light         = max(0.0f, max_distance - light_bulb_size);
        float light_source_radius = light_bulb_size;
        float sum_sq              = (distance_to_light * distance_to_light) + (light_source_radius * light_source_radius);
        distance_attenuation      = 20000.0f / (sum_sq + (distance_to_light * sqrt(sum_sq)));
    }
    bool _1146 = intersect.x > intersect.y;
    bool _1153;
    if (!_1146) {
        _1153 = intersect.y < 0.0f;
    } else {
        _1153 = _1146;
    }
    bool _1159;
    if (_1153) {
        _1159 = light_mode == 0;
    } else {
        _1159 = _1153;
    }
    if (_1159) {
        return 1.0f;
    }
    float lighting = 0.0f;
    if (light_mode == 0) {
        lighting = ndot_l * distance_attenuation;
    } else if (light_mode == 1) {
        lighting = distance_attenuation;
    } else {
        float angle     = dot_native(light_dir, dir);
        float intensity = clamp((angle - opening_angle) / (opening_angle_pen - opening_angle), 0.0f, 1.0f);
        lighting        = (ndot_l * distance_attenuation) * pow(intensity, light_cone_ramp);
    }
    float attenuation = 1.0f;
    if (distance_to_light > intersect.x) {
        float3 param_3      = 1.0f.xxx;
        float3 off_dith     = get_offset_dither(param_3);
        float3 entry_point  = pos + (dir * intersect.x);
        float scan_distance = intersect.y - intersect.x;
        entry_point += ((float3(size) + 1.0f.xxx) / 2.0f.xxx);
        float stepped_distance   = 0.0f + (off_dith.x * 2.0f);
        float3 step_dir          = dir * 1.0f;
        float3 curpos            = entry_point;
        float integrated_density = 0.0f;
        float old_sample         = 0.0f;
        float3 inv_size          = 1.0f.xxx / float3(size);
        float step_length        = length_native(step_dir);
        if (light_mode != 0) {
            scan_distance = min(scan_distance, length_native(entry_point - light_position));
        }
        while (stepped_distance < (scan_distance - 64.0f)) {
            curpos += step_dir;
            stepped_distance += step_length;
            float3 loc_intensity = (float3(size) * 0.5f) - abs(curpos - (float3(size) * 0.5f));
            float3 uvw           = (curpos + 0.5f.xxx) * inv_size;
            float4 all_samples   = mip1_sampler.SampleLevel(_mip1_sampler_sampler, uvw, 0.0f);
            float new_sample     = all_samples.x;
            new_sample *= step_length;
            new_sample *= smoothstep(0.0f, 8.0f, min(min(loc_intensity.x, loc_intensity.y), loc_intensity.z));
            integrated_density += ((old_sample + new_sample) / 2.0f);
            old_sample = new_sample;
        }
        attenuation = exp(((-integrated_density) * ground_shadow) * lighting);
    }
    if (light_mode != 0) {
        attenuation *= smoothstep(0.0f, 5.0f, light_position.z);
    }
    return attenuation;
}
float4 get_shadow(float2 ndc, float3 ray_position, float3 ray_direction, float2 invdim, float3 background_color, bool black) {
    if (ray_direction.z >= 0.0f) {
        return 0.0f.xxxx;
    }
    float ray_dist = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position.z;
    float t        = ray_dist / ray_direction.z;
    bool _1421     = t <= 0.0f;
    bool _1428;
    if (_1421) {
        _1428 = !(use_orthographic != 0u);
    } else {
        _1428 = _1421;
    }
    if (_1428) {
        return 0.0f.xxxx;
    }
    float3 background_color0 = background_color;
    float3 position          = ray_position + (ray_direction * t);
    float2 uv                = position.xy;
    float2 p_r;
    float2 p_u;
    if (use_orthographic != 0u) {
        float2 param          = ndc + float2(2.0f * invdim.x, 0.0f);
        float3 ray_position_r = camera_position(param);
        float2 param_1        = ndc + float2(0.0f, 2.0f * invdim.y);
        float3 ray_position_u = camera_position(param_1);
        float ray_dist_r      = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position_r.z;
        float ray_dist_u      = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position_u.z;
        float t_r             = ray_dist_r / ray_direction.z;
        float t_u             = ray_dist_u / ray_direction.z;
        p_r                   = (ray_position_r + (ray_direction * t_r)).xy;
        p_u                   = (ray_position_u + (ray_direction * t_u)).xy;
    } else {
        float2 param_2         = ndc + float2(2.0f * invdim.x, 0.0f);
        float3 ray_direction_r = camera_direction(param_2);
        float2 param_3         = ndc + float2(0.0f, 2.0f * invdim.y);
        float3 ray_direction_u = camera_direction(param_3);
        float t_r_1            = ray_dist / ray_direction_r.z;
        float t_u_1            = ray_dist / ray_direction_u.z;
        p_r                    = (ray_position + (ray_direction_r * t_r_1)).xy;
        p_u                    = (ray_position + (ray_direction_u * t_u_1)).xy;
    }
    float3 light_intensity = 0.0f.xxx;
    if (light_mode == 0) {
        float3 l_dir = light_dir;
        if (use_precomputed_light_dir != 0u) {
            l_dir = precomputed_light_dir;
        }
        float3 param_4  = position;
        float3 param_5  = l_dir;
        float param_6   = 10000.0f;
        light_intensity = get_lighting_shadow(param_4, param_5, param_6).xxx;
    } else if (light_mode == 1) {
        float3 l_dir_1 = (light_position - float3(int3((volume_size * scaling) * 0.5f))) - position;
        float len      = length_native(l_dir_1);
        l_dir_1 /= (len + 0.00100000005f).xxx;
        float3 param_7  = position;
        float3 param_8  = l_dir_1;
        float param_9   = len;
        light_intensity = get_lighting_shadow(param_7, param_8, param_9).xxx;
    } else if (light_mode == 2) {
        float3 l_dir_2 = (light_position - float3(int3((volume_size * scaling) * 0.5f))) - position;
        float len_1    = length_native(l_dir_2);
        l_dir_2 /= (len_1 + 0.00100000005f).xxx;
        float3 param_10 = position;
        float3 param_11 = l_dir_2;
        float param_12  = len_1;
        light_intensity = get_lighting_shadow(param_10, param_11, param_12).xxx;
    } else {
        light_intensity = 1.0f.xxx;
    }
    if (light_mode == 99) {
        background_color0 = 0.0f.xxx;
    }
    return float4(background_color0 + max(0.0f.xxx, 1.0f.xxx - light_intensity), 1.0f);
}
float2 tri(float2 x) {
    float2 h = frac(x * 0.5f) - 0.5f.xx;
    return 1.0f.xx - (abs(h) * 2.0f);
}
float checkerboard(float2 uv, float2 ddx, float2 ddy) {
    float2 w       = max(abs(ddx), abs(ddy)) + 0.00999999978f.xx;
    float2 param   = uv + (w * 0.5f);
    float2 param_1 = uv - (w * 0.5f);
    float2 i       = (tri(param) - tri(param_1)) / w;
    return 0.5f - ((0.5f * i.x) * i.y);
}
float noise_in3_d_out1_d(float3 x) {
    float3 p  = floor(x);
    float3 f  = frac(x);
    f         = (f * f) * (3.0f.xxx - (f * 2.0f));
    float n   = dot_native(float3(1.0f, 157.0f, 113.0f), p);
    float4 v1 = frac(sin(n.xxxx + float4(0.0f, 1.0f, 157.0f, 158.0f)) * 753.545288f);
    float4 v2 = frac(sin(n.xxxx + float4(113.0f, 114.0f, 270.0f, 271.0f)) * 753.545288f);
    float4 v3 = lerp(v1, v2, f.z.xxxx);
    float2 v4 = lerp(v3.xy, v3.zw, f.y.xx);
    return lerp(v4.x, v4.y, f.x);
}
float noise_fbm_in3_d_out1_d(inout float3 p) {
    p              = mul(p, float3x3(float3(0.288623571f, 0.699722707f, 0.653517067f), float3(0.0699749365f, 0.665323734f, -0.743268371f), float3(-0.954882145f, 0.260254562f, 0.14306505f)));
    float3 param   = p;
    float3 param_1 = p * 2.0f;
    float3 param_2 = p * 4.0f;
    float3 param_3 = p * 8.0f;
    return dot_native(float4(noise_in3_d_out1_d(param), noise_in3_d_out1_d(param_1), noise_in3_d_out1_d(param_2), noise_in3_d_out1_d(param_3)), float4(0.5f, 0.25f, 0.125f, 0.0599999987f));
}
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
float3 get_emissive_background(float3 pos1) {
    float3 pos         = pos1 + light_counter_offset;
    int3 size          = int3(volume_size * scaling);
    float3 entry_point = pos;
    entry_point += ((float3(size) + 0.0f.xxx) / 2.0f.xxx);
    float3 inv_size = 1.0f.xxx / float3(size);
    float3 curpos   = (entry_point + 0.5f.xxx) * inv_size;
    float dist      = smoothstep(0.550000012f, 0.449999988f, length_native(curpos.xy - 0.5f.xx));
    curpos.x        = clamp(curpos.x, 0.0500000007f, 0.949999988f);
    curpos.y        = clamp(curpos.y, 0.0500000007f, 0.949999988f);
    curpos.z        = clamp((-ground_distance) * inv_size.z, 0.00999999978f, 0.99000001f);
    float3 param    = curpos;
    float3 param_1  = ambient_size;
    float3 emissive = sample_tricubic(mip0_sampler, _mip0_sampler_sampler, param, param_1).yzw * scattering_intensity_ground;
    return emissive * dist;
}
float4 get_lighting_background(float3 pos1, float3 dir, float max_distance) {
    float3 pos                 = pos1 + light_counter_offset;
    float ndot_l               = clamp(dot_native(dir, float3(0.0f, 0.0f, 1.0f)), 0.0f, 1.0f);
    int3 size                  = int3(volume_size * scaling);
    float3 param               = pos;
    float3 param_1             = dir;
    float3 param_2             = (float3(size) + 1.0f.xxx) / 2.0f.xxx;
    float2 intersect           = box_intersection(param, param_1, param_2);
    float distance_attenuation = 1.0f;
    float distance_to_light    = length_native(pos - (light_position - float3(int3((volume_size * scaling) * 0.5f))));
    if (light_mode == 0) {
        distance_to_light = 1e+09f;
    } else {
        distance_to_light         = max(0.0f, max_distance - light_bulb_size);
        float light_source_radius = light_bulb_size;
        float sum_sq              = (distance_to_light * distance_to_light) + (light_source_radius * light_source_radius);
        distance_attenuation      = 20000.0f / (sum_sq + (distance_to_light * sqrt(sum_sq)));
    }
    bool _841 = intersect.x > intersect.y;
    bool _848;
    if (!_841) {
        _848 = intersect.y < 0.0f;
    } else {
        _848 = _841;
    }
    bool _854;
    if (_848) {
        _854 = light_mode == 0;
    } else {
        _854 = _848;
    }
    if (_854) {
        return float4(ndot_l.xxx, 0.0f) * distance_attenuation;
    }
    float attenuation = 1.0f;
    if (distance_to_light > intersect.x) {
        float3 param_3      = 1.0f.xxx;
        float3 off_dith     = get_offset_dither(param_3);
        float3 entry_point  = pos + (dir * intersect.x);
        float scan_distance = intersect.y - intersect.x;
        entry_point += ((float3(size) + 1.0f.xxx) / 2.0f.xxx);
        float stepped_distance   = 0.0f + (off_dith.x * 2.0f);
        float3 step_dir          = dir * 1.0f;
        float3 curpos            = entry_point;
        float integrated_density = 0.0f;
        float old_sample         = 0.0f;
        float3 inv_size          = 1.0f.xxx / float3(size);
        float step_length        = length_native(step_dir);
        if (light_mode != 0) {
            scan_distance = min(scan_distance, length_native(entry_point - light_position));
        }
        while (stepped_distance < (scan_distance - 64.0f)) {
            curpos += step_dir;
            stepped_distance += step_length;
            float3 loc_intensity = (float3(size) * 0.5f) - abs(curpos - (float3(size) * 0.5f));
            float3 uvw           = (curpos + 0.5f.xxx) * inv_size;
            float4 all_samples   = mip1_sampler.SampleLevel(_mip1_sampler_sampler, uvw, 0.0f);
            float new_sample     = all_samples.x;
            new_sample *= step_length;
            new_sample *= smoothstep(0.0f, 8.0f, min(min(loc_intensity.x, loc_intensity.y), loc_intensity.z));
            integrated_density += ((old_sample + new_sample) / 2.0f);
            old_sample = new_sample;
        }
        attenuation = exp((-integrated_density) * ground_shadow);
    }
    if (light_mode != 0) {
        attenuation *= smoothstep(0.0f, 5.0f, light_position.z);
    }
    float lighting = 0.0f;
    if (light_mode == 0) {
        lighting = (ndot_l * attenuation) * distance_attenuation;
    } else if (light_mode == 1) {
        lighting = attenuation * distance_attenuation;
    } else {
        float angle     = dot_native(light_dir, dir);
        float intensity = clamp((angle - opening_angle) / (opening_angle_pen - opening_angle), 0.0f, 1.0f);
        lighting        = ((ndot_l * attenuation) * distance_attenuation) * pow(intensity, light_cone_ramp);
    }
    return float4(lighting.xxx, clamp(1.0f - attenuation, 0.0f, 1.0f));
}
float4 get_background(float2 ndc, float3 ray_position, float3 ray_direction, float2 invdim, inout float3 background_color) {
    if (ray_direction.z >= 0.0f) {
        return 0.0f.xxxx;
    }
    float ray_dist = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position.z;
    float t        = ray_dist / ray_direction.z;
    bool _1749     = t <= 0.0f;
    bool _1756;
    if (_1749) {
        _1756 = !(use_orthographic != 0u);
    } else {
        _1756 = _1749;
    }
    if (_1756) {
        return 0.0f.xxxx;
    }
    float3 position = ray_position + (ray_direction * t);
    float2 uv       = position.xy;
    float2 p_r;
    float2 p_u;
    if (use_orthographic != 0u) {
        float2 param          = ndc + float2(2.0f * invdim.x, 0.0f);
        float3 ray_position_r = camera_position(param);
        float2 param_1        = ndc + float2(0.0f, 2.0f * invdim.y);
        float3 ray_position_u = camera_position(param_1);
        float ray_dist_r      = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position_r.z;
        float ray_dist_u      = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position_u.z;
        float t_r             = ray_dist_r / ray_direction.z;
        float t_u             = ray_dist_u / ray_direction.z;
        p_r                   = (ray_position_r + (ray_direction * t_r)).xy;
        p_u                   = (ray_position_u + (ray_direction * t_u)).xy;
    } else {
        float2 param_2         = ndc + float2(2.0f * invdim.x, 0.0f);
        float3 ray_direction_r = camera_direction(param_2);
        float2 param_3         = ndc + float2(0.0f, 2.0f * invdim.y);
        float3 ray_direction_u = camera_direction(param_3);
        float t_r_1            = ray_dist / ray_direction_r.z;
        float t_u_1            = ray_dist / ray_direction_u.z;
        p_r                    = (ray_position + (ray_direction_r * t_r_1)).xy;
        p_u                    = (ray_position + (ray_direction_u * t_u_1)).xy;
    }
    float3 ground_color = 0.0f.xxx;
    if (ground_style == 2) {
        float scale    = 9.99999975e-05f + ground_scale;
        float2 ddx     = ((p_r - uv) * scale) * 2.0f;
        float2 ddy     = ((p_u - uv) * scale) * 2.0f;
        float2 param_4 = uv * scale;
        float2 param_5 = ddx;
        float2 param_6 = ddy;
        float pattern  = checkerboard(param_4, param_5, param_6);
        ground_color   = lerp(ground_primary, ground_secondary, pattern.xxx);
    } else if (ground_style == 1) {
        float scale_1             = ground_scale * 0.100000001f;
        float2 ddx_1              = (p_r - uv) * scale_1;
        float2 ddy_1              = (p_u - uv) * scale_1;
        float2 w                  = abs(ddx_1) + abs(ddy_1);
        float2 p                  = uv * scale_1;
        float2 pr_minor           = mod(p + 0.0500000007f.xx, 0.100000001f.xx) - 0.0500000007f.xx;
        float2 pr_major           = mod(p + 0.5f.xx, 1.0f.xx) - 0.5f.xx;
        float fade_radius_minor   = 20.0f;
        float fade_radius_major   = 40.0f;
        float d                   = length_native(float2(p.x, p.y));
        float line_strength_minor = exp(-pow(d / fade_radius_minor, 2.0f));
        float line_strength_major = exp(-pow(d / fade_radius_major, 2.0f));
        float line_strength_axis  = smoothstep(100000.0f, 10000.0f, d);
        float2 s_axis             = 1.0f.xx - smoothstep(w * (-ground_grid_smoothing), w * ground_grid_smoothing, abs(p) - (w * (0.5f * ground_axis_thickness)));
        float2 s_minor            = 1.0f.xx - smoothstep(w * (-ground_grid_smoothing), w * ground_grid_smoothing, abs(pr_minor) - (w * (0.5f * ground_minor_thickness)));
        float2 s_major            = 1.0f.xx - smoothstep(w * (-ground_grid_smoothing), w * ground_grid_smoothing, abs(pr_major) - (w * (0.5f * ground_major_thickness)));
        s_axis *= line_strength_axis;
        s_minor *= line_strength_minor;
        s_major *= line_strength_major;
        float3 c     = ground_grid_color;
        c            = lerp(ground_minor_grid, c, line_strength_minor.xxx);
        c            = lerp(c, ground_minor_grid, s_minor.x.xxx);
        c            = lerp(c, ground_minor_grid, s_minor.y.xxx);
        c            = lerp(c, ground_major_grid, s_major.x.xxx);
        c            = lerp(c, ground_major_grid, s_major.y.xxx);
        c            = lerp(c, ground_axis_y, s_axis.x.xxx);
        c            = lerp(c, ground_axis_x, s_axis.y.xxx);
        ground_color = c;
    } else if (ground_style == 3) {
        float aa_scale = lerp(1.0f, 0.0f, abs(dot_native(ray_direction, float3(0.0f, 0.0f, 1.0f))));
        aa_scale *= clamp(0.00100000005f * t, 0.0f, 1.0f);
        float scale_2   = 9.99999975e-05f + ground_scale;
        float3 param_7  = float3((position.xy * scale_2) * 4.0f, 0.5f);
        float _2173     = noise_fbm_in3_d_out1_d(param_7);
        float pattern_1 = _2173;
        pattern_1       = lerp(pattern_1, 0.5f, aa_scale);
        ground_color    = lerp(ground_primary, ground_secondary, pattern_1.xxx);
    } else if (ground_style == 4) {
        ground_color = ground_primary;
    } else {
        return 0.0f.xxxx;
    }
    if (shadow_pass == 2) {
        ground_color = 1.0f.xxx;
    }
    float3 light_intensity = 0.0f.xxx;
    if (light_mode == 99) {
        if (!(unlit != 0u)) {
            float3 _2217;
            if (shadow_pass == 2) {
                _2217 = 0.0f.xxx;
            } else {
                float3 param_8 = position;
                _2217          = get_emissive_background(param_8);
            }
            light_intensity = _2217;
        }
        background_color = 0.0f.xxx;
    } else if (light_mode == 3) {
        float4 ambient_sky_color = max(0.0f.xxxx, lerp(1.0f.xxxx, sky_palette.Load(int3(int2(1, 0), 0)), ambient_inherit_sky.xxxx));
        light_intensity          = ambient_color * ambient_sky_color.xyz;
    } else if (light_mode == 0) {
        float3 final_light_color = max(0.0f.xxx, lerp(1.0f.xxx, sky_palette.Load(int3(int2(0, 0), 0)).xyz, light_inherit_sun.xxx)) * light_color;
        float3 l_dir             = light_dir;
        if (use_precomputed_light_dir != 0u) {
            l_dir = precomputed_light_dir;
        }
        float3 param_9  = position;
        float3 param_10 = l_dir;
        float param_11  = 10000.0f;
        light_intensity = get_lighting_background(param_9, param_10, param_11).xyz * final_light_color;
    } else if (light_mode == 1) {
        float3 final_light_color_1 = max(0.0f.xxx, lerp(1.0f.xxx, sky_palette.Load(int3(int2(0, 0), 0)).xyz, light_inherit_sun.xxx)) * light_color;
        float3 l_dir_1             = (light_position - float3(int3((volume_size * scaling) * 0.5f))) - position;
        float len                  = length_native(l_dir_1);
        l_dir_1 /= (len + 0.00100000005f).xxx;
        float3 param_12 = position;
        float3 param_13 = l_dir_1;
        float param_14  = len;
        light_intensity = get_lighting_background(param_12, param_13, param_14).xyz * final_light_color_1;
    } else if (light_mode == 2) {
        float3 final_light_color_2 = max(0.0f.xxx, lerp(1.0f.xxx, sky_palette.Load(int3(int2(0, 0), 0)).xyz, light_inherit_sun.xxx)) * light_color;
        float3 l_dir_2             = (light_position - float3(int3((volume_size * scaling) * 0.5f))) - position;
        float len_1                = length_native(l_dir_2);
        l_dir_2 /= (len_1 + 0.00100000005f).xxx;
        float3 param_15 = position;
        float3 param_16 = l_dir_2;
        float param_17  = len_1;
        light_intensity = get_lighting_background(param_15, param_16, param_17).xyz * final_light_color_2;
    }
    float distance_to_center = length_native(position - float3(0.0f, 0.0f, ((-volume_size.z) * scaling) * 0.5f));
    ground_color *= smoothstep(ground_lit_radius, 0.0f, distance_to_center);
    return float4(background_color + max(0.0f.xxx, ground_color * light_intensity), 1.0f);
}
float3 get_emissive_background_scattering(float2 ndc, float3 ray_position, float3 ray_direction, float2 invdim) {
    if (ray_direction.z >= 0.0f) {
        return 0.0f.xxx;
    }
    float ray_dist = ((((-volume_size.z) * scaling) * 0.5f) - ground_distance) - ray_position.z;
    float t        = ray_dist / ray_direction.z;
    bool _1701     = t <= 0.0f;
    bool _1708;
    if (_1701) {
        _1708 = !(use_orthographic != 0u);
    } else {
        _1708 = _1701;
    }
    if (_1708) {
        return 0.0f.xxx;
    }
    float3 position = ray_position + (ray_direction * t);
    float3 param    = position;
    return get_emissive_background(param);
}
void comp_main() {
    uint _112_dummy_parameter;
    volume_size = float3(int3(texture_size(voxel_sampler, uint(0), _112_dummy_parameter)));
    uint _118_dummy_parameter;
    ambient_size = float3(int3(texture_size(mip0_sampler, uint(0), _118_dummy_parameter)));
    int2 index   = pixel_offset + int2(dispatch_index.xy);
    uint _2440_dummy_parameter;
    float2 image_size = float2(int2(image_size(raytrace_image, _2440_dummy_parameter)));
    float2 invdim     = 1.0f.xx / image_size;
    if (checkerboard_rendering != 0u) {
        int checker = int((dispatch_index.y + uint(frame_oddness)) % 2u);
        index.x     = (2 * index.x) + checker;
    }
    float4 color         = background_sampler.Load(int3(index, 0));
    float2 uv            = (float2(index) + 0.5f.xx) * invdim;
    float2 ndc           = (uv * 2.0f) - 1.0f.xx;
    float2 param         = ndc;
    float3 ray_direction = camera_direction(param);
    float2 param_1       = ndc;
    float3 ray_position  = camera_position(param_1);
    if (shadow_pass == 1) {
        float2 param_2 = ndc;
        float3 param_3 = ray_position;
        float3 param_4 = ray_direction;
        float2 param_5 = invdim;
        float3 param_6 = color.xyz;
        bool param_7   = true;
        color          = get_shadow(param_2, param_3, param_4, param_5, param_6, param_7);
    } else if (shadow_pass == 2) {
        float2 param_8          = ndc;
        float3 param_9          = ray_position;
        float3 param_10         = ray_direction;
        float2 param_11         = invdim;
        float3 param_12         = color.xyz;
        float4 _2529            = get_background(param_8, param_9, param_10, param_11, param_12);
        float4 background_color = _2529;
        color                   = lerp(color, background_color, background_color.w.xxxx);
    } else if (shadow_pass == 3) {
        color = 0.0f.xxxx;
    } else if (shadow_pass == 4) {
        float2 param_13 = ndc;
        float3 param_14 = ray_position;
        float3 param_15 = ray_direction;
        float2 param_16 = invdim;
        color           = float4(get_emissive_background_scattering(param_13, param_14, param_15, param_16), 1.0f);
    } else {
        float2 param_17           = ndc;
        float3 param_18           = ray_position;
        float3 param_19           = ray_direction;
        float2 param_20           = invdim;
        float3 param_21           = color.xyz;
        float4 _2574              = get_background(param_17, param_18, param_19, param_20, param_21);
        float4 background_color_1 = _2574;
        color                     = lerp(color, background_color_1, background_color_1.w.xxxx);
    }
    raytrace_image[index] = color;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
