#ifndef PYRO_SOLVER_CUH
#define PYRO_SOLVER_CUH
#include "advection.cuh"
#include "collision.cuh"
#include "forces.cuh"
#include "output.cuh"
#include <cuda/devices>
#include <cuda/memory_pool>
namespace pyro {
    struct Config {
        unsigned int boundary_mask{};
        int diffusion_interval{2};
        AdvectionConfig advection;
        SourceConfig source;
        OutputConfig output;
        VorticityConfig vorticity;
        std::array<DiffusionConfig, 3> diffusion{{{}, {.upper_bound = 384}, {.upper_bound = 256}}};
        float reciprocal_timestep{60.f};
    };
    struct Solver {
        Config config;
        ::cuda::device_ref device;
        ::cuda::device_memory_pool pool;
        ::cuda::stream stream;
        Grid grid;
        Scene scene;
        Pressure pressure;
        int frame{};

        explicit Solver(const Config& settings = {});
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
