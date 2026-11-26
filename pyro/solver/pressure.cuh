/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#ifndef PYRO_PRESSURE_CUH
#define PYRO_PRESSURE_CUH
#include "grid.cuh"
#include <optional>
#include <vector>
namespace pyro {
    struct PressureConfig {
        int solve_iterations;
        int projection_iterations;
        int multigrid_cycles;
        int sor_iterations;
        int correction_iterations;
        float smooth_weight;
        float solve_weight;
        float sor_weight;
        float hourglass_filter_strength;
        bool reuse_solution;
        bool prevent_velocity_leakage;
        float collider_removal_amplifier;
        bool operator==(const PressureConfig&) const = default;
    };
    inline constexpr PressureConfig default_pressure_config{
        .solve_iterations           = 24,
        .projection_iterations      = 1,
        .multigrid_cycles           = 1,
        .sor_iterations             = 1,
        .correction_iterations      = 3,
        .smooth_weight              = 1.f,
        .solve_weight               = 1.f,
        .sor_weight                 = 1.f,
        .hourglass_filter_strength  = 0.f,
        .reuse_solution             = false,
        .prevent_velocity_leakage   = false,
        .collider_removal_amplifier = .86f,
    };

    struct PressureLevel {
        Field<Format::half1> solution;
        Field<Format::half1> temporary;
        Field<Format::half1> rhs;
        Field<Format::byte_uint> obstacles;
    };
    struct Pressure {
        std::vector<PressureLevel> levels;
        Pressure(int3 size, int level_count, ::cuda::stream_ref stream);
        Pressure(const Pressure&)            = delete;
        Pressure& operator=(const Pressure&) = delete;
        ~Pressure() noexcept;
        void reset();
        void project(Grid& grid, unsigned int boundary_mask, const PressureConfig& config);
        void measure_residual(const Grid& grid, float2* destination, ::cuda::device_memory_pool& pool);

    private:
        ::cuda::stream_ref stream;
        std::vector<FieldStorage> storage;
        FieldStorage accumulated_storage;
        Field<Format::half1> accumulated;
        std::optional<::cuda::buffer<float2, ::cuda::mr::device_accessible>> residual_storage;

        // ============================================================================
        // Projection Graph Cache
        // ============================================================================
        std::array<cudaGraphExec_t, 4> graphs{};
        bool solution_parity{};
        cudaSurfaceObject_t first_velocity{};
        unsigned int captured_boundary_mask{};
        PressureConfig captured_config{default_pressure_config};
    };
}
#endif
