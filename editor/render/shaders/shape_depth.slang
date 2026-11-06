/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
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
    Collider e;
    float data;
    float _3578;
    float param_3;
    Emitter em;
    float param_6;
    Force f;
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
            e.collider_albedo            = collider[collider_id].collider_albedo;
            e.velocity_transfer_volume   = collider[collider_id].velocity_transfer_volume;
            e.collider_emissive          = collider[collider_id].collider_emissive;
            e.velocity_transfer_particle = collider[collider_id].velocity_transfer_particle;
            e.start_shapes               = collider[collider_id].start_shapes;
            e.num_shapes                 = collider[collider_id].num_shapes;
            e.collider_active            = collider[collider_id].collider_active;
            e.flags                      = collider[collider_id].flags;
            float local_mask             = 1.0f;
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
            em.emit_pulse_cycle         = emitter[emitter_id].emit_pulse_cycle;
            em.temperature_strength     = emitter[emitter_id].temperature_strength;
            em.fuel_strength            = emitter[emitter_id].fuel_strength;
            em.smoke_strength           = emitter[emitter_id].smoke_strength;
            em.fuel_max                 = emitter[emitter_id].fuel_max;
            em.smoke_max                = emitter[emitter_id].smoke_max;
            em.temperature_max          = emitter[emitter_id].temperature_max;
            em.fuel_rate                = emitter[emitter_id].fuel_rate;
            em.smoke_rate               = emitter[emitter_id].smoke_rate;
            em.temperature_rate         = emitter[emitter_id].temperature_rate;
            em.smoke_primary_color      = emitter[emitter_id].smoke_primary_color;
            em.fuel_tightness           = emitter[emitter_id].fuel_tightness;
            em.emit_active              = emitter[emitter_id].emit_active;
            em.smoke_tightness          = emitter[emitter_id].smoke_tightness;
            em.emit_pulse_active        = emitter[emitter_id].emit_pulse_active;
            em.temperature_tightness    = emitter[emitter_id].temperature_tightness;
            em.divergence_rate          = emitter[emitter_id].divergence_rate;
            em.velocity_transfer        = emitter[emitter_id].velocity_transfer;
            em.start_shapes             = emitter[emitter_id].start_shapes;
            em.num_shapes               = emitter[emitter_id].num_shapes;
            em.start_forces             = emitter[emitter_id].start_forces;
            em.num_forces               = emitter[emitter_id].num_forces;
            em.divergence_rnd_scale     = emitter[emitter_id].divergence_rnd_scale;
            em.divergence_rnd_intensity = emitter[emitter_id].divergence_rnd_intensity;
            em.divergence_rnd_seed      = emitter[emitter_id].divergence_rnd_seed;
            em.divergence_rnd_speed     = emitter[emitter_id].divergence_rnd_speed;
            em.emitter_albedo           = emitter[emitter_id].emitter_albedo;
            em.emitter_emissive         = emitter[emitter_id].emitter_emissive;
            em.flags                    = emitter[emitter_id].flags;
            em.emission_smoothness      = emitter[emitter_id].emission_smoothness;
            float local_mask_1          = 1.0f;
            float3 param_4              = mid;
            int param_5                 = emitter_id;
            float _3689                 = get_emitter_mask_noramp(param_4, param_5, param_6);
            local_mask_1                = param_6;
            data                        = _3689 + 1.0f;
            min_data                    = min(data, min_data);
            bool _3696                  = data < 2.0f;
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
            Force_1 _3744;
            _3744.rot   = asfloat(forces.Load4(force_id * 144 + 0));
            _3744.pos   = asfloat(forces.Load3(force_id * 144 + 16));
            _3744.scale = asfloat(forces.Load(force_id * 144 + 28));
            _3744.type  = int(forces.Load(force_id * 144 + 32));
            [unroll]
            for (int _18ident = 0; _18ident < 12; _18ident++) {
                _3744.params[_18ident] = asfloat(forces.Load(_18ident * 4 + force_id * 144 + 36));
            }
            [unroll]
            for (int _19ident = 0; _19ident < 7; _19ident++) {
                _3744.chaos_params[_19ident] = asfloat(forces.Load(_19ident * 4 + force_id * 144 + 84));
            }
            [unroll]
            for (int _20ident = 0; _20ident < 4; _20ident++) {
                _3744.weighting_params[_20ident] = forces.Load(_20ident * 4 + force_id * 144 + 112);
            }
            _3744.start_shapes    = int(forces.Load(force_id * 144 + 128));
            _3744.num_shapes      = int(forces.Load(force_id * 144 + 132));
            _3744.curl_noise      = forces.Load(force_id * 144 + 136);
            _3744.should_display  = forces.Load(force_id * 144 + 140);
            f.rot                 = _3744.rot;
            f.pos                 = _3744.pos;
            f.scale               = _3744.scale;
            f.type                = _3744.type;
            f.params[0]           = _3744.params[0];
            f.params[1]           = _3744.params[1];
            f.params[2]           = _3744.params[2];
            f.params[3]           = _3744.params[3];
            f.params[4]           = _3744.params[4];
            f.params[5]           = _3744.params[5];
            f.params[6]           = _3744.params[6];
            f.params[7]           = _3744.params[7];
            f.params[8]           = _3744.params[8];
            f.params[9]           = _3744.params[9];
            f.params[10]          = _3744.params[10];
            f.params[11]          = _3744.params[11];
            f.chaos_params[0]     = _3744.chaos_params[0];
            f.chaos_params[1]     = _3744.chaos_params[1];
            f.chaos_params[2]     = _3744.chaos_params[2];
            f.chaos_params[3]     = _3744.chaos_params[3];
            f.chaos_params[4]     = _3744.chaos_params[4];
            f.chaos_params[5]     = _3744.chaos_params[5];
            f.chaos_params[6]     = _3744.chaos_params[6];
            f.weighting_params[0] = _3744.weighting_params[0];
            f.weighting_params[1] = _3744.weighting_params[1];
            f.weighting_params[2] = _3744.weighting_params[2];
            f.weighting_params[3] = _3744.weighting_params[3];
            f.start_shapes        = _3744.start_shapes;
            f.num_shapes          = _3744.num_shapes;
            f.curl_noise          = _3744.curl_noise != 0u;
            f.should_display      = _3744.should_display != 0u;
            float local_mask_2    = 1.0f;
            float3 param_7        = pos;
            int param_8           = f.start_shapes;
            int param_9           = f.num_shapes;
            data                  = get_force_mask_noramp(param_7, param_8, param_9) + 1.0f;
            min_data              = min(data, min_data);
            bool show_mask        = true;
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
    Collider e;
    for (int collider_id_loop = 0; collider_id_loop < collider_count; collider_id_loop++) {
        e.collider_albedo            = collider[collider_id_loop].collider_albedo;
        e.velocity_transfer_volume   = collider[collider_id_loop].velocity_transfer_volume;
        e.collider_emissive          = collider[collider_id_loop].collider_emissive;
        e.velocity_transfer_particle = collider[collider_id_loop].velocity_transfer_particle;
        e.start_shapes               = collider[collider_id_loop].start_shapes;
        e.num_shapes                 = collider[collider_id_loop].num_shapes;
        e.collider_active            = collider[collider_id_loop].collider_active;
        e.flags                      = collider[collider_id_loop].flags;
        bool _3930;
        if (!anything_to_display) {
            _3930 = (e.flags & 1u) != 0u;
        } else {
            _3930 = anything_to_display;
        }
        anything_to_display = _3930;
    }
    Emitter e_1;
    for (int emitter_id_loop = 0; emitter_id_loop < emitter_count; emitter_id_loop++) {
        e_1.emit_pulse_cycle         = emitter[emitter_id_loop].emit_pulse_cycle;
        e_1.temperature_strength     = emitter[emitter_id_loop].temperature_strength;
        e_1.fuel_strength            = emitter[emitter_id_loop].fuel_strength;
        e_1.smoke_strength           = emitter[emitter_id_loop].smoke_strength;
        e_1.fuel_max                 = emitter[emitter_id_loop].fuel_max;
        e_1.smoke_max                = emitter[emitter_id_loop].smoke_max;
        e_1.temperature_max          = emitter[emitter_id_loop].temperature_max;
        e_1.fuel_rate                = emitter[emitter_id_loop].fuel_rate;
        e_1.smoke_rate               = emitter[emitter_id_loop].smoke_rate;
        e_1.temperature_rate         = emitter[emitter_id_loop].temperature_rate;
        e_1.smoke_primary_color      = emitter[emitter_id_loop].smoke_primary_color;
        e_1.fuel_tightness           = emitter[emitter_id_loop].fuel_tightness;
        e_1.emit_active              = emitter[emitter_id_loop].emit_active;
        e_1.smoke_tightness          = emitter[emitter_id_loop].smoke_tightness;
        e_1.emit_pulse_active        = emitter[emitter_id_loop].emit_pulse_active;
        e_1.temperature_tightness    = emitter[emitter_id_loop].temperature_tightness;
        e_1.divergence_rate          = emitter[emitter_id_loop].divergence_rate;
        e_1.velocity_transfer        = emitter[emitter_id_loop].velocity_transfer;
        e_1.start_shapes             = emitter[emitter_id_loop].start_shapes;
        e_1.num_shapes               = emitter[emitter_id_loop].num_shapes;
        e_1.start_forces             = emitter[emitter_id_loop].start_forces;
        e_1.num_forces               = emitter[emitter_id_loop].num_forces;
        e_1.divergence_rnd_scale     = emitter[emitter_id_loop].divergence_rnd_scale;
        e_1.divergence_rnd_intensity = emitter[emitter_id_loop].divergence_rnd_intensity;
        e_1.divergence_rnd_seed      = emitter[emitter_id_loop].divergence_rnd_seed;
        e_1.divergence_rnd_speed     = emitter[emitter_id_loop].divergence_rnd_speed;
        e_1.emitter_albedo           = emitter[emitter_id_loop].emitter_albedo;
        e_1.emitter_emissive         = emitter[emitter_id_loop].emitter_emissive;
        e_1.flags                    = emitter[emitter_id_loop].flags;
        e_1.emission_smoothness      = emitter[emitter_id_loop].emission_smoothness;
        bool _4015;
        if (!anything_to_display) {
            _4015 = (e_1.flags & 1u) != 0u;
        } else {
            _4015 = anything_to_display;
        }
        anything_to_display = _4015;
    }
    Force f;
    for (int force_id_loop = 0; force_id_loop < force_count; force_id_loop++) {
        Force_1 _4031;
        _4031.rot   = asfloat(forces.Load4(force_id_loop * 144 + 0));
        _4031.pos   = asfloat(forces.Load3(force_id_loop * 144 + 16));
        _4031.scale = asfloat(forces.Load(force_id_loop * 144 + 28));
        _4031.type  = int(forces.Load(force_id_loop * 144 + 32));
        [unroll]
        for (int _21ident = 0; _21ident < 12; _21ident++) {
            _4031.params[_21ident] = asfloat(forces.Load(_21ident * 4 + force_id_loop * 144 + 36));
        }
        [unroll]
        for (int _22ident = 0; _22ident < 7; _22ident++) {
            _4031.chaos_params[_22ident] = asfloat(forces.Load(_22ident * 4 + force_id_loop * 144 + 84));
        }
        [unroll]
        for (int _23ident = 0; _23ident < 4; _23ident++) {
            _4031.weighting_params[_23ident] = forces.Load(_23ident * 4 + force_id_loop * 144 + 112);
        }
        _4031.start_shapes    = int(forces.Load(force_id_loop * 144 + 128));
        _4031.num_shapes      = int(forces.Load(force_id_loop * 144 + 132));
        _4031.curl_noise      = forces.Load(force_id_loop * 144 + 136);
        _4031.should_display  = forces.Load(force_id_loop * 144 + 140);
        f.rot                 = _4031.rot;
        f.pos                 = _4031.pos;
        f.scale               = _4031.scale;
        f.type                = _4031.type;
        f.params[0]           = _4031.params[0];
        f.params[1]           = _4031.params[1];
        f.params[2]           = _4031.params[2];
        f.params[3]           = _4031.params[3];
        f.params[4]           = _4031.params[4];
        f.params[5]           = _4031.params[5];
        f.params[6]           = _4031.params[6];
        f.params[7]           = _4031.params[7];
        f.params[8]           = _4031.params[8];
        f.params[9]           = _4031.params[9];
        f.params[10]          = _4031.params[10];
        f.params[11]          = _4031.params[11];
        f.chaos_params[0]     = _4031.chaos_params[0];
        f.chaos_params[1]     = _4031.chaos_params[1];
        f.chaos_params[2]     = _4031.chaos_params[2];
        f.chaos_params[3]     = _4031.chaos_params[3];
        f.chaos_params[4]     = _4031.chaos_params[4];
        f.chaos_params[5]     = _4031.chaos_params[5];
        f.chaos_params[6]     = _4031.chaos_params[6];
        f.weighting_params[0] = _4031.weighting_params[0];
        f.weighting_params[1] = _4031.weighting_params[1];
        f.weighting_params[2] = _4031.weighting_params[2];
        f.weighting_params[3] = _4031.weighting_params[3];
        f.start_shapes        = _4031.start_shapes;
        f.num_shapes          = _4031.num_shapes;
        f.curl_noise          = _4031.curl_noise != 0u;
        f.should_display      = _4031.should_display != 0u;
        bool show_mask        = f.should_display;
        anything_to_display   = anything_to_display || show_mask;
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
