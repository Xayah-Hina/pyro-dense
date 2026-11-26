/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "interop.cuh"
#include "../../pyro/solver/math.cuh"
#include <Windows.h>
#include <algorithm>
#include <cstring>
#include <cuda/algorithm>
#include <cuda/launch>
#include <stdexcept>
namespace render {
    __global__ void clear_particle_light_kernel(cudaSurfaceObject_t image, int3 size) {
        auto x = static_cast<int>(blockIdx.x * 8 + threadIdx.x);
        auto y = static_cast<int>(blockIdx.y * 8 + threadIdx.y);
        auto z = static_cast<int>(blockIdx.z * 4 + threadIdx.z);
        if (x < size.x && y < size.y && z < size.z) surf3Dwrite(0u, image, x * sizeof(unsigned int), y, z, cudaBoundaryModeZero);
    }
    __global__ void scatter_particle_light_kernel(cudaSurfaceObject_t image, int3 size, float3 minimum, float3 maximum, const pyro::SimulationParticle* particles, unsigned int count, const pyro::ParticleEmitter* emitters, unsigned int emitter_count) {
        unsigned int index = blockIdx.x * 256 + threadIdx.x;
        if (index >= count) return;
        const auto& particle = particles[index];
        unsigned int emitter_index = particle.packed_bounciness_sliding & 255u;
        if (particle.lifetime <= 0.f || emitter_index >= emitter_count) return;
        const auto& emitter = emitters[emitter_index];
        if (!(emitter.flags & 2)) return;
        auto u = (particle.position.x - minimum.x) / (maximum.x - minimum.x);
        auto v = (particle.position.y - minimum.y) / (maximum.y - minimum.y);
        auto w = (particle.position.z - minimum.z) / (maximum.z - minimum.z);
        if (fabsf(u - .5f) > .5f && fabsf(v - .5f) > .5f && fabsf(w - .5f) > .5f) return;
        int x = __float2int_rn(__saturatef(u) * static_cast<float>(size.x));
        int y = __float2int_rn(__saturatef(v) * static_cast<float>(size.y));
        int z = __float2int_rn(__saturatef(w) * static_cast<float>(size.z));
        unsigned int cell = x + size.x * (y + size.y * z);
        if (cell >= static_cast<unsigned int>(size.x * size.y * size.z)) return;

        // ============================================================================
        // Quantize Particle Radiance
        // Round the display color to FP16 before packing normalized RGB and intensity.
        // ============================================================================
        float2 rg = pyro::unpack_half(particle.color_xy);
        float blue = pyro::unpack_half(particle.color_zw).x;
        float life = __saturatef(particle.current_lifetime / particle.lifetime);
        float fade = pyro::smoothstep(1.001f, 1.f - emitter.color_att, life);
        float boost = emitter.particles_color_boost;
        auto color = emitter.particles_modulation_color;
        float r = __half2float(__float2half_rn(fabsf(rg.x * boost * color.x * fade)));
        float g = __half2float(__float2half_rn(fabsf(rg.y * boost * color.y * fade)));
        float b = __half2float(__float2half_rn(fabsf(blue * boost * color.z * fade)));
        float magnitude = fmaxf(1.f, sqrtf(r * r + g * g + b * b));
        unsigned int red = __float2uint_rn(__saturatef(r / magnitude) * 255.f);
        unsigned int green = __float2uint_rn(__saturatef(g / magnitude) * 255.f);
        unsigned int packed_blue = __float2uint_rn(__saturatef(b / magnitude) * 255.f);
        unsigned int alpha = __float2uint_rn(__saturatef(magnitude / 64.f) * 255.f);
        unsigned int packed = red | (green << 8) | (packed_blue << 16) | (alpha << 24);
        surf3Dwrite(packed, image, (cell % size.x) * sizeof(unsigned int), (cell / size.x) % size.y, cell / (size.x * size.y), cudaBoundaryModeZero);
    }
    Interop::Interop(node::Runtime& state, SharedVolume&& volume)
        : runtime(state), particle_emitters(state.solver->stream, state.solver->pool.as_ref()) {
        for (int i = 0; i < 2; ++i) {
            for (int level = 0; level < 3; ++level) {
                if (!volume.memory[i][level]) continue;
                auto size = runtime.solver->grid.size;
                if (level < 2) {
                    auto field = !level && runtime.domain.upscale > 1 ? runtime.solver->grid.upscaled_scalars[i] : i ? runtime.solver->grid.next.scalars : runtime.solver->grid.state.scalars;
                    size = field.size;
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
                CloseHandle(volume.memory[i][level]);
                volume.memory[i][level] = nullptr;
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
                    resource.resType = cudaResourceTypeArray;
                    resource.res.array.array = array;
                    if (auto error = cudaCreateSurfaceObject(&particle_light[i], &resource); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                }
            }
        }
        cudaExternalSemaphoreHandleDesc semaphore{};
        semaphore.type                = cudaExternalSemaphoreHandleTypeTimelineSemaphoreWin32;
        semaphore.handle.win32.handle = volume.ready;
        if (auto error = cudaImportExternalSemaphore(&ready, &semaphore); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        CloseHandle(volume.ready);
        volume.ready = nullptr;
        semaphore.handle.win32.handle = volume.consumed;
        if (auto error = cudaImportExternalSemaphore(&consumed, &semaphore); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        CloseHandle(volume.consumed);
        volume.consumed = nullptr;
    }
    Interop::~Interop() {
        runtime.solver->synchronize();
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
        const auto& volume_particles = runtime.solver->particles;
        appearance.has_particle_light = appearance.has_particle_input && volume_particles.capacity &&
                                        std::ranges::any_of(volume_particles.sources, [](const auto& source) { return (source.physics.flags & 2) != 0; });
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
        if (appearance.has_particle_light) {
            std::vector<pyro::ParticleEmitter> emitters;
            emitters.reserve(volume_particles.sources.size());
            for (const auto& source : volume_particles.sources) emitters.push_back(source.physics);
            ::cuda::stream_ref execution_stream = runtime.solver->stream;
            if (particle_emitters.size() < emitters.size()) particle_emitters = ::cuda::make_buffer<pyro::ParticleEmitter>(execution_stream, runtime.solver->pool.as_ref(), emitters.size(), ::cuda::no_init);
            ::cuda::copy_bytes(execution_stream, ::cuda::std::span(emitters.data(), emitters.size()), ::cuda::std::span(particle_emitters.data(), emitters.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
            auto size = runtime.solver->grid.size;
            auto clear = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>());
            ::cuda::launch(execution_stream, clear, clear_particle_light_kernel, particle_light[slot], size);
            auto scatter = ::cuda::make_config(::cuda::grid_dims(dim3((volume_particles.capacity + 255) / 256)), ::cuda::block_dims<256>());
            ::cuda::launch(execution_stream, scatter, scatter_particle_light_kernel, particle_light[slot], size, volume_particles.minimum, volume_particles.maximum, volume_particles.storage.data(), volume_particles.capacity, particle_emitters.data(), static_cast<unsigned int>(emitters.size()));
        }
        cudaExternalSemaphoreSignalParams signal{};
        signal.params.fence.value = version;
        if (auto error = cudaSignalExternalSemaphoresAsync(&ready, &signal, 1, stream); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
    }
}
