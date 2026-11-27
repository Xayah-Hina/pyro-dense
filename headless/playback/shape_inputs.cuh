/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_PLAYBACK_SHAPE_INPUTS_CUH
#define PYRO_HEADLESS_PLAYBACK_SHAPE_INPUTS_CUH
#include "burst.cuh"
#include "domain.hpp"
#include "graph/evaluation.hpp"
#include "shape_particles.cuh"
#include <utility>

namespace headless {
    struct Pose;
    struct ShapeState {
        std::uint64_t id{};
        pyro::DistanceOp value{};
        double sphere_radius{};
    };
    struct ShapeInputs {
        bool moving{};
        void prepare(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, const Domain& domain, bool advancing, double time, bool changed, std::vector<pyro::Particle>& destination);
        void apply_feedback(const node::Graph& graph, const node::Evaluation& values, const Domain& domain, std::span<const pyro::ShapeParticleFeedback> feedback);
        void commit_pose();
        std::pair<int, int> append(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, const Domain& domain, double time, bool preview_bursts, std::size_t target, std::vector<pyro::DistanceOp>& destination);

    private:
        std::vector<ShapeState> current;
        std::vector<ShapeState> previous;
        std::vector<std::pair<std::uint64_t, BurstState>> bursts;
        std::vector<ShapeParticlesState> particles;

        void append_shape(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, const Domain& domain, double time, bool preview_bursts, std::size_t index, std::size_t output, Pose parent, Pose previous_parent, bool parent_animated, std::uint64_t instance, std::vector<pyro::DistanceOp>& destination);
    };
}
#endif
