#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <project.cuh>
#include <runtime.cuh>
#include <stdexcept>
#include <string_view>
int main(int argc, char** argv) {
    try {
        std::filesystem::path scene = PYRO_DEFAULT_PROJECT;
        std::filesystem::path output;
        unsigned int frames = 1200;
        int warmup          = -1;
        int preset          = -1;
        for (int i = 1; i < argc; ++i) {
            std::string_view option(argv[i]);
            if (option == "--help") {
                std::cout << "pyro_dense_simulate --scene file.pyro --frames 1200\n"
                             "  --warmup STEPS --projection-preset INDEX --output DIRECTORY\n"
                             "Runs the node simulation without a renderer or window.\n"
                             "Output contains final native-format volume fields and state.txt.\n";
                return 0;
            }
            std::string_view value(argv[++i]);
            if (option == "--scene") scene = value;
            else if (option == "--frames") frames = std::stoul(std::string(value));
            else if (option == "--warmup") warmup = std::stoi(std::string(value));
            else if (option == "--projection-preset") preset = std::stoi(std::string(value));
            else if (option == "--output") output = value;
            else throw std::runtime_error("Unknown option: " + std::string(option));
        }
        auto graph      = node::load(scene);
        auto plan       = node::compile(graph);
        auto simulation = graph.nodes[plan.simulation].id;
        if (warmup >= 0) node::parameter(graph.nodes[plan.simulation], "warmup_steps").value = warmup;
        if (preset >= 0) node::apply_projection_preset(graph, simulation, preset);
        node::Runtime runtime(graph);
        auto& core = *runtime.solver;
        core.synchronize();
        ::cuda::timed_event first(core.device), last(core.device);
        auto begin = std::chrono::steady_clock::now();
        first.record(core.stream);
        runtime.advance(graph, frames);
        last.record(core.stream);
        core.synchronize();
        auto wall_ms   = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begin).count();
        auto stream_ms = static_cast<double>((last - first).count()) * 1e-6;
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
            write(core.grid.state.velocity, "velocity.rgba16f", 8);
            write(core.grid.state.scalars, "scalars.rgba16f", 8);
            write(core.pressure.levels[0].solution, "pressure.r16f", 2);
            write(core.pressure.levels[0].obstacles, "obstacles.r8ui", 1);
            write(core.config.upscale > 1 ? core.grid.upscaled_scalars[1] : core.grid.next.scalars, "output.rgba16f", 8);
            std::ofstream state(output / "state.txt");
            state.precision(17);
            state << "size=" << core.grid.size.x << ',' << core.grid.size.y << ',' << core.grid.size.z << "\nupscale=" << core.config.upscale << "\nframe=" << core.frame << "\ntime=" << core.time << "\nvoxel_size=" << runtime.domain.voxel_size << "\nstream_ms=" << stream_ms << "\nwall_ms=" << wall_ms << '\n';
        }
        std::cout << "frame=" << core.frame << " time=" << core.time << " stream_ms=" << stream_ms << " wall_ms=" << wall_ms << '\n';
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
