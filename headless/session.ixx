/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "playback/playback.cuh"
#include "render/interop.cuh"
#include "render/scene.hpp"
#include "volume_process.cuh"
export module headless.session;
import std;
import vulkan;
import render.renderer;
export namespace headless {
    struct Session {
        const node::Graph& graph;
        Playback playback;
        std::unique_ptr<pyro::Solver> solver;
        std::unique_ptr<VolumeProcess> volume;
        std::optional<render::Renderer> renderer;
        std::uint64_t publication{};
        std::uint64_t render_revision{};

        double gpu_ms{-1};
        int timed_frame{};
        std::array<double, 6> stage_ms{};
        double stage_step_ms{-1};
        std::chrono::steady_clock::time_point stage_sampled_at;
        int stage_frame{};
        float2 pressure_residual{};

        explicit Session(const node::Graph& graph, std::optional<vk::Extent2D> extent = {}, bool present = false);
        Session(const Session&)            = delete;
        Session& operator=(const Session&) = delete;
        ~Session();
        bool refresh(bool reset = false);
        std::pair<int, double> advance(unsigned int steps, bool profile = false);
        bool collect();
        unsigned int draw(const std::array<float, 4>& viewport, float& distance);

    private:
        struct Timing {
            ::cuda::timed_event begin{::cuda::no_init};
            ::cuda::timed_event end{::cuda::no_init};
            std::optional<std::array<::cuda::timed_event, 7>> stages;
            ::cuda::event residual_ready{::cuda::no_init};
            std::unique_ptr<float2, decltype(&cudaFreeHost)> residual{nullptr, cudaFreeHost};
            std::chrono::steady_clock::time_point sampled_at;
            int frame{};
            bool profiled{};

            void start(pyro::Solver& solver, bool profile);
            void finish(pyro::Solver& solver);
        };
        std::array<Timing, 8> timings;
        std::unique_ptr<render::Interop> interop;

        void initialize();
        render::Appearance build_appearance() const;
    };
}
