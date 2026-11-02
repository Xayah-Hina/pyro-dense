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
        float4 speed{0, .77f, 0, 0};
        float color_speed{};
        float velocity_speed{};
    };
    struct DiffusionPass {
        int target{};
        int radius{};
        DiffusionCoefficients coefficients;
    };
    struct Diffusion {
        float4 variance{};
        float color_variance{};
        float velocity_variance{};
        std::vector<DiffusionPass> passes;
    };
    void prepare_diffusion(Diffusion& diffusion, const DiffusionConfig& config, float fps, float voxel_size, bool colored_smoke, int upscale);
    void diffuse(Grid& grid, std::span<const DiffusionPass> passes, ::cuda::stream_ref stream);
}
#endif
