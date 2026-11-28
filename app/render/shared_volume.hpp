/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_RENDER_SHARED_VOLUME_HPP
#define PYRO_RENDER_SHARED_VOLUME_HPP
#include <array>
#include <cstdint>
namespace render {
    struct SharedVolume {
        std::array<std::array<void*, 3>, 2> memory{};
        std::array<std::array<std::uint64_t, 3>, 2> allocation_bytes{};
        void* ready{};
        void* consumed{};
        SharedVolume()                               = default;
        SharedVolume(const SharedVolume&)            = delete;
        SharedVolume& operator=(const SharedVolume&) = delete;
        SharedVolume(SharedVolume&& other) noexcept;
        ~SharedVolume();
    };
}
#endif
