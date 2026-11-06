/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-07
 */

import math;
import geometry;
[[vk::binding(18, 0)]]
RWTexture3D<float4> ext_image;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    int simulation_mode : packoffset(c0);
    int lighting_quality_multiplier : packoffset(c0.y);
    float flames_remap_offset : packoffset(c0.z);
    float flames_remap_scale : packoffset(c0.w);
    float flames_remap_ramp : packoffset(c1);
    uint flames_remap_clamp : packoffset(c1.y);
    float4 flames_ramp_color : packoffset(c2);
    int flames_coloring_source : packoffset(c3);
    float flames_masking_by_flames : packoffset(c3.y);
    float flames_masking_by_density : packoffset(c3.z);
    float flames_r_ramp : packoffset(c3.w);
    float flames_g_ramp : packoffset(c4);
    float flames_b_ramp : packoffset(c4.y);
    float blackbody_scale : packoffset(c4.z);
    float translucency_min : packoffset(c4.w);
    float translucency_scale : packoffset(c5);
    float flames_contribution_scattering : packoffset(c5.y);
    float direct_contribution_scattering : packoffset(c5.z);
    uint gradient_flags : packoffset(c5.w);
    int convert_mode : packoffset(c6);
};
[[vk::binding(2, 0)]]
Texture1DArray<float4> gradients_sampler : register(t2, space0);
[[vk::binding(34, 0)]]
SamplerState _gradients_sampler_sampler : register(s2, space0);
[[vk::binding(0, 0)]]
Texture3D<float4> x_sampler : register(t0, space0);
[[vk::binding(1, 0)]]
Texture3D<float4> x_shadows : register(t1, space0);
[[vk::binding(16, 0)]]
RWTexture3D<float4> x_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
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
float3 get_emissive(float4 data) {
    if (simulation_mode == 1) {
        return 0.0f.xxx;
    }
    float smoke       = data.x;
    float temperature = data.y;
    float fuel        = data.z;
    float flames      = data.w;
    float param       = temperature;
    float param_1     = temperature;
    bool param_2      = false;
    float param_3     = smoke;
    float param_4     = flames;
    float param_5     = 1.0f;
    float3 fire_color = get_fire_color(param, param_1, param_2, param_3, param_4, param_5).xyz;
    return (fire_color * clamp(1.0f - smoke, 0.0f, 1.0f)) * flames_contribution_scattering;
}
float math_linear(float edge0, float edge1, inout float x) {
    x = clamp((x - edge0) / (edge1 - edge0), 0.0f, 1.0f);
    return x;
}
void comp_main() {
    int3 index                 = int3(dispatch_index);
    int3 sindex                = int3(2, 2, 2) * index;
    float4 val                 = 0.0f.xxxx;
    float max_smoke_and_flames = 0.0f;
    float4 sample_now          = x_sampler.Load(int4(sindex, 0), int3(-2, -2, -2));
    val += float4((sample_now.x + sample_now.z) + sample_now.w, sample_now.yzw);
    float4 sample_now_1 = x_sampler.Load(int4(sindex, 0), int3(0, -2, -2));
    val += float4((sample_now_1.x + sample_now_1.z) + sample_now_1.w, sample_now_1.yzw);
    float4 sample_now_2 = x_sampler.Load(int4(sindex, 0), int3(2, -2, -2));
    val += float4((sample_now_2.x + sample_now_2.z) + sample_now_2.w, sample_now_2.yzw);
    float4 sample_now_3 = x_sampler.Load(int4(sindex, 0), int3(-2, 0, -2));
    val += float4((sample_now_3.x + sample_now_3.z) + sample_now_3.w, sample_now_3.yzw);
    float4 sample_now_4 = x_sampler.Load(int4(sindex, 0), int3(0, 0, -2));
    val += float4((sample_now_4.x + sample_now_4.z) + sample_now_4.w, sample_now_4.yzw);
    float4 sample_now_5 = x_sampler.Load(int4(sindex, 0), int3(2, 0, -2));
    val += float4((sample_now_5.x + sample_now_5.z) + sample_now_5.w, sample_now_5.yzw);
    float4 sample_now_6 = x_sampler.Load(int4(sindex, 0), int3(-2, 2, -2));
    val += float4((sample_now_6.x + sample_now_6.z) + sample_now_6.w, sample_now_6.yzw);
    float4 sample_now_7 = x_sampler.Load(int4(sindex, 0), int3(0, 2, -2));
    val += float4((sample_now_7.x + sample_now_7.z) + sample_now_7.w, sample_now_7.yzw);
    float4 sample_now_8 = x_sampler.Load(int4(sindex, 0), int3(2, 2, -2));
    val += float4((sample_now_8.x + sample_now_8.z) + sample_now_8.w, sample_now_8.yzw);
    float4 sample_now_9 = x_sampler.Load(int4(sindex, 0), int3(-2, -2, 0));
    val += float4((sample_now_9.x + sample_now_9.z) + sample_now_9.w, sample_now_9.yzw);
    float4 sample_now_10 = x_sampler.Load(int4(sindex, 0), int3(0, -2, 0));
    val += float4((sample_now_10.x + sample_now_10.z) + sample_now_10.w, sample_now_10.yzw);
    float4 sample_now_11 = x_sampler.Load(int4(sindex, 0), int3(2, -2, 0));
    val += float4((sample_now_11.x + sample_now_11.z) + sample_now_11.w, sample_now_11.yzw);
    float4 sample_now_12 = x_sampler.Load(int4(sindex, 0), int3(-2, 0, 0));
    val += float4((sample_now_12.x + sample_now_12.z) + sample_now_12.w, sample_now_12.yzw);
    float4 sample_now_13 = x_sampler.Load(int4(sindex, 0), int3(0, 0, 0));
    val += float4((sample_now_13.x + sample_now_13.z) + sample_now_13.w, sample_now_13.yzw);
    float4 sample_now_14 = x_sampler.Load(int4(sindex, 0), int3(2, 0, 0));
    val += float4((sample_now_14.x + sample_now_14.z) + sample_now_14.w, sample_now_14.yzw);
    float4 sample_now_15 = x_sampler.Load(int4(sindex, 0), int3(-2, 2, 0));
    val += float4((sample_now_15.x + sample_now_15.z) + sample_now_15.w, sample_now_15.yzw);
    float4 sample_now_16 = x_sampler.Load(int4(sindex, 0), int3(0, 2, 0));
    val += float4((sample_now_16.x + sample_now_16.z) + sample_now_16.w, sample_now_16.yzw);
    float4 sample_now_17 = x_sampler.Load(int4(sindex, 0), int3(2, 2, 0));
    val += float4((sample_now_17.x + sample_now_17.z) + sample_now_17.w, sample_now_17.yzw);
    float4 sample_now_18 = x_sampler.Load(int4(sindex, 0), int3(-2, -2, 2));
    val += float4((sample_now_18.x + sample_now_18.z) + sample_now_18.w, sample_now_18.yzw);
    float4 sample_now_19 = x_sampler.Load(int4(sindex, 0), int3(0, -2, 2));
    val += float4((sample_now_19.x + sample_now_19.z) + sample_now_19.w, sample_now_19.yzw);
    float4 sample_now_20 = x_sampler.Load(int4(sindex, 0), int3(2, -2, 2));
    val += float4((sample_now_20.x + sample_now_20.z) + sample_now_20.w, sample_now_20.yzw);
    float4 sample_now_21 = x_sampler.Load(int4(sindex, 0), int3(-2, 0, 2));
    val += float4((sample_now_21.x + sample_now_21.z) + sample_now_21.w, sample_now_21.yzw);
    float4 sample_now_22 = x_sampler.Load(int4(sindex, 0), int3(0, 0, 2));
    val += float4((sample_now_22.x + sample_now_22.z) + sample_now_22.w, sample_now_22.yzw);
    float4 sample_now_23 = x_sampler.Load(int4(sindex, 0), int3(2, 0, 2));
    val += float4((sample_now_23.x + sample_now_23.z) + sample_now_23.w, sample_now_23.yzw);
    float4 sample_now_24 = x_sampler.Load(int4(sindex, 0), int3(-2, 2, 2));
    val += float4((sample_now_24.x + sample_now_24.z) + sample_now_24.w, sample_now_24.yzw);
    float4 sample_now_25 = x_sampler.Load(int4(sindex, 0), int3(0, 2, 2));
    val += float4((sample_now_25.x + sample_now_25.z) + sample_now_25.w, sample_now_25.yzw);
    float4 sample_now_26 = x_sampler.Load(int4(sindex, 0), int3(2, 2, 2));
    val += float4((sample_now_26.x + sample_now_26.z) + sample_now_26.w, sample_now_26.yzw);
    val *= 0.0370370373f;
    if (convert_mode > 1) {
        float4 param = val;
        float3 _3928 = get_emissive(param) * 10.0f;
        val.y        = _3928.x;
        val.z        = _3928.y;
        val.w        = _3928.z;
        float4 _3952 = val;
        float3 _3954 = _3952.yzw + ((max(0.0f.xxx, x_shadows.Load(int4(sindex / lighting_quality_multiplier.xxx, 0)).xyz) * 0.100000001f) * direct_contribution_scattering);
        val.y        = _3954.x;
        val.z        = _3954.y;
        val.w        = _3954.z;
        float ambient;
        if (convert_mode == 2) {
            ambient = max(0.0f, x_sampler.Load(int4(sindex + int3(0, 0, 2), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(0, 0, 4), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(0, 0, 12), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(0, 0, 32), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(12, 12, 24), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(12, -12, 24), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(-12, 12, 24), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(-12, -12, 24), 0)).x);
        } else {
            ambient = max(0.0f, x_sampler.Load(int4(sindex + int3(0, 0, 10), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(0, 0, -10), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(0, 10, 0), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(0, -10, 0), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(10, 0, 0), 0)).x);
            ambient += max(0.0f, x_sampler.Load(int4(sindex + int3(-10, 0, 0), 0)).x);
        }
        val.x            = max(0.0f, ((((((x_sampler.Load(int4(sindex, 0), int3(0, 0, 0)).x + x_sampler.Load(int4(sindex, 0), int3(1, 0, 0)).x) + x_sampler.Load(int4(sindex, 0), int3(-1, 0, 0)).x) + x_sampler.Load(int4(sindex, 0), int3(0, 1, 0)).x) + x_sampler.Load(int4(sindex, 0), int3(0, -1, 0)).x) + x_sampler.Load(int4(sindex, 0), int3(0, 0, 1)).x) + x_sampler.Load(int4(sindex, 0), int3(0, 0, -1)).x) / 7.0f);
        ext_image[index] = (ambient * 0.5f).xxxx;
    } else {
        val.y          = 0.0f;
        val.z          = 0.0f;
        val.w          = 0.0f;
        float min_data = 1e+09f;
        Collider e;
        float param_3;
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
            float3 param_1               = float3(sindex);
            int param_2                  = collider_id;
            float _4212                  = get_collider_mask(param_1, param_2, param_3);
            local_mask                   = param_3;
            float data                   = _4212 + 1.0f;
            if (((e.flags & 2u) != 0u) && (local_mask > 0.100000001f)) {
                min_data = min(data, min_data);
            }
        }
        Emitter e_1;
        float param_6;
        for (int emitter_id = 0; emitter_id < emitter_count; emitter_id++) {
            e_1.emit_pulse_cycle         = emitter[emitter_id].emit_pulse_cycle;
            e_1.temperature_strength     = emitter[emitter_id].temperature_strength;
            e_1.fuel_strength            = emitter[emitter_id].fuel_strength;
            e_1.smoke_strength           = emitter[emitter_id].smoke_strength;
            e_1.fuel_max                 = emitter[emitter_id].fuel_max;
            e_1.smoke_max                = emitter[emitter_id].smoke_max;
            e_1.temperature_max          = emitter[emitter_id].temperature_max;
            e_1.fuel_rate                = emitter[emitter_id].fuel_rate;
            e_1.smoke_rate               = emitter[emitter_id].smoke_rate;
            e_1.temperature_rate         = emitter[emitter_id].temperature_rate;
            e_1.smoke_primary_color      = emitter[emitter_id].smoke_primary_color;
            e_1.fuel_tightness           = emitter[emitter_id].fuel_tightness;
            e_1.emit_active              = emitter[emitter_id].emit_active;
            e_1.smoke_tightness          = emitter[emitter_id].smoke_tightness;
            e_1.emit_pulse_active        = emitter[emitter_id].emit_pulse_active;
            e_1.temperature_tightness    = emitter[emitter_id].temperature_tightness;
            e_1.divergence_rate          = emitter[emitter_id].divergence_rate;
            e_1.velocity_transfer        = emitter[emitter_id].velocity_transfer;
            e_1.start_shapes             = emitter[emitter_id].start_shapes;
            e_1.num_shapes               = emitter[emitter_id].num_shapes;
            e_1.start_forces             = emitter[emitter_id].start_forces;
            e_1.num_forces               = emitter[emitter_id].num_forces;
            e_1.divergence_rnd_scale     = emitter[emitter_id].divergence_rnd_scale;
            e_1.divergence_rnd_intensity = emitter[emitter_id].divergence_rnd_intensity;
            e_1.divergence_rnd_seed      = emitter[emitter_id].divergence_rnd_seed;
            e_1.divergence_rnd_speed     = emitter[emitter_id].divergence_rnd_speed;
            e_1.emitter_albedo           = emitter[emitter_id].emitter_albedo;
            e_1.emitter_emissive         = emitter[emitter_id].emitter_emissive;
            e_1.flags                    = emitter[emitter_id].flags;
            e_1.emission_smoothness      = emitter[emitter_id].emission_smoothness;
            float local_mask_1           = 1.0f;
            float3 param_4               = float3(sindex);
            int param_5                  = emitter_id;
            float _4312                  = get_emitter_mask_noramp(param_4, param_5, param_6);
            local_mask_1                 = param_6;
            float data_1                 = _4312 + 1.0f;
            if (((e_1.flags & 2u) != 0u) && (local_mask_1 > 0.100000001f)) {
                min_data = min(data_1, min_data);
            }
        }
        val.y         = val.x;
        float param_7 = 1.25f;
        float param_8 = -0.5f;
        float param_9 = min_data;
        float _4336   = math_linear(param_7, param_8, param_9);
        val.y         = _4336;
        val.w         = val.x + val.y;
        {
        }
    }
    x_image[index] = val;
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
