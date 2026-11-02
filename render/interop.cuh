#ifndef PYRO_RENDER_INTEROP_CUH
#define PYRO_RENDER_INTEROP_CUH
#include <runtime.cuh>
namespace render {
    struct SharedVolume {
        void* memory[2]{};
        std::uint64_t allocation_bytes[2]{};
        void* ready{};
        void* consumed{};
    };
    struct Interop {
        node::Runtime& runtime;
        cudaExternalMemory_t memory[2]{};
        cudaMipmappedArray_t mapping[2]{};
        cudaArray_t destination[2]{};
        cudaArray_t source[2]{};
        cudaSurfaceObject_t first_surface{};
        cudaExternalSemaphore_t ready{};
        cudaExternalSemaphore_t consumed{};
        std::uint64_t publication{};
        std::uint64_t version{};
        unsigned int slot{};

        Interop(node::Runtime& runtime, const SharedVolume& volume);
        Interop(const Interop&)            = delete;
        Interop& operator=(const Interop&) = delete;
        ~Interop();
        void publish(const std::array<std::uint64_t, 2>& last_use);
    };
}
#endif
