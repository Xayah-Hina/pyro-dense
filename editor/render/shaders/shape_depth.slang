/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

import math;
import geometry;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float3 volume_size : packoffset(c0);
    float2 camera_pixel_offset : packoffset(c1);
    float2 image_size : packoffset(c1.z);
    float3 cam_f : packoffset(c2);
    float3 cam_r : packoffset(c3);
    float3 cam_u : packoffset(c4);
    float3 cam_pos : packoffset(c5);
    uint checkerboard_rendering : packoffset(c5.w);
    float scaling : packoffset(c6);
    uint raymarch_dithering : packoffset(c6.y);
    float raymarch_dithering_intensity : packoffset(c6.z);
    uint use_orthographic : packoffset(c6.w);
    float orthographic_width : packoffset(c7);
    uint show_shapes : packoffset(c7.y);
};
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
float3 camera_position(float2 normalized_device_coordinate) {
    if (!(use_orthographic != 0u)) {
        return cam_pos;
    }
    return (cam_pos + ((cam_r * normalized_device_coordinate.x) * orthographic_width)) + ((cam_u * normalized_device_coordinate.y) * orthographic_width);
}
float3 camera_direction(float2 normalized_device_coordinate) {
    if (use_orthographic != 0u) {
        return cam_f;
    }
    return normalize_native((cam_f + (cam_r * normalized_device_coordinate.x)) + (cam_u * normalized_device_coordinate.y));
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
float3 raymarch_sdf(float3 ray_pos, float3 dir, out float max_distance) {
    float3 param            = dir;
    float3 offset_dither    = get_offset_dither(param);
    float3 full_volume_size = volume_size;
    float3 delta_size       = 0.0f.xxx;
    max_distance            = 1e+09f;
    float3 orig             = ray_pos + ((volume_size * 0.5f) * scaling);
    float3 size             = full_volume_size * scaling;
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
    float3 _3433   = abs(dir);
    bool3 zero_dir = bool3(_3433.x < 9.99999996e-13f.xxx.x, _3433.y < 9.99999996e-13f.xxx.y, _3433.z < 9.99999996e-13f.xxx.z);
    t_back         = float3(zero_dir.x ? (-999999.0f).xxx.x : t_back.x, zero_dir.y ? (-999999.0f).xxx.y : t_back.y, zero_dir.z ? (-999999.0f).xxx.z : t_back.z);
    t_front        = float3(zero_dir.x ? 999999.0f.xxx.x : t_front.x, zero_dir.y ? 999999.0f.xxx.y : t_front.y, zero_dir.z ? 999999.0f.xxx.z : t_front.z);
    float t_entry  = max(max(t_back.x, t_back.y), t_back.z);
    float t_exit   = min(min(t_front.x, t_front.y), t_front.z);
    if (!(use_orthographic != 0u)) {
        t_entry = max(t_entry, 0.0f);
    }
    float3 p_entry = orig + (dir * t_entry);
    float3 p_exit  = orig + (dir * t_exit);
    if (t_entry > t_exit) {
        max_distance = 1e+09f;
        return 0.0f.xxx;
    }
    float3 pos          = orig + (dir * t_entry);
    float3 pos_prev     = pos;
    float3 original_pos = pos;
    float4 color        = 0.0f.xxxx;
    float step_size     = 0.100000001f;
    bool hit            = false;
    float max_dist      = length_native(p_exit - original_pos);
    Surface e;
    float data;
    float _3578;
    float param_3;
    Surface em;
    float param_6;
    for (;;) {
        if (length_native(original_pos - pos) > max_dist) {
            max_distance = 1e+09f;
            return 0.0f.xxx;
        }
        pos_prev = pos;
        pos += (dir * max(1.0f, step_size));
        float3 mid     = pos + offset_dither;
        float dt       = length_native(pos - pos_prev);
        float min_data = 1e+09f;
        for (int collider_id = 0; collider_id < collider_count; collider_id++) {
            e                = collider[collider_id];
            float local_mask = 1.0f;
            if ((e.flags & 1u) != 0u) {
                float3 param_1 = mid;
                int param_2    = collider_id;
                float _3586    = get_collider_mask(param_1, param_2, param_3);
                local_mask     = param_3;
                _3578          = _3586 + 1.0f;
            } else {
                _3578 = 1e+09f;
            }
            data     = _3578;
            min_data = min(data, min_data);
            if ((data < 2.0f) && (local_mask > 0.100000001f)) {
                max_distance = length_native(pos - original_pos);
                return mid;
            }
        }
        for (int emitter_id = 0; emitter_id < emitter_count; emitter_id++) {
            em                 = emitter[emitter_id];
            float local_mask_1 = 1.0f;
            float3 param_4     = mid;
            int param_5        = emitter_id;
            float _3689        = get_emitter_mask_noramp(param_4, param_5, param_6);
            local_mask_1       = param_6;
            data               = _3689 + 1.0f;
            min_data           = min(data, min_data);
            bool _3696         = data < 2.0f;
            bool _3703;
            if (_3696) {
                _3703 = (em.flags & 1u) != 0u;
            } else {
                _3703 = _3696;
            }
            if (_3703 && (local_mask_1 > 0.100000001f)) {
                max_distance = length_native(pos - original_pos);
                return mid;
            }
        }
        for (int force_id = 0; force_id < force_count; force_id++) {
            ForceMask f        = forces[force_id];
            float local_mask_2 = 1.0f;
            float3 param_7     = pos;
            int param_8        = f.start_shapes;
            int param_9        = f.num_shapes;
            data               = get_force_mask_noramp(param_7, param_8, param_9) + 1.0f;
            min_data           = min(data, min_data);
            bool show_mask     = true;
            if (((data < 2.0f) && show_mask) && (local_mask_2 > 0.100000001f)) {
                max_distance = length_native(pos - original_pos);
                return mid;
            }
        }
        step_size = 0.0f + (clamp(min_data - 1.0f, 0.0f, 1.0f) * 2.0f);
        continue;
    }
}
void comp_main() {
    int2 index               = int2(dispatch_index.xy);
    float2 invdim            = 1.0f.xx / image_size;
    float2 uv                = (float2(index) + camera_pixel_offset) * invdim;
    float2 ndc               = (uv * 2.0f) - 1.0f.xx;
    float2 param             = ndc;
    float3 ray_position      = camera_position(param);
    float2 param_1           = ndc;
    float3 ray_direction     = camera_direction(param_1);
    float max_distance       = 1e+09f;
    float3 collision         = 0.0f.xxx;
    bool anything_to_display = false;
    Surface e;
    for (int collider_id_loop = 0; collider_id_loop < collider_count; collider_id_loop++) {
        e = collider[collider_id_loop];
        bool _3930;
        if (!anything_to_display) {
            _3930 = (e.flags & 1u) != 0u;
        } else {
            _3930 = anything_to_display;
        }
        anything_to_display = _3930;
    }
    Surface e_1;
    for (int emitter_id_loop = 0; emitter_id_loop < emitter_count; emitter_id_loop++) {
        e_1 = emitter[emitter_id_loop];
        bool _4015;
        if (!anything_to_display) {
            _4015 = (e_1.flags & 1u) != 0u;
        } else {
            _4015 = anything_to_display;
        }
        anything_to_display = _4015;
    }
    for (int force_id_loop = 0; force_id_loop < force_count; force_id_loop++) {
        ForceMask f         = forces[force_id_loop];
        bool show_mask      = (f.visible != 0u);
        anything_to_display = anything_to_display || show_mask;
    }
    if (!(show_shapes != 0u)) {
        anything_to_display = false;
    }
    if (anything_to_display) {
        float3 param_2 = ray_position;
        float3 param_3 = ray_direction;
        float param_4;
        float3 _4125 = raymarch_sdf(param_2, param_3, param_4);
        max_distance = param_4;
        collision    = _4125;
    }
    raytrace_image[index] = max_distance.xxxx;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
