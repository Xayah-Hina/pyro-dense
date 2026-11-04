#ifndef PYRO_RENDER_SHARED_VOLUME_CUH
#define PYRO_RENDER_SHARED_VOLUME_CUH
#include <cstdint>
namespace render {
    struct SharedVolume {
        void* memory[2][2]{};
        std::uint64_t allocation_bytes[2][2]{};
        void* ready{};
        void* consumed{};
    };
}
#endif
