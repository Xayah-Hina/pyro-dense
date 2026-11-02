#include <Windows.h>
#include <objbase.h>
#include <interop.cuh>
#include <project.cuh>
import std;
import vulkan;
import render.renderer;
import render.output;

int wmain(int argc, wchar_t** argv) {
    auto initialized = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
    if (FAILED(initialized)) return 1;
    int result = 0;
    try {
        std::filesystem::path scene = PYRO_DEFAULT_PROJECT;
        std::filesystem::path output = "frames";
        unsigned int width = 1280, height = 720, start_frame = 0, end_frame = 0, frame_step = 1;
        std::string camera_name;
        bool help = false;
        for (int i = 1; i < argc; ++i) {
            std::wstring_view option(argv[i]);
            if (option == L"--help") { help = true; break; }
            if (i + 1 == argc) throw std::runtime_error("Missing option value");
            std::wstring value(argv[++i]);
            if (option == L"--scene") scene = value;
            else if (option == L"--output") output = value;
            else if (option == L"--width") width = std::stoul(value);
            else if (option == L"--height") height = std::stoul(value);
            else if (option == L"--start-frame") start_frame = std::stoul(value);
            else if (option == L"--end-frame") end_frame = std::stoul(value);
            else if (option == L"--frame-step") frame_step = std::stoul(value);
            else if (option == L"--camera") {
                auto utf8 = std::filesystem::path(value).u8string();
                camera_name.assign(utf8.begin(), utf8.end());
            }
            else throw std::runtime_error("Unknown option: " + std::filesystem::path(option).string());
        }
        if (help) {
            std::println("pyro_dense_render [--scene file.pyro] [--output directory]\n"
                         "  --width 1280 --height 720\n"
                         "  --start-frame 0 --end-frame 0 --frame-step 1\n"
                         "  --camera NAME\n"
                         "Frame range is inclusive, measured after the scene warmup.\n"
                         "All simulation steps use the scene timestep; frame-step only skips output.\n"
                         "The connected scene camera is used unless --camera selects another node.\n"
                         "Output: frame_NNNNNN.png (BGRA8 rendered to PNG), frames.csv.");
        } else {
            auto graph = node::load(scene);
            if (!camera_name.empty()) {
                auto selected = std::ranges::find_if(graph.nodes, [&](const auto& item) { return item.kind == node::Kind::camera && item.name == camera_name; });
                if (selected == graph.nodes.end()) throw std::runtime_error("Camera node not found: " + camera_name);
                node::connect(graph, {.source = selected->id, .target = graph.output, .port = node::Port::camera});
            }
            std::filesystem::create_directories(output);
            std::ofstream statistics;
            statistics.exceptions(std::ios::badbit | std::ios::failbit);
            statistics.open(output / "frames.csv");
            statistics << "output_frame,simulation_frame,simulation_seconds,simulation_gpu_ms,render_gpu_ms,render_wait_readback_ms,png_ms\n";
            node::Runtime runtime(graph);
            render::Renderer renderer(width, height, runtime.device_uuid, runtime.domain);
            render::SharedVolume shared;
            for (unsigned int i = 0; i < 2; ++i) {
                shared.memory[i] = renderer.device.getMemoryWin32HandleKHR({.memory = *renderer.volumes[i].density.memory, .handleType = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32});
                shared.allocation_bytes[i] = renderer.volumes[i].density.image.getMemoryRequirements().size;
            }
            shared.ready = renderer.device.getSemaphoreWin32HandleKHR({.semaphore = *renderer.ready, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
            shared.consumed = renderer.device.getSemaphoreWin32HandleKHR({.semaphore = *renderer.consumed, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
            render::Interop interop(runtime, shared);
            render::PngWriter writer(renderer);
            unsigned int advanced = 0, written = 0;
            auto begin = std::chrono::steady_clock::now();
            for (unsigned int frame = start_frame; frame <= end_frame; frame += frame_step) {
                for (; advanced < frame; ++advanced) runtime.advance(graph, 1);
                for (int c = 0; c < 3; ++c) renderer.domain.minimum[c] = static_cast<float>(runtime.domain.minimum[c]);
                interop.publish(renderer.last_use);
                float distance;
                auto camera = render::make_camera(runtime.appearance, runtime.domain, {0, 0, static_cast<float>(width), static_cast<float>(height)}, distance);
                auto previous_ms = renderer.total_gpu_ms;
                auto frame_index = renderer.draw(camera, interop.slot, interop.version, runtime.appearance);
                writer.write(frame_index, output / std::format("frame_{:06}.png", frame));
                renderer.collect();
                runtime.collect();
                statistics << std::format("{},{},{:.9f},{:.6f},{:.6f},{:.6f},{:.6f}\n", frame, runtime.solver->frame, runtime.solver->time, runtime.gpu_ms, renderer.total_gpu_ms - previous_ms, writer.readback_ms, writer.encode_ms);
                ++written;
            }
            renderer.wait();
            auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count();
            std::println("Wrote {} frames at {}x{} to {} in {:.3f} s; render GPU {:.3f} ms/frame", written, width, height, std::filesystem::absolute(output).string(), seconds, written ? renderer.total_gpu_ms / written : 0);
        }
    } catch (const std::exception& error) {
        std::println(stderr, "{}", error.what());
        result = 1;
    }
    CoUninitialize();
    return result;
}
