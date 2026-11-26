/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#ifndef PYRO_ADVECTION_CUH
#define PYRO_ADVECTION_CUH
#include "grid.cuh"
namespace pyro {
    struct AdvectionConfig {
        float3 advection_offset;
        bool colored_smoke_mode;
        bool limit_voxels;
        bool limit_velocity;
        int velocity_interpolation;
        int voxel_interpolation;
        int backtrace_order;
    };
    inline constexpr AdvectionConfig default_advection_config{
        .advection_offset       = {},
        .colored_smoke_mode     = false,
        .limit_voxels           = false,
        .limit_velocity         = false,
        .velocity_interpolation = 1,
        .voxel_interpolation    = 1,
        .backtrace_order        = 2,
    };
    struct Advection {
        static void apply(Grid& grid, const AdvectionConfig& config, float timestep, float voxel_size, bool fast_upscaler, ::cuda::stream_ref stream);
    };
}
#endif
