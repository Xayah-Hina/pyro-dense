/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_PLAYBACK_BURST_CUH
#define PYRO_HEADLESS_PLAYBACK_BURST_CUH
#include "graph/definitions/burst_config.hpp"
#include <scene.cuh>
namespace headless {
    struct Pose;
    struct BurstState {
        double last_time{};
        double trigger_time{};
        bool previous_trigger{};
        void append(const node::BurstConfig& config, const std::array<float, 256>& growth, double time, float fps, float voxel_size, const Pose& parent, std::vector<pyro::DistanceOp>& destination);
    };
}
#endif
