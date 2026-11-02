#ifndef PYRO_NODE_PARTICLES_CUH
#define PYRO_NODE_PARTICLES_CUH
#include "../solver/particles.cuh"
#include "graph.cuh"
namespace node {
    struct ParticleTransformState {
        std::uint64_t id{};
        Transform current;
        Transform previous;
        Transform penultimate;
    };
    pyro::ParticleSource compile_particle_source(const Node& item, std::span<const Value> values, const Transform& transform, const Node* shape, std::span<const Value> shape_values, const Transform& shape_transform, unsigned int shape_count = 1);
}
#endif
