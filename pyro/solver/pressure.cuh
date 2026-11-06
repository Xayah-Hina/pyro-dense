/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-07
 */

#ifndef PYRO_PRESSURE_CUH
#define PYRO_PRESSURE_CUH
#include "grid.cuh"
#include <vector>
namespace pyro {
    // ============================================================================
    // Pressure Solve Settings
    // ============================================================================
    struct PressureConfig {
        int solve_iterations{24};
        int projection_iterations{1};
        int multigrid_cycles{1};
        int sor_iterations{1};
        int correction_iterations{3};
        float smooth_weight{1.f};
        float solve_weight{1.f};
        float sor_weight{1.f};
        float hourglass_filter_strength{};
        bool reuse_solution{};
        bool prevent_velocity_leakage{};
        float collider_removal_amplifier{.86f};
        bool operator==(const PressureConfig&) const = default;
    };

    // ============================================================================
    // Multigrid Levels and Pressure Solver
    // ============================================================================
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

    private:
        ::cuda::stream_ref stream;
        std::vector<FieldStorage> storage;
        FieldStorage accumulated_storage;
        Field<Format::half1> accumulated;

        // ============================================================================
        // Projection Graph Cache
        // ============================================================================
        std::array<cudaGraphExec_t, 4> graphs{};
        bool solution_parity{};
        cudaSurfaceObject_t first_velocity{};
        unsigned int captured_boundary_mask{};
        PressureConfig captured_config;
    };
}
#endif
