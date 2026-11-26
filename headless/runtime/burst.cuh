/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_RUNTIME_BURST_CUH
#define PYRO_HEADLESS_RUNTIME_BURST_CUH
#include "graph/definitions/shapes.hpp"
#include <scene.cuh>
namespace node {
    struct Pose;
    struct BurstState {
        double last_time{};
        double trigger_time{};
        bool previous_trigger{};
        void append(const BurstConfig& config, const std::array<float, 256>& growth, double time, float fps, float voxel_size, const Pose& parent, std::vector<pyro::DistanceOp>& destination);
    };
}
#endif
