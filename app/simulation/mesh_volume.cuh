/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#ifndef PYRO_SIMULATION_MESH_VOLUME_CUH
#define PYRO_SIMULATION_MESH_VOLUME_CUH
#include <scene/scene.hpp>
#include <solver.cuh>

namespace runtime {
    struct MeshVolume {
        scene::Mesh mesh;
        pyro::FieldStorage storage;
        pyro::Field<pyro::Format::float1> distance;
        ::cuda::buffer<int, ::cuda::mr::device_accessible> cells;
        int cell_count{};
        float3 origin{};
        float spacing{};

        MeshVolume(const scene::Mesh& shape, pyro::Solver& solver);
    };
}
#endif
