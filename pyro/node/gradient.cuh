/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#ifndef PYRO_NODE_GRADIENT_CUH
#define PYRO_NODE_GRADIENT_CUH
#include <array>
#include <span>
namespace node {
    struct GradientStop {
        std::array<double, 4> color{};
        double position{};
    };
    std::array<double, 4> sample_gradient(std::span<const GradientStop> stops, int color_space, double position);
    std::array<std::array<float, 4>, 256> bake_gradient(std::span<const GradientStop> stops, int color_space);
}
#endif
