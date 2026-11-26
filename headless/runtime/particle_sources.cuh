/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_RUNTIME_PARTICLE_SOURCES_CUH
#define PYRO_HEADLESS_RUNTIME_PARTICLE_SOURCES_CUH
#include "graph/evaluation.hpp"

namespace headless {
    struct Runtime;
    enum struct InputPhase;
    struct ParticleTransformState {
        std::uint64_t id{};
        node::Transform current;
        node::Transform previous;
        node::Transform penultimate;
    };
    struct ParticleSources {
        std::vector<ParticleTransformState> transforms;
        std::vector<std::size_t> nodes;
        std::vector<std::pair<std::size_t, int>> gradient_sources;
        bool curves_pending{true};

        void prepare(const node::Graph& graph, Runtime& runtime, InputPhase phase);
        void append(const node::Graph& graph, Runtime& runtime, InputPhase phase, std::size_t index);
        void upload_curves(const node::Graph& graph, Runtime& runtime, InputPhase phase, bool changed);
        void commit_transforms();
    };
}
#endif
