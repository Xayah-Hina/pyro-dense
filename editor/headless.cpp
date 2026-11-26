/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "render/interop.cuh"
#include "runtime/runtime.cuh"
module editor.headless;
import std;
import editor.scene_file;
import render.renderer;
import render.image_output;
namespace editor {
    void Headless::render_frames() const {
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
        Runtime runtime(graph);
        render::Renderer renderer(width, height, runtime.device_uuid, runtime.domain, runtime.appearance.has_particle_input);
        render::Interop interop(runtime.solver.grid, runtime.solver.stream, runtime.solver.pool, renderer.export_volume());
        render::ImageWriter writer(renderer);

        // ============================================================================
        // Advance the Timeline and Write Selected Frames
        // ============================================================================
        std::uint64_t advanced = 0, written = 0;
        auto begin = std::chrono::steady_clock::now();
        for (std::uint64_t frame = start_frame; frame <= end_frame; frame += frame_step) {
            runtime.advance(graph, static_cast<unsigned int>(frame - advanced));
            advanced = frame;
            float distance;
            auto previous_ms = renderer.total_gpu_ms;
            auto frame_index = renderer.draw_frame(runtime, interop, {0, 0, static_cast<float>(width), static_cast<float>(height)}, distance);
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
            runtime.collect();
            statistics << std::format("{},{},{:.9f},{:.9f},{},{},{},{:.6f},{:.6f},{:.6f},{:.6f},{:.6f}\n", frame, runtime.solver.frame, runtime.solver.time, runtime.timeline_time, width, height, runtime.timed_frame, runtime.gpu_ms, renderer.total_gpu_ms - previous_ms, readback_ms, png_ms, hdr_write_ms);
            ++written;
        }
        renderer.wait();
        auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count();
        std::println("status=complete frames={} width={} height={} output={} wall_seconds={:.6f} render_gpu_ms_per_frame={:.6f}", written, width, height, std::filesystem::absolute(output).string(), seconds, written ? renderer.total_gpu_ms / written : 0);
    }

    void Headless::simulate_fields(unsigned int frames, const std::filesystem::path& field_output) const {
        // ============================================================================
        // Load the Scene and Initialize the Runtime
        // ============================================================================
        auto graph = node::SceneFile::load(scene);
        Runtime runtime(graph);
        auto& core = runtime.solver;
        core.synchronize();

        // ============================================================================
        // Run and Time the Requested Steps
        // ============================================================================
        ::cuda::timed_event first(core.device), last(core.device);
        auto begin = std::chrono::steady_clock::now();
        first.record(core.stream);
        runtime.advance(graph, frames);
        last.record(core.stream);
        core.synchronize();
        auto wall_ms   = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begin).count();
        auto stream_ms = static_cast<double>((last - first).count()) * 1e-6;

        // ============================================================================
        // Export and Report the Final State
        // ============================================================================
        if (!field_output.empty()) {
            std::filesystem::create_directories(field_output);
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
                file.open(field_output / name, std::ios::binary);
                file.write(reinterpret_cast<const char*>(data.data()), data.size());
            };

            runtime.volume.process(core);
            core.synchronize();
            write(core.grid.state.velocity, "velocity.rgba16f", 8);
            write(core.grid.state.scalars, "scalars.rgba16f", 8);
            write(core.pressure.levels[0].solution, "pressure.r16f", 2);
            write(core.pressure.levels[0].obstacles, "obstacles.r8ui", 1);
            write(core.config.upscale > 1 ? core.grid.upscaled_scalars[1] : core.grid.next.scalars, "output.rgba16f", 8);

            std::ofstream state(field_output / "state.txt");
            state.precision(17);
            state << "size=" << core.grid.size.x << ',' << core.grid.size.y << ',' << core.grid.size.z << "\nupscale=" << core.config.upscale << "\nframe=" << core.frame << "\ntime=" << core.time << "\nvoxel_size=" << runtime.domain.voxel_size << "\nstream_ms=" << stream_ms << "\nwall_ms=" << wall_ms << '\n';
        }

        std::println("frame={} time={} stream_ms={} wall_ms={}", core.frame, core.time, stream_ms, wall_ms);
    }
}
