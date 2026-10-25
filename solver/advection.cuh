#ifndef PYRO_ADVECTION_CUH
#define PYRO_ADVECTION_CUH
#include "grid.cuh"
namespace pyro {
    struct AdvectionConfig {
        float3 advection_offset{};

        bool colored_smoke_mode{};
        bool limit_voxels{};
        bool limit_velocity{};
    };
    struct DiffusionConfig {
        float4 negative_reciprocal_half_sigma_squared = make_float4(-49.9999962f, -6.32484484f, -49.9999962f, -49.9999962f);
        float4 reciprocal_total_weight                = make_float4(1.0f, 0.996430337f, 1.0f, 1.0f);
    };

    void advect(Grid& grid, const AdvectionConfig& config, float timestep, ::cuda::stream_ref stream);
    void diffuse(Grid& grid, const std::array<DiffusionConfig, 3>& config, ::cuda::stream_ref stream);
}
#endif
