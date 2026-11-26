/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph/graph.hpp"
#include "shapes.hpp"

namespace node {
    constexpr std::pair<std::string_view, Value> default_shape_particles_parameters[]{
        {"size_scale_life_interpolation", 1},
        {"advection_scale_life_interpolation", 1},
        {"tightness_scale_life_interpolation", 1},
        {"drag_scale_life_interpolation", 1},
        {"chaos_scale_life_interpolation", 1},
        {"size_scale_by_life", false},
        {"advection_scale_by_life", false},
        {"tightness_scale_by_life", false},
        {"drag_scale_by_life", false},
        {"chaos_scale_by_life", false},
        {"position", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"rotation", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"spawn_type", 0},
        {"spawn_rate", 5.0},
        {"time_between_bursts", 1.0},
        {"burst_size", 10.0},
        {"emission", true},
        {"seed", 100.0},
        {"min_speed", std::array<double, 3>{-3.0, -3.0, 8.0}},
        {"max_speed", std::array<double, 3>{3.0, 3.0, 12.0}},
        {"speed_scale", 1.0},
        {"capsules", true},
        {"capsules_stretching", 150.0},
        {"extreme_speed", false},
        {"initial_speed_type", 0},
        {"initial_pos_type", 0},
        {"pos_range", std::array<double, 3>{1.5, 1.5, 1.5}},
        {"pos_radius", 0.5},
        {"pos_surface", false},
        {"cone_direction", std::array<double, 3>{0.0, 0.0, 1.0}},
        {"cone_spread", 45.0},
        {"emit_min", 2.0},
        {"emit_max", 5.0},
        {"size_range", std::array<double, 2>{0.3, 0.6}},
        {"life_range", std::array<double, 2>{1.5, 3.0}},
        {"dragging_pc_range", std::array<double, 2>{0.0, 0.0}},
        {"chaos_range", std::array<double, 2>{0.0, 0.0}},
        {"force_pc", 100.0},
        {"gravity", -6.0},
        {"min_init_rotation_speed", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"max_init_rotation_speed", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"impact_decay", 0.1},
        {"impact_velocity_scale_life_reduction", 0.0},
        {"impact_velocity_scale_size", 0.0},
        {"impact_life_reduction", 0.0},
        {"impact_scale", 300.0},
        {"advection", 0.0},
        {"tightness", 0.0},
        {"collisions_friction", 15.0},
        {"collisions_transfer", 0.0},
        {"collisions_bounce", 80.0},
        {"collisions_shapes", 0},
        {"collisions_z_minus", 0},
        {"collisions_z_plus", 0},
        {"collisions_y_minus", 0},
        {"collisions_y_plus", 0},
        {"collisions_x_minus", 0},
        {"collisions_x_plus", 0},
    };
    constexpr std::pair<std::string_view, Value> default_emitter_particles_parameters[]{
        {"part_gravity_intensity", 10.0},
        {"part_velocity_damping", 10.0},
        {"position", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"rotation", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"part_emission_rate", 125000.0},
        {"part_emitter_active", true},
        {"seed", 0.0},
        {"part_emission_burst_size", 1000000.0},
        {"part_emitter_burst", false},
        {"part_emitter_burst_reset", false},
        {"part_type", 0},
        {"part_blend_type", 0},
        {"part_emission_cond", 0},
        {"part_emission_style", 0},
        {"part_style_entangled_count", 5000.0},
        {"part_style_clumped_count", 5000.0},
        {"part_style_clumped_size", 10.0},
        {"part_emission_density", 50.0},
        {"part_emission_cluster_size", 0.3},
        {"part_emission_velocity_ref", 0.3},
        {"particles_physics_limits", std::array<double, 2>{55.0, 75.0}},
        {"particles_mass_limits", std::array<double, 2>{0.8, 1.0}},
        {"particles_size_limits", std::array<double, 2>{0.015, 0.025}},
        {"part_display_scale", 100.0},
        {"particles_lifetime_limits", std::array<double, 2>{3.0, 4.0}},
        {"particles_initial_color_type", 0},
        {"particles_initial_temperature_type", 0},
        {"particles_color_filter_type", 0},
        {"particles_color_filter_flip", false},
        {"particles_filter_life_limits", std::array<double, 2>{0.0, 1.0}},
        {"particles_filter_size_limits", std::array<double, 2>{0.001, 0.015}},
        {"particles_filter_speed_limits", std::array<double, 2>{0.0, 10.0}},
        {"particles_initial_color", std::array<double, 4>{0.75, 0.75, 0.75, 1.0}},
        {"particles_modulation_color", std::array<double, 4>{1.0, 1.0, 1.0, 1.0}},
        {"particles_color_boost", 500.0},
        {"particles_alpha", 80.0},
        {"particles_alpha_att", 100.0},
        {"particles_color_att", 0.0},
        {"particles_time_rnd", 0.0},
        {"particles_cycle_duration", 1.0},
        {"particles_max_speed", 1.0},
        {"particles_noise_frequency", 1.0},
        {"particles_noise_speed", 0.0},
        {"particles_fading_rate", 100.0},
        {"part_smoke_fading_rate", 0.0},
        {"part_flames_fading_rate", 0.0},
        {"part_temperature_fading_rate", 0.0},
        {"part_fuel_fading_rate", 0.0},
        {"part_bounce_randomization", 0.0},
        {"part_tightness", 0.0},
        {"part_velocity_fading_rate", 0.0},
        {"particles_fading_probability", 0.0},
        {"particles_velocity_scale", 100.0},
        {"particles_render_type", 0},
        {"particles_blur_type", 0},
        {"particles_velocity_limit", 25.0},
        {"particles_sharpness", 0.0},
        {"particles_roundness", 0.0},
        {"part_emission_jitter", 0.0},
        {"part_emission_frozen", false},
        {"part_unfreeze_with_collision", false},
        {"part_pause_until_unfreeze", false},
        {"part_unfreeze_with_mask", false},
        {"part_unfreeze_min_simulation_force", 5.0},
        {"part_unfreeze_min_particles_force", 5.0},
        {"part_emission_surface", false},
        {"part_cone_inherited", false},
        {"part_cone_direction", std::array<double, 3>{0.0, 0.0, 1.0}},
        {"pos_force_offset", std::array<double, 3>{0.0, 0.0, 0.0}},
        {"part_cone_spread", 45.0},
        {"part_cone_filled", 100.0},
        {"part_cone_rounding", 100.0},
        {"part_emit_limits", std::array<double, 2>{2.0, 5.0}},
        {"part_min_speed", std::array<double, 3>{-3.0, -3.0, 8.0}},
        {"part_max_speed", std::array<double, 3>{3.0, 3.0, 12.0}},
        {"part_speed_scale", 1.0},
        {"particles_velocity_transfer", 100.0},
        {"part_colliders_repulsion_distance", 0.0},
        {"part_colliders_repulsion_intensity", 0.0},
        {"part_inject_smoke", 0.0},
        {"part_inject_temperature", std::array<double, 2>{2000.0, 6000.0}},
        {"part_uniform_temperature", 4000.0},
        {"part_inject_fuel", 0.0},
        {"part_inject_flames", 0.0},
        {"part_inject_velocity", 0.0},
        {"particles_bounciness_limits", std::array<double, 2>{50.0, 75.0}},
        {"particles_friction_limits", std::array<double, 2>{20.0, 30.0}},
        {"particles_occlusion", 100.0},
        {"particles_force_rnd_coherent", 0.0},
        {"part_render", true},
        {"part_inject_light", true},
        {"part_inject_occlusion", true},
        {"part_extreme_speed", false},
        {"part_initial_velocity_type", 0},
        {"part_injection", true},
        {"part_bound_type", 0},
        {"part_ground_type", 3},
    };

    constexpr OutputDefinition emitter_particles_outputs[]{
        {"Particle Emitter", Payload::emitter},
    };
    constexpr PortDefinition emitter_particles_inputs[]{
        {Port::first, "Shape", Payload::shape, true},
        {Port::shapes, "Mask Shapes", Payload::shape, true},
    };
    constexpr ParameterSpec emitter_particles_fields[]{
        {"part_gravity_intensity", ParameterRange{-100, 100, 1, 0u}, {"Gravity intensity", "Dynamics", "", "m/s^2", 1, Widget::number}},
        {"part_velocity_damping", ParameterRange{0, 250, 1, 0u}, {"Velocity damping", "Dynamics", "", "%", 1, Widget::number}},
        {"part_emission_rate", ParameterRange{0, 1000000, 4, 0u}, {"Emission rate", "Emission", "", "1/s", 1, Widget::number}},
        {"part_emitter_active", ParameterRange{0, 0, 1, 0u}, {"Emission active", "Emission", "", "", 1, Widget::toggle}},
        {"seed", ParameterRange{0, 1000000, 1, 0u}, {"Seed", "Emission", "", "", 1, Widget::number}},
        {"part_emission_burst_size", ParameterRange{0, 5000000, 4, 0u}, {"Burst count", "Emission", "", "", 1, Widget::number}},
        {"part_emitter_burst", ParameterRange{0, 0, 1, 0u}, {"Burst trigger", "Emission", "", "", 1, Widget::toggle}},
        {"part_emission_cond", ParameterRange{0, 0, 1, 5u}, {"Emission cond", "Emission", "Always|Above velocity|Below velocity|Inside mask|Outside mask", "", 1, Widget::choice}},
        {"part_emission_style", ParameterRange{0, 0, 1, 3u}, {"Emission style", "Emission", "Independent|Entangled|Clumped", "", 1, Widget::choice}},
        {"part_style_entangled_count", ParameterRange{1, 20000, 1, 0u}, {"Entangled group size", "Emission", "", "", 1, Widget::number}},
        {"part_style_clumped_count", ParameterRange{1, 20000, 1, 0u}, {"Clump size", "Emission", "", "", 1, Widget::number}},
        {"part_style_clumped_size", ParameterRange{0, 100, 1, 0u}, {"Clump spread", "Emission", "", "%", 1, Widget::number}},
        {"part_emission_velocity_ref", ParameterRange{0, 15, 1, 0u}, {"Velocity threshold", "Emission", "", "m/s", 1, Widget::number}},
        {"particles_physics_limits", ParameterRange{0, 100, 1, 0u}, {"Physics influence range", "Dynamics", "", "%", 1, Widget::number}},
        {"particles_mass_limits", ParameterRange{0, 1, 1, 0u}, {"Mass range", "Dynamics", "", "", 1, Widget::number}},
        {"particles_size_limits", ParameterRange{0.001, 0.1, 1, 0u}, {"Size range", "Size", "", "m", 1, Widget::number}},
        {"particles_lifetime_limits", ParameterRange{0.01, 20, 1, 0u}, {"Lifetime range", "Life", "", "s", 1, Widget::number}},
        {"particles_initial_color_type", ParameterRange{0, 0, 1, 8u}, {"Color mapping", "Color Mapping", "Constant|Random|Random Y|Random X|Noise|Cycle|Ping-pong|Speed", "", 1, Widget::choice}},
        {"particles_initial_temperature_type", ParameterRange{0, 0, 1, 8u}, {"Temperature mapping", "Injection", "Constant|Random|Random Y|Random X|Noise|Cycle|Ping-pong|Speed", "", 1, Widget::choice}},
        {"particles_initial_color", ParameterRange{0, 1, 1, 0u}, {"Initial color", "Color Mapping", "", "", 1, Widget::color}},
        {"particles_alpha", ParameterRange{0, 100, 1, 0u}, {"Opacity", "Color Mapping", "", "%", 1, Widget::number}},
        {"particles_time_rnd", ParameterRange{0, 200, 1, 0u}, {"Time randomization", "Color Mapping", "", "", 1, Widget::number}},
        {"particles_cycle_duration", ParameterRange{0.001, 10, 1, 0u}, {"Cycle duration", "Color Mapping", "", "s", 1, Widget::number}},
        {"particles_max_speed", ParameterRange{0.01, 3, 1, 0u}, {"Speed mapping maximum", "Velocity", "", "m/s", 1, Widget::number}},
        {"particles_noise_frequency", ParameterRange{0.001, 25, 1, 0u}, {"Noise frequency", "Color Mapping", "", "", 1, Widget::number}},
        {"particles_noise_speed", ParameterRange{0, 10, 1, 0u}, {"Noise speed", "Color Mapping", "", "", 1, Widget::number}},
        {"particles_fading_rate", ParameterRange{0, 250, 1, 0u}, {"Fading rate", "Life", "", "%", 1, Widget::number}},
        {"part_smoke_fading_rate", ParameterRange{0, 500, 1, 0u}, {"Smoke fading rate", "Life", "", "%", 1, Widget::number}},
        {"part_flames_fading_rate", ParameterRange{0, 500, 1, 0u}, {"Flames fading rate", "Life", "", "%", 1, Widget::number}},
        {"part_temperature_fading_rate", ParameterRange{0, 500, 1, 0u}, {"Temperature fading rate", "Life", "", "%", 1, Widget::number}},
        {"part_fuel_fading_rate", ParameterRange{0, 500, 1, 0u}, {"Fuel fading rate", "Life", "", "%", 1, Widget::number}},
        {"part_bounce_randomization", ParameterRange{0, 100, 1, 0u}, {"Bounce randomization", "Collisions", "", "%", 1, Widget::number}},
        {"part_tightness", ParameterRange{0, 100, 1, 0u}, {"Tightness", "Dynamics", "", "%", 1, Widget::number}},
        {"part_velocity_fading_rate", ParameterRange{0, 500, 1, 0u}, {"Velocity fading rate", "Life", "", "%", 1, Widget::number}},
        {"particles_fading_probability", ParameterRange{0, 100, 1, 0u}, {"Fading probability", "Life", "", "%", 1, Widget::number}},
        {"particles_velocity_scale", ParameterRange{0, 500, 1, 0u}, {"Velocity scale", "Emission", "", "", 1, Widget::number}},
        {"part_emission_jitter", ParameterRange{0, 2, 1, 0u}, {"Emission jitter", "Emission", "", "", 1, Widget::number}},
        {"part_emission_frozen", ParameterRange{0, 0, 1, 0u}, {"Initially frozen", "Freeze", "", "", 1, Widget::toggle}},
        {"part_unfreeze_with_collision", ParameterRange{0, 0, 1, 0u}, {"Unfreeze with collision", "Freeze", "", "", 1, Widget::toggle}},
        {"part_pause_until_unfreeze", ParameterRange{0, 0, 1, 0u}, {"Pause lifetime while frozen", "Freeze", "", "", 1, Widget::toggle}},
        {"part_unfreeze_with_mask", ParameterRange{0, 0, 1, 0u}, {"Unfreeze with mask", "Freeze", "", "", 1, Widget::toggle}},
        {"part_unfreeze_min_simulation_force", ParameterRange{0, 5, 1, 0u}, {"Unfreeze min simulation force", "Freeze", "", "", 1, Widget::number}},
        {"part_unfreeze_min_particles_force", ParameterRange{0, 5, 1, 0u}, {"Unfreeze min particles force", "Freeze", "", "", 1, Widget::number}},
        {"part_emission_surface", ParameterRange{0, 0, 1, 0u}, {"Emission surface", "Emission", "", "", 1, Widget::toggle}},
        {"part_cone_inherited", ParameterRange{0, 0, 1, 0u}, {"Cone inherited", "Velocity", "", "", 1, Widget::toggle}},
        {"part_cone_direction", ParameterRange{-1, 1, 1, 0u}, {"Cone direction", "Velocity", "", "", 1, Widget::number}},
        {"pos_force_offset", ParameterRange{-5, 5, 1, 0u}, {"Pos force offset", "Velocity", "", "m", 1, Widget::number}},
        {"part_cone_spread", ParameterRange{0, 180, 1, 0u}, {"Cone spread", "Velocity", "", "deg", 1, Widget::number}},
        {"part_cone_filled", ParameterRange{0, 100, 1, 0u}, {"Cone filled", "Velocity", "", "", 1, Widget::number}},
        {"part_cone_rounding", ParameterRange{0, 100, 1, 0u}, {"Cone rounding", "Velocity", "", "", 1, Widget::number}},
        {"part_emit_limits", ParameterRange{0, 15, 1, 0u}, {"Speed range", "Velocity", "", "m/s", 1, Widget::number}},
        {"part_min_speed", ParameterRange{-20, 20, 1, 0u}, {"Minimum velocity", "Velocity", "", "m/s", 1, Widget::number}},
        {"part_max_speed", ParameterRange{-20, 20, 1, 0u}, {"Maximum velocity", "Velocity", "", "m/s", 1, Widget::number}},
        {"part_speed_scale", ParameterRange{0, 10, 1, 0u}, {"Speed scale", "Velocity", "", "", 1, Widget::number}},
        {"particles_velocity_transfer", ParameterRange{-250, 250, 1, 0u}, {"Emitter velocity transfer", "Velocity", "", "%", 1, Widget::number}},
        {"part_colliders_repulsion_distance", ParameterRange{0, 5, 1, 0u}, {"Colliders repulsion distance", "Collisions", "", "m", 1, Widget::number}},
        {"part_colliders_repulsion_intensity", ParameterRange{-250, 250, 1, 0u}, {"Colliders repulsion intensity", "Collisions", "", "", 1, Widget::number}},
        {"part_inject_smoke", ParameterRange{0, 100, 4, 0u}, {"Smoke amount", "Injection", "", "", 1, Widget::number}},
        {"part_inject_temperature", ParameterRange{0, 8000, 4, 0u}, {"Temperature range", "Injection", "", "K", 1, Widget::number}},
        {"part_uniform_temperature", ParameterRange{0, 8000, 4, 0u}, {"Temperature", "Injection", "", "K", 1, Widget::number}},
        {"part_inject_fuel", ParameterRange{0, 100, 4, 0u}, {"Fuel amount", "Injection", "", "", 1, Widget::number}},
        {"part_inject_flames", ParameterRange{0, 100, 4, 0u}, {"Flames amount", "Injection", "", "", 1, Widget::number}},
        {"part_inject_velocity", ParameterRange{0, 200, 4, 0u}, {"Velocity amount", "Injection", "", "", 1, Widget::number}},
        {"particles_bounciness_limits", ParameterRange{0, 100, 1, 0u}, {"Bounciness limits", "Collisions", "", "", 1, Widget::number}},
        {"particles_friction_limits", ParameterRange{0, 100, 1, 0u}, {"Friction limits", "Collisions", "", "%", 1, Widget::number}},
        {"particles_occlusion", ParameterRange{0, 200, 1, 0u}, {"Occlusion", "Emission", "", "%", 1, Widget::number}},
        {"particles_force_rnd_coherent", ParameterRange{0, 100, 1, 0u}, {"Force rnd coherent", "Velocity", "", "%", 1, Widget::number}},
        {"part_extreme_speed", ParameterRange{0, 0, 1, 0u}, {"Extreme speed", "Velocity", "", "", 1, Widget::toggle}},
        {"part_initial_velocity_type", ParameterRange{0, 0, 1, 4u}, {"Initial velocity", "Velocity", "Emitter motion|Velocity range|Radial|Cone", "", 1, Widget::choice}},
        {"part_injection", ParameterRange{0, 0, 1, 0u}, {"Inject into volume", "Injection", "", "", 1, Widget::toggle}},
        {"part_bound_type", ParameterRange{0, 0, 1, 4u}, {"Bound type", "Collisions", "Open|Kill|Stop|Bounce", "", 1, Widget::choice}},
        {"part_ground_type", ParameterRange{0, 0, 1, 4u}, {"Ground type", "Collisions", "Open|Kill|Stop|Bounce", "", 1, Widget::choice}},
        {"position", ParameterRange{-50, 50, 1, 0u}},
        {"rotation", ParameterRange{-360, 360, 1, 0u}},
        {"part_emitter_burst_reset", ParameterRange{0, 0, 1, 0u}},
        {"part_type", ParameterRange{0, 0, 1, 2u}},
        {"part_blend_type", ParameterRange{0, 0, 1, 3u}},
        {"part_emission_density", ParameterRange{0, 100, 1, 0u}},
        {"part_emission_cluster_size", ParameterRange{0, 0.75, 1, 0u}},
        {"part_display_scale", ParameterRange{1, 500, 4, 0u}},
        {"particles_color_filter_type", ParameterRange{0, 0, 1, 4u}},
        {"particles_color_filter_flip", ParameterRange{0, 0, 1, 0u}},
        {"particles_filter_life_limits", ParameterRange{0, 1, 1, 0u}},
        {"particles_filter_size_limits", ParameterRange{0, 0.1, 1, 0u}},
        {"particles_filter_speed_limits", ParameterRange{0, 20, 1, 0u}},
        {"particles_modulation_color", ParameterRange{0, 1, 1, 0u}, {}, Change::volume},
        {"particles_color_boost", ParameterRange{1, 50000, 4, 0u}, {}, Change::volume},
        {"particles_alpha_att", ParameterRange{0, 100, 1, 0u}},
        {"particles_color_att", ParameterRange{0, 100, 1, 0u}, {}, Change::volume},
        {"particles_render_type", ParameterRange{0, 0, 1, 4u}},
        {"particles_blur_type", ParameterRange{0, 0, 1, 4u}},
        {"particles_velocity_limit", ParameterRange{0, 100, 1, 0u}},
        {"particles_sharpness", ParameterRange{0, 100, 1, 0u}},
        {"particles_roundness", ParameterRange{0, 100, 1, 0u}},
        {"part_render", ParameterRange{0, 0, 1, 0u}},
        {"part_inject_light", ParameterRange{0, 0, 1, 0u}, {}, Change::volume},
        {"part_inject_occlusion", ParameterRange{0, 0, 1, 0u}},
        {"show_mask", {}, {}, Change::rendering},
    };

    constexpr OutputDefinition shape_particles_outputs[]{
        {"Shape", Payload::shape},
        {"Impact shape", Payload::shape},
    };
    constexpr ParameterSpec shape_particles_fields[]{
        {"size_scale_life_interpolation", ParameterRange{0, 0, 1, 4u}, {"Size interpolation", "Size", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
        {"advection_scale_life_interpolation", ParameterRange{0, 0, 1, 4u}, {"Advection interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
        {"tightness_scale_life_interpolation", ParameterRange{0, 0, 1, 4u}, {"Tightness interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
        {"drag_scale_life_interpolation", ParameterRange{0, 0, 1, 4u}, {"Drag interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
        {"chaos_scale_life_interpolation", ParameterRange{0, 0, 1, 4u}, {"Chaos interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
        {"size_scale_by_life", ParameterRange{0, 0, 1, 0u}, {"Size by life", "Life", "", "", 1, Widget::toggle}},
        {"advection_scale_by_life", ParameterRange{0, 0, 1, 0u}, {"Advection by life", "Life", "", "", 1, Widget::toggle}},
        {"tightness_scale_by_life", ParameterRange{0, 0, 1, 0u}, {"Tightness by life", "Life", "", "", 1, Widget::toggle}},
        {"drag_scale_by_life", ParameterRange{0, 0, 1, 0u}, {"Drag by life", "Life", "", "", 1, Widget::toggle}},
        {"chaos_scale_by_life", ParameterRange{0, 0, 1, 0u}, {"Chaos by life", "Life", "", "", 1, Widget::toggle}},
        {"spawn_type", ParameterRange{0, 0, 1, 3u}, {"Emission mode", "Emission", "Single burst|Repeated bursts|Continuous", "", 1, Widget::choice}},
        {"spawn_rate", ParameterRange{0, 50, 1, 0u}, {"Spawn rate", "Emission", "", "1/s", 1, Widget::number}},
        {"time_between_bursts", ParameterRange{0.01, 10, 1, 0u}, {"Burst interval", "Emission", "", "s", 1, Widget::number}},
        {"burst_size", ParameterRange{0, 64, 1, 0u}, {"Burst size", "Emission", "", "", 1, Widget::number}},
        {"emission", ParameterRange{0, 0, 1, 0u}, {"Emission enabled", "Emission", "", "", 1, Widget::toggle}},
        {"seed", ParameterRange{0, 1000, 1, 0u}, {"Seed", "Emission", "", "", 1, Widget::number}},
        {"min_speed", ParameterRange{-20, 20, 1, 0u}, {"Min speed", "Velocity", "", "m/s", 1, Widget::number}},
        {"max_speed", ParameterRange{-20, 20, 1, 0u}, {"Max speed", "Velocity", "", "m/s", 1, Widget::number}},
        {"speed_scale", ParameterRange{0, 10, 1, 0u}, {"Speed scale", "Velocity", "", "", 1, Widget::number}},
        {"capsules", ParameterRange{0, 0, 1, 0u}, {"Capsule shapes", "Size", "", "", 1, Widget::toggle}},
        {"capsules_stretching", ParameterRange{100, 1000, 1, 0u}, {"Capsules stretching", "Size", "", "%", 1, Widget::number}},
        {"extreme_speed", ParameterRange{0, 0, 1, 0u}, {"Extreme speed", "Velocity", "", "", 1, Widget::toggle}},
        {"initial_speed_type", ParameterRange{0, 0, 1, 3u}, {"Initial velocity", "Velocity", "Velocity range|Cone|Radial", "", 1, Widget::choice}},
        {"initial_pos_type", ParameterRange{0, 0, 1, 3u}, {"Spawn shape", "Spawn Shape", "Point|Box|Sphere", "", 1, Widget::choice}},
        {"pos_range", ParameterRange{0, 5, 1, 0u}, {"Box half extents", "Spawn Shape", "", "m", 1, Widget::number}},
        {"pos_radius", ParameterRange{0, 5, 1, 0u}, {"Sphere radius", "Spawn Shape", "", "m", 1, Widget::number}},
        {"pos_surface", ParameterRange{0, 0, 1, 0u}, {"Emit on surface", "Spawn Shape", "", "", 1, Widget::toggle}},
        {"cone_direction", ParameterRange{-1, 1, 1, 0u}, {"Cone direction", "Velocity", "", "", 1, Widget::number}},
        {"cone_spread", ParameterRange{0, 180, 1, 0u}, {"Cone spread", "Velocity", "", "deg", 1, Widget::number}},
        {"emit_min", ParameterRange{0, 15, 1, 0u}, {"Minimum speed", "Velocity", "", "m/s", 1, Widget::number}},
        {"emit_max", ParameterRange{0, 15, 1, 0u}, {"Maximum speed", "Velocity", "", "m/s", 1, Widget::number}},
        {"size_range", ParameterRange{0, 1.5, 1, 0u}, {"Size range", "Size", "", "m", 1, Widget::number}},
        {"life_range", ParameterRange{0, 5, 1, 0u}, {"Lifetime range", "Life", "", "s", 1, Widget::number}},
        {"dragging_pc_range", ParameterRange{0, 100, 1, 0u}, {"Drag range", "Dynamics", "", "%", 1, Widget::number}},
        {"chaos_range", ParameterRange{0, 100, 1, 0u}, {"Chaos range", "Dynamics", "", "", 1, Widget::number}},
        {"force_pc", ParameterRange{-1000, 1000, 1, 0u}, {"Force influence", "Dynamics", "", "%", 1, Widget::number}},
        {"gravity", ParameterRange{-15, 15, 1, 0u}, {"Gravity", "Dynamics", "", "m/s^2", 1, Widget::number}},
        {"min_init_rotation_speed", ParameterRange{-3600, 3600, 1, 0u}, {"Min init rotation speed", "Velocity", "", "deg/s", 1, Widget::number}},
        {"max_init_rotation_speed", ParameterRange{-3600, 3600, 1, 0u}, {"Max init rotation speed", "Velocity", "", "deg/s", 1, Widget::number}},
        {"impact_decay", ParameterRange{0, 2, 1, 0u}, {"Impact decay", "Impacts", "", "s", 1, Widget::number}},
        {"impact_velocity_scale_life_reduction", ParameterRange{0, 100, 1, 0u}, {"Impact speed lifetime loss", "Impacts", "", "", 1, Widget::number}},
        {"impact_velocity_scale_size", ParameterRange{0, 100, 1, 0u}, {"Impact speed size influence", "Impacts", "", "", 1, Widget::number}},
        {"impact_life_reduction", ParameterRange{0, 100, 1, 0u}, {"Impact life reduction", "Impacts", "", "", 1, Widget::number}},
        {"impact_scale", ParameterRange{100, 500, 1, 0u}, {"Impact scale", "Impacts", "", "%", 1, Widget::number}},
        {"advection", ParameterRange{0, 100, 1, 0u}, {"Advection", "Dynamics", "", "%", 1, Widget::number}},
        {"tightness", ParameterRange{0, 100, 1, 0u}, {"Tightness", "Dynamics", "", "%", 1, Widget::number}},
        {"collisions_friction", ParameterRange{0, 100, 1, 0u}, {"Collisions friction", "Collisions", "", "%", 1, Widget::number}},
        {"collisions_transfer", ParameterRange{0, 100, 1, 0u}, {"Collisions transfer", "Collisions", "", "%", 1, Widget::number}},
        {"collisions_bounce", ParameterRange{0, 100, 1, 0u}, {"Collisions bounce", "Collisions", "", "%", 1, Widget::number}},
        {"collisions_shapes", ParameterRange{0, 0, 1, 5u}, {"Collisions shapes", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"collisions_z_minus", ParameterRange{0, 0, 1, 5u}, {"Collisions z minus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"collisions_z_plus", ParameterRange{0, 0, 1, 5u}, {"Collisions z plus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"collisions_y_minus", ParameterRange{0, 0, 1, 5u}, {"Collisions y minus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"collisions_y_plus", ParameterRange{0, 0, 1, 5u}, {"Collisions y plus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"collisions_x_minus", ParameterRange{0, 0, 1, 5u}, {"Collisions x minus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"collisions_x_plus", ParameterRange{0, 0, 1, 5u}, {"Collisions x plus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
        {"shape_active", ParameterRange{0, 0, 1, 0u}},
        {"position", ParameterRange{-50, 50, 1, 0u}},
        {"rotation", ParameterRange{-360, 360, 1, 0u}},
    };

    struct ParticleNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, ParameterSet& set) {
            if (kind == Kind::shape_particles) {
                set.add("shape_active", default_shape_active);
                set.append(default_shape_particles_parameters);
            } else set.append(default_emitter_particles_parameters);
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (item.kind == Kind::shape_particles) {
                int spawn = std::get<int>(item.parameter("spawn_type").value);
                if ((key == "spawn_rate" && spawn != 2) || (key == "time_between_bursts" && spawn != 1) || (key == "burst_size" && spawn == 2)) return {};
                int shape = std::get<int>(item.parameter("initial_pos_type").value);
                if ((key == "pos_range" && shape != 1) || (key == "pos_radius" && shape != 2) || (key == "pos_surface" && shape == 0)) return {};
                int velocity = std::get<int>(item.parameter("initial_speed_type").value);
                if ((key == "min_speed" || key == "max_speed" || key == "extreme_speed") && velocity != 0) return {};
                if ((key == "cone_direction" || key == "cone_spread") && velocity != 1) return {};
                if ((key == "emit_min" || key == "emit_max") && velocity == 0) return {};
                if (key == "capsules_stretching" && !std::get<bool>(item.parameter("capsules").value)) return {};
            }
            if (item.kind == Kind::emitter_particles) {
                int style = std::get<int>(item.parameter("part_emission_style").value);
                if (key == "part_style_entangled_count" && style != 1) return {};
                if ((key == "part_style_clumped_count" || key == "part_style_clumped_size") && style != 2) return {};
                int velocity = std::get<int>(item.parameter("part_initial_velocity_type").value);
                if ((key == "part_min_speed" || key == "part_max_speed" || key == "part_extreme_speed") && velocity != 1) return {};
                if (key.starts_with("part_cone_") && velocity != 3) return {};
                if (key == "part_emit_limits" && velocity < 2) return {};
                if (key == "part_uniform_temperature" && std::get<int>(item.parameter("particles_initial_temperature_type").value) != 0) return {};
                if (key == "part_inject_temperature" && std::get<int>(item.parameter("particles_initial_temperature_type").value) == 0) return {};
            }
            return declared;
        }
        static ParameterLayout curve(const Node& item, std::size_t index) {
            if (item.kind == Kind::shape_particles) {
                constexpr std::string_view keys[]{"size", "advection", "tightness", "drag", "chaos"};
                constexpr std::string_view labels[]{"Size by life", "Advection by life", "Tightness by life", "Drag by life", "Chaos by life"};
                if (!std::get<bool>(item.parameter(std::string(keys[index]) + "_scale_by_life").value)) return {};
                return {labels[index], "Life Curves"};
            }
            if (item.kind == Kind::emitter_particles) {
                constexpr std::string_view labels[]{"Size by life", "Initial temperature", "Temperature fade", "Smoke fade", "Fuel fade", "Flames fade", "Velocity fade"};
                return {labels[index], "Particle Curves"};
            }
            return {};
        }

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::emitter_particles, "Emitter: Particles", "Emitter", emitter_particles_outputs, emitter_particles_inputs, emitter_particles_fields, Change::simulation, populate, layout, curve},
            {Kind::shape_particles, "Shape: Particles", "Shape", shape_particles_outputs, {}, shape_particles_fields, Change::simulation, populate, layout, curve},
        };
    };
    constinit const std::span<const Definition> Definition::particles{ParticleNodes::nodes};
}
