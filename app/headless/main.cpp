/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#include <simulation/simulation.cuh>
#include <pxr/usd/usdGeom/xformCache.h>
import std;
import scene.document;
import headless.commands;
import runtime.playback;

int wmain(int argc, wchar_t** argv) {
    try {
        if (argc < 2 || std::filesystem::path(argv[1]) == "--help") {
            std::println("pyro_headless simulate [--scene FILE.usda] [--frames N] [--output DIRECTORY]\n"
                         "pyro_headless export-usd FILE.usda [--scene SOURCE.usda]\n"
                         "pyro_headless render [--scene FILE.usda] [--output DIRECTORY] [--width N] [--height N]\n"
                         "  [--start-frame N] [--end-frame N] [--frame-step N] [--hdr 0|1]\n"
                         "Frame 0 is the initial state. Frame-step skips output only. --hdr 1 also writes scene-linear OpenEXR.");
            return argc < 2 ? 1 : 0;
        }
        std::filesystem::path command(argv[1]);
        bool exporting = command == "export-usd";
        if (exporting && argc < 3) throw std::runtime_error("Expected an output .usda path");
        std::filesystem::path input = PYRO_DEFAULT_SCENE;
        bool simulating = command == "simulate";
        headless::SimulateCommand simulate;
        headless::RenderCommand render;
        if (!exporting && !simulating && command != "render") throw std::runtime_error("Unknown command");
        std::filesystem::path output = simulating ? "" : "frames";
        for (int i = exporting ? 3 : 2; i < argc; ++i) {
            std::filesystem::path option(argv[i]);
            if (++i == argc) throw std::runtime_error("Missing value for " + option.string());
            std::filesystem::path value(argv[i]);
            if (option == "--scene") input = value;
            else if (exporting) throw std::runtime_error("Unknown export option: " + option.string());
            else if (option == "--output") output = value;
            else if (simulating && option == "--frames") simulate.frames = std::stoul(value.string());
            else if (!simulating && option == "--width") render.width = std::stoul(value.string());
            else if (!simulating && option == "--height") render.height = std::stoul(value.string());
            else if (!simulating && option == "--start-frame") render.start_frame = std::stoul(value.string());
            else if (!simulating && option == "--end-frame") render.end_frame = std::stoul(value.string());
            else if (!simulating && option == "--frame-step") {
                const auto stride = value.string();
                auto [end, error] = std::from_chars(stride.data(), stride.data() + stride.size(), render.frame_step);
                if (error != std::errc{} || end != stride.data() + stride.size() || !render.frame_step) throw std::runtime_error("--frame-step requires a positive integer");
            }
            else if (!simulating && option == "--hdr") render.linear_output = std::stoul(value.string()) != 0;
            else throw std::runtime_error("Unknown option: " + option.string());
        }
        auto document = scene::Document::open(input);
        if (exporting) {
            document.save_as(argv[2]);
            return 0;
        }
        runtime::Playback playback(document);
        if (!playback.simulation) throw std::runtime_error("Simulation requires a Pyro domain with pyro:resolution");
        if (simulating) simulate.run(playback, output);
        else render.run(playback, output);
        return 0;
    } catch (const std::exception& error) {
        std::println(stderr, "{}", error.what());
        return 1;
    }
}
