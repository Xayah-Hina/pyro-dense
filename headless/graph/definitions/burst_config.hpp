/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_GRAPH_DEFINITIONS_BURST_CONFIG_HPP
#define PYRO_HEADLESS_GRAPH_DEFINITIONS_BURST_CONFIG_HPP
#include <array>

namespace node {
    struct BurstConfig {
        double element_count{8};
        double seed{};
        int shape{};
        bool relative_thickness{true};
        double thickness_percent{10};
        double thickness{.5};
        bool relative_width{true};
        double width_percent{10};
        double width{.5};
        std::array<double, 3> shape_rotation{};
        std::array<double, 3> rotation_randomness{};
        int emission{};
        int distribution{4};
        std::array<double, 3> extents{5, 5, .5};
        std::array<double, 2> initial_radius{2, 3};
        int size_distribution{2};
        bool trigger{true};
        int trigger_order{2};
        double burst_duration{.5};
        double interval{2};
        std::array<double, 2> expansion_duration{.75, 2};
        std::array<double, 2> expansion_range{10, 100};
        double velocity_injection{100};
        std::array<double, 3> position{};
        std::array<double, 3> rotation{};
    };
}
#endif
