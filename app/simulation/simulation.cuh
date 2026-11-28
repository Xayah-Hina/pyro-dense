/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#ifndef PYRO_SIMULATION_SIMULATION_CUH
#define PYRO_SIMULATION_SIMULATION_CUH
#include "mesh_volume.cuh"
#include "volume_process.cuh"
#include <span>
#include <utility>
#include <scene/scene.hpp>

namespace runtime {
    struct Simulation {
        scene::Scene scene;
        pyro::Solver solver;
        VolumeProcess volume;

        explicit Simulation(scene::Scene description);
        ~Simulation();
        void apply_sample(scene::Scene description);
        void advance(unsigned int steps);
        std::vector<std::byte> read_field(cudaSurfaceObject_t surface) const;
        std::vector<scene::ParticlePoint> read_particles() const;

    private:
        std::vector<std::optional<MeshVolume>> meshes;
        std::vector<pyro::DistanceOp> poses;
        void bind_sample();
        pyro::Solver make_solver() const;
        pyro::DistanceOp voxel_shape(std::size_t index);
        std::pair<int, int> append_union(std::span<const pyro::DistanceOp> shapes, std::span<const std::size_t> indices);
        std::vector<pyro::Force> compile_fields(std::span<const pyro::DistanceOp> shapes);
        void bind_volume_emitters(std::span<const pyro::DistanceOp> shapes, std::span<const pyro::Force> fields);
        void bind_colliders(std::span<const pyro::DistanceOp> shapes);
        void bind_particle_emitters();
    };
}
#endif
