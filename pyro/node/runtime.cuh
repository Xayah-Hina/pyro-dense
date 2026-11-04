#ifndef PYRO_NODE_RUNTIME_CUH
#define PYRO_NODE_RUNTIME_CUH
#include "burst.cuh"
#include "graph.cuh"
#include "shape_particles.cuh"
#include <chrono>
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
        Plan plan;
        Evaluation values;
        std::vector<ShapeState> shapes;
        std::vector<ShapeState> previous_shapes;
        std::vector<std::pair<std::uint64_t, BurstState>> bursts;
        Domain domain;
        std::array<double, 3> previous_position{};
        Appearance appearance;
        std::array<std::uint64_t, 8> emitter_ids{};
        std::array<std::uint64_t, 8> collider_ids{};
        std::optional<pyro::Solver> solver;
        std::vector<ParticleTransformState> particle_transforms;
        std::vector<ShapeParticlesState> shape_particles;
        std::vector<int> particle_gradient_modes;
        std::array<Timing, 8> timings;
        std::array<unsigned char, 16> device_uuid{};
        std::uint64_t simulation_revision{};
        std::uint64_t render_revision{};
        std::uint64_t reset_revision{};
        std::uint64_t publication{};
        std::uint64_t simulation_id{};
        bool moving_shapes{};
        bool moving_domain{};
        double gpu_ms{-1};
        int timed_frame{};
        std::array<double, 6> stage_ms{};
        double stage_step_ms{-1};
        std::chrono::steady_clock::time_point stage_sampled_at;
        int stage_frame{};
        double timeline_time{};
        double simulation_time{};
        bool curves_pending{true};

        explicit Runtime(const Graph& graph);
        Runtime(const Runtime&)            = delete;
        Runtime& operator=(const Runtime&) = delete;
        void apply(const Graph& graph, double time, bool evaluate_parameters = true, bool advance_inputs = false);
        void refresh(const Graph& graph);
        void advance(const Graph& graph, unsigned int steps, bool profile_stages = false);
        void collect();
    };
}
#endif
