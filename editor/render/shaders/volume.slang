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
    float smoke_r_ramp : packoffset(c0.w);
    float smoke_g_ramp : packoffset(c1);
    float smoke_b_ramp : packoffset(c1.y);
    int smoke_coloring_source : packoffset(c1.z);
    float smoke_remap_offset : packoffset(c1.w);
    float smoke_remap_scale : packoffset(c2);
    float smoke_remap_ramp : packoffset(c2.y);
    uint smoke_remap_by_temp : packoffset(c2.z);
    float smoke_remap_offset_temp : packoffset(c2.w);
    float smoke_remap_scale_temp : packoffset(c3);
    float4 color_thin_smoke : packoffset(c4);
    float4 color_dense_smoke : packoffset(c5);
    float3 cam_f : packoffset(c6);
    float3 cam_r : packoffset(c7);
    float3 cam_u : packoffset(c8);
    float3 cam_pos : packoffset(c9);
    uint checkerboard_rendering : packoffset(c9.w);
    float translucency_limit : packoffset(c10);
    float translucency_sharpen : packoffset(c10.y);
    float element_smoke_level : packoffset(c10.z);
    float element_flames_level : packoffset(c10.w);
    uint raymarch_sharpening : packoffset(c11);
    uint raymarch_tricubic : packoffset(c11.y);
    uint raymarch_accelerator : packoffset(c11.z);
    float scattering_intensity : packoffset(c11.w);
    float scaling : packoffset(c12);
    float raymarch_tricubic_intensity : packoffset(c12.y);
    float raymarch_sharpening_intensity_s : packoffset(c12.z);
    float raymarch_sharpening_intensity_f : packoffset(c12.w);
    float raymarch_sharpening_intensity_t : packoffset(c13);
    uint raymarch_tricubic_smoke : packoffset(c13.y);
    float3 color_fuel : packoffset(c14);
    uint raymarch_tricubic_shadows : packoffset(c14.w);
    float raymarch_step_len : packoffset(c15);
    uint raymarch_dithering : packoffset(c15.y);
    float raymarch_dithering_intensity : packoffset(c15.z);
    float element_fuel_level : packoffset(c15.w);
    uint use_orthographic : packoffset(c16);
    float orthographic_width : packoffset(c16.y);
    float masking_intensity : packoffset(c16.z);
    uint show_shapes : packoffset(c16.w);
    uint raymarch_tricubic_ambient : packoffset(c17);
    uint raymarch_accelerator_mip : packoffset(c17.y);
    uint raymarch_hqgradients : packoffset(c17.z);
    float flames_alpha : packoffset(c17.w);
    float flames_remap_offset : packoffset(c18);
    float flames_remap_scale : packoffset(c18.y);
    float flames_remap_ramp : packoffset(c18.z);
    uint flames_remap_clamp : packoffset(c18.w);
    float4 flames_ramp_color : packoffset(c19);
    float flames_masking_by_flames : packoffset(c20);
    float flames_masking_by_density : packoffset(c20.y);
    float flames_r_ramp : packoffset(c20.z);
    float flames_g_ramp : packoffset(c20.w);
    float flames_b_ramp : packoffset(c21);
    float blackbody_scale : packoffset(c21.y);
    uint masking_active : packoffset(c21.z);
    float masking_ramp : packoffset(c21.w);
    float masking_reference : packoffset(c22);
    float masking_width : packoffset(c22.y);
    float translucency_min : packoffset(c22.z);
    float translucency_scale : packoffset(c22.w);
    int flames_coloring_source : packoffset(c23);
    int frame_oddness : packoffset(c23.y);
    float3 ao_intensity_em : packoffset(c24);
    float ao_max_attenuation_em : packoffset(c24.w);
    float3 ao_intensity_dl : packoffset(c25);
    uint ao_active : packoffset(c25.w);
    float ao_radius : packoffset(c26);
    float ao_max_attenuation_dl : packoffset(c26.y);
    uint gradient_flags : packoffset(c26.z);
    int lighting_quality_multiplier : packoffset(c26.w);
    float composite_background : packoffset(c27);
    float sdf_alpha : packoffset(c27.y);
    float show_volumetric : packoffset(c27.z);
    float volumetric_mask_rgb : packoffset(c27.w);
    float volumetric_mask_a : packoffset(c28);
    int2 pixel_offset : packoffset(c28.z);
    float2 camera_pixel_offset : packoffset(c29);
    float2 image_size : packoffset(c29.z);
    int2 image_size_soit : packoffset(c30);
    float4 default_background : packoffset(c31);
    int max_step_count : packoffset(c32);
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
[[vk::binding(7, 0)]]
Texture1DArray<float4> gradients_sampler : register(t7, space0);
[[vk::binding(39, 0)]]
SamplerState _gradients_sampler_sampler : register(s7, space0);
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
        float3 _1342         = hash_in3_d_out3_d_symmetrical(param_2);
        float3 random_vector = (_1342 + 1.0f.xxx) * 0.5f;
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
        data = lerp(data, blurred, -float4(raymarch_sharpening_intensity_s, raymarch_sharpening_intensity_t, 0.0f, raymarch_sharpening_intensity_f));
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
float apply_render_style_flames(float flames) { return lerp(flames, smoothstep(0.00999999978f, 0.0399999991f + (0.5f * (1.0f - translucency_limit)), flames), translucency_sharpen); }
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
float4 get_combustion_color(inout float flames, float previous_temperature, float temperature, inout float fuel, float previous_smoke, inout float smoke, inout float3 shadow, float ambient_shadow, float3 emissive, float4 feature_mask, out float3 no_emissive, float accumulated_density) {
    smoke         = clamp(smoke, 0.0f, 1.0f);
    float param   = smoke;
    smoke         = apply_render_style_smoke(param);
    float param_1 = flames;
    flames        = apply_render_style_flames(param_1);
    float param_2 = fuel;
    fuel          = apply_render_style_smoke(param_2);
    shadow *= max(feature_mask.x, feature_mask.y);
    float3 smoke_color      = shadow + (emissive * scattering_intensity);
    float3 fuel_color       = shadow + (emissive * scattering_intensity);
    float3 smoke_color_ne   = shadow;
    float3 fuel_color_ne    = shadow;
    float3 fuel_color_base  = color_fuel;
    float param_3           = previous_temperature;
    float param_4           = temperature;
    bool param_5            = raymarch_hqgradients != 0u;
    float param_6           = smoke;
    float param_7           = flames;
    float param_8           = 0.0f;
    float4 fire_color_base  = get_fire_color(param_3, param_4, param_5, param_6, param_7, param_8);
    float param_9           = previous_smoke;
    float param_10          = smoke;
    float param_11          = previous_temperature;
    float param_12          = temperature;
    bool param_13           = raymarch_hqgradients != 0u;
    float4 smoke_color_base = get_smoke_color(param_9, param_10, param_11, param_12, param_13);
    fuel_color *= (fuel_color_base * element_fuel_level);
    float3 fire_color = (fire_color_base.xyz * element_flames_level) * feature_mask.z;
    smoke_color *= (smoke_color_base.xyz * element_smoke_level);
    fuel_color_ne *= (fuel_color_base * element_fuel_level);
    smoke_color_ne *= (smoke_color_base.xyz * element_smoke_level);
    smoke *= element_smoke_level;
    fuel *= element_fuel_level;
    flames *= element_flames_level;
    float sum            = max(9.99999975e-05f, smoke + fuel);
    float a1             = smoke / sum;
    float a2             = fuel / sum;
    float fire_luminance = clamp(dot_native(fire_color, float3(0.298999995f, 0.587000012f, 0.143999994f)), 0.0f, 1.0f);
    float4 color         = ((((float4(smoke_color, 1.0f) * smoke) * smoke_color_base.w) * a1) + ((float4(fuel_color, 1.0f) * fuel) * a2)) + float4(fire_color * (1.0f + (((fire_luminance * flames_alpha) * fire_color_base.w) * 200.0f)), clamp((fire_luminance * flames_alpha) * fire_color_base.w, 0.0f, 1.0f));
    color.w              = clamp(color.w, 0.0f, 1.0f);
    no_emissive          = (((smoke_color_ne * smoke) * a1) * smoke_color_base.w) + ((fuel_color_ne * fuel) * a2);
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
    float3 _1832      = abs(dir);
    bool3 zero_dir    = bool3(_1832.x < 9.99999996e-13f.xxx.x, _1832.y < 9.99999996e-13f.xxx.y, _1832.z < 9.99999996e-13f.xxx.z);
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
    float param_5           = d_prev.w;
    float param_6           = d_prev.y;
    float param_7           = d_prev.y;
    float param_8           = d_prev.z;
    float param_9           = d_prev.x;
    float param_10          = d_prev.x;
    float3 param_11         = shadow_prev.xyz;
    float param_12          = 0.5f;
    float3 param_13         = 0.0f.xxx;
    float4 param_14         = feature_mask;
    float param_16          = 0.0f;
    float3 param_15;
    float4 _1990        = get_combustion_color(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16);
    float3 no_emissive  = param_15;
    sample_prev         = _1990;
    float4 param_17     = d_prev;
    flames_prev         = get_color_flames(param_17).x;
    float3 t            = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (localstep * 0.5f)) - orig) / dir;
    float3 delta        = abs(1.0f.xxx / dir);
    float3 original_pos = pos;
    if (raymarch_accelerator != 0u) {
        accelerator -= 3.0f.xx;
        for (;;) {
            float dist_done = length_native(original_pos - pos);
            bool _2041      = dist_done > (t_exit - t_entry);
            bool _2049;
            if (!_2041) {
                _2049 = dist_done > accelerator.x;
            } else {
                _2049 = _2041;
            }
            if (_2049) {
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
    float4 no_emissive_1      = 0.0f.xxxx;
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
    float3 param_106;
    float3 param_118;
    for (int stoopid_index = 0; stoopid_index < max_step_count; stoopid_index++) {
        float tmin        = min(min(t.x, t.y), t.z);
        float dist_to_cam = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
        bool _2131        = (length_native(original_pos - pos) >= (t_exit - t_entry)) || (dist_to_cam > max_distance);
        bool _2139;
        if (!_2131) {
            _2139 = c.w >= 0.999899983f;
        } else {
            _2139 = _2131;
        }
        if (_2139) {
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
                float3 param_18     = mid;
                float3 param_19     = size;
                float4 shadow2      = sample_voxel_shadow(param_18, param_19);
                float3 param_20     = pos;
                float3 param_21     = size;
                float4 shadow3      = sample_voxel_shadow(param_20, param_21);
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
        float3 param_22 = mid + offset_dither;
        float3 param_23 = size;
        float4 data2    = sample_voxel_data(param_22, param_23);
        accumulated_density += (real_step_len * data2.x);
        float3 param_24          = pos + offset_dither;
        float3 param_25          = size;
        float4 data3             = sample_voxel_data(param_24, param_25);
        float3 emissive2         = 0.0f.xxx;
        float3 emissive3         = 0.0f.xxx;
        float ambient_shadow     = 0.0f;
        float3 shadow            = 0.0f.xxx;
        float3 uvw2              = ((mid + 1.0f.xxx) + offset_dither) / size;
        float3 uvw3              = ((pos + 1.0f.xxx) + offset_dither) / size;
        float3 param_26          = uvw3;
        float3 param_27          = ambient_size;
        float4 full_scatter_data = sample_ambient(param_26, param_27);
        emissive3                = full_scatter_data.yzw;
        emissive2                = emissive3;
        ambient_shadow           = full_scatter_data.x * 2.0f;
        float4 no_emissive2      = 0.0f.xxxx;
        float4 no_emissive3      = 0.0f.xxxx;
        float4 feature_mask_1    = 1.0f.xxxx;
        float3 param_28          = mid;
        float3 param_29          = size;
        float4 shadow2_1         = sample_voxel_shadow(param_28, param_29);
        float3 param_30          = pos;
        float3 param_31          = size;
        float4 shadow3_1         = sample_voxel_shadow(param_30, param_31);
        if (ao_active != 0u) {
            float3 inv_volume_size = 1.25f.xxx / volume_size;
            float3 uvw_base        = ((pos + offset_dither) - (dir * 1.5f)) / size;
            float3 cam_r           = ((normalize_native(cam_r) * inv_volume_size) * ao_radius) * 5.0f;
            float3 cam_u           = ((normalize_native(cam_u) * inv_volume_size) * ao_radius) * 5.0f;
            float3 cam_f           = (normalize_native(cam_f) * inv_volume_size) * 12.0f;
            float ao_data          = 0.0f;
            float3 param_32        = float3(0.677190006f, -0.134020001f, -0.404110014f);
            float3 param_33        = cam_r;
            float3 param_34        = cam_u;
            float3 param_35        = cam_f;
            float3 param_36        = uvw_base;
            ao_data += ao_sampling(param_32, param_33, param_34, param_35, param_36);
            float3 param_37 = float3(-0.993449986f, -0.486799985f, -0.582520008f);
            float3 param_38 = cam_r;
            float3 param_39 = cam_u;
            float3 param_40 = cam_f;
            float3 param_41 = uvw_base;
            ao_data += ao_sampling(param_37, param_38, param_39, param_40, param_41);
            float3 param_42 = float3(0.918489993f, 0.693910003f, -0.575929999f);
            float3 param_43 = cam_r;
            float3 param_44 = cam_u;
            float3 param_45 = cam_f;
            float3 param_46 = uvw_base;
            ao_data += ao_sampling(param_42, param_43, param_44, param_45, param_46);
            float3 param_47 = float3(-0.910570025f, 0.710309982f, -0.872770011f);
            float3 param_48 = cam_r;
            float3 param_49 = cam_u;
            float3 param_50 = cam_f;
            float3 param_51 = uvw_base;
            ao_data += ao_sampling(param_47, param_48, param_49, param_50, param_51);
            float3 param_52 = float3(-0.0324399993f, -0.218710005f, -0.0374299996f);
            float3 param_53 = cam_r;
            float3 param_54 = cam_u;
            float3 param_55 = cam_f;
            float3 param_56 = uvw_base;
            ao_data += ao_sampling(param_52, param_53, param_54, param_55, param_56);
            float3 param_57 = float3(0.453099996f, -0.803049982f, -0.506250024f);
            float3 param_58 = cam_r;
            float3 param_59 = cam_u;
            float3 param_60 = cam_f;
            float3 param_61 = uvw_base;
            ao_data += ao_sampling(param_57, param_58, param_59, param_60, param_61);
            float3 param_62 = float3(0.193159997f, 0.550629973f, -0.880020022f);
            float3 param_63 = cam_r;
            float3 param_64 = cam_u;
            float3 param_65 = cam_f;
            float3 param_66 = uvw_base;
            ao_data += ao_sampling(param_62, param_63, param_64, param_65, param_66);
            float3 param_67 = float3(0.0708800033f, 0.498670012f, -0.0309200007f);
            float3 param_68 = cam_r;
            float3 param_69 = cam_u;
            float3 param_70 = cam_f;
            float3 param_71 = uvw_base;
            ao_data += ao_sampling(param_67, param_68, param_69, param_70, param_71);
            float3 param_72 = float3(0.729669988f, -0.680119991f, -0.530539989f);
            float3 param_73 = cam_r;
            float3 param_74 = cam_u;
            float3 param_75 = cam_f;
            float3 param_76 = uvw_base;
            ao_data += ao_sampling(param_72, param_73, param_74, param_75, param_76);
            float3 param_77 = float3(0.508599997f, -0.659489989f, -0.524909973f);
            float3 param_78 = cam_r;
            float3 param_79 = cam_u;
            float3 param_80 = cam_f;
            float3 param_81 = uvw_base;
            ao_data += ao_sampling(param_77, param_78, param_79, param_80, param_81);
            float3 param_82 = float3(-0.468109995f, 0.880509973f, -0.507200003f);
            float3 param_83 = cam_r;
            float3 param_84 = cam_u;
            float3 param_85 = cam_f;
            float3 param_86 = uvw_base;
            ao_data += ao_sampling(param_82, param_83, param_84, param_85, param_86);
            float3 param_87 = float3(0.957750022f, -0.806079984f, -0.292849988f);
            float3 param_88 = cam_r;
            float3 param_89 = cam_u;
            float3 param_90 = cam_f;
            float3 param_91 = uvw_base;
            ao_data += ao_sampling(param_87, param_88, param_89, param_90, param_91);
            float delta_1    = max(0.0f, ao_data);
            float3 param_92  = (1.0f - ao_max_attenuation_em).xxx;
            float3 param_93  = exp(ao_intensity_em * (-delta_1));
            float3 attenu_em = soft_max_vec3_10(param_92, param_93);
            float3 param_94  = (1.0f - ao_max_attenuation_dl).xxx;
            float3 param_95  = exp(ao_intensity_dl * (-delta_1));
            float3 attenu_dl = soft_max_vec3_10(param_94, param_95);
            emissive2 *= attenu_em;
            emissive3 *= attenu_em;
            float4 _2661 = shadow2_1;
            float3 _2663 = _2661.xyz * attenu_dl;
            shadow2_1.x  = _2663.x;
            shadow2_1.y  = _2663.y;
            shadow2_1.z  = _2663.z;
            float4 _2671 = shadow3_1;
            float3 _2673 = _2671.xyz * attenu_dl;
            shadow3_1.x  = _2673.x;
            shadow3_1.y  = _2673.y;
            shadow3_1.z  = _2673.z;
        }
        s_mask2_1.x = shadow2_1.w;
        s_mask2_1.y = data2.x;
        s_mask3_1.x = shadow2_1.w;
        s_mask3_1.y = data3.x;
        bool _2696  = render_layer == 3;
        bool _2703;
        if (!_2696) {
            _2703 = render_layer == 5;
        } else {
            _2703 = _2696;
        }
        if (_2703) {
            shadow3_1.x = 0.0f;
            shadow3_1.y = 0.0f;
            shadow3_1.z = 0.0f;
            shadow2_1.x = 0.0f;
            shadow2_1.y = 0.0f;
            shadow2_1.z = 0.0f;
        }
        shadow               = min(shadow2_1.xyz, shadow3_1.xyz);
        float param_96       = data2.w;
        float param_97       = prev_data3.y;
        float param_98       = data2.y;
        float param_99       = data2.z;
        float param_100      = prev_data2.x;
        float param_101      = data2.x;
        float3 param_102     = shadow2_1.xyz;
        float param_103      = ambient_shadow;
        float3 param_104     = emissive2;
        float4 param_105     = feature_mask_1;
        float param_107      = accumulated_density;
        float4 _2755         = get_combustion_color(param_96, param_97, param_98, param_99, param_100, param_101, param_102, param_103, param_104, param_105, param_106, param_107);
        float3 no_emissive_2 = param_106;
        float4 s2            = _2755;
        no_emissive2.x       = no_emissive_2.x;
        no_emissive2.y       = no_emissive_2.y;
        no_emissive2.z       = no_emissive_2.z;
        float param_108      = data3.w;
        float param_109      = data2.y;
        float param_110      = data3.y;
        float param_111      = data3.z;
        float param_112      = prev_data3.x;
        float param_113      = data3.x;
        float3 param_114     = shadow3_1.xyz;
        float param_115      = ambient_shadow;
        float3 param_116     = emissive3;
        float4 param_117     = feature_mask_1;
        float param_119      = accumulated_density;
        float4 _2795         = get_combustion_color(param_108, param_109, param_110, param_111, param_112, param_113, param_114, param_115, param_116, param_117, param_118, param_119);
        no_emissive_2        = param_118;
        float4 s3            = _2795;
        no_emissive3.x       = no_emissive_2.x;
        no_emissive3.y       = no_emissive_2.y;
        no_emissive3.z       = no_emissive_2.z;
        float4 param_120     = data2;
        float flames2        = get_color_flames(param_120).x;
        float4 param_121     = data3;
        float flames3        = get_color_flames(param_121).x;
        shadow_prev          = shadow3_1;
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
        no_emissive_1 += current_color_ne;
        f += current_flames;
        masking += current_mask_1;
        transmittance *= (1.0f - current_color.w);
        c += current_color;
    }
    float param_122  = masking_reference - (masking_width * 0.5f);
    float param_123  = masking_reference + (masking_width * 0.5f);
    float param_124  = masking.x * 0.100000001f;
    float remap_mask = 1.0f - linearstep(param_122, param_123, param_124);
    if (masking_active != 0u) {
        float4 _3135 = c;
        float3 _3151 = lerp(_3135.xyz, no_emissive_1.xyz, (pow(masking_intensity, 0.100000001f) * smoothstep(0.0f, 1.0f, pow(remap_mask, masking_ramp))).xxx);
        c.x          = _3151.x;
        c.y          = _3151.y;
        c.z          = _3151.z;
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
    uint _171_dummy_parameter;
    volume_size = float3(int3(texture_size(voxel_sampler, uint(0), _171_dummy_parameter)));
    uint _177_dummy_parameter;
    ambient_size = float3(int3(texture_size(mip0_sampler, uint(0), _177_dummy_parameter)));
    uint _183_dummy_parameter;
    shadow_size = float3(int3(texture_size(shadow_sampler, uint(0), _183_dummy_parameter)));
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
            float4 _3298      = color_colliders;
            float3 _3300      = _3298.xyz * sdf_alpha;
            color_colliders.x = _3300.x;
            color_colliders.y = _3300.y;
            color_colliders.z = _3300.z;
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
                float4 _3394   = raymarch(param_2, param_3, param_4, param_5);
                color          = _3394;
                color.w *= 1.0f;
            } else {
            }
        } else {
            float3 param_8  = ray_direction;
            float3 param_9  = ray_position;
            float2 param_10 = 0.0f.xx;
            float param_11  = max_distance;
            float4 _3437    = raymarch(param_8, param_9, param_10, param_11);
            color           = _3437;
        }
    }
    float smoke_alpha = color.w;
    float4 _3445      = color;
    float3 _3447      = _3445.xyz * show_volumetric;
    color.x           = _3447.x;
    color.y           = _3447.y;
    color.z           = _3447.z;
    color_colliders *= (1.0f - (volumetric_mask_a * color.w));
    color                       = lerp(color, float4((color_colliders.xyz * (1.0f - (color.w * volumetric_mask_rgb))) + color.xyz, 1.0f), color_colliders.w.xxxx);
    color.w                     = lerp(color_colliders.w, color.w, show_volumetric);
    float4 final_color          = color;
    float4 background_color     = (background_sampler.Load(int3(index, 0)) * composite_background) * (1.0f - (volumetric_mask_a * smoke_alpha));
    float _3531                 = color.w;
    float4 _3534                = color;
    float3 _3536                = (background_color.xyz * (1.0f - _3531)) + _3534.xyz;
    color.x                     = _3536.x;
    color.y                     = _3536.y;
    color.z                     = _3536.z;
    color.w                     = min(1.0f, color.w);
    float intensity             = 9.99999975e-05f + dot_native(float3(0.298999995f, 0.587000012f, 0.114f), color.xyz);
    float param_16              = intensity;
    float param_17              = 20.0f;
    float param_18              = 8.0f;
    float _3559                 = smin(param_16, param_17, param_18);
    float capped_intensity      = _3559;
    float4 _3566                = color;
    float3 _3568                = _3566.xyz * lerp(1.0f, capped_intensity / intensity, step(1.0f, intensity));
    color.x                     = _3568.x;
    color.y                     = _3568.y;
    color.z                     = _3568.z;
    color.w                     = clamp(color.w, 0.0f, 1.0f);
    float4 _3649                = color;
    float3 _3652                = min(_3649.xyz, 10000.0f.xxx);
    color.x                     = _3652.x;
    color.y                     = _3652.y;
    color.z                     = _3652.z;
    float sdf_depth_range_final = 0.0f;
    if (enable_fxaa_export != 0u) {
        uint _3668_dummy_parameter;
        float2 tex_size = float2(int2(texture_size(background_sampler, uint(0), _3668_dummy_parameter)));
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
        bool _3734      = sdf_m.w < 10000.0f;
        bool _3741;
        if (!_3734) {
            _3741 = sdf0.w < 10000.0f;
        } else {
            _3741 = _3734;
        }
        bool _3748;
        if (!_3741) {
            _3748 = sdf1.w < 10000.0f;
        } else {
            _3748 = _3741;
        }
        bool _3755;
        if (!_3748) {
            _3755 = sdf2.w < 10000.0f;
        } else {
            _3755 = _3748;
        }
        bool _3762;
        if (!_3755) {
            _3762 = sdf3.w < 10000.0f;
        } else {
            _3762 = _3755;
        }
        bool any_sdf = _3762;
        bool _3766   = sdf_m.w >= 10000.0f;
        bool _3773;
        if (!_3766) {
            _3773 = sdf0.w >= 10000.0f;
        } else {
            _3773 = _3766;
        }
        bool _3780;
        if (!_3773) {
            _3780 = sdf1.w >= 10000.0f;
        } else {
            _3780 = _3773;
        }
        bool _3787;
        if (!_3780) {
            _3787 = sdf2.w >= 10000.0f;
        } else {
            _3787 = _3780;
        }
        bool _3794;
        if (!_3787) {
            _3794 = sdf3.w >= 10000.0f;
        } else {
            _3794 = _3787;
        }
        bool any_nonsdf = _3794;
        float sdf_min   = min(sdf_m.w, min(sdf0.w, min(sdf1.w, min(sdf2.w, sdf3.w))));
        float sdf_max   = max(sdf_m.w, max(sdf0.w, max(sdf1.w, max(sdf2.w, sdf3.w))));
        bool _3827;
        if (any_nonsdf) {
            _3827 = false;
        } else {
            _3827 = (sdf_max - sdf_min) > 20.0f;
        }
        bool any_large_sdf_changes = _3827;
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
        float _3878;
        if (any_sdf) {
            _3878 = max_luma - min_luma;
        } else {
            _3878 = 0.0f;
        }
        float luma_range      = _3878;
        sdf_depth_range_final = step(0.15625f, luma_range);
        sdf_depth_range_final = ((any_sdf && any_nonsdf) || any_large_sdf_changes) ? 1.0f : sdf_depth_range_final;
    }
    float _3903;
    if (sdf_depth_range_final != 0.0f) {
        _3903 = -color.w;
    } else {
        _3903 = color.w;
    }
    color.w = _3903;
    if (enable_rendering != 0u) {
        raytrace_image[index] = color;
    }
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
