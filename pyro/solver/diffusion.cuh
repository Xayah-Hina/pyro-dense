/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#ifndef PYRO_DIFFUSION_CUH
#define PYRO_DIFFUSION_CUH
#include "grid.cuh"
#include <span>
#include <vector>
namespace pyro {
    struct DiffusionCoefficients {
        float4 negative_reciprocal_half_sigma_squared;
        float4 reciprocal_total_weight;
    };
    struct DiffusionConfig {
        float4 speed;
        float color_speed;
        float velocity_speed;
    };
    inline constexpr DiffusionConfig default_diffusion_config{
        .speed          = {0, .77f, 0, 0},
        .color_speed    = 0.f,
        .velocity_speed = 0.f,
    };
    struct DiffusionPass {
        int target;
        int radius;
        DiffusionCoefficients coefficients;
    };
    struct Diffusion {
        float4 variance{};
        float color_variance{};
        float velocity_variance{};
        std::vector<DiffusionPass> passes;
        void prepare(const DiffusionConfig& config, float fps, float voxel_size, bool colored_smoke, int upscale);
        void apply(Grid& grid, ::cuda::stream_ref stream);
    };
}
#endif
