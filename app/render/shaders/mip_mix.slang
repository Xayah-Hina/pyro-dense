/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

import math;
import volume_color;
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
}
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
float3 get_emissive(float4 data) {
    if (simulation_mode == 1) return 0.0f.xxx;
    float smoke       = data.x;
    float temperature = data.y;
    float flames      = data.w;
    FireColor fire_settings = {flames_coloring_source, (gradient_flags & 2u) != 0u, (gradient_flags & 8u) != 0u, float2(flames_remap_offset, flames_remap_scale), flames_remap_ramp, flames_remap_clamp != 0u, flames_ramp_color, float3(flames_r_ramp, flames_g_ramp, flames_b_ramp), blackbody_scale, float2(translucency_min, translucency_scale), float2(flames_masking_by_density, flames_masking_by_flames)};
    float3 fire_color = fire_settings.evaluate(gradients_sampler, _gradients_sampler_sampler, temperature, temperature, false, smoke, flames, 1.0f).xyz;
    return (fire_color * clamp(1.0f - smoke, 0.0f, 1.0f)) * flames_contribution_scattering;
}
float math_linear(float edge0, float edge1, inout float x) {
    x = clamp((x - edge0) / (edge1 - edge0), 0.0f, 1.0f);
    return x;
}
[numthreads(8, 8, 8)] void main(uint3 dispatch_index : SV_DispatchThreadID) {
    int3 index                 = int3(dispatch_index);
    int3 sindex                = int3(2, 2, 2) * index;
    float4 val                 = 0.0f.xxxx;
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
        Surface e;
        float param_3;
        for (int collider_id = 0; collider_id < collider_count; collider_id++) {
            e                = collider[collider_id];
            float local_mask = 1.0f;
            float3 param_1   = float3(sindex);
            int param_2      = collider_id;
            float _4212      = get_collider_mask(param_1, param_2, param_3);
            local_mask       = param_3;
            float data       = _4212 + 1.0f;
            if (((e.flags & 2u) != 0u) && (local_mask > 0.100000001f)) {
                min_data = min(data, min_data);
            }
        }
        Surface e_1;
        float param_6;
        for (int emitter_id = 0; emitter_id < emitter_count; emitter_id++) {
            e_1                = emitter[emitter_id];
            float local_mask_1 = 1.0f;
            float3 param_4     = float3(sindex);
            int param_5        = emitter_id;
            float _4312        = get_emitter_mask_noramp(param_4, param_5, param_6);
            local_mask_1       = param_6;
            float data_1       = _4312 + 1.0f;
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
