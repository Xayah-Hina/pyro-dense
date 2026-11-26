/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_RUNTIME_SCENE_INPUTS_CUH
#define PYRO_HEADLESS_RUNTIME_SCENE_INPUTS_CUH
#include "particle_sources.cuh"
#include "shape_inputs.cuh"
#include <solver.cuh>

namespace headless {
    struct Runtime;
    enum struct InputPhase { initialize, refresh, advance };
    struct SceneInputs {
        std::array<double, 3> previous_position{};
        bool moving_domain{};
        std::uint64_t simulation_revision{};
        ShapeInputs shapes;
        ParticleSources particle_sources;

        std::vector<std::size_t> force_nodes;
        std::vector<std::uint64_t> vorticle_ids;
        std::array<std::uint64_t, 8> emitter_ids{};
        std::array<std::uint64_t, 8> collider_ids{};

        static pyro::Config solver_config(const node::Node& item, std::span<const node::Value> values, double voxel_size);
        void update(const node::Graph& graph, Runtime& runtime, bool topology_changed, InputPhase phase);

    private:
        template <typename T>
        static void compile_parameter(T& target, const node::Value& value, std::string_view key, double timestep, double voxel_size);
        void append_force(const node::Graph& graph, Runtime& runtime, InputPhase phase, std::size_t index, std::size_t parent);
    };
}
#endif
