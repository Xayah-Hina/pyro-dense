#ifndef PYRO_PRESSURE_CUH
#define PYRO_PRESSURE_CUH

#include "grid.cuh"

namespace pyro {

    struct PressureLevel {
        Field<Format::half1> solution;
        Field<Format::half1> temporary;
        Field<Format::half1> rhs;
        Field<Format::byte_uint> obstacles;
    };

    struct Pressure {
        std::array<PressureLevel, 4> levels;

        explicit Pressure(::cuda::stream_ref stream);
        Pressure(const Pressure&)            = delete;
        Pressure& operator=(const Pressure&) = delete;
        ~Pressure() noexcept;
        void reset();
        void project(Grid& grid, unsigned int boundary_mask);

    private:
        ::cuda::stream_ref stream;
        std::array<FieldStorage, 16> storage;
        std::array<cudaGraphExec_t, 2> graphs{};
        cudaSurfaceObject_t first_velocity{};
        unsigned int captured_boundary_mask{};
    };

}
#endif
