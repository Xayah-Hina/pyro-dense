/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

static const int render_layer = 0;
import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    uint render_volume : packoffset(c0);
    uint enable_fxaa_export : packoffset(c0.y);
    uint enable_rendering : packoffset(c0.z);
    float3 cam_f : packoffset(c1);
    float3 cam_r : packoffset(c2);
    float3 cam_u : packoffset(c3);
    float3 cam_pos : packoffset(c4);
    uint checkerboard_rendering : packoffset(c4.w);
    float translucency_limit : packoffset(c5);
    float translucency_sharpen : packoffset(c5.y);
    float element_smoke_level : packoffset(c5.z);
    uint raymarch_sharpening : packoffset(c5.w);
    uint raymarch_tricubic : packoffset(c6);
    uint raymarch_accelerator : packoffset(c6.y);
    float scattering_intensity : packoffset(c6.z);
    float scaling : packoffset(c6.w);
    float raymarch_tricubic_intensity : packoffset(c7);
    float raymarch_sharpening_intensity_s : packoffset(c7.y);
    uint raymarch_tricubic_smoke : packoffset(c7.z);
    uint raymarch_tricubic_shadows : packoffset(c7.w);
    float raymarch_step_len : packoffset(c8);
    uint raymarch_dithering : packoffset(c8.y);
    float raymarch_dithering_intensity : packoffset(c8.z);
    uint use_orthographic : packoffset(c8.w);
    float orthographic_width : packoffset(c9);
    float masking_intensity : packoffset(c9.y);
    uint show_shapes : packoffset(c9.z);
    uint raymarch_tricubic_ambient : packoffset(c9.w);
    uint raymarch_accelerator_mip : packoffset(c10);
    uint masking_active : packoffset(c10.y);
    float masking_ramp : packoffset(c10.z);
    float masking_reference : packoffset(c10.w);
    float masking_width : packoffset(c11);
    int frame_oddness : packoffset(c11.y);
    float3 ao_intensity_em : packoffset(c12);
    float ao_max_attenuation_em : packoffset(c12.w);
    float3 ao_intensity_dl : packoffset(c13);
    uint ao_active : packoffset(c13.w);
    float ao_radius : packoffset(c14);
    float ao_max_attenuation_dl : packoffset(c14.y);
    int lighting_quality_multiplier : packoffset(c14.z);
    float composite_background : packoffset(c14.w);
    float sdf_alpha : packoffset(c15);
    float show_volumetric : packoffset(c15.y);
    float volumetric_mask_rgb : packoffset(c15.z);
    float volumetric_mask_a : packoffset(c15.w);
    int2 pixel_offset : packoffset(c16);
    float2 camera_pixel_offset : packoffset(c16.z);
    float2 image_size : packoffset(c17);
    int2 image_size_soit : packoffset(c17.z);
    float4 default_background : packoffset(c18);
    int max_step_count : packoffset(c19);
};
[[vk::binding(0, 0)]]
Texture3D<float4> voxel_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _voxel_sampler_sampler : register(s0, space0);
[[vk::binding(3, 0)]]
Texture3D<float4> mip0_sampler : register(t3, space0);
[[vk::binding(35, 0)]]
SamplerState _mip0_sampler_sampler : register(s3, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> shadow_sampler : register(t1, space0);
[[vk::binding(33, 0)]]
SamplerState _shadow_sampler_sampler : register(s1, space0);
[[vk::binding(5, 0)]]
Texture3D<float4> mip0_adv_sampler : register(t5, space0);
[[vk::binding(37, 0)]]
SamplerState _mip0_adv_sampler_sampler : register(s5, space0);
[[vk::binding(8, 0)]]
Texture2D<float4> background_sampler : register(t8, space0);
[[vk::binding(6, 0)]]
Texture2D<float4> accelerator_sampler : register(t6, space0);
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
uint2 texture_size(Texture2D<float4> tex, uint level, out uint param) {
    uint2 ret;
    tex.GetDimensions(level, ret.x, ret.y, param);
    return ret;
}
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
float4 get_sample_tricubic(float3 tex_coord, float3 texture_resolution) {
    float3 param   = tex_coord;
    float3 param_1 = texture_resolution;
    return sample_tricubic(voxel_sampler, _voxel_sampler_sampler, param, param_1);
}
float3 hash_in3_d_out3_d_symmetrical(inout float3 p) {
    p = float3(dot_native(p, float3(127.099998f, 311.700012f, 74.6999969f)), dot_native(p, float3(269.5f, 183.300003f, 246.100006f)), dot_native(p, float3(113.5f, 271.899994f, 124.599998f)));
    return (-1.0f).xxx + (frac(sin(p) * 43758.5469f) * 2.0f);
}
float4 sample_voxel_data(float3 p, float3 size) {
    float3 uvw             = p / size;
    float3 _noise          = 0.0f.xxx;
    float4 data            = voxel_sampler.SampleLevel(_voxel_sampler_sampler, uvw - (_noise * 0.0500000007f), 0.0f);
    float4 inv_volume_size = float4(1.0f.xxx / volume_size, 0.0f);
    if (raymarch_sharpening != 0u) {
        float3 param         = uvw;
        float3 param_1       = volume_size;
        data                 = get_sample_tricubic(param, param_1);
        float3 pixel_size    = 1.25f.xxx / volume_size;
        float4 blurred       = data * 3.0f;
        float3 adj_uvw       = uvw;
        float3 param_2       = p;
        float3 _730          = hash_in3_d_out3_d_symmetrical(param_2);
        float3 random_vector = (_730 + 1.0f.xxx) * 0.5f;
        float theta          = random_vector.x * 6.28318548f;
        float phi            = random_vector.y * 6.28318548f;
        float z              = random_vector.z * 2.0f;
        float r              = sqrt(z);
        float vx             = sin(phi) * r;
        float vy             = cos(phi) * r;
        float vz             = sqrt(2.0f - z);
        float st             = sin(theta);
        float ct             = cos(theta);
        float sx             = (vx * ct) - (vy * st);
        float sy             = (vx * st) + (vy * ct);
        float3 axis1         = float3((vx * sx) - ct, (vx * sy) - st, vx * vz) * pixel_size;
        float3 axis2         = float3((vy * sx) + st, (vy * sy) - ct, vy * vz) * pixel_size;
        float3 axis3         = float3(vz * sx, vz * sy, 1.0f - z) * pixel_size;
        blurred += (voxel_sampler.SampleLevel(_voxel_sampler_sampler, adj_uvw + axis1, 0.0f) * 1.75f);
        blurred += (voxel_sampler.SampleLevel(_voxel_sampler_sampler, adj_uvw - axis1, 0.0f) * 1.75f);
        blurred += (voxel_sampler.SampleLevel(_voxel_sampler_sampler, adj_uvw + axis2, 0.0f) * 1.75f);
        blurred += (voxel_sampler.SampleLevel(_voxel_sampler_sampler, adj_uvw - axis2, 0.0f) * 1.75f);
        blurred += (voxel_sampler.SampleLevel(_voxel_sampler_sampler, adj_uvw + axis3, 0.0f) * 1.75f);
        blurred += (voxel_sampler.SampleLevel(_voxel_sampler_sampler, adj_uvw - axis3, 0.0f) * 1.75f);
        blurred /= 13.5f.xxxx;
        data = lerp(data, blurred, -float4(raymarch_sharpening_intensity_s, 0.0f, 0.0f, 0.0f));
        data = max(data, 0.0f.xxxx);
    } else if ((raymarch_tricubic != 0u) || (raymarch_tricubic_smoke != 0u)) {
        float3 param_3 = uvw;
        float3 param_4 = volume_size;
        data           = lerp(data, get_sample_tricubic(param_3, param_4), raymarch_tricubic_intensity.xxxx);
    }
    return data;
}
float4 get_shadow_tricubic(float3 tex_coord, float3 texture_resolution) {
    float3 param   = tex_coord;
    float3 param_1 = texture_resolution;
    return sample_tricubic(shadow_sampler, _shadow_sampler_sampler, param, param_1);
}
float4 sample_voxel_shadow(float3 p, float3 size) {
    if (raymarch_tricubic_shadows != 0u) {
        float3 param   = (p + (0.5f.xxx * float(lighting_quality_multiplier))) / (size * float(lighting_quality_multiplier));
        float3 param_1 = shadow_size * float(lighting_quality_multiplier);
        return get_shadow_tricubic(param, param_1);
    } else {
        return shadow_sampler.SampleLevel(_shadow_sampler_sampler, (p + (0.5f.xxx * float(lighting_quality_multiplier))) / (size * float(lighting_quality_multiplier)), 0.0f);
    }
}
float apply_render_style_smoke(float smoke) { return lerp(smoke, smoothstep(0.00999999978f, 0.0299999993f + (0.25f * (1.0f - translucency_limit)), smoke), translucency_sharpen); }
float4 get_color_smoke(float3 color, inout float density, float3 shadow, float ambient_shadow, float3 emissive, float4 feature_mask) {
    float3 smoke_color = shadow * max(feature_mask.x, feature_mask.y);
    smoke_color += (emissive * scattering_intensity);
    float param = density;
    density     = apply_render_style_smoke(param);
    density *= element_smoke_level;
    float4 output_color = float4(color * smoke_color, density);
    output_color.w      = clamp(output_color.w, 0.0f, 1.0f);
    return output_color;
}
float4 get_ambient_tricubic(float3 tex_coord, float3 texture_resolution) {
    float3 param   = tex_coord;
    float3 param_1 = texture_resolution;
    return sample_tricubic(mip0_sampler, _mip0_sampler_sampler, param, param_1);
}
float4 sample_ambient(float3 p, float3 size) {
    if (raymarch_tricubic_ambient != 0u) {
        float3 param   = p;
        float3 param_1 = size;
        return get_ambient_tricubic(param, param_1);
    } else {
        return mip0_sampler.SampleLevel(_mip0_sampler_sampler, p, 0.0f);
    }
}
float ao_sampling(float3 sample_position, float3 cam_r, float3 cam_u, float3 cam_f, float3 uvw_base) { return voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((uvw_base + (cam_r * sample_position.x)) + (cam_u * sample_position.y)) + (cam_f * sample_position.z), 0.0f).x; }
float3 soft_max_vec3_10(float3 a, float3 b) { return log(exp(a * 10.0f) + exp(b * 10.0f)) * 0.100000001f; }
float linearstep(float low, float high, float value) { return clamp((value - low) / (high - low), 0.0f, 1.0f); }
float4 raymarch(float3 dir, float3 ray_pos, inout float2 accelerator, float max_distance) {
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
    float3 _1215      = abs(dir);
    bool3 zero_dir    = bool3(_1215.x < 9.99999996e-13f.xxx.x, _1215.y < 9.99999996e-13f.xxx.y, _1215.z < 9.99999996e-13f.xxx.z);
    t_back            = float3(zero_dir.x ? (-999999.0f).xxx.x : t_back.x, zero_dir.y ? (-999999.0f).xxx.y : t_back.y, zero_dir.z ? (-999999.0f).xxx.z : t_back.z);
    t_front           = float3(zero_dir.x ? 999999.0f.xxx.x : t_front.x, zero_dir.y ? 999999.0f.xxx.y : t_front.y, zero_dir.z ? 999999.0f.xxx.z : t_front.z);
    float t_entry     = max(max(t_back.x, t_back.y), t_back.z);
    float t_exit      = min(min(t_front.x, t_front.y), t_front.z);
    float3 p_entry    = orig + (dir * t_entry);
    float3 p_exit     = orig + (dir * t_exit);
    float t_exit_orig = t_exit;
    if (t_entry > t_exit) {
        return 0.0f.xxxx;
    }
    float3 pos = orig + (dir * max(t_entry, 0.0f));
    if (use_orthographic != 0u) {
        pos = orig + (dir * t_entry);
    }
    float3 pos_prev         = pos;
    float3 param_1          = pos_prev + offset_dither;
    float3 param_2          = size;
    float4 d_prev           = sample_voxel_data(param_1, param_2);
    float4 sample_prev      = 0.0f.xxxx;
    float2 s_mask_prev      = 0.0f.xx;
    float4 no_emissive_prev = 0.0f.xxxx;
    float flames_prev       = 0.0f;
    float4 shadow_prev      = 0.0f.xxxx;
    float3 param_3          = pos_prev;
    float3 param_4          = size;
    shadow_prev             = sample_voxel_shadow(param_3, param_4);
    float4 feature_mask     = 1.0f.xxxx;
    float3 param_5          = d_prev.yzw;
    float param_6           = d_prev.x;
    float3 param_7          = shadow_prev.xyz;
    float param_8           = 0.5f;
    float3 param_9          = 0.0f.xxx;
    float4 param_10         = feature_mask;
    float4 _1359            = get_color_smoke(param_5, param_6, param_7, param_8, param_9, param_10);
    sample_prev             = _1359;
    flames_prev             = 0.0f;
    float3 t                = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (localstep * 0.5f)) - orig) / dir;
    float3 delta            = abs(1.0f.xxx / dir);
    float3 original_pos     = pos;
    if (raymarch_accelerator != 0u) {
        accelerator -= 3.0f.xx;
        for (;;) {
            float dist_done = length_native(original_pos - pos);
            bool _1405      = dist_done > (t_exit - t_entry);
            bool _1413;
            if (!_1405) {
                _1413 = dist_done > accelerator.x;
            } else {
                _1413 = _1405;
            }
            if (_1413) {
                break;
            }
            pos_prev = pos;
            pos += (dir * max(raymarch_step_len, 1.0f));
            continue;
        }
    }
    t_exit -= accelerator.y;
    float initial_distance    = 10000.0f;
    float extra_dist          = length_native(ray_pos - p_entry);
    float transmittance       = 1.0f;
    int clip_num              = 8;
    float4 c                  = 0.0f.xxxx;
    float4 c_no_occlusion     = 0.0f.xxxx;
    float2 masking            = 0.0f.xx;
    float4 no_emissive        = 0.0f.xxxx;
    float f                   = 0.0f;
    int steps                 = 0;
    bool initialized          = false;
    float4 prev_data2         = 0.0f.xxxx;
    float4 prev_data3         = 0.0f.xxxx;
    float4 prev_prev_data2    = 0.0f.xxxx;
    float4 prev_prev_data3    = 0.0f.xxxx;
    int init                  = 5;
    float accumulated_density = 0.0f;
    float2 s_mask2;
    float2 s_mask3;
    float2 s_mask2_1;
    float2 s_mask3_1;
    for (int stoopid_index = 0; stoopid_index < max_step_count; stoopid_index++) {
        float tmin        = min(min(t.x, t.y), t.z);
        float dist_to_cam = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
        bool _1497        = (length_native(original_pos - pos) >= (t_exit - t_entry)) || (dist_to_cam > max_distance);
        bool _1505;
        if (!_1497) {
            _1505 = c.w >= 0.999899983f;
        } else {
            _1505 = _1497;
        }
        if (_1505) {
            float current_distance = length_native(original_pos - pos) + extra_dist;
            break;
        }
        pos_prev            = pos;
        float step_len      = min(raymarch_step_len, max_distance - dist_to_cam);
        float real_step_len = max(step_len, 0.100000001f);
        pos += (dir * real_step_len);
        float3 mid = (pos_prev + pos) * 0.5f;
        float dt   = length_native(pos - pos_prev);
        if (raymarch_accelerator_mip != 0u) {
            float mip0 = mip0_adv_sampler.SampleLevel(_mip0_adv_sampler_sampler, (mid + offset_dither) / size, 0.0f).x;
            if (mip0 == 0.0f) {
                float3 param_11     = mid;
                float3 param_12     = size;
                float4 shadow2      = sample_voxel_shadow(param_11, param_12);
                float3 param_13     = pos;
                float3 param_14     = size;
                float4 shadow3      = sample_voxel_shadow(param_13, param_14);
                s_mask2.x           = shadow2.w;
                s_mask2.y           = 0.0f;
                s_mask3.x           = shadow2.w;
                s_mask3.y           = 0.0f;
                float4 s1           = sample_prev;
                float2 s_mask1      = s_mask_prev;
                float4 no_emissive1 = no_emissive_prev;
                float flames1       = flames_prev;
                sample_prev         = 0.0f.xxxx;
                flames_prev         = 0.0f;
                s_mask_prev         = s_mask3;
                no_emissive_prev    = 0.0f.xxxx;
                float2 m1           = s_mask1 * (1.0f - masking.y);
                float2 m2           = s_mask2 * (1.0f - (masking.y + ((0.5f * dt) * m1.y)));
                float2 m3           = s_mask2 * (1.0f - (masking.y + ((0.5f * dt) * m2.y)));
                float2 m4           = s_mask3 * (1.0f - (masking.y + (dt * m3.y)));
                float2 current_mask = (((m1 + (m2 * 2.0f)) + (m3 * 2.0f)) + m4) * (dt / 6.0f);
                masking += current_mask;
                continue;
            }
        }
        float3 param_15 = mid + offset_dither;
        float3 param_16 = size;
        float4 data2    = sample_voxel_data(param_15, param_16);
        accumulated_density += (real_step_len * data2.x);
        float3 param_17          = pos + offset_dither;
        float3 param_18          = size;
        float4 data3             = sample_voxel_data(param_17, param_18);
        float3 emissive2         = 0.0f.xxx;
        float3 emissive3         = 0.0f.xxx;
        float ambient_shadow     = 0.0f;
        float3 shadow            = 0.0f.xxx;
        float3 uvw2              = ((mid + 1.0f.xxx) + offset_dither) / size;
        float3 uvw3              = ((pos + 1.0f.xxx) + offset_dither) / size;
        float3 param_19          = uvw3;
        float3 param_20          = ambient_size;
        float4 full_scatter_data = sample_ambient(param_19, param_20);
        emissive3                = full_scatter_data.yzw;
        emissive2                = emissive3;
        ambient_shadow           = full_scatter_data.x * 2.0f;
        float4 no_emissive2      = 0.0f.xxxx;
        float4 no_emissive3      = 0.0f.xxxx;
        float4 feature_mask_1    = 1.0f.xxxx;
        float3 param_21          = mid;
        float3 param_22          = size;
        float4 shadow2_1         = sample_voxel_shadow(param_21, param_22);
        float3 param_23          = pos;
        float3 param_24          = size;
        float4 shadow3_1         = sample_voxel_shadow(param_23, param_24);
        if (ao_active != 0u) {
            float3 inv_volume_size = 1.25f.xxx / volume_size;
            float3 uvw_base        = ((pos + offset_dither) - (dir * 1.5f)) / size;
            float3 cam_r           = ((normalize_native(cam_r) * inv_volume_size) * ao_radius) * 5.0f;
            float3 cam_u           = ((normalize_native(cam_u) * inv_volume_size) * ao_radius) * 5.0f;
            float3 cam_f           = (normalize_native(cam_f) * inv_volume_size) * 12.0f;
            float ao_data          = 0.0f;
            float3 param_25        = float3(0.677190006f, -0.134020001f, -0.404110014f);
            float3 param_26        = cam_r;
            float3 param_27        = cam_u;
            float3 param_28        = cam_f;
            float3 param_29        = uvw_base;
            ao_data += ao_sampling(param_25, param_26, param_27, param_28, param_29);
            float3 param_30 = float3(-0.993449986f, -0.486799985f, -0.582520008f);
            float3 param_31 = cam_r;
            float3 param_32 = cam_u;
            float3 param_33 = cam_f;
            float3 param_34 = uvw_base;
            ao_data += ao_sampling(param_30, param_31, param_32, param_33, param_34);
            float3 param_35 = float3(0.918489993f, 0.693910003f, -0.575929999f);
            float3 param_36 = cam_r;
            float3 param_37 = cam_u;
            float3 param_38 = cam_f;
            float3 param_39 = uvw_base;
            ao_data += ao_sampling(param_35, param_36, param_37, param_38, param_39);
            float3 param_40 = float3(-0.910570025f, 0.710309982f, -0.872770011f);
            float3 param_41 = cam_r;
            float3 param_42 = cam_u;
            float3 param_43 = cam_f;
            float3 param_44 = uvw_base;
            ao_data += ao_sampling(param_40, param_41, param_42, param_43, param_44);
            float3 param_45 = float3(-0.0324399993f, -0.218710005f, -0.0374299996f);
            float3 param_46 = cam_r;
            float3 param_47 = cam_u;
            float3 param_48 = cam_f;
            float3 param_49 = uvw_base;
            ao_data += ao_sampling(param_45, param_46, param_47, param_48, param_49);
            float3 param_50 = float3(0.453099996f, -0.803049982f, -0.506250024f);
            float3 param_51 = cam_r;
            float3 param_52 = cam_u;
            float3 param_53 = cam_f;
            float3 param_54 = uvw_base;
            ao_data += ao_sampling(param_50, param_51, param_52, param_53, param_54);
            float3 param_55 = float3(0.193159997f, 0.550629973f, -0.880020022f);
            float3 param_56 = cam_r;
            float3 param_57 = cam_u;
            float3 param_58 = cam_f;
            float3 param_59 = uvw_base;
            ao_data += ao_sampling(param_55, param_56, param_57, param_58, param_59);
            float3 param_60 = float3(0.0708800033f, 0.498670012f, -0.0309200007f);
            float3 param_61 = cam_r;
            float3 param_62 = cam_u;
            float3 param_63 = cam_f;
            float3 param_64 = uvw_base;
            ao_data += ao_sampling(param_60, param_61, param_62, param_63, param_64);
            float3 param_65 = float3(0.729669988f, -0.680119991f, -0.530539989f);
            float3 param_66 = cam_r;
            float3 param_67 = cam_u;
            float3 param_68 = cam_f;
            float3 param_69 = uvw_base;
            ao_data += ao_sampling(param_65, param_66, param_67, param_68, param_69);
            float3 param_70 = float3(0.508599997f, -0.659489989f, -0.524909973f);
            float3 param_71 = cam_r;
            float3 param_72 = cam_u;
            float3 param_73 = cam_f;
            float3 param_74 = uvw_base;
            ao_data += ao_sampling(param_70, param_71, param_72, param_73, param_74);
            float3 param_75 = float3(-0.468109995f, 0.880509973f, -0.507200003f);
            float3 param_76 = cam_r;
            float3 param_77 = cam_u;
            float3 param_78 = cam_f;
            float3 param_79 = uvw_base;
            ao_data += ao_sampling(param_75, param_76, param_77, param_78, param_79);
            float3 param_80 = float3(0.957750022f, -0.806079984f, -0.292849988f);
            float3 param_81 = cam_r;
            float3 param_82 = cam_u;
            float3 param_83 = cam_f;
            float3 param_84 = uvw_base;
            ao_data += ao_sampling(param_80, param_81, param_82, param_83, param_84);
            float delta_1    = max(0.0f, ao_data);
            float3 param_85  = (1.0f - ao_max_attenuation_em).xxx;
            float3 param_86  = exp(ao_intensity_em * (-delta_1));
            float3 attenu_em = soft_max_vec3_10(param_85, param_86);
            float3 param_87  = (1.0f - ao_max_attenuation_dl).xxx;
            float3 param_88  = exp(ao_intensity_dl * (-delta_1));
            float3 attenu_dl = soft_max_vec3_10(param_87, param_88);
            emissive2 *= attenu_em;
            emissive3 *= attenu_em;
            float4 _2028 = shadow2_1;
            float3 _2030 = _2028.xyz * attenu_dl;
            shadow2_1.x  = _2030.x;
            shadow2_1.y  = _2030.y;
            shadow2_1.z  = _2030.z;
            float4 _2038 = shadow3_1;
            float3 _2040 = _2038.xyz * attenu_dl;
            shadow3_1.x  = _2040.x;
            shadow3_1.y  = _2040.y;
            shadow3_1.z  = _2040.z;
        }
        s_mask2_1.x = shadow2_1.w;
        s_mask2_1.y = data2.x;
        s_mask3_1.x = shadow2_1.w;
        s_mask3_1.y = data3.x;
        bool _2063  = render_layer == 3;
        bool _2070;
        if (!_2063) {
            _2070 = render_layer == 5;
        } else {
            _2070 = _2063;
        }
        if (_2070) {
            shadow3_1.x = 0.0f;
            shadow3_1.y = 0.0f;
            shadow3_1.z = 0.0f;
            shadow2_1.x = 0.0f;
            shadow2_1.y = 0.0f;
            shadow2_1.z = 0.0f;
        }
        shadow           = min(shadow2_1.xyz, shadow3_1.xyz);
        float3 param_89  = data2.yzw;
        float param_90   = data2.x;
        float3 param_91  = shadow2_1.xyz;
        float param_92   = ambient_shadow;
        float3 param_93  = emissive2;
        float4 param_94  = feature_mask_1;
        float4 _2106     = get_color_smoke(param_89, param_90, param_91, param_92, param_93, param_94);
        float4 s2        = _2106;
        float3 param_95  = data3.yzw;
        float param_96   = data3.x;
        float3 param_97  = shadow3_1.xyz;
        float param_98   = ambient_shadow;
        float3 param_99  = emissive3;
        float4 param_100 = feature_mask_1;
        float4 _2123     = get_color_smoke(param_95, param_96, param_97, param_98, param_99, param_100);
        float4 s3        = _2123;
        float flames2    = 0.0f;
        float flames3    = 0.0f;
        shadow_prev      = shadow3_1;
        if (clip_num > 0) {
            float dist2       = dot_native((mid - ((volume_size * 0.5f) * scaling)) - ray_pos, cam_f);
            float dist3       = dot_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos, cam_f);
            float smooth_size = 1.0f;
            s2 *= smoothstep(-smooth_size, smooth_size, dist2);
            s3 *= smoothstep(-smooth_size, smooth_size, dist3);
            clip_num--;
        }
        float4 s1_1             = sample_prev;
        float2 s_mask1_1        = s_mask_prev;
        float4 no_emissive1_1   = no_emissive_prev;
        float flames1_1         = flames_prev;
        sample_prev             = s3;
        flames_prev             = flames3;
        s_mask_prev             = s_mask3_1;
        no_emissive_prev        = no_emissive3;
        float4 color_step_1     = s1_1 * (1.0f - c.w);
        float4 color_step_2     = s2 * (1.0f - (c.w + ((0.5f * dt) * color_step_1.w)));
        float4 color_step_3     = s2 * (1.0f - (c.w + ((0.5f * dt) * color_step_2.w)));
        float4 color_step_4     = s3 * (1.0f - (c.w + (dt * color_step_3.w)));
        float4 current_color    = (((color_step_1 + (color_step_2 * 2.0f)) + (color_step_3 * 2.0f)) + color_step_4) * (dt / 6.0f);
        float4 f_ne1            = no_emissive1_1 * (1.0f - c.w);
        float4 f_ne2            = no_emissive2 * (1.0f - (c.w + ((0.5f * dt) * color_step_1.w)));
        float4 f_ne3            = no_emissive2 * (1.0f - (c.w + ((0.5f * dt) * color_step_2.w)));
        float4 f_ne4            = no_emissive3 * (1.0f - (c.w + (dt * color_step_3.w)));
        float4 current_color_ne = (((f_ne1 + (f_ne2 * 2.0f)) + (f_ne3 * 2.0f)) + f_ne4) * (dt / 6.0f);
        float flame_step_1      = flames1_1 * (1.0f - f);
        float flame_step_2      = flames2 * (1.0f - (f + ((0.5f * dt) * flame_step_1)));
        float flame_step_3      = flames2 * (1.0f - (f + ((0.5f * dt) * flame_step_2)));
        float flame_step_4      = flames3 * (1.0f - (f + (dt * flame_step_3)));
        float current_flames    = (dt / 6.0f) * (((flame_step_1 + (2.0f * flame_step_2)) + (2.0f * flame_step_3)) + flame_step_4);
        float2 m1_1             = s_mask1_1 * (1.0f - masking.y);
        float2 m2_1             = s_mask2_1 * (1.0f - (masking.y + ((0.5f * dt) * m1_1.y)));
        float2 m3_1             = s_mask2_1 * (1.0f - (masking.y + ((0.5f * dt) * m2_1.y)));
        float2 m4_1             = s_mask3_1 * (1.0f - (masking.y + (dt * m3_1.y)));
        float2 current_mask_1   = (((m1_1 + (m2_1 * 2.0f)) + (m3_1 * 2.0f)) + m4_1) * (dt / 6.0f);
        prev_prev_data2         = prev_data2;
        prev_prev_data3         = prev_data3;
        prev_data2              = data2;
        prev_data3              = data3;
        no_emissive += current_color_ne;
        f += current_flames;
        masking += current_mask_1;
        transmittance *= (1.0f - current_color.w);
        float4 _2434 = c;
        float3 _2436 = _2434.xyz + (((current_color.xyz * current_color.w) * transmittance) / raymarch_step_len.xxx);
        c.x          = _2436.x;
        c.y          = _2436.y;
        c.z          = _2436.z;
    }
    no_emissive      = c;
    c.w              = 1.0f - transmittance;
    float param_101  = masking_reference - (masking_width * 0.5f);
    float param_102  = masking_reference + (masking_width * 0.5f);
    float param_103  = masking.x * 0.100000001f;
    float remap_mask = 1.0f - linearstep(param_101, param_102, param_103);
    if (masking_active != 0u) {
        float4 _2478 = c;
        float3 _2494 = lerp(_2478.xyz, no_emissive.xyz, (pow(masking_intensity, 0.100000001f) * smoothstep(0.0f, 1.0f, pow(remap_mask, masking_ramp))).xxx);
        c.x          = _2494.x;
        c.y          = _2494.y;
        c.z          = _2494.z;
    }
    c = clamp(c, 0.0f.xxxx, float4(1000.0f, 1000.0f, 1000.0f, 1.0f));
    return c;
}
float smin(inout float a, inout float b, float k) {
    a = pow(a, k);
    b = pow(b, k);
    return pow((a * b) / (a + b), 1.0f / k);
}
float fxaa_luma_better(float4 rgba) { return dot_native(rgba.xyz, float3(0.298999995f, 0.587000012f, 0.114f)) * 2.96321082f; }
void comp_main() {
    uint _132_dummy_parameter;
    volume_size = float3(int3(texture_size(voxel_sampler, uint(0), _132_dummy_parameter)));
    uint _138_dummy_parameter;
    ambient_size = float3(int3(texture_size(mip0_sampler, uint(0), _138_dummy_parameter)));
    uint _144_dummy_parameter;
    shadow_size = float3(int3(texture_size(shadow_sampler, uint(0), _144_dummy_parameter)));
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
    int lowres_ratio       = 8;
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
            float4 _2644      = color_colliders;
            float3 _2646      = _2644.xyz * sdf_alpha;
            color_colliders.x = _2646.x;
            color_colliders.y = _2646.y;
            color_colliders.z = _2646.z;
        }
    }
    ray_direction     = normalize_native(ray_direction);
    float4 back_color = 0.0f.xxxx;
    if (render_volume != 0u) {
        if (raymarch_accelerator != 0u) {
            float2 accelerator = accelerator_sampler.Load(int3((index + int2(0, 0)) / int2(4, 4), 0)).xy;
            accelerator        = min(accelerator, accelerator_sampler.Load(int3((index + int2(-4, -4)) / int2(4, 4), 0)).xy);
            accelerator        = min(accelerator, accelerator_sampler.Load(int3((index + int2(-4, 4)) / int2(4, 4), 0)).xy);
            accelerator        = min(accelerator, accelerator_sampler.Load(int3((index + int2(4, -4)) / int2(4, 4), 0)).xy);
            accelerator        = min(accelerator, accelerator_sampler.Load(int3((index + int2(4, 4)) / int2(4, 4), 0)).xy);
            if (accelerator.x < 100000.0f) {
                float3 param_2 = ray_direction;
                float3 param_3 = ray_position;
                float2 param_4 = accelerator;
                float param_5  = max_distance;
                float4 _2740   = raymarch(param_2, param_3, param_4, param_5);
                color          = _2740;
                color.w *= 1.0f;
            } else {
            }
        } else {
            float3 param_8  = ray_direction;
            float3 param_9  = ray_position;
            float2 param_10 = 0.0f.xx;
            float param_11  = max_distance;
            float4 _2784    = raymarch(param_8, param_9, param_10, param_11);
            color           = _2784;
        }
    }
    float smoke_alpha = color.w;
    float4 _2792      = color;
    float3 _2794      = _2792.xyz * show_volumetric;
    color.x           = _2794.x;
    color.y           = _2794.y;
    color.z           = _2794.z;
    color_colliders *= (1.0f - (volumetric_mask_a * color.w));
    color                       = lerp(color, float4((color_colliders.xyz * (1.0f - (color.w * volumetric_mask_rgb))) + color.xyz, 1.0f), color_colliders.w.xxxx);
    color.w                     = lerp(color_colliders.w, color.w, show_volumetric);
    float4 final_color          = color;
    float4 background_color     = (background_sampler.Load(int3(index, 0)) * composite_background) * (1.0f - (volumetric_mask_a * smoke_alpha));
    float _2878                 = color.w;
    float4 _2881                = color;
    float3 _2883                = (background_color.xyz * (1.0f - _2878)) + _2881.xyz;
    color.x                     = _2883.x;
    color.y                     = _2883.y;
    color.z                     = _2883.z;
    color.w                     = min(1.0f, color.w);
    float intensity             = 9.99999975e-05f + dot_native(float3(0.298999995f, 0.587000012f, 0.114f), color.xyz);
    float param_16              = intensity;
    float param_17              = 20.0f;
    float param_18              = 8.0f;
    float _2906                 = smin(param_16, param_17, param_18);
    float capped_intensity      = _2906;
    float4 _2913                = color;
    float3 _2915                = _2913.xyz * lerp(1.0f, capped_intensity / intensity, step(1.0f, intensity));
    color.x                     = _2915.x;
    color.y                     = _2915.y;
    color.z                     = _2915.z;
    color.w                     = clamp(color.w, 0.0f, 1.0f);
    float4 _2996                = color;
    float3 _2999                = min(_2996.xyz, 10000.0f.xxx);
    color.x                     = _2999.x;
    color.y                     = _2999.y;
    color.z                     = _2999.z;
    float sdf_depth_range_final = 0.0f;
    if (enable_fxaa_export != 0u) {
        uint _3015_dummy_parameter;
        float2 tex_size = float2(int2(texture_size(background_sampler, uint(0), _3015_dummy_parameter)));
        int2 tex_size_i = int2(tex_size);
        int2 index0     = clamp(index + int2(0, -1), int2(0, 0), tex_size_i - int2(1, 1));
        int2 index1     = clamp(index + int2(0, 1), int2(0, 0), tex_size_i - int2(1, 1));
        int2 index2     = clamp(index + int2(-1, 0), int2(0, 0), tex_size_i - int2(1, 1));
        int2 index3     = clamp(index + int2(1, 0), int2(0, 0), tex_size_i - int2(1, 1));
        float4 sdf_m    = background_sampler.Load(int3(index, 0));
        float4 sdf0     = background_sampler.Load(int3(index0, 0));
        float4 sdf1     = background_sampler.Load(int3(index1, 0));
        float4 sdf2     = background_sampler.Load(int3(index2, 0));
        float4 sdf3     = background_sampler.Load(int3(index3, 0));
        bool _3081      = sdf_m.w < 10000.0f;
        bool _3088;
        if (!_3081) {
            _3088 = sdf0.w < 10000.0f;
        } else {
            _3088 = _3081;
        }
        bool _3095;
        if (!_3088) {
            _3095 = sdf1.w < 10000.0f;
        } else {
            _3095 = _3088;
        }
        bool _3102;
        if (!_3095) {
            _3102 = sdf2.w < 10000.0f;
        } else {
            _3102 = _3095;
        }
        bool _3109;
        if (!_3102) {
            _3109 = sdf3.w < 10000.0f;
        } else {
            _3109 = _3102;
        }
        bool any_sdf = _3109;
        bool _3113   = sdf_m.w >= 10000.0f;
        bool _3120;
        if (!_3113) {
            _3120 = sdf0.w >= 10000.0f;
        } else {
            _3120 = _3113;
        }
        bool _3127;
        if (!_3120) {
            _3127 = sdf1.w >= 10000.0f;
        } else {
            _3127 = _3120;
        }
        bool _3134;
        if (!_3127) {
            _3134 = sdf2.w >= 10000.0f;
        } else {
            _3134 = _3127;
        }
        bool _3141;
        if (!_3134) {
            _3141 = sdf3.w >= 10000.0f;
        } else {
            _3141 = _3134;
        }
        bool any_nonsdf = _3141;
        float sdf_min   = min(sdf_m.w, min(sdf0.w, min(sdf1.w, min(sdf2.w, sdf3.w))));
        float sdf_max   = max(sdf_m.w, max(sdf0.w, max(sdf1.w, max(sdf2.w, sdf3.w))));
        bool _3174;
        if (any_nonsdf) {
            _3174 = false;
        } else {
            _3174 = (sdf_max - sdf_min) > 20.0f;
        }
        bool any_large_sdf_changes = _3174;
        float4 param_19            = sdf_m;
        float luma_m               = fxaa_luma_better(param_19);
        float4 param_20            = sdf0;
        float luma0                = fxaa_luma_better(param_20);
        float4 param_21            = sdf1;
        float luma1                = fxaa_luma_better(param_21);
        float4 param_22            = sdf2;
        float luma2                = fxaa_luma_better(param_22);
        float4 param_23            = sdf3;
        float luma3                = fxaa_luma_better(param_23);
        float min_luma             = min(luma_m, min(luma0, min(luma1, min(luma2, luma3))));
        float max_luma             = max(luma_m, max(luma0, max(luma1, max(luma2, luma3))));
        float _3225;
        if (any_sdf) {
            _3225 = max_luma - min_luma;
        } else {
            _3225 = 0.0f;
        }
        float luma_range      = _3225;
        sdf_depth_range_final = step(0.15625f, luma_range);
        sdf_depth_range_final = ((any_sdf && any_nonsdf) || any_large_sdf_changes) ? 1.0f : sdf_depth_range_final;
    }
    float _3250;
    if (sdf_depth_range_final != 0.0f) {
        _3250 = -color.w;
    } else {
        _3250 = color.w;
    }
    color.w = _3250;
    if (enable_rendering != 0u) {
        raytrace_image[index] = color;
    }
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
