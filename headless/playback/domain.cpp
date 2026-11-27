/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "domain.hpp"
#include "graph/evaluation.hpp"
#include <algorithm>

namespace headless {
    Domain Domain::from_graph(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values) {
        Domain domain;
        auto index          = plan.simulation;
        auto read           = [&](std::string_view key) -> const node::Value& { return values.parameters[index][graph.nodes[index].parameter_index(key)]; };
        auto requested_size = std::get<std::array<int, 4>>(read("grid_size"));
        for (int c = 0; c < 3; ++c) domain.size[c] = (static_cast<unsigned int>(requested_size[c]) + 31u) / 32u * 32u;

        domain.pressure_levels = 3;
        for (int depth = 4; depth >= 3; --depth) {
            unsigned int divisor = 1u << (depth + 3);
            if (std::ranges::any_of(domain.size, [=](unsigned int value) { return value < divisor || value % divisor != 0; })) continue;
            std::uint64_t coarse_voxels = 1;
            for (auto value : domain.size) coarse_voxels *= value >> depth;
            if (coarse_voxels >= 16384) {
                domain.pressure_levels = depth + 1;
                break;
            }
        }

        domain.upscale    = std::get<int>(read("upscale"));
        domain.timestep   = 1.0 / std::get<double>(read("simulation_fps"));
        domain.voxel_size = std::get<double>(read("voxel_size"));
        domain.update_minimum(graph, plan, values, values.evaluate_transform(graph, index).position);
        return domain;
    }
    void Domain::update_minimum(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, std::array<double, 3> position) {
        minimum = position;
        constexpr std::string_view axes[]{"zero_position_x", "zero_position_y", "zero_position_z"};
        for (int c = 0; c < 3; ++c) minimum[c] -= static_cast<double>(std::get<int>(values.parameters[plan.simulation][graph.nodes[plan.simulation].parameter_index(axes[c])])) * .5 * static_cast<double>(size[c]) * voxel_size;
    }
}
