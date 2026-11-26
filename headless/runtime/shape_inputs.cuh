/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_RUNTIME_SHAPE_INPUTS_CUH
#define PYRO_HEADLESS_RUNTIME_SHAPE_INPUTS_CUH
#include "burst.cuh"
#include "shape_particles.cuh"
#include <utility>

namespace headless {
    struct Runtime;
    enum struct InputPhase;
    struct ShapeState {
        std::uint64_t id{};
        pyro::DistanceOp value{};
        double sphere_radius{};
    };
    struct ShapeInputs {
        std::vector<ShapeState> current;
        std::vector<ShapeState> previous;
        bool moving{};
        std::vector<std::pair<std::uint64_t, node::BurstState>> bursts;
        std::vector<node::ShapeParticlesState> particles;
        std::pair<int, int> append(const node::Graph& graph, Runtime& runtime, InputPhase phase, std::size_t target, std::vector<pyro::DistanceOp>& destination);

    private:
        void append_shape(const node::Graph& graph, Runtime& runtime, InputPhase phase, std::size_t index, std::size_t output, node::Pose parent, node::Pose previous_parent, bool parent_animated, std::uint64_t instance, std::vector<pyro::DistanceOp>& destination);
    };
}
#endif
