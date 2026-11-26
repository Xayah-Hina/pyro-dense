/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_EDITOR_GRAPH_CURVE_HPP
#define PYRO_EDITOR_GRAPH_CURVE_HPP
#include <array>
#include <span>
#include <string>
#include <vector>
namespace node {
    inline constexpr int default_curve_interpolation = 0;
    inline constexpr int default_curve_handle_mode   = 2;
    inline constexpr int default_curve_repeat        = 0;

    struct CurveHandle {
        int interpolation{default_curve_interpolation};
        std::array<double, 2> offset{};
    };
    struct CurveKey {
        CurveHandle left;
        CurveHandle right;
        int handle_mode{default_curve_handle_mode};
        double value{};
        double position{};
    };
    struct Curve {
        std::string name;
        std::vector<CurveKey> keys;
        int repeat{default_curve_repeat};
        void update_handles();
        double sample(double position, int repetition = default_curve_repeat) const;
        std::array<float, 256> samples() const;
        std::array<float, 256> bake(int mode) const;
    };
}
#endif
