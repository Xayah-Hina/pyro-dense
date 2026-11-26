/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_GRAPH_CURVE_HPP
#define PYRO_HEADLESS_GRAPH_CURVE_HPP
#include <array>
#include <span>
#include <string>
#include <vector>
namespace node {
    struct CurveHandle {
        int interpolation{};
        std::array<double, 2> offset{};
    };
    struct CurveKey {
        CurveHandle left;
        CurveHandle right;
        int handle_mode{2};
        double value{};
        double position{};
    };
    struct Curve {
        std::string name;
        std::vector<CurveKey> keys;
        int repeat{};
        void update_handles();
        double sample(double position, int repetition = 0) const;
        std::array<float, 256> samples() const;
        std::array<float, 256> bake(int mode) const;
    };
}
#endif
