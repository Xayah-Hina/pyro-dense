/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_RENDER_INTEROP_CUH
#define PYRO_RENDER_INTEROP_CUH
#include "scene.hpp"
#include "shared_volume.hpp"
#include <particles.cuh>
namespace render {
    struct Interop {
        const pyro::Grid& grid;
        ::cuda::stream_ref stream;
        ::cuda::device_memory_pool& pool;
        cudaExternalMemory_t memory[2][3]{};
        cudaMipmappedArray_t mapping[2][3]{};
        cudaArray_t destination[2][2]{};
        cudaSurfaceObject_t particle_light[2]{};
        ::cuda::buffer<ParticleLight, ::cuda::mr::device_accessible> particle_emitters;
        cudaArray_t source[2][2]{};
        cudaSurfaceObject_t first_surface[2]{};
        cudaExternalSemaphore_t ready{};
        cudaExternalSemaphore_t consumed{};
        std::uint64_t publication{};
        std::uint64_t version{};
        unsigned int slot{};
        Interop(const pyro::Grid& grid, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, const SharedVolume& volume);
        Interop(const Interop&)            = delete;
        Interop& operator=(const Interop&) = delete;
        ~Interop();
        void wait_for_render(std::uint64_t render_version);
        void publish(const pyro::Particles& particles, std::span<const ParticleLight> lights, std::uint64_t volume_version, const std::array<std::uint64_t, 2>& last_use);

    private:
        Interop(const pyro::Grid& grid, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool);
    };
}
#endif
