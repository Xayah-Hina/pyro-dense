/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_NODE_BURST_CUH
#define PYRO_NODE_BURST_CUH
#include <array>
#include <scene.cuh>
namespace node {
    // ============================================================================
    // Burst Defaults
    // ============================================================================
    namespace burst_defaults {
        inline constexpr double element_count                      = 8;
        inline constexpr double seed                               = 0.0;
        inline constexpr int shape                                 = 0;
        inline constexpr bool relative_thickness                   = true;
        inline constexpr double thickness_percent                  = 10;
        inline constexpr double thickness                          = .5;
        inline constexpr bool relative_width                       = true;
        inline constexpr double width_percent                      = 10;
        inline constexpr double width                              = .5;
        inline constexpr std::array<double, 3> shape_rotation      = {};
        inline constexpr std::array<double, 3> rotation_randomness = {};
        inline constexpr int emission                              = 0;
        inline constexpr int distribution                          = 4;
        inline constexpr std::array<double, 3> extents             = {5, 5, .5};
        inline constexpr std::array<double, 2> initial_radius      = {2, 3};
        inline constexpr int size_distribution                     = 2;
        inline constexpr bool trigger                              = true;
        inline constexpr int trigger_order                         = 2;
        inline constexpr double burst_duration                     = .5;
        inline constexpr double interval                           = 2;
        inline constexpr std::array<double, 2> expansion_duration  = {.75, 2};
        inline constexpr std::array<double, 2> expansion_range     = {10, 100};
        inline constexpr double velocity_injection                 = 100;
        inline constexpr std::array<double, 3> position            = {};
        inline constexpr std::array<double, 3> rotation            = {};
    }

    struct BurstConfig {
        double element_count{burst_defaults::element_count};
        double seed{burst_defaults::seed};
        int shape{burst_defaults::shape};
        bool relative_thickness{burst_defaults::relative_thickness};
        double thickness_percent{burst_defaults::thickness_percent};
        double thickness{burst_defaults::thickness};
        bool relative_width{burst_defaults::relative_width};
        double width_percent{burst_defaults::width_percent};
        double width{burst_defaults::width};
        std::array<double, 3> shape_rotation{burst_defaults::shape_rotation};
        std::array<double, 3> rotation_randomness{burst_defaults::rotation_randomness};
        int emission{burst_defaults::emission};
        int distribution{burst_defaults::distribution};
        std::array<double, 3> extents{burst_defaults::extents};
        std::array<double, 2> initial_radius{burst_defaults::initial_radius};
        int size_distribution{burst_defaults::size_distribution};
        bool trigger{burst_defaults::trigger};
        int trigger_order{burst_defaults::trigger_order};
        double burst_duration{burst_defaults::burst_duration};
        double interval{burst_defaults::interval};
        std::array<double, 2> expansion_duration{burst_defaults::expansion_duration};
        std::array<double, 2> expansion_range{burst_defaults::expansion_range};
        double velocity_injection{burst_defaults::velocity_injection};
        std::array<double, 3> position{burst_defaults::position};
        std::array<double, 3> rotation{burst_defaults::rotation};
    };
    inline constexpr BurstConfig default_burst_config{};
    struct BurstState {
        double last_time{};
        double trigger_time{};
        bool previous_trigger{};
        void append(const BurstConfig& config, const std::array<float, 256>& growth, double time, float fps, float voxel_size, float3 parent_position, float4 parent_rotation, std::vector<pyro::DistanceOp>& destination);
    };
}
#endif
