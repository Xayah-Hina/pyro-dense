/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    float3 dir : packoffset(c0);
    float spread : packoffset(c0.w);
    int light_mode : packoffset(c1);
    int quality_multiplier : packoffset(c1.y);
    float inverse_upscale : packoffset(c1.z);
    float upscale : packoffset(c1.w);
    uint force_complete_lighting : packoffset(c2);
    float max_shadow_density : packoffset(c2.y);
    uint no_raymarch_mips : packoffset(c2.z);
    uint pure_shadow : packoffset(c2.w);
    uint occlusion_cache : packoffset(c3);
    float3 viewdir : packoffset(c4);
    float3 viewpos : packoffset(c5);
    float3 extinction_color : packoffset(c6);
    float3 light_color : packoffset(c7);
    float3 ambient_color : packoffset(c8);
    float ambient_shadowing : packoffset(c8.w);
    float3 ambient_occlusion_color : packoffset(c9);
    float3 light_position : packoffset(c10);
    uint initial_pass : packoffset(c10.w);
    float opening_angle : packoffset(c11);
    float opening_angle_pen : packoffset(c11.y);
    float light_cone_ramp : packoffset(c11.z);
    float light_bulb_size : packoffset(c11.w);
    float ambient_inherit_sky : packoffset(c12);
    float light_inherit_sun : packoffset(c12.y);
    float shadowing_intensity : packoffset(c12.z);
    float shapes_shadowing_intensity : packoffset(c12.w);
    float masking_low_freq : packoffset(c13);
    float masking_med_freq : packoffset(c13.y);
    float masking_hi_freq : packoffset(c13.z);
    float masking_normalization : packoffset(c13.w);
    float mopf_attenuation : packoffset(c14);
    float mopf_contribution : packoffset(c14.y);
    float mopf_phase_attenuation : packoffset(c14.z);
    int mopf_octaves : packoffset(c14.w);
    float mopf_phase_excentricity : packoffset(c15);
    float powder_intensity : packoffset(c15.y);
};
[[vk::binding(16, 0)]]
RWTexture3D<float4> shadow_image : register(u16, space0);
[[vk::binding(6, 0)]]
Texture3D<float4> shadow_sampler : register(t6, space0);
[[vk::binding(0, 0)]]
Texture3D<float4> voxel_sampler : register(t0, space0);
[[vk::binding(32, 0)]]
SamplerState _voxel_sampler_sampler : register(s0, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> mip0_sampler : register(t1, space0);
[[vk::binding(33, 0)]]
SamplerState _mip0_sampler_sampler : register(s1, space0);
[[vk::binding(2, 0)]]
Texture3D<float4> mip1_sampler : register(t2, space0);
[[vk::binding(34, 0)]]
SamplerState _mip1_sampler_sampler : register(s2, space0);
[[vk::binding(3, 0)]]
Texture3D<float4> mip2_sampler : register(t3, space0);
[[vk::binding(35, 0)]]
SamplerState _mip2_sampler_sampler : register(s3, space0);
[[vk::binding(4, 0)]]
Texture3D<float4> mip3_sampler : register(t4, space0);
[[vk::binding(36, 0)]]
SamplerState _mip3_sampler_sampler : register(s4, space0);
[[vk::binding(7, 0)]]
Texture2D<float4> sky_palette : register(t7, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
uint3 image_size(RWTexture3D<float4> tex, out uint param) {
    uint3 ret;
    tex.GetDimensions(ret.x, ret.y, ret.z);
    param = 0u;
    return ret;
}
float2 box_intersection(float3 ro, float3 rd, float3 rad) {
    float3 m       = 1.0f.xxx / rd;
    float3 n       = m * ro;
    float3 k       = abs(m) * rad;
    float3 t1      = (-n) - k;
    float3 t2      = (-n) + k;
    float3 _103    = abs(rd);
    bool3 zero_dir = bool3(_103.x < 9.99999996e-13f.xxx.x, _103.y < 9.99999996e-13f.xxx.y, _103.z < 9.99999996e-13f.xxx.z);
    t1             = float3(zero_dir.x ? (-999999.0f).xxx.x : t1.x, zero_dir.y ? (-999999.0f).xxx.y : t1.y, zero_dir.z ? (-999999.0f).xxx.z : t1.z);
    t2             = float3(zero_dir.x ? 999999.0f.xxx.x : t2.x, zero_dir.y ? 999999.0f.xxx.y : t2.y, zero_dir.z ? 999999.0f.xxx.z : t2.z);
    float t_near   = max(max(t1.x, t1.y), t1.z);
    float t_far    = min(min(t2.x, t2.y), t2.z);
    return float2(t_near, t_far);
}
float hash_in3_d_out1_d_symmetrical(inout float3 p) {
    p = frac((p * 0.318309903f) + float3(0.709999979f, 0.112999998f, 0.419f)) * 50.0f;
    return (-1.0f) + (2.0f * frac(((p.x * p.y) * p.z) * ((p.x + p.y) + p.z)));
}
float saturate(float x) { return clamp(x, 0.0f, 1.0f); }
float3 henyey_greenstein(float3 g, float costh) { return ((1.0f.xxx - (g * g)) / ((1.0f.xxx + (g * g)) - ((g * 2.0f) * pow(clamp(costh, 0.0f, 1.0f), 1.5f)))) * 0.785398185f; }
void comp_main() {
    int3 index = int3(dispatch_index) * quality_multiplier.xxx;
    uint _186_dummy_parameter;
    int3 size          = int3(image_size(shadow_image, _186_dummy_parameter));
    float3 float_index = float3(index);
    float3 pos         = float_index;
    float3 inv_size    = 1.0f.xxx / float3(size);
    float3 xdir        = dir;
    float multiplier   = 2.0f;
    float3 step_dir    = xdir * multiplier;
    float max_density  = max_shadow_density;
    float3 param       = pos - (float3(size) * 0.5f);
    float3 param_1     = xdir;
    float3 param_2     = (float3(size) + 1.0f.xxx) * 0.5f;
    float2 intersect   = box_intersection(param, param_1, param_2);
    float _234;
    if (intersect.x > 0.0f) {
        _234 = intersect.x;
    } else {
        _234 = intersect.y;
    }
    float _distance              = _234;
    float accelerator_multiplier = 1.04999995f;
    float distance_to_light      = 0.0f;
    float3 light_dir             = dir;
    if (light_mode != 0) {
        float3 delta      = light_position - (float_index * inverse_upscale);
        float dist_to_go  = length_native(delta);
        light_dir         = delta;
        distance_to_light = dist_to_go;
        light_dir /= (distance_to_light + 0.00100000005f).xxx;
        dist_to_go = max(1.0f, dist_to_go);
        _distance  = dist_to_go;
        delta /= dist_to_go.xxx;
        step_dir = delta * 2.0f;
        pos      = light_position;
        step_dir *= (-1.0f);
        accelerator_multiplier = 1.0f;
    }
    float3 normstep_dir    = normalize_native(step_dir);
    float step_length      = max(length_native(step_dir), 0.00999999978f);
    float stepped_distance = (step_length * 4.0f) * inverse_upscale;
    if (light_mode != 0) {
        stepped_distance *= 0.180000007f;
    }
    float range       = lerp(float(min(min(size.x, size.y), size.z)) * 0.349999994f, float(min(min(size.x, size.y), size.z)) * 0.075000003f, spread / 2.5f);
    float3 target_pos = pos;
    if (light_mode != 0) {
        target_pos = float_index;
    }
    float integrated_density = 0.0f;
    float4 shadow_color      = 0.0f.xxxx;
    if (!(initial_pass != 0u)) {
        shadow_color = shadow_sampler.Load(int4(int3(dispatch_index), 0));
    } else {
        float radius = 2.0f;
        float separate_density[3];
        for (int counter = 0; counter < 3; counter++) {
            float inv_max_radius = 1.0f / (radius * 1.3915f);
            float count          = 0.0f;
            float sum            = 0.0f;
            for (int zi = -1; zi <= 1; zi++) {
                for (int yi = -1; yi <= 1; yi++) {
                    for (int xi = -1; xi <= 1; xi++) {
                        float2 values = voxel_sampler.SampleLevel(_voxel_sampler_sampler, (((float_index + 0.5f.xxx) + (((viewdir * radius) * 0.5f) * 0.5f)) + (float3(float(xi), float(yi), float(zi)) * radius)) * inv_size, 0.0f).xz;
                        values.x += values.y;
                        float weight = 1.0f - (radius * inv_max_radius);
                        float act    = weight * weight;
                        sum += (clamp(values.x * 4.0f, 0.0f, 1.0f) * act);
                        count += act;
                    }
                }
            }
            radius *= 2.0f;
            separate_density[counter] = smoothstep(count * 0.200000003f, count * 1.0f, sum);
        }
        float ao_density = max(0.0f, (((separate_density[2] * masking_low_freq) + (separate_density[1] * masking_med_freq)) + (separate_density[0] * masking_hi_freq)) * masking_normalization);
        integrated_density += (separate_density[2] * 0.25f);
        shadow_color.w = ao_density;
        if (occlusion_cache != 0u) {
            shadow_image[int3(dispatch_index)] = 0.0f.xxxx;
        }
    }
    bool _536 = light_mode != 4;
    bool _542;
    if (_536) {
        _542 = light_mode != 3;
    } else {
        _542 = _536;
    }
    if (_542) {
        float4 current_sample = voxel_sampler.Load(int4(int3(target_pos), 0));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(1, 1, 1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(-1, 1, 1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(1, -1, 1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(-1, -1, 1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(1, 1, -1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(-1, 1, -1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(1, -1, -1) * quality_multiplier.xxx), 0)));
        current_sample        = max(current_sample, voxel_sampler.Load(int4(int3(target_pos) + (int3(-1, -1, -1) * quality_multiplier.xxx), 0)));
        float old_sample      = 0.0f;
        current_sample.x      = max(min(max_density, current_sample.x), mip0_sampler.SampleLevel(_mip0_sampler_sampler, (target_pos + 1.0f.xxx) * inv_size, 0.0f).x * 100.0f);
        float local_density   = min(max_density, current_sample.x) + min(1.0f, current_sample.z);
        local_density += min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, (target_pos + 2.5f.xxx) * inv_size, 0.0f).x);
        float density_px = min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, ((target_pos + float3(4.0f, 0.0f, 0.0f)) + 2.5f.xxx) * inv_size, 0.0f).w);
        float density_mx = min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, ((target_pos + float3(-4.0f, 0.0f, 0.0f)) + 2.5f.xxx) * inv_size, 0.0f).w);
        float density_py = min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, ((target_pos + float3(0.0f, 4.0f, 0.0f)) + 2.5f.xxx) * inv_size, 0.0f).w);
        float density_my = min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, ((target_pos + float3(0.0f, -4.0f, 0.0f)) + 2.5f.xxx) * inv_size, 0.0f).w);
        float density_pz = min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, ((target_pos + float3(0.0f, 0.0f, 4.0f)) + 2.5f.xxx) * inv_size, 0.0f).w);
        float density_mz = min(max_density, mip1_sampler.SampleLevel(_mip1_sampler_sampler, ((target_pos + float3(0.0f, 0.0f, -4.0f)) + 2.5f.xxx) * inv_size, 0.0f).w);
        local_density += (((((density_px + density_mx) + density_py) + density_my) + density_pz) + density_mz);
        if ((local_density > 0.0f) || (force_complete_lighting != 0u)) {
            float2 values_1;
            if (!(initial_pass != 0u)) {
                float radius_1 = 2.0f;
                float separate_density_1[3];
                for (int counter_1 = 0; counter_1 < 3; counter_1++) {
                    float inv_max_radius_1 = 1.0f / (radius_1 * 1.3915f);
                    float count_1          = 0.0f;
                    float sum_1            = 0.0f;
                    for (int zi_1 = -1; zi_1 <= 1; zi_1++) {
                        for (int yi_1 = -1; yi_1 <= 1; yi_1++) {
                            for (int xi_1 = -1; xi_1 <= 1; xi_1++) {
                                values_1 = voxel_sampler.SampleLevel(_voxel_sampler_sampler, (((float_index + 0.5f.xxx) + (((viewdir * radius_1) * 0.5f) * 0.5f)) + (float3(float(xi_1), float(yi_1), float(zi_1)) * radius_1)) * inv_size, 0.0f).xz;
                                values_1.x += values_1.y;
                                float weight_1 = 1.0f - (radius_1 * inv_max_radius_1);
                                float act_1    = weight_1 * weight_1;
                                sum_1 += (clamp(values_1.x * 4.0f, 0.0f, 1.0f) * act_1);
                                count_1 += act_1;
                            }
                        }
                    }
                    radius_1 *= 2.0f;
                    separate_density_1[counter_1] = smoothstep(count_1 * 0.200000003f, count_1 * 1.0f, sum_1);
                }
                integrated_density += (separate_density_1[2] * 0.25f);
            }
            float3 param_3              = float3(index);
            float _915                  = hash_in3_d_out1_d_symmetrical(param_3);
            float rnd_delta             = _915;
            float current_weight        = 0.5f + (rnd_delta * 0.5f);
            float blendweight           = 1.0f;
            float blendweight_speed     = 0.0500000007f / shadowing_intensity;
            float drop_shadow_intensity = 2.0f;
            if (light_mode != 0) {
                step_dir *= upscale;
                pos *= upscale;
                range *= upscale;
                multiplier *= upscale;
            }
            float integrated_multiplier = 1.0f;
            step_dir *= integrated_multiplier;
            step_length *= integrated_multiplier;
            pos -= step_dir;
            while (stepped_distance < (min(range, _distance) + step_length)) {
                values_1.x            = min(max_density, voxel_sampler.SampleLevel(_voxel_sampler_sampler, (pos + 0.5f.xxx) * inv_size, 0.0f).x);
                float shape_shadow    = mip0_sampler.SampleLevel(_mip0_sampler_sampler, (pos + 1.0f.xxx) * inv_size, 0.0f).y;
                float new_sample      = (max(values_1.x * shadowing_intensity, (drop_shadow_intensity * shape_shadow) * shapes_shadowing_intensity) * multiplier) * inverse_upscale;
                drop_shadow_intensity = max(1.0f, drop_shadow_intensity * 0.899999976f);
                integrated_density += (((integrated_multiplier * (old_sample + new_sample)) * min(blendweight, 1.0f)) / 2.0f);
                blendweight += blendweight_speed;
                old_sample = new_sample;
                pos += step_dir;
                stepped_distance += step_length;
                step_length *= accelerator_multiplier;
                step_dir *= accelerator_multiplier;
                multiplier *= accelerator_multiplier;
            }
            if (!(no_raymarch_mips != 0u)) {
                while (stepped_distance < (min(range * 2.0f, _distance) + step_length)) {
                    values_1              = mip0_sampler.SampleLevel(_mip0_sampler_sampler, (pos + 1.0f.xxx) * inv_size, 0.0f).xy;
                    values_1.x            = min(max_density, values_1.x);
                    drop_shadow_intensity = max(1.0f, drop_shadow_intensity * 0.899999976f);
                    float new_sample_1    = (max(values_1.x * shadowing_intensity, values_1.y * shapes_shadowing_intensity) * multiplier) * inverse_upscale;
                    integrated_density += (((integrated_multiplier * (old_sample + new_sample_1)) * min(blendweight, 1.0f)) / 2.0f);
                    blendweight += blendweight_speed;
                    old_sample = new_sample_1;
                    pos += step_dir;
                    stepped_distance += step_length;
                    step_length *= accelerator_multiplier;
                    step_dir *= accelerator_multiplier;
                    multiplier *= accelerator_multiplier;
                }
                while (stepped_distance < (min(range * 4.0f, _distance) + step_length)) {
                    values_1              = mip1_sampler.SampleLevel(_mip1_sampler_sampler, (pos + 2.0f.xxx) * inv_size, 0.0f).xy;
                    values_1.x            = min(max_density, values_1.x);
                    drop_shadow_intensity = max(1.0f, drop_shadow_intensity * 0.899999976f);
                    float new_sample_2    = (max(values_1.x * shadowing_intensity, values_1.y * shapes_shadowing_intensity) * multiplier) * inverse_upscale;
                    integrated_density += (((integrated_multiplier * (old_sample + new_sample_2)) * min(blendweight, 1.0f)) / 2.0f);
                    blendweight += blendweight_speed;
                    old_sample = new_sample_2;
                    pos += step_dir;
                    stepped_distance += step_length;
                    step_length *= accelerator_multiplier;
                    step_dir *= accelerator_multiplier;
                    multiplier *= accelerator_multiplier;
                }
                while (stepped_distance < (min(range * 8.0f, _distance) + step_length)) {
                    values_1              = mip2_sampler.SampleLevel(_mip2_sampler_sampler, (pos + 4.0f.xxx) * inv_size, 0.0f).xy;
                    values_1.x            = min(max_density, values_1.x);
                    drop_shadow_intensity = max(1.0f, drop_shadow_intensity * 0.899999976f);
                    float new_sample_3    = (max(values_1.x * shadowing_intensity, values_1.y * shapes_shadowing_intensity) * multiplier) * inverse_upscale;
                    integrated_density += (((integrated_multiplier * (old_sample + new_sample_3)) * min(blendweight, 1.0f)) / 2.0f);
                    blendweight += blendweight_speed;
                    old_sample = new_sample_3;
                    pos += step_dir;
                    stepped_distance += step_length;
                    step_length *= accelerator_multiplier;
                    step_dir *= accelerator_multiplier;
                    multiplier *= accelerator_multiplier;
                }
                while (stepped_distance < (min(1000.0f, _distance) + step_length)) {
                    values_1              = mip3_sampler.SampleLevel(_mip3_sampler_sampler, (pos + 8.0f.xxx) * inv_size, 0.0f).xy;
                    values_1.x            = min(max_density, values_1.x);
                    drop_shadow_intensity = max(1.0f, drop_shadow_intensity * 0.899999976f);
                    float new_sample_4    = (max(values_1.x * shadowing_intensity, values_1.y * shapes_shadowing_intensity) * multiplier) * inverse_upscale;
                    integrated_density += (((integrated_multiplier * (old_sample + new_sample_4)) * min(blendweight, 1.0f)) / 2.0f);
                    blendweight += blendweight_speed;
                    old_sample = new_sample_4;
                    pos += step_dir;
                    stepped_distance += step_length;
                    step_length *= accelerator_multiplier;
                    step_dir *= accelerator_multiplier;
                    multiplier *= accelerator_multiplier;
                }
            }
        } else {
            integrated_density = 10.0f;
        }
        float3 final_view_dir    = viewdir;
        final_view_dir           = -normalize_native(viewpos - (pos * inverse_upscale));
        float costh              = dot_native(final_view_dir, light_dir);
        float3 local_color       = 0.0f.xxx;
        float shadow             = pow(integrated_density * 0.100000001f, 0.5f);
        float3 final_light_color = max(0.0f.xxx, lerp(1.0f.xxx, sky_palette.Load(int3(int2(0, 0), 0)).xyz, light_inherit_sun.xxx)) * light_color;
        float3 luminance         = 0.0f.xxx;
        float g                  = mopf_phase_excentricity;
        float a                  = 1.0f;
        float b                  = 1.0f;
        float c                  = 1.0f;
        float param_4            = lerp(1.0f, 1.0f - exp((-integrated_density) * 2.0f), powder_intensity);
        float flt                = saturate(param_4);
        for (int n = 0; n < mopf_octaves; n++) {
            float3 param_5 = (g * c).xxx;
            float param_6  = costh;
            luminance += ((((final_light_color * b) * henyey_greenstein(param_5, param_6)) * exp(extinction_color * ((-integrated_density) * a))) * flt);
            a *= mopf_attenuation;
            b *= mopf_contribution;
            c *= (1.0f - mopf_phase_attenuation);
        }
        final_light_color = luminance;
        local_color       = luminance;
        if (light_mode != 0) {
            distance_to_light         = max(0.0f, distance_to_light - light_bulb_size);
            float light_source_radius = light_bulb_size;
            float sum_sq              = (distance_to_light * distance_to_light) + (light_source_radius * light_source_radius);
            float light_attenuation   = 2000.0f / (sum_sq + (distance_to_light * sqrt(sum_sq)));
            local_color *= light_attenuation;
        }
        if (light_mode == 2) {
            float angle     = dot_native(-normstep_dir, dir);
            float intensity = clamp((angle - opening_angle) / (opening_angle_pen - opening_angle), 0.0f, 1.0f);
            local_color *= pow(intensity, light_cone_ramp);
        }
        if (pure_shadow != 0u) {
            local_color = clamp(shadow.xxx, 0.0f.xxx, 1.0f.xxx);
        }
        if (occlusion_cache != 0u) {
            float previous_shadow_cache        = shadow_sampler.Load(int4(int3(dispatch_index), 0)).x;
            shadow_image[int3(dispatch_index)] = max(previous_shadow_cache.xxxx, shadow.xxxx);
            return;
        }
        float4 _1581   = shadow_color;
        float3 _1583   = _1581.xyz + local_color;
        shadow_color.x = _1583.x;
        shadow_color.y = _1583.y;
        shadow_color.z = _1583.z;
    } else if (light_mode == 3) {
        float density_px_1 = min(max_density * 1000.0f, voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((target_pos + float3(8.0f, 0.0f, 0.0f)) + 0.5f.xxx) * inv_size, 0.0f).x);
        float density_mx_1 = min(max_density * 1000.0f, voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((target_pos + float3(-8.0f, 0.0f, 0.0f)) + 0.5f.xxx) * inv_size, 0.0f).x);
        float density_py_1 = min(max_density * 1000.0f, voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((target_pos + float3(0.0f, 8.0f, 0.0f)) + 0.5f.xxx) * inv_size, 0.0f).x);
        float density_my_1 = min(max_density * 1000.0f, voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((target_pos + float3(0.0f, -8.0f, 0.0f)) + 0.5f.xxx) * inv_size, 0.0f).x);
        float density_pz_1 = min(max_density * 1000.0f, voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((target_pos + float3(0.0f, 0.0f, 8.0f)) + 0.5f.xxx) * inv_size, 0.0f).x);
        float density_mz_1 = min(max_density * 1000.0f, voxel_sampler.SampleLevel(_voxel_sampler_sampler, ((target_pos + float3(0.0f, 0.0f, -8.0f)) + 0.5f.xxx) * inv_size, 0.0f).x);
        float3 derivative_normal;
        derivative_normal.x = density_mx_1 - density_px_1;
        derivative_normal.y = density_my_1 - density_py_1;
        derivative_normal.z = density_mz_1 - density_pz_1;
        float len           = length_native(derivative_normal);
        derivative_normal /= (len + 0.00100000005f).xxx;
        float4 ambient_sky_color = max(0.0f.xxxx, lerp(1.0f.xxxx, sky_palette.Load(int3(int2(1, 0), 0)), ambient_inherit_sky.xxxx));
        float ambient_shadow     = 0.0f;
        ambient_shadow += (((((min(max_density, density_px_1) + min(max_density, density_mx_1)) + min(max_density, density_py_1)) + min(max_density, density_my_1)) + min(max_density, density_pz_1)) + min(max_density, density_mz_1));
        float beer_sc       = exp((-ambient_shadow) * ambient_shadowing);
        float sky_intensity = 2.0f * beer_sc;
        float lat           = acos_native(derivative_normal.z);
        float lon           = atan(derivative_normal.x / derivative_normal.y);
        float4 _1774        = shadow_color;
        float3 _1776        = fma((fma((ambient_occlusion_color - ambient_color) * lat, 0.318319261f.xxx, ambient_color) * beer_sc) * ambient_sky_color.xyz, 2.0f.xxx, _1774.xyz);
        shadow_color.x      = _1776.x;
        shadow_color.y      = _1776.y;
        shadow_color.z      = _1776.z;
    }
    shadow_image[int3(dispatch_index)] = shadow_color;
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
