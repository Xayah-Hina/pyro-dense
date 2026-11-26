/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-07
 */

#ifndef PYRO_COLLISION_CUH
#define PYRO_COLLISION_CUH
#include "grid.cuh"
#include "pressure.cuh"
#include "scene.cuh"
#include <span>
namespace pyro {
    struct Collision {
        static void extrapolate_scalars(Grid& grid, Field<Format::byte_uint> obstacles, float collider_removal_amplifier, ::cuda::stream_ref stream);
        static void prepare(Grid& grid, std::span<PressureLevel> levels, const Scene& scene, float reciprocal_timestep, unsigned int boundary_mask, float time, ::cuda::stream_ref stream);
    };
}
#endif
