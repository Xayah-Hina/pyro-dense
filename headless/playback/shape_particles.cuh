/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_PLAYBACK_SHAPE_PARTICLES_CUH
#define PYRO_HEADLESS_PLAYBACK_SHAPE_PARTICLES_CUH
#include "graph/evaluation.hpp"
#include <scene.cuh>
namespace headless {
    struct ShapeParticle {
        float init_lifetime{};
        float init_size{};
        float current_life{};
        float size{};
        float dragging{};
        float3 position{};
        float3 velocity{};
        int id{};
        float3 rotational_speed{};
        unsigned int feedback_collision{};
        float3 feedback_velocity{};
        float3 feedback_normal{};
        float3 feedback_position{};
        float impact_intensity{};
        float impact_stored_size{};
        float3 impact_position{};
    };
    static_assert(sizeof(ShapeParticle) == 120);
    struct ShapeParticlesConfig {
        bool shape_active;
        bool emission;
        int spawn_type;
        double spawn_rate;
        double time_between_bursts;
        double burst_size;
        double seed;
        int initial_pos_type;
        std::array<double, 3> pos_range;
        double pos_radius;
        bool pos_surface;
        int initial_speed_type;
        std::array<double, 3> min_speed;
        std::array<double, 3> max_speed;
        bool extreme_speed;
        std::array<double, 3> cone_direction;
        double cone_spread;
        double emit_min;
        double emit_max;
        double speed_scale;
        std::array<double, 2> size_range;
        std::array<double, 2> life_range;
        std::array<double, 2> dragging_pc_range;
        std::array<double, 2> chaos_range;
        std::array<double, 3> min_init_rotation_speed;
        std::array<double, 3> max_init_rotation_speed;
        double gravity;
        double advection;
        double tightness;
        double collisions_friction;
        double collisions_bounce;
        double collisions_transfer;
        double impact_decay;
        double impact_scale;
        double impact_life_reduction;
        double impact_velocity_scale_life_reduction;
        double impact_velocity_scale_size;
        std::array<int, 7> collision_modes;
        std::array<bool, 5> curve_enabled;
        std::array<int, 5> curve_modes;
        node::Transform transform;
        static ShapeParticlesConfig from_node(const node::Node& item, std::span<const node::Value> values, const node::Transform& transform);

    private:
        ShapeParticlesConfig() = default;
    };
    struct ShapeParticlesState {
        std::uint64_t id{};
        bool has_bursted{};
        float emission_accum{};
        float next_burst{};
        std::vector<ShapeParticle> particles;
        std::size_t offset{};
        std::array<int, 5> curve_modes{-1, -1, -1, -1, -1};
        std::array<std::array<float, 256>, 5> curves{};
        void advance(const ShapeParticlesConfig& config, double time, float timestep, float3 minimum, float3 maximum);
        void append(const ShapeParticlesConfig& config, float voxel_size, float3 grid_offset, std::vector<pyro::Particle>& destination);
        void apply_feedback(std::span<const pyro::ShapeParticleFeedback> feedback, float voxel_size, const std::array<double, 3>& minimum);
    };
}
#endif
