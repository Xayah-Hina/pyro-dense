/*
 * Last Review: 2026-11-06
 * Last Update: 2026-11-26
 */

#ifndef PYRO_SOLVER_CUH
#define PYRO_SOLVER_CUH
#include "advection.cuh"
#include "collision.cuh"
#include "diffusion.cuh"
#include "forces.cuh"
#include "particles.cuh"
#include "vorticles.cuh"
#include <cuda/devices>
#include <cuda/memory_pool>
namespace pyro {
    struct Config {
        // ============================================================================
        // Time Step and Domain Settings
        // ============================================================================
        double timestep{1.0 / 60.0};
        int upscale{1};
        bool fast_upscaler{};
        float voxel_size;
        unsigned int boundary_mask{};

        // ============================================================================
        // Solver Stage Settings
        // ============================================================================
        AdvectionConfig advection{};
        SourceConfig source{};
        DiffusionConfig diffusion{};
        VorticityConfig vorticity{};
        PressureConfig pressure{};

        explicit constexpr Config(float voxel_size)
            : voxel_size(voxel_size) {}
    };
    struct Solver {
        // ============================================================================
        // CUDA Execution Resources
        // ============================================================================
        ::cuda::device_ref device;
        ::cuda::device_memory_pool pool;
        ::cuda::stream stream;

        // ============================================================================
        // Simulation Settings and State
        // ============================================================================
        Config config;
        int frame;
        double time;

        Grid grid;
        Scene scene;
        Particles particles;
        Pressure pressure;
        Diffusion diffusion;
        std::vector<Vorticles> vorticles;

        explicit Solver(int3 size, int pressure_levels, const Config& settings);
        Solver(const Solver&)            = delete;
        Solver& operator=(const Solver&) = delete;
        ~Solver() noexcept;
        void reset();
        template <bool profiling = false>
        void advance(const cudaEvent_t* stages = nullptr);
        void synchronize();
    };
}
#endif
