#ifndef PYRO_NODE_RUNTIME_CUH
#define PYRO_NODE_RUNTIME_CUH
#include "asset.cuh"
#include "burst.cuh"
#include "graph.cuh"
#include "particles.cuh"
#include "playback.cuh"
#include "shape_particles.cuh"
#include <loop.cuh>
#include <optional>
#include <solver.cuh>
namespace node {
    struct Timing {
        ::cuda::timed_event begin{::cuda::no_init};
        ::cuda::timed_event end{::cuda::no_init};
        int frame{};
    };
    struct ShapeState {
        std::uint64_t id{};
        pyro::DistanceOp value{};
        double sphere_radius{};
    };
    struct GeometryState {
        std::uint64_t id{};
        std::shared_ptr<const GeometryAsset> asset;
        pyro::Geometry gpu;
        std::vector<std::array<float, 16>> current;
        std::vector<std::array<float, 16>> previous;
        std::array<float, 16> current_import;
        std::array<float, 16> previous_import;
        std::vector<::cuda::std::array<float4, 4>> current_bones;
        std::vector<::cuda::std::array<float4, 4>> previous_bones;
        std::vector<std::array<unsigned int, 2>> vertex_offsets;
        std::vector<std::array<unsigned int, 2>> committed_vertex_offsets;
        std::vector<bool> sampled_vertices;
        std::vector<bool> pending_sampled_vertices;

        GeometryState(std::uint64_t id, std::shared_ptr<const GeometryAsset> asset, pyro::Geometry&& gpu)
            : id(id),
              asset(std::move(asset)),
              gpu(std::move(gpu)) {}
        void capture_history();
    };
    struct Runtime {
        Plan plan;
        Evaluation values;
        std::vector<ShapeState> shapes;
        std::vector<ShapeState> previous_shapes;
        std::vector<std::pair<std::uint64_t, BurstState>> bursts;
        std::uint64_t vector_field_id{};
        std::array<int, 3> vector_field_size{};
        std::shared_ptr<const std::vector<std::byte>> vector_field_data;
        Domain domain;
        std::array<double, 3> previous_position{};
        Appearance appearance;
        Playback playback;
        std::optional<pyro::Loop> loop;
        std::optional<pyro::Solver> solver;
        std::vector<GeometryState> geometries;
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
        bool moving_geometry{};
        double gpu_ms{-1};
        int timed_frame{};
        double timeline_time{};
        bool curves_pending{true};

        explicit Runtime(const Graph& graph);
        Runtime(const Runtime&)            = delete;
        Runtime& operator=(const Runtime&) = delete;
        void apply(const Graph& graph, double time, bool evaluate_parameters = true, bool advance_inputs = false);
        void refresh(const Graph& graph);
        void advance(const Graph& graph, unsigned int steps);
        void collect();
    };
}
#endif
