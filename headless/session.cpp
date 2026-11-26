/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "render/interop.cuh"
#include "runtime/runtime.cuh"
module headless.session;
import std;
import vulkan;
import render.renderer;
namespace headless {
    Session::Session(const node::Graph& graph, std::optional<vk::Extent2D> extent, bool present)
        : graph(graph),
          runtime(std::make_unique<Runtime>(graph, graph.compile(), extent.has_value())) {
        if (extent) {
            renderer.emplace(extent->width, extent->height, runtime->device_uuid, runtime->domain, runtime->appearance.has_particle_input, present);
            interop = std::make_unique<render::Interop>(runtime->solver.grid, runtime->solver.stream, runtime->solver.pool, renderer->export_volume());
        }
    }
    Session::~Session() {
        if (renderer) renderer->wait();
    }
    bool Session::refresh(bool reset) {
        // ============================================================================
        // Decide Whether the Simulation Allocation Can Be Reused
        // ============================================================================
        std::optional<node::Plan> compiled;
        reset |= runtime->reset_revision != graph.reset_revision;
        if (reset || runtime->plan.topology_revision != graph.topology_revision) {
            auto& plan = compiled.emplace(graph.compile());
            node::Evaluation values(graph, plan, 0.0, false);
            reset |= graph.nodes[plan.simulation].id != runtime->simulation_id || !runtime->domain.same_allocation(Domain::from_graph(graph, plan, values));
        }
        if (!reset) {
            runtime->refresh(graph, std::move(compiled));
            if (!renderer || renderer->shared_particle_light == runtime->appearance.has_particle_input) return false;
        }

        // ============================================================================
        // Release Shared Volumes Before Replacing Their CUDA or Vulkan Resources
        // ============================================================================
        if (renderer) renderer->wait();
        interop.reset();
        if (reset) {
            runtime.reset();
            runtime = std::make_unique<Runtime>(graph, std::move(*compiled), renderer.has_value());
        }
        if (renderer) {
            try {
                renderer->set_domain(runtime->domain, runtime->appearance.has_particle_input);
                interop = std::make_unique<render::Interop>(runtime->solver.grid, runtime->solver.stream, runtime->solver.pool, renderer->export_volume());
            } catch (...) {
                runtime.reset();
                throw;
            }
        }
        return reset;
    }
    std::pair<int, double> Session::advance(unsigned int steps, bool profile) {
        refresh();
        if (interop) interop->wait_for_render(renderer->render_serial);
        runtime->advance(graph, steps, profile);
        return {runtime->solver.frame, runtime->solver.time};
    }
    unsigned int Session::draw(const std::array<float, 4>& viewport, float& distance) { return renderer->draw_frame(*runtime, *interop, viewport, distance); }
}
