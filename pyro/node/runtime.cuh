/*
 * Last Review: 2026-11-06
 * Last Update: 2026-11-26
 */

#ifndef PYRO_NODE_RUNTIME_CUH
#define PYRO_NODE_RUNTIME_CUH
#include "burst.cuh"
#include "graph.cuh"
#include "shape_particles.cuh"
#include <chrono>
#include <memory>
#include <optional>
#include <solver.cuh>
namespace node {
    struct ParticleTransformState {
        std::uint64_t id{};
        Transform current;
        Transform previous;
        Transform penultimate;
    };
    struct Timing {
        ::cuda::timed_event begin{::cuda::no_init};
        ::cuda::timed_event end{::cuda::no_init};
        std::optional<std::array<::cuda::timed_event, 7>> stages;
        ::cuda::event residual_ready{::cuda::no_init};
        std::unique_ptr<float2, decltype(&cudaFreeHost)> residual{nullptr, cudaFreeHost};
        std::chrono::steady_clock::time_point sampled_at;
        int frame{};
        bool profiled{};
    };
    struct ShapeState {
        std::uint64_t id{};
        pyro::DistanceOp value{};
        double sphere_radius{};
    };
    struct Runtime {
        // ============================================================================
        // Graph Evaluation and Applied Revisions
        // ============================================================================
        Plan plan;
        Evaluation values;
        std::uint64_t simulation_id;
        std::uint64_t reset_revision;
        std::uint64_t simulation_revision{};
        std::uint64_t render_revision{};

        // ============================================================================
        // Simulation State
        // ============================================================================
        Domain domain;
        std::array<double, 3> previous_position;
        bool moving_domain{};
        double timeline_time{};
        double simulation_time{};
        std::optional<pyro::Solver> solver;
        std::array<unsigned char, 16> device_uuid{};

        // ============================================================================
        // Scene Input State
        // ============================================================================
        std::vector<ShapeState> shapes;
        std::vector<ShapeState> previous_shapes;
        bool moving_shapes{};
        std::vector<std::pair<std::uint64_t, BurstState>> bursts;
        std::vector<ShapeParticlesState> shape_particles;
        std::vector<ParticleTransformState> particle_transforms;
        std::vector<int> particle_gradient_modes;
        bool curves_pending{true};

        // ============================================================================
        // Render State and Volume Publication
        // ============================================================================
        Appearance appearance;
        std::array<std::uint64_t, 8> emitter_ids{};
        std::array<std::uint64_t, 8> collider_ids{};
        std::uint64_t publication{};

        // ============================================================================
        // GPU Timing Samples and Statistics
        // ============================================================================
        std::array<Timing, 8> timings;
        double gpu_ms{-1};
        int timed_frame{};
        std::array<double, 6> stage_ms{};
        double stage_step_ms{-1};
        std::chrono::steady_clock::time_point stage_sampled_at;
        int stage_frame{};
        float2 pressure_residual{};

        explicit Runtime(const Graph& graph);
        Runtime(const Runtime&)            = delete;
        Runtime& operator=(const Runtime&) = delete;
        ~Runtime();
        void apply(const Graph& graph, double time, bool evaluate_parameters = true, bool advance_inputs = false);
        void refresh(const Graph& graph);
        void advance(const Graph& graph, unsigned int steps, bool profile_stages = false);
        void collect();

    private:
        void update_scene(const Graph& graph, bool topology_changed, bool advance_inputs);
    };
}
#endif
