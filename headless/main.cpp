/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "playback/playback.cuh"
#include "volume_process.cuh"
#include <objbase.h>
import std;
import vulkan;
import headless.scene_file;
import headless.session;
import render.renderer;
import render.image_output;
namespace {
    struct RenderCommand {
        unsigned int width{1280}, height{720};
        unsigned int start_frame{}, end_frame{}, frame_step{1};
        std::string camera;
        bool linear_output{};
        void run(const std::filesystem::path& scene, const std::filesystem::path& output) const;
    };
    struct SimulateCommand {
        unsigned int frames{1200};
        void run(const std::filesystem::path& scene, const std::filesystem::path& output) const;
    };
    void RenderCommand::run(const std::filesystem::path& scene, const std::filesystem::path& output) const {
        auto graph = node::SceneFile::load(scene);
        if (!camera.empty()) {
            auto selected = std::ranges::find_if(graph.nodes, [&](const auto& item) { return item.kind == node::Kind::camera && item.name == camera; });
            if (selected == graph.nodes.end()) throw std::runtime_error("Camera node not found: " + camera);
            graph.connect({.source = selected->id, .target = graph.output, .port = node::Port::camera});
        }

        // ============================================================================
        // Initialize Frame Output
        // ============================================================================
        std::filesystem::create_directories(output);
        std::ofstream statistics;
        statistics.exceptions(std::ios::badbit | std::ios::failbit);
        statistics.open(output / "frames.csv");
        statistics << "output_frame,simulation_frame,simulation_seconds,timeline_seconds,width,height,simulation_timed_frame,simulation_step_gpu_ms,render_gpu_ms,render_wait_readback_ms,png_ms,hdr_write_ms\n";
        headless::Session session(graph, vk::Extent2D{width, height});
        auto& renderer = *session.renderer;
        render::ImageWriter writer(renderer);

        // ============================================================================
        // Advance the Timeline and Write Selected Frames
        // ============================================================================
        std::uint64_t advanced = 0, written = 0;
        auto begin = std::chrono::steady_clock::now();
        for (std::uint64_t frame = start_frame; frame <= end_frame; frame += frame_step) {
            auto [simulation_frame, simulation_time] = session.advance(static_cast<unsigned int>(frame - advanced));
            advanced                                 = frame;
            if (linear_output) renderer.appearance.checkerboard = false;
            float distance;
            auto previous_ms = renderer.total_gpu_ms;
            auto frame_index = session.draw({0, 0, static_cast<float>(width), static_cast<float>(height)}, distance);
            writer.write(frame_index, output / std::format("frame_{:06}.png", frame));
            auto readback_ms    = writer.readback_ms;
            auto png_ms         = writer.encode_ms;
            double hdr_write_ms = 0;
            if (linear_output) {
                writer.write(frame_index, output / std::format("frame_{:06}.rgba32f", frame), true);
                readback_ms += writer.readback_ms;
                hdr_write_ms = writer.encode_ms;
            }
            renderer.collect();
            session.collect();
            statistics << std::format("{},{},{:.9f},{:.9f},{},{},{},{:.6f},{:.6f},{:.6f},{:.6f},{:.6f}\n", frame, simulation_frame, simulation_time, session.playback.timeline_time, width, height, session.timed_frame, session.gpu_ms, renderer.total_gpu_ms - previous_ms, readback_ms, png_ms, hdr_write_ms);
            ++written;
        }
        renderer.wait();
        auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count();
        std::println("status=complete frames={} width={} height={} output={} wall_seconds={:.6f} render_gpu_ms_per_frame={:.6f}", written, width, height, std::filesystem::absolute(output).string(), seconds, written ? renderer.total_gpu_ms / written : 0);
    }
    void SimulateCommand::run(const std::filesystem::path& scene, const std::filesystem::path& output) const {
        // ============================================================================
        // Load the Scene and Initialize Playback TODO: REVIEW
        // ============================================================================
        auto graph = node::SceneFile::load(scene);
        headless::Session session(graph);
        auto& core = *session.solver;
        core.synchronize();

        // ============================================================================
        // Run and Time the Requested Steps
        // ============================================================================
        ::cuda::timed_event first(core.device), last(core.device);
        auto begin = std::chrono::steady_clock::now();
        first.record(core.stream);
        auto [frame, time] = session.advance(frames);
        last.record(core.stream);
        core.synchronize();
        auto wall_ms   = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begin).count();
        auto stream_ms = static_cast<double>((last - first).count()) * 1e-6;

        // ============================================================================
        // Export and Report the Final State
        // ============================================================================
        if (!output.empty()) {
            std::filesystem::create_directories(output);
            auto write = [&](auto field, std::string_view name, std::size_t element_bytes) {
                cudaResourceDesc resource;
                cudaGetSurfaceObjectResourceDesc(&resource, field.surface);
                std::vector<std::byte> data(static_cast<std::size_t>(field.size.x) * field.size.y * field.size.z * element_bytes);
                cudaMemcpy3DParms copy{};
                copy.srcArray = resource.res.array.array;
                copy.dstPtr   = make_cudaPitchedPtr(data.data(), field.size.x * element_bytes, field.size.x, field.size.y);
                copy.extent   = make_cudaExtent(field.size.x, field.size.y, field.size.z);
                copy.kind     = cudaMemcpyDeviceToHost;
                if (auto error = cudaMemcpy3D(&copy); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                std::ofstream file;
                file.exceptions(std::ios::badbit | std::ios::failbit);
                file.open(output / name, std::ios::binary);
                file.write(reinterpret_cast<const char*>(data.data()), data.size());
            };

            session.volume->process(core);
            core.synchronize();
            write(core.grid.state.velocity, "velocity.rgba16f", 8);
            write(core.grid.state.scalars, "scalars.rgba16f", 8);
            write(core.pressure.levels[0].solution, "pressure.r16f", 2);
            write(core.pressure.levels[0].obstacles, "obstacles.r8ui", 1);
            write(core.config.upscale > 1 ? core.grid.upscaled_scalars[1] : core.grid.next.scalars, "output.rgba16f", 8);

            std::ofstream state(output / "state.txt");
            state.precision(17);
            state << "size=" << core.grid.size.x << ',' << core.grid.size.y << ',' << core.grid.size.z << "\nupscale=" << core.config.upscale << "\nframe=" << core.frame << "\ntime=" << core.time << "\nvoxel_size=" << session.playback.domain.voxel_size << "\nstream_ms=" << stream_ms << "\nwall_ms=" << wall_ms << '\n';
        }
        std::println("frame={} time={} stream_ms={} wall_ms={}", frame, time, stream_ms, wall_ms);
    }
}
int wmain(int argc, wchar_t** argv) {
    HRESULT initialized = E_FAIL;
    int result          = 0;
    try {
        if (argc < 2 || std::wstring_view(argv[1]) == L"--help") {
            std::println("pyro_headless render <scene.pyro> [--output DIRECTORY] [--width N] [--height N]\n"
                         "  [--start-frame N] [--end-frame N] [--frame-step N] [--camera NAME] [--hdr 0|1]\n"
                         "pyro_headless simulate <scene.pyro> [--frames N] [--output DIRECTORY]\n"
                         "The scene path can also be supplied with --scene.\n"
                         "Frame 0 is the initial state. Frame-step skips output only.\n"
                         "Render writes PNG and frames.csv; --hdr 1 also writes linear RGBA32F.");
            return argc < 2 ? 1 : 0;
        }
        std::wstring_view command(argv[1]);
        bool rendering = command == L"render";
        if (!rendering && command != L"simulate") throw std::runtime_error("Expected render or simulate");
        RenderCommand render;
        SimulateCommand simulate;
        std::filesystem::path scene;
        std::filesystem::path output = rendering ? "frames" : "";
        for (int i = 2; i < argc; ++i) {
            std::wstring_view option(argv[i]);
            if (!option.starts_with(L"--")) {
                scene = option;
                continue;
            }
            if (++i == argc) throw std::runtime_error("Missing option value");
            std::wstring value(argv[i]);
            if (option == L"--scene") scene = value;
            else if (option == L"--output") output = value;
            else if (!rendering && option == L"--frames") simulate.frames = std::stoul(value);
            else if (rendering && option == L"--width") render.width = std::stoul(value);
            else if (rendering && option == L"--height") render.height = std::stoul(value);
            else if (rendering && option == L"--start-frame") render.start_frame = std::stoul(value);
            else if (rendering && option == L"--end-frame") render.end_frame = std::stoul(value);
            else if (rendering && option == L"--frame-step") render.frame_step = std::stoul(value);
            else if (rendering && option == L"--hdr") render.linear_output = std::stoul(value) != 0;
            else if (rendering && option == L"--camera") {
                auto utf8 = std::filesystem::path(value).u8string();
                render.camera.assign(utf8.begin(), utf8.end());
            } else throw std::runtime_error("Unknown option: " + std::filesystem::path(option).string());
        }
        if (scene.empty()) throw std::runtime_error("Specify a scene file with <scene.pyro> or --scene <scene.pyro>.");
        if (rendering) {
            initialized = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
            if (FAILED(initialized)) throw std::runtime_error("Cannot initialize COM");
            render.run(scene, output);
        } else simulate.run(scene, output);
    } catch (const std::exception& error) {
        std::println(stderr, "{}", error.what());
        result = 1;
    }
    if (SUCCEEDED(initialized)) CoUninitialize();
    return result;
}
