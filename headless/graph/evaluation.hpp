/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_GRAPH_EVALUATION_HPP
#define PYRO_HEADLESS_GRAPH_EVALUATION_HPP
#include "graph.hpp"
#include "modulation.hpp"

namespace node {
    struct SignalSample {
        std::size_t index{};
        std::array<double, 3> value{};
    };
    struct EnvelopeState {
        std::uint64_t id{};
        double level{};
        double elapsed{};
        double release_level{};
        int stage{};
        bool previous_active{};
    };
    struct Transform {
        std::array<double, 3> position{};
        std::array<double, 3> rotation{};
    };
    struct TransformState {
        std::uint64_t id{};
        Transform current;
        Transform previous;
        bool position_animated{};
        bool rotation_animated{};
    };
    struct Evaluation {
        std::vector<std::vector<Value>> parameters;
        std::vector<std::vector<Value>> authored_parameters;
        std::vector<std::uint64_t> node_ids;
        RandomState random;
        std::vector<SignalSample> signals;
        std::vector<EnvelopeState> envelopes;
        std::vector<TransformState> transforms;
        Evaluation(const Graph& graph, const Plan& plan, double time, bool advance_state);
        Transform evaluate_transform(const Graph& graph, std::size_t index) const;
        void evaluate(const Graph& graph, const Plan& plan, double time, bool advance_state = false);
        void sample_parameter(const Graph& graph, const Plan& plan, std::size_t index, std::size_t field, double time);
    };
}
#endif
