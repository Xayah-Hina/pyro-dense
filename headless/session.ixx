/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "runtime/domain.hpp"
#include "render/shared_volume.cuh"
export module headless.session;
import std;
import vulkan;
import render.renderer;
export namespace headless {
    struct Session {
        const node::Graph& graph;
        std::unique_ptr<Runtime> runtime;
        std::optional<render::Renderer> renderer;
        explicit Session(const node::Graph& graph, std::optional<vk::Extent2D> extent = {}, bool present = false);
        Session(const Session&)            = delete;
        Session& operator=(const Session&) = delete;
        ~Session();
        bool refresh(bool reset = false);
        std::pair<int, double> advance(unsigned int steps, bool profile = false);
        unsigned int draw(const std::array<float, 4>& viewport, float& distance);

    private:
        std::unique_ptr<render::Interop> interop;
    };
}
