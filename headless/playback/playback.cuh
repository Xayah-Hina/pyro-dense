/*
 * Last Review: 2026-11-27
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_PLAYBACK_CUH
#define PYRO_HEADLESS_PLAYBACK_CUH
#include "particle_sources.cuh"
#include "shape_inputs.cuh"
#include <solver.cuh>

namespace headless {
    enum struct InputPhase { initialize, refresh, advance };
    struct Playback {
        node::Plan plan;
        node::Evaluation values;
        Domain domain;
        double timeline_time{};
        double simulation_time{};
        std::uint64_t simulation_id;
        std::uint64_t reset_revision;
        std::uint64_t simulation_revision{};

        ShapeInputs shapes;
        ParticleSources particle_sources;
        std::vector<std::size_t> force_nodes;
        std::vector<std::uint64_t> vorticle_ids;
        std::array<std::size_t, 8> emitter_nodes{};
        std::array<std::size_t, 8> collider_nodes{};

        Playback(const node::Graph& graph, node::Plan compiled);
        pyro::Config solver_config(const node::Graph& graph) const;
        void advance_timeline(const node::Graph& graph);
        void apply_inputs(const node::Graph& graph, pyro::Solver& solver, InputPhase phase, std::vector<pyro::DistanceOp>& output_masks);
        void commit_pose(const node::Graph& graph);
        void commit_step(const node::Graph& graph, pyro::Solver& solver, std::span<pyro::DistanceOp> output_masks);

    private:
        std::array<double, 3> previous_domain_position;
        float3 advection_offset{};

        template <typename T>
        static void compile_parameter(T& target, const node::Value& value, std::string_view key, double timestep, double voxel_size);
        void append_force(const node::Graph& graph, pyro::Scene& scene, bool preview_bursts, std::size_t index, std::size_t parent);
    };
}
#endif
