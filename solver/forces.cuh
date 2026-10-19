#ifndef PYRO_FORCES_CUH
#define PYRO_FORCES_CUH
#include "grid.cuh"
#include "scene.cuh"
namespace pyro {
    struct SourceConfig {
        int3 num_voxels = make_int3(192, 384, 256);
        float dt        = 0.0166666675f;
        float buoyancy  = 0.400000006f;
        float smoke_weight{};
        float force_tightness{};
        float fuel_weight{};
        int mask_shape{};
        float mask_intensity{};
        float extinction_smoke_temperature    = 2160.00098f;
        float extinction_flames_loss          = 1.0f;
        float extinction_smoke_gain           = 1.0f;
        float combustion_flames_gain          = 1.0f;
        float combustion_temperature_gain     = 4800.0f;
        float combustion_fuel_loss            = 0.439999998f;
        float combustion_ignition_temperature = 2600.0f;
        float smoke_dissipation{};
        float flames_dissipation{};
        float combustion_gas_release = 0.600000024f;
        float temperature_cooling    = 0.993592918f;
        float fuel_oif               = 0.400000006f;
        float mask_distance          = 0.25f;
        float overall_gravity        = 0.0500000007f;
        float force_dissipation_rate = 1.0f;
        float fuel_dissipation{};
        float fuel_dissipation_rate     = 1.0f;
        float smoke_dissipation_rate    = 0.997193694f;
        float flames_dissipation_rate   = 1.0f;
        float shredding_threshold_width = 200.0f;
        float3 wind_direction{};
        float wind_speed{};
        float wind_chaos{};
        float shredding_intensity{};
        float shredding_temp_threshold   = 1400.0f;
        float3 wind_randomization        = make_float3(0.200000003f, 1.0f, 0.0f);
        float combustion_prog_combustion = 0.5f;
        float combustion_prog_extinction = 0.5f;
        int start_forces{};
        int num_forces{};
        float flames_oxygen_weight{};
        int advection_mode     = 3;
        float3 pressure_offset = make_float3(96.0f, 192.0f, 0.0f);
    };
    struct VorticityConfig {
        float vorticity          = 0.199999988f;
        float vorticity_velocity = 1.0f;
        float vorticity_temperature{};
        float vorticity_smoke{};
        float vorticity_constant                = 0.199999988f;
        float2 vorticity_temperature_thresholds = make_float2(0.0f, 10000.0f);
        float2 vorticity_smoke_thresholds       = make_float2(0.0f, 3.0f);
        float large_vorticity{};
        float vorticity_ramp = 999.999939f;
        float dt             = 0.0166666675f;
        int3 size            = make_int3(192, 384, 256);
    };

    void apply_sources(Grid& grid, const Scene& scene, const SourceConfig& config, float time, ::cuda::stream_ref stream);
    void apply_vorticity(Grid& grid, const VorticityConfig& config, ::cuda::stream_ref stream);
}
#endif
