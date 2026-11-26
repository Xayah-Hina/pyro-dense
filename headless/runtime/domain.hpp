/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_RUNTIME_DOMAIN_HPP
#define PYRO_HEADLESS_RUNTIME_DOMAIN_HPP
#include <array>
namespace node {
    struct Graph;
    struct Plan;
    struct Evaluation;
}
namespace headless {
    struct Runtime;
    struct Domain {
        std::array<unsigned int, 3> size;
        int pressure_levels;
        int upscale;
        double timestep;
        double voxel_size;
        std::array<double, 3> minimum;
        static Domain from_graph(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values);
        void update_minimum(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, std::array<double, 3> position);
        bool same_allocation(const Domain& other) const { return size == other.size && pressure_levels == other.pressure_levels && upscale == other.upscale && voxel_size == other.voxel_size; }
    };
}
#endif
