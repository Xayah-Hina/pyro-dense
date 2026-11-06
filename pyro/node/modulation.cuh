/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#ifndef PYRO_NODE_MODULATION_CUH
#define PYRO_NODE_MODULATION_CUH
#include <array>
#include <cstdint>
#include <functional>
#include <string_view>
namespace node {
    struct RandomState {
        std::uint64_t state{0x6147d0b53255fcb7ull};
        std::uint64_t increment{3};
        std::uint64_t next();
        double uniform();
        double normal();
    };
    double evaluate_expression(std::string_view expression, const std::function<std::array<double, 3>(int)>& input, int component, double time, RandomState& random);
    double remap_parameter(double value, std::array<double, 2> bounds, double exponent);
}
#endif
