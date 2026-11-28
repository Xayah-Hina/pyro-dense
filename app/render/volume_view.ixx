/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include "interop.cuh"
#include <simulation/simulation.cuh>
export module render.volume_view;
import std;
import render.renderer;

export namespace render {
    struct VolumeView {
        Renderer renderer;

        VolumeView(Device& gpu, runtime::Simulation& simulation, const scene::RenderSettings& settings, unsigned int width, unsigned int height);
        ~VolumeView();
        RenderedFrame draw(const scene::RenderSettings& settings, std::uint64_t timeline_step, bool full_frame = false);

    private:
        runtime::Simulation& simulation;
        Interop interop;

        static Appearance make_appearance(const scene::RenderSettings& settings, const runtime::Simulation& simulation);
    };
}
