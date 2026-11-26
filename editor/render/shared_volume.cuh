/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_RENDER_SHARED_VOLUME_CUH
#define PYRO_RENDER_SHARED_VOLUME_CUH
#include <array>
#include <cstdint>
namespace render {
    struct Interop;
    struct SharedVolume {
        explicit SharedVolume(const std::array<std::array<void*, 3>, 2>& memory, const std::array<std::array<std::uint64_t, 3>, 2>& allocation_bytes, void* ready, void* consumed)
            : memory(memory),
              allocation_bytes(allocation_bytes),
              ready(ready),
              consumed(consumed) {}
        SharedVolume(const SharedVolume&)            = delete;
        SharedVolume& operator=(const SharedVolume&) = delete;
        SharedVolume(SharedVolume&&)                 = delete;
        SharedVolume& operator=(SharedVolume&&)      = delete;

    private:
        friend struct Interop;
        std::array<std::array<void*, 3>, 2> memory;
        std::array<std::array<std::uint64_t, 3>, 2> allocation_bytes;
        void* ready;
        void* consumed;
    };
}
#endif
