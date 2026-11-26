/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "math.hpp"
#include <bit>
#include <numbers>
namespace node {
    double logarithm(double input) {
        if (input == 0.0) return -INFINITY;
        if (input < 0.0) return NAN;
        if (!std::isfinite(input)) return input;
        bool subnormal  = input < 2.2250738585072014e-308;
        double scaled   = subnormal ? 4503599627370496.0 * input : input;
        auto bits       = std::bit_cast<std::uint64_t>(scaled);
        int exponent    = static_cast<int>(bits >> 52) - (subnormal ? 0x432 : 0x3fe);
        double mantissa = std::bit_cast<double>((bits & 0xfffffffffffffull) | 0x3fe0000000000000ull);
        bool lower      = mantissa < .7071067811865476;
        if (lower) mantissa += mantissa;
        double x = mantissa - 1.0, power = static_cast<double>(exponent - static_cast<int>(lower));
        double s = x / (2.0 + x), square = s * s, fourth = square * square, half = .5 * x * x;
        double even = square * (((.14798198605116586 * fourth + .1818357216161805) * fourth + .2857142874366239) * fourth + .6666666666666735);
        double odd  = fourth * ((.15313837699209373 * fourth + .22222198432149784) * fourth + .3999999999940942);
        return .6931471803691238 * power - ((half - (power * 1.9082149292705877e-10 + (even + odd + half) * s)) - x);
    }
    static double arctangent(double input) {
        if (input == 0.0) return input;
        double x  = std::abs(input);
        int range = x <= .66 ? 0 : x <= 2.414213562373095 ? 1 : 2;
        if (range == 1) x = (-1.0 + x) / (x + 1.0);
        else if (range == 2) x = 1.0 / x;
        double square      = x * x;
        double numerator   = (square * ((((-16.157537187333652 - .8750608600031904 * square) * square - 75.00855792314705) * square - 122.88666844901361) * square - 64.85021904942025));
        double denominator = (((((24.858464901423062 + square) * square + 165.02700983169885) * square + 432.88106049129027) * square + 485.3903996359137) * square + 194.5506571482614);
        double value       = (numerator / denominator) * x + x;
        if (range == 1) value = value + .7853981633974483 + 3.061616997868383e-17;
        else if (range == 2) value = (1.5707963267948966 - value) + 6.123233995736766e-17;
        return std::copysign(value, input);
    }
    double arctangent(double y, double x) {
        if (y == 0.0) return std::signbit(x) ? std::copysign(std::numbers::pi, y) : y;
        if (x == 0.0) return std::copysign(1.5707963267948966, y);
        if (std::isinf(x)) {
            if (std::isinf(y)) return std::copysign(x < 0.0 ? 2.356194490192345 : .7853981633974483, y);
            return std::copysign(x < 0.0 ? std::numbers::pi : 0.0, y);
        }
        if (std::isinf(y)) return std::copysign(1.5707963267948966, y);
        double value = arctangent(y / x);
        if (x < 0.0) value += value <= 0.0 ? std::numbers::pi : -std::numbers::pi;
        return value;
    }
    static double arcsine_ratio(double square) {
        double numerator   = (((((3.479331075960212e-05 * square + .0007915349942898145) * square - .04005553450067941) * square + .20121253213486293) * square - .3255658186224009) * square + .16666666666666666) * square;
        double denominator = (((.07703815055590194 * square - .6882839716054533) * square + 2.0209457602335057) * square - 2.403394911734414) * square + 1.0;
        return numerator / denominator;
    }
    double arcsine(double input) {
        auto bits = std::bit_cast<std::uint64_t>(input);
        auto high = static_cast<std::uint32_t>(bits >> 32) & 0x7fffffffu;
        if (high >= 0x3ff00000u) return std::abs(input) == 1.0 ? input * 1.5707963267948966 + 1e-120 : NAN;
        if (high < 0x3fe00000u) {
            if (high - 0x100000u <= 0x3e3fffffu) return input;
            return input + arcsine_ratio(input * input) * input;
        }
        double square = (1.0 - std::abs(input)) * .5, root = std::sqrt(square), ratio = arcsine_ratio(square), value;
        if (high < 0x3fef3333u) {
            double leading    = std::bit_cast<double>(std::bit_cast<std::uint64_t>(root) & 0xffffffff00000000ull);
            double correction = (square - leading * leading) / (root + leading);
            value             = (.7853981633974483 - (leading + leading)) + ((6.123233995736766e-17 - (correction + correction)) - (root + root) * ratio) + .7853981633974483;
        } else {
            value = ratio * root + root;
            value = 1.5707963267948966 - (value + value - 6.123233995736766e-17);
        }
        return std::copysign(value, input);
    }
    double arccosine(double input) {
        auto high = static_cast<std::uint32_t>(std::bit_cast<std::uint64_t>(input) >> 32) & 0x7fffffffu;
        if (high >= 0x3ff00000u) return input == 1.0 ? 0.0 : input == -1.0 ? std::numbers::pi : NAN;
        if (high < 0x3fe00000u) {
            if (high < 0x3c600001u) return 1.5707963267948966;
            return ((6.123233995736766e-17 - arcsine_ratio(input * input) * input) - input) + 1.5707963267948966;
        }
        double square = (input < 0.0 ? input + 1.0 : 1.0 - input) * .5, root = std::sqrt(square), ratio = arcsine_ratio(square);
        if (input < 0.0) {
            double value = 1.5707963267948966 - (ratio * root - 6.123233995736766e-17 + root);
            return value + value;
        }
        double leading    = std::bit_cast<double>(std::bit_cast<std::uint64_t>(root) & 0xffffffff00000000ull);
        double correction = (square - leading * leading) / (root + leading);
        double value      = ratio * root + correction + leading;
        return value + value;
    }
}
