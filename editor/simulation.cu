#include "simulation.cuh"
#include <Windows.h>
#include <algorithm>
#include <optional>
#include <solver.cuh>
#include <stdexcept>
namespace editor {
    struct SimulationTiming {
        ::cuda::timed_event begin{::cuda::no_init};
        ::cuda::timed_event end{::cuda::no_init};
        int frame{};
    };
    struct Simulation {
        pyro::Solver solver;
        std::array<SimulationTiming, 8> timings;
        int timed_frame{};
        cudaExternalMemory_t memory[2]{};
        cudaMipmappedArray_t mapping[2]{};
        cudaArray_t destination[2]{};
        cudaArray_t source[2]{};
        cudaSurfaceObject_t first_surface{};
        cudaExternalSemaphore_t ready{};
        cudaExternalSemaphore_t consumed{};
        SimulationInfo info;

        explicit Simulation(const SceneConfig& config)
            : solver(make_int3(static_cast<int>(config.size[0]), static_cast<int>(config.size[1]), static_cast<int>(config.size[2])), config.pressure_levels, {.timestep = config.timestep}) {}
        ~Simulation() {
            solver.synchronize();
            for (int i = 0; i < 2; ++i) {
                if (mapping[i]) cudaFreeMipmappedArray(mapping[i]);
                if (memory[i]) cudaDestroyExternalMemory(memory[i]);
            }
            if (ready) cudaDestroyExternalSemaphore(ready);
            if (consumed) cudaDestroyExternalSemaphore(consumed);
        }
    };
    static std::optional<Simulation> simulation;

    std::array<unsigned char, 16> initialize_simulation(const SceneConfig& config) {
        auto& state  = simulation.emplace(config);
        auto& solver = state.solver;
        for (auto& timing : state.timings) {
            timing.begin = ::cuda::timed_event(solver.device);
            timing.end   = ::cuda::timed_event(solver.device);
        }
        load_default_scene(solver);
        for (int frame = 0; frame < 180; ++frame) solver.advance();
        for (int i = 0; i < 2; ++i) {
            auto field = i ? solver.grid.next.scalars : solver.grid.state.scalars;
            cudaResourceDesc descriptor{};
            if (auto result = cudaGetSurfaceObjectResourceDesc(&descriptor, field.surface); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
            state.source[i] = descriptor.res.array.array;
            if (i == 0) state.first_surface = field.surface;
        }
        state.info.frame    = solver.frame;
        state.info.time     = solver.time;
        state.info.timestep = solver.config.timestep;
        cudaDeviceProp properties;
        if (auto result = cudaGetDeviceProperties(&properties, solver.device.get()); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        std::array<unsigned char, 16> device_uuid;
        for (int i = 0; i < 16; ++i) device_uuid[i] = static_cast<unsigned char>(properties.uuid.bytes[i]);
        return device_uuid;
    }
    void connect_simulation(const SharedVolume& volume) {
        auto& state = *simulation;
        auto size   = state.solver.grid.size;
        for (int i = 0; i < 2; ++i) {
            cudaExternalMemoryHandleDesc memory{};
            memory.type                = cudaExternalMemoryHandleTypeOpaqueWin32;
            memory.handle.win32.handle = volume.memory[i];
            memory.size                = volume.allocation_bytes[i];
            memory.flags               = cudaExternalMemoryDedicated;
            if (auto result = cudaImportExternalMemory(&state.memory[i], &memory); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
            CloseHandle(volume.memory[i]);
            cudaExternalMemoryMipmappedArrayDesc mapping{};
            mapping.extent     = make_cudaExtent(size.x, size.y, size.z);
            mapping.formatDesc = {16, 16, 16, 16, cudaChannelFormatKindFloat};
            mapping.numLevels  = 1;
            mapping.flags      = cudaArraySurfaceLoadStore;
            if (auto result = cudaExternalMemoryGetMappedMipmappedArray(&state.mapping[i], state.memory[i], &mapping); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
            if (auto result = cudaGetMipmappedArrayLevel(&state.destination[i], state.mapping[i], 0); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        }
        cudaExternalSemaphoreHandleDesc semaphore{};
        semaphore.type                = cudaExternalSemaphoreHandleTypeTimelineSemaphoreWin32;
        semaphore.handle.win32.handle = volume.ready;
        if (auto result = cudaImportExternalSemaphore(&state.ready, &semaphore); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        CloseHandle(volume.ready);
        semaphore.handle.win32.handle = volume.consumed;
        if (auto result = cudaImportExternalSemaphore(&state.consumed, &semaphore); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        CloseHandle(volume.consumed);
    }
    SimulationInfo advance_simulation(unsigned int steps, const std::array<std::uint64_t, 2>& last_use) {
        auto& state  = *simulation;
        auto& solver = state.solver;
        auto stream  = solver.stream.get();
        for (unsigned int step = 0; step < steps; ++step) {
            auto timing = std::ranges::find_if(state.timings, [](const auto& sample) { return sample.frame == 0; });
            if (timing != state.timings.end()) timing->begin.record(solver.stream);
            solver.advance();
            if (timing != state.timings.end()) {
                timing->end.record(solver.stream);
                timing->frame = solver.frame;
            }
        }
        state.info.frame    = solver.frame;
        state.info.time     = solver.time;
        state.info.timestep = solver.config.timestep;
        ++state.info.version;
        state.info.slot = static_cast<unsigned int>(state.info.version % 2);
        auto slot       = state.info.slot;
        cudaExternalSemaphoreWaitParams wait{};
        wait.params.fence.value = last_use[slot];
        if (auto result = cudaWaitExternalSemaphoresAsync(&state.consumed, &wait, 1, stream); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        cudaMemcpy3DParms copy{};
        copy.srcArray = state.source[solver.grid.next.scalars.surface != state.first_surface];
        copy.dstArray = state.destination[slot];
        copy.extent   = make_cudaExtent(solver.grid.size.x, solver.grid.size.y, solver.grid.size.z);
        copy.kind     = cudaMemcpyDeviceToDevice;
        if (auto result = cudaMemcpy3DAsync(&copy, stream); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        cudaExternalSemaphoreSignalParams signal{};
        signal.params.fence.value = state.info.version;
        if (auto result = cudaSignalExternalSemaphoresAsync(&state.ready, &signal, 1, stream); result != cudaSuccess) throw std::runtime_error(cudaGetErrorString(result));
        return state.info;
    }
    SimulationInfo collect_simulation() {
        auto& state = *simulation;
        for (auto& timing : state.timings) {
            if (!timing.frame || !timing.end.is_done()) continue;
            if (timing.frame > state.timed_frame) {
                state.info.gpu_ms = static_cast<double>((timing.end - timing.begin).count()) * 1e-6;
                state.timed_frame = timing.frame;
            }
            timing.frame = 0;
        }
        state.info.timestep = state.solver.config.timestep;
        return state.info;
    }
    void release_simulation() {
        simulation.reset();
    }
}
