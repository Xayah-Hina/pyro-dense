#ifndef PYRO_NODE_PLAYBACK_CUH
#define PYRO_NODE_PLAYBACK_CUH
#include <array>
#include <cstdint>
namespace node {
    struct Playback {
        std::int64_t frame{};
        std::int64_t local{};
        std::int64_t cycle{};
        std::int64_t effective{};
        double time{};
        double synchronized_time{};
        float weight{};
        bool step{};
        bool reset{};
        bool secondary{};
        bool capture{};
        bool restore{};
        bool blend{};
        bool swap_first{};
        bool swap_blend{};

        void advance(int mode, std::array<double, 2> bounds, double repeat, int blending, int curve, double fps, bool freeze);
    };
}
#endif
