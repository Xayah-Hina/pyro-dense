/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include "simulation.cuh"
#include <pxr/usd/usdGeom/xformCache.h>
export module runtime.playback;
import std;
import scene.document;
import scene.stage_reader;

export namespace runtime {
    struct Playback {
        scene::StageReader reader;
        std::optional<Simulation> simulation;
        std::uint64_t step{};

        explicit Playback(const scene::Document& document) : reader(document) {
            if (auto initial = reader.read_simulation()) simulation.emplace(std::move(*initial));
        }

        void advance(unsigned int steps) {
            const double timestep = simulation->scene.domain.timestep;
            if (reader.simulation_animated) {
                for (unsigned int i = 0; i < steps; ++i) {
                    reader.set_time(++step * timestep);
                    simulation->apply_sample(*reader.read_simulation());
                    simulation->advance(1);
                }
            } else {
                step += steps;
                reader.set_time(step * timestep);
                simulation->advance(steps);
            }
        }
    };
}
