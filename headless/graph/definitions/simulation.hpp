/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_GRAPH_DEFINITIONS_SIMULATION_HPP
#define PYRO_HEADLESS_GRAPH_DEFINITIONS_SIMULATION_HPP
#include <array>
#include <span>

namespace node {
    struct Node;
    struct ProjectionPreset {
        const char* name;
        std::array<double, 8> values;
        static std::span<const ProjectionPreset> all();
        bool matches(const Node& item) const;
        void apply(Node& item) const;
    };
}
#endif
