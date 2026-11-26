/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_GRAPH_MODULATION_HPP
#define PYRO_HEADLESS_GRAPH_MODULATION_HPP
#include <array>
#include <cstdint>
#include <functional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
namespace node {
    struct RandomState {
        std::uint64_t state{0x6147d0b53255fcb7ull};
        std::uint64_t increment{3};
        std::uint64_t next();
        double uniform();
        double normal();
    };
    struct Expression {
        Expression(std::string source, std::function<std::array<double, 3>(int)> input, int component, double time, RandomState& random);
        double evaluate();

    private:
        std::string text;
        std::function<std::array<double, 3>(int)> input;
        int component;
        double time;
        RandomState& random;
        std::size_t position{};
        bool failed{};
        void whitespace();
        double call(std::string_view name, std::span<const double> args);
        double primary();
        double binary(int minimum);
    };
}
#endif
