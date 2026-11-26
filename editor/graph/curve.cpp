/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "curve.hpp"
#include "math.hpp"
#include <algorithm>
#include <cmath>
#include <numbers>
namespace node {
    void Curve::update_handles() {
        if (this->keys.size() < 2) return;
        for (std::size_t i = 0; i < this->keys.size(); ++i) {
            auto& key = this->keys[i];
            if ((key.handle_mode & ~1) != 2) continue;
            if (i == 0 || i == this->keys.size() - 1) {
                double interval  = i == 0 ? this->keys[1].position - key.position : key.position - this->keys[i - 1].position;
                double length    = std::min(interval * .5, 3.0);
                key.left.offset  = {-length, 0};
                key.right.offset = {length, 0};
            } else {
                const auto& previous = this->keys[i - 1];
                const auto& next     = this->keys[i + 1];
                double interval      = std::max(std::abs(next.position - previous.position) * .5, .001);
                double left_ratio    = std::min(std::abs(previous.position - key.position) / interval, 1.0);
                double right_ratio   = std::min(std::abs(key.position - next.position) / interval, 1.0);
                double left_length   = std::min(interval * .5 * std::sqrt(left_ratio), 3.0);
                double right_length  = std::min(interval * .5 * std::sqrt(right_ratio), 3.0);
                key.left.offset      = {-left_length, (previous.value - key.value) * .5 * std::sqrt(left_ratio)};
                key.right.offset     = {right_length, (key.value - next.value) * -.5 * std::sqrt(right_ratio)};
                if (key.handle_mode == 2) {
                    double slope        = (key.right.offset[1] / right_length - key.left.offset[1] / left_length) * .5;
                    key.left.offset[1]  = -left_length * slope;
                    key.right.offset[1] = slope * right_length;
                }
            }
        }
    }
    double Curve::sample(double position, int repetition) const {
        if (this->keys.empty()) return 0.0;
        if (this->keys.size() == 1 || position < this->keys.front().position) return this->keys.front().value;
        if (repetition != 0) {
            double interval  = this->keys.back().position - this->keys.front().position;
            double period    = std::abs(repetition == 2 ? interval + interval : interval);
            double offset    = std::abs(position - this->keys.front().position);
            double remainder = offset - std::round(offset / period) * period;
            if (remainder < 0.0) remainder += period;
            remainder = std::copysign(remainder, position - this->keys.front().position);
            if (repetition == 2 && interval < remainder) remainder = (interval + interval) - remainder;
            position = this->keys.front().position + remainder;
        }
        if (position <= this->keys.front().position) return this->keys.front().value;
        if (position >= this->keys.back().position) return this->keys.back().value;
        auto upper        = std::lower_bound(this->keys.begin(), this->keys.end(), position, [](const auto& key, double x) { return key.position < x; });
        const auto& left  = *(upper - 1);
        const auto& right = *upper;
        double t          = (position - left.position) / (right.position - left.position);
        switch (left.right.interpolation) {
        case 0:
            {
                constexpr double epsilon = .001;
                double interval          = right.position - left.position;
                if (std::abs(interval) < epsilon) return left.value;
                double x = (1.0 - t) * left.position + t * right.position;
                if (x - left.position < epsilon) return left.value;
                if (right.position - x < epsilon) return right.value;
                double x1      = left.right.offset[0] + left.position;
                double y1      = left.right.offset[1] + left.value;
                double x2      = right.left.offset[0] + right.position;
                double y2      = right.left.offset[1] + right.value;
                double inverse = 1.0 / std::abs(interval);
                if (std::abs(left.value - right.value) * inverse < epsilon && std::abs(y1 - y2) * inverse < epsilon && inverse * std::abs(y2 - right.value) < epsilon) return t * right.value + (1.0 - t) * left.value;
                double length1 = std::abs(left.position - x1), length2 = std::abs(right.position - x2);
                if (length1 + length2 != 0.0) {
                    if (interval < length1) {
                        double dx = left.position - x1, dy = left.value - y1;
                        x1 = left.position - (interval / length1) * dx;
                        y1 = left.value - (interval / length1) * dy;
                    }
                    if (interval < length2) {
                        x2 = right.position - (right.position - x2) * (interval / length2);
                        y2 = right.value - (right.value - y2) * (interval / length2);
                    }
                }
                double a = interval + (x1 - x2) * 3.0;
                double b = ((left.position - (x1 + x1)) + x2) * 3.0;
                double c = (x1 - left.position) * 3.0;
                double d = left.position - x;
                std::array<double, 3> roots{};
                int count   = 0;
                auto append = [&](double root) {
                    if (root >= -1e-6 && root <= 1.000001) roots[count++] = root;
                };
                if (std::abs(a) >= 1e-6) {
                    double cb = c / a, bb = b / a;
                    double shift        = (1.0 / 3.0) * bb;
                    double q            = (cb * (1.0 / 3.0)) - shift * shift;
                    double r            = (((shift + shift) * shift * shift - shift * cb) + d / a) * .5;
                    double q3           = q * q * q;
                    double discriminant = r * r + q3;
                    if (std::abs(discriminant) > 1e-6) {
                        if (discriminant <= 0.0) {
                            double angle  = arccosine(-r / std::sqrt(-q3));
                            double radius = std::sqrt(-q);
                            double cosine = std::cos(angle * (1.0 / 3.0));
                            double sine   = std::sqrt(3.0 - cosine * 3.0 * cosine);
                            append((radius + radius) * cosine - shift);
                            append((cosine + sine) * -radius - shift);
                            append((cosine - sine) * -radius - shift);
                        } else {
                            double u = std::sqrt(discriminant) - r;
                            double v = -r - std::sqrt(discriminant);
                            u        = u == 0.0 ? 0.0 : std::copysign(std::pow(std::abs(u), 1.0 / 3.0), u);
                            v        = v == 0.0 ? 0.0 : std::copysign(std::pow(std::abs(v), 1.0 / 3.0), v);
                            append((u + v) - shift);
                        }
                    } else {
                        double cube = r == 0.0 ? 0.0 : std::copysign(std::pow(std::abs(r), 1.0 / 3.0), -r);
                        append((cube + cube) - shift);
                        append(-cube - shift);
                    }
                } else if (std::abs(b) >= 1e-6) {
                    double discriminant = d * -4.0 * b + c * c;
                    if (std::abs(discriminant) <= 1e-6) append(-c / (b + b));
                    if (count == 0 && discriminant > 0.0) {
                        append((-c - std::sqrt(discriminant)) / (b + b));
                        append((std::sqrt(discriminant) - c) / (b + b));
                    }
                } else if (std::abs(c) >= 1e-6) append(-d / c);
                else if (std::abs(d) <= 1e-6) append(0.0);
                if (count == 0) return 0.0;
                double u         = roots[0];
                double square    = u * u;
                double linear    = (y1 - left.value) * 3.0 * u + left.value;
                double quadratic = ((left.value - (y1 + y1)) + y2) * 3.0 * square + linear;
                return square * u * ((y1 - y2) * 3.0 + (right.value - left.value)) + quadratic;
            }
        case 1:
            {
                auto index         = static_cast<std::size_t>(upper - this->keys.begin()) - 1;
                double before      = index > 0 ? this->keys[index - 1].value : left.value;
                double after       = index + 2 < this->keys.size() ? this->keys[index + 2].value : right.value;
                double coefficient = ((after - right.value) - before) + left.value;
                double square      = t * t;
                double quadratic   = ((before - left.value) - coefficient) * square + (coefficient * t) * square;
                return (right.value - before) * t + quadratic + left.value;
            }
        case 2: return t * right.value + (1.0 - t) * left.value;
        default: return left.value;
        }
    }
    std::array<float, 256> Curve::samples() const {
        std::array<float, 256> samples;
        for (int i = 0; i < 256; ++i) samples[i] = static_cast<float>(this->sample(static_cast<double>(i) / 255.0));
        return samples;
    }
    std::array<float, 256> Curve::bake(int mode) const {
        std::vector<std::array<double, 2>> points;
        if (this->keys.empty()) points = {{0, 0}, {1, 1}};
        else
            for (const auto& key : this->keys) points.push_back({key.position, key.value});
        std::stable_sort(points.begin(), points.end(), [](const auto& a, const auto& b) { return a[0] < b[0]; });
        std::array<float, 256> result;
        int first = static_cast<int>(std::floor(points.front()[0] * 255.0));
        int last  = static_cast<int>(std::ceil(points.back()[0] * 255.0));
        for (int i = 0; i <= first; ++i) result[i] = static_cast<float>(points.front()[1]);
        for (std::size_t segment = 0; segment + 1 < points.size(); ++segment) {
            int begin       = std::max(first + 1, static_cast<int>(std::ceil(points[segment][0] * 255.0)));
            int end         = std::min(last - 1, static_cast<int>(std::floor(points[segment + 1][0] * 255.0)));
            double previous = points[segment == 0 ? 0 : segment - 1][1];
            double current = points[segment][1], next = points[segment + 1][1];
            double after = points[std::min(segment + 2, points.size() - 1)][1];
            for (int index = begin; index <= end; ++index) {
                double t     = (static_cast<double>(index) / 255.0 - points[segment][0]) / (points[segment + 1][0] - points[segment][0]);
                double value = current;
                if (mode == 1) value = current * (1.0 - t) + next * t;
                else if (mode == 2) {
                    double weight = (1.0 - std::cos(t * std::numbers::pi)) * .5;
                    value         = current * (1.0 - weight) + next * weight;
                } else if (mode == 3) {
                    double half_previous = previous * -.5;
                    value                = current + ((next * .5 + half_previous) * t + (((next + next + current * -2.5 + previous) - after * .5) * t) * t + (((((current * 1.5 + half_previous) - next * 1.5) + after * .5) * t) * t) * t);
                }
                result[index] = static_cast<float>(value);
            }
        }
        for (int i = last; i < 256; ++i) result[i] = static_cast<float>(points.back()[1]);
        return result;
    }
}
