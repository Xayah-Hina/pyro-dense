/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "interop.cuh"
#include <algorithm>
#include <cuda/algorithm>
#include <cuda/launch>
#include <math.cuh>
#include <stdexcept>
namespace render {
    __global__ void clear_particle_light_kernel(cudaSurfaceObject_t image, int3 size) {
        auto x = static_cast<int>(blockIdx.x * 8 + threadIdx.x);
        auto y = static_cast<int>(blockIdx.y * 8 + threadIdx.y);
        auto z = static_cast<int>(blockIdx.z * 4 + threadIdx.z);
        if (x < size.x && y < size.y && z < size.z) surf3Dwrite(0u, image, x * sizeof(unsigned int), y, z, cudaBoundaryModeZero);
    }
    __global__ void scatter_particle_light_kernel(cudaSurfaceObject_t image, int3 size, float3 minimum, float3 maximum, const pyro::SimulationParticle* particles, unsigned int count, const ParticleLight* emitters, unsigned int emitter_count) {
        unsigned int index = blockIdx.x * 256 + threadIdx.x;
        if (index >= count) return;
        const auto& particle       = particles[index];
        unsigned int emitter_index = particle.emitter_index;
        if (particle.lifetime <= 0.f || emitter_index >= emitter_count) return;
        const auto& emitter = emitters[emitter_index];
        if (!emitter.enabled) return;
        auto u = (particle.position.x - minimum.x) / (maximum.x - minimum.x);
        auto v = (particle.position.y - minimum.y) / (maximum.y - minimum.y);
        auto w = (particle.position.z - minimum.z) / (maximum.z - minimum.z);
        if (u < 0.f || u > 1.f || v < 0.f || v > 1.f || w < 0.f || w > 1.f) return;
        int x = __float2int_rn(u * (size.x - 1));
        int y = __float2int_rn(v * (size.y - 1));
        int z = __float2int_rn(w * (size.z - 1));

        // ============================================================================
        // Quantize Particle Radiance
        // Round the display color to FP16 before packing normalized RGB and intensity.
        // ============================================================================
        float2 rg                = pyro::unpack_half(particle.color_xy);
        float blue               = pyro::unpack_half(particle.color_zw).x;
        float life               = __saturatef(particle.current_lifetime / particle.lifetime);
        float fade               = pyro::smoothstep(1.001f, 1.f - emitter.attenuation, life);
        float boost              = emitter.boost;
        float r                  = __half2float(__float2half_rn(fabsf(rg.x * boost * emitter.red * fade)));
        float g                  = __half2float(__float2half_rn(fabsf(rg.y * boost * emitter.green * fade)));
        float b                  = __half2float(__float2half_rn(fabsf(blue * boost * emitter.blue * fade)));
        float magnitude          = fmaxf(1.f, sqrtf(r * r + g * g + b * b));
        unsigned int red         = __float2uint_rn(__saturatef(r / magnitude) * 255.f);
        unsigned int green       = __float2uint_rn(__saturatef(g / magnitude) * 255.f);
        unsigned int packed_blue = __float2uint_rn(__saturatef(b / magnitude) * 255.f);
        unsigned int alpha       = __float2uint_rn(__saturatef(magnitude / 64.f) * 255.f);
        unsigned int packed      = red | (green << 8) | (packed_blue << 16) | (alpha << 24);
        surf3Dwrite(packed, image, x * sizeof(unsigned int), y, z, cudaBoundaryModeZero);
    }
    Interop::Interop(const pyro::Grid& grid, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, const SharedVolume& volume)
        : Interop(grid, stream, pool) {
        for (int i = 0; i < 2; ++i) {
            for (int level = 0; level < 3; ++level) {
                if (!volume.memory[i][level]) continue;
                auto size = grid.size;
                if (level < 2) {
                    auto field = !level && grid.upscale > 1 ? grid.upscaled_scalars[i] : i ? grid.next.scalars : grid.state.scalars;
                    size       = field.size;
                    cudaResourceDesc descriptor{};
                    if (auto error = cudaGetSurfaceObjectResourceDesc(&descriptor, field.surface); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                    source[i][level] = descriptor.res.array.array;
                    if (i == 0) first_surface[level] = field.surface;
                }
                cudaExternalMemoryHandleDesc memory_info{};
                memory_info.type                = cudaExternalMemoryHandleTypeOpaqueWin32;
                memory_info.handle.win32.handle = volume.memory[i][level];
                memory_info.size                = volume.allocation_bytes[i][level];
                memory_info.flags               = cudaExternalMemoryDedicated;
                if (auto error = cudaImportExternalMemory(&memory[i][level], &memory_info); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));

                cudaExternalMemoryMipmappedArrayDesc array_info{};
                array_info.extent     = make_cudaExtent(size.x, size.y, size.z);
                array_info.formatDesc = level == 2 ? cudaChannelFormatDesc{32, 0, 0, 0, cudaChannelFormatKindUnsigned} : cudaChannelFormatDesc{16, 16, 16, 16, cudaChannelFormatKindFloat};
                array_info.numLevels  = 1;
                array_info.flags      = cudaArraySurfaceLoadStore;
                if (auto error = cudaExternalMemoryGetMappedMipmappedArray(&mapping[i][level], memory[i][level], &array_info); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                cudaArray_t array{};
                if (auto error = cudaGetMipmappedArrayLevel(&array, mapping[i][level], 0); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                if (level < 2) destination[i][level] = array;
                else {
                    cudaResourceDesc resource{};
                    resource.resType         = cudaResourceTypeArray;
                    resource.res.array.array = array;
                    if (auto error = cudaCreateSurfaceObject(&particle_light[i], &resource); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                }
            }
        }
        cudaExternalSemaphoreHandleDesc semaphore{};
        semaphore.type                = cudaExternalSemaphoreHandleTypeTimelineSemaphoreWin32;
        semaphore.handle.win32.handle = volume.ready;
        if (auto error = cudaImportExternalSemaphore(&ready, &semaphore); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));

        semaphore.handle.win32.handle = volume.consumed;
        if (auto error = cudaImportExternalSemaphore(&consumed, &semaphore); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
    Interop::~Interop() {
        stream.sync();
        for (int i = 0; i < 2; ++i) {
            if (particle_light[i]) cudaDestroySurfaceObject(particle_light[i]);
            for (int level = 0; level < 3; ++level) {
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
        if (auto error = cudaWaitExternalSemaphoresAsync(&consumed, &wait, 1, stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
    void Interop::publish(const pyro::Particles& particles, std::span<const ParticleLight> lights, std::uint64_t volume_version, const std::array<std::uint64_t, 2>& last_use) {
        if (version && publication == volume_version) return;
        const auto next_version = version + 1;
        const auto next_slot    = static_cast<unsigned int>(next_version % 2);
        cudaExternalSemaphoreWaitParams wait{};
        wait.params.fence.value = last_use[next_slot];
        if (auto error = cudaWaitExternalSemaphoresAsync(&consumed, &wait, 1, stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        for (int level = 0; level < (grid.upscale > 1 ? 2 : 1); ++level) {
            cudaMemcpy3DParms copy{};
            auto field    = !level && grid.upscale > 1 ? grid.upscaled_scalars[1] : grid.next.scalars;
            copy.srcArray = source[field.surface != first_surface[level]][level];
            copy.dstArray = destination[next_slot][level];
            copy.extent   = make_cudaExtent(field.size.x, field.size.y, field.size.z);
            copy.kind     = cudaMemcpyDeviceToDevice;
            if (auto error = cudaMemcpy3DAsync(&copy, stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        }
        if (particle_light[next_slot]) {
            auto size  = grid.size;
            auto clear = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>());
            ::cuda::launch(stream, clear, clear_particle_light_kernel, particle_light[next_slot], size);
            if (particles.capacity && std::ranges::any_of(lights, [](const auto& source) { return source.enabled; })) {
                if (particle_emitters.size() < lights.size()) particle_emitters = ::cuda::make_buffer<ParticleLight>(stream, pool.as_ref(), lights.size(), ::cuda::no_init);
                ::cuda::copy_bytes(stream, ::cuda::std::span(lights.data(), lights.size()), ::cuda::std::span(particle_emitters.data(), lights.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
                auto scatter = ::cuda::make_config(::cuda::grid_dims(dim3((particles.capacity + 255) / 256)), ::cuda::block_dims<256>());
                ::cuda::launch(stream, scatter, scatter_particle_light_kernel, particle_light[next_slot], size, particles.minimum, particles.maximum, particles.storage.data(), particles.capacity, particle_emitters.data(), static_cast<unsigned int>(lights.size()));
            }
        }
        cudaExternalSemaphoreSignalParams signal{};
        signal.params.fence.value = next_version;
        if (auto error = cudaSignalExternalSemaphoresAsync(&ready, &signal, 1, stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        publication = volume_version;
        version     = next_version;
        slot        = next_slot;
    }
    Interop::Interop(const pyro::Grid& grid, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool)
        : grid(grid),
          stream(stream),
          pool(pool),
          particle_emitters(stream, pool.as_ref()) {}
}
