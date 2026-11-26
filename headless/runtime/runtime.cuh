/*
 * Last Review: 2026-11-06
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_RUNTIME_RUNTIME_CUH
#define PYRO_HEADLESS_RUNTIME_RUNTIME_CUH
#include "domain.hpp"
#include "graph/evaluation.hpp"
#include "render/scene.hpp"
#include "scene_inputs.cuh"
#include "volume_process.cuh"
#include <chrono>
#include <filesystem>
#include <memory>
#include <optional>
namespace headless {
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
    struct Runtime {
        // ============================================================================
        // Graph Evaluation and Applied Revisions
        // ============================================================================
        bool prepare_appearance;
        node::Plan plan;
        node::Evaluation values;
        std::uint64_t simulation_id;
        std::uint64_t reset_revision;
        std::uint64_t render_revision{};

        // ============================================================================
        // Simulation State
        // ============================================================================
        Domain domain;
        double timeline_time{};
        double simulation_time{};
        pyro::Solver solver;
        std::array<unsigned char, 16> device_uuid{};

        // ============================================================================
        // Scene Input State
        // ============================================================================
        SceneInputs inputs;

        // ============================================================================
        // Render State and Volume Publication
        // ============================================================================
        VolumeProcess volume;
        render::Appearance appearance;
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

        Runtime(const node::Graph& graph, node::Plan compiled, bool prepare_appearance);
        Runtime(const Runtime&)            = delete;
        Runtime& operator=(const Runtime&) = delete;
        ~Runtime();
        void refresh(const node::Graph& graph, std::optional<node::Plan> compiled);
        void advance(const node::Graph& graph, unsigned int steps, bool profile_stages = false);
        bool collect();
        void write_fields(const std::filesystem::path& directory, double stream_ms, double wall_ms);

    private:
        void update_appearance(const node::Graph& graph);
    };
}
#endif
