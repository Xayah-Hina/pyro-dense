#ifndef PYRO_ADVECTION_CUH
#define PYRO_ADVECTION_CUH
#include "grid.cuh"
namespace pyro {
    struct AdvectionConfig {
        int3 num_velocity_voxels = make_int3(192, 384, 256);
        int3 num_voxel_voxels    = make_int3(192, 384, 256);
        float3 dt_scaled         = make_float3(0.00868055597f, 0.00434027798f, 0.00651041698f);
        float dt                 = 1.66666675f;
        float3 advection_offset_scaled{};
        float3 advection_offset{};
        float3 uvw_scale            = make_float3(0.00520833349f, 0.00260416674f, 0.00390625f);
        float upscale_scale         = 1.0f;
        float inverse_upscale_scale = 1.0f;
        bool colored_smoke_mode{};
        bool limit_voxels{};
        bool limit_velocity{};
    };
    struct DiffusionConfig {
        int upper_bound                               = 192;
        float4 negative_reciprocal_half_sigma_squared = make_float4(-49.9999962f, -6.32484484f, -49.9999962f, -49.9999962f);
        float4 reciprocal_total_weight                = make_float4(1.0f, 0.996430337f, 1.0f, 1.0f);
    };

    void advect(Grid& grid, const AdvectionConfig& config, ::cuda::stream_ref stream);
    void diffuse(Grid& grid, const std::array<DiffusionConfig, 3>& config, ::cuda::stream_ref stream);
}
#endif
