/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#ifndef PYRO_RENDER_INTEROP_CUH
#define PYRO_RENDER_INTEROP_CUH
#include "appearance.hpp"
#include "shared_volume.hpp"
#include <particles.cuh>
#include <span>
namespace render {
    struct Interop {
        std::uint64_t version{};
        unsigned int slot{};
        Interop(const pyro::Grid& grid, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, const SharedVolume& volume);
        Interop(const Interop&)            = delete;
        Interop& operator=(const Interop&) = delete;
        ~Interop();
        void publish(const pyro::Particles& particles, std::span<const ParticleLight> lights, std::uint64_t volume_version, const std::array<std::uint64_t, 2>& last_use);

    private:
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
        std::vector<ParticleLight> published_lights;

        Interop(const pyro::Grid& grid, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool);
    };
}
#endif
