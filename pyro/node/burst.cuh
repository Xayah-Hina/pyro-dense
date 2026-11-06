/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#ifndef PYRO_NODE_BURST_CUH
#define PYRO_NODE_BURST_CUH
#include <array>
#include <scene.cuh>
namespace node {
    struct BurstConfig {
        double element_count{8};
        double seed{};
        int shape{};
        bool relative_thickness{true};
        double thickness_percent{10};
        double thickness{.5};
        bool relative_width{true};
        double width_percent{10};
        double width{.5};
        std::array<double, 3> shape_rotation{};
        std::array<double, 3> rotation_randomness{};
        int emission{};
        int distribution{4};
        std::array<double, 3> extents{5, 5, .5};
        std::array<double, 2> initial_radius{2, 3};
        int size_distribution{2};
        bool trigger{true};
        int trigger_order{2};
        double burst_duration{.5};
        double interval{2};
        std::array<double, 2> expansion_duration{.75, 2};
        std::array<double, 2> expansion_range{10, 100};
        double velocity_injection{100};
        std::array<double, 3> position{};
        std::array<double, 3> rotation{};
        std::array<float, 256> growth;
        BurstConfig();
    };
    struct BurstState {
        double last_time{};
        double trigger_time{};
        bool previous_trigger{};
        void append(const BurstConfig& config, double time, float fps, float voxel_size, float3 parent_position, float4 parent_rotation, std::vector<pyro::DistanceOp>& destination);
    };
}
#endif
