#ifndef PYRO_COLLISION_CUH
#define PYRO_COLLISION_CUH
#include "grid.cuh"
#include "pressure.cuh"
#include "scene.cuh"
#include <span>
namespace pyro {
    void reduce_collision(Grid& grid, ::cuda::stream_ref stream);
    void extrapolate_scalars(Grid& grid, Field<Format::byte_uint> obstacles, ::cuda::stream_ref stream);
    void prepare_collision(Grid& grid, std::span<PressureLevel> levels, const Scene& scene, float reciprocal_timestep, unsigned int boundary_mask, float time, ::cuda::stream_ref stream);
}
#endif
