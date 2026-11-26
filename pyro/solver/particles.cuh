/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
 */

#ifndef PYRO_PARTICLES_CUH
#define PYRO_PARTICLES_CUH
#include "scene.cuh"
#include <cstdint>
namespace pyro {
    inline constexpr int default_particle_trail_group   = 1;
    inline constexpr int default_particle_trail_folding = 1;

    // ============================================================================
    // Packed Particle and Emitter Records
    // ============================================================================
    struct alignas(16) SimulationParticle {
        float3 position;
        unsigned int size_timeoffset;
        unsigned int velocity_xy;
        unsigned int velocityz_fuel;
        float current_lifetime;
        float lifetime;
        unsigned int color_xy;
        unsigned int color_zw;
        unsigned int display_color_xy;
        unsigned int display_color_zw;
        unsigned int packed_bounciness_sliding;
        unsigned int smoke_flames;
        unsigned int temperature_velocityscale;
        unsigned int occlusion_displaysize;
        float3 previous_position;
        unsigned int mass_physics;
        unsigned int id;
        unsigned int padding0;
        unsigned int padding1;
        unsigned int padding2;
    };
    struct alignas(16) ParticleEmitter {
        float fading_rate;
        float velocity_scale;
        float alpha_att;
        float particles_occlusion;
        float roundness;
        int blur_type;
        float velocity_limit;
        float sharpness;
        float fixed_size;
        int particles_color_filter_type;
        float part_smoke_fading_rate;
        float particles_filter_min;
        float particles_filter_max;
        float part_flames_fading_rate;
        float part_temperature_fading_rate;
        float part_fuel_fading_rate;
        float part_velocity_fading_rate;
        float part_bounce_randomization;
        float part_tightness;
        float4 particles_modulation_color;
        float part_display_scale;
        float part_gravity_intensity;
        float part_velocity_damping;
        float color_att;
        float part_colliders_repulsion_distance;
        float part_colliders_repulsion_intensity;
        int part_blend_type;
        int flags;
        int part_bound_type;
        int part_ground_type;
        float particles_color_boost;
        int curve_fade_id;
        int size_curve;
        int start_shape;
        int num_shapes;
        int seed;
        float part_unfreeze_min_simulation_force;
        float part_unfreeze_min_particles_force;
        float dummy2;
        float dummy3;
    };
    static_assert(sizeof(SimulationParticle) == 96);
    static_assert(sizeof(ParticleEmitter) == 176);

    // ============================================================================
    // Particle Spawn Configuration
    // ============================================================================
    struct ParticleSpawnConfig {
        int part_trail_group{default_particle_trail_group};
        int num_shapes{};
        int start_shapes{};
        float3 min_bounds{};
        float3 max_bounds{};
        int pool_size{};
        int emission_count{};
        int new_particles_infinite{};
        int new_particles_emission_start{};
        int new_particles_emission_end{};
        float3 spawn_position{};
        float4 spawn_rotation{};
        float3 spawn_previous_position{};
        float4 spawn_previous_rotation{};
        float3 spawn_penultimate_position{};
        float4 spawn_penultimate_rotation{};
        float particles_size{};
        float particles_mass{};
        float particles_physics{};
        float particles_lifetime{};
        float4 particles_initial_color{};
        float particles_alpha{};
        int particles_initial_color_type{};
        int particles_initial_temperature_type{};
        float particles_max_speed{};
        float particles_lifetime_rnd{};
        float particles_time_rnd{};
        float particles_size_rnd{};
        float particles_mass_rnd{};
        float particles_physics_rnd{};
        int emitter_index{};
        int emitter_seed{};
        float time_in_seconds{};
        float particles_inv_cycle_duration{};
        float particles_inv_noise_frequency{};
        float particles_noise_speed{};
        float reference_velocity{};

        // ============================================================================
        // Emission Patterns and Shapes
        // ============================================================================
        int emission_type{};
        int emission_style{};
        int emission_cond{};
        int entangled_count{};
        int clumped_count{};
        float clumped_size{};
        float particles_fading_probability{};
        float3 emission_box_size{};
        float emission_box_bevel{};
        float3 emission_ellipsoid_size{};
        float emission_sphere_radius{};
        float emission_cylinder_height{};
        float emission_cylinder_radius{};
        float emission_tube_thickness{};
        float emission_spiral_radius{};
        float emission_spiral_revolutions{};
        float emission_spiral_height{};
        float emission_spiral_pinching{};
        float emission_torus_minor_radius{};
        float emission_torus_major_radius{};
        bool emission_surface{};
        float emission_jitter{};
        bool inject_components{};
        bool emit_frozen{};

        // ============================================================================
        // Initial Velocity and Collision Response
        // ============================================================================
        int part_initial_velocity_type{};
        float3 part_cone_direction{};
        bool part_cone_inherited{};
        float3 pos_force_offset{};
        float3 part_min_speed{};
        float3 part_max_speed{};
        bool part_extreme_speed{};
        float part_cone_spread{};
        float part_cone_filled{};
        float part_cone_rounding{};
        float part_emit_min{};
        float part_emit_max{};
        float part_speed_scale{};
        float particles_velocity_transfer{};
        float particles_force_rnd_coherent{};
        float particles_bounciness_min{};
        float particles_bounciness_max{};
        float particles_friction_min{};
        float particles_friction_max{};
        float particles_occlusion{};

        // ============================================================================
        // Volume Injection Channels
        // ============================================================================
        float part_inject_smoke{};
        float part_inject_flames{};
        float part_inject_temperature_min{};
        float part_inject_temperature_max{};
        int part_inject_temperature_ramp{};
        float part_inject_fuel{};
        float part_inject_velocity{};
        float units_scale{};
    };
    struct ParticleSpawnParameters {
        ParticleSpawnConfig config;
        SimulationParticle* particles{};
        unsigned int* counter{};
        SceneQueries queries;
        Field<Format::half4> velocity;
        Field<Format::float1> curves;
        cudaTextureObject_t gradients{};
        unsigned int gradient_flags{};
    };

    // ============================================================================
    // Particle Dynamics Configuration and Inputs
    // ============================================================================
    struct ParticleDynamicsConfig {
        float part_trail_inertia{};
        float part_trail_inverted_ramp{};
        int part_trail_group{default_particle_trail_group};
        int part_trail_folding{default_particle_trail_folding};
        float part_trail_sphere_radius{};
        float part_trail_sphere_stretch{};
        float3 min_bounds{};
        float3 max_bounds{};
        float part_simulation_connected{};
        int forces_count{};
        float delta_time{};
        float units_scale{};
        float time_in_seconds{};
        int part_trail_type{};
    };
    struct ParticleDynamicsParameters {
        ParticleDynamicsConfig config;
        SimulationParticle* particles{};
        const ParticleEmitter* emitters{};
        const DistanceOp* particle_shapes{};
        const DistanceOp* collision_shapes{};
        Collider colliders[8]{};
        int collider_count{};
        unsigned int count{};
        SceneQueries queries;
        Field<Format::half4> velocity;
        Field<Format::float1> curves;
    };

    // ============================================================================
    // Compaction and Volume Injection Parameters
    // ============================================================================
    struct ParticleCompactionParameters {
        SimulationParticle* particles;
        unsigned int* indices;
        unsigned int* counters;
        unsigned int capacity;
        unsigned int start;
        unsigned int pool_size;
        unsigned int group_size;
    };
    struct ParticleInjectionParameters {
        const SimulationParticle* particles;
        const ParticleEmitter* emitters;
        unsigned int* accumulation;
        unsigned int count;
        float3 minimum;
        float3 maximum;
        int3 size;
        bool colored_smoke;
        Field<Format::float1> curves;
    };

    // ============================================================================
    // Particle Sources and Runtime State
    // ============================================================================
    struct ParticleSource {
        ParticleSpawnConfig spawn;
        ParticleEmitter physics;
        float rate;
        float burst_size;
        bool active;
        bool burst;
        explicit ParticleSource(const ParticleSpawnConfig& spawn, const ParticleEmitter& physics, float rate, float burst_size, bool active, bool burst)
            : spawn(spawn), physics(physics), rate(rate), burst_size(burst_size), active(active), burst(burst) {}
    };
    struct ParticleSourceState {
        double fraction{};
        bool burst{};
    };
    struct Particles {
        std::vector<ParticleSource> sources;
        std::vector<ParticleSourceState> source_states;
        ParticleDynamicsConfig dynamics;
        bool enabled{};
        bool inject{};
        float3 minimum{};
        float3 maximum{};
        std::vector<DistanceOp> shapes;
        Field<Format::float4> gradients;
        unsigned int gradient_flags{};

        // ============================================================================
        // Particle Pool and Device Buffers
        // ============================================================================
        unsigned int capacity{};
        unsigned int window_size{65536};
        unsigned int window_count{};
        unsigned int next_window{};
        unsigned int previous_group{1};
        unsigned int spawn_cursor{};
        unsigned int total_born{};
        ::cuda::buffer<SimulationParticle, ::cuda::mr::device_accessible> storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> indices;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> counters;
        ::cuda::buffer<ParticleEmitter, ::cuda::mr::device_accessible> emitters;
        ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> shape_storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> accumulation;
        Particles(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream);
        void reset();
        void upload_gradients(int2 size, ::cuda::std::span<const float4> values);
        void inject_volume(Grid& grid, const Scene& scene, bool colored_smoke, bool fast_upscaler);
        void advance(Grid& grid, const Scene& scene, float fps, float voxel_size, float time);

    private:
        ::cuda::device_memory_pool& pool;
        ::cuda::stream_ref stream;
        FieldStorage gradient_storage;

        static void spawn_particles(const ParticleSpawnParameters& params, ::cuda::stream_ref stream);
        static void update_particles(const ParticleDynamicsParameters& params, ::cuda::stream_ref stream);
        static void compact_particles(const ParticleCompactionParameters& params, ::cuda::stream_ref stream);
        static void inject_particles(const ParticleInjectionParameters& params, Grid& grid, bool fast_upscaler, ::cuda::stream_ref stream);
    };
}
#endif
