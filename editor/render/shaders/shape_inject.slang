/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-09
 */

import math;
import geometry;
[[vk::binding(30, 0)]]
cbuffer NativeParameters : register(b30, space0) {
    int level : packoffset(c0);
    float shapes_shadowing_intensity : packoffset(c0.y);
    float shadowing_intensity : packoffset(c0.z);
    float shapes_emissive_intensity : packoffset(c0.w);
    float particles_contribution : packoffset(c1);
};
[[vk::binding(0, 0)]]
Texture3D<float4> x_sampler : register(t0, space0);
[[vk::binding(1, 0)]]
Texture3D<uint> particle_light : register(t1, space0);
[[vk::binding(16, 0)]]
RWTexture3D<float4> x_image : register(u16, space0);
static uint3 dispatch_index;
struct ComputeInput {
    uint3 dispatch_index : SV_DispatchThreadID;
};
void comp_main() {
    int3 index      = int3(dispatch_index);
    float4 value    = x_sampler.Load(int4(index, 0));
    float3 extra    = 0.0f.xxx;
    float occlusion = 0.0f;
    Collider e;
    float param_2;
    float data2;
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
        float cm                     = 0.0f;
        float lowest_cm              = 10000.0f;
        float highest_mask           = -10000.0f;
        float weight                 = 0.0f;
        for (int x_offset = 0; x_offset < 2; x_offset++) {
            for (int y_offset = 0; y_offset < 2; y_offset++) {
                for (int z_offset = 0; z_offset < 2; z_offset++) {
                    float3 param = float3((index * (2 << level).xxx) + int3(x_offset, y_offset, z_offset)) + 0.5f.xxx;
                    int param_1  = collider_id;
                    float _3110  = get_collider_mask(param, param_1, param_2);
                    local_mask   = param_2;
                    cm           = _3110 + 1.0f;
                    highest_mask = max(highest_mask, local_mask);
                    lowest_cm    = min(lowest_cm, cm);
                    weight += ((cm < 1.5f) ? 0.125f : 0.0f);
                }
            }
        }
        float data = ((e.flags & 4u) != 0u) ? lowest_cm : 1e+09f;
        data2      = ((e.flags & 2u) != 0u) ? lowest_cm : 1e+09f;
        if ((data < 1.5f) && (highest_mask > 0.100000001f)) {
            extra += ((e.collider_emissive * shapes_emissive_intensity) * weight);
        }
        bool _3167 = (data2 < 1.5f) && (highest_mask > 0.100000001f);
        bool _3174;
        if (_3167) {
            _3174 = length_native(e.collider_emissive) < 0.100000001f;
        } else {
            _3174 = _3167;
        }
        if (_3174) {
            occlusion = smoothstep(2.0f, 1.5f, data2) * weight;
        }
    }
    Emitter em;
    float param_5;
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
        float cm_1                  = 0.0f;
        float lowest_cm_1           = 10000.0f;
        float weight_1              = 0.0f;
        for (int x_offset_1 = 0; x_offset_1 < 2; x_offset_1++) {
            for (int y_offset_1 = 0; y_offset_1 < 2; y_offset_1++) {
                for (int z_offset_1 = 0; z_offset_1 < 2; z_offset_1++) {
                    float3 param_3          = float3((index * (2 << level).xxx) + int3(x_offset_1, y_offset_1, z_offset_1)) + 0.5f.xxx;
                    int param_4             = emitter_id;
                    float _3304             = get_emitter_mask_noramp(param_3, param_4, param_5);
                    float extra_mask_weight = param_5;
                    cm_1                    = _3304;
                    lowest_cm_1             = min(lowest_cm_1, cm_1);
                    weight_1 += ((cm_1 < 1.5f) ? 0.125f : 0.0f);
                }
            }
        }
        extra += (em.emitter_emissive * weight_1);
        data2 = ((em.flags & 2u) != 0u) ? lowest_cm_1 : 1e+09f;
        if (data2 < 1.5f) {
            occlusion = smoothstep(2.0f, 1.5f, data2) * weight_1;
        }
    }
    if (particles_contribution > 0.0f) {
        for (int x = 0; x < 2; ++x)
            for (int y = 0; y < 2; ++y)
                for (int z = 0; z < 2; ++z) {
                    uint packed = particle_light.Load(int4(index * 2 + int3(x, y, z), 0));
                    float4 color = float4(packed & 255u, (packed >> 8) & 255u, (packed >> 16) & 255u, packed >> 24) * (1.0f / 255.0f);
                    extra += (color.rgb * color.a * 64.0f) * particles_contribution;
                }
    }
    float density   = max((value.x * shadowing_intensity) * 1.0f, occlusion * shapes_shadowing_intensity);
    float3 emissive = value.yzw + extra;
    x_image[index]  = float4(density, emissive);
}
[numthreads(8, 8, 8)]
void main(ComputeInput stage_input) {
    dispatch_index = stage_input.dispatch_index;
    comp_main();
}
