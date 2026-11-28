/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#include "shared_volume.hpp"
#include <Windows.h>
#include <utility>

namespace render {
    SharedVolume::SharedVolume(SharedVolume&& other) noexcept
        : memory(std::exchange(other.memory, {})),
          allocation_bytes(other.allocation_bytes),
          ready(std::exchange(other.ready, nullptr)),
          consumed(std::exchange(other.consumed, nullptr)) {}
    SharedVolume::~SharedVolume() {
        for (const auto& slot : memory)
            for (auto handle : slot)
                if (handle) CloseHandle(handle);
        if (ready) CloseHandle(ready);
        if (consumed) CloseHandle(consumed);
    }
}
