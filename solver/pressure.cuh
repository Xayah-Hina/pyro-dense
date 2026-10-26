#ifndef PYRO_PRESSURE_CUH
#define PYRO_PRESSURE_CUH

#include "grid.cuh"
#include <vector>

namespace pyro {

    struct PressureConfig {
        int coarse_iterations{12};
        float omega{1.f};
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

    private:
        ::cuda::stream_ref stream;

        std::vector<FieldStorage> storage;

        std::array<cudaGraphExec_t, 2> graphs{};
        cudaSurfaceObject_t first_velocity{};
        unsigned int captured_boundary_mask{};
        PressureConfig captured_config;
    };

}
#endif
