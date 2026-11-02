#include "playback.cuh"
#include <algorithm>
#include <cmath>
namespace node {
    void Playback::advance(int mode, std::array<double, 2> bounds, double repeat, int blending, int curve, double fps, bool freeze) {
        reset = mode == 2 && frame >= static_cast<std::int64_t>(repeat);
        if (reset) {
            frame = 0;
            time = 0;
        } else {
            ++frame;
            time += 1.0 / static_cast<float>(fps);
        }
        step = !reset && (mode == 1 || !freeze);
        auto first = static_cast<std::int64_t>(bounds[0]);
        auto last = static_cast<std::int64_t>(bounds[1]);
        auto length = last - first;
        auto offset = mode == 1 ? std::max<std::int64_t>(0, frame - first) : 0;
        local = offset % (length + 1);
        cycle = offset / (length + 1);
        effective = mode == 1 ? std::min(first, frame) + local : frame;
        bool looping = mode == 1 && frame >= first;
        secondary = step && looping;
        restore = secondary && local == 0;
        capture = restore && cycle == 0;
        blend = step && cycle != 0;
        swap_first = looping && blending == 0;
        swap_blend = mode == 1 && blending == 2 && frame > last;
        weight = static_cast<float>(local) / static_cast<float>(length);
        if (looping && local == 0) {
            if (cycle == 0) synchronized_time = time;
            else time = synchronized_time;
        }
        if (!blend) return;
        switch (curve) {
        case 1: weight = (weight * weight) * 3.f - std::pow(weight, 3.f) * 2.f; break;
        case 2: weight = std::pow(weight, 4.f) * 3.f - std::pow(weight, 6.f) * 2.f; break;
        case 3: weight *= weight; break;
        case 4: weight = std::pow(weight, 3.f); break;
        case 5: weight = std::pow(weight, 5.f); break;
        }
    }
}
