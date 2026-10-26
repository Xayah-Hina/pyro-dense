#include "solver.cuh"
#include <utility>
namespace pyro {
    Solver::Solver(int3 size, int pressure_levels, const Config& settings)
        : device(0),
          pool(device),
          stream(device),
          config(settings),
          grid(size, stream, pool),
          scene(pool, stream),
          pressure(size, pressure_levels, stream) {
        reset();
    }
    Solver::~Solver() noexcept {
        stream.sync();
    }

    void Solver::reset() {
        frame = 0;
        time  = 0;
        initialize_grid(grid, stream);
        pressure.reset();
    }
    template <bool profiling>
    void Solver::advance(const cudaEvent_t* stages) {
        ++frame;
        time += config.timestep;
        float timestep     = static_cast<float>(config.timestep);
        float current_time = static_cast<float>(time);

        reduce_collision(grid, stream);
        if constexpr (profiling) cudaEventRecord(stages[0], stream.get());

        extrapolate_scalars(grid, pressure.levels[0].obstacles, stream);
        advect(grid, config.advection, timestep, stream);
        if constexpr (profiling) cudaEventRecord(stages[1], stream.get());

        apply_sources(grid, scene, config.source, timestep, current_time, stream);
        if (config.diffusion_interval > 0 && frame % config.diffusion_interval == 0) diffuse(grid, config.diffusion, stream);
        if constexpr (profiling) cudaEventRecord(stages[2], stream.get());

        if (config.vorticity.vorticity != 0.f || config.vorticity.large_vorticity != 0.f) apply_vorticity(grid, config.vorticity, timestep, stream);
        if constexpr (profiling) cudaEventRecord(stages[3], stream.get());

        prepare_collision(grid, pressure.levels, scene, static_cast<float>(1.0 / config.timestep), config.boundary_mask, current_time, stream);
        pressure.project(grid, config.boundary_mask, config.pressure);
        if constexpr (profiling) cudaEventRecord(stages[4], stream.get());

        finalize_scalars(grid, scene, config.output, timestep, current_time, stream);
        if constexpr (profiling) cudaEventRecord(stages[5], stream.get());

        std::swap(grid.state.velocity, grid.next.velocity);
    }
    template void Solver::advance<false>(const cudaEvent_t*);
    template void Solver::advance<true>(const cudaEvent_t*);
    void Solver::synchronize() {
        stream.sync();
    }
}
