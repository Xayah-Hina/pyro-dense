/*
 * Last Review: 2026-11-06
 * Last Update: 2026-11-06
 */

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
    Solver::~Solver() noexcept { stream.sync(); }
    void Solver::reset() {
        frame = 0;
        time  = 0;
        grid.reset(stream);
        pressure.reset();
        particles.reset();
        diffusion.variance       = {};
        diffusion.color_variance = diffusion.velocity_variance = 0;
        diffusion.passes.clear();
        for (auto& force : vorticles) force.reset(stream);
    }
    template <bool profiling>
    void Solver::advance(const cudaEvent_t* stages) {
        ++frame;
        time += 1.0 / static_cast<float>(1.0 / config.timestep);
        float timestep     = static_cast<float>(config.timestep);
        float current_time = static_cast<float>(time);

        // ============================================================================
        // Extrapolate Scalars and Advect Grid Fields
        // ============================================================================
        if constexpr (profiling) cudaEventRecord(stages[0], stream.get());
        Collision::extrapolate_scalars(grid, pressure.levels[0].obstacles, config.pressure.collider_removal_amplifier, stream);
        Advection::apply(grid, config.advection, timestep, config.voxel_size, config.fast_upscaler, stream);
        if constexpr (profiling) cudaEventRecord(stages[1], stream.get());

        // ============================================================================
        // Apply Sources, Diffusion, and Vorticity
        // ============================================================================
        Forces::apply_sources(grid, scene, config.source, timestep, current_time, config.fast_upscaler, stream);
        particles.inject_volume(grid, scene, config.advection.colored_smoke_mode, config.fast_upscaler);
        diffusion.prepare(config.diffusion, static_cast<float>(1.0 / config.timestep), config.voxel_size, config.advection.colored_smoke_mode, config.fast_upscaler ? 1 : config.upscale);
        diffusion.apply(grid, stream);
        if constexpr (profiling) cudaEventRecord(stages[2], stream.get());

        for (auto& force : vorticles)
            if (force.enabled) force.update(grid.next.velocity, static_cast<int>(time * 60.0), 1.f / 60.f, stream);
        if (config.vorticity.vorticity != 0.f || config.vorticity.large_vorticity != 0.f) Forces::apply_vorticity(grid, config.vorticity, timestep, stream);
        for (auto& force : vorticles)
            if (force.enabled) force.inject(grid.next.velocity, stream);
        if constexpr (profiling) cudaEventRecord(stages[3], stream.get());

        // ============================================================================
        // Prepare Collisions and Project Velocity
        // ============================================================================
        Collision::prepare(grid, pressure.levels, scene, static_cast<float>(1.0 / config.timestep), config.boundary_mask, current_time, stream);
        if constexpr (profiling) cudaEventRecord(stages[4], stream.get());

        pressure.project(grid, config.boundary_mask, config.pressure);
        if constexpr (profiling) cudaEventRecord(stages[5], stream.get());

        // ============================================================================
        // Advance Particles and Finalize the Step
        // ============================================================================
        particles.advance(grid, scene, static_cast<float>(1.0 / config.timestep), config.voxel_size, current_time);
        ScalarOutput::finalize(grid, scene, config.output, grid.next.velocity, static_cast<float>(1.0 / config.timestep), current_time, config.fast_upscaler, stream);
        if constexpr (profiling) cudaEventRecord(stages[6], stream.get());

        std::swap(grid.state.velocity, grid.next.velocity);
    }
    template void Solver::advance<false>(const cudaEvent_t*);
    template void Solver::advance<true>(const cudaEvent_t*);
    void Solver::synchronize() { stream.sync(); }
}
