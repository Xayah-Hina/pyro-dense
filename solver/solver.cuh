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
    struct Config {
        double timestep{1.0 / 60.0};
        int upscale{1};
        bool fast_upscaler{};

        float voxel_size{.5f};
        unsigned int boundary_mask{};

        AdvectionConfig advection;
        SourceConfig source;
        DiffusionConfig diffusion;
        VorticityConfig vorticity;
        PressureConfig pressure;
        OutputConfig output;
    };

    struct Solver {
        int frame{};
        double time{};

        ::cuda::device_ref device;
        ::cuda::device_memory_pool pool;
        ::cuda::stream stream;

        Config config;
        Grid grid;
        Scene scene;
        Particles particles;
        Pressure pressure;
        Diffusion diffusion;
        std::vector<Vorticles> vorticles;

        explicit Solver(int3 size, int pressure_levels = 4, const Config& settings = {});
        Solver(const Solver&)            = delete;
        Solver& operator=(const Solver&) = delete;
        ~Solver() noexcept;

        void reset();
        template <bool profiling = false, bool interval_only = false>
        void advance(const cudaEvent_t* stages = nullptr);
        void synchronize();
    };
}
#endif
