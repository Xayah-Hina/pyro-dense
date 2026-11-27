/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_PLAYBACK_PARTICLE_SOURCES_CUH
#define PYRO_HEADLESS_PLAYBACK_PARTICLE_SOURCES_CUH
#include "graph/evaluation.hpp"
#include <optional>
#include <particles.cuh>

namespace headless {
    struct ParticleTransformState {
        std::uint64_t id{};
        node::Transform current;
        node::Transform previous;
        node::Transform penultimate;
    };
    struct ParticleSources {
        std::vector<ParticleTransformState> transforms;
        struct Slot {
            std::pair<std::uint64_t, std::uint64_t> identity;
            std::optional<std::size_t> node;
        };
        std::vector<Slot> slots;
        std::vector<float> curve_samples;
        std::uint64_t curve_topology{};
        std::vector<std::pair<std::size_t, int>> gradient_sources;
        bool curves_pending{true};

        void prepare(const node::Graph& graph, const node::Evaluation& values, pyro::Particles& particles, bool advancing);
        void append(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, pyro::Particles& particles, std::size_t index, std::pair<int, int> masks);
        void upload_curves(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, pyro::Particles& particles, pyro::CurveTable& curves, ::cuda::stream_ref stream, bool advancing, bool changed);
        void commit_transforms(pyro::Particles& particles);
    };
}
#endif
