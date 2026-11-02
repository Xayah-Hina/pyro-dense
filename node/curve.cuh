#ifndef PYRO_NODE_CURVE_CUH
#define PYRO_NODE_CURVE_CUH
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
    };
    void update_curve_handles(std::span<CurveKey> keys);
    double sample_curve(std::span<const CurveKey> keys, double position, int repeat = 0);
    std::array<float, 256> sample_curve(std::span<const CurveKey> keys);
    std::array<float, 256> bake_curve(std::span<const CurveKey> keys, int mode);
}
#endif
