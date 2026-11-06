/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-07
 */

#ifndef PYRO_FORCES_CUH
#define PYRO_FORCES_CUH
#include "grid.cuh"
#include "scene.cuh"
namespace pyro {
    struct SourceConfig {
        int advection_mode = 3;
        bool colored_smoke_mode{};

        // ============================================================================
        // Body Forces and Wind
        // ============================================================================
        float buoyancy = 0.400000006f;
        float smoke_weight{};
        float fuel_weight{};
        float overall_gravity = 0.0500000007f;
        int start_forces{};
        int num_forces{};
        float force_tightness{};
        float force_dissipation_rate = 1.0f;
        float3 wind_direction{};
        float wind_speed{};
        float wind_chaos{};
        float3 wind_randomization = make_float3(0.200000003f, 1.0f, 0.0f);

        // ============================================================================
        // Scalar Cooling and Dissipation
        // ============================================================================
        float temperature_cooling = 0.993592918f;
        float smoke_dissipation{};
        float smoke_dissipation_rate = 0.997193694f;
        float fuel_dissipation{};
        float fuel_dissipation_rate = 1.0f;
        float flames_dissipation{};
        float flames_dissipation_rate         = 1.0f;

        // ============================================================================
        // Combustion, Extinction, and Shredding
        // ============================================================================
        float combustion_ignition_temperature = 2600.0f;
        float combustion_prog_combustion      = 0.5f;
        float combustion_fuel_loss            = 0.439999998f;
        float combustion_flames_gain          = 1.0f;
        float combustion_temperature_gain     = 4800.0f;
        float combustion_gas_release          = 0.600000024f;
        float fuel_oif                        = 0.400000006f;
        float flames_oxygen_weight{};
        float extinction_smoke_temperature = 2160.00098f;
        float combustion_prog_extinction   = 0.5f;
        float extinction_flames_loss       = 1.0f;
        float extinction_smoke_gain        = 1.0f;
        float shredding_intensity{};
        float shredding_temp_threshold  = 1400.0f;
        float shredding_threshold_width = 200.0f;
        int mask_shape{};
        float mask_intensity{};
        float mask_distance = 0.25f;
        float3 pressure_offset{};
    };
    struct VorticityConfig {
        float vorticity = 0.199999988f;
        float large_vorticity{};
        float vorticity_velocity = 1.0f;
        float vorticity_temperature{};
        float vorticity_smoke{};
        float vorticity_constant                = 0.199999988f;
        float2 vorticity_temperature_thresholds = make_float2(0.0f, 10000.0f);
        float2 vorticity_smoke_thresholds       = make_float2(0.0f, 3.0f);
        float vorticity_ramp                    = 999.999939f;
    };
    struct Forces {
        static void apply_sources(Grid& grid, const Scene& scene, const SourceConfig& config, float timestep, float time, bool fast_upscaler, ::cuda::stream_ref stream);
        static void apply_vorticity(Grid& grid, const VorticityConfig& config, float timestep, ::cuda::stream_ref stream);
    };
}
#endif
