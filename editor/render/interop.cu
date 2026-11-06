/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#include "interop.cuh"
#include <Windows.h>
#include <cstring>
#include <stdexcept>
namespace render {
    Interop::Interop(node::Runtime& state, const SharedVolume& volume)
        : runtime(state) {
        for (int i = 0; i < 2; ++i) {
            for (int level = 0; level < (runtime.domain.upscale > 1 ? 2 : 1); ++level) {
                auto field = !level && runtime.domain.upscale > 1 ? runtime.solver->grid.upscaled_scalars[i] : i ? runtime.solver->grid.next.scalars : runtime.solver->grid.state.scalars;
                auto size  = field.size;
                cudaResourceDesc descriptor{};
                if (auto error = cudaGetSurfaceObjectResourceDesc(&descriptor, field.surface); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                source[i][level] = descriptor.res.array.array;
                if (i == 0) first_surface[level] = field.surface;
                cudaExternalMemoryHandleDesc memory_info{};
                memory_info.type                = cudaExternalMemoryHandleTypeOpaqueWin32;
                memory_info.handle.win32.handle = volume.memory[i][level];
                memory_info.size                = volume.allocation_bytes[i][level];
                memory_info.flags               = cudaExternalMemoryDedicated;
                if (auto error = cudaImportExternalMemory(&memory[i][level], &memory_info); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                CloseHandle(volume.memory[i][level]);
                cudaExternalMemoryMipmappedArrayDesc array_info{};
                array_info.extent     = make_cudaExtent(size.x, size.y, size.z);
                array_info.formatDesc = {16, 16, 16, 16, cudaChannelFormatKindFloat};
                array_info.numLevels  = 1;
                array_info.flags      = cudaArraySurfaceLoadStore;
                if (auto error = cudaExternalMemoryGetMappedMipmappedArray(&mapping[i][level], memory[i][level], &array_info); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                if (auto error = cudaGetMipmappedArrayLevel(&destination[i][level], mapping[i][level], 0); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
            }
        }
        cudaExternalSemaphoreHandleDesc semaphore{};
        semaphore.type                = cudaExternalSemaphoreHandleTypeTimelineSemaphoreWin32;
        semaphore.handle.win32.handle = volume.ready;
        if (auto error = cudaImportExternalSemaphore(&ready, &semaphore); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        CloseHandle(volume.ready);
        semaphore.handle.win32.handle = volume.consumed;
        if (auto error = cudaImportExternalSemaphore(&consumed, &semaphore); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        CloseHandle(volume.consumed);
    }
    Interop::~Interop() {
        runtime.solver->synchronize();
        for (int i = 0; i < 2; ++i) {
            for (int level = 0; level < (runtime.domain.upscale > 1 ? 2 : 1); ++level) {
                if (mapping[i][level]) cudaFreeMipmappedArray(mapping[i][level]);
                if (memory[i][level]) cudaDestroyExternalMemory(memory[i][level]);
            }
        }
        if (ready) cudaDestroyExternalSemaphore(ready);
        if (consumed) cudaDestroyExternalSemaphore(consumed);
    }
    void Interop::wait_for_render(std::uint64_t render_version) {
        cudaExternalSemaphoreWaitParams wait{};
        wait.params.fence.value = render_version;
        if (auto error = cudaWaitExternalSemaphoresAsync(&consumed, &wait, 1, runtime.solver->stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
    void Interop::publish(const std::array<std::uint64_t, 2>& last_use) {
        auto& appearance  = runtime.appearance;
        const auto& scene = runtime.solver->scene;
        appearance.time   = static_cast<float>(runtime.solver->time);
        appearance.frame  = runtime.solver->frame;
        auto emission     = std::as_bytes(std::span(scene.emission_shapes));
        auto collision    = std::as_bytes(std::span(scene.collision_shapes));
        auto particles    = std::as_bytes(std::span(scene.particles));
        auto forces       = std::as_bytes(std::span(scene.forces));
        appearance.emission_shapes.assign(emission.begin(), emission.end());
        appearance.collision_shapes.assign(collision.begin(), collision.end());
        appearance.particles.assign(particles.begin(), particles.end());
        appearance.forces.assign(forces.begin(), forces.end());
        appearance.emitter_count  = scene.emitter_count;
        appearance.collider_count = scene.collider_count;
        std::memcpy(appearance.emitters.data(), scene.emitters.data(), appearance.emitters.size());
        for (int i = 0; i < scene.emitter_count; ++i) {
            auto target = appearance.emitters.data() + i * 176;
            std::memcpy(target + 128, appearance.emitter_surfaces[i].albedo.data(), 12);
            std::memcpy(target + 144, appearance.emitter_surfaces[i].emissive.data(), 12);
            std::memcpy(target + 156, &appearance.emitter_surfaces[i].flags, 4);
        }
        for (int i = 0; i < scene.collider_count; ++i) {
            const auto& collider = scene.colliders[i];
            auto target          = appearance.colliders.data() + i * 48;
            std::memcpy(target + 12, &collider.velocity_transfer_volume, 4);
            std::memcpy(target + 28, &collider.velocity_transfer_particle, 4);
            std::memcpy(target, appearance.collider_surfaces[i].albedo.data(), 12);
            std::memcpy(target + 16, appearance.collider_surfaces[i].emissive.data(), 12);
            std::memcpy(target + 32, &collider.start_shapes, 12);
            std::memcpy(target + 44, &appearance.collider_surfaces[i].flags, 4);
        }
        if (version && publication == runtime.publication) return;
        publication = runtime.publication;
        ++version;
        slot        = static_cast<unsigned int>(version % 2);
        auto stream = runtime.solver->stream.get();
        cudaExternalSemaphoreWaitParams wait{};
        wait.params.fence.value = last_use[slot];
        if (auto error = cudaWaitExternalSemaphoresAsync(&consumed, &wait, 1, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        for (int level = 0; level < (runtime.domain.upscale > 1 ? 2 : 1); ++level) {
            cudaMemcpy3DParms copy{};
            auto field    = !level && runtime.domain.upscale > 1 ? runtime.solver->grid.upscaled_scalars[1] : runtime.solver->grid.next.scalars;
            copy.srcArray = source[field.surface != first_surface[level]][level];
            copy.dstArray = destination[slot][level];
            copy.extent   = make_cudaExtent(field.size.x, field.size.y, field.size.z);
            copy.kind     = cudaMemcpyDeviceToDevice;
            if (auto error = cudaMemcpy3DAsync(&copy, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        }
        cudaExternalSemaphoreSignalParams signal{};
        signal.params.fence.value = version;
        if (auto error = cudaSignalExternalSemaphoresAsync(&ready, &signal, 1, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
}
