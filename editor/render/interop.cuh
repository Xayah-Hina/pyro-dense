/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-09
 */

#ifndef PYRO_RENDER_INTEROP_CUH
#define PYRO_RENDER_INTEROP_CUH
#include "shared_volume.cuh"
#include <runtime.cuh>
namespace render {
    struct Interop {
        node::Runtime& runtime;
        cudaExternalMemory_t memory[2][3]{};
        cudaMipmappedArray_t mapping[2][3]{};
        cudaArray_t destination[2][2]{};
        cudaSurfaceObject_t particle_light[2]{};
        ::cuda::buffer<pyro::ParticleEmitter, ::cuda::mr::device_accessible> particle_emitters;
        cudaArray_t source[2][2]{};
        cudaSurfaceObject_t first_surface[2]{};
        cudaExternalSemaphore_t ready{};
        cudaExternalSemaphore_t consumed{};
        std::uint64_t publication{};
        std::uint64_t version{};
        unsigned int slot{};
        Interop(node::Runtime& runtime, const SharedVolume& volume);
        Interop(const Interop&)            = delete;
        Interop& operator=(const Interop&) = delete;
        ~Interop();
        void wait_for_render(std::uint64_t render_version);
        void publish(const std::array<std::uint64_t, 2>& last_use);
    };
}
#endif
