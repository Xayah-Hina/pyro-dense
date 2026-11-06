/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float upscale : packoffset(c0);
    uint render_volume : packoffset(c0.y);
    float2 camera_pixel_offset : packoffset(c0.z);
    float2 image_size : packoffset(c1);
    float3 volume_size : packoffset(c2);
    float3 cam_f : packoffset(c3);
    float3 cam_r : packoffset(c4);
    float3 cam_u : packoffset(c5);
    float3 cam_pos : packoffset(c6);
    float scaling : packoffset(c6.w);
    uint use_orthographic : packoffset(c7);
    float orthographic_width : packoffset(c7.y);
};
[[vk::binding(0, 0)]]
Texture3D<float4> mip0_adv_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _mip0_adv_sampler_sampler : register(s0, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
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
float2 raymarch(inout float3 dir, float2 ndc) {
    float eps            = 0.00999999978f;
    float3 offset_dither = 0.0f.xxx;
    int2 index           = int2(dispatch_index.xy);
    float2 param         = ndc;
    float3 orig          = camera_position(param) + ((volume_size * scaling) / 2.0f.xxx);
    float3 size          = volume_size * scaling;
    size -= 1.0f.xxx;
    orig -= 0.5f.xxx;
    float3 _sign   = float3(bool3(dir.x >= 0.0f.xxx.x, dir.y >= 0.0f.xxx.y, dir.z >= 0.0f.xxx.z));
    float3 lstep   = (_sign * 2.0f) - 1.0f.xxx;
    float3 p_back  = size * (1.0f.xxx - _sign);
    float3 p_front = size * _sign;
    float3 t_back  = (p_back - orig) / dir;
    float3 t_front = (p_front - orig) / dir;
    size += 1.0f.xxx;
    orig += 0.5f.xxx;
    float3 _184    = abs(dir);
    bool3 zero_dir = bool3(_184.x < 9.99999996e-13f.xxx.x, _184.y < 9.99999996e-13f.xxx.y, _184.z < 9.99999996e-13f.xxx.z);
    t_back         = float3(zero_dir.x ? (-999999.0f).xxx.x : t_back.x, zero_dir.y ? (-999999.0f).xxx.y : t_back.y, zero_dir.z ? (-999999.0f).xxx.z : t_back.z);
    t_front        = float3(zero_dir.x ? 999999.0f.xxx.x : t_front.x, zero_dir.y ? 999999.0f.xxx.y : t_front.y, zero_dir.z ? 999999.0f.xxx.z : t_front.z);
    float t_entry  = max(max(t_back.x, t_back.y), t_back.z);
    float t_exit   = min(min(t_front.x, t_front.y), t_front.z);
    float3 p_entry = orig + (dir * t_entry);
    float3 p_exit  = orig + (dir * t_exit);
    float3 _232    = (0.5f - eps).xxx;
    bool _234      = any(bool3(p_entry.x < _232.x, p_entry.y < _232.y, p_entry.z < _232.z));
    bool _251;
    if (!_234) {
        float3 _248 = ((volume_size * scaling) - 0.5f.xxx) + eps.xxx;
        _251        = any(bool3(p_entry.x > _248.x, p_entry.y > _248.y, p_entry.z > _248.z));
    } else {
        _251 = _234;
    }
    if (_251) {
        return 1000000.0f.xx;
    }
    float3 delta = abs(1.0f.xxx / dir);
    float3 pos   = orig + (dir * max(t_entry, 0.0f));
    if (use_orthographic != 0u) {
        pos = orig + (dir * t_entry);
    }
    float dist_to_go    = length_native(p_exit - p_entry);
    float3 pos_prev     = pos;
    float3 t            = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (lstep * 0.5f)) - orig) / dir;
    float3 original_pos = pos;
    float dist_done     = 0.0f;
    float front_value   = 1000000.0f;
    float _351;
    for (;;) {
        float tmin = min(min(t.x, t.y), t.z);
        pos_prev   = pos;
        pos += (dir * 1.0f);
        dist_done += 1.0f;
        float3 mid     = (pos_prev + pos) * 0.5f;
        float mip_data = mip0_adv_sampler.SampleLevel(_mip0_adv_sampler_sampler, ((mid + offset_dither) * upscale) / volume_size, 0.0f).x;
        if (mip_data > 0.0f) {
            _351 = length_native(original_pos - pos);
        } else {
            _351 = front_value;
        }
        front_value = _351;
        if ((mip_data > 0.0f) || (dist_done >= dist_to_go)) {
            break;
        }
        continue;
    }
    if (dist_done >= dist_to_go) {
        return 1000000.0f.xx;
    }
    pos        = orig + (dir * t_exit);
    dist_to_go = length_native(p_exit - p_entry);
    pos_prev   = pos;
    dir *= (-1.0f);
    _sign            = float3(bool3(dir.x >= 0.0f.xxx.x, dir.y >= 0.0f.xxx.y, dir.z >= 0.0f.xxx.z));
    lstep            = (_sign * 2.0f) - 1.0f.xxx;
    t                = ((((floor(pos - 0.5f.xxx) + 0.5f.xxx) + 0.5f.xxx) + (lstep * 0.5f)) - orig) / dir;
    original_pos     = pos;
    dist_done        = 0.0f;
    float back_value = 1000000.0f;
    float _454;
    for (;;) {
        float tmin_1 = min(min(t.x, t.y), t.z);
        pos_prev     = pos;
        pos += (dir * 1.0f);
        dist_done += 1.0f;
        float3 mid_1     = (pos_prev + pos) * 0.5f;
        float mip_data_1 = mip0_adv_sampler.Load(int4(int3(((mid_1 + offset_dither) * upscale) * 0.5f), 0)).x;
        if (mip_data_1 > 0.0f) {
            _454 = length_native(original_pos - pos);
        } else {
            _454 = back_value;
        }
        back_value = _454;
        if ((mip_data_1 > 0.0f) || (dist_done >= dist_to_go)) {
            break;
        }
        continue;
    }
    return float2(front_value, back_value);
}
void comp_main() {
    int2 index             = int2(dispatch_index.xy);
    float2 uv              = (float2(index) + camera_pixel_offset) / image_size;
    float2 ndc             = (uv * 2.0f) - 1.0f.xx;
    float2 param           = ndc;
    float3 ray_direction   = camera_direction(param);
    float2 dist_to_feature = 1e+09f.xx;
    if (render_volume != 0u) {
        float3 param_1  = ray_direction;
        float2 param_2  = ndc;
        float2 _516     = raymarch(param_1, param_2);
        dist_to_feature = _516;
    }
    raytrace_image[index] = dist_to_feature.xyxy;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
