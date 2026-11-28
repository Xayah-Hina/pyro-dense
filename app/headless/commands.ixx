/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <scene/scene.hpp>
export module headless.commands;
import std;
import runtime.playback;
export namespace headless {
    struct SimulateCommand {
        unsigned int frames{1200};
        void run(runtime::Playback& playback, const std::filesystem::path& output) const;
    };
    struct RenderCommand {
        std::optional<unsigned int> width, height;
        unsigned int start_frame{}, end_frame{}, frame_step{1};
        bool linear_output{};
        void run(runtime::Playback& playback, const std::filesystem::path& output) const;
    };
}
