/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#ifndef PYRO_FORCES_CUH
#define PYRO_FORCES_CUH
#include "grid.cuh"
#include "scene.cuh"
namespace pyro {
    struct SourceConfig {
        int advection_mode;
        bool colored_smoke_mode{};

        // ============================================================================
        // Body Forces and Wind
        // ============================================================================
        float buoyancy;
        float smoke_weight;
        float fuel_weight;
        float overall_gravity;
        int start_forces{};
        int num_forces{};
        float force_tightness;
        float force_dissipation_rate;
        float3 wind_direction;
        float wind_speed;
        float wind_chaos;
        float3 wind_randomization;

        // ============================================================================
        // Scalar Cooling and Dissipation
        // ============================================================================
        float temperature_cooling;
        float smoke_dissipation;
        float smoke_dissipation_rate;
        float fuel_dissipation;
        float fuel_dissipation_rate;
        float flames_dissipation;
        float flames_dissipation_rate;

        // ============================================================================
        // Combustion, Extinction, and Shredding
        // ============================================================================
        float combustion_ignition_temperature;
        float combustion_prog_combustion;
        float combustion_fuel_loss;
        float combustion_flames_gain;
        float combustion_temperature_gain;
        float combustion_gas_release;
        float fuel_oif;
        float flames_oxygen_weight;
        float extinction_smoke_temperature;
        float combustion_prog_extinction;
        float extinction_flames_loss;
        float extinction_smoke_gain;
        float shredding_intensity;
        float shredding_temp_threshold;
        float shredding_threshold_width;
        int mask_shape;
        float mask_intensity;
        float mask_distance;
        float3 pressure_offset{};
    };
    struct VorticityConfig {
        float vorticity;
        float large_vorticity;
        float vorticity_velocity;
        float vorticity_temperature;
        float vorticity_smoke;
        float vorticity_constant;
        float2 vorticity_temperature_thresholds;
        float2 vorticity_smoke_thresholds;
        float vorticity_ramp;
    };

    // ============================================================================
    // Force Defaults
    // ============================================================================
    inline constexpr SourceConfig default_source_config{
        .advection_mode                  = 3,
        .buoyancy                        = 0.400000006f,
        .smoke_weight                    = 0.f,
        .fuel_weight                     = 0.f,
        .overall_gravity                 = 0.0500000007f,
        .force_tightness                 = 0.f,
        .force_dissipation_rate          = 1.0f,
        .wind_direction                  = {},
        .wind_speed                      = 0.f,
        .wind_chaos                      = 0.f,
        .wind_randomization              = float3{0.200000003f, 1.0f, 0.0f},
        .temperature_cooling             = 0.993592918f,
        .smoke_dissipation               = 0.f,
        .smoke_dissipation_rate          = 0.997193694f,
        .fuel_dissipation                = 0.f,
        .fuel_dissipation_rate           = 1.0f,
        .flames_dissipation              = 0.f,
        .flames_dissipation_rate         = 1.0f,
        .combustion_ignition_temperature = 2600.0f,
        .combustion_prog_combustion      = 0.5f,
        .combustion_fuel_loss            = 0.439999998f,
        .combustion_flames_gain          = 1.0f,
        .combustion_temperature_gain     = 4800.0f,
        .combustion_gas_release          = 0.600000024f,
        .fuel_oif                        = 0.400000006f,
        .flames_oxygen_weight            = 0.f,
        .extinction_smoke_temperature    = 2160.00098f,
        .combustion_prog_extinction      = 0.5f,
        .extinction_flames_loss          = 1.0f,
        .extinction_smoke_gain           = 1.0f,
        .shredding_intensity             = 0.f,
        .shredding_temp_threshold        = 1400.0f,
        .shredding_threshold_width       = 200.0f,
        .mask_shape                      = 0,
        .mask_intensity                  = 0.f,
        .mask_distance                   = 0.25f,
    };

    inline constexpr VorticityConfig default_vorticity_config{
        .vorticity                        = 0.199999988f,
        .large_vorticity                  = 0.f,
        .vorticity_velocity               = 1.0f,
        .vorticity_temperature            = 0.f,
        .vorticity_smoke                  = 0.f,
        .vorticity_constant               = 0.199999988f,
        .vorticity_temperature_thresholds = float2{0.0f, 10000.0f},
        .vorticity_smoke_thresholds       = float2{0.0f, 3.0f},
        .vorticity_ramp                   = 999.999939f,
    };

    struct Forces {
        static void apply_sources(Grid& grid, const Scene& scene, const SourceConfig& config, float timestep, float time, bool fast_upscaler, ::cuda::stream_ref stream);
        static void apply_vorticity(Grid& grid, const VorticityConfig& config, float timestep, ::cuda::stream_ref stream);
    };
}
#endif
