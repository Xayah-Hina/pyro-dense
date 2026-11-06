/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
import geometry;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float render_scattering : packoffset(c0);
    float render_emissive : packoffset(c0.y);
    uint use_accelerator : packoffset(c0.z);
    uint mix_geometry : packoffset(c0.w);
    float3 cam_f : packoffset(c1);
    float3 cam_r : packoffset(c2);
    float3 cam_u : packoffset(c3);
    float3 cam_pos : packoffset(c4);
    uint checkerboard_rendering : packoffset(c4.w);
    float scattering_intensity_shapes : packoffset(c5);
    float scaling : packoffset(c5.y);
    uint raymarch_tricubic_shadows : packoffset(c5.z);
    uint raymarch_dithering : packoffset(c5.w);
    float raymarch_dithering_intensity : packoffset(c6);
    uint use_orthographic : packoffset(c6.y);
    float orthographic_width : packoffset(c6.z);
    uint show_shapes : packoffset(c6.w);
    int frame_oddness : packoffset(c7);
    int lighting_quality_multiplier : packoffset(c7.y);
    float3 volume_size : packoffset(c8);
    float2 camera_pixel_offset : packoffset(c9);
    float2 image_size : packoffset(c9.z);
};
[[vk::binding(0, 0)]]
Texture3D<float4> shadow_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _shadow_sampler_sampler : register(s0, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> mip0_sampler : register(t1, space0);
[[vk::binding(33, 0)]]
SamplerState _mip0_sampler_sampler : register(s1, space0);
[[vk::binding(3, 0)]]
Texture2D<float4> background_sampler : register(t3, space0);
[[vk::binding(2, 0)]]
Texture2D<float4> accelerator_sampler : register(t2, space0);
[[vk::binding(12, 0)]]
Texture2D<float4> render_opaque : register(t12, space0);
[[vk::binding(16, 0)]]
RWTexture2D<float4> raytrace_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
static float eps;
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
float3 raymarch_sdf(float3 ray_pos, float3 dir, float accelerator, out float max_distance, inout int out_collider_id, inout int out_emitter_id, inout int out_force_id) {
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
    float3 _3851   = abs(dir);
    bool3 zero_dir = bool3(_3851.x < 9.99999996e-13f.xxx.x, _3851.y < 9.99999996e-13f.xxx.y, _3851.z < 9.99999996e-13f.xxx.z);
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
        out_collider_id = -1;
        out_emitter_id  = -1;
        max_distance    = 1e+09f;
        return 0.0f.xxx;
    }
    float3 pos          = orig + (dir * t_entry);
    float3 pos_prev     = pos;
    float3 original_pos = pos;
    pos += (dir * (accelerator - 3.0f));
    float4 color    = 0.0f.xxxx;
    float step_size = 1.0f;
    bool hit        = false;
    float max_dist  = length_native(p_exit - original_pos);
    Collider e;
    float data;
    float _4006;
    float param_3;
    Emitter em;
    float _4125;
    float param_6;
    Force f;
    float _4269;
    for (;;) {
        if (length_native(original_pos - pos) > max_dist) {
            max_distance = 1e+09f;
            return 0.0f.xxx;
        }
        pos_prev = pos;
        pos += (dir * max(0.5f * step_size, 0.100000001f));
        float3 mid     = ((pos_prev + pos) * 0.5f) + offset_dither;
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
                float _4014    = get_collider_mask(param_1, param_2, param_3);
                local_mask     = param_3;
                _4006          = _4014 + 1.0f;
            } else {
                _4006 = 1e+09f;
            }
            data     = _4006;
            min_data = min(data, min_data);
            if ((data < 1.5f) && (local_mask > 0.100000001f)) {
                out_collider_id = collider_id;
                out_emitter_id  = -1;
                out_force_id    = -1;
                max_distance    = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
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
            if ((em.flags & 1u) != 0u) {
                float3 param_4 = mid;
                int param_5    = emitter_id;
                float _4133    = get_emitter_mask_noramp(param_4, param_5, param_6);
                local_mask_1   = param_6;
                _4125          = _4133 + 1.0f;
            } else {
                _4125 = 1e+09f;
            }
            data     = _4125;
            min_data = min(data, min_data);
            if ((data < 1.5f) && (local_mask_1 > 0.100000001f)) {
                out_emitter_id  = emitter_id;
                out_collider_id = -1;
                out_force_id    = -1;
                max_distance    = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
                return mid;
            }
        }
        for (int force_id = 0; force_id < force_count; force_id++) {
            Force_1 _4191;
            _4191.rot   = asfloat(forces.Load4(force_id * 144 + 0));
            _4191.pos   = asfloat(forces.Load3(force_id * 144 + 16));
            _4191.scale = asfloat(forces.Load(force_id * 144 + 28));
            _4191.type  = int(forces.Load(force_id * 144 + 32));
            [unroll]
            for (int _18ident = 0; _18ident < 12; _18ident++) {
                _4191.params[_18ident] = asfloat(forces.Load(_18ident * 4 + force_id * 144 + 36));
            }
            [unroll]
            for (int _19ident = 0; _19ident < 7; _19ident++) {
                _4191.chaos_params[_19ident] = asfloat(forces.Load(_19ident * 4 + force_id * 144 + 84));
            }
            [unroll]
            for (int _20ident = 0; _20ident < 4; _20ident++) {
                _4191.weighting_params[_20ident] = forces.Load(_20ident * 4 + force_id * 144 + 112);
            }
            _4191.start_shapes    = int(forces.Load(force_id * 144 + 128));
            _4191.num_shapes      = int(forces.Load(force_id * 144 + 132));
            _4191.curl_noise      = forces.Load(force_id * 144 + 136);
            _4191.should_display  = forces.Load(force_id * 144 + 140);
            f.rot                 = _4191.rot;
            f.pos                 = _4191.pos;
            f.scale               = _4191.scale;
            f.type                = _4191.type;
            f.params[0]           = _4191.params[0];
            f.params[1]           = _4191.params[1];
            f.params[2]           = _4191.params[2];
            f.params[3]           = _4191.params[3];
            f.params[4]           = _4191.params[4];
            f.params[5]           = _4191.params[5];
            f.params[6]           = _4191.params[6];
            f.params[7]           = _4191.params[7];
            f.params[8]           = _4191.params[8];
            f.params[9]           = _4191.params[9];
            f.params[10]          = _4191.params[10];
            f.params[11]          = _4191.params[11];
            f.chaos_params[0]     = _4191.chaos_params[0];
            f.chaos_params[1]     = _4191.chaos_params[1];
            f.chaos_params[2]     = _4191.chaos_params[2];
            f.chaos_params[3]     = _4191.chaos_params[3];
            f.chaos_params[4]     = _4191.chaos_params[4];
            f.chaos_params[5]     = _4191.chaos_params[5];
            f.chaos_params[6]     = _4191.chaos_params[6];
            f.weighting_params[0] = _4191.weighting_params[0];
            f.weighting_params[1] = _4191.weighting_params[1];
            f.weighting_params[2] = _4191.weighting_params[2];
            f.weighting_params[3] = _4191.weighting_params[3];
            f.start_shapes        = _4191.start_shapes;
            f.num_shapes          = _4191.num_shapes;
            f.curl_noise          = _4191.curl_noise != 0u;
            f.should_display      = _4191.should_display != 0u;
            float local_mask_2    = 1.0f;
            bool show_mask        = f.should_display;
            if (show_mask) {
                float3 param_7 = mid;
                int param_8    = f.start_shapes;
                int param_9    = f.num_shapes;
                _4269          = get_force_mask_noramp(param_7, param_8, param_9) + 1.0f;
            } else {
                _4269 = 1e+09f;
            }
            data     = _4269;
            min_data = min(data, min_data);
            if ((data < 1.5f) && (local_mask_2 > 0.100000001f)) {
                out_force_id    = force_id;
                out_collider_id = -1;
                out_emitter_id  = -1;
                max_distance    = length_native((pos - ((volume_size * 0.5f) * scaling)) - ray_pos);
                return mid;
            }
        }
        step_size = min_data - 1.5f;
        continue;
    }
}
float3 sdf_normal_emitters(float3 p, int emit_id) {
    float local_mask = 1.0f;
    float3 param     = p + float3(0.25f, -0.25f, -0.25f);
    int param_1      = emit_id;
    float param_2;
    float _3693    = get_emitter_mask_noramp(param, param_1, param_2);
    local_mask     = param_2;
    float3 param_3 = p + float3(-0.25f, -0.25f, 0.25f);
    int param_4    = emit_id;
    float param_5;
    float _3702    = get_emitter_mask_noramp(param_3, param_4, param_5);
    local_mask     = param_5;
    float3 param_6 = p + float3(-0.25f, 0.25f, -0.25f);
    int param_7    = emit_id;
    float param_8;
    float _3712    = get_emitter_mask_noramp(param_6, param_7, param_8);
    local_mask     = param_8;
    float3 param_9 = p + 0.25f.xxx;
    int param_10   = emit_id;
    float param_11;
    float _3722 = get_emitter_mask_noramp(param_9, param_10, param_11);
    local_mask  = param_11;
    return normalize_native((((float3(1.0f, -1.0f, -1.0f) * _3693) + (float3(-1.0f, -1.0f, 1.0f) * _3702)) + (float3(-1.0f, 1.0f, -1.0f) * _3712)) + (1.0f.xxx * _3722));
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
float4 get_shadow_tricubic(float3 tex_coord, float3 texture_resolution) {
    float3 param   = tex_coord;
    float3 param_1 = texture_resolution;
    return sample_tricubic(shadow_sampler, _shadow_sampler_sampler, param, param_1);
}
float4 sample_voxel_shadow(float3 p, float3 size) {
    float3 coord = (p + (0.5f.xxx * float(lighting_quality_multiplier))) / (size * float(lighting_quality_multiplier));
    float weight = 1.0f;
    bool _3588   = any(bool3(coord.x < (-0.00999999978f).xxx.x, coord.y < (-0.00999999978f).xxx.y, coord.z < (-0.00999999978f).xxx.z));
    bool _3602;
    if (!_3588) {
        float3 _3598 = (1.0f / float(lighting_quality_multiplier)).xxx + 0.00999999978f.xxx;
        _3602        = any(bool3(_3598.x < coord.x, _3598.y < coord.y, _3598.z < coord.z));
    } else {
        _3602 = _3588;
    }
    if (_3602) {
        weight = 0.0f;
    }
    if (raymarch_tricubic_shadows != 0u) {
        float3 param   = coord;
        float3 param_1 = size * float(lighting_quality_multiplier);
        return lerp(1.0f.xxxx, get_shadow_tricubic(param, param_1), weight.xxxx);
    } else {
        return lerp(1.0f.xxxx, shadow_sampler.SampleLevel(_shadow_sampler_sampler, coord, 0.0f), weight.xxxx);
    }
}
float4 get_lighting_emitters(float3 dir, int emitter_id, float3 pos) {
    float4 color  = 1.0f.xxxx;
    float3 param  = pos;
    int param_1   = emitter_id;
    float3 normal = sdf_normal_emitters(param, param_1);
    float3 size   = volume_size * scaling;
    Emitter e;
    e.emit_pulse_cycle         = emitter[emitter_id].emit_pulse_cycle;
    e.temperature_strength     = emitter[emitter_id].temperature_strength;
    e.fuel_strength            = emitter[emitter_id].fuel_strength;
    e.smoke_strength           = emitter[emitter_id].smoke_strength;
    e.fuel_max                 = emitter[emitter_id].fuel_max;
    e.smoke_max                = emitter[emitter_id].smoke_max;
    e.temperature_max          = emitter[emitter_id].temperature_max;
    e.fuel_rate                = emitter[emitter_id].fuel_rate;
    e.smoke_rate               = emitter[emitter_id].smoke_rate;
    e.temperature_rate         = emitter[emitter_id].temperature_rate;
    e.smoke_primary_color      = emitter[emitter_id].smoke_primary_color;
    e.fuel_tightness           = emitter[emitter_id].fuel_tightness;
    e.emit_active              = emitter[emitter_id].emit_active;
    e.smoke_tightness          = emitter[emitter_id].smoke_tightness;
    e.emit_pulse_active        = emitter[emitter_id].emit_pulse_active;
    e.temperature_tightness    = emitter[emitter_id].temperature_tightness;
    e.divergence_rate          = emitter[emitter_id].divergence_rate;
    e.velocity_transfer        = emitter[emitter_id].velocity_transfer;
    e.start_shapes             = emitter[emitter_id].start_shapes;
    e.num_shapes               = emitter[emitter_id].num_shapes;
    e.start_forces             = emitter[emitter_id].start_forces;
    e.num_forces               = emitter[emitter_id].num_forces;
    e.divergence_rnd_scale     = emitter[emitter_id].divergence_rnd_scale;
    e.divergence_rnd_intensity = emitter[emitter_id].divergence_rnd_intensity;
    e.divergence_rnd_seed      = emitter[emitter_id].divergence_rnd_seed;
    e.divergence_rnd_speed     = emitter[emitter_id].divergence_rnd_speed;
    e.emitter_albedo           = emitter[emitter_id].emitter_albedo;
    e.emitter_emissive         = emitter[emitter_id].emitter_emissive;
    e.flags                    = emitter[emitter_id].flags;
    e.emission_smoothness      = emitter[emitter_id].emission_smoothness;
    if (((abs(normal.x) + abs(normal.y)) + abs(normal.z)) > 0.0f) {
        normal = normalize_native(normal);
    } else {
        return 1.0f.xxxx;
    }
    float3 param_2           = pos + (normal * 0.200000003f);
    float3 param_3           = size;
    float4 shadow_sample     = sample_voxel_shadow(param_2, param_3);
    float3 _4426             = (shadow_sample.xyz * e.emitter_albedo) + e.emitter_emissive;
    color.x                  = _4426.x;
    color.y                  = _4426.y;
    color.z                  = _4426.z;
    float4 full_scatter_data = mip0_sampler.SampleLevel(_mip0_sampler_sampler, (pos + (normal * 0.200000003f)) / size, 0.0f);
    float4 _4455             = color;
    float3 _4457             = _4455.xyz + (((full_scatter_data.yzw * e.emitter_albedo) * scattering_intensity_shapes) * render_scattering);
    color.x                  = _4457.x;
    color.y                  = _4457.y;
    color.z                  = _4457.z;
    return max(color, 0.0f.xxxx);
}
float3 sdf_normal_colliders(float3 p, int collider_id) {
    float local_mask = 1.0f;
    float3 param     = p + float3(0.25f, -0.25f, -0.25f);
    int param_1      = collider_id;
    float param_2;
    float _3644    = get_collider_mask(param, param_1, param_2);
    local_mask     = param_2;
    float3 param_3 = p + float3(-0.25f, -0.25f, 0.25f);
    int param_4    = collider_id;
    float param_5;
    float _3655    = get_collider_mask(param_3, param_4, param_5);
    local_mask     = param_5;
    float3 param_6 = p + float3(-0.25f, 0.25f, -0.25f);
    int param_7    = collider_id;
    float param_8;
    float _3667    = get_collider_mask(param_6, param_7, param_8);
    local_mask     = param_8;
    float3 param_9 = p + 0.25f.xxx;
    int param_10   = collider_id;
    float param_11;
    float _3679 = get_collider_mask(param_9, param_10, param_11);
    local_mask  = param_11;
    return normalize_native((((float3(1.0f, -1.0f, -1.0f) * _3644) + (float3(-1.0f, -1.0f, 1.0f) * _3655)) + (float3(-1.0f, 1.0f, -1.0f) * _3667)) + (1.0f.xxx * _3679));
}
float4 get_lighting_colliders(float3 dir, int collider_id, float3 pos) {
    float4 color  = 1.0f.xxxx;
    float3 param  = pos;
    int param_1   = collider_id;
    float3 normal = sdf_normal_colliders(param, param_1);
    float3 size   = volume_size * scaling;
    Collider e;
    e.collider_albedo            = collider[collider_id].collider_albedo;
    e.velocity_transfer_volume   = collider[collider_id].velocity_transfer_volume;
    e.collider_emissive          = collider[collider_id].collider_emissive;
    e.velocity_transfer_particle = collider[collider_id].velocity_transfer_particle;
    e.start_shapes               = collider[collider_id].start_shapes;
    e.num_shapes                 = collider[collider_id].num_shapes;
    e.collider_active            = collider[collider_id].collider_active;
    e.flags                      = collider[collider_id].flags;
    if (((abs(normal.x) + abs(normal.y)) + abs(normal.z)) > 0.0f) {
        normal = normalize_native(normal);
    } else {
        return 1.0f.xxxx;
    }
    float3 param_2           = pos + (normal * 0.200000003f);
    float3 param_3           = size;
    float4 shadow_sample     = sample_voxel_shadow(param_2, param_3);
    float3 _4538             = (shadow_sample.xyz * e.collider_albedo) + (e.collider_emissive * render_emissive);
    color.x                  = _4538.x;
    color.y                  = _4538.y;
    color.z                  = _4538.z;
    float4 full_scatter_data = mip0_sampler.SampleLevel(_mip0_sampler_sampler, (pos + (normal * 0.200000003f)) / size, 0.0f);
    float4 _4565             = color;
    float3 _4567             = _4565.xyz + (((full_scatter_data.yzw * e.collider_albedo) * scattering_intensity_shapes) * render_scattering);
    color.x                  = _4567.x;
    color.y                  = _4567.y;
    color.z                  = _4567.z;
    return max(color, 0.0f.xxxx);
}
void comp_main() {
    eps           = 9.99999975e-05f;
    int2 index    = int2(dispatch_index.xy);
    float2 invdim = 1.0f.xx / image_size;
    if (checkerboard_rendering != 0u) {
        int checker = int((dispatch_index.y + uint(frame_oddness)) % 2u);
        index.x     = (2 * index.x) + checker;
    }
    float4 color = background_sampler.Load(int3(index, 0));
    float acc    = 0.0f;
    if (use_accelerator != 0u) {
        acc = accelerator_sampler.Load(int3((index + int2(0, 0)) / int2(4, 4), 0)).x;
        acc = min(acc, accelerator_sampler.Load(int3((index + int2(-4, -4)) / int2(4, 4), 0)).x);
        acc = min(acc, accelerator_sampler.Load(int3((index + int2(-4, 4)) / int2(4, 4), 0)).x);
        acc = min(acc, accelerator_sampler.Load(int3((index + int2(4, -4)) / int2(4, 4), 0)).x);
        acc = min(acc, accelerator_sampler.Load(int3((index + int2(4, 4)) / int2(4, 4), 0)).x);
    }
    float2 uv                = (float2(index) + camera_pixel_offset) / image_size;
    float2 ndc               = (uv * 2.0f) - 1.0f.xx;
    float2 param             = ndc;
    float3 ray_direction     = camera_direction(param);
    float2 param_1           = ndc;
    float3 ray_position      = camera_position(param_1);
    float4 color_colliders   = 0.0f.xxxx;
    float max_distance       = 1e+09f;
    int collider_id          = -1;
    int emitter_id           = -1;
    int force_id             = -1;
    float3 collision         = 0.0f.xxx;
    float intensity          = 0.0f;
    bool anything_to_display = false;
    if (acc > 100000000.0f) {
        color.w = 1e+09f;
    } else {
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
            bool _4758;
            if (!anything_to_display) {
                _4758 = (e.flags & 1u) != 0u;
            } else {
                _4758 = anything_to_display;
            }
            anything_to_display = _4758;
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
            bool _4843;
            if (!anything_to_display) {
                _4843 = (e_1.flags & 1u) != 0u;
            } else {
                _4843 = anything_to_display;
            }
            anything_to_display = _4843;
        }
        Force f;
        for (int force_id_loop = 0; force_id_loop < force_count; force_id_loop++) {
            Force_1 _4859;
            _4859.rot   = asfloat(forces.Load4(force_id_loop * 144 + 0));
            _4859.pos   = asfloat(forces.Load3(force_id_loop * 144 + 16));
            _4859.scale = asfloat(forces.Load(force_id_loop * 144 + 28));
            _4859.type  = int(forces.Load(force_id_loop * 144 + 32));
            [unroll]
            for (int _21ident = 0; _21ident < 12; _21ident++) {
                _4859.params[_21ident] = asfloat(forces.Load(_21ident * 4 + force_id_loop * 144 + 36));
            }
            [unroll]
            for (int _22ident = 0; _22ident < 7; _22ident++) {
                _4859.chaos_params[_22ident] = asfloat(forces.Load(_22ident * 4 + force_id_loop * 144 + 84));
            }
            [unroll]
            for (int _23ident = 0; _23ident < 4; _23ident++) {
                _4859.weighting_params[_23ident] = forces.Load(_23ident * 4 + force_id_loop * 144 + 112);
            }
            _4859.start_shapes    = int(forces.Load(force_id_loop * 144 + 128));
            _4859.num_shapes      = int(forces.Load(force_id_loop * 144 + 132));
            _4859.curl_noise      = forces.Load(force_id_loop * 144 + 136);
            _4859.should_display  = forces.Load(force_id_loop * 144 + 140);
            f.rot                 = _4859.rot;
            f.pos                 = _4859.pos;
            f.scale               = _4859.scale;
            f.type                = _4859.type;
            f.params[0]           = _4859.params[0];
            f.params[1]           = _4859.params[1];
            f.params[2]           = _4859.params[2];
            f.params[3]           = _4859.params[3];
            f.params[4]           = _4859.params[4];
            f.params[5]           = _4859.params[5];
            f.params[6]           = _4859.params[6];
            f.params[7]           = _4859.params[7];
            f.params[8]           = _4859.params[8];
            f.params[9]           = _4859.params[9];
            f.params[10]          = _4859.params[10];
            f.params[11]          = _4859.params[11];
            f.chaos_params[0]     = _4859.chaos_params[0];
            f.chaos_params[1]     = _4859.chaos_params[1];
            f.chaos_params[2]     = _4859.chaos_params[2];
            f.chaos_params[3]     = _4859.chaos_params[3];
            f.chaos_params[4]     = _4859.chaos_params[4];
            f.chaos_params[5]     = _4859.chaos_params[5];
            f.chaos_params[6]     = _4859.chaos_params[6];
            f.weighting_params[0] = _4859.weighting_params[0];
            f.weighting_params[1] = _4859.weighting_params[1];
            f.weighting_params[2] = _4859.weighting_params[2];
            f.weighting_params[3] = _4859.weighting_params[3];
            f.start_shapes        = _4859.start_shapes;
            f.num_shapes          = _4859.num_shapes;
            f.curl_noise          = _4859.curl_noise != 0u;
            f.should_display      = _4859.should_display != 0u;
            bool show_mask        = true;
            anything_to_display   = anything_to_display || show_mask;
        }
        if (!(show_shapes != 0u)) {
            anything_to_display = false;
        }
        if (anything_to_display) {
            float3 param_2 = ray_position;
            float3 param_3 = ray_direction;
            float param_4  = acc;
            float param_5;
            int param_6;
            int param_7;
            int param_8;
            float3 _4956 = raymarch_sdf(param_2, param_3, param_4, param_5, param_6, param_7, param_8);
            max_distance = param_5;
            collider_id  = param_6;
            emitter_id   = param_7;
            force_id     = param_8;
            collision    = _4956;
            if (max_distance <= 100000000.0f) {
                if (emitter_id >= 0) {
                    float3 param_9  = ray_direction;
                    int param_10    = emitter_id;
                    float3 param_11 = collision;
                    color           = get_lighting_emitters(param_9, param_10, param_11);
                } else if (collider_id >= 0) {
                    float3 param_12 = ray_direction;
                    int param_13    = collider_id;
                    float3 param_14 = collision;
                    color           = get_lighting_colliders(param_12, param_13, param_14);
                } else if (force_id >= 0) {
                    color = float4(0.0f, 1.0f, 0.0f, 1.0f);
                }
            }
        }
        if (color.w <= 0.100000001f) {
            color.w = 1e+09f;
        } else {
            color.w = max_distance;
        }
    }
    if (mix_geometry != 0u) {
        float4 opaque_rendering = render_opaque.Load(int3(index, 0));
        if (opaque_rendering.w == 0.0f) {
            opaque_rendering.w = 1e+09f;
        }
        if (opaque_rendering.w < color.w) {
            color = opaque_rendering;
        }
    }
    raytrace_image[index] = color;
}
[numthreads(16, 16, 1)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
