/*
 * Last Review: 2026-11-29
 * Last Update: 2026-11-29
 */

#include <simulation/simulation.cuh>
#include <pxr/usd/usd/stage.h>
#include <pxr/usd/usdGeom/xformCache.h>
import std;
import scene.document;
import runtime.playback;
import render.device;
import render.renderer;
import render.volume_view;
import headless.image_writer;

namespace headless {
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

    void SimulateCommand::run(runtime::Playback& playback, const std::filesystem::path& output) const {
        auto& simulation = *playback.simulation;
        auto& core = simulation.solver;
        core.stream.sync();

        // ============================================================================
        // Run and Time the Requested Steps
        // ============================================================================
        ::cuda::timed_event first(core.device), last(core.device);
        auto begin = std::chrono::steady_clock::now();
        first.record(core.stream);
        playback.advance(frames);
        last.record(core.stream);
        core.stream.sync();
        auto wall_ms   = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begin).count();
        auto stream_ms = static_cast<double>((last - first).count()) * 1e-6;

        // ============================================================================
        // Export and Report the Final State
        // ============================================================================
        if (!output.empty()) {
            std::filesystem::create_directories(output);
            auto write = [&](auto field, std::string_view name) {
                auto data = simulation.read_field(field.surface);
                std::ofstream file;
                file.exceptions(std::ios::badbit | std::ios::failbit);
                file.open(output / name, std::ios::binary);
                file.write(reinterpret_cast<const char*>(data.data()), data.size());
            };

            simulation.volume.process(core);
            write(core.grid.state.velocity, "velocity.rgba16f");
            write(core.grid.state.scalars, "scalars.rgba16f");
            write(core.pressure.levels[0].solution, "pressure.r16f");
            write(core.pressure.levels[0].obstacles, "obstacles.r8ui");
            write(core.config.upscale > 1 ? core.grid.upscaled_scalars[1] : core.grid.next.scalars, "output.rgba16f");

            // ============================================================================
            // Publish Live Particles as a World-Space USD Points Snapshot
            // ============================================================================
            if (core.particles.enabled) scene::Document::write_points(output / "particles.usda", simulation.read_particles());

            std::ofstream state(output / "state.txt");
            state.precision(17);
            state << "size=" << core.grid.size.x << ',' << core.grid.size.y << ',' << core.grid.size.z << "\nupscale=" << core.config.upscale << "\nframe=" << core.frame << "\ntime=" << core.time << "\ntimeline_step=" << playback.step << "\ntimeline_seconds=" << playback.step * simulation.scene.domain.timestep << "\nvoxel_size=" << simulation.scene.domain.voxel_size << "\nstream_ms=" << stream_ms << "\nwall_ms=" << wall_ms << '\n';
        }
        std::println("frame={} time={} timeline_step={} timeline_seconds={} stream_ms={} wall_ms={}", core.frame, core.time, playback.step, playback.step * simulation.scene.domain.timestep, stream_ms, wall_ms);
    }

    void RenderCommand::run(runtime::Playback& playback, const std::filesystem::path& output) const {
        // ============================================================================
        // Initialize Frame Output
        // ============================================================================
        std::filesystem::create_directories(output);
        std::ofstream statistics;
        statistics.exceptions(std::ios::badbit | std::ios::failbit);
        statistics.open(output / "frames.csv");
        statistics << "output_frame,simulation_frame,simulation_seconds,timeline_seconds,width,height,simulation_timed_frame,simulation_step_gpu_ms,render_gpu_ms,render_wait_readback_ms,png_ms,hdr_write_ms\n";
        auto& simulation = *playback.simulation;
        const auto& settings = playback.reader.read_render_settings();
        const auto image_width = width.value_or(settings.resolution[0]);
        const auto image_height = height.value_or(settings.resolution[1]);
        render::Device gpu(false, simulation.solver.device.get());
        render::VolumeView view(gpu, simulation, settings, image_width, image_height);
        auto& renderer = view.renderer;
        ImageWriter writer(gpu, renderer.extent);

        // ============================================================================
        // Advance the Timeline and Write Selected Frames
        // ============================================================================
        ::cuda::timed_event first(simulation.solver.device), last(simulation.solver.device);
        std::uint64_t advanced = 0, written = 0;
        auto begin = std::chrono::steady_clock::now();
        for (std::uint64_t frame = start_frame; frame <= end_frame; frame += frame_step) {
            auto steps = static_cast<unsigned int>(frame - advanced);
            first.record(simulation.solver.stream);
            playback.advance(steps);
            last.record(simulation.solver.stream);
            advanced         = frame;
            auto previous_ms = renderer.total_gpu_ms;
            const auto rendered = view.draw(playback.reader.read_render_settings(), playback.step, true);
            const auto pixel_aspect = static_cast<float>(settings.aperture_policy == scene::AperturePolicy::adjust_pixel_aspect ?
                settings.camera.half_aperture[0] * image_height / (settings.camera.half_aperture[1] * image_width) : settings.pixel_aspect);
            writer.write(rendered, output / std::format("frame_{:06}.png", frame), false, pixel_aspect);
            auto readback_ms    = writer.readback_ms;
            auto png_ms         = writer.encode_ms;
            double hdr_write_ms = 0;
            if (linear_output) {
                writer.write(rendered, output / std::format("frame_{:06}.exr", frame), true, pixel_aspect);
                readback_ms += writer.readback_ms;
                hdr_write_ms = writer.encode_ms;
            }
            renderer.collect();
            last.sync();
            double step_ms = steps ? static_cast<double>((last - first).count()) * 1e-6 / steps : 0.0;
            statistics << std::format("{},{},{:.9f},{:.9f},{},{},{},{:.6f},{:.6f},{:.6f},{:.6f},{:.6f}\n", frame, simulation.solver.frame, simulation.solver.time, playback.step * simulation.scene.domain.timestep, image_width, image_height, simulation.solver.frame, step_ms, renderer.total_gpu_ms - previous_ms, readback_ms, png_ms, hdr_write_ms);
            ++written;
        }
        renderer.wait();
        auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count();
        std::println("status=complete frames={} width={} height={} output={} wall_seconds={:.6f} render_gpu_ms_per_frame={:.6f}", written, image_width, image_height, std::filesystem::absolute(output).string(), seconds, written ? renderer.total_gpu_ms / written : 0);
    }
}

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

        // ============================================================================
        // Parse Command Options
        // ============================================================================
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

        // ============================================================================
        // Execute the Selected Command
        // ============================================================================
        scene::Document document(input);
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
