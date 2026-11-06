/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#include "gradient.cuh"
#include <algorithm>
#include <cmath>
#include <stdexcept>
#include <vector>
namespace node {
    std::array<double, 4> sample_gradient(std::span<const GradientStop> stops, int color_space, double position) {
        if (stops.empty()) return {position, position, position, 1};
        if (position <= stops.front().position) return stops.front().color;
        if (position >= stops.back().position) return stops.back().color;
        auto next       = std::ranges::upper_bound(stops, position, {}, &GradientStop::position);
        const auto& a   = (next - 1)->color;
        const auto& b   = next->color;
        double t        = (position - (next - 1)->position) / (next->position - (next - 1)->position);
        double previous = 1.0 - t;
        std::array<double, 4> result;
        switch (color_space) {
        case 0:
            for (int i = 0; i < 4; ++i) result[i] = b[i] * t + a[i] * previous;
            return result;
        case 1:
            for (int i = 0; i < 4; ++i) result[i] = std::pow(std::pow(b[i], 2.2) * t + std::pow(a[i], 2.2) * previous, 1.0 / 2.2);
            return result;
        case 2:
            {
                std::array<std::array<double, 3>, 2> hsv{};
                for (int i = 0; i < 2; ++i) {
                    const auto& rgb = i == 0 ? a : b;
                    double high     = std::max(std::max(rgb[0], rgb[1]), rgb[2]);
                    double low      = std::min(std::min(rgb[0], rgb[1]), rgb[2]);
                    hsv[i][2]       = high;
                    if (low < high) {
                        double delta = high - low;
                        double hue   = (high == rgb[0] ? (rgb[1] - rgb[2]) / delta : high == rgb[1] ? (rgb[2] - rgb[0]) / delta + 2.0 : (rgb[0] - rgb[1]) / delta + 4.0) / 6.0;
                        hsv[i][0]    = hue - std::floor(hue);
                        hsv[i][1]    = delta / high;
                    }
                }
                double low, high, weight;
                if (hsv[0][0] <= hsv[1][0]) {
                    low    = hsv[0][0];
                    high   = hsv[1][0];
                    weight = t;
                } else {
                    low    = hsv[1][0];
                    high   = hsv[0][0];
                    weight = previous;
                }
                double delta      = high - low;
                double hue        = delta > .5 ? (1.0 + low) + weight * (high - (1.0 + low)) : low + weight * delta;
                double saturation = hsv[1][1] * t + hsv[0][1] * previous;
                double value      = hsv[1][2] * t + hsv[0][2] * previous;
                constexpr double offsets[]{1, 2.0 / 3.0, 1.0 / 3.0};
                for (int i = 0; i < 3; ++i) {
                    double x  = hue + offsets[i];
                    double p  = std::clamp(std::abs((x - std::floor(x)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
                    result[i] = (p * saturation + (1.0 - saturation)) * value;
                }
                result[3] = a[3] * previous + b[3] * t;
                return result;
            }
        case 3: return a;
        case 4:
            {
                std::array<std::array<double, 3>, 2> lab;
                std::array<double, 2> alpha;
                for (int i = 0; i < 2; ++i) {
                    const auto& c = i == 0 ? a : b;
                    double r = std::pow(c[0], 2.2), g = std::pow(c[1], 2.2), blue = std::pow(c[2], 2.2);
                    alpha[i] = std::pow(c[3], 2.2);
                    double l = std::pow((r * .4122214708 + g * .5363325363) + blue * .0514459929, 1.0 / 3.0);
                    double m = std::pow((r * .2119034982 + g * .6806995451) + blue * .1073969566, 1.0 / 3.0);
                    double s = std::pow((r * .0883024619 + g * .2817188376) + blue * .6299787005, 1.0 / 3.0);
                    lab[i]   = {(m * .793617785 + l * .2104542553) - s * .0040720468, s * .4505937099 + (l * 1.9779984951 - m * 2.428592205), (m * .7827717662 + l * .0259040371) - s * .808675766};
                }
                double l    = lab[1][0] * t + lab[0][0] * previous;
                double m    = lab[1][1] * t + lab[0][1] * previous;
                double s    = lab[1][2] * t + lab[0][2] * previous;
                double x    = (m * .3963377774 + l) + s * .2158037573;
                double y    = (m * -.1055613458 + l) + s * -.0638541728;
                double z    = (m * -.0894841775 + l) + s * -1.291485548;
                x           = x * x * x;
                y           = y * y * y;
                z           = z * z * z;
                double r    = (4.0767416621 * x - y * 3.3077115913) + z * .2309699292;
                double g    = (2.6097574011 * y - x * 1.2684380046) - z * .3413193965;
                double blue = (-.0041960863 * x + y * -.7034186147) + 1.707614701 * z;
                return {std::pow(std::clamp(r, 0.0, 1.0), 1.0 / 2.2), std::pow(std::clamp(g, 0.0, 1.0), 1.0 / 2.2), std::pow(std::clamp(blue, 0.0, 1.0), 1.0 / 2.2), std::pow(alpha[1] * t + alpha[0] * previous, 1.0 / 2.2)};
            }
        }
        throw std::runtime_error("Unsupported gradient color space");
    }
    std::array<std::array<float, 4>, 256> bake_gradient(std::span<const GradientStop> stops, int color_space) {
        std::vector<GradientStop> sorted(stops.begin(), stops.end());
        std::ranges::stable_sort(sorted, {}, &GradientStop::position);
        std::array<std::array<float, 4>, 256> result;
        double position  = 0.0;
        double increment = 1.0 / 255.0;
        for (auto& entry : result) {
            auto value = sample_gradient(sorted, color_space, position);
            for (int i = 0; i < 4; ++i) entry[i] = static_cast<float>(value[i]);
            position += increment;
        }
        return result;
    }
}
