/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#ifndef PYRO_OUTPUT_CUH
#define PYRO_OUTPUT_CUH
#include "grid.cuh"
#include "scene.cuh"
namespace pyro {
    struct OutputConfig {
        bool colored_smoke_mode{};

        // ============================================================================
        // Shape and Border Masks
        // ============================================================================
        int start_shapes{};
        int num_shapes{};
        bool show_masking_shapes{};
        float border_mask_ramp;
        float x_minus_border;
        float x_minus_width;
        float x_plus_border;
        float x_plus_width;
        float y_minus_border;
        float y_minus_width;
        float y_plus_border;
        float y_plus_width;
        float z_minus_border;
        float z_minus_width;
        float z_plus_border;
        float z_plus_width;

        // ============================================================================
        // Volume Filters
        // ============================================================================
        int volume_post_process;
        float motionblur_intensity;
        float4 weight_box;
        float4 weight_gaussian{};
        float4 weight_max{};
        float4 weight_sharpen{};
        float4 weight_dilate{};
        float dilate_softness;

        // ============================================================================
        // Density and Temperature Settings
        // ============================================================================
        float smoke_density_scale;
        float smoke_density_min;
        float smoke_density_clamp;
        float fuel_density_scale;
        float fuel_density_min;
        float flames_density_scale;
        float flames_density_min;
        float max_temperature;

        // ============================================================================
        // Channel Modulation
        // ============================================================================
        int modulation_count{};
        int4 modulation_source_combustion{};
        float4 modulation_source_min{};
        float4 modulation_source_max{};
        int4 modulation_source_ramp{};
        int4 modulation_mask_source{};
        float4 modulation_mask_min{};
        float4 modulation_mask_max{};
        int4 modulation_mask_ramp{};
        int4 modulation_target_combustion{};
        float4 modulation_target_mask_min{};
        float4 modulation_target_mask_max{};
        float4 modulation_min_intensity{};
        float4 modulation_max_intensity{};

        // ============================================================================
        // Modulation Noise
        // ============================================================================
        int4 modulation_per_octave_ramp{};
        float4 modulation_noise_position[4]{};
        float4 modulation_noise_size{};
        float4 modulation_noise_adv{};
        float4 modulation_noise_speed{};
        int4 modulation_noise_octaves{};
        int4 modulation_noise_seed{};
        float4 modulation_noise_lacunarity{};
        float4 modulation_noise_gain{};
        float4 modulation_constant_amplitude{};
    };
    inline constexpr OutputConfig default_output_config{
        .border_mask_ramp     = 1.0f,
        .x_minus_border       = 0.f,
        .x_minus_width        = 0.f,
        .x_plus_border        = 0.f,
        .x_plus_width         = 0.f,
        .y_minus_border       = 0.f,
        .y_minus_width        = 0.f,
        .y_plus_border        = 0.f,
        .y_plus_width         = 0.f,
        .z_minus_border       = 0.f,
        .z_minus_width        = 0.f,
        .z_plus_border        = 0.f,
        .z_plus_width         = 0.f,
        .volume_post_process  = 0,
        .motionblur_intensity = 1.0f,
        .weight_box           = float4{1.0f, 0.0f, 0.0f, 0.0f},
        .dilate_softness      = 5.0f,
        .smoke_density_scale  = 1.0f,
        .smoke_density_min    = 0.f,
        .smoke_density_clamp  = 1.0f,
        .fuel_density_scale   = 0.f,
        .fuel_density_min     = 0.049999997f,
        .flames_density_scale = 1.0f,
        .flames_density_min   = 0.f,
        .max_temperature      = 4400.0f,
    };
    struct ScalarOutput {
        static void finalize(Grid& grid, const Scene& scene, const OutputConfig& config, Field<Format::half4> velocity, float frames_per_second, float time, bool fast_upscaler, ::cuda::stream_ref stream);
    };
}
#endif
