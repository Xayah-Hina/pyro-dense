/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float3 cam_f : packoffset(c0);
    float3 cam_r : packoffset(c1);
    float3 cam_u : packoffset(c2);
    float3 cam_pos : packoffset(c3);
    uint checkerboard_rendering : packoffset(c3.w);
    float element_smoke_level : packoffset(c4);
    float scaling : packoffset(c4.y);
    float raymarch_step_len : packoffset(c4.z);
    uint raymarch_dithering : packoffset(c4.w);
    float raymarch_dithering_intensity : packoffset(c5);
    uint use_orthographic : packoffset(c5.y);
    float orthographic_width : packoffset(c5.z);
    uint show_shapes : packoffset(c5.w);
    float masking_reference : packoffset(c6);
    float masking_width : packoffset(c6.y);
    int frame_oddness : packoffset(c6.z);
    int2 pixel_offset : packoffset(c7);
    float2 camera_pixel_offset : packoffset(c7.z);
    float2 image_size : packoffset(c8);
}
[[vk::binding(0, 0)]]
Texture3D<float4> voxel_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _voxel_sampler_sampler : register(s0, space0);
[[vk::binding(3, 0)]]
Texture3D<float4> mip0_sampler : register(t3, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> shadow_sampler : register(t1, space0);
[[vk::binding(8, 0)]]
Texture2D<float4> background_sampler : register(t8, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
static float3 volume_size;
static float eps;
uint3 texture_size(Texture3D<float4> tex, uint level, out uint param) {
    uint3 ret;
    tex.GetDimensions(level, ret.x, ret.y, ret.z, param);
    return ret;
}
float4 sample_voxel_data(float3 p, float3 size) {
    float3 uvw  = p / size;
    float4 data = voxel_sampler.SampleLevel(_voxel_sampler_sampler, uvw, 0.0f);
    return data;
}
float4 get_color_smoke(float3 color, inout float density, float4 feature_mask, float light) {
    float3 shadow = (20.0f.xxx * light) * max(feature_mask.x, feature_mask.y);
    density *= element_smoke_level;
    float4 output_color = float4(color * shadow, density);
    output_color.w      = clamp(output_color.w, 0.0f, 1.0f);
    return output_color;
}
float linearstep(float low, float high, float value) { return clamp((value - low) / (high - low), 0.0f, 1.0f); }
float4 raymarch(uint2 dispatch_pixel, float3 dir, float3 ray_pos, float max_distance) {
    float3 param         = dir;
    float3 offset_dither = get_offset_dither(dispatch_pixel, param, raymarch_dithering, checkerboard_rendering, raymarch_dithering_intensity);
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
    float3 _553    = abs(dir);
    bool3 zero_dir = bool3(_553.x < 9.99999996e-13f.xxx.x, _553.y < 9.99999996e-13f.xxx.y, _553.z < 9.99999996e-13f.xxx.z);
    t_back         = float3(zero_dir.x ? (-999999.0f).xxx.x : t_back.x, zero_dir.y ? (-999999.0f).xxx.y : t_back.y, zero_dir.z ? (-999999.0f).xxx.z : t_back.z);
    t_front        = float3(zero_dir.x ? 999999.0f.xxx.x : t_front.x, zero_dir.y ? 999999.0f.xxx.y : t_front.y, zero_dir.z ? 999999.0f.xxx.z : t_front.z);
    float t_entry  = max(max(t_back.x, t_back.y), t_back.z);
    float t_exit   = min(min(t_front.x, t_front.y), t_front.z);
    float3 p_entry = orig + (dir * t_entry);
    if (t_entry > t_exit) return 0.0f.xxxx;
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
    float3 param_3             = d_prev.yzw;
    float param_4              = d_prev.x;
    float4 param_5             = feature_mask;
    float param_6              = 0.0f;
    float4 _642                = get_color_smoke(param_3, param_4, param_5, param_6);
    sample_prev                = _642;
    flames_prev                = 0.0f;
    float3 t                   = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (localstep * 0.5f)) - orig) / dir;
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
        bool _728         = (length_native(original_pos - pos) >= (t_exit - t_entry)) || (dist_to_cam > max_distance);
        bool _736;
        if (!_728) {
            _736 = c.w >= 0.999899983f;
        } else {
            _736 = _728;
        }
        if (_736) {
            break;
        }
        pos_prev            = pos;
        float step_len      = min(raymarch_step_len, max_distance - dist_to_cam);
        float real_step_len = max(step_len, 0.100000001f);
        pos += (dir * real_step_len);
        float3 mid     = (pos_prev + pos) * 0.5f;
        float dt       = length_native(pos - pos_prev);
        float3 param_7 = mid + offset_dither;
        float3 param_8 = size;
        float4 data2   = sample_voxel_data(param_7, param_8);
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
        float3 uvw            = pos / size;
        float light           = ((length_native(orig - pos) - length_native(ray_pos)) + length_native(size * 0.5f)) * 0.00700000022f;
        light                 = 0.0199999996f + (1.0f * exp(-light));
        float3 param_9        = data2.yzw;
        float param_10        = data2.x;
        float4 param_11       = feature_mask_1;
        float param_12        = light;
        float4 _860           = get_color_smoke(param_9, param_10, param_11, param_12);
        float4 s2             = _860;
        float3 param_13       = data3.yzw;
        float param_14        = data3.x;
        float4 param_15       = feature_mask_1;
        float param_16        = light;
        float4 _872           = get_color_smoke(param_13, param_14, param_15, param_16);
        float4 s3             = _872;
        float flames2         = 0.0f;
        float flames3         = 0.0f;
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
        float4 _1160 = c;
        float3 _1162 = _1160.xyz + (((current_color.xyz * current_color.w) * transmittance) / raymarch_step_len.xxx);
        c.x          = _1162.x;
        c.y          = _1162.y;
        c.z          = _1162.z;
        f += current_flames;
        transmittance *= (1.0f - current_color.w);
        steps++;
        prev_prev_data2 = prev_data2;
        prev_prev_data3 = prev_data3;
        prev_data2      = data2;
        prev_data3      = data3;
        continue;
    }
    c.w              = 1.0f - transmittance;
    float param_17   = masking_reference - (masking_width * 0.5f);
    float param_18   = masking_reference + (masking_width * 0.5f);
    float param_19   = masking.x * 0.100000001f;
    c                = clamp(c, 0.0f.xxxx, float4(1000.0f, 1000.0f, 1000.0f, 1.0f));
    return c;
}
float smin(inout float a, inout float b, float k) {
    a = pow(a, k);
    b = pow(b, k);
    return pow((a * b) / (a + b), 1.0f / k);
}
[numthreads(16, 16, 1)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    uint _77_dummy_parameter;
    volume_size = float3(int3(texture_size(voxel_sampler, uint(0), _77_dummy_parameter)));
    eps         = 9.99999975e-05f;
    int2 index  = pixel_offset + int2(dispatch_index.xy);
    if (checkerboard_rendering != 0u) {
        int checker = int((dispatch_index.y + uint(frame_oddness)) % 2u);
        index.x     = (2 * index.x) + checker;
    }
    float2 uv              = (float2(index) + camera_pixel_offset) / image_size;
    float2 ndc             = (uv * 2.0f) - 1.0f.xx;
    float2 param           = ndc;
    float3 ray_direction   = camera_direction(param, use_orthographic, cam_f, cam_r, cam_u);
    float2 param_1         = ndc;
    float3 ray_position    = camera_position(param_1, use_orthographic, cam_pos, cam_r, cam_u, orthographic_width);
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
    float _1434             = color.w;
    float4 _1437            = color;
    float3 _1439            = (background_color.xyz * (1.0f - _1434)) + _1437.xyz;
    color.x                 = _1439.x;
    color.y                 = _1439.y;
    color.z                 = _1439.z;
    color.w                 = min(1.0f, color.w);
    float intensity         = 9.99999975e-05f + dot_native(float3(0.298999995f, 0.587000012f, 0.114f), color.xyz);
    float param_8           = intensity;
    float param_9           = 20.0f;
    float param_10          = 8.0f;
    float _1465             = smin(param_8, param_9, param_10);
    float capped_intensity  = _1465;
    float4 _1472            = color;
    float3 _1474            = _1472.xyz * lerp(1.0f, capped_intensity / intensity, step(1.0f, intensity));
    color.x                 = _1474.x;
    color.y                 = _1474.y;
    color.z                 = _1474.z;
    color.w                 = clamp(color.w, 0.0f, 1.0f);
    float4 _1557            = color;
    float3 _1560            = min(_1557.xyz, 10000.0f.xxx);
    color.x                 = _1560.x;
    color.y                 = _1560.y;
    color.z                 = _1560.z;
    raytrace_image[index]   = color;
}
