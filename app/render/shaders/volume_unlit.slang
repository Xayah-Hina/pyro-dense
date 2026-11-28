/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

import math;
import volume_color;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float smoke_r_ramp : packoffset(c0);
    float smoke_g_ramp : packoffset(c0.y);
    float smoke_b_ramp : packoffset(c0.z);
    int smoke_coloring_source : packoffset(c0.w);
    float smoke_remap_offset : packoffset(c1);
    float smoke_remap_scale : packoffset(c1.y);
    float smoke_remap_ramp : packoffset(c1.z);
    uint smoke_remap_by_temp : packoffset(c1.w);
    float smoke_remap_offset_temp : packoffset(c2);
    float smoke_remap_scale_temp : packoffset(c2.y);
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
    int2 pixel_offset : packoffset(c18.z);
    float2 camera_pixel_offset : packoffset(c19);
    float2 image_size : packoffset(c19.z);
}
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
static float3 volume_size;
static float eps;
float4 get_combustion_color(inout float flames, float previous_temperature, float temperature, inout float fuel, float previous_smoke, inout float smoke, float4 feature_mask, float light) {
    smoke                   = clamp(smoke, 0.0f, 1.0f);
    float3 smoke_color      = (20.0f.xxx * light) * max(feature_mask.x, feature_mask.y);
    float3 fuel_color       = 20.0f.xxx * max(feature_mask.x, feature_mask.y);
    float3 fuel_color_base  = color_fuel;
    FireColor fire_settings = {flames_coloring_source, (gradient_flags & 2u) != 0u, (gradient_flags & 8u) != 0u, float2(flames_remap_offset, flames_remap_scale), flames_remap_ramp, flames_remap_clamp != 0u, flames_ramp_color, float3(flames_r_ramp, flames_g_ramp, flames_b_ramp), blackbody_scale, float2(translucency_min, translucency_scale), float2(flames_masking_by_density, flames_masking_by_flames)};
    float4 fire_color_base  = fire_settings.evaluate(gradients_sampler, _gradients_sampler_sampler, previous_temperature, temperature, raymarch_hqgradients != 0u, smoke, flames, 0.0f);
    SmokeColor smoke_settings = {smoke_coloring_source, (gradient_flags & 1u) != 0u, (gradient_flags & 4u) != 0u, smoke_remap_by_temp != 0u, float2(smoke_remap_offset, smoke_remap_scale), float2(smoke_remap_offset_temp, smoke_remap_scale_temp), smoke_remap_ramp, color_dense_smoke, color_thin_smoke, float3(smoke_r_ramp, smoke_g_ramp, smoke_b_ramp)};
    float4 smoke_color_base = smoke_settings.evaluate(gradients_sampler, _gradients_sampler_sampler, previous_smoke, smoke, previous_temperature, temperature, raymarch_hqgradients != 0u);
    fuel_color *= (fuel_color_base * element_fuel_level);
    float3 fire_color = (fire_color_base.xyz * element_flames_level) * feature_mask.z;
    smoke_color *= (smoke_color_base.xyz * element_smoke_level);
    smoke *= element_smoke_level;
    fuel *= element_fuel_level;
    float sum            = max(9.99999975e-05f, smoke + fuel);
    float a1             = smoke / sum;
    float a2             = fuel / sum;
    float fire_luminance = clamp(dot_native(fire_color, float3(0.298999995f, 0.587000012f, 0.143999994f)), 0.0f, 1.0f);
    float4 color         = ((((float4(smoke_color, 1.0f) * smoke) * smoke_color_base.w) * a1) + ((float4(fuel_color, 1.0f) * fuel) * a2)) + float4(fire_color * (1.0f + (((fire_luminance * flames_alpha) * fire_color_base.w) * 200.0f)), clamp((fire_luminance * flames_alpha) * fire_color_base.w, 0.0f, 1.0f));
    color.w              = clamp(color.w, 0.0f, 1.0f);
    return color;
}
float4 raymarch(uint2 dispatch_pixel, float3 dir, float3 ray_pos, float max_distance) {
    float3 param         = dir;
    float3 offset_dither = get_offset_dither(dispatch_pixel, param, raymarch_dithering, checkerboard_rendering, raymarch_dithering_intensity);
    float3 grid_origin = ray_pos + ((volume_size * 0.5f) * scaling);
    VoxelRay grid_ray = intersect_voxel_grid(grid_origin, dir, volume_size * scaling);
    max_distance = min(max_distance, grid_ray.exit);
    float3 p_entry = grid_ray.origin + (dir * grid_ray.entry);
    if (grid_ray.entry > grid_ray.exit) return 0.0f.xxxx;
    float3 pos                 = grid_ray.origin + (dir * max(grid_ray.entry, 0.0f));
    float3 pos_prev            = pos;
    float3 param_1             = pos_prev + offset_dither;
    float3 param_2             = grid_ray.dimensions;
    float4 d_prev              = voxel_sampler.SampleLevel(_voxel_sampler_sampler, param_1 / param_2, 0.0f);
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
    float param_11             = 0.0f;
    float4 _1212               = get_combustion_color(param_3, param_4, param_5, param_6, param_7, param_8, param_9, param_11);
    sample_prev                = _1212;
    float4 param_12            = d_prev;
    flames_prev                = clamp(param_12.w, 0.0f, 1.0f);
    float3 t                   = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (grid_ray.cell_step * 0.5f)) - grid_ray.origin) / dir;
    float3 delta               = abs(1.0f.xxx / dir);
    float3 original_pos        = pos;
    float extra_dist           = length_native(ray_pos - p_entry);
    float transmittance        = 1.0f;
    int clip_num               = 8;
    float4 c                   = 0.0f.xxxx;
    float2 masking             = 0.0f.xx;
    float f                    = 0.0f;
    int steps                  = 0;
    float4 prev_data2          = 0.0f.xxxx;
    float4 prev_data3          = 0.0f.xxxx;
    float4 prev_prev_data2     = 0.0f.xxxx;
    float4 prev_prev_data3     = 0.0f.xxxx;
    float accumulated_density  = 0.0f;
    float accumulated_distance = 0.0f;
    float2 s_mask2;
    float2 s_mask3;
    for (;;) {
        float dist_to_cam = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
        bool _1299        = (length_native(original_pos - pos) >= (grid_ray.exit - grid_ray.entry)) || (dist_to_cam >= max_distance - 1e-4f);
        bool _1307;
        if (!_1299) {
            _1307 = c.w >= 0.999899983f;
        } else {
            _1307 = _1299;
        }
        if (_1307) {
            break;
        }
        pos_prev            = pos;
        float real_step_len = min(max(raymarch_step_len, .1f), max_distance - dist_to_cam);
        pos += (dir * real_step_len);
        float3 mid      = (pos_prev + pos) * 0.5f;
        float dt        = length_native(pos - pos_prev);
        float3 param_13 = mid + offset_dither;
        float3 param_14 = grid_ray.dimensions;
        float4 data2    = voxel_sampler.SampleLevel(_voxel_sampler_sampler, param_13 / param_14, 0.0f);
        accumulated_density += (real_step_len * data2.x);
        accumulated_distance += real_step_len;
        float4 data3          = data2;
        float3 shadow         = 0.0f.xxx;
        float4 feature_mask_1 = 1.0f.xxxx;
        float4 shadow2        = 0.0f.xxxx;
        float4 shadow3        = 0.0f.xxxx;
        s_mask2.x             = shadow2.w;
        s_mask2.y             = data2.x;
        s_mask3.x             = shadow2.w;
        s_mask3.y             = data3.x;
        shadow                = min(shadow2.xyz, shadow3.xyz);
        float3 uvw            = pos / grid_ray.dimensions;
        float light           = ((length_native(grid_ray.origin - pos) - length_native(ray_pos)) + length_native(grid_ray.dimensions * 0.5f)) * 0.00700000022f;
        light                 = 0.0199999996f + (1.0f * exp(-light));
        float param_15        = data2.w;
        float param_16        = prev_data3.y;
        float param_17        = data2.y;
        float param_18        = data2.z;
        float param_19        = prev_data2.x;
        float param_20        = data2.x;
        float4 param_21       = feature_mask_1;
        float param_23        = light;
        float4 _1445          = get_combustion_color(param_15, param_16, param_17, param_18, param_19, param_20, param_21, param_23);
        float4 s2             = _1445;
        float param_24        = data3.w;
        float param_25        = data2.y;
        float param_26        = data3.y;
        float param_27        = data3.z;
        float param_28        = prev_data3.x;
        float param_29        = data3.x;
        float4 param_30       = feature_mask_1;
        float param_32        = light;
        float4 _1479          = get_combustion_color(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_32);
        float4 s3             = _1479;
        float4 param_33       = data2;
        float flames2         = clamp(param_33.w, 0.0f, 1.0f);
        float4 param_34       = data3;
        float flames3         = clamp(param_34.w, 0.0f, 1.0f);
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
    c                = clamp(c, 0.0f.xxxx, float4(1000.0f, 1000.0f, 1000.0f, 1.0f));
    return c;
}
[numthreads(16, 16, 1)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    volume_size = float3(int3(texture_dimensions(voxel_sampler)));
    eps         = 9.99999975e-05f;
    int2 index;
    float2 ndc = camera_pixel_ndc(dispatch_index.xy, pixel_offset, checkerboard_rendering, frame_oddness, camera_pixel_offset, image_size, index);
    float3 ray_direction = camera_direction(ndc, use_orthographic, cam_f, cam_r, cam_u);
    float3 ray_position = camera_position(ndc, use_orthographic, cam_pos, cam_r, cam_u, orthographic_width);
    float4 color           = 0.0f.xxxx;
    float4 color_colliders = 0.0f.xxxx;
    float max_distance     = 1e+09f;
    if (show_shapes != 0u) {
        color_colliders = background_sampler.Load(int3(index, 0));
        if (color_colliders.w > 50000.0f) {
            color_colliders.w = 0.0f;
            max_distance      = 1e+09f;
        } else {
            max_distance      = color_colliders.w;
            color_colliders.w = 1.0f;
        }
    }
    ray_direction     = normalize_native(ray_direction);
    float3 param_2 = ray_direction;
    float3 param_3 = ray_position;
    float param_5  = max_distance;
    color          = raymarch(dispatch_index.xy, param_2, param_3, param_5);

    color                   = lerp(color, float4((color_colliders.xyz * (1.0f - color.w)) + color.xyz, 1.0f), color_colliders.w.xxxx);
    float4 background_color = background_sampler.Load(int3(index, 0));
    float _2033             = color.w;
    float4 _2036            = color;
    float3 _2038            = (background_color.xyz * (1.0f - _2033)) + _2036.xyz;
    color.x                 = _2038.x;
    color.y                 = _2038.y;
    color.z                 = _2038.z;
    color.w                 = min(1.0f, color.w);
    color.w = saturate(color.w);
    raytrace_image[index]   = color;
}
