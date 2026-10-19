#include "solver.cuh"
#include <utility>
namespace pyro {
    Solver::Solver(const Config& settings)
        : config(settings),
          device(0),
          pool(device),
          stream(device),
          grid(stream, pool),
          scene(pool, stream),
          pressure(stream) {
        reset();
    }
    Solver::~Solver() noexcept {
        stream.sync();
    }
    void Solver::reset() {
        frame = 0;
        initialize_grid(grid, stream);
        pressure.reset();
    }
    template <bool profiling>
    void Solver::advance(const cudaEvent_t* stages) {
        ++frame;
        float time = static_cast<float>(frame / 60.0);
        reduce_collision(grid, stream);
        if constexpr (profiling) cudaEventRecord(stages[0], stream.get());
        extrapolate_scalars(grid, pressure.levels[0].obstacles, stream);
        advect(grid, config.advection, stream);
        if constexpr (profiling) cudaEventRecord(stages[1], stream.get());
        apply_sources(grid, scene, config.source, time, stream);
        if (config.diffusion_interval > 0 && frame % config.diffusion_interval == 0) diffuse(grid, config.diffusion, stream);
        if constexpr (profiling) cudaEventRecord(stages[2], stream.get());
        if (config.vorticity.vorticity != 0.f || config.vorticity.large_vorticity != 0.f) apply_vorticity(grid, config.vorticity, stream);
        if constexpr (profiling) cudaEventRecord(stages[3], stream.get());
        prepare_collision(grid, pressure.levels, scene, config.reciprocal_timestep, config.boundary_mask, time, stream);
        pressure.project(grid, config.boundary_mask);
        if constexpr (profiling) cudaEventRecord(stages[4], stream.get());
        finalize_scalars(grid, scene, config.output, time, stream);
        if constexpr (profiling) cudaEventRecord(stages[5], stream.get());
        std::swap(grid.state.velocity, grid.next.velocity);
    }
    template void Solver::advance<false>(const cudaEvent_t*);
    template void Solver::advance<true>(const cudaEvent_t*);
    void Solver::synchronize() {
        stream.sync();
    }
}
