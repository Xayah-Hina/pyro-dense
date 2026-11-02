#include "solver.cuh"
#include <utility>
namespace pyro {
    Solver::Solver(int3 size, int pressure_levels, const Config& settings)
        : device(0),
          pool(device),
          stream(device),
          config(settings),
          grid(size, stream, pool, settings.upscale),
          scene(pool, stream),
          particles(pool, stream),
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
        particles.reset();
        diffusion.variance       = {};
        diffusion.color_variance = diffusion.velocity_variance = 0;
        diffusion.passes.clear();
        for (auto& force : vorticles) force.reset(stream);
    }
    template <bool profiling, bool interval_only>
    void Solver::advance(const cudaEvent_t* stages) {
        ++frame;
        if constexpr (!interval_only) time += 1.0 / static_cast<float>(1.0 / config.timestep);
        float timestep     = static_cast<float>(config.timestep);
        float current_time = static_cast<float>(time);

        if constexpr (profiling) cudaEventRecord(stages[0], stream.get());

        extrapolate_scalars(grid, pressure.levels[0].obstacles, config.pressure.collider_removal_amplifier, stream);
        advect(grid, config.advection, timestep, config.voxel_size, config.fast_upscaler, stream);
        if constexpr (profiling) cudaEventRecord(stages[1], stream.get());

        apply_sources(grid, scene, config.source, timestep, current_time, config.fast_upscaler, stream);
        particles.inject_volume(grid, scene, config.advection.colored_smoke_mode, config.fast_upscaler);
        prepare_diffusion(diffusion, config.diffusion, static_cast<float>(1.0 / config.timestep), config.voxel_size, config.advection.colored_smoke_mode, config.fast_upscaler ? 1 : config.upscale);
        diffuse(grid, diffusion.passes, stream);
        if constexpr (profiling) cudaEventRecord(stages[2], stream.get());

        for (auto& force : vorticles)
            if (force.enabled) force.update(grid.next.velocity, static_cast<int>(time * 60.0), 1.f / 60.f, stream);
        if (config.vorticity.vorticity != 0.f || config.vorticity.large_vorticity != 0.f) apply_vorticity(grid, config.vorticity, timestep, stream);
        for (auto& force : vorticles)
            if (force.enabled) force.inject(grid.next.velocity, stream);
        if constexpr (profiling) cudaEventRecord(stages[3], stream.get());

        prepare_collision(grid, pressure.levels, scene, static_cast<float>(1.0 / config.timestep), config.boundary_mask, current_time, stream);
        pressure.project(grid, config.boundary_mask, config.pressure);
        if constexpr (profiling) cudaEventRecord(stages[4], stream.get());

        if constexpr (!interval_only) {
            particles.advance(grid, scene, static_cast<float>(1.0 / config.timestep), config.voxel_size, current_time);
            finalize_scalars(grid, scene, config.output, grid.next.velocity, static_cast<float>(1.0 / config.timestep), current_time, config.fast_upscaler, stream);
        }
        if constexpr (profiling) cudaEventRecord(stages[5], stream.get());

        std::swap(grid.state.velocity, grid.next.velocity);
    }
    template void Solver::advance<false, false>(const cudaEvent_t*);
    template void Solver::advance<true, false>(const cudaEvent_t*);
    template void Solver::advance<false, true>(const cudaEvent_t*);
    template void Solver::advance<true, true>(const cudaEvent_t*);
    void Solver::synchronize() {
        stream.sync();
    }
}
