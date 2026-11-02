#include "interop.cuh"
#include <Windows.h>
#include <stdexcept>
namespace render {
    Interop::Interop(node::Runtime& state, const SharedVolume& volume)
        : runtime(state) {
        auto size = runtime.domain.upscale > 1 ? runtime.solver->grid.upscaled_scalars[0].size : runtime.solver->grid.size;
        for (int i = 0; i < 2; ++i) {
            auto field = runtime.domain.upscale > 1 ? runtime.solver->grid.upscaled_scalars[i] : i ? runtime.solver->grid.next.scalars : runtime.solver->grid.state.scalars;
            cudaResourceDesc descriptor{};
            if (auto error = cudaGetSurfaceObjectResourceDesc(&descriptor, field.surface); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
            source[i] = descriptor.res.array.array;
            if (i == 0) first_surface = field.surface;
            cudaExternalMemoryHandleDesc memory_info{};
            memory_info.type                = cudaExternalMemoryHandleTypeOpaqueWin32;
            memory_info.handle.win32.handle = volume.memory[i];
            memory_info.size                = volume.allocation_bytes[i];
            memory_info.flags               = cudaExternalMemoryDedicated;
            if (auto error = cudaImportExternalMemory(&memory[i], &memory_info); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
            CloseHandle(volume.memory[i]);
            cudaExternalMemoryMipmappedArrayDesc array_info{};
            array_info.extent     = make_cudaExtent(size.x, size.y, size.z);
            array_info.formatDesc = {16, 16, 16, 16, cudaChannelFormatKindFloat};
            array_info.numLevels  = 1;
            array_info.flags      = cudaArraySurfaceLoadStore;
            if (auto error = cudaExternalMemoryGetMappedMipmappedArray(&mapping[i], memory[i], &array_info); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
            if (auto error = cudaGetMipmappedArrayLevel(&destination[i], mapping[i], 0); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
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
            if (mapping[i]) cudaFreeMipmappedArray(mapping[i]);
            if (memory[i]) cudaDestroyExternalMemory(memory[i]);
        }
        if (ready) cudaDestroyExternalSemaphore(ready);
        if (consumed) cudaDestroyExternalSemaphore(consumed);
    }
    void Interop::publish(const std::array<std::uint64_t, 2>& last_use) {
        if (version && publication == runtime.publication) return;
        publication = runtime.publication;
        ++version;
        slot        = static_cast<unsigned int>(version % 2);
        auto stream = runtime.solver->stream.get();
        cudaExternalSemaphoreWaitParams wait{};
        wait.params.fence.value = last_use[slot];
        if (auto error = cudaWaitExternalSemaphoresAsync(&consumed, &wait, 1, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        cudaMemcpy3DParms copy{};
        auto field    = runtime.domain.upscale > 1 ? runtime.solver->grid.upscaled_scalars[1] : runtime.solver->grid.next.scalars;
        copy.srcArray = source[field.surface != first_surface];
        copy.dstArray = destination[slot];
        copy.extent   = make_cudaExtent(field.size.x, field.size.y, field.size.z);
        copy.kind     = cudaMemcpyDeviceToDevice;
        if (auto error = cudaMemcpy3DAsync(&copy, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        cudaExternalSemaphoreSignalParams signal{};
        signal.params.fence.value = version;
        if (auto error = cudaSignalExternalSemaphoresAsync(&ready, &signal, 1, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
}
