/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_GRAPH_GRADIENT_HPP
#define PYRO_HEADLESS_GRAPH_GRADIENT_HPP
#include <array>
#include <vector>
namespace node {
    struct GradientStop {
        std::array<double, 4> color{};
        double position{};
    };
    struct Gradient {
        std::vector<GradientStop> stops;
        std::array<double, 4> sample(int color_space, double position) const;
        std::array<std::array<float, 4>, 256> bake(int color_space) const;
    };
}
#endif
