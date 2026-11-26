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
#include "output.cuh"
#include "particles.cuh"
#include "vorticles.cuh"
#include <cuda/devices>
#include <cuda/memory_pool>
namespace pyro {
    // ============================================================================
    // Solver Defaults
    // ============================================================================
    inline constexpr double default_simulation_fps      = 60.0;
    inline constexpr int default_simulation_upscale     = 1;
    inline constexpr bool default_fast_upscaler         = false;
    inline constexpr unsigned int default_boundary_mask = 0u;

    struct Config {
        // ============================================================================
        // Time Step and Domain Settings
        // ============================================================================
        double timestep{1.0 / default_simulation_fps};
        int upscale{default_simulation_upscale};
        bool fast_upscaler{default_fast_upscaler};
        float voxel_size;
        unsigned int boundary_mask{default_boundary_mask};

        // ============================================================================
        // Solver Stage Settings
        // ============================================================================
        AdvectionConfig advection{default_advection_config};
        SourceConfig source{default_source_config};
        DiffusionConfig diffusion{default_diffusion_config};
        VorticityConfig vorticity{default_vorticity_config};
        PressureConfig pressure{default_pressure_config};
        OutputConfig output{default_output_config};

        explicit constexpr Config(float voxel_size) : voxel_size(voxel_size) {}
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
