/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph.cuh"
#include "schema.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <fstream>
#include <functional>
#include <limits>
#include <nlohmann/json.hpp>
#include <numbers>
#include <solver.cuh>
#include <stdexcept>
#include <type_traits>
#include <utility>
namespace node {
    namespace {
        constexpr int minimum_pressure_levels = 3;

        // ============================================================================
        // Shape Defaults
        // ============================================================================
        constexpr bool default_shape_active = true;
        constexpr bool default_force_active = true;
        constexpr int default_force_mode    = 0;

        constexpr std::pair<std::string_view, Value> default_shape_parameters[]{
            {"pos", std::array<double, 3>{0, 0, 0}},
            {"rotation", std::array<double, 3>{0, 0, 0}},
            {"type", 0},
            {"sphere_radius", 5.0},
            {"sphere_trace", false},
            {"hemisphere_radius", 2.5},
            {"spiral_radius", 2.5},
            {"spiral_revolutions", 2.0},
            {"spiral_height", 1.0},
            {"spiral_pinching", 100.0},
            {"box_size", std::array<double, 3>{6.0, 6.0, 6.0}},
            {"rounded_box_size", std::array<double, 3>{6.0, 6.0, 6.0}},
            {"rounded_box_bevel", 1.0},
            {"capsule_radius", 3.0},
            {"capsule_length", 3.5},
            {"torus_inner_radius", 1.0},
            {"torus_outer_radius", 3.125},
            {"cylinder_radius", 3.0},
            {"cylinder_height", 4.0},
            {"rounded_cylinder_radius", 3.0},
            {"rounded_cylinder_height", 4.0},
            {"rounded_cylinder_bevel", 1.0},
            {"tube_radius", 3.0},
            {"tube_height", 4.0},
            {"tube_cap_one", true},
            {"tube_cap_two", false},
            {"tube_thickness", 0.25},
            {"cone_radius_one", 3.0},
            {"cone_radius_two", 1.0},
            {"cone_height", 2.0},
            {"rounded_cone_radius_one", 3.0},
            {"rounded_cone_radius_two", 1.0},
            {"rounded_cone_height", 4.0},
            {"ellipsoid_radius", std::array<double, 3>{1.0, 2.0, 3.0}},
        };

        constexpr std::pair<std::string_view, Value> default_shape_noise_parameters[]{
            {"scale", 10.0},
            {"seed", 0.0},
            {"octaves", 4.0},
            {"lacunarity", 2.0},
            {"gain", .5},
            {"amplitude", 1.0},
            {"bias", 0.0},
            {"animation_speed", 0.0},
        };

        constexpr std::pair<std::string_view, Value> default_modifier_parameters[]{
            {"type", 0},
            {"thickness", 1.0},
            {"offset", 0.0},
            {"frequency", 100.0},
            {"amplitude", .5},
            {"shell_thickness", 1.0},
            {"shell_alignment", 1},
        };

        constexpr std::pair<std::string_view, Value> default_blend_parameters[]{
            {"type", 0},
            {"range", 1.5},
            {"smoothness", 1.5},
            {"amplitude", 2.0},
            {"bias", 0.0},
            {"weight", 0.0},
        };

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

        constexpr std::pair<std::string_view, Value> default_transform_parameters[]{
            {"position", std::array<double, 3>{0, 0, 0}},
            {"rotation", std::array<double, 3>{0, 0, 0}},
        };

        // ============================================================================
        // Color Defaults
        // ============================================================================
        constexpr std::array<double, 4> default_constant_color{1.0, 1.0, 1.0, 1.0};
        constexpr int default_gradient_color_space      = 1;
        constexpr double default_color_selector_position = 0.0;

        // ============================================================================
        // Emitter and Collider Defaults
        // ============================================================================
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

        constexpr pyro::Emitter default_volume_emitter{
            .emit_pulse_cycle    = 1.f,
            .fuel_max            = 100000.f,
            .smoke_max           = 100000.f,
            .temperature_max     = 6000.f,
            .smoke_rate          = 1.f,
            .emit_active         = 1.f,
            .emit_pulse_active   = 1.f,
            .flags               = 3u,
            .emission_smoothness = 50.f,
        };

        constexpr std::pair<std::string_view, Value> default_volume_emitter_parameters[]{
            {"temperature_emission_type", 3},
            {"fuel_emission_type", 1},
            {"smoke_emission_type", 1},
            {"burst_duration", .5},
            {"burst_interval", 0.0},
        };

        constexpr std::pair<std::string_view, Value> default_collider_parameters[]{
            {"mode", 0},
            {"collider_active", true},
            {"ignore_collisions", false},
            {"velocity_transfer", 100.0},
        };

        // ============================================================================
        // Force Defaults
        // ============================================================================
        constexpr std::pair<std::string_view, Value> default_vorticle_parameters[]{
            {"position", std::array<double, 3>{0, 0, 0}},
            {"rotation", std::array<double, 3>{0, 0, 0}},
            {"seed", static_cast<double>(pyro::default_vorticle_config.seed)},
            {"count", static_cast<double>(pyro::default_vorticle_config.count)},
            {"min_size", static_cast<double>(pyro::default_vorticle_config.min_size)},
            {"max_size", static_cast<double>(pyro::default_vorticle_config.max_size)},
            {"ramp", static_cast<double>(pyro::default_vorticle_config.ramp)},
            {"min_velocity", static_cast<double>(pyro::default_vorticle_config.min_velocity)},
            {"max_velocity", static_cast<double>(pyro::default_vorticle_config.max_velocity)},
            {"min_push_velocity", static_cast<double>(pyro::default_vorticle_config.min_push_velocity)},
            {"max_push_velocity", static_cast<double>(pyro::default_vorticle_config.max_push_velocity)},
            {"min_life", static_cast<double>(pyro::default_vorticle_config.min_life)},
            {"max_life", static_cast<double>(pyro::default_vorticle_config.max_life)},
            {"advection", static_cast<double>(pyro::default_vorticle_config.advection) * 100.0},
            {"damping", static_cast<double>(pyro::default_vorticle_config.damping) * 100.0},
            {"spawn_position_type", pyro::default_vorticle_config.spawn_position_type},
            {"box_size", std::array<double, 3>{5, 5, 5}},
            {"sphere_radius", 2.5},
            {"line_length", 5.0},
            {"spiral_radius", 2.5},
            {"spiral_revolutions", 1.0},
            {"spiral_height", 0.0},
            {"spiral_pinching", 0.0},
            {"surface", pyro::default_vorticle_config.surface},
            {"spawn_rotation_type", pyro::default_vorticle_config.spawn_rotation_type},
            {"spawn_rotation_axis", pyro::default_vorticle_config.spawn_rotation_axis},
            {"orientation_const", std::array<double, 3>{0, 0, 1}},
            {"invert_rotation_axis", pyro::default_vorticle_config.invert_rotation_axis},
            {"randomize_rotation_axis", pyro::default_vorticle_config.randomize_rotation_axis},
            {"randomize_position", std::array<double, 3>{0, 0, 0}},
            {"randomize_orientation", static_cast<double>(pyro::default_vorticle_config.randomize_orientation) * 100.0},
            {"size_spreading", pyro::default_vorticle_config.size_spreading},
        };

        constexpr std::pair<std::string_view, Value> default_force_mask_parameters[]{
            {"tether_shape", false},
            {"show_mask", false},
            {"mask_smoke", 0.0},
            {"mask_temperature", 0.0},
            {"mask_velocity", 0.0},
            {"mask_constant", 100.0},
            {"range_smoke", std::array<double, 2>{0, 300}},
            {"range_temperature", std::array<double, 2>{0, 8000}},
        };

        constexpr std::pair<std::string_view, Value> default_noise_force_transform_parameters[]{
            {"scale", 10.0},
            {"amplitude", 1.0},
            {"bias", std::array<double, 3>{0, 0, 0}},
        };

        constexpr std::pair<std::string_view, Value> default_force_twist_parameters[]{
            {"push_strength", 0.0},
            {"twist_strength", 0.0},
        };

        constexpr std::pair<std::string_view, Value> default_force_falloff_parameters[]{
            {"repel_strength", 1.0},
            {"additional_pressure_rate", 0.0},
            {"falloff", 0},
            {"inverse_falloff", false},
            {"falloff_percent", 100.0},
            {"falloff_distance", 5.0},
            {"falloff_inner_bound", 0.0},
            {"falloff_exponent", 1.0},
        };

        constexpr std::pair<std::string_view, Value> default_line_force_segment_parameters[]{
            {"use_segment", false},
            {"segment_length", 5.0},
        };

        constexpr std::pair<std::string_view, Value> default_noise_force_parameters[]{
            {"seed", 0.0},
            {"octaves", 4.0},
            {"lacunarity", 2.0},
            {"gain", .5},
            {"animation_speed", 1.0},
            {"curl_noise", true},
        };

        constexpr std::pair<std::string_view, Value> default_force_chaos_parameters[]{
            {"chaos_scale", 10.0},
            {"chaos_animation_speed", 1.0},
            {"chaos_intensity", 0.0},
            {"chaos_seed", 0.0},
        };

        constexpr std::array<double, 3> default_force_position{};
        constexpr std::array<double, 3> default_force_rotation{};
        constexpr double default_toroidal_force_radius = 5.0;

        // ============================================================================
        // Simulation and Volume Defaults
        // ============================================================================
        constexpr double default_simulation_voxel_size = .5;

        constexpr std::pair<std::string_view, Value> default_simulation_parameters[]{
            {"part_trail_size", 0},
            {"part_trail_type", 0},
            {"part_trail_folding", 0},
            {"part_trail_inertia", 0.0},
            {"part_trail_inverted_ramp", false},
            {"part_trail_sphere_radius", 1000.0},
            {"part_trail_sphere_stretch", 100.0},
            {"grid_size", std::array<int, 4>{192, 384, 256, 0}},
            {"freeze", false},
            {"adv_mode", false},
            {"master_smoke", 100.0},
            {"master_flame", 40.0},
            {"master_expansion", 20.0},
            {"voxel_size", default_simulation_voxel_size},
            {"bounds_position", std::array<double, 3>{0, 0, 0}},
            {"zero_position_x", 1},
            {"zero_position_y", 1},
            {"zero_position_z", 0},
            {"projection_control_mode", 0},
        };

        constexpr std::pair<std::string_view, Value> default_output_parameters[]{
            {"volume_post_process", 0},
            {"motionblur_intensity", 75.0},
            {"dilate_softness", 0.0},
            {"border_mask_ramp", 1.0},
        };

        constexpr int default_output_motion_blur_style         = 0;
        constexpr double default_output_sharpen_intensity      = 100.0;
        constexpr double default_output_dilate_amount          = 100.0;
        constexpr double default_output_border                 = 0.0;
        constexpr double default_output_border_width           = 0.0;
        constexpr bool default_modulation_active               = false;
        constexpr int default_modulation_source_combustion     = 0;
        constexpr int default_modulation_target_combustion     = 0;
        constexpr int default_modulation_operator_combustion   = 0;
        constexpr int default_modulation_mask_source           = 0;
        constexpr auto default_modulation_range                = std::array<double, 2>{0, 100};
        constexpr auto default_modulation_noise_position       = std::array<double, 3>{0, 0, 0};
        constexpr double default_modulation_noise_size         = 20.0;
        constexpr double default_modulation_noise_speed        = .2;
        constexpr double default_modulation_noise_octaves      = 3.0;
        constexpr double default_modulation_noise_seed         = 0.0;
        constexpr double default_modulation_noise_lacunarity   = 2.0;
        constexpr double default_modulation_noise_gain         = .5;
        constexpr double default_modulation_constant_amplitude = 1.0;

        // ============================================================================
        // Modulator Defaults
        // ============================================================================
        constexpr std::pair<std::string_view, Value> default_constant_parameters[]{
            {"mode", 0},
            {"value", std::array<double, 3>{}},
            {"value_single", 0.0},
            {"value_unsigned_single", 50.0},
            {"value_checkbox", false},
        };

        constexpr std::pair<std::string_view, Value> default_combine_parameters[]{
            {"mode", 0},
            {"mix", 0.0},
        };

        constexpr std::pair<std::string_view, Value> default_adsr_parameters[]{
            {"active", false},
            {"base", std::array<double, 3>{}},
            {"amount", std::array<double, 3>{100, 100, 100}},
            {"attack", .1},
            {"decay", .1},
            {"sustain", .5},
            {"release", .1},
            {"slopes", std::array<double, 3>{}},
        };

        constexpr std::pair<std::string_view, Value> default_time_shift_parameters[]{
            {"offset", 0.0},
            {"scale", 100.0},
        };

        constexpr int default_oscillator_waveform = 1;

        constexpr std::pair<std::string_view, Value> default_oscillator_parameters[]{
            {"frequency", std::array<double, 3>{1, 1, 1}},
            {"phase", std::array<double, 3>{}},
            {"base", std::array<double, 3>{}},
            {"amount", std::array<double, 3>{100, 100, 100}},
            {"attenuation", 100.0},
        };

        constexpr int default_cycle_mode = 1;

        constexpr std::pair<std::string_view, Value> default_cycle_parameters[]{
            {"frequency", std::array<double, 3>{1, 1, 1}},
            {"phase", std::array<double, 3>{}},
        };

        constexpr std::array<double, 3> default_math_input{};
        constexpr bool default_math_input_exposed          = true;
        constexpr std::string_view default_math_expression = "a";

        // ============================================================================
        // Rendering Defaults
        // ============================================================================
        constexpr std::pair<std::string_view, Value> default_camera_parameters[]{
            {"target", default_camera_target},
            {"yaw", default_camera_yaw},
            {"pitch", default_camera_pitch},
            {"lens", default_camera_lens},
            {"distance", default_camera_distance},
            {"auto_frame", default_camera_auto_frame},
            {"orthographic", default_camera_orthographic},
            {"orthographic_width", default_camera_orthographic_width},
        };

        constexpr std::pair<std::string_view, Value> default_shading_parameters[]{
            {"element_smoke_level", true},
            {"smoke_density_scale", 100.0},
            {"smoke_density_min", 0.0},
            {"smoke_density_clamp", 100.0},
            {"element_flames_level", true},
            {"flames_density_scale", 100.0},
            {"flames_density_min", 0.0},
            {"element_fuel_level", false},
            {"fuel_density_scale", 100.0},
            {"fuel_density_min", 5.0},
        };

        constexpr std::pair<std::string_view, Value> default_light_parameters[]{
            {"active", true},
            {"light_azimuth", default_light_settings.azimuth},
            {"light_elevation", default_light_settings.elevation},
            {"light_intensity", default_light_settings.intensity},
            {"light_color", default_light_settings.color},
            {"light_inherit_sun", default_light_settings.inherit_sky},
            {"light_dir_definition", default_light_settings.direction_definition},
            {"light_source_position", default_light_settings.position},
            {"light_target_position", default_light_settings.target},
        };

        constexpr std::pair<std::string_view, Value> default_light_ambient_parameters[]{
            {"active", true},
            {"ambient_light_intensity", 2.2666666666666635},
            {"ambient_color", std::array<double, 3>{0.5, 0.5, 0.5}},
            {"ambient_occlusion_color", default_light_settings.occlusion_color},
            {"ambient_shadowing", default_light_settings.shadowing},
            {"ambient_inherit_sky", default_light_settings.inherit_sky},
        };

        constexpr std::pair<std::string_view, Value> default_light_point_parameters[]{
            {"active", true},
            {"light_position", std::array<double, 3>{0.0, 0.0, 100.0}},
            {"light_intensity", default_light_settings.intensity},
            {"light_color", default_light_settings.color},
            {"light_bulb_size", default_light_settings.bulb_size},
        };

        constexpr std::pair<std::string_view, Value> default_light_spot_parameters[]{
            {"active", true},
            {"light_position", std::array<double, 3>{0.0, 0.0, 100.0}},
            {"light_target_position", default_light_settings.target},
            {"light_dir_definition", default_light_settings.direction_definition},
            {"light_azimuth", 0.0},
            {"light_elevation", 45.0},
            {"light_intensity", default_light_settings.intensity},
            {"light_color", default_light_settings.color},
            {"light_bulb_size", default_light_settings.bulb_size},
            {"light_cone_angle", default_light_settings.opening_angle},
            {"light_penumbra_angle", default_light_settings.penumbra},
            {"light_penumbra_ramp", default_light_settings.cone_ramp},
        };

        constexpr std::pair<std::string_view, Value> default_emitter_render_parameters[]{
            {"emitter_emit_light", false},
            {"emitter_emissive_intensity", 100.0},
        };

        constexpr std::pair<std::string_view, Value> default_collider_render_parameters[]{
            {"show_collider", true},
            {"shadow_caster", true},
            {"collider_emit_light", false},
            {"collider_albedo", std::array<double, 3>{.05, .05, .05}},
            {"collider_emissive", std::array<double, 3>{1, 1, 1}},
            {"collider_emissive_intensity", 100.0},
        };

        constexpr std::pair<std::string_view, Value> default_render_node_parameters[]{
            {"show_shapes", default_render_show_shapes},
            {"half_resolution_lighting", default_render_half_resolution_lighting},
            {"checkerboard_rendering", default_render_checkerboard},
            {"enable_fxaa", default_render_fxaa},
            {"raymarch_step_len", default_render_step_length},
            {"raymarch_dithering", default_render_dithering},
            {"raymarch_dithering_intensity", default_render_dithering_intensity},
            {"raymarch_tricubic", default_render_tricubic},
            {"raymarch_HQgradients", default_render_hq_gradients},
        };

        // ============================================================================
        // Curve and Gradient Defaults
        // ============================================================================
        constexpr std::array<GradientStop, 2> default_gradient_stops{{
            {{0, 0, 0, 1}, 0},
            {{1, 1, 1, 1}, 1},
        }};
        constexpr CurveKey default_rising_curve_keys[]{
            {{2, {}}, {2, {}}, default_curve_handle_mode, 0, 0},
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 1},
        };
        constexpr CurveKey default_flat_curve_keys[]{
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 0},
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 1},
        };
        constexpr CurveKey default_falling_curve_keys[]{
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 0},
            {{2, {}}, {2, {}}, default_curve_handle_mode, 0, 1},
        };
        constexpr CurveKey default_waveform_curve_keys[]{
            {{3, {}}, {3, {}}, default_curve_handle_mode, 0, 0},
            {{3, {}}, {3, {}}, default_curve_handle_mode, 1, 1},
        };

        constexpr std::string_view default_shape_particle_curves[]{"size", "advection", "tightness", "drag", "chaos"};
        constexpr std::pair<std::string_view, std::span<const CurveKey>> default_particle_emitter_curves[]{
            {"size", default_flat_curve_keys},
            {"temperature", default_rising_curve_keys},
            {"temperature_fade", default_falling_curve_keys},
            {"smoke_fade", default_falling_curve_keys},
            {"fuel_fade", default_falling_curve_keys},
            {"flames_fade", default_falling_curve_keys},
            {"velocity_fade", default_falling_curve_keys},
        };
        constexpr std::string_view default_output_modulation_curves[]{"per_octave", "source", "mask"};
        constexpr std::string_view default_oscillator_curve_name = "custom_waveform";
        constexpr std::string_view default_burst_curve_name      = "growth";

        void append_default_parameters(std::vector<Parameter>& result, std::span<const std::pair<std::string_view, Value>> defaults) {
            for (const auto& [key, value] : defaults) result.push_back({std::string(key), value, {}});
        }
    }
    std::span<const Definition> Definition::all() {
        static const std::vector<Definition> items = [] {
            std::vector<Definition> items{{Kind::shape, "Shape: Primitive", "Shape", {{"Shape", Payload::shape}}, {}}, {Kind::modifier, "Shape: Modifier", "Shape", {{"Shape", Payload::shape}}, {{Port::shapes, "Shape", Payload::shape, false, true}}}, {Kind::blend, "Shape: Blend", "Shape", {{"Shape", Payload::shape}}, {{Port::first, "First", Payload::shape, false, true}, {Port::second, "Second", Payload::shape, false, true}}}, {Kind::emitter, "Emitter: Volume", "Emitter", {{"Emitter", Payload::emitter}}, {{Port::shapes, "Shapes", Payload::shape, true, true}, {Port::forces, "Forces", Payload::force, true}}}, {Kind::collider, "Collider", "Simulation", {{"Collider", Payload::collider}}, {{Port::shapes, "Shapes", Payload::shape, true, true}}}, {Kind::force_point, "Force: Point", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}},
                {Kind::simulation, "Simulation", "Simulation", {{"Volume", Payload::simulation}}, {{Port::forces, "Forces", Payload::force, true}, {Port::emitters, "Emitters", Payload::emitter, true}, {Port::colliders, "Colliders", Payload::collider, true}}}, {Kind::output, "Volume Processing", "Volume", {{"Volume", Payload::simulation}}, {{Port::simulation, "Volume", Payload::simulation, false, true}, {Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::constant, "Mod: Constant", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::oscillator, "Mod: Oscillator", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::math, "Mod: Math", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::time_shift, "Mod: Time Shift", "Modulators", {{"Signal", Payload::signal}}, {{Port::first, "Input", Payload::signal, true}}}, {Kind::camera, "Camera", "Rendering", {{"Camera", Payload::camera}}, {}}, {Kind::light, "Light: Directional", "Rendering", {{"Light", Payload::light}}, {}},
                {Kind::shading, "Shading", "Rendering", {{"Shading", Payload::shading}}, {{Port::lights, "Lights", Payload::light, true}}}, {Kind::scene, "Scene", "Rendering", {{"Scene", Payload::scene}}, {{Port::shading, "Shading", Payload::shading}, {Port::simulation, "Volume", Payload::simulation, false, true}}}, {Kind::render, "Render", "Rendering", {}, {{Port::camera, "Camera", Payload::camera}, {Port::scene, "Scene", Payload::scene, false, true}}}, {Kind::force_line, "Force: Line", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::force_noise, "Force: Noise", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::force_toroidal, "Force: Toroidal", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::shape_noise, "Shape: Noise", "Shape", {{"Shape", Payload::shape}}, {}},
                {Kind::shape_transform, "Shape: Transform", "Shape", {{"Shape", Payload::shape}}, {{Port::shapes, "Shapes", Payload::shape, true, true}}}, {Kind::shape_burst, "Shape: Burst", "Shape", {{"Shape", Payload::shape}}, {}}, {Kind::force_vorticles, "Force: Vorticles", "Force", {{"Force", Payload::force}}, {}}, {Kind::cycle, "Mod: Cycle", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::combine, "Mod: Combine", "Modulators", {{"Signal", Payload::signal}}, {{Port::first, "A", Payload::signal, true}, {Port::second, "B", Payload::signal, true}}}, {Kind::adsr, "Mod: ADSR", "Modulators", {{"Signal", Payload::signal}}, {}}};
            items.push_back({Kind::emitter_particles, "Emitter: Particles", "Emitter", {{"Particle Emitter", Payload::emitter}}, {{Port::first, "Shape", Payload::shape, true}, {Port::shapes, "Mask Shapes", Payload::shape, true}}});
            items.push_back({Kind::color_constant, "Color: Constant", "Color", {{"Color", Payload::color}}, {}});
            items.push_back({Kind::color_gradient, "Color: Gradient", "Color", {{"Color", Payload::gradient}}, {}});
            items.push_back({Kind::color_selector, "Color Selector", "Color", {{"Color", Payload::color}}, {{Port::first, "Color gradient", Payload::gradient}}});
            items.push_back({Kind::shape_particles, "Shape: Particles", "Shape", {{"Shape", Payload::shape}, {"Impact shape", Payload::shape}}, {}});
            items[static_cast<std::size_t>(Kind::simulation)].outputs.push_back({"Particles", Payload::particles});
            items.push_back({Kind::light_ambient, "Light: Ambient", "Rendering", {{"Light", Payload::light}}, {}});
            items.push_back({Kind::light_point, "Light: Point", "Rendering", {{"Light", Payload::light}}, {}});
            items.push_back({Kind::light_spot, "Light: Spot", "Rendering", {{"Light", Payload::light}}, {}});
            items.push_back({Kind::skybox, "Skybox", "Rendering", {{"Skybox", Payload::skybox}}, {{Port::lights, "Sun", Payload::light}}});
            items.push_back({Kind::ground, "Ground", "Rendering", {{"Ground", Payload::ground}}, {}});
            items[static_cast<std::size_t>(Kind::shading)].inputs.push_back({Port::smoke_color, "Smoke Color", Payload::gradient});
            items[static_cast<std::size_t>(Kind::shading)].inputs.push_back({Port::flames_color, "Flames Color", Payload::gradient});
            items[static_cast<std::size_t>(Kind::scene)].inputs.push_back({Port::skybox, "Skybox", Payload::skybox});
            items[static_cast<std::size_t>(Kind::scene)].inputs.push_back({Port::ground, "Ground", Payload::ground});
            items[static_cast<std::size_t>(Kind::scene)].inputs.push_back({Port::particles, "Particles", Payload::particles});
            return items;
        }();
        return items;
    }
    const Definition& Definition::for_kind(Kind kind) { return Definition::all()[static_cast<std::size_t>(kind)]; }
    ParameterLayout Definition::parameter_layout(const Node& item, std::string_view key) {
        struct Entry {
            Kind kind;
            std::string_view key;
            ParameterLayout layout;
        };
        static constexpr Entry entries[]{
            {Kind::constant, "mode", {"Mode", "Main", "Signed scalar|Unsigned scalar|Vector|Boolean", {}, 1, Widget::choice}},
            {Kind::constant, "value", {"Value", "Main", {}, "%"}},
            {Kind::constant, "value_single", {"Value", "Main", {}, "%"}},
            {Kind::constant, "value_unsigned_single", {"Value", "Main", {}, "%"}},
            {Kind::constant, "value_checkbox", {"Value", "Main", {}, {}, 1, Widget::toggle}},
            {Kind::oscillator, "waveforms.0", {"Waveform X", "Waveform", "None|Sine|Sawtooth|Square|Smooth random|Random sawtooth|Random square|Random step|Custom curve", {}, 1, Widget::choice}},
            {Kind::oscillator, "waveforms.1", {"Waveform Y", "Waveform", "None|Sine|Sawtooth|Square|Smooth random|Random sawtooth|Random square|Random step|Custom curve", {}, 1, Widget::choice}},
            {Kind::oscillator, "waveforms.2", {"Waveform Z", "Waveform", "None|Sine|Sawtooth|Square|Smooth random|Random sawtooth|Random square|Random step|Custom curve", {}, 1, Widget::choice}},
            {Kind::oscillator, "amount", {"Amplitude", "Main", {}, "%"}},
            {Kind::oscillator, "attenuation", {"Attenuation", "Main", {}, "%"}},
            {Kind::cycle, "modes.0", {"Cycle X", "Main", "Static|Forward|Reverse", {}, 1, Widget::choice}},
            {Kind::cycle, "modes.1", {"Cycle Y", "Main", "Static|Forward|Reverse", {}, 1, Widget::choice}},
            {Kind::cycle, "modes.2", {"Cycle Z", "Main", "Static|Forward|Reverse", {}, 1, Widget::choice}},
            {Kind::combine, "mode", {"Operation", "Main", "Add|Subtract|Multiply", {}, 1, Widget::choice}},
            {Kind::adsr, "active", {"Trigger", "Main", {}, {}, 1, Widget::toggle}},
            {Kind::adsr, "amount", {"Amplitude", "Main", {}, "%"}},
            {Kind::adsr, "attack", {"Attack", "Envelope", {}, "s"}},
            {Kind::adsr, "decay", {"Decay", "Envelope", {}, "s"}},
            {Kind::adsr, "sustain", {"Sustain", "Envelope"}},
            {Kind::adsr, "release", {"Release", "Envelope", {}, "s"}},
            {Kind::adsr, "slopes", {"Attack / decay / release slopes", "Envelope"}},
            {Kind::math, "ins.0", {"Input A", "Inputs"}},
            {Kind::math, "ins.1", {"Input B", "Inputs"}},
            {Kind::math, "ins.2", {"Input C", "Inputs"}},
            {Kind::math, "expressions.0", {"Expression X", "Expressions"}},
            {Kind::math, "expressions.1", {"Expression Y", "Expressions"}},
            {Kind::math, "expressions.2", {"Expression Z", "Expressions"}},
            {Kind::time_shift, "scale", {"Time scale", "Main", {}, "%"}},
            {Kind::color_constant, "RGBA", {"Color", "Color", "", "", 1, Widget::color}},
            {Kind::color_gradient, "color_gradient.color_space", {"Interpolation", "Color", "RGB|Gamma RGB|HSV|Constant|CIELAB", "", 1, Widget::choice}},
            {Kind::color_selector, "position", {"Position", "Gradient", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "size_scale_life_interpolation", {"Size interpolation", "Size", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
            {Kind::shape_particles, "advection_scale_life_interpolation", {"Advection interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
            {Kind::shape_particles, "tightness_scale_life_interpolation", {"Tightness interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
            {Kind::shape_particles, "drag_scale_life_interpolation", {"Drag interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
            {Kind::shape_particles, "chaos_scale_life_interpolation", {"Chaos interpolation", "Life", "Constant|Linear|Cosine|Cubic", "", 1, Widget::choice}},
            {Kind::shape_particles, "size_scale_by_life", {"Size by life", "Life", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "advection_scale_by_life", {"Advection by life", "Life", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "tightness_scale_by_life", {"Tightness by life", "Life", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "drag_scale_by_life", {"Drag by life", "Life", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "chaos_scale_by_life", {"Chaos by life", "Life", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "spawn_type", {"Emission mode", "Emission", "Single burst|Repeated bursts|Continuous", "", 1, Widget::choice}},
            {Kind::shape_particles, "spawn_rate", {"Spawn rate", "Emission", "", "1/s", 1, Widget::number}},
            {Kind::shape_particles, "time_between_bursts", {"Burst interval", "Emission", "", "s", 1, Widget::number}},
            {Kind::shape_particles, "burst_size", {"Burst size", "Emission", "", "", 1, Widget::number}},
            {Kind::shape_particles, "emission", {"Emission enabled", "Emission", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "seed", {"Seed", "Emission", "", "", 1, Widget::number}},
            {Kind::shape_particles, "min_speed", {"Min speed", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::shape_particles, "max_speed", {"Max speed", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::shape_particles, "speed_scale", {"Speed scale", "Velocity", "", "", 1, Widget::number}},
            {Kind::shape_particles, "capsules", {"Capsule shapes", "Size", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "capsules_stretching", {"Capsules stretching", "Size", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "extreme_speed", {"Extreme speed", "Velocity", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "initial_speed_type", {"Initial velocity", "Velocity", "Velocity range|Cone|Radial", "", 1, Widget::choice}},
            {Kind::shape_particles, "initial_pos_type", {"Spawn shape", "Spawn Shape", "Point|Box|Sphere", "", 1, Widget::choice}},
            {Kind::shape_particles, "pos_range", {"Box half extents", "Spawn Shape", "", "m", 1, Widget::number}},
            {Kind::shape_particles, "pos_radius", {"Sphere radius", "Spawn Shape", "", "m", 1, Widget::number}},
            {Kind::shape_particles, "pos_surface", {"Emit on surface", "Spawn Shape", "", "", 1, Widget::toggle}},
            {Kind::shape_particles, "cone_direction", {"Cone direction", "Velocity", "", "", 1, Widget::number}},
            {Kind::shape_particles, "cone_spread", {"Cone spread", "Velocity", "", "deg", 1, Widget::number}},
            {Kind::shape_particles, "emit_min", {"Minimum speed", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::shape_particles, "emit_max", {"Maximum speed", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::shape_particles, "size_range", {"Size range", "Size", "", "m", 1, Widget::number}},
            {Kind::shape_particles, "life_range", {"Lifetime range", "Life", "", "s", 1, Widget::number}},
            {Kind::shape_particles, "dragging_pc_range", {"Drag range", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "chaos_range", {"Chaos range", "Dynamics", "", "", 1, Widget::number}},
            {Kind::shape_particles, "force_pc", {"Force influence", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "gravity", {"Gravity", "Dynamics", "", "m/s^2", 1, Widget::number}},
            {Kind::shape_particles, "min_init_rotation_speed", {"Min init rotation speed", "Velocity", "", "deg/s", 1, Widget::number}},
            {Kind::shape_particles, "max_init_rotation_speed", {"Max init rotation speed", "Velocity", "", "deg/s", 1, Widget::number}},
            {Kind::shape_particles, "impact_decay", {"Impact decay", "Impacts", "", "s", 1, Widget::number}},
            {Kind::shape_particles, "impact_velocity_scale_life_reduction", {"Impact speed lifetime loss", "Impacts", "", "", 1, Widget::number}},
            {Kind::shape_particles, "impact_velocity_scale_size", {"Impact speed size influence", "Impacts", "", "", 1, Widget::number}},
            {Kind::shape_particles, "impact_life_reduction", {"Impact life reduction", "Impacts", "", "", 1, Widget::number}},
            {Kind::shape_particles, "impact_scale", {"Impact scale", "Impacts", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "advection", {"Advection", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "tightness", {"Tightness", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "collisions_friction", {"Collisions friction", "Collisions", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "collisions_transfer", {"Collisions transfer", "Collisions", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "collisions_bounce", {"Collisions bounce", "Collisions", "", "%", 1, Widget::number}},
            {Kind::shape_particles, "collisions_shapes", {"Collisions shapes", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::shape_particles, "collisions_z_minus", {"Collisions z minus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::shape_particles, "collisions_z_plus", {"Collisions z plus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::shape_particles, "collisions_y_minus", {"Collisions y minus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::shape_particles, "collisions_y_plus", {"Collisions y plus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::shape_particles, "collisions_x_minus", {"Collisions x minus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::shape_particles, "collisions_x_plus", {"Collisions x plus", "Collisions", "None|Kill|Kill and impact|Bounce|Bounce and impact", "", 1, Widget::choice}},
            {Kind::emitter_particles, "part_gravity_intensity", {"Gravity intensity", "Dynamics", "", "m/s^2", 1, Widget::number}},
            {Kind::emitter_particles, "part_velocity_damping", {"Velocity damping", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_emission_rate", {"Emission rate", "Emission", "", "1/s", 1, Widget::number}},
            {Kind::emitter_particles, "part_emitter_active", {"Emission active", "Emission", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "seed", {"Seed", "Emission", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_emission_burst_size", {"Burst count", "Emission", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_emitter_burst", {"Burst trigger", "Emission", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_emission_cond", {"Emission cond", "Emission", "Always|Above velocity|Below velocity|Inside mask|Outside mask", "", 1, Widget::choice}},
            {Kind::emitter_particles, "part_emission_style", {"Emission style", "Emission", "Independent|Entangled|Clumped", "", 1, Widget::choice}},
            {Kind::emitter_particles, "part_style_entangled_count", {"Entangled group size", "Emission", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_style_clumped_count", {"Clump size", "Emission", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_style_clumped_size", {"Clump spread", "Emission", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_emission_velocity_ref", {"Velocity threshold", "Emission", "", "m/s", 1, Widget::number}},
            {Kind::emitter_particles, "particles_physics_limits", {"Physics influence range", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "particles_mass_limits", {"Mass range", "Dynamics", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_size_limits", {"Size range", "Size", "", "m", 1, Widget::number}},
            {Kind::emitter_particles, "particles_lifetime_limits", {"Lifetime range", "Life", "", "s", 1, Widget::number}},
            {Kind::emitter_particles, "particles_initial_color_type", {"Color mapping", "Color Mapping", "Constant|Random|Random Y|Random X|Noise|Cycle|Ping-pong|Speed", "", 1, Widget::choice}},
            {Kind::emitter_particles, "particles_initial_temperature_type", {"Temperature mapping", "Injection", "Constant|Random|Random Y|Random X|Noise|Cycle|Ping-pong|Speed", "", 1, Widget::choice}},
            {Kind::emitter_particles, "particles_initial_color", {"Initial color", "Color Mapping", "", "", 1, Widget::color}},
            {Kind::emitter_particles, "particles_alpha", {"Opacity", "Color Mapping", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "particles_time_rnd", {"Time randomization", "Color Mapping", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_cycle_duration", {"Cycle duration", "Color Mapping", "", "s", 1, Widget::number}},
            {Kind::emitter_particles, "particles_max_speed", {"Speed mapping maximum", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::emitter_particles, "particles_noise_frequency", {"Noise frequency", "Color Mapping", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_noise_speed", {"Noise speed", "Color Mapping", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_fading_rate", {"Fading rate", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_smoke_fading_rate", {"Smoke fading rate", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_flames_fading_rate", {"Flames fading rate", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_temperature_fading_rate", {"Temperature fading rate", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_fuel_fading_rate", {"Fuel fading rate", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_bounce_randomization", {"Bounce randomization", "Collisions", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_tightness", {"Tightness", "Dynamics", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_velocity_fading_rate", {"Velocity fading rate", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "particles_fading_probability", {"Fading probability", "Life", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "particles_velocity_scale", {"Velocity scale", "Emission", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_emission_jitter", {"Emission jitter", "Emission", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_emission_frozen", {"Initially frozen", "Freeze", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_unfreeze_with_collision", {"Unfreeze with collision", "Freeze", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_pause_until_unfreeze", {"Pause lifetime while frozen", "Freeze", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_unfreeze_with_mask", {"Unfreeze with mask", "Freeze", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_unfreeze_min_simulation_force", {"Unfreeze min simulation force", "Freeze", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_unfreeze_min_particles_force", {"Unfreeze min particles force", "Freeze", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_emission_surface", {"Emission surface", "Emission", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_cone_inherited", {"Cone inherited", "Velocity", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_cone_direction", {"Cone direction", "Velocity", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "pos_force_offset", {"Pos force offset", "Velocity", "", "m", 1, Widget::number}},
            {Kind::emitter_particles, "part_cone_spread", {"Cone spread", "Velocity", "", "deg", 1, Widget::number}},
            {Kind::emitter_particles, "part_cone_filled", {"Cone filled", "Velocity", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_cone_rounding", {"Cone rounding", "Velocity", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_emit_limits", {"Speed range", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::emitter_particles, "part_min_speed", {"Minimum velocity", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::emitter_particles, "part_max_speed", {"Maximum velocity", "Velocity", "", "m/s", 1, Widget::number}},
            {Kind::emitter_particles, "part_speed_scale", {"Speed scale", "Velocity", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_velocity_transfer", {"Emitter velocity transfer", "Velocity", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_colliders_repulsion_distance", {"Colliders repulsion distance", "Collisions", "", "m", 1, Widget::number}},
            {Kind::emitter_particles, "part_colliders_repulsion_intensity", {"Colliders repulsion intensity", "Collisions", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_inject_smoke", {"Smoke amount", "Injection", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_inject_temperature", {"Temperature range", "Injection", "", "K", 1, Widget::number}},
            {Kind::emitter_particles, "part_uniform_temperature", {"Temperature", "Injection", "", "K", 1, Widget::number}},
            {Kind::emitter_particles, "part_inject_fuel", {"Fuel amount", "Injection", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_inject_flames", {"Flames amount", "Injection", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "part_inject_velocity", {"Velocity amount", "Injection", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_bounciness_limits", {"Bounciness limits", "Collisions", "", "", 1, Widget::number}},
            {Kind::emitter_particles, "particles_friction_limits", {"Friction limits", "Collisions", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "particles_occlusion", {"Occlusion", "Emission", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "particles_force_rnd_coherent", {"Force rnd coherent", "Velocity", "", "%", 1, Widget::number}},
            {Kind::emitter_particles, "part_extreme_speed", {"Extreme speed", "Velocity", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_initial_velocity_type", {"Initial velocity", "Velocity", "Emitter motion|Velocity range|Radial|Cone", "", 1, Widget::choice}},
            {Kind::emitter_particles, "part_injection", {"Inject into volume", "Injection", "", "", 1, Widget::toggle}},
            {Kind::emitter_particles, "part_bound_type", {"Bound type", "Collisions", "Open|Kill|Stop|Bounce", "", 1, Widget::choice}},
            {Kind::emitter_particles, "part_ground_type", {"Ground type", "Collisions", "Open|Kill|Stop|Bounce", "", 1, Widget::choice}},
            {Kind::simulation, "part_trail_type", {"Trail type", "Particles", "History trail|Sphere cloud", "", 1, Widget::choice}},
            {Kind::simulation, "part_trail_size", {"Particles per trail", "Particles", "1|2|4|8|16|32|64|128|256|512", "", 1, Widget::choice}},
            {Kind::simulation, "part_trail_folding", {"Trail folding", "Particles", "1|2|4|8|16|32", "", 1, Widget::choice}},
            {Kind::simulation, "part_trail_inertia", {"Trail inertia", "Particles", "", "%", 1, Widget::number}},
            {Kind::simulation, "part_trail_inverted_ramp", {"Invert trail ramp", "Particles", "", "", 1, Widget::toggle}},
            {Kind::simulation, "part_trail_sphere_radius", {"Sphere radius scale", "Particles", "", "%", 1, Widget::number}},
            {Kind::simulation, "part_trail_sphere_stretch", {"Sphere stretch", "Particles", "", "%", 1, Widget::number}},
        };
        if (item.kind == Kind::constant && key != "mode") {
            constexpr std::string_view values[]{"value_single", "value_unsigned_single", "value", "value_checkbox"};
            if (key != values[std::get<int>(item.parameter("mode").value)]) return {};
        }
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
        auto described = std::ranges::find_if(entries, [&](const auto& entry) { return entry.kind == item.kind && entry.key == key; });
        if (described != std::end(entries)) return described->layout;
        auto rendering = Definition::rendering_layout(item, key);
        if (!rendering.label.empty()) return rendering;
        auto payload = item.kind == Kind::render ? Payload::render : Definition::for_kind(item.kind).outputs.front().payload;
        if (item.kind == Kind::shading) {
            if (key == "element_smoke_level") return {"Render smoke", "Density", {}, {}, 1, Widget::toggle};
            if (key == "smoke_density_scale") return {"Smoke density scale", "Density", {}, "%"};
            if (key == "smoke_density_min") return {"Smoke density min limit", "Density", {}, "%"};
            if (key == "smoke_density_clamp") return {"Smoke density clamp", "Density", {}, "%"};
            if (key == "element_flames_level") return {"Render flames", "Density", {}, {}, 1, Widget::toggle};
            if (key == "flames_density_scale") return {"Flames density scale", "Density", {}, "%"};
            if (key == "flames_density_min") return {"Flames density min limit", "Density", {}, "%"};
            if (key == "element_fuel_level") return {"Render fuel", "Density", {}, {}, 1, Widget::toggle};
            if (key == "fuel_density_scale") return {"Fuel density scale", "Density", {}, "%"};
            if (key == "fuel_density_min") return {"Fuel density min limit", "Density", {}, "%"};
        }
        if (key == "shape_active") return {"Shape Activity", "Main", {}, {}, 1, Widget::toggle};
        if (key == "force_active") return {"Force activity", item.kind == Kind::force_vorticles ? "Main" : "General", {}, {}, 1, Widget::toggle};
        if (payload == Payload::force && key == "mode") return {"Mode", "General", "Volume & Particles|Volume|Particles", {}, 1, Widget::choice};
        if (item.kind == Kind::shape_noise) {
            if (key == "scale") return {"Scale", "Main"};
            if (key == "seed") return {"Seed", "Main"};
            if (key == "octaves") return {"Octaves", "Main"};
            if (key == "lacunarity") return {"Lacunarity", "Main"};
            if (key == "gain") return {"Gain", "Main"};
            if (key == "amplitude") return {"Amplitude", "Main"};
            if (key == "bias") return {"Bias", "Main"};
            if (key == "animation_speed") return {"Animation speed", "Main"};
            return {};
        }
        if (key == "position") return {"Position", "Transform", {}, "m"};
        if (key == "rotation") return {"Rotation", "Transform", {}, "deg"};
        if (key == "pos") return {"Position", "Transform", {}, "m"};
        if (key == "scale") return {"Scale", "Transform"};
        if (item.kind == Kind::force_vorticles) {
            if (key == "seed") return {"Vorticles seed", "Main"};
            if (key == "count") return {"Vorticles count", "Main"};
            if (key == "spawn_position_type") return {"Position spawn shape", "Position", "Fill Volume|Box|Sphere|Line|Spiral", {}, 1, Widget::choice};
            int shape = std::get<int>(item.parameter("spawn_position_type").value);
            if (key == "box_size" && shape == 1) return {"Size", "Position", {}, "m"};
            if (key == "surface" && shape == 1) return {"Spawn on surface", "Position", {}, {}, 1, Widget::toggle};
            if (key == "sphere_radius" && shape == 2) return {"Radius", "Position", {}, "m"};
            if (key == "line_length" && shape == 3) return {"Length", "Position", {}, "m"};
            if (shape == 4) {
                if (key == "spiral_radius") return {"Radius", "Position", {}, "m"};
                if (key == "spiral_revolutions") return {"Revolutions", "Position"};
                if (key == "spiral_height") return {"Height", "Position", {}, "m"};
                if (key == "spiral_pinching") return {"Pinching", "Position", {}, "%"};
            }
            if (key == "randomize_position") return {"Randomize position", "Position", {}, "m"};
            if (key == "advection") return {"Advection intensity", "Position", {}, "%"};
            if (key == "damping") return {"Orientation damping", "Orientation", {}, "%"};
            if (key == "spawn_rotation_type") return {"Orientation spawn type", "Orientation", "Constant|Shape Aligned|Point to Center|Random", {}, 1, Widget::choice};
            int orientation = std::get<int>(item.parameter("spawn_rotation_type").value);
            if (key == "orientation_const" && orientation == 0) return {"Orientation", "Orientation"};
            if (key == "spawn_rotation_axis" && (orientation == 1 || orientation == 2)) return {"Orientation axis", "Orientation", "Primary|Secondary|Tertiary", {}, 1, Widget::choice};
            if (key == "invert_rotation_axis") return {"Invert direction", "Orientation", {}, {}, 1, Widget::toggle};
            if (key == "randomize_rotation_axis") return {"Randomize direction", "Orientation", {}, {}, 1, Widget::toggle};
            if (key == "randomize_orientation") return {"Randomize orientation", "Orientation", {}, "%"};
            if (key == "min_life") return {"Min life", "Life", {}, "s"};
            if (key == "max_life") return {"Max life", "Life", {}, "s"};
            if (key == "ramp") return {"Force attenuation", "Force"};
            if (key == "min_velocity") return {"Min twist velocity", "Force"};
            if (key == "max_velocity") return {"Max twist velocity", "Force"};
            if (key == "min_push_velocity") return {"Min push velocity", "Force"};
            if (key == "max_push_velocity") return {"Max push velocity", "Force"};
            if (key == "min_size") return {"Vorticles min radius", "Size", {}, "voxels"};
            if (key == "max_size") return {"Vorticles max radius", "Size", {}, "voxels"};
            if (key == "size_spreading" && (shape == 3 || shape == 4)) return {"Min max usage", "Size", "Random|Ramp Up|Ramp Down|Center Out|Outside In", {}, 1, Widget::choice};
            return {};
        }
        if (item.kind == Kind::shape_transform) return {};
        if (item.kind == Kind::shape_burst) {
            static constexpr std::string_view distribution = "Evenly Distributed|Random|Center To Outside|Outside To Center|X Axis Upward|X Axis Downward|Y Axis Upward|Y Axis Downward|Z Axis Upward|Z Axis Downward";
            if (key == "element_count") return {"Amount of shapes", "Main"};
            if (key == "seed") return {"Random seed", "Main"};
            if (key == "emission") return {"Emission type", "Main", "Single Burst|Repeated Bursts", {}, 1, Widget::choice};
            if (key == "trigger" && std::get<int>(item.parameter("emission").value) == 0) return {"Trigger", "Main", {}, {}, 1, Widget::toggle};
            if (key == "burst_duration") return {"Burst duration", "Main", {}, "s"};
            if (key == "interval" && std::get<int>(item.parameter("emission").value) == 1) return {"Burst interval", "Main", {}, "s"};
            if (key == "expansion_duration") return {"Range of shapes duration", "Main", {}, "s"};
            if (key == "distribution") return {"Distribution shape", "Positions", "Box Random|Box Evenly Distributed On X|Box Evenly Distributed On Y|Box Evenly Distributed On Z|Ellipsoid Random|Ellipsoid Evenly Distributed", {}, 1, Widget::choice};
            if (key == "extents") return {"Extend on X, Y, Z-axis", "Positions", {}, "m"};
            if (key == "trigger_order") return {"Trigger order", "Shapes", "Evenly Distributed|Random|Center To Outside|Outside To Center|X Axis Upward|X Axis Downward|Y Axis Upward|Y Axis Downward|Z Axis Upward|Z Axis Downward|Simultaneous", {}, 1, Widget::choice};
            if (key == "initial_radius") return {"Initial radius", "Shapes", {}, "m"};
            if (key == "size_distribution") return {"Size distribution", "Shapes", distribution, {}, 1, Widget::choice};
            if (key == "expansion_range") return {"Range of expansion", "Shapes", {}, "%"};
            if (key == "shape") return {"Shape type", "Shapes", "Sphere|Cylinder|Ring|Hollow Sphere|Spike", {}, 1, Widget::choice};
            int shape = std::get<int>(item.parameter("shape").value);
            if (shape == 1 || shape == 2 || shape == 4) {
                bool relative = std::get<bool>(item.parameter("relative_thickness").value);
                if (key == "relative_thickness") return {"Thickness is relative", "Shapes", {}, {}, 1, Widget::toggle};
                if (key == "thickness_percent" && relative) return {"Relative thickness", "Shapes", {}, "%"};
                if (key == "thickness" && !relative) return {"Absolute thickness", "Shapes", {}, "m"};
                if (key == "shape_rotation") return {"Shape rotation", "Shapes", {}, "deg"};
                if (key == "rotation_randomness") return {"Rotation randomness", "Shapes", {}, "deg"};
            }
            if (shape == 2 || shape == 3) {
                bool relative = std::get<bool>(item.parameter("relative_width").value);
                if (key == "relative_width") return {"Width is relative", "Shapes", {}, {}, 1, Widget::toggle};
                if (key == "width_percent" && relative) return {"Relative width", "Shapes", {}, "%"};
                if (key == "width" && !relative) return {"Absolute width", "Shapes", {}, "m"};
            }
            if (key == "velocity_injection") return {"Velocity injection", "Shapes", {}, "%"};
            return {};
        }
        if (item.kind == Kind::simulation) {
            bool colored    = std::get<bool>(item.parameter("advection.colored_smoke_mode").value);
            bool combustion = key == "adv_mode" || key.starts_with("master_") || key.starts_with("source.combustion_") || key.starts_with("source.extinction_") || key == "source.fuel_oif" || key == "source.flames_oxygen_weight";
            if (colored && combustion) return {};
            if (colored && (key == "dissipation.temperature" || key == "dissipation.fuel" || key == "dissipation.flames" || key == "source.fuel_dissipation" || key == "source.flames_dissipation")) return {};
            if (colored && (key == "diffusion.temperature_speed" || key == "diffusion.fuel_speed" || key == "diffusion.flames_speed")) return {};
            if (!colored && key == "diffusion.color_speed") return {};
            if (key == "advection.limit_velocity" && std::get<int>(item.parameter("advection.velocity_interpolation").value) == 0) return {};
            if (key == "advection.limit_voxels" && std::get<int>(item.parameter("advection.voxel_interpolation").value) == 0) return {};
            if (key == "fast_upscaler") return std::get<int>(item.parameter("upscale").value) > 1 ? ParameterLayout{"Fast upscaler", "Domain", {}, {}, 1, Widget::toggle} : ParameterLayout{};
            if (key == "projection_control_mode") return {"Control Mode", "Projection", "Simple|Advanced", {}, 1, Widget::choice};
            if (std::ranges::find(projection_parameters, key) != projection_parameters.end() && std::get<int>(item.parameter("projection_control_mode").value) == 0) return {};
            if (key == "diffusion.smoke_speed") return {"Smoke diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.temperature_speed") return {"Temperature diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.fuel_speed") return {"Fuel diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.flames_speed") return {"Flames diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.color_speed") return {"Color diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.velocity_speed") return {"Velocity diffusion speed", "Diffusion", {}, "m/s"};
            bool advanced = std::get<bool>(item.parameter("adv_mode").value);
            if (key == "adv_mode") return {"Advanced", "Combustion", {}, {}, 1, Widget::toggle};
            if (key == "master_smoke") return advanced ? ParameterLayout{} : ParameterLayout{"Generated smoke", "Combustion", {}, "%"};
            if (key == "master_flame") return advanced ? ParameterLayout{} : ParameterLayout{"Flame intensity", "Combustion", {}, "%"};
            if (key == "master_expansion") return advanced ? ParameterLayout{} : ParameterLayout{"Expansion", "Combustion", {}, "%"};
            if (!advanced && (key.starts_with("source.combustion_") || key.starts_with("source.extinction_") || key == "source.fuel_oif" || key == "source.flames_oxygen_weight")) return {};
            if (key == "upscale") return {"Upscaling", "Domain", "None|X2|X3|X4", {}, 1, Widget::choice};
            struct Entry {
                std::string_view key;
                ParameterLayout layout;
            };
            static constexpr Entry entries[]{{"grid_size", {"Voxel count", "Domain"}}, {"voxel_size", {"Voxel size", "Domain", {}, "m"}}, {"bounds_position", {"Bounds Position", "Domain", {}, "m"}}, {"zero_position_x", {"Zero position on X", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"zero_position_y", {"Zero position on Y", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"zero_position_z", {"Zero position on Z", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"simulation_fps", {"Timestep", "Time Control", {}, "Hz"}}, {"dissipation.temperature", {"Temperature dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.velocity", {"Velocity dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.smoke", {"Smoke dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.fuel", {"Fuel dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.flames", {"Flames dissipation (*)", "Dissipation", {}, "%/s"}},
                {"advection.colored_smoke_mode", {"Mode", "Simulation", "Combustion|Colored Smoke", {}, 1, Widget::choice}}, {"advection.limit_voxels", {"Prevent voxel overshoots", "Simulation", {}, {}, 1, Widget::toggle}}, {"advection.velocity_interpolation", {"Velocity Advection method", "Simulation", "Linear|Cubic", {}, 1, Widget::choice}}, {"advection.voxel_interpolation", {"Voxel Advection method", "Simulation", "Linear|Cubic", {}, 1, Widget::choice}}, {"advection.backtrace_order", {"Advection accuracy", "Simulation", "First Order|Second Order|Fourth Order", {}, 1, Widget::choice}}, {"advection.limit_velocity", {"Prevent velocity overshoots", "Simulation", {}, {}, 1, Widget::toggle}}, {"advection.advection_offset", {"Advection offset", "Simulation", {}, "m/s"}}, {"pressure.hourglass_filter_strength", {"Hourglass Filter Strength", "Projection", {}, "%"}}, {"boundary_mask", {"Solid bounds", "Force", {}, {}, 1, Widget::boundaries}},
                {"pressure.collider_removal_amplifier", {"Collider Removal Amplifier", "Projection", {}, "%"}}, {"pressure.reuse_solution", {"Reuse Projection Solution", "Projection", {}, {}, 1, Widget::toggle}}, {"pressure.prevent_velocity_leakage", {"Prevent Velocity Leakage", "Projection", {}, {}, 1, Widget::toggle}}, {"pressure.projection_iterations", {"Projection Iterations", "Projection"}}, {"pressure.multigrid_cycles", {"Multigrid Cycles", "Projection"}}, {"pressure.solve_iterations", {"Solve Iterations", "Projection"}}, {"pressure.sor_iterations", {"SOR Iterations", "Projection"}}, {"pressure.correction_iterations", {"Correction Iterations", "Projection"}}, {"pressure.smooth_weight", {"Smooth weight", "Projection", {}, "%"}}, {"pressure.solve_weight", {"Solve weight", "Projection", {}, "%"}}, {"pressure.sor_weight", {"SOR weight", "Projection", {}, "%"}}, {"source.fuel_oif", {"Oxygen in fuel", "Combustion", {}, "%"}}, {"source.flames_oxygen_weight", {"Oxygen in flames (*)", "Combustion", {}, "%"}},
                {"source.combustion_ignition_temperature", {"Combustion ignition temp", "Combustion", {}, "K"}}, {"source.combustion_temperature_gain", {"Combustion temp gain", "Combustion", {}, "K"}}, {"source.combustion_flames_gain", {"Combustion flames gain", "Combustion", {}, "%"}}, {"source.combustion_fuel_loss", {"Combustion fuel loss", "Combustion", {}, "%"}}, {"source.combustion_gas_release", {"Combustion gas release", "Combustion", {}, "%"}}, {"source.extinction_flames_loss", {"Extinction flames loss", "Combustion", {}, "%"}}, {"source.extinction_smoke_temperature", {"Extinction smoke temp", "Combustion", {}, "K"}}, {"source.extinction_smoke_gain", {"Extinction smoke gain", "Combustion", {}, "%"}}, {"source.combustion_prog_combustion", {"Progressive ignition", "Combustion", {}, "%"}}, {"source.combustion_prog_extinction", {"Progressive extinction", "Combustion", {}, "%"}}, {"source.smoke_dissipation", {"Smoke dissipation (-)", "Dissipation", {}, "%/s"}},
                {"source.fuel_dissipation", {"Fuel dissipation (-)", "Dissipation", {}, "%/s"}}, {"source.flames_dissipation", {"Flames dissipation (-)", "Dissipation", {}, "%/s"}}, {"vorticity.vorticity", {"Small-scale intensity", "Vorticity", {}, "%"}}, {"vorticity.large_vorticity", {"Large-scale intensity", "Vorticity", {}, "%"}}, {"vorticity.vorticity_velocity", {"Velocity mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_temperature", {"Temperature mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_smoke", {"Smoke mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_constant", {"Constant mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_temperature_thresholds", {"Temperature range", "Vorticity", {}, "K"}}, {"vorticity.vorticity_smoke_thresholds", {"Smoke range", "Vorticity"}}, {"vorticity.vorticity_ramp", {"Ramp", "Vorticity"}}, {"source.force_tightness", {"Tightness", "Force", {}, "%"}}, {"source.buoyancy", {"Buoyancy", "Force", {}, "%"}},
                {"source.smoke_weight", {"Smoke weight", "Force", {}, "%"}}, {"source.fuel_weight", {"Fuel weight", "Force", {}, "%"}}, {"source.overall_gravity", {"Gravity", "Force"}}, {"source.wind_direction", {"Wind direction", "Wind"}}, {"source.wind_speed", {"Wind speed", "Wind"}}, {"source.wind_chaos", {"Wind chaos", "Wind"}}, {"source.wind_randomization", {"Wind randomization", "Wind"}}, {"source.shredding_intensity", {"Shredding intensity", "Shredding", {}, "%"}}, {"source.shredding_temp_threshold", {"Temperature threshold", "Shredding", {}, "K"}}, {"source.shredding_threshold_width", {"Threshold width", "Shredding", {}, "K"}}, {"source.mask_shape", {"Mask shape", "Mask", "Sphere|Box|Cylinder", {}, 1, Widget::choice}}, {"source.mask_intensity", {"Mask intensity", "Mask"}}, {"source.mask_distance", {"Mask distance", "Mask"}}, {"freeze", {"Freeze Simulation", "Time Control", {}, {}, 1, Widget::toggle}}};
            auto found = std::ranges::find(entries, key, &Entry::key);
            return found == std::end(entries) ? ParameterLayout{} : found->layout;
        }
        if (payload == Payload::force) {
            if (key == "tether_shape") return {"Tether Mask Shapes", "General", {}, {}, 1, Widget::toggle};
            if (key == "mask_smoke") return {"Smoke mask", "Masking", {}, "%"};
            if (key == "mask_temperature") return {"Temperature mask", "Masking", {}, "%"};
            if (key == "mask_velocity") return {"Velocity mask", "Masking", {}, "%"};
            if (key == "mask_constant") return {"Constant mask", "Masking", {}, "%"};
            if (key == "range_smoke") return {"Smoke Range", "Masking", {}, "%"};
            if (key == "range_temperature") return {"Temperature Range", "Masking", {}, "K"};
            if (key == "push_strength") return {"Push Strength", "General"};
            if (key == "twist_strength") return {"Twist Strength", "General"};
            if (key == "repel_strength") return {"Repel Strength", "General"};
            if (key == "additional_pressure_rate") return {"Additional pressure rate", "General"};
            if (key == "radius") return {"Radius", "General", {}, "m"};
            if (key == "falloff") return {"Falloff", "General", "None|Linear|Quadratic|Cubic|Custom", {}, 1, Widget::choice};
            if (key.starts_with("falloff_") || key == "inverse_falloff" || key == "use_segment" || key == "segment_length") {
                int falloff = std::get<int>(item.parameter("falloff").value);
                if (falloff == 0) return {};
                if (key == "inverse_falloff") return {"Inverse falloff", "General", {}, {}, 1, Widget::toggle};
                if (key == "falloff_percent") return {"Falloff percent", "General", {}, "%"};
                if (key == "falloff_distance") return {"Falloff distance", "General", {}, "m"};
                if (key == "falloff_inner_bound") return {"Falloff inner bound", "General", {}, "m"};
                if (key == "falloff_exponent" && falloff == 4) return {"Falloff exponent", "General"};
                if (key == "use_segment") return {"Use segment", "General", {}, {}, 1, Widget::toggle};
                if (key == "segment_length" && std::get<bool>(item.parameter("use_segment").value)) return {"Segment length", "General", {}, "m"};
                return {};
            }
            if (key == "chaos_scale") return {"Chaos scale", "Chaos"};
            if (key == "chaos_animation_speed") return {"Chaos animation speed", "Chaos"};
            if (key == "chaos_intensity") return {"Chaos intensity", "Chaos", {}, "%"};
            if (key == "chaos_seed") return {"Chaos seed", "Chaos"};
            if (key == "seed") return {"Seed", "General"};
            if (key == "octaves") return {"Octaves", "General"};
            if (key == "lacunarity") return {"Lacunarity", "General"};
            if (key == "gain") return {"Gain", "General"};
            if (key == "amplitude") return {"Amplitude", "General"};
            if (key == "bias") return {"Bias", "General"};
            if (key == "animation_speed") return {"Animation speed", "General"};
            if (key == "curl_noise") return {"Curl noise", "General", {}, {}, 1, Widget::toggle};
            return {};
        }
        if (item.kind == Kind::emitter || item.kind == Kind::collider) {
            if (item.kind == Kind::collider && key == "mode") return {"Mode", "General", "Volume and Particles|Volume|Particles", {}, 1, Widget::choice};
            if (key == "emit_active") return {"Emitter activity", "Activity", {}, {}, 1, Widget::toggle};
            if (key == "collider_active") return {"Collider activity", "General", {}, {}, 1, Widget::toggle};
            if (key == "ignore_collisions") return {"Ignore collisions", "General", {}, {}, 1, Widget::toggle};
            if (key == "burst_duration") return {"Duration of burst", "Activity", {}, "s"};
            if (key == "burst_interval") return {"Burst interval", "Activity", {}, "s"};
            if (item.kind == Kind::emitter) {
                constexpr std::string_view channels[]{"temperature", "fuel", "smoke"};
                constexpr std::string_view methods[]{"Temperature emission type", "Fuel emission type", "Smoke emission type"};
                for (int c = 0; c < 3; ++c) {
                    std::string prefix(channels[c]);
                    if (key == prefix + "_emission_type") return {methods[c], "Emission", "No Emission|Add|Add Clamped|Replace", {}, 1, Widget::choice};
                    int method = std::get<int>(item.parameter(prefix + "_emission_type").value);
                    if ((key == prefix + "_strength" && method != 3) || (key == prefix + "_rate" && method != 1 && method != 2) || (key == prefix + "_max" && method < 2)) return {};
                }
            }
            if (key == "divergence_rnd_intensity") return {"Pressure random intensity", "Pressure", {}, "%"};
            if (key == "divergence_rnd_scale") return {"Pressure random scale", "Pressure"};
            if (key == "divergence_rnd_seed") return {"Pressure random seed", "Pressure"};
            if (key == "divergence_rnd_speed") return {"Pressure random speed", "Pressure"};
            if (key == "smoke_strength") return {"Smoke", "Emission", {}, "%"};
            if (key == "fuel_strength") return {"Fuel", "Emission", {}, "%"};
            if (key == "temperature_strength") return {"Temperature", "Emission", {}, "K"};
            if (key == "temperature_rate") return {"Temperature rate", "Emission", {}, "K/s"};
            if (key == "smoke_rate") return {"Smoke Rate", "Emission", {}, "%/s"};
            if (key == "fuel_rate") return {"Fuel Rate", "Emission", {}, "%/s"};
            if (key == "smoke_max") return {"Max smoke", "Emission", {}, "%"};
            if (key == "fuel_max") return {"Max fuel", "Emission", {}, "%"};
            if (key == "temperature_max") return {"Max temperature", "Emission", {}, "K"};
            if (key == "smoke_tightness") return {"Smoke tightness", "Emission", {}, "%", 100};
            if (key == "fuel_tightness") return {"Fuel tightness", "Emission", {}, "%", 100};
            if (key == "temperature_tightness") return {"Temperature tightness", "Emission", {}, "%", 100};
            if (key == "velocity_transfer") return {"Velocity transfer", item.kind == Kind::emitter ? "Velocity" : "Physics", {}, "%"};
            if (key == "divergence_rate") return {"Additional pressure rate", "Pressure"};
            if (key == "emission_smoothness") return {"Emission gradient", "Emission"};
            if (key == "smoke_primary_color") return {"Smoke color", "Emission", {}, {}, 1, Widget::color};
            return {};
        }
        if (item.kind == Kind::shape || item.kind == Kind::modifier || item.kind == Kind::blend) {
            if (key == "type" && item.kind == Kind::shape) return {"Shape", "Main", "Sphere|Box|Rounded Box|Capsule|Torus|Cylinder|Rounded Cylinder|Tube|Cone|Rounded Cone|Ellipsoid|Hemisphere|Spiral", {}, 1, Widget::choice};
            if (key == "type" && item.kind == Kind::modifier) return {"Type", "Main", "Rounding|Golf ball|Invert|Shell", {}, 1, Widget::choice};
            if (key == "type" && item.kind == Kind::blend) return {"Type", "Main", "Union|Smooth Union|Subtraction|Smooth Subtraction|Intersection|Smooth Intersection|Add|Morph", {}, 1, Widget::choice};
            int type = std::get<int>(item.parameter("type").value);
            if (item.kind == Kind::shape) {
                struct Entry {
                    int type;
                    std::string_view key;
                    std::string_view label;
                };
                static constexpr Entry entries[]{{0, "sphere_radius", "Radius"}, {0, "sphere_trace", "Trace"}, {1, "box_size", "Size"}, {2, "rounded_box_size", "Size"}, {2, "rounded_box_bevel", "Bevel"}, {3, "capsule_radius", "Radius"}, {3, "capsule_length", "Length"}, {4, "torus_inner_radius", "Inner radius"}, {4, "torus_outer_radius", "Outer radius"}, {5, "cylinder_radius", "Radius"}, {5, "cylinder_height", "Height"}, {6, "rounded_cylinder_radius", "Radius"}, {6, "rounded_cylinder_height", "Height"}, {6, "rounded_cylinder_bevel", "Bevel"}, {7, "tube_radius", "Radius"}, {7, "tube_height", "Height"}, {7, "tube_cap_one", "Cap one"}, {7, "tube_cap_two", "Cap two"}, {7, "tube_thickness", "Thickness"}, {8, "cone_radius_one", "Radius one"}, {8, "cone_radius_two", "Radius two"}, {8, "cone_height", "Height"}, {9, "rounded_cone_radius_one", "Radius one"}, {9, "rounded_cone_radius_two", "Radius two"}, {9, "rounded_cone_height", "Height"}, {10, "ellipsoid_radius", "Radius"}, {11, "hemisphere_radius", "Radius"},
                    {12, "spiral_radius", "Radius"}, {12, "spiral_revolutions", "Revolutions"}, {12, "spiral_height", "Height"}, {12, "spiral_pinching", "Pinching"}};
                for (const auto& entry : entries)
                    if (entry.type == type && entry.key == key) {
                        if (key == "sphere_trace" || key.starts_with("tube_cap_")) return {entry.label, "Main", {}, {}, 1, Widget::toggle};
                        return {entry.label, "Main", {}, key == "spiral_pinching" ? "%" : key == "spiral_revolutions" ? "" : "m"};
                    }
            } else if (item.kind == Kind::modifier) {
                if (type == 0 && key == "thickness") return {"Thickness", "Main"};
                if (type == 1 && key == "frequency") return {"Frequency", "Main"};
                if (type == 1 && key == "amplitude") return {"Amplitude", "Main"};
                if (type == 2 && key == "offset") return {"Offset", "Main"};
                if (type == 3 && key == "shell_thickness") return {"Thickness", "Main"};
                if (type == 3 && key == "shell_alignment") return {"Direction", "Main", "Inward|Centered|Outward", {}, 1, Widget::choice};
            } else if (item.kind == Kind::blend) {
                if ((type == 1 || type == 3 || type == 5) && key == "smoothness") return {"Smoothness", "Main"};
                if ((type == 2 || type == 3 || type == 6) && key == "bias") return {"Bias", "Main"};
                if (type == 6 && key == "range") return {"Range", "Main"};
                if (type == 6 && key == "amplitude") return {"Amplitude", "Main"};
                if (type == 7 && key == "weight") return {"Weight", "Main"};
            }
            if (key == "seed") return {"Seed", "Main"};
            if (key == "octaves") return {"Octaves", "Main"};
            return {};
        }
        if (item.kind == Kind::output) {
            if (key == "volume_post_process") return {"Volume post process", "Post Process", "None|Motion Blur|Sharpen|Dilate", {}, 1, Widget::choice};
            int process = std::get<int>(item.parameter("volume_post_process").value);
            if (key == "motionblur_intensity" && process == 1) return {"Motion blur intensity", "Post Process", {}, "%"};
            if (key.ends_with("_mb_style") && process == 1) {
                if (key == "smoke_mb_style") return {"Smoke style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                if (key == "temperature_mb_style") return {"Temperature style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                if (key == "fuel_mb_style") return {"Fuel style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                if (key == "flames_mb_style") return {"Flames style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                if (key == "colored_smoke_mb_style") return {"Colored smoke style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
            }
            if (process == 2) {
                if (key == "sharpen_smoke_intensity") return {"Sharpen smoke", "Post Process", {}, "%"};
                if (key == "sharpen_temperature_intensity") return {"Sharpen temperature", "Post Process", {}, "%"};
                if (key == "sharpen_fuel_intensity") return {"Sharpen fuel", "Post Process", {}, "%"};
                if (key == "sharpen_flames_intensity") return {"Sharpen flames", "Post Process", {}, "%"};
                if (key == "sharpen_colored_smoke_intensity") return {"Sharpen colors", "Post Process", {}, "%"};
            }
            if (process == 3) {
                if (key == "dilate_smoke") return {"Smoke dilate", "Post Process", {}, "%"};
                if (key == "dilate_temperature") return {"Temperature dilate", "Post Process", {}, "%"};
                if (key == "dilate_fuel") return {"Fuel dilate", "Post Process", {}, "%"};
                if (key == "dilate_flames") return {"Flames dilate", "Post Process", {}, "%"};
                if (key == "dilate_colored_smoke") return {"Colored smoke dilate", "Post Process", {}, "%"};
                if (key == "dilate_softness") return {"Dilate softness", "Post Process", {}, "%"};
            }
            if (key.starts_with("modulations.")) {
                int slot    = key[12] - '0';
                auto suffix = key.substr(14);
                constexpr std::string_view groups[]{"Post Modulation", "Post Modulation 2", "Post Modulation 3", "Post Modulation 4"};
                auto group = groups[slot];
                if (suffix == "active") return {"Active", group, {}, {}, 1, Widget::toggle};
                if (!std::get<bool>(item.parameter("modulations." + std::to_string(slot) + ".active").value)) return {};
                if (suffix == "source_combustion") return {"Source", group, "Smoke|Temperature|Fuel|Flames|Velocity|Vorticity|Height|Post Processed Smoke|Post Processed Temperature|Post Processed Fuel|Post Processed Flames|Pre Processed Smoke|Pre Processed Temperature|Pre Processed Fuel|Pre Processed Flames|Masking Shapes SDF|Noise|Constant", {}, 1, Widget::choice};
                if (suffix == "target_combustion") return {"Target", group, "Smoke|Temperature|Flames|Fuel|Smoke and Flames|All", {}, 1, Widget::choice};
                if (suffix == "operator_combustion") return {"Operator", group, "Replace|Add Sub|Min|Max|Multiply", {}, 1, Widget::choice};
                if (suffix == "source_range") return {"Source Range", group, {}, "%"};
                if (suffix == "target_range") return {"Target Range", group, {}, "%"};
                if (suffix == "mask_source") return {"Masking Source", group, "None|Smoke|Temperature|Fuel|Flames|Velocity|Vorticity|Height|Post Processed Smoke|Post Processed Temperature|Post Processed Fuel|Post Processed Flames|Pre Processed Smoke|Pre Processed Temperature|Pre Processed Fuel|Pre Processed Flames|Masking Shapes SDF|Noise", {}, 1, Widget::choice};
                int source = std::get<int>(item.parameter("modulations." + std::to_string(slot) + ".source_combustion").value);
                int mask   = std::get<int>(item.parameter("modulations." + std::to_string(slot) + ".mask_source").value);
                if (mask != 0) {
                    if (suffix == "mask_source_range") return {"Masking Source Range", group, {}, "%"};
                    if (suffix == "mask_target_range") return {"Masking Target Range", group, {}, "%"};
                }
                if (source == 17 && suffix == "constant_amplitude") return {"Constant Amplitude", group};
                if (source == 16 || mask == 17) {
                    if (suffix == "noise_seed") return {"Noise Seed", group};
                    if (suffix == "noise_size") return {"Noise scale", group};
                    if (suffix == "noise_position") return {"Noise Position", group, {}, "m"};
                    if (suffix == "noise_speed") return {"Noise animation speed", group};
                    if (suffix == "noise_octaves") return {"Noise Octaves", group};
                    if (suffix == "noise_lacunarity") return {"Noise FBM Lacunarity", group};
                    if (suffix == "noise_gain") return {"Noise FBM Gain", group};
                }
                return {};
            }
            if (key == "border_mask_ramp") return {"Mask ramp", "Slicing Mask"};
            struct Face {
                std::string_view name;
                std::string_view width;
                std::string_view border;
            };
            constexpr Face faces[]{{"x_minus", "X minimum width", "X minimum offset"}, {"x_plus", "X maximum width", "X maximum offset"}, {"y_minus", "Y minimum width", "Y minimum offset"}, {"y_plus", "Y maximum width", "Y maximum offset"}, {"z_minus", "Z minimum width", "Z minimum offset"}, {"z_plus", "Z maximum width", "Z maximum offset"}};
            for (auto face : faces) {
                if (key == std::string(face.name) + "_width") return {face.width, "Slicing Mask", {}, "%"};
                if (key == std::string(face.name) + "_border") return {face.border, "Slicing Mask", {}, "%"};
            }
            return {};
        }
        if (key == "target") return {"Target", "Camera"};
        if (key == "yaw") return {"Yaw", "Camera", {}, "deg", 57.29577951308232};
        if (key == "pitch") return {"Pitch", "Camera", {}, "deg", 57.29577951308232};
        if (key == "distance") return {"Distance", "Camera", {}, "m"};
        if (key == "auto_frame") return {"Auto frame", "Camera", {}, {}, 1, Widget::toggle};
        if (key == "lens") return {"Lens", "Camera"};
        if (key == "direction") return {"Direction", "Light"};
        if (key == "intensity") return {"Intensity", "Light"};
        if (key == "background") return {"Background", "Display", {}, {}, 1, Widget::color};
        if (key == "exposure") return {"Exposure", "Display"};
        if (key == "extinction") return {"Extinction", "Volume"};
        if (key == "flame_emission") return {"Flame emission", "Volume"};
        if (key == "top_fade") return {"Top fade", "Volume"};
        if (key == "scattering") return {"Scattering", "Volume"};
        if (key == "frequency") return {"Frequency", "Main", {}, "Hz"};
        if (key == "base") return {"Base", "Main"};
        if (key == "phase") return {"Phase", "Main", {}, "deg"};
        if (key == "offset") return {"Offset", "Main", {}, "s"};
        if (key == "mix") return {"Mix", "Main", {}, "%"};
        return {};
    }
    ParameterLayout Definition::curve_layout(const Node& item, std::size_t index) {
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
        if (item.kind == Kind::oscillator) {
            bool custom = false;
            for (int channel = 0; channel < 3; ++channel) custom |= std::get<int>(item.parameter("waveforms." + std::to_string(channel)).value) == 8;
            return custom ? ParameterLayout{"Custom waveform", "Waveform"} : ParameterLayout{};
        }
        if (item.kind == Kind::shape_burst) return {"Remapping Curve", "Shapes"};
        if (item.kind == Kind::output) {
            auto pass = index / 3, slot = index % 3;
            auto prefix = "modulations." + std::to_string(pass) + ".";
            if (!std::get<bool>(item.parameter(prefix + "active").value)) return {};
            int source = std::get<int>(item.parameter(prefix + "source_combustion").value);
            int mask   = std::get<int>(item.parameter(prefix + "mask_source").value);
            if (slot == 0 && source != 16 && mask != 17 || slot == 2 && mask == 0) return {};
            constexpr std::string_view labels[]{"Per octave curve", "Remapping Curve", "Masking Curve"};
            constexpr std::string_view groups[]{"Post Modulation", "Post Modulation 2", "Post Modulation 3", "Post Modulation 4"};
            return {labels[slot], groups[pass]};
        }
        return {};
    }
    std::vector<Parameter> Definition::default_parameters(Kind kind) {
        std::vector<Parameter> result;
        auto bind = [&](std::string_view key, const auto& value) {
            Value output = SceneCompiler::native_value(value);
            if (kind == Kind::emitter) {
                if (key.ends_with("_tightness") || key == "emit_pulse_cycle" || key == "emit_pulse_active") return;
                if constexpr (std::is_same_v<std::decay_t<decltype(value)>, float>) {
                    if (key == "emit_active") output = value != 0;
                    else {
                        double multiplier = key == "velocity_transfer" ? 20.0 : key.starts_with("fuel_") || key.starts_with("smoke_") || key == "divergence_rate" || key == "divergence_rnd_intensity" ? 100.0 : 1.0;
                        output            = static_cast<double>(value) * multiplier;
                    }
                }
                if constexpr (std::is_arithmetic_v<std::decay_t<decltype(value)>>)
                    if (key == "divergence_rnd_seed") output = static_cast<double>(value);
            }
            if constexpr (std::is_same_v<std::decay_t<decltype(value)>, float>)
                if (key.starts_with("dissipation.")) output = 100.0 * (1.0 - std::pow(static_cast<double>(value), 60.0));
            if constexpr (std::is_same_v<std::decay_t<decltype(value)>, float>) {
                if (key == "pressure.collider_removal_amplifier") output = (1.0 - static_cast<double>(value)) * 100.0;
                if (key == "vorticity.vorticity_ramp") output = 1.0 / static_cast<double>(value);
            }
            if constexpr (std::is_same_v<std::decay_t<decltype(value)>, double>)
                if (key == "simulation_fps") output = 1.0 / value;
            if (kind == Kind::simulation) {
                if constexpr (std::is_same_v<std::decay_t<decltype(value)>, float>) {
                    double multiplier = key == "source.buoyancy" || key == "source.combustion_flames_gain" || key == "source.combustion_fuel_loss" || key == "source.combustion_gas_release" || key == "source.combustion_prog_combustion" || key == "source.combustion_prog_extinction" || key == "source.extinction_flames_loss" || key == "source.extinction_smoke_gain" || key == "source.flames_oxygen_weight" || key == "source.force_tightness" || key == "source.fuel_oif" || key == "source.fuel_weight" || key == "source.shredding_intensity" || key == "source.smoke_weight" || key.starts_with("vorticity.") && key != "vorticity.vorticity_ramp" || key == "pressure.hourglass_filter_strength" || key.ends_with("_weight") && key.starts_with("pressure.") ? 100.0 : 1.0;
                    if (!std::holds_alternative<double>(output)) output = static_cast<double>(value) * multiplier;
                    if (key == "source.flames_oxygen_weight") output = (1.0 - static_cast<double>(value)) * 100.0;
                    if (key == "source.extinction_smoke_temperature") output = static_cast<double>(value) - .001;
                    if (key == "source.overall_gravity") output = static_cast<double>(value) / .0005;
                    if (key == "source.smoke_dissipation" || key == "source.fuel_dissipation" || key == "source.flames_dissipation") output = static_cast<double>(value) * 60.0;
                }
                if constexpr (std::is_same_v<std::decay_t<decltype(value)>, float3>)
                    if (key == "source.wind_direction" || key == "source.wind_randomization" || key == "advection.advection_offset") output = std::array<double, 3>{value.x, value.y, value.z};
            }
            result.push_back({std::string(key), output, {}});
        };
        auto payload = kind == Kind::render ? Payload::render : Definition::for_kind(kind).outputs.front().payload;
        if (payload == Payload::shape) bind("shape_active", default_shape_active);
        if (payload == Payload::force) bind("force_active", default_force_active);
        if (payload == Payload::force && kind != Kind::force_vorticles) {
            bind("mode", default_force_mode);
            result.back().choices = 3;
        }
        switch (kind) {
        case Kind::shape_particles: append_default_parameters(result, default_shape_particles_parameters); break;
        case Kind::color_constant: bind("RGBA", default_constant_color); break;
        case Kind::color_gradient: bind("color_gradient.color_space", default_gradient_color_space); break;
        case Kind::color_selector: bind("position", default_color_selector_position); break;
        case Kind::emitter_particles: append_default_parameters(result, default_emitter_particles_parameters); break;
        case Kind::shape_burst:
            {
                auto value = default_burst_config;
                SceneCompiler::bind_parameters(value, bind);
                break;
            }
        case Kind::shape: append_default_parameters(result, default_shape_parameters); break;
        case Kind::shape_noise: append_default_parameters(result, default_shape_noise_parameters); break;
        case Kind::modifier: append_default_parameters(result, default_modifier_parameters); break;
        case Kind::blend: append_default_parameters(result, default_blend_parameters); break;
        case Kind::emitter:
            {
                auto value = default_volume_emitter;
                SceneCompiler::bind_parameters(value, bind);
                append_default_parameters(result, default_volume_emitter_parameters);
                break;
            }
        case Kind::collider: append_default_parameters(result, default_collider_parameters); break;
        case Kind::force_vorticles: append_default_parameters(result, default_vorticle_parameters); break;
        case Kind::force_point:
        case Kind::force_line:
        case Kind::force_noise:
        case Kind::force_toroidal:
            bind("pos", default_force_position);
            if (kind != Kind::force_point) bind("rotation", default_force_rotation);
            append_default_parameters(result, default_force_mask_parameters);
            if (kind == Kind::force_noise) {
                append_default_parameters(result, default_noise_force_transform_parameters);
            } else {
                if (kind != Kind::force_point) {
                    append_default_parameters(result, default_force_twist_parameters);
                }
                append_default_parameters(result, default_force_falloff_parameters);
                if (kind == Kind::force_line) {
                    append_default_parameters(result, default_line_force_segment_parameters);
                }
                if (kind == Kind::force_toroidal) bind("radius", default_toroidal_force_radius);
            }
            if (kind == Kind::force_noise) {
                append_default_parameters(result, default_noise_force_parameters);
            } else {
                append_default_parameters(result, default_force_chaos_parameters);
            }
            break;
        case Kind::simulation:
            {
                append_default_parameters(result, default_simulation_parameters);
                pyro::Config value{static_cast<float>(default_simulation_voxel_size)};
                SceneCompiler::bind_parameters(value, bind);
                break;
            }
        case Kind::output:
            append_default_parameters(result, default_output_parameters);
            for (std::string_view channel : {"smoke", "temperature", "fuel", "flames", "colored_smoke"}) {
                bind(std::string(channel) + "_mb_style", default_output_motion_blur_style);
                bind("sharpen_" + std::string(channel) + "_intensity", default_output_sharpen_intensity);
                bind("dilate_" + std::string(channel), default_output_dilate_amount);
            }
            for (std::string_view face : {"x_minus", "x_plus", "y_minus", "y_plus", "z_minus", "z_plus"}) {
                bind(std::string(face) + "_border", default_output_border);
                bind(std::string(face) + "_width", default_output_border_width);
            }
            for (int i = 0; i < 4; ++i) {
                std::string prefix = "modulations." + std::to_string(i) + ".";
                bind(prefix + "active", default_modulation_active);
                bind(prefix + "source_combustion", default_modulation_source_combustion);
                bind(prefix + "target_combustion", default_modulation_target_combustion);
                bind(prefix + "operator_combustion", default_modulation_operator_combustion);
                bind(prefix + "mask_source", default_modulation_mask_source);
                for (std::string_view range : {"source_range", "target_range", "mask_source_range", "mask_target_range"}) bind(prefix + std::string(range), default_modulation_range);
                bind(prefix + "noise_position", default_modulation_noise_position);
                bind(prefix + "noise_size", default_modulation_noise_size);
                bind(prefix + "noise_speed", default_modulation_noise_speed);
                bind(prefix + "noise_octaves", default_modulation_noise_octaves);
                bind(prefix + "noise_seed", default_modulation_noise_seed);
                bind(prefix + "noise_lacunarity", default_modulation_noise_lacunarity);
                bind(prefix + "noise_gain", default_modulation_noise_gain);
                bind(prefix + "constant_amplitude", default_modulation_constant_amplitude);
            }
            break;
        case Kind::shape_transform: break;
        case Kind::constant: append_default_parameters(result, default_constant_parameters); break;
        case Kind::oscillator:
            for (int c = 0; c < 3; ++c) bind("waveforms." + std::to_string(c), default_oscillator_waveform);
            append_default_parameters(result, default_oscillator_parameters);
            break;
        case Kind::cycle:
            for (int c = 0; c < 3; ++c) bind("modes." + std::to_string(c), default_cycle_mode);
            append_default_parameters(result, default_cycle_parameters);
            break;
        case Kind::combine: append_default_parameters(result, default_combine_parameters); break;
        case Kind::adsr: append_default_parameters(result, default_adsr_parameters); break;
        case Kind::math:
            for (int c = 0; c < 3; ++c) bind("ins." + std::to_string(c), default_math_input);
            for (int c = 0; c < 3; ++c) bind("expressions." + std::to_string(c), std::string(default_math_expression));
            break;
        case Kind::time_shift: append_default_parameters(result, default_time_shift_parameters); break;
        case Kind::camera: append_default_parameters(result, default_camera_parameters); break;
        case Kind::shading: append_default_parameters(result, default_shading_parameters); break;
        default: break;
        }
        if (kind == Kind::emitter || kind == Kind::collider || kind == Kind::shape_transform) {
            append_default_parameters(result, default_transform_parameters);
        }
        auto rendering = Definition::rendering_parameters(kind);
        result.insert(result.end(), std::make_move_iterator(rendering.begin()), std::make_move_iterator(rendering.end()));
        struct ParameterRange {
            Kind kind;
            std::string_view key;
            double minimum;
            double maximum;
            double exponent;
            unsigned int choices;
        };
        static constexpr ParameterRange ranges[]{
            {Kind::shading, "element_smoke_level", 0.0, 0.0, 1, 0u},
            {Kind::shading, "smoke_density_scale", 0.0, 300.0, 1, 0u},
            {Kind::shading, "smoke_density_min", 0.0, 100.0, 1, 0u},
            {Kind::shading, "smoke_density_clamp", 0.0, 1000.0, 1, 0u},
            {Kind::shading, "element_flames_level", 0.0, 0.0, 1, 0u},
            {Kind::shading, "flames_density_scale", 0.0, 300.0, 1, 0u},
            {Kind::shading, "flames_density_min", 0.0, 100.0, 1, 0u},
            {Kind::shading, "element_fuel_level", 0.0, 0.0, 1, 0u},
            {Kind::shading, "fuel_density_scale", 0.0, 300.0, 1, 0u},
            {Kind::shading, "fuel_density_min", 0.0, 100.0, 1, 0u},
            {Kind::shape, "box_size", 0.0, 50.0, 1, 0u},
            {Kind::shape, "capsule_length", 0.0, 50.0, 1, 0u},
            {Kind::shape, "capsule_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "cone_height", 0.0, 50.0, 1, 0u},
            {Kind::shape, "cone_radius_one", 0.0, 50.0, 1, 0u},
            {Kind::shape, "cone_radius_two", 0.0, 50.0, 1, 0u},
            {Kind::shape, "cylinder_height", 0.0, 50.0, 1, 0u},
            {Kind::shape, "cylinder_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "ellipsoid_radius", 0.001, 50.0, 1, 0u},
            {Kind::shape, "hemisphere_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "pos", -50.0, 50.0, 1, 0u},
            {Kind::shape, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::shape, "rounded_box_bevel", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_box_size", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_cone_height", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_cone_radius_one", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_cone_radius_two", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_cylinder_bevel", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_cylinder_height", 0.0, 50.0, 1, 0u},
            {Kind::shape, "rounded_cylinder_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "shape_active", 0.0, 0.0, 1, 0u},
            {Kind::shape, "sphere_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "sphere_trace", 0.0, 0.0, 1, 0u},
            {Kind::shape, "spiral_height", 0.0, 50.0, 1, 0u},
            {Kind::shape, "spiral_pinching", 0.0, 100.0, 1, 0u},
            {Kind::shape, "spiral_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "spiral_revolutions", 0.0, 5.0, 1, 0u},
            {Kind::shape, "torus_inner_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "torus_outer_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "tube_cap_one", 0.0, 0.0, 1, 0u},
            {Kind::shape, "tube_cap_two", 0.0, 0.0, 1, 0u},
            {Kind::shape, "tube_height", 0.0, 50.0, 1, 0u},
            {Kind::shape, "tube_radius", 0.0, 50.0, 1, 0u},
            {Kind::shape, "tube_thickness", 0.001, 5.0, 1, 0u},
            {Kind::shape, "type", 0.0, 0.0, 1, 13u},
            {Kind::modifier, "amplitude", -10.0, 10.0, 1, 0u},
            {Kind::modifier, "frequency", 0.0, 250.0, 1, 0u},
            {Kind::modifier, "offset", -20.0, 20.0, 1, 0u},
            {Kind::modifier, "shape_active", 0.0, 0.0, 1, 0u},
            {Kind::modifier, "shell_alignment", 0.0, 0.0, 1, 3u},
            {Kind::modifier, "shell_thickness", 0.0, 20.0, 1, 0u},
            {Kind::modifier, "thickness", 0.0, 20.0, 1, 0u},
            {Kind::modifier, "type", 0.0, 0.0, 1, 4u},
            {Kind::blend, "amplitude", 0.0, 10.0, 1, 0u},
            {Kind::blend, "bias", -2.0, 2.0, 1, 0u},
            {Kind::blend, "range", 0.01, 2.0, 1, 0u},
            {Kind::blend, "shape_active", 0.0, 0.0, 1, 0u},
            {Kind::blend, "smoothness", 0.01, 10.0, 1, 0u},
            {Kind::blend, "type", 0.0, 0.0, 1, 8u},
            {Kind::blend, "weight", 0.0, 1.0, 1, 0u},
            {Kind::emitter, "burst_duration", 0.0, 10.0, 1, 0u},
            {Kind::emitter, "burst_interval", 0.0, 10.0, 1, 0u},
            {Kind::emitter, "divergence_rate", -1000.0, 1000.0, 1, 0u},
            {Kind::emitter, "divergence_rnd_intensity", 0.0, 100.0, 1, 0u},
            {Kind::emitter, "divergence_rnd_scale", 0.0, 1.0, 1, 0u},
            {Kind::emitter, "divergence_rnd_seed", 0.0, 65536.0, 1, 0u},
            {Kind::emitter, "divergence_rnd_speed", 0.0, 20.0, 1, 0u},
            {Kind::emitter, "emission_smoothness", 0.0, 100.0, 1, 0u},
            {Kind::emitter, "emit_active", 0.0, 0.0, 1, 0u},
            {Kind::emitter, "emitter_albedo", 0.0, 1.0, 1, 0u},
            {Kind::emitter, "emitter_emissive", 0.0, 1.0, 1, 0u},
            {Kind::emitter, "fuel_emission_type", 0.0, 0.0, 1, 4u},
            {Kind::emitter, "fuel_max", 0.0, 200.0, 1, 0u},
            {Kind::emitter, "fuel_rate", 0.0, 1500.0, 1, 0u},
            {Kind::emitter, "fuel_strength", 0.0, 120.0, 1, 0u},
            {Kind::emitter, "position", -50.0, 50.0, 1, 0u},
            {Kind::emitter, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::emitter, "smoke_emission_type", 0.0, 0.0, 1, 4u},
            {Kind::emitter, "smoke_max", 0.0, 1000.0, 1, 0u},
            {Kind::emitter, "smoke_primary_color", 0.0, 1.0, 1, 0u},
            {Kind::emitter, "smoke_rate", 0.0, 1500.0, 1, 0u},
            {Kind::emitter, "smoke_strength", 0.0, 120.0, 1, 0u},
            {Kind::emitter, "temperature_emission_type", 0.0, 0.0, 1, 4u},
            {Kind::emitter, "temperature_max", 0.0, 10000.0, 1, 0u},
            {Kind::emitter, "temperature_rate", 0.0, 10000.0, 1, 0u},
            {Kind::emitter, "temperature_strength", 0.0, 10000.0, 1, 0u},
            {Kind::emitter, "velocity_transfer", -200.0, 200.0, 1, 0u},
            {Kind::collider, "collider_active", 0.0, 0.0, 1, 0u},
            {Kind::collider, "ignore_collisions", 0.0, 0.0, 1, 0u},
            {Kind::collider, "position", -50.0, 50.0, 1, 0u},
            {Kind::collider, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::collider, "velocity_transfer", -200.0, 200.0, 1, 0u},
            {Kind::force_point, "additional_pressure_rate", -100.0, 100.0, 1, 0u},
            {Kind::force_point, "chaos_animation_speed", 0.0, 10.0, 1, 0u},
            {Kind::force_point, "chaos_intensity", 0.0, 250.0, 1, 0u},
            {Kind::force_point, "chaos_scale", 0.0, 10.0, 1, 0u},
            {Kind::force_point, "chaos_seed", 1.0, 10000.0, 1, 0u},
            {Kind::force_point, "falloff", 0.0, 0.0, 1, 5u},
            {Kind::force_point, "falloff_distance", 0.0, 50.0, 1, 0u},
            {Kind::force_point, "falloff_exponent", 0.025, 10.0, 1, 0u},
            {Kind::force_point, "falloff_inner_bound", 0.0, 50.0, 1, 0u},
            {Kind::force_point, "falloff_percent", 0.0, 100.0, 1, 0u},
            {Kind::force_point, "force_active", 0.0, 0.0, 1, 0u},
            {Kind::force_point, "inverse_falloff", 0.0, 0.0, 1, 0u},
            {Kind::force_point, "mask_constant", -100.0, 100.0, 1, 0u},
            {Kind::force_point, "mask_smoke", -100.0, 100.0, 1, 0u},
            {Kind::force_point, "mask_temperature", -100.0, 100.0, 1, 0u},
            {Kind::force_point, "mask_velocity", -100.0, 100.0, 1, 0u},
            {Kind::force_point, "pos", -50.0, 50.0, 1, 0u},
            {Kind::force_point, "range_smoke", 0.0, 300.0, 1, 0u},
            {Kind::force_point, "range_temperature", 0.0, 10000.0, 1, 0u},
            {Kind::force_point, "repel_strength", -2.0, 2.0, 1, 0u},
            {Kind::force_point, "show_mask", 0.0, 0.0, 1, 0u},
            {Kind::force_point, "tether_shape", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "adv_mode", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "advection.advection_offset", -15.0, 15.0, 1, 0u},
            {Kind::simulation, "advection.backtrace_order", 0.0, 0.0, 1, 3u},
            {Kind::simulation, "advection.colored_smoke_mode", 0.0, 0.0, 1, 2u},
            {Kind::simulation, "advection.limit_velocity", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "advection.limit_voxels", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "advection.velocity_interpolation", 0.0, 0.0, 1, 2u},
            {Kind::simulation, "advection.voxel_interpolation", 0.0, 0.0, 1, 2u},
            {Kind::simulation, "bounds_position", -512.0, 512.0, 1, 0u},
            {Kind::simulation, "diffusion.color_speed", 0.0, 3.0, 1, 0u},
            {Kind::simulation, "diffusion.flames_speed", 0.0, 3.0, 1, 0u},
            {Kind::simulation, "diffusion.fuel_speed", 0.0, 3.0, 1, 0u},
            {Kind::simulation, "diffusion.smoke_speed", 0.0, 3.0, 1, 0u},
            {Kind::simulation, "diffusion.temperature_speed", 0.0, 3.0, 1, 0u},
            {Kind::simulation, "diffusion.velocity_speed", 0.0, 3.0, 1, 0u},
            {Kind::simulation, "dissipation.flames", 0.0, 99.9999, 1, 0u},
            {Kind::simulation, "dissipation.fuel", 0.0, 99.9999, 1, 0u},
            {Kind::simulation, "dissipation.smoke", 0.0, 99.9999, 1, 0u},
            {Kind::simulation, "dissipation.temperature", 0.0, 99.9999, 1, 0u},
            {Kind::simulation, "dissipation.velocity", 0.0, 99.9999, 1, 0u},
            {Kind::simulation, "fast_upscaler", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "freeze", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "grid_size", 0.0, 512.0, 1, 0u},
            {Kind::simulation, "master_expansion", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "master_flame", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "master_smoke", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "pressure.collider_removal_amplifier", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "pressure.correction_iterations", 0.0, 5.0, 1, 0u},
            {Kind::simulation, "pressure.hourglass_filter_strength", 0.0, 200.0, 1, 0u},
            {Kind::simulation, "pressure.multigrid_cycles", 0.0, 4.0, 1, 0u},
            {Kind::simulation, "pressure.prevent_velocity_leakage", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "pressure.projection_iterations", 1.0, 4.0, 1, 0u},
            {Kind::simulation, "pressure.reuse_solution", 0.0, 0.0, 1, 0u},
            {Kind::simulation, "pressure.smooth_weight", 0.0, 200.0, 1, 0u},
            {Kind::simulation, "pressure.solve_iterations", 0.0, 64.0, 1, 0u},
            {Kind::simulation, "pressure.solve_weight", 0.0, 200.0, 1, 0u},
            {Kind::simulation, "pressure.sor_iterations", 0.0, 20.0, 1, 0u},
            {Kind::simulation, "pressure.sor_weight", 0.0, 200.0, 1, 0u},
            {Kind::simulation, "projection_control_mode", 0.0, 0.0, 1, 2u},
            {Kind::simulation, "simulation_fps", 0.0, 300.0, 1, 0u},
            {Kind::simulation, "source.buoyancy", 0.0, 250.0, 1, 0u},
            {Kind::simulation, "source.combustion_flames_gain", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.combustion_fuel_loss", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.combustion_gas_release", 0.0, 250.0, 1, 0u},
            {Kind::simulation, "source.combustion_ignition_temperature", 0.0001, 6000.0, 1, 0u},
            {Kind::simulation, "source.combustion_prog_combustion", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.combustion_prog_extinction", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.combustion_temperature_gain", 0.0, 10000.0, 1, 0u},
            {Kind::simulation, "source.extinction_flames_loss", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.extinction_smoke_gain", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.extinction_smoke_temperature", 0.0, 6000.0, 1, 0u},
            {Kind::simulation, "source.flames_dissipation", 0.0, 1.0, 1, 0u},
            {Kind::simulation, "source.flames_oxygen_weight", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.force_tightness", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.fuel_dissipation", 0.0, 1.0, 1, 0u},
            {Kind::simulation, "source.fuel_oif", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "source.fuel_weight", -250.0, 250.0, 1, 0u},
            {Kind::simulation, "source.mask_distance", 0.0, 1.0, 1, 0u},
            {Kind::simulation, "source.mask_intensity", 0.0, 1.0, 1, 0u},
            {Kind::simulation, "source.mask_shape", 0.0, 0.0, 1, 3u},
            {Kind::simulation, "source.overall_gravity", -200.0, 200.0, 1, 0u},
            {Kind::simulation, "source.shredding_intensity", 0.0, 200.0, 1, 0u},
            {Kind::simulation, "source.shredding_temp_threshold", 0.0, 8000.0, 1, 0u},
            {Kind::simulation, "source.shredding_threshold_width", 0.0, 1000.0, 1, 0u},
            {Kind::simulation, "source.smoke_dissipation", 0.0, 1.0, 1, 0u},
            {Kind::simulation, "source.smoke_weight", -250.0, 250.0, 1, 0u},
            {Kind::simulation, "source.wind_chaos", 0.0, 2.0, 1, 0u},
            {Kind::simulation, "source.wind_direction", -1.0, 1.0, 1, 0u},
            {Kind::simulation, "source.wind_randomization", 0.0, 1.0, 1, 0u},
            {Kind::simulation, "source.wind_speed", 0.0, 10.0, 1, 0u},
            {Kind::simulation, "upscale", 0.0, 0.0, 1, 4u},
            {Kind::simulation, "vorticity.large_vorticity", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_constant", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_ramp", 0.001, 5.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_smoke", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_smoke_thresholds", 0.0, 300.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_temperature", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_temperature_thresholds", 0.0, 10000.0, 1, 0u},
            {Kind::simulation, "vorticity.vorticity_velocity", 0.0, 100.0, 1, 0u},
            {Kind::simulation, "voxel_size", 0.001, 2.0, 1, 0u},
            {Kind::simulation, "zero_position_x", 0.0, 0.0, 1, 3u},
            {Kind::simulation, "zero_position_y", 0.0, 0.0, 1, 3u},
            {Kind::simulation, "zero_position_z", 0.0, 0.0, 1, 3u},
            {Kind::output, "border_mask_ramp", 0.2, 5.0, 1, 0u},
            {Kind::output, "colored_smoke_mb_style", 0.0, 0.0, 1, 4u},
            {Kind::output, "dilate_colored_smoke", -250.0, 500.0, 1, 0u},
            {Kind::output, "dilate_flames", -250.0, 500.0, 1, 0u},
            {Kind::output, "dilate_fuel", -250.0, 500.0, 1, 0u},
            {Kind::output, "dilate_smoke", -250.0, 500.0, 1, 0u},
            {Kind::output, "dilate_softness", -250.0, 500.0, 1, 0u},
            {Kind::output, "dilate_temperature", -250.0, 500.0, 1, 0u},
            {Kind::output, "flames_mb_style", 0.0, 0.0, 1, 4u},
            {Kind::output, "fuel_mb_style", 0.0, 0.0, 1, 4u},
            {Kind::output, "modulations.0.active", 0.0, 0.0, 1, 0u},
            {Kind::output, "modulations.0.constant_amplitude", 0.0, 1.0, 1, 0u},
            {Kind::output, "modulations.0.mask_source", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.0.mask_source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.0.mask_target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.0.noise_gain", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.0.noise_lacunarity", 0.0, 10.0, 1, 0u},
            {Kind::output, "modulations.0.noise_octaves", 1.0, 8.0, 1, 0u},
            {Kind::output, "modulations.0.noise_position", -50.0, 50.0, 1, 0u},
            {Kind::output, "modulations.0.noise_seed", 0.0, 65536.0, 1, 0u},
            {Kind::output, "modulations.0.noise_size", 0.25, 50.0, 1, 0u},
            {Kind::output, "modulations.0.noise_speed", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.0.operator_combustion", 0.0, 0.0, 1, 5u},
            {Kind::output, "modulations.0.source_combustion", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.0.source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.0.target_combustion", 0.0, 0.0, 1, 6u},
            {Kind::output, "modulations.0.target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.1.active", 0.0, 0.0, 1, 0u},
            {Kind::output, "modulations.1.constant_amplitude", 0.0, 1.0, 1, 0u},
            {Kind::output, "modulations.1.mask_source", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.1.mask_source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.1.mask_target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.1.noise_gain", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.1.noise_lacunarity", 0.0, 10.0, 1, 0u},
            {Kind::output, "modulations.1.noise_octaves", 1.0, 8.0, 1, 0u},
            {Kind::output, "modulations.1.noise_position", -50.0, 50.0, 1, 0u},
            {Kind::output, "modulations.1.noise_seed", 0.0, 65536.0, 1, 0u},
            {Kind::output, "modulations.1.noise_size", 0.25, 50.0, 1, 0u},
            {Kind::output, "modulations.1.noise_speed", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.1.operator_combustion", 0.0, 0.0, 1, 5u},
            {Kind::output, "modulations.1.source_combustion", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.1.source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.1.target_combustion", 0.0, 0.0, 1, 6u},
            {Kind::output, "modulations.1.target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.2.active", 0.0, 0.0, 1, 0u},
            {Kind::output, "modulations.2.constant_amplitude", 0.0, 1.0, 1, 0u},
            {Kind::output, "modulations.2.mask_source", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.2.mask_source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.2.mask_target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.2.noise_gain", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.2.noise_lacunarity", 0.0, 10.0, 1, 0u},
            {Kind::output, "modulations.2.noise_octaves", 1.0, 8.0, 1, 0u},
            {Kind::output, "modulations.2.noise_position", -50.0, 50.0, 1, 0u},
            {Kind::output, "modulations.2.noise_seed", 0.0, 65536.0, 1, 0u},
            {Kind::output, "modulations.2.noise_size", 0.25, 50.0, 1, 0u},
            {Kind::output, "modulations.2.noise_speed", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.2.operator_combustion", 0.0, 0.0, 1, 5u},
            {Kind::output, "modulations.2.source_combustion", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.2.source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.2.target_combustion", 0.0, 0.0, 1, 6u},
            {Kind::output, "modulations.2.target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.3.active", 0.0, 0.0, 1, 0u},
            {Kind::output, "modulations.3.constant_amplitude", 0.0, 1.0, 1, 0u},
            {Kind::output, "modulations.3.mask_source", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.3.mask_source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.3.mask_target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "modulations.3.noise_gain", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.3.noise_lacunarity", 0.0, 10.0, 1, 0u},
            {Kind::output, "modulations.3.noise_octaves", 1.0, 8.0, 1, 0u},
            {Kind::output, "modulations.3.noise_position", -50.0, 50.0, 1, 0u},
            {Kind::output, "modulations.3.noise_seed", 0.0, 65536.0, 1, 0u},
            {Kind::output, "modulations.3.noise_size", 0.25, 50.0, 1, 0u},
            {Kind::output, "modulations.3.noise_speed", 0.0, 2.0, 1, 0u},
            {Kind::output, "modulations.3.operator_combustion", 0.0, 0.0, 1, 5u},
            {Kind::output, "modulations.3.source_combustion", 0.0, 0.0, 1, 18u},
            {Kind::output, "modulations.3.source_range", 0.0, 100.0, 1, 0u},
            {Kind::output, "modulations.3.target_combustion", 0.0, 0.0, 1, 6u},
            {Kind::output, "modulations.3.target_range", -200.0, 200.0, 1, 0u},
            {Kind::output, "motionblur_intensity", 0.0, 250.0, 1, 0u},
            {Kind::output, "sharpen_colored_smoke_intensity", -200.0, 500.0, 1, 0u},
            {Kind::output, "sharpen_flames_intensity", -200.0, 500.0, 1, 0u},
            {Kind::output, "sharpen_fuel_intensity", -200.0, 500.0, 1, 0u},
            {Kind::output, "sharpen_smoke_intensity", -200.0, 500.0, 1, 0u},
            {Kind::output, "sharpen_temperature_intensity", -200.0, 500.0, 1, 0u},
            {Kind::output, "smoke_mb_style", 0.0, 0.0, 1, 4u},
            {Kind::output, "temperature_mb_style", 0.0, 0.0, 1, 4u},
            {Kind::output, "volume_post_process", 0.0, 0.0, 1, 4u},
            {Kind::output, "x_minus_border", 0.0, 100.0, 1, 0u},
            {Kind::output, "x_minus_width", 0.0, 100.0, 1, 0u},
            {Kind::output, "x_plus_border", 0.0, 100.0, 1, 0u},
            {Kind::output, "x_plus_width", 0.0, 100.0, 1, 0u},
            {Kind::output, "y_minus_border", 0.0, 100.0, 1, 0u},
            {Kind::output, "y_minus_width", 0.0, 100.0, 1, 0u},
            {Kind::output, "y_plus_border", 0.0, 100.0, 1, 0u},
            {Kind::output, "y_plus_width", 0.0, 100.0, 1, 0u},
            {Kind::output, "z_minus_border", 0.0, 100.0, 1, 0u},
            {Kind::output, "z_minus_width", 0.0, 100.0, 1, 0u},
            {Kind::output, "z_plus_border", 0.0, 100.0, 1, 0u},
            {Kind::output, "z_plus_width", 0.0, 100.0, 1, 0u},
            {Kind::constant, "mode", 0.0, 0.0, 1, 4u},
            {Kind::constant, "value", -100.0, 100.0, 1, 0u},
            {Kind::constant, "value_checkbox", 0.0, 0.0, 1, 0u},
            {Kind::constant, "value_single", -100.0, 100.0, 1, 0u},
            {Kind::constant, "value_unsigned_single", 0.0, 100.0, 1, 0u},
            {Kind::oscillator, "amount", -100.0, 100.0, 1, 0u},
            {Kind::oscillator, "attenuation", 0.0, 100.0, 1, 0u},
            {Kind::oscillator, "base", -100.0, 100.0, 1, 0u},
            {Kind::oscillator, "frequency", 0.001, 10.0, 2, 0u},
            {Kind::oscillator, "phase", 0.0, 360.0, 1, 0u},
            {Kind::oscillator, "waveforms.0", 0, 0, 1, 9u},
            {Kind::oscillator, "waveforms.1", 0, 0, 1, 9u},
            {Kind::oscillator, "waveforms.2", 0, 0, 1, 9u},
            {Kind::math, "expressions.0", 0.0, 0.0, 1, 0u},
            {Kind::math, "expressions.1", 0.0, 0.0, 1, 0u},
            {Kind::math, "expressions.2", 0.0, 0.0, 1, 0u},
            {Kind::math, "ins.0", -1.0, 1.0, 1, 0u},
            {Kind::math, "ins.1", -1.0, 1.0, 1, 0u},
            {Kind::math, "ins.2", -1.0, 1.0, 1, 0u},
            {Kind::time_shift, "offset", -2.0, 2.0, 3, 0u},
            {Kind::time_shift, "scale", 0.0, 300.0, 2, 0u},
            {Kind::camera, "distance", 0.001, 100.0, 1, 0u},
            {Kind::scene, "exposure", 0.1, 5.0, 1, 0u},
            {Kind::force_line, "additional_pressure_rate", -100.0, 100.0, 1, 0u},
            {Kind::force_line, "chaos_animation_speed", 0.0, 10.0, 1, 0u},
            {Kind::force_line, "chaos_intensity", 0.0, 250.0, 1, 0u},
            {Kind::force_line, "chaos_scale", 0.0, 10.0, 1, 0u},
            {Kind::force_line, "chaos_seed", 1.0, 10000.0, 1, 0u},
            {Kind::force_line, "falloff", 0.0, 0.0, 1, 5u},
            {Kind::force_line, "falloff_distance", 0.0, 50.0, 1, 0u},
            {Kind::force_line, "falloff_exponent", 0.025, 10.0, 1, 0u},
            {Kind::force_line, "falloff_inner_bound", 0.0, 50.0, 1, 0u},
            {Kind::force_line, "falloff_percent", 0.0, 100.0, 1, 0u},
            {Kind::force_line, "force_active", 0.0, 0.0, 1, 0u},
            {Kind::force_line, "inverse_falloff", 0.0, 0.0, 1, 0u},
            {Kind::force_line, "mask_constant", -100.0, 100.0, 1, 0u},
            {Kind::force_line, "mask_smoke", -100.0, 100.0, 1, 0u},
            {Kind::force_line, "mask_temperature", -100.0, 100.0, 1, 0u},
            {Kind::force_line, "mask_velocity", -100.0, 100.0, 1, 0u},
            {Kind::force_line, "pos", -50.0, 50.0, 1, 0u},
            {Kind::force_line, "push_strength", -5.0, 5.0, 1, 0u},
            {Kind::force_line, "range_smoke", 0.0, 300.0, 1, 0u},
            {Kind::force_line, "range_temperature", 0.0, 10000.0, 1, 0u},
            {Kind::force_line, "repel_strength", -5.0, 5.0, 1, 0u},
            {Kind::force_line, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::force_line, "segment_length", 0.0, 50.0, 1, 0u},
            {Kind::force_line, "show_mask", 0.0, 0.0, 1, 0u},
            {Kind::force_line, "tether_shape", 0.0, 0.0, 1, 0u},
            {Kind::force_line, "twist_strength", -5.0, 5.0, 1, 0u},
            {Kind::force_line, "use_segment", 0.0, 0.0, 1, 0u},
            {Kind::force_noise, "amplitude", 0.0, 10.0, 1, 0u},
            {Kind::force_noise, "animation_speed", -2.0, 2.0, 1, 0u},
            {Kind::force_noise, "bias", -10.0, 10.0, 1, 0u},
            {Kind::force_noise, "curl_noise", 0.0, 0.0, 1, 0u},
            {Kind::force_noise, "force_active", 0.0, 0.0, 1, 0u},
            {Kind::force_noise, "gain", 0.0, 2.0, 1, 0u},
            {Kind::force_noise, "lacunarity", 0.0, 10.0, 1, 0u},
            {Kind::force_noise, "mask_constant", -100.0, 100.0, 1, 0u},
            {Kind::force_noise, "mask_smoke", -100.0, 100.0, 1, 0u},
            {Kind::force_noise, "mask_temperature", -100.0, 100.0, 1, 0u},
            {Kind::force_noise, "mask_velocity", -100.0, 100.0, 1, 0u},
            {Kind::force_noise, "octaves", 1.0, 8.0, 1, 0u},
            {Kind::force_noise, "pos", -50.0, 50.0, 1, 0u},
            {Kind::force_noise, "range_smoke", 0.0, 300.0, 1, 0u},
            {Kind::force_noise, "range_temperature", 0.0, 10000.0, 1, 0u},
            {Kind::force_noise, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::force_noise, "scale", 0.0, 100.0, 1, 0u},
            {Kind::force_noise, "seed", 0.0, 1000.0, 1, 0u},
            {Kind::force_noise, "show_mask", 0.0, 0.0, 1, 0u},
            {Kind::force_noise, "tether_shape", 0.0, 0.0, 1, 0u},
            {Kind::force_toroidal, "additional_pressure_rate", -100.0, 100.0, 1, 0u},
            {Kind::force_toroidal, "chaos_animation_speed", 0.0, 10.0, 1, 0u},
            {Kind::force_toroidal, "chaos_intensity", 0.0, 250.0, 1, 0u},
            {Kind::force_toroidal, "chaos_scale", 0.0, 10.0, 1, 0u},
            {Kind::force_toroidal, "chaos_seed", 1.0, 10000.0, 1, 0u},
            {Kind::force_toroidal, "falloff", 0.0, 0.0, 1, 5u},
            {Kind::force_toroidal, "falloff_distance", 0.0, 50.0, 1, 0u},
            {Kind::force_toroidal, "falloff_exponent", 0.025, 10.0, 1, 0u},
            {Kind::force_toroidal, "falloff_inner_bound", 0.0, 50.0, 1, 0u},
            {Kind::force_toroidal, "falloff_percent", 0.0, 100.0, 1, 0u},
            {Kind::force_toroidal, "force_active", 0.0, 0.0, 1, 0u},
            {Kind::force_toroidal, "inverse_falloff", 0.0, 0.0, 1, 0u},
            {Kind::force_toroidal, "mask_constant", -100.0, 100.0, 1, 0u},
            {Kind::force_toroidal, "mask_smoke", -100.0, 100.0, 1, 0u},
            {Kind::force_toroidal, "mask_temperature", -100.0, 100.0, 1, 0u},
            {Kind::force_toroidal, "mask_velocity", -100.0, 100.0, 1, 0u},
            {Kind::force_toroidal, "pos", -50.0, 50.0, 1, 0u},
            {Kind::force_toroidal, "push_strength", -5.0, 5.0, 1, 0u},
            {Kind::force_toroidal, "radius", 0.0, 50.0, 1, 0u},
            {Kind::force_toroidal, "range_smoke", 0.0, 300.0, 1, 0u},
            {Kind::force_toroidal, "range_temperature", 0.0, 10000.0, 1, 0u},
            {Kind::force_toroidal, "repel_strength", -5.0, 5.0, 1, 0u},
            {Kind::force_toroidal, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::force_toroidal, "show_mask", 0.0, 0.0, 1, 0u},
            {Kind::force_toroidal, "tether_shape", 0.0, 0.0, 1, 0u},
            {Kind::force_toroidal, "twist_strength", -5.0, 5.0, 1, 0u},
            {Kind::shape_noise, "amplitude", 0.0, 10.0, 1, 0u},
            {Kind::shape_noise, "animation_speed", -2.0, 2.0, 1, 0u},
            {Kind::shape_noise, "bias", -10.0, 10.0, 1, 0u},
            {Kind::shape_noise, "gain", 0.0, 2.0, 1, 0u},
            {Kind::shape_noise, "lacunarity", 0.0, 10.0, 1, 0u},
            {Kind::shape_noise, "octaves", 1.0, 8.0, 1, 0u},
            {Kind::shape_noise, "scale", 0.0, 100.0, 1, 0u},
            {Kind::shape_noise, "seed", 0.0, 65536.0, 1, 0u},
            {Kind::shape_noise, "shape_active", 0.0, 0.0, 1, 0u},
            {Kind::shape_transform, "position", -50.0, 50.0, 1, 0u},
            {Kind::shape_transform, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::shape_transform, "shape_active", 0.0, 0.0, 1, 0u},
            {Kind::shape_burst, "burst_duration", 0.0, 10.0, 2, 0u},
            {Kind::shape_burst, "distribution", 0.0, 0.0, 1, 6u},
            {Kind::shape_burst, "element_count", 1.0, 20.0, 1, 0u},
            {Kind::shape_burst, "emission", 0.0, 0.0, 1, 2u},
            {Kind::shape_burst, "expansion_duration", 0.01, 2.0, 2, 0u},
            {Kind::shape_burst, "expansion_range", 0.0, 250.0, 1, 0u},
            {Kind::shape_burst, "initial_radius", 0.05, 10.0, 1, 0u},
            {Kind::shape_burst, "interval", 0.0, 10.0, 2, 0u},
            {Kind::shape_burst, "position", -50.0, 50.0, 1, 0u},
            {Kind::shape_burst, "relative_thickness", 0.0, 0.0, 1, 0u},
            {Kind::shape_burst, "relative_width", 0.0, 0.0, 1, 0u},
            {Kind::shape_burst, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::shape_burst, "rotation_randomness", 0.0, 180.0, 1, 0u},
            {Kind::shape_burst, "seed", 0.0, 10000.0, 1, 0u},
            {Kind::shape_burst, "shape", 0.0, 0.0, 1, 5u},
            {Kind::shape_burst, "shape_active", 0.0, 0.0, 1, 0u},
            {Kind::shape_burst, "shape_rotation", -360.0, 360.0, 1, 0u},
            {Kind::shape_burst, "size_distribution", 0.0, 0.0, 1, 10u},
            {Kind::shape_burst, "thickness", 0.0, 10.0, 1, 0u},
            {Kind::shape_burst, "thickness_percent", 0.0, 100.0, 1, 0u},
            {Kind::shape_burst, "trigger", 0.0, 0.0, 1, 0u},
            {Kind::shape_burst, "trigger_order", 0.0, 0.0, 1, 11u},
            {Kind::shape_burst, "velocity_injection", -200.0, 200.0, 1, 0u},
            {Kind::shape_burst, "width", 0.0, 10.0, 1, 0u},
            {Kind::shape_burst, "width_percent", 0.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "advection", 0.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "box_size", 0.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "count", 1.0, 512.0, 1, 0u},
            {Kind::force_vorticles, "damping", 0.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "force_active", 0.0, 0.0, 1, 0u},
            {Kind::force_vorticles, "invert_rotation_axis", 0.0, 0.0, 1, 0u},
            {Kind::force_vorticles, "line_length", 0.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "max_life", 0.0, 10.0, 1, 0u},
            {Kind::force_vorticles, "max_push_velocity", -5.0, 5.0, 1, 0u},
            {Kind::force_vorticles, "max_size", 1.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "max_velocity", -5.0, 5.0, 1, 0u},
            {Kind::force_vorticles, "min_life", 0.0, 10.0, 1, 0u},
            {Kind::force_vorticles, "min_push_velocity", -5.0, 5.0, 1, 0u},
            {Kind::force_vorticles, "min_size", 1.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "min_velocity", -5.0, 5.0, 1, 0u},
            {Kind::force_vorticles, "orientation_const", -1.0, 1.0, 1, 0u},
            {Kind::force_vorticles, "position", -50.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "ramp", 0.1, 10.0, 1, 0u},
            {Kind::force_vorticles, "randomize_orientation", 0.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "randomize_position", 0.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "randomize_rotation_axis", 0.0, 0.0, 1, 0u},
            {Kind::force_vorticles, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::force_vorticles, "seed", 0.0, 10000.0, 1, 0u},
            {Kind::force_vorticles, "size_spreading", 0.0, 0.0, 1, 5u},
            {Kind::force_vorticles, "spawn_position_type", 0.0, 0.0, 1, 5u},
            {Kind::force_vorticles, "spawn_rotation_axis", 0.0, 0.0, 1, 3u},
            {Kind::force_vorticles, "spawn_rotation_type", 0.0, 0.0, 1, 4u},
            {Kind::force_vorticles, "sphere_radius", 0.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "spiral_height", 0.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "spiral_pinching", 0.0, 100.0, 1, 0u},
            {Kind::force_vorticles, "spiral_radius", 0.0, 50.0, 1, 0u},
            {Kind::force_vorticles, "spiral_revolutions", 0.0, 5.0, 1, 0u},
            {Kind::force_vorticles, "surface", 0.0, 0.0, 1, 0u},
            {Kind::cycle, "frequency", 0.001, 10.0, 2, 0u},
            {Kind::cycle, "modes.0", 0, 0, 1, 3u},
            {Kind::cycle, "modes.1", 0, 0, 1, 3u},
            {Kind::cycle, "modes.2", 0, 0, 1, 3u},
            {Kind::cycle, "phase", 0.0, 360.0, 1, 0u},
            {Kind::combine, "mix", -100.0, 100.0, 1, 0u},
            {Kind::combine, "mode", 0.0, 0.0, 1, 3u},
            {Kind::emitter_particles, "part_gravity_intensity", -100, 100, 1, 0u},
            {Kind::emitter_particles, "part_velocity_damping", 0, 250, 1, 0u},
            {Kind::emitter_particles, "position", -50, 50, 1, 0u},
            {Kind::emitter_particles, "rotation", -360, 360, 1, 0u},
            {Kind::emitter_particles, "part_emission_rate", 0, 1000000, 4, 0u},
            {Kind::emitter_particles, "part_emitter_active", 0, 0, 1, 0u},
            {Kind::emitter_particles, "seed", 0, 1000000, 1, 0u},
            {Kind::emitter_particles, "part_emission_burst_size", 0, 5000000, 4, 0u},
            {Kind::emitter_particles, "part_emitter_burst", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_emitter_burst_reset", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_type", 0, 0, 1, 2u},
            {Kind::emitter_particles, "part_blend_type", 0, 0, 1, 3u},
            {Kind::emitter_particles, "part_emission_cond", 0, 0, 1, 5u},
            {Kind::emitter_particles, "part_emission_style", 0, 0, 1, 3u},
            {Kind::emitter_particles, "part_style_entangled_count", 1, 20000, 1, 0u},
            {Kind::emitter_particles, "part_style_clumped_count", 1, 20000, 1, 0u},
            {Kind::emitter_particles, "part_style_clumped_size", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_emission_density", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_emission_cluster_size", 0, 0.75, 1, 0u},
            {Kind::emitter_particles, "part_emission_velocity_ref", 0, 15, 1, 0u},
            {Kind::emitter_particles, "particles_physics_limits", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_mass_limits", 0, 1, 1, 0u},
            {Kind::emitter_particles, "particles_size_limits", 0.001, 0.1, 1, 0u},
            {Kind::emitter_particles, "part_display_scale", 1, 500, 4, 0u},
            {Kind::emitter_particles, "particles_lifetime_limits", 0.01, 20, 1, 0u},
            {Kind::emitter_particles, "particles_initial_color_type", 0, 0, 1, 8u},
            {Kind::emitter_particles, "particles_initial_temperature_type", 0, 0, 1, 8u},
            {Kind::emitter_particles, "particles_color_filter_type", 0, 0, 1, 4u},
            {Kind::emitter_particles, "particles_color_filter_flip", 0, 0, 1, 0u},
            {Kind::emitter_particles, "particles_filter_life_limits", 0, 1, 1, 0u},
            {Kind::emitter_particles, "particles_filter_size_limits", 0, 0.1, 1, 0u},
            {Kind::emitter_particles, "particles_filter_speed_limits", 0, 20, 1, 0u},
            {Kind::emitter_particles, "particles_initial_color", 0, 1, 1, 0u},
            {Kind::emitter_particles, "particles_modulation_color", 0, 1, 1, 0u},
            {Kind::emitter_particles, "particles_color_boost", 1, 50000, 4, 0u},
            {Kind::emitter_particles, "particles_alpha", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_alpha_att", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_color_att", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_time_rnd", 0, 200, 1, 0u},
            {Kind::emitter_particles, "particles_cycle_duration", 0.001, 10, 1, 0u},
            {Kind::emitter_particles, "particles_max_speed", 0.01, 3, 1, 0u},
            {Kind::emitter_particles, "particles_noise_frequency", 0.001, 25, 1, 0u},
            {Kind::emitter_particles, "particles_noise_speed", 0, 10, 1, 0u},
            {Kind::emitter_particles, "particles_fading_rate", 0, 250, 1, 0u},
            {Kind::emitter_particles, "part_smoke_fading_rate", 0, 500, 1, 0u},
            {Kind::emitter_particles, "part_flames_fading_rate", 0, 500, 1, 0u},
            {Kind::emitter_particles, "part_temperature_fading_rate", 0, 500, 1, 0u},
            {Kind::emitter_particles, "part_fuel_fading_rate", 0, 500, 1, 0u},
            {Kind::emitter_particles, "part_bounce_randomization", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_tightness", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_velocity_fading_rate", 0, 500, 1, 0u},
            {Kind::emitter_particles, "particles_fading_probability", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_velocity_scale", 0, 500, 1, 0u},
            {Kind::emitter_particles, "particles_render_type", 0, 0, 1, 4u},
            {Kind::emitter_particles, "particles_blur_type", 0, 0, 1, 4u},
            {Kind::emitter_particles, "particles_velocity_limit", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_sharpness", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_roundness", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_emission_jitter", 0, 2, 1, 0u},
            {Kind::emitter_particles, "part_emission_frozen", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_unfreeze_with_collision", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_pause_until_unfreeze", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_unfreeze_with_mask", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_unfreeze_min_simulation_force", 0, 5, 1, 0u},
            {Kind::emitter_particles, "part_unfreeze_min_particles_force", 0, 5, 1, 0u},
            {Kind::emitter_particles, "part_emission_surface", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_cone_inherited", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_cone_direction", -1, 1, 1, 0u},
            {Kind::emitter_particles, "pos_force_offset", -5, 5, 1, 0u},
            {Kind::emitter_particles, "part_cone_spread", 0, 180, 1, 0u},
            {Kind::emitter_particles, "part_cone_filled", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_cone_rounding", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_emit_limits", 0, 15, 1, 0u},
            {Kind::emitter_particles, "part_min_speed", -20, 20, 1, 0u},
            {Kind::emitter_particles, "part_max_speed", -20, 20, 1, 0u},
            {Kind::emitter_particles, "part_speed_scale", 0, 10, 1, 0u},
            {Kind::emitter_particles, "particles_velocity_transfer", -250, 250, 1, 0u},
            {Kind::emitter_particles, "part_colliders_repulsion_distance", 0, 5, 1, 0u},
            {Kind::emitter_particles, "part_colliders_repulsion_intensity", -250, 250, 1, 0u},
            {Kind::emitter_particles, "part_inject_smoke", 0, 100, 4, 0u},
            {Kind::emitter_particles, "part_inject_temperature", 0, 8000, 4, 0u},
            {Kind::emitter_particles, "part_uniform_temperature", 0, 8000, 4, 0u},
            {Kind::emitter_particles, "part_inject_fuel", 0, 100, 4, 0u},
            {Kind::emitter_particles, "part_inject_flames", 0, 100, 4, 0u},
            {Kind::emitter_particles, "part_inject_velocity", 0, 200, 4, 0u},
            {Kind::emitter_particles, "particles_bounciness_limits", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_friction_limits", 0, 100, 1, 0u},
            {Kind::emitter_particles, "particles_occlusion", 0, 200, 1, 0u},
            {Kind::emitter_particles, "particles_force_rnd_coherent", 0, 100, 1, 0u},
            {Kind::emitter_particles, "part_render", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_inject_light", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_inject_occlusion", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_extreme_speed", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_initial_velocity_type", 0, 0, 1, 4u},
            {Kind::emitter_particles, "part_injection", 0, 0, 1, 0u},
            {Kind::emitter_particles, "part_bound_type", 0, 0, 1, 4u},
            {Kind::emitter_particles, "part_ground_type", 0, 0, 1, 4u},
            {Kind::collider, "mode", 0.0, 0.0, 1, 3u},
            {Kind::simulation, "part_trail_type", 0, 0, 1, 2u},
            {Kind::simulation, "part_trail_size", 0, 0, 1, 10u},
            {Kind::simulation, "part_trail_folding", 0, 0, 1, 6u},
            {Kind::simulation, "part_trail_inertia", -100, 100, 1, 0u},
            {Kind::simulation, "part_trail_inverted_ramp", 0, 0, 1, 0u},
            {Kind::simulation, "part_trail_sphere_radius", 100, 3000, 1, 0u},
            {Kind::simulation, "part_trail_sphere_stretch", 0, 300, 1, 0u},
            {Kind::shape_particles, "size_scale_life_interpolation", 0, 0, 1, 4u},
            {Kind::shape_particles, "advection_scale_life_interpolation", 0, 0, 1, 4u},
            {Kind::shape_particles, "tightness_scale_life_interpolation", 0, 0, 1, 4u},
            {Kind::shape_particles, "drag_scale_life_interpolation", 0, 0, 1, 4u},
            {Kind::shape_particles, "chaos_scale_life_interpolation", 0, 0, 1, 4u},
            {Kind::shape_particles, "size_scale_by_life", 0, 0, 1, 0u},
            {Kind::shape_particles, "advection_scale_by_life", 0, 0, 1, 0u},
            {Kind::shape_particles, "tightness_scale_by_life", 0, 0, 1, 0u},
            {Kind::shape_particles, "drag_scale_by_life", 0, 0, 1, 0u},
            {Kind::shape_particles, "chaos_scale_by_life", 0, 0, 1, 0u},
            {Kind::shape_particles, "shape_active", 0, 0, 1, 0u},
            {Kind::shape_particles, "position", -50, 50, 1, 0u},
            {Kind::shape_particles, "rotation", -360, 360, 1, 0u},
            {Kind::shape_particles, "spawn_type", 0, 0, 1, 3u},
            {Kind::shape_particles, "spawn_rate", 0, 50, 1, 0u},
            {Kind::shape_particles, "time_between_bursts", 0.01, 10, 1, 0u},
            {Kind::shape_particles, "burst_size", 0, 64, 1, 0u},
            {Kind::shape_particles, "emission", 0, 0, 1, 0u},
            {Kind::shape_particles, "seed", 0, 1000, 1, 0u},
            {Kind::shape_particles, "min_speed", -20, 20, 1, 0u},
            {Kind::shape_particles, "max_speed", -20, 20, 1, 0u},
            {Kind::shape_particles, "speed_scale", 0, 10, 1, 0u},
            {Kind::shape_particles, "capsules", 0, 0, 1, 0u},
            {Kind::shape_particles, "capsules_stretching", 100, 1000, 1, 0u},
            {Kind::shape_particles, "extreme_speed", 0, 0, 1, 0u},
            {Kind::shape_particles, "initial_speed_type", 0, 0, 1, 3u},
            {Kind::shape_particles, "initial_pos_type", 0, 0, 1, 3u},
            {Kind::shape_particles, "pos_range", 0, 5, 1, 0u},
            {Kind::shape_particles, "pos_radius", 0, 5, 1, 0u},
            {Kind::shape_particles, "pos_surface", 0, 0, 1, 0u},
            {Kind::shape_particles, "cone_direction", -1, 1, 1, 0u},
            {Kind::shape_particles, "cone_spread", 0, 180, 1, 0u},
            {Kind::shape_particles, "emit_min", 0, 15, 1, 0u},
            {Kind::shape_particles, "emit_max", 0, 15, 1, 0u},
            {Kind::shape_particles, "size_range", 0, 1.5, 1, 0u},
            {Kind::shape_particles, "life_range", 0, 5, 1, 0u},
            {Kind::shape_particles, "dragging_pc_range", 0, 100, 1, 0u},
            {Kind::shape_particles, "chaos_range", 0, 100, 1, 0u},
            {Kind::shape_particles, "force_pc", -1000, 1000, 1, 0u},
            {Kind::shape_particles, "gravity", -15, 15, 1, 0u},
            {Kind::shape_particles, "min_init_rotation_speed", -3600, 3600, 1, 0u},
            {Kind::shape_particles, "max_init_rotation_speed", -3600, 3600, 1, 0u},
            {Kind::shape_particles, "impact_decay", 0, 2, 1, 0u},
            {Kind::shape_particles, "impact_velocity_scale_life_reduction", 0, 100, 1, 0u},
            {Kind::shape_particles, "impact_velocity_scale_size", 0, 100, 1, 0u},
            {Kind::shape_particles, "impact_life_reduction", 0, 100, 1, 0u},
            {Kind::shape_particles, "impact_scale", 100, 500, 1, 0u},
            {Kind::shape_particles, "advection", 0, 100, 1, 0u},
            {Kind::shape_particles, "tightness", 0, 100, 1, 0u},
            {Kind::shape_particles, "collisions_friction", 0, 100, 1, 0u},
            {Kind::shape_particles, "collisions_transfer", 0, 100, 1, 0u},
            {Kind::shape_particles, "collisions_bounce", 0, 100, 1, 0u},
            {Kind::shape_particles, "collisions_shapes", 0, 0, 1, 5u},
            {Kind::shape_particles, "collisions_z_minus", 0, 0, 1, 5u},
            {Kind::shape_particles, "collisions_z_plus", 0, 0, 1, 5u},
            {Kind::shape_particles, "collisions_y_minus", 0, 0, 1, 5u},
            {Kind::shape_particles, "collisions_y_plus", 0, 0, 1, 5u},
            {Kind::shape_particles, "collisions_x_minus", 0, 0, 1, 5u},
            {Kind::shape_particles, "collisions_x_plus", 0, 0, 1, 5u},
            {Kind::color_constant, "RGBA", 0.0, 1.0, 1, 0u},
            {Kind::color_gradient, "color_gradient.color_space", 0.0, 0.0, 1, 5u},
            {Kind::color_selector, "position", 0.0, 100.0, 1, 0u},
            {Kind::adsr, "active", 0.0, 0.0, 1, 0u},
            {Kind::adsr, "amount", -100.0, 100.0, 1, 0u},
            {Kind::adsr, "attack", 0.0, 4.0, 2, 0u},
            {Kind::adsr, "base", -100.0, 100.0, 1, 0u},
            {Kind::adsr, "decay", 0.0, 4.0, 2, 0u},
            {Kind::adsr, "release", 0.0, 4.0, 2, 0u},
            {Kind::adsr, "slopes", -5.0, 5.0, 1, 0u},
            {Kind::adsr, "sustain", 0.0, 1.0, 1, 0u},
        };
        for (auto& p : result) {
            auto entry = std::ranges::find_if(ranges, [&](const auto& value) { return value.kind == kind && value.key == p.key; });
            if (entry == std::end(ranges)) continue;
            p.bounds      = {entry->minimum, entry->maximum};
            p.exponent    = entry->exponent;
            p.choices     = entry->choices;
            p.modulatable = p.value.index() != 11 && p.value.index() != 13 && Definition::parameter_change(kind, p.key) != Change::reset;
        }
        return result;
    }
    Parameter& Node::parameter(std::string_view key) { return *std::ranges::find(this->parameters, key, &Parameter::key); }
    const Parameter& Node::parameter(std::string_view key) const { return *std::ranges::find(this->parameters, key, &Parameter::key); }
    std::array<double, 4> components(const Value& value) {
        return std::visit(
            [](const auto& item) {
                std::array<double, 4> result{};
                if constexpr (std::is_same_v<std::decay_t<decltype(item)>, std::string>) throw std::runtime_error("An expression has no numeric components");
                else if constexpr (std::is_arithmetic_v<std::decay_t<decltype(item)>>) result.fill(static_cast<double>(item));
                else
                    for (std::size_t i = 0; i < item.size(); ++i) result[i] = item[i];
                return result;
            },
            value);
    }
    Value from_components(const Value& original, const std::array<double, 4>& values) {
        return std::visit(
            [&](const auto& item) -> Value {
                std::decay_t<decltype(item)> result{};
                if constexpr (std::is_same_v<decltype(result), std::string>) throw std::runtime_error("An expression cannot be driven by a numeric modulator");
                else if constexpr (std::is_arithmetic_v<decltype(result)>) result = static_cast<decltype(result)>(values[0]);
                else
                    for (std::size_t i = 0; i < result.size(); ++i) result[i] = static_cast<typename decltype(result)::value_type>(values[i]);
                return result;
            },
            original);
    }
    std::size_t Graph::node_index(std::uint64_t id) const {
        auto found = std::ranges::find(this->nodes, id, &Node::id);
        if (found == this->nodes.end()) throw std::runtime_error("Node connection refers to a deleted node");
        return static_cast<std::size_t>(found - this->nodes.begin());
    }
    Change Definition::parameter_change(Kind kind, std::string_view key) {
        if ((kind == Kind::emitter && (key == "emitter_albedo" || key == "emitter_emissive" || key == "emitter_emit_light" || key == "emitter_emissive_intensity")) || (kind == Kind::collider && (key == "show_collider" || key == "shadow_caster" || key.starts_with("collider_albedo") || key.starts_with("collider_emissive") || key == "collider_emit_light"))) return Change::rendering;
        if (kind == Kind::simulation && (key == "grid_size" || key == "upscale" || key == "voxel_size" || key.starts_with("zero_position_"))) return Change::reset;
        if (kind == Kind::shading && (key == "smoke_density_scale" || key == "smoke_density_min" || key == "smoke_density_clamp" || key == "flames_density_scale" || key == "flames_density_min" || key == "fuel_density_scale" || key == "fuel_density_min" || key == "element_fuel_level")) return Change::simulation;
        if (kind == Kind::camera || kind == Kind::light || kind == Kind::shading || kind == Kind::scene || kind == Kind::render || kind == Kind::light_ambient || kind == Kind::light_point || kind == Kind::light_spot || kind == Kind::skybox || kind == Kind::ground) return Change::rendering;
        return Change::simulation;
    }
    void Graph::touch(Change change) {
        if (change == Change::reset) ++this->reset_revision;
        if (change != Change::rendering) ++this->simulation_revision;
        ++this->render_revision;
    }
    Node& Graph::add(Kind kind) {
        this->nodes.push_back({this->next_id++, kind, std::string(Definition::for_kind(kind).name), default_node_enabled, Definition::default_parameters(kind)});
        if (kind == Kind::math)
            for (auto& p : this->nodes.back().parameters)
                if (p.key.starts_with("ins.")) p.exposed = default_math_input_exposed;
        auto& curves   = this->nodes.back().curves;
        auto add_curve = [&](std::string name, std::span<const CurveKey> keys) { curves.push_back({std::move(name), {keys.begin(), keys.end()}}); };
        if (kind == Kind::color_gradient) this->nodes.back().gradient.assign(default_gradient_stops.begin(), default_gradient_stops.end());
        if (kind == Kind::shape_particles)
            for (auto name : default_shape_particle_curves) add_curve(std::string(name), default_rising_curve_keys);
        if (kind == Kind::emitter_particles)
            for (const auto& [name, keys] : default_particle_emitter_curves) add_curve(std::string(name), keys);
        if (kind == Kind::oscillator) add_curve(std::string(default_oscillator_curve_name), default_waveform_curve_keys);
        if (kind == Kind::shape_burst) add_curve(std::string(default_burst_curve_name), default_rising_curve_keys);
        if (kind == Kind::output)
            for (int slot = 0; slot < 4; ++slot)
                for (auto name : default_output_modulation_curves) add_curve("modulations." + std::to_string(slot) + "." + std::string(name), default_rising_curve_keys);
        for (auto& curve : curves) curve.update_handles();
        ++this->topology_revision;
        this->touch(Change::simulation);
        return this->nodes.back();
    }
    void Graph::erase(std::span<const std::uint64_t> ids) {
        std::erase_if(this->links, [&](const Link& link) { return std::ranges::find(ids, link.source) != ids.end() || std::ranges::find(ids, link.target) != ids.end(); });
        std::erase_if(this->nodes, [&](const Node& item) { return std::ranges::find(ids, item.id) != ids.end(); });
        ++this->topology_revision;
        this->touch(Change::simulation);
    }
    bool Definition::accepts_input(Kind source, std::size_t output, Kind target, Port port, std::string_view key) {
        auto payload = Definition::for_kind(source).outputs[output].payload;
        if (!key.empty()) return payload == Payload::signal || payload == Payload::color || (payload == Payload::gradient && target == Kind::emitter_particles && key == "particles_initial_color");
        const auto& inputs = Definition::for_kind(target).inputs;
        auto input         = std::ranges::find(inputs, port, &PortDefinition::port);
        return input != inputs.end() && input->payload == payload && !(target == Kind::emitter_particles && port == Port::first && source != Kind::shape);
    }
    void Graph::connect(Link link) {
        auto source = this->node_index(link.source), target = this->node_index(link.target);
        const auto& input = Definition::for_kind(this->nodes[target].kind);
        bool multiple     = !link.parameter.empty();
        if (!link.parameter.empty()) {
            if (!Definition::accepts_input(this->nodes[source].kind, link.output, this->nodes[target].kind, link.port, link.parameter)) throw std::runtime_error("Incompatible parameter input");
            if (std::ranges::find(this->nodes[target].parameters, link.parameter, &Parameter::key) == this->nodes[target].parameters.end()) throw std::runtime_error("Unknown parameter pin");
            if (Definition::parameter_change(this->nodes[target].kind, link.parameter) == Change::reset) throw std::runtime_error("A resource setting cannot be animated");
        } else {
            auto pin = std::ranges::find(input.inputs, link.port, &PortDefinition::port);
            if (!Definition::accepts_input(this->nodes[source].kind, link.output, this->nodes[target].kind, link.port)) throw std::runtime_error("Incompatible node pins");
            multiple = pin->multiple;
        }
        std::vector<std::size_t> pending{target};
        std::vector<bool> visited(this->nodes.size());
        while (!pending.empty()) {
            auto index = pending.back();
            pending.pop_back();
            if (index == source) throw std::runtime_error("Node connections must be acyclic");
            if (visited[index]) continue;
            visited[index] = true;
            for (const auto& edge : this->links)
                if (edge.source == this->nodes[index].id) pending.push_back(this->node_index(edge.target));
        }
        if (!multiple) std::erase_if(this->links, [&](const Link& existing) { return existing.target == link.target && existing.parameter == link.parameter && (!link.parameter.empty() || existing.port == link.port); });
        if (!link.parameter.empty()) this->nodes[target].parameter(link.parameter).exposed = true;
        this->links.push_back(std::move(link));
        ++this->topology_revision;
        this->touch(Change::simulation);
    }
    void Graph::disconnect(std::size_t index) {
        this->links.erase(this->links.begin() + static_cast<std::ptrdiff_t>(index));
        ++this->topology_revision;
        this->touch(Change::simulation);
    }
    void Graph::apply_projection_preset(std::uint64_t id, int preset) {
        auto& item = this->nodes[this->node_index(id)];
        for (std::size_t field = 0; field < projection_parameters.size(); ++field) {
            auto& value = item.parameter(projection_parameters[field]).value;
            value       = from_components(value, {projection_presets[preset][field], 0, 0, 0});
        }
        this->touch(Change::simulation);
    }
    Plan Graph::compile() const {
        std::vector<std::size_t> order;
        std::vector<Connection> connections;
        std::vector<bool> simulation_nodes(this->nodes.size());
        constexpr auto no_simulation = std::numeric_limits<std::size_t>::max();
        std::size_t simulation       = no_simulation;
        for (const auto& edge : this->links) {
            auto source            = this->node_index(edge.source);
            auto target            = this->node_index(edge.target);
            const auto& parameters = this->nodes[target].parameters;
            bool is_parameter      = !edge.parameter.empty();
            std::size_t parameter  = is_parameter ? static_cast<std::size_t>(std::ranges::find(parameters, edge.parameter, &Parameter::key) - parameters.begin()) : 0;
            connections.push_back(Connection{source, target, edge.port, parameter, is_parameter, edge.output});
        }
        std::vector<unsigned char> state(this->nodes.size());
        std::vector<int> shape_depth(this->nodes.size());
        auto visit = [&](auto&& self, std::size_t index) -> void {
            if (state[index] == 1) throw std::runtime_error("Node graph contains a cycle");
            if (state[index] == 2) return;
            state[index]     = 1;
            const auto& item = this->nodes[index];
            for (const auto& edge : connections)
                if (edge.target == index && (item.enabled || item.kind == Kind::simulation || (item.kind == Kind::modifier && !edge.is_parameter && edge.port == Port::shapes) || (item.kind == Kind::blend && !edge.is_parameter && edge.port == Port::first))) self(self, edge.source);
            if (this->nodes[index].enabled)
                for (const auto& pin : Definition::for_kind(this->nodes[index].kind).inputs) {
                    if (pin.required && !std::ranges::any_of(connections, [&](const auto& edge) { return edge.target == index && !edge.is_parameter && edge.port == pin.port; })) throw std::runtime_error(this->nodes[index].name + ": connect " + std::string(pin.name));
                }
            if (item.kind == Kind::shape || item.kind == Kind::shape_noise || item.kind == Kind::shape_burst) shape_depth[index] = item.enabled ? 1 : 0;
            else if (item.kind == Kind::modifier || item.kind == Kind::blend || item.kind == Kind::shape_transform) {
                int first = 0, second = 0;
                for (const auto& edge : connections)
                    if (edge.target == index && !edge.is_parameter) {
                        if (edge.port == Port::first || edge.port == Port::shapes) {
                            if (item.kind == Kind::shape_transform) first = std::max(first, (first != 0) + shape_depth[edge.source]);
                            else first = shape_depth[edge.source];
                        } else if (edge.port == Port::second && item.enabled) second = shape_depth[edge.source];
                    }
                shape_depth[index] = first && second ? std::max(first, 1 + second) : std::max(first, second);
            }
            if (item.kind == Kind::emitter || item.kind == Kind::collider || (!Definition::for_kind(item.kind).outputs.empty() && Definition::for_kind(item.kind).outputs.front().payload == Payload::force) || item.kind == Kind::output) {
                bool first = true;
                for (const auto& edge : connections)
                    if (edge.target == index && !edge.is_parameter && edge.port == Port::shapes && shape_depth[edge.source]) {
                        int limit = item.kind == Kind::collider ? 8 : 2;
                        if (shape_depth[edge.source] + !first > limit) throw std::runtime_error(item.name + ": shape expression exceeds the shader's SDF stack");
                        first = false;
                    }
            }
            state[index] = 2;
            order.push_back(index);
        };
        visit(visit, this->node_index(this->output));
        for (auto index : order)
            if (this->nodes[index].kind == Kind::simulation) {
                if (simulation != no_simulation) throw std::runtime_error("The current renderer supports one active Simulation");
                simulation = index;
            }
        if (simulation == no_simulation) throw std::runtime_error("Connect a Simulation to the project output");
        auto mark = [&](auto&& self, std::size_t index) -> void {
            if (simulation_nodes[index]) return;
            simulation_nodes[index] = true;
            for (const auto& edge : connections)
                if (edge.target == index) self(self, edge.source);
        };
        mark(mark, simulation);
        for (auto index : order)
            if (this->nodes[index].kind == Kind::output || this->nodes[index].kind == Kind::shading) mark(mark, index);
        bool animated_simulation{};
        bool animated_rendering{};
        for (auto index : order) {
            const auto& item = this->nodes[index];
            bool animated    = std::ranges::any_of(item.parameters, [](const auto& value) { return !value.automation.empty(); });
            animated |= item.kind == Kind::oscillator || item.kind == Kind::cycle || item.kind == Kind::adsr || item.kind == Kind::math || item.kind == Kind::time_shift || item.kind == Kind::shape_burst || item.kind == Kind::shape_particles;
            if (animated && simulation_nodes[index]) animated_simulation = true;
            if (animated && !simulation_nodes[index]) animated_rendering = true;
        }
        animated_simulation |= std::ranges::any_of(this->nodes, [](const auto& item) { return item.kind == Kind::shape_particles; });
        return Plan{std::move(order), std::move(connections), std::move(simulation_nodes), simulation, this->topology_revision, animated_simulation, animated_rendering};
    }
    Connection::Connection(std::size_t source, std::size_t target, Port port, std::size_t parameter, bool is_parameter, std::size_t output)
        : source(source),
          target(target),
          port(port),
          parameter(parameter),
          is_parameter(is_parameter),
          output(output) {}
    Plan::Plan(std::vector<std::size_t>&& order, std::vector<Connection>&& connections, std::vector<bool>&& simulation_nodes, std::size_t simulation, std::uint64_t topology_revision, bool animated_simulation, bool animated_rendering)
        : order(std::move(order)),
          connections(std::move(connections)),
          simulation_nodes(std::move(simulation_nodes)),
          simulation(simulation),
          topology_revision(topology_revision),
          animated_simulation(animated_simulation),
          animated_rendering(animated_rendering) {}
    void Node::evaluate_shading(std::span<Value> values) const {
        auto read = [&](std::string_view key) -> Value& { return values[&this->parameter(key) - this->parameters.data()]; };
        if (std::get<bool>(read("adv_mode"))) return;
        double sharpness                                   = std::max(0.0, 1.0 - std::get<double>(read("master_shadowing_sharpness")) * .01);
        double ao                                          = std::get<double>(read("master_ao")) * .01;
        read("adv_parameters.shadowing_intensity")         = std::get<double>(read("master_shadowing_intensity"));
        read("adv_parameters.shapes_shadowing_intensity")  = 100.0;
        read("adv_parameters.shadowing_scattering")        = sharpness * 2.5;
        read("adv_parameters.max_shadow_density")          = std::get<double>(read("master_smoke_thickness")) * .005 + .01;
        read("adv_parameters.extinction_color")            = std::get<std::array<double, 3>>(read("master_extinction_color"));
        read("adv_parameters.scattering_tinting")          = std::get<std::array<double, 3>>(read("master_extinction_color"));
        read("adv_parameters.ao_extinction")               = std::get<std::array<double, 3>>(read("master_extinction_color"));
        read("adv_parameters.mopf_attenuation")            = 95.0;
        read("adv_parameters.mopf_contribution")           = 85.0;
        read("adv_parameters.mopf_phase_attenuation")      = 10.0;
        read("adv_parameters.mopf_octaves")                = 15.0;
        read("adv_parameters.mopf_phase_excentricity")     = std::get<double>(read("master_lighting_anisotropy"));
        read("adv_parameters.scattering_intensity")        = 150.0;
        read("adv_parameters.scattering_intensity_shapes") = 100.0;
        read("adv_parameters.scattering_intensity_ground") = 25.0;
        read("adv_parameters.scattering_attenuation")      = 0.0;
        read("adv_parameters.powder_intensity")            = 0.0;
        read("adv_parameters.ao_active")                   = ao > 0;
        read("adv_parameters.ao_intensity")                = ao * 100;
        read("adv_parameters.ao_intensity_dl")             = 100.0;
        read("adv_parameters.ao_intensity_em")             = 100.0;
        read("adv_parameters.ao_max_attenuation_dl")       = 35 + 60 * ao * ao;
        read("adv_parameters.ao_max_attenuation_em")       = 35 + 60 * ao * ao;
        read("adv_parameters.ao_radius")                   = 1.0;
    }
    void Node::evaluate_combustion(std::span<Value> values) const {
        auto read = [&](std::string_view key) -> Value& { return values[&this->parameter(key) - this->parameters.data()]; };
        if (std::get<bool>(read("adv_mode"))) return;
        double smoke                                   = std::get<double>(read("master_smoke")) * .01;
        double flame                                   = std::get<double>(read("master_flame")) * .01;
        double expansion                               = std::get<double>(read("master_expansion")) * .01;
        read("source.fuel_oif")                        = flame * 100.0;
        read("source.combustion_ignition_temperature") = 2600.0;
        read("source.combustion_temperature_gain")     = 12000.0 * flame;
        read("source.combustion_flames_gain")          = 100.0;
        read("source.combustion_fuel_loss")            = (60.0 - flame * 20.0) - flame * 20.0;
        read("source.combustion_gas_release")          = expansion * 300.0;
        read("source.extinction_smoke_temperature")    = 2160.0;
        read("source.extinction_flames_loss")          = 100.0;
        read("source.extinction_smoke_gain")           = smoke * 100.0;
        read("source.combustion_prog_combustion")      = 50.0;
        read("source.combustion_prog_extinction")      = 50.0;
        read("source.flames_oxygen_weight")            = 100.0;
    }
    namespace {
        struct EvaluationContext {
            const Graph& graph;
            const Plan& plan;
            double time;
            Evaluation& result;
            std::vector<std::vector<unsigned char>> ready;
            EvaluationContext(const Graph& graph, const Plan& plan, double time, Evaluation& result)
                : graph(graph),
                  plan(plan),
                  time(time),
                  result(result),
                  ready(graph.nodes.size()) {
                result.signals.clear();
                for (std::size_t index = 0; index < graph.nodes.size(); ++index) ready[index].resize(graph.nodes[index].parameters.size(), 1);
                for (const auto& edge : plan.connections)
                    if (edge.is_parameter) ready[edge.target][edge.parameter] = 0;
            }
            Value sample_parameter(const Parameter& item, double sample_time, const Value& current) {
                auto output = components(current);
                for (std::size_t c = 0; c < item.automation.size(); ++c) {
                    const auto& curve = item.automation[c];
                    if (curve.keys.empty()) continue;
                    double normalized = std::clamp(curve.sample(sample_time, curve.repeat), 0.0, 1.0);
                    if (item.choices) output[c] = static_cast<double>(std::clamp(static_cast<int>(static_cast<double>(item.choices) * (1.0 - normalized)), 0, static_cast<int>(item.choices) - 1));
                    else if ((std::holds_alternative<bool>(item.value))) output[c] = normalized >= .5 ? 1.0 : 0.0;
                    else output[c] = remap_parameter(normalized, item.bounds, item.exponent);
                }
                return from_components(current, output);
            }
            Value value_at(std::size_t index, std::size_t parameter_index, double) {
                if (ready[index][parameter_index]) return result.parameters[index][parameter_index];
                const auto& original = graph.nodes[index].parameters[parameter_index];
                std::array<double, 3> sum{};
                bool driven = false;
                for (const auto& edge : plan.connections)
                    if (edge.target == index && edge.is_parameter && edge.parameter == parameter_index && graph.nodes[edge.source].enabled) {
                        for (std::size_t p = 0; p < graph.nodes[edge.source].parameters.size(); ++p) value_at(edge.source, p, time);
                        auto payload = Definition::for_kind(graph.nodes[edge.source].kind).outputs[edge.output].payload;
                        if (payload == Payload::gradient) continue;
                        if (payload == Payload::color) {
                            auto color                                = color_at(edge.source);
                            result.parameters[index][parameter_index] = from_components(original.value, color);
                            ready[index][parameter_index]             = 1;
                            return result.parameters[index][parameter_index];
                        }
                        auto cached = std::ranges::find(result.signals, edge.source, &SignalSample::index);
                        std::array<double, 3> signal;
                        if (cached == result.signals.end()) {
                            signal = signal_at(edge.source, time);
                            result.signals.push_back({edge.source, signal});
                        } else signal = cached->value;
                        for (int c = 0; c < 3; ++c) sum[c] += signal[c];
                        driven = true;
                    }
                Value value = result.parameters[index][parameter_index];
                if (driven) {
                    std::array<double, 4> output{};
                    for (int c = 0; c < 3; ++c) {
                        double normalized = (sum[c] + 1.0) * .5;
                        auto bounds       = original.modulation_bounds[c];
                        normalized        = std::clamp((bounds[1] - bounds[0]) * normalized + bounds[0], 0.0, 1.0);
                        if (original.choices) output[c] = static_cast<double>(std::clamp(static_cast<int>(static_cast<double>(original.choices) * (1.0 - normalized)), 0, static_cast<int>(original.choices) - 1));
                        else if ((std::holds_alternative<bool>(original.value))) output[c] = normalized >= .5 ? 1.0 : 0.0;
                        else output[c] = remap_parameter(normalized, original.bounds, original.exponent);
                    }
                    value = from_components(original.value, output);
                }
                ready[index][parameter_index]             = 1;
                result.parameters[index][parameter_index] = value;
                return value;
            }
            std::array<double, 4> color_at(std::size_t index) {
                const auto& item = graph.nodes[index];
                if (item.kind == Kind::color_constant) return std::get<std::array<double, 4>>(result.parameters[index][&item.parameter("RGBA") - item.parameters.data()]);
                auto edge = std::ranges::find_if(plan.connections, [&](const auto& link) { return link.target == index && !link.is_parameter && link.port == Port::first && graph.nodes[link.source].enabled; });
                if (edge == plan.connections.end()) return {};
                const auto& gradient = graph.nodes[edge->source];
                for (std::size_t p = 0; p < gradient.parameters.size(); ++p) value_at(edge->source, p, time);
                int space       = std::get<int>(result.parameters[edge->source][&gradient.parameter("color_gradient.color_space") - gradient.parameters.data()]);
                double position = std::get<double>(result.parameters[index][&item.parameter("position") - item.parameters.data()]) / 100.0;
                auto stops      = gradient.gradient;
                std::ranges::stable_sort(stops, {}, &GradientStop::position);
                return sample_gradient(stops, space, position);
            }
            std::array<double, 3> signal_at(std::size_t index, double sample_time) {
                const auto& item = graph.nodes[index];
                auto read        = [&](std::string_view key) { return result.parameters[index][static_cast<std::size_t>(&item.parameter(key) - item.parameters.data())]; };
                auto input       = [&](Port port, std::array<double, 3> initial, double input_time) {
                    std::array<double, 3> sum{};
                    bool connected = false;
                    for (const auto& edge : plan.connections)
                        if (edge.target == index && !edge.is_parameter && edge.port == port) {
                            auto value = signal_at(edge.source, input_time);
                            for (int c = 0; c < 3; ++c) sum[c] += value[c];
                            connected = true;
                        }
                    return connected ? sum : initial;
                };
                std::array<double, 3> signal{};
                if (item.enabled) switch (item.kind) {
                    case Kind::constant:
                        switch (std::get<int>(read("mode"))) {
                        case 0: signal.fill(std::get<double>(read("value_single")) / 100.0); break;
                        case 1: signal.fill(((std::get<double>(read("value_unsigned_single")) - 50.0) * 2.0) / 100.0); break;
                        case 2:
                            signal = std::get<std::array<double, 3>>(read("value"));
                            for (auto& component : signal) component /= 100.0;
                            break;
                        case 3: signal.fill(std::get<bool>(read("value_checkbox")) ? 1.0 : -1.0); break;
                        }
                        break;
                    case Kind::oscillator:
                        {
                            auto base = std::get<std::array<double, 3>>(read("base")), amount = std::get<std::array<double, 3>>(read("amount")), frequency = std::get<std::array<double, 3>>(read("frequency")), phase = std::get<std::array<double, 3>>(read("phase"));
                            std::array<int, 3> waveforms;
                            for (int c = 0; c < 3; ++c) waveforms[c] = std::get<int>(read("waveforms." + std::to_string(c)));
                            double attenuation = std::get<double>(read("attenuation"));
                            auto random        = [](std::uint32_t index) {
                                index = index * 0x2000u ^ index;
                                return static_cast<double>(((index * index * 0x3d73u + 0xc0ae5u) * index + 0x5208dd0du) & 0x7fffffffu) * -9.313225746154785e-10 + 1.0;
                            };
                            for (int c = 0; c < 3; ++c) {
                                double t        = frequency[c] * sample_time, integral;
                                double fraction = std::modf(phase[c] / 360.0 + t, &integral), value = 0.0;
                                switch (waveforms[c]) {
                                case 1: value = std::sin(fraction * (2.0 * std::numbers::pi)); break;
                                case 2: value = 1.0 - ((1.0 - fraction) + (1.0 - fraction)); break;
                                case 3: value = fraction < .5 ? -1.0 : 1.0; break;
                                case 4:
                                    {
                                        double whole;
                                        double f   = std::modf(t + t, &whole);
                                        auto index = static_cast<std::uint32_t>(static_cast<std::int64_t>(whole)) + static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0));
                                        double y0 = random(index), y1 = random(index + 1u), y2 = random(index + 2u), y3 = random(index + 3u);
                                        double p     = ((y3 - y2) - y0) + y1;
                                        double cubic = p * f, linear = (y2 - y0) * f, square = f * f;
                                        cubic *= square;
                                        double quadratic = ((y0 - y1) - p) * square;
                                        quadratic += cubic;
                                        linear += quadratic;
                                        value = linear + y1;
                                        break;
                                    }
                                case 5:
                                    value = fraction * (random(static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0 + integral))) + 1.0) * .5;
                                    value = value + value - 1.0;
                                    break;
                                case 6:
                                    value = (random(static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0 + integral))) + 1.0) * .5 * (fraction < .5 ? 0.0 : 1.0);
                                    value = value + value - 1.0;
                                    break;
                                case 7: value = random(static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0 + integral))); break;
                                case 8:
                                    {
                                        auto curve = std::ranges::find(item.curves, "custom_waveform", &Curve::name);
                                        value      = curve == item.curves.end() ? 0.0 : curve->sample(fraction);
                                        value      = value + value - 1.0;
                                        break;
                                    }
                                }
                                value     = std::clamp(value, -1.0, 1.0);
                                signal[c] = (attenuation / 100.0) * (amount[c] / 100.0) * value + base[c] / 100.0;
                            }
                            break;
                        }
                    case Kind::cycle:
                        {
                            std::array<int, 3> modes;
                            for (int c = 0; c < 3; ++c) modes[c] = std::get<int>(read("modes." + std::to_string(c)));
                            auto frequency = std::get<std::array<double, 3>>(read("frequency")), phase = std::get<std::array<double, 3>>(read("phase"));
                            for (int c = 0; c < 3; ++c) {
                                double integral, value = phase[c] / 360.0;
                                if (modes[c]) value = std::modf(frequency[c] * sample_time + value, &integral);
                                if (modes[c] == 2) value = 1.0 - value;
                                signal[c] = value + value - 1.0;
                            }
                            break;
                        }
                    case Kind::combine:
                        {
                            auto a = input(Port::first, {}, sample_time), b = input(Port::second, {}, sample_time);
                            double mix = std::get<double>(read("mix")) / 100.0;
                            int mode   = std::get<int>(read("mode"));
                            for (int c = 0; c < 3; ++c) {
                                a[c] *= std::min(1.0, 1.0 - mix);
                                b[c] *= std::min(1.0, 1.0 + mix);
                                signal[c] = mode == 0 ? a[c] + b[c] : mode == 1 ? a[c] - b[c] : a[c] * b[c];
                            }
                            break;
                        }
                    case Kind::adsr:
                        {
                            auto state   = std::ranges::find(result.envelopes, item.id, &EnvelopeState::id);
                            double level = state == result.envelopes.end() ? 0.0 : state->level;
                            auto base = std::get<std::array<double, 3>>(read("base")), amount = std::get<std::array<double, 3>>(read("amount"));
                            for (int c = 0; c < 3; ++c) {
                                double value = level * (amount[c] / 100.0);
                                signal[c]    = value + value + base[c] / 100.0;
                            }
                            break;
                        }
                    case Kind::math:
                        {
                            auto math_input = [&](int port) {
                                std::string key = "ins." + std::to_string(port);
                                auto p          = static_cast<std::size_t>(&item.parameter(key) - item.parameters.data());
                                std::array<double, 3> sum{};
                                bool connected = false;
                                for (const auto& edge : plan.connections)
                                    if (edge.target == index && edge.is_parameter && edge.parameter == p) {
                                        auto source = signal_at(edge.source, sample_time);
                                        for (int c = 0; c < 3; ++c) sum[c] += source[c];
                                        connected = true;
                                    }
                                return connected ? sum : std::get<std::array<double, 3>>(read(key));
                            };
                            for (int c = 0; c < 3; ++c) signal[c] = evaluate_expression(std::get<std::string>(read("expressions." + std::to_string(c))), math_input, c, sample_time, result.random);
                            break;
                        }
                    case Kind::time_shift: signal = input(Port::first, {}, sample_time * (std::get<double>(read("scale")) / 100.0) + std::get<double>(read("offset"))); break;
                    default: break;
                    }
                return signal;
            }
        };
    }
    Evaluation::Evaluation(const Graph& graph, const Plan& plan, double time, bool advance_state) { evaluate(graph, plan, time, advance_state); }
    Transform Evaluation::evaluate_transform(const Graph& graph, std::size_t index) const {
        const auto& item              = graph.nodes[index];
        auto read                     = [&](std::string_view key) -> const Value& { return this->parameters[index][&item.parameter(key) - item.parameters.data()]; };
        std::string_view position_key = item.kind == Kind::shape || item.kind == Kind::force_point || item.kind == Kind::force_line || item.kind == Kind::force_noise || item.kind == Kind::force_toroidal ? "pos" : item.kind == Kind::simulation ? "bounds_position" : "position";
        Transform result{std::get<std::array<double, 3>>(read(position_key)), {}};
        if (item.kind != Kind::force_point && item.kind != Kind::simulation) result.rotation = std::get<std::array<double, 3>>(read("rotation"));
        return result;
    }
    void Evaluation::evaluate(const Graph& graph, const Plan& plan, double time, bool advance_state) {
        if (this->node_ids.size() != graph.nodes.size() || !std::ranges::equal(this->node_ids, graph.nodes, {}, std::identity{}, &Node::id)) {
            std::vector<std::vector<Value>> parameters(graph.nodes.size()), authored(graph.nodes.size());
            for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
                auto previous = std::ranges::find(this->node_ids, graph.nodes[index].id);
                if (previous != this->node_ids.end()) {
                    auto old          = static_cast<std::size_t>(previous - this->node_ids.begin());
                    parameters[index] = std::move(this->parameters[old]);
                    authored[index]   = std::move(this->authored_parameters[old]);
                }
            }
            this->parameters          = std::move(parameters);
            this->authored_parameters = std::move(authored);
            this->node_ids.clear();
            for (const auto& item : graph.nodes) this->node_ids.push_back(item.id);
            std::erase_if(this->envelopes, [&](const auto& entry) { return std::ranges::find(this->node_ids, entry.id) == this->node_ids.end(); });
            std::erase_if(this->transforms, [&](const auto& entry) { return std::ranges::find(this->node_ids, entry.id) == this->node_ids.end(); });
        }
        EvaluationContext context{graph, plan, time, (*this)};
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            auto& values   = this->parameters[index];
            auto& authored = this->authored_parameters[index];
            auto previous  = authored.size();
            values.resize(graph.nodes[index].parameters.size());
            authored.resize(graph.nodes[index].parameters.size());
            for (std::size_t p = 0; p < values.size(); ++p) {
                const auto& parameter = graph.nodes[index].parameters[p];
                if (p >= previous || authored[p] != parameter.value) values[p] = parameter.value;
                authored[p] = parameter.value;
                if (!parameter.automation.empty()) values[p] = context.sample_parameter(parameter, time, values[p]);
            }
        }
        for (std::size_t index = 0; index < graph.nodes.size(); ++index)
            for (std::size_t p = 0; p < graph.nodes[index].parameters.size(); ++p) context.value_at(index, p, time);
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            auto& values     = this->parameters[index];
            if (advance_state && item.kind == Kind::adsr) {
                auto entry = std::ranges::find(this->envelopes, item.id, &EnvelopeState::id);
                if (entry == this->envelopes.end()) {
                    this->envelopes.push_back({item.id});
                    entry = this->envelopes.end() - 1;
                }
                auto& state = *entry;
                auto read   = [&](std::string_view key) -> const Value& { return values[&item.parameter(key) - item.parameters.data()]; };
                bool active = std::get<bool>(read("active"));
                if (!state.previous_active && active) {
                    state.stage = 1;
                    state.level = state.elapsed = 0.0;
                } else if (state.previous_active && !active) {
                    state.stage         = 4;
                    state.release_level = state.level;
                    state.elapsed       = 0.0;
                }
                state.previous_active = active;
                auto slopes           = std::get<std::array<double, 3>>(read("slopes"));
                double attack = std::get<double>(read("attack")), decay = std::get<double>(read("decay")), sustain = std::get<double>(read("sustain")), release = std::get<double>(read("release"));
                switch (state.stage) {
                case 1:
                    if (state.elapsed < attack) {
                        double exponent = slopes[0] >= 0.0 ? slopes[0] + 1.0 : -1.0 / (slopes[0] - 1.0);
                        state.level     = std::pow(state.elapsed / attack, exponent);
                        state.elapsed += 1.0 / 60.0;
                    } else {
                        state.level   = 1.0;
                        state.elapsed = 0.0;
                        state.stage   = 2;
                    }
                    break;
                case 2:
                    if (state.elapsed < decay) {
                        double exponent = slopes[1] <= 0.0 ? 1.0 - slopes[1] : -1.0 / (-1.0 - slopes[1]);
                        state.level     = sustain + (1.0 - sustain) * std::pow(1.0 - state.elapsed / decay, exponent);
                        state.elapsed += 1.0 / 60.0;
                    } else {
                        state.level   = sustain;
                        state.elapsed = 0.0;
                        state.stage   = 3;
                    }
                    break;
                case 3: state.level = sustain; break;
                case 4:
                    if (state.elapsed < release) {
                        double exponent = slopes[2] <= 0.0 ? 1.0 - slopes[2] : -1.0 / (-1.0 - slopes[2]);
                        state.level     = state.release_level * std::pow(1.0 - state.elapsed / release, exponent);
                        state.elapsed += 1.0 / 60.0;
                    } else {
                        state.level = state.elapsed = 0.0;
                        state.stage                 = 0;
                    }
                    break;
                default: state.level = 0.0;
                }
            }
            if (item.kind == Kind::simulation) item.evaluate_combustion(values);
            if (item.kind == Kind::shading) item.evaluate_shading(values);
            if ((item.kind == Kind::shape || item.kind == Kind::collider || item.kind == Kind::emitter || item.kind == Kind::emitter_particles) && plan.simulation < graph.nodes.size() && graph.nodes[plan.simulation].kind == Kind::simulation && index < plan.simulation_nodes.size() && plan.simulation_nodes[index]) {
                auto entry             = std::ranges::find(this->transforms, item.id, &TransformState::id);
                bool initial_transform = entry == this->transforms.end();
                if (initial_transform) entry = this->transforms.emplace(this->transforms.end(), TransformState{item.id});
                auto& state = *entry;
                if (advance_state) state.previous = state.current;
                auto position           = static_cast<std::size_t>(&item.parameter(item.kind == Kind::shape ? "pos" : "position") - item.parameters.data());
                auto rotation           = static_cast<std::size_t>(&item.parameter("rotation") - item.parameters.data());
                state.current           = this->evaluate_transform(graph, index);
                Transform initial       = state.current;
                bool position_animated  = (!item.parameters[position].automation.empty() || std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.is_parameter && edge.target == index && edge.parameter == position; }));
                bool rotation_animated  = (!item.parameters[rotation].automation.empty() || std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.is_parameter && edge.target == index && edge.parameter == rotation; }));
                state.position_animated = position_animated;
                state.rotation_animated = rotation_animated;
                if (initial_transform) state.previous = initial;
                const auto& simulation = graph.nodes[plan.simulation];
                double timestep        = 1.0 / std::get<double>(this->parameters[plan.simulation][&simulation.parameter("simulation_fps") - simulation.parameters.data()]);
                if (position_animated) this->sample_parameter(graph, plan, index, position, time + timestep);
                if (rotation_animated) this->sample_parameter(graph, plan, index, rotation, time + timestep);
                if (position_animated) {
                    const auto future = this->evaluate_transform(graph, index).position;
                    for (int axis = 0; axis < 3; ++axis) state.previous.position[axis] = initial.position[axis] - (future[axis] - initial.position[axis]);
                    this->sample_parameter(graph, plan, index, position, time);
                }
                if (rotation_animated) {
                    const auto future = this->evaluate_transform(graph, index).rotation;
                    for (int axis = 0; axis < 3; ++axis) state.previous.rotation[axis] = initial.rotation[axis] - (future[axis] - initial.rotation[axis]);
                    this->sample_parameter(graph, plan, index, rotation, time);
                }
                state.current = this->evaluate_transform(graph, index);
            }
        }
    }
    void Evaluation::sample_parameter(const Graph& graph, const Plan& plan, std::size_t index, std::size_t field, double time) {
        EvaluationContext context{graph, plan, time, (*this)};
        const auto& parameter = graph.nodes[index].parameters[field];
        if (!parameter.automation.empty()) this->parameters[index][field] = context.sample_parameter(parameter, time, this->parameters[index][field]);
        context.ready[index][field] = 0;
        context.value_at(index, field, time);
    }
    Domain::Domain(const Graph& graph, const Plan& plan, const Evaluation& values) {
        auto index          = plan.simulation;
        auto read           = [&](std::string_view key) -> const Value& { return values.parameters[index][static_cast<std::size_t>(&graph.nodes[index].parameter(key) - graph.nodes[index].parameters.data())]; };
        auto requested_size = std::get<std::array<int, 4>>(read("grid_size"));
        for (int c = 0; c < 3; ++c) size[c] = (static_cast<unsigned int>(requested_size[c]) + 31u) / 32u * 32u;

        pressure_levels = minimum_pressure_levels;
        for (int depth = 4; depth >= 3; --depth) {
            unsigned int divisor = 1u << (depth + 3);
            if (std::ranges::any_of(size, [=](unsigned int value) { return value < divisor || value % divisor != 0; })) continue;
            std::uint64_t coarse_voxels = 1;
            for (auto value : size) coarse_voxels *= value >> depth;
            if (coarse_voxels >= 16384) {
                pressure_levels = depth + 1;
                break;
            }
        }

        upscale    = std::get<int>(read("upscale"));
        timestep   = 1.0 / std::get<double>(read("simulation_fps"));
        voxel_size = std::get<double>(read("voxel_size"));
        minimum    = values.evaluate_transform(graph, index).position;
        constexpr std::string_view axes[]{"zero_position_x", "zero_position_y", "zero_position_z"};
        for (int c = 0; c < 3; ++c) minimum[c] -= static_cast<double>(std::get<int>(read(axes[c]))) * .5 * static_cast<double>(size[c]) * voxel_size;
    }
    std::vector<Parameter> Definition::rendering_parameters(Kind kind) {
        std::vector<Parameter> result;
        switch (kind) {
        case Kind::shading:
            {
                const auto& defaults = default_shading_settings;
                result.push_back({"adv_parameters.shadowing_intensity", defaults.advanced_shadowing_intensity, {}, false, {0, 500}, 1});
                result.push_back({"adv_parameters.shapes_shadowing_intensity", defaults.advanced_shapes_shadowing_intensity, {}, false, {0, 500}, 1});
                result.push_back({"adv_parameters.shadowing_scattering", defaults.advanced_shadowing_scattering, {}, false, {0, 2.5}, 1});
                result.push_back({"adv_parameters.max_shadow_density", defaults.advanced_max_shadow_density, {}, false, {0, 1}, 1});
                result.push_back({"adv_parameters.extinction_color", defaults.advanced_extinction_color, {}, false, {0, 1}, 1});
                result.push_back({"adv_parameters.mopf_attenuation", defaults.advanced_mopf_attenuation, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.mopf_contribution", defaults.advanced_mopf_contribution, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.mopf_phase_attenuation", defaults.advanced_mopf_phase_attenuation, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.mopf_octaves", defaults.advanced_mopf_octaves, {}, false, {1, 50}, 1});
                result.push_back({"adv_parameters.mopf_phase_excentricity", defaults.advanced_mopf_phase_excentricity, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.scattering_intensity", defaults.advanced_scattering_intensity, {}, false, {0, 400}, 1});
                result.push_back({"adv_parameters.scattering_intensity_shapes", defaults.advanced_scattering_intensity_shapes, {}, false, {0, 400}, 1});
                result.push_back({"adv_parameters.scattering_intensity_ground", defaults.advanced_scattering_intensity_ground, {}, false, {0, 400}, 1});
                result.push_back({"adv_parameters.scattering_attenuation", defaults.advanced_scattering_attenuation, {}, false, {0, 1}, 1});
                result.push_back({"adv_parameters.scattering_tinting", defaults.advanced_scattering_tinting, {}, false, {0, 1}, 1});
                result.push_back({"adv_parameters.powder_intensity", defaults.advanced_powder_intensity, {}, false, {0, 500}, 1});
                result.push_back({"adv_parameters.ao_active", defaults.advanced_ao_active, {}, false, {0, 0}, 1});
                result.push_back({"adv_parameters.ao_intensity", defaults.advanced_ao_intensity, {}, false, {0, 150}, 1});
                result.push_back({"adv_parameters.ao_intensity_dl", defaults.advanced_ao_intensity_dl, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.ao_intensity_em", defaults.advanced_ao_intensity_em, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.ao_max_attenuation_em", defaults.advanced_ao_max_attenuation_em, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.ao_max_attenuation_dl", defaults.advanced_ao_max_attenuation_dl, {}, false, {0, 100}, 1});
                result.push_back({"adv_parameters.ao_radius", defaults.advanced_ao_radius, {}, false, {0.5, 3}, 1});
                result.push_back({"adv_parameters.ao_extinction", defaults.advanced_ao_extinction, {}, false, {0, 1}, 1});
                result.push_back({"adv_mode", defaults.adv_mode, {}, false, {0, 0}, 1});
                result.push_back({"direct_scattering_contribution", defaults.direct_scattering_contribution, {}, false, {0, 200}, 1});
                result.push_back({"flames_scattering_contribution_intensity", defaults.flames_scattering_contribution_intensity, {}, false, {0, 1000}, 1});
                result.push_back({"scattering_radius", defaults.scattering_radius, {}, false, {1, 20}, 1});
                result.push_back({"particles_scattering_contribution", defaults.particles_scattering_contribution, {}, false, {0, 1000}, 1});
                result.push_back({"scattering_occlusion", defaults.scattering_occlusion, {}, false, {0, 10}, 1});
                result.push_back({"master_extinction_color", defaults.master_extinction_color, {}, false, {0, 1}, 1});
                result.push_back({"master_shadowing_intensity", defaults.master_shadowing_intensity, {}, false, {0, 500}, 1});
                result.push_back({"master_shadowing_sharpness", defaults.master_shadowing_sharpness, {}, false, {0, 100}, 1});
                result.push_back({"master_smoke_thickness", defaults.master_smoke_thickness, {}, false, {0, 100}, 4});
                result.push_back({"master_lighting_anisotropy", defaults.master_lighting_anisotropy, {}, false, {0, 100}, 1});
                result.push_back({"master_ao", defaults.master_ao, {}, false, {0, 100}, 1});
                result.push_back({"raymarch_sharpening", defaults.raymarch_sharpening, {}, false, {0, 0}, 1});
                result.push_back({"raymarch_sharpening_intensityS", defaults.raymarch_sharpening_intensity_s, {}, false, {0, 500}, 1});
                result.push_back({"raymarch_sharpening_intensityF", defaults.raymarch_sharpening_intensity_f, {}, false, {0, 500}, 1});
                result.push_back({"raymarch_sharpening_intensityT", defaults.raymarch_sharpening_intensity_t, {}, false, {0, 500}, 1});
                result.push_back({"masking_active", defaults.masking_active, {}, false, {0, 0}, 1});
                result.push_back({"masking_reference", defaults.masking_reference, {}, false, {0, 1}, 1});
                result.push_back({"masking_width", defaults.masking_width, {}, false, {0, 1}, 1});
                result.push_back({"masking_low_freq", defaults.masking_low_freq, {}, false, {0, 100}, 1});
                result.push_back({"masking_med_freq", defaults.masking_med_freq, {}, false, {0, 100}, 1});
                result.push_back({"masking_hi_freq", defaults.masking_hi_freq, {}, false, {0, 100}, 1});
                result.push_back({"masking_ramp", defaults.masking_ramp, {}, false, {0.01, 1}, 1});
                result.push_back({"masking_intensity", defaults.masking_intensity, {}, false, {0, 100}, 1});
                result.push_back({"flames_coloring_source", defaults.flames_coloring_source, {}, false, {0, 0}, 1});
                result.push_back({"flames_remap_range", defaults.flames_remap_range, {}, false, {0, 10000}, 1});
                result.push_back({"flames_remap_ramp", defaults.flames_remap_ramp, {}, false, {0.01, 15}, 1});
                result.push_back({"flames_remap_clamp", defaults.flames_remap_clamp, {}, false, {0, 0}, 1});
                result.push_back({"flames_masking_by_flames", defaults.flames_masking_by_flames, {}, false, {0, 5000}, 1});
                result.push_back({"flames_masking_by_density", defaults.flames_masking_by_density, {}, false, {0, 5000}, 1});
                result.push_back({"flames_Ramp_color", defaults.flames_ramp_color, {}, false, {0, 1}, 1});
                result.push_back({"flames_R_ramp", defaults.flames_r_ramp, {}, false, {0.01, 15}, 4});
                result.push_back({"flames_G_ramp", defaults.flames_g_ramp, {}, false, {0.01, 15}, 4});
                result.push_back({"flames_B_ramp", defaults.flames_b_ramp, {}, false, {0.01, 15}, 4});
                result.push_back({"flames_translucency_active", defaults.flames_translucency_active, {}, false, {0, 0}, 1});
                result.push_back({"flames_translucency_level", defaults.flames_translucency_level, {}, false, {0, 10000}, 1});
                result.push_back({"flames_translucency_width", defaults.flames_translucency_width, {}, false, {0, 2000}, 1});
                result.push_back({"blackbody_scale", defaults.blackbody_scale, {}, false, {20, 500}, 1});
                result.push_back({"flames_scattering_contribution", defaults.flames_scattering_contribution, {}, false, {0, 0}, 1});
                result.push_back({"flames_alpha", defaults.flames_alpha, {}, false, {0, 100}, 1});
                result.push_back({"color_single_smoke", defaults.color_single_smoke, {}, false, {0, 1}, 1});
                result.push_back({"color_dense_smoke", defaults.color_dense_smoke, {}, false, {0, 1}, 1});
                result.push_back({"color_thin_smoke", defaults.color_thin_smoke, {}, false, {0, 1}, 1});
                result.push_back({"smoke_R_ramp", defaults.smoke_r_ramp, {}, false, {0.01, 15}, 4});
                result.push_back({"smoke_G_ramp", defaults.smoke_g_ramp, {}, false, {0.01, 15}, 4});
                result.push_back({"smoke_B_ramp", defaults.smoke_b_ramp, {}, false, {0.01, 15}, 4});
                result.push_back({"smoke_coloring_source", defaults.smoke_coloring_source, {}, false, {0, 0}, 1});
                result.push_back({"smoke_remap_range", defaults.smoke_remap_range, {}, false, {0, 2}, 1});
                result.push_back({"smoke_remap_range_temp", defaults.smoke_remap_range_temp, {}, false, {0, 10000}, 1});
                result.push_back({"smoke_remap_ramp", defaults.smoke_remap_ramp, {}, false, {0.01, 15}, 1});
                result.push_back({"smoke_remap_by_temp", defaults.smoke_remap_by_temp, {}, false, {0, 0}, 1});
                result.push_back({"color_fuel", defaults.color_fuel, {}, false, {0, 1}, 1});
                break;
            }
        case Kind::skybox:
            {
                const auto& defaults = default_skybox_node_settings;
                result.push_back({"background_style", defaults.background_style, {}, false, {0, 0}, 1});
                result.push_back({"background_color", defaults.background_color, {}, false, {0, 1}, 1});
                result.push_back({"background_secondary_color", defaults.background_secondary_color, {}, false, {0, 1}, 1});
                result.push_back({"background_intensity", defaults.background_intensity, {}, false, {0, 500}, 1});
                result.push_back({"background_atm_MIE", defaults.background_atm_mie, {}, false, {0.01, 100}, 1});
                result.push_back({"background_atm_RAYLEIGH", defaults.background_atm_rayleigh, {}, false, {0.01, 100}, 1});
                result.push_back({"background_atm_color", defaults.background_atm_color, {}, false, {0, 1}, 1});
                result.push_back({"background_shade_min", defaults.background_shade_min, {}, false, {0, 100}, 1});
                result.push_back({"background_shade_max", defaults.background_shade_max, {}, false, {0, 100}, 1});
                break;
            }
        case Kind::ground:
            {
                const auto& defaults = default_ground_node_settings;
                result.push_back({"ground_style", defaults.ground_style, {}, false, {0, 0}, 1});
                result.push_back({"ground_distance", defaults.ground_distance, {}, false, {-50, 50}, 1});
                result.push_back({"ground_lit_radius", defaults.ground_lit_radius, {}, false, {0, 50000}, 4});
                result.push_back({"ground_shadow", defaults.ground_shadow, {}, false, {0, 250}, 1});
                result.push_back({"ground_scale", defaults.ground_scale, {}, false, {0.05, 2}, 1});
                result.push_back({"ground_primary", defaults.ground_primary, {}, false, {0, 1}, 1});
                result.push_back({"ground_secondary", defaults.ground_secondary, {}, false, {0, 1}, 1});
                break;
            }
        case Kind::scene:
            {
                const auto& defaults = default_scene_settings;
                result.push_back({"real_gamma", defaults.real_gamma, {}, false, {0.5, 4}, 1});
                result.push_back({"exposure", defaults.exposure, {}, false, {0.1, 5}, 1});
                result.push_back({"color_vibrance", defaults.color_vibrance, {}, false, {-1, 1}, 1});
                result.push_back({"hdr_tonemapping_mode", defaults.hdr_tonemapping_mode, {}, false, {0, 0}, 1});
                result.push_back({"contrast", defaults.contrast, {}, false, {-1, 1}, 1});
                result.push_back({"brightness", defaults.brightness, {}, false, {-1, 1}, 1});
                result.push_back({"saturation", defaults.saturation, {}, false, {-1, 1}, 1});
                result.push_back({"bloom_intensity", defaults.bloom_intensity, {}, false, {0, 5}, 1});
                result.push_back({"bloom_radius", defaults.bloom_radius, {}, false, {0.01, 1}, 1});
                result.push_back({"translucency_limit", defaults.translucency_limit, {}, false, {0, 1}, 1});
                result.push_back({"translucency_sharpen", defaults.translucency_sharpen, {}, false, {0, 100}, 1});
                result.push_back({"vignette_width", defaults.vignette_width, {}, false, {1, 400}, 1});
                result.push_back({"vignette_offset", defaults.vignette_offset, {}, false, {0, 1500}, 1});
                result.push_back({"vignette_roundness", defaults.vignette_roundness, {}, false, {0, 100}, 1});
                result.push_back({"vignette_intensity", defaults.vignette_intensity, {}, false, {0, 100}, 1});
                break;
            }
        case Kind::light: append_default_parameters(result, default_light_parameters); break;
        case Kind::light_ambient: append_default_parameters(result, default_light_ambient_parameters); break;
        case Kind::light_point: append_default_parameters(result, default_light_point_parameters); break;
        case Kind::light_spot: append_default_parameters(result, default_light_spot_parameters); break;
        case Kind::emitter: append_default_parameters(result, default_emitter_render_parameters); break;
        case Kind::collider: append_default_parameters(result, default_collider_render_parameters); break;
        case Kind::render: append_default_parameters(result, default_render_node_parameters); break;
        default: break;
        }
        for (auto& value : result) {
            if (kind == Kind::shading && value.key == "flames_coloring_source") value.choices = 3;
            if (kind == Kind::shading && value.key == "smoke_coloring_source") value.choices = 3;
            if (kind == Kind::skybox && value.key == "background_style") value.choices = 4;
            if (kind == Kind::ground && value.key == "ground_style") value.choices = 5;
            if (kind == Kind::scene && value.key == "hdr_tonemapping_mode") value.choices = 10;
            if (kind == Kind::light && value.key == "light_dir_definition") value.choices = 2;
            if (kind == Kind::light_spot && value.key == "light_dir_definition") value.choices = 2;
        }
        return result;
    }
    ParameterLayout Definition::rendering_layout(const Node& item, std::string_view key) {
        if (item.kind == Kind::shading && key == "flames_coloring_source") return {"Flames coloring", "Settings", "Blackbody|Color Ramp|Exposed Color Gradient", {}, 1, Widget::choice};
        if (item.kind == Kind::shading && key == "smoke_coloring_source") return {"Smoke coloring", "Settings", "Single Color|Color Ramp|Exposed Color Gradient", {}, 1, Widget::choice};
        if (item.kind == Kind::skybox && key == "background_style") return {"Sky", "Settings", "None|Uniform Color|Atmosphere|Shade", {}, 1, Widget::choice};
        if (item.kind == Kind::ground && key == "ground_style") return {"Ground material", "Settings", "None|Grid|Checkerboard|Noise|Uniform Color", {}, 1, Widget::choice};
        if (item.kind == Kind::scene && key == "hdr_tonemapping_mode") return {"HDR Tonemapping", "Settings", "Linear|ACES|Hable|Reinhard|Reinhard2|Reinhard Jodie|Hejl|Uchimura|Lottes|ACES fitted", {}, 1, Widget::choice};
        if (item.kind == Kind::light && key == "light_dir_definition") return {"Direction definition", "Settings", "Angles|Positions", {}, 1, Widget::choice};
        if (item.kind == Kind::light_spot && key == "light_dir_definition") return {"Direction definition", "Settings", "Angles|Positions", {}, 1, Widget::choice};
        if (item.kind == Kind::shading) {
            if (key == "adv_parameters.shadowing_intensity") return {"Volumetric shadow intensity", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.shapes_shadowing_intensity") return {"Shapes shadow intensity", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.shadowing_scattering") return {"Shadow scattering", "Multiple scattering", {}, "m", 1, Widget::number};
            if (key == "adv_parameters.max_shadow_density") return {"Shadow density clamping", "Multiple scattering", {}, "", 1, Widget::number};
            if (key == "adv_parameters.extinction_color") return {"Extinction color", "Multiple scattering", {}, "", 1, Widget::color};
            if (key == "adv_parameters.mopf_attenuation") return {"Light attenuation", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.mopf_contribution") return {"Light contribution", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.mopf_phase_attenuation") return {"Phase attenuation", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.mopf_octaves") return {"Octave count", "Multiple scattering", {}, "", 1, Widget::number};
            if (key == "adv_parameters.mopf_phase_excentricity") return {"Lighting anisotropy", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.scattering_intensity") return {"Smoke scattering intensity", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.scattering_intensity_shapes") return {"Shapes scattering intensity", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.scattering_intensity_ground") return {"Ground scattering intensity", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.scattering_attenuation") return {"Scattering occlusion attenuation", "Multiple scattering", {}, "", 1, Widget::number};
            if (key == "adv_parameters.scattering_tinting") return {"Scattering tinting", "Multiple scattering", {}, "", 1, Widget::color};
            if (key == "adv_parameters.powder_intensity") return {"Cloud powder effect", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.ao_active") return {"AO active", "Multiple scattering", {}, "", 1, Widget::toggle};
            if (key == "adv_parameters.ao_intensity") return {"AO overall intensity", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.ao_intensity_dl") return {"Direct light occlusion scale", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.ao_intensity_em") return {"Emissive occlusion scale", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.ao_max_attenuation_em") return {"Emissive max occlusion", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.ao_max_attenuation_dl") return {"Direct light max occlusion", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "adv_parameters.ao_radius") return {"AO radius", "Multiple scattering", {}, "", 1, Widget::number};
            if (key == "adv_parameters.ao_extinction") return {"AO extinction tinting", "Multiple scattering", {}, "", 1, Widget::color};
            if (key == "adv_mode") return {"Advanced parameters", "Lighting", {}, "", 1, Widget::toggle};
            if (key == "direct_scattering_contribution") return {"Direct light contribution", "Lighting", {}, "%", 1, Widget::number};
            if (key == "flames_scattering_contribution_intensity") return {"Flames contribution", "Flames", {}, "%", 1, Widget::number};
            if (key == "scattering_radius") return {"Scattering radius", "Lighting", {}, "m", 1, Widget::number};
            if (key == "particles_scattering_contribution") return {"Particles contribution", "Multiple scattering", {}, "%", 1, Widget::number};
            if (key == "scattering_occlusion") return {"Scattering occlusion", "Lighting", {}, "", 1, Widget::number};
            if (key == "master_extinction_color") return {"Extinction color", "Lighting", {}, "", 1, Widget::color};
            if (key == "master_shadowing_intensity") return {"Smoke shadow density", "Lighting", {}, "%", 1, Widget::number};
            if (key == "master_shadowing_sharpness") return {"Shadowing sharpness", "Lighting", {}, "%", 1, Widget::number};
            if (key == "master_smoke_thickness") return {"Smoke shadow intensity", "Smoke", {}, "%", 1, Widget::number};
            if (key == "master_lighting_anisotropy") return {"Lighting anisotropy", "Lighting", {}, "%", 1, Widget::number};
            if (key == "master_ao") return {"Ambient occlusion", "Lighting", {}, "%", 1, Widget::number};
            if (key == "raymarch_sharpening") return {"Raymarch sharpening", "Lighting", {}, "", 1, Widget::toggle};
            if (key == "raymarch_sharpening_intensityS") return {"Smoke sharpening", "Lighting", {}, "%", 1, Widget::number};
            if (key == "raymarch_sharpening_intensityF") return {"Flames sharpening", "Lighting", {}, "%", 1, Widget::number};
            if (key == "raymarch_sharpening_intensityT") return {"Temperature sharpening", "Lighting", {}, "%", 1, Widget::number};
            if (key == "masking_active") return {"Masking Active", "Lighting", {}, "", 1, Widget::toggle};
            if (key == "masking_reference") return {"Density reference", "Lighting", {}, "", 1, Widget::number};
            if (key == "masking_width") return {"Width", "Lighting", {}, "", 1, Widget::number};
            if (key == "masking_low_freq") return {"Low frequencies", "Lighting", {}, "%", 1, Widget::number};
            if (key == "masking_med_freq") return {"Medium frequencies", "Lighting", {}, "%", 1, Widget::number};
            if (key == "masking_hi_freq") return {"High frequencies", "Lighting", {}, "%", 1, Widget::number};
            if (key == "masking_ramp") return {"Masking ramp", "Lighting", {}, "", 1, Widget::number};
            if (key == "masking_intensity") return {"Masking intensity", "Lighting", {}, "%", 1, Widget::number};
            if (key == "flames_coloring_source") return {"Flames coloring", "Flames", {}, "", 1, Widget::number};
            if (key == "flames_remap_range") return {"Coloring remap range", "Flames", {}, "", 1, Widget::number};
            if (key == "flames_remap_ramp") return {"Coloring remap ramp", "Flames", {}, "", 1, Widget::number};
            if (key == "flames_remap_clamp") return {"Clamp the remapping", "Flames", {}, "", 1, Widget::toggle};
            if (key == "flames_masking_by_flames") return {"Shaping by flames", "Flames", {}, "%", 1, Widget::number};
            if (key == "flames_masking_by_density") return {"Shaping by density", "Flames", {}, "%", 1, Widget::number};
            if (key == "flames_Ramp_color") return {"Fire color", "Flames", {}, "", 1, Widget::color};
            if (key == "flames_R_ramp") return {"Red ramp", "Flames", {}, "", 1, Widget::number};
            if (key == "flames_G_ramp") return {"Green ramp", "Flames", {}, "", 1, Widget::number};
            if (key == "flames_B_ramp") return {"Blue ramp", "Flames", {}, "", 1, Widget::number};
            if (key == "flames_translucency_active") return {"Flames translucency", "Flames", {}, "", 1, Widget::toggle};
            if (key == "flames_translucency_level") return {"Translucency level", "Flames", {}, "%", 1, Widget::number};
            if (key == "flames_translucency_width") return {"Translucency width", "Flames", {}, "%", 1, Widget::number};
            if (key == "blackbody_scale") return {"Blackbody ramp scale", "Flames", {}, "%", 1, Widget::number};
            if (key == "flames_scattering_contribution") return {"Scattering contribution", "Flames", {}, "", 1, Widget::toggle};
            if (key == "flames_alpha") return {"Flames opacity", "Flames", {}, "%", 1, Widget::number};
            if (key == "color_single_smoke") return {"Smoke color", "Smoke", {}, "", 1, Widget::color};
            if (key == "color_dense_smoke") return {"Max color", "Smoke", {}, "", 1, Widget::color};
            if (key == "color_thin_smoke") return {"Min color", "Smoke", {}, "", 1, Widget::color};
            if (key == "smoke_R_ramp") return {"Red ramp", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_G_ramp") return {"Green ramp", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_B_ramp") return {"Blue ramp", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_coloring_source") return {"Smoke coloring", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_remap_range") return {"Coloring remap range", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_remap_range_temp") return {"Coloring remap range", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_remap_ramp") return {"Coloring remap ramp", "Smoke", {}, "", 1, Widget::number};
            if (key == "smoke_remap_by_temp") return {"Remap by temperature", "Smoke", {}, "", 1, Widget::toggle};
            if (key == "color_fuel") return {"Fuel color", "Lighting", {}, "%", 1, Widget::color};
        }
        if (item.kind == Kind::skybox) {
            if (key == "background_style") return {"Sky", "Sky", {}, "", 1, Widget::number};
            if (key == "background_color") return {"Background color", "Sky", {}, "", 1, Widget::color};
            if (key == "background_secondary_color") return {"Background secondary color", "Sky", {}, "", 1, Widget::color};
            if (key == "background_intensity") return {"Sky intensity", "Sky", {}, "", 1, Widget::number};
            if (key == "background_atm_MIE") return {"Atmosphere mie", "Sky", {}, "%", 1, Widget::number};
            if (key == "background_atm_RAYLEIGH") return {"Atmosphere rayleigh", "Sky", {}, "%", 1, Widget::number};
            if (key == "background_atm_color") return {"Atmosphere color", "Sky", {}, "", 1, Widget::color};
            if (key == "background_shade_min") return {"Shade start pos", "Sky", {}, "%", 1, Widget::number};
            if (key == "background_shade_max") return {"Shade end pos", "Sky", {}, "%", 1, Widget::number};
        }
        if (item.kind == Kind::ground) {
            if (key == "ground_style") return {"Ground material", "Ground", {}, "", 1, Widget::number};
            if (key == "ground_distance") return {"Ground distance", "Ground", {}, "m", 1, Widget::number};
            if (key == "ground_lit_radius") return {"Ground lit radius", "Ground", {}, "m", 1, Widget::number};
            if (key == "ground_shadow") return {"Ground shadow", "Ground", {}, "%", 1, Widget::number};
            if (key == "ground_scale") return {"Ground material scale", "Ground", {}, "tile/m", 1, Widget::number};
            if (key == "ground_primary") return {"Ground primary color", "Ground", {}, "", 1, Widget::color};
            if (key == "ground_secondary") return {"Ground secondary color", "Ground", {}, "", 1, Widget::color};
        }
        if (item.kind == Kind::scene) {
            if (key == "real_gamma") return {"Gamma", "Scene", {}, "", 1, Widget::number};
            if (key == "exposure") return {"Exposure", "Scene", {}, "", 1, Widget::number};
            if (key == "color_vibrance") return {"Color vibrance", "Scene", {}, "", 1, Widget::number};
            if (key == "hdr_tonemapping_mode") return {"HDR Tonemapping", "Scene", {}, "", 1, Widget::number};
            if (key == "contrast") return {"Contrast", "Scene", {}, "", 1, Widget::number};
            if (key == "brightness") return {"Brightness", "Scene", {}, "", 1, Widget::number};
            if (key == "saturation") return {"Saturation", "Scene", {}, "", 1, Widget::number};
            if (key == "bloom_intensity") return {"Bloom Intensity", "Scene", {}, "", 1, Widget::number};
            if (key == "bloom_radius") return {"Bloom Radius", "Scene", {}, "", 1, Widget::number};
            if (key == "translucency_limit") return {"Translucency limit", "Flames", {}, "", 1, Widget::number};
            if (key == "translucency_sharpen") return {"Translucency sharpening", "Flames", {}, "", 1, Widget::number};
            if (key == "vignette_width") return {"Width", "Scene", {}, "pixels", 1, Widget::number};
            if (key == "vignette_offset") return {"Offset", "Scene", {}, "pixels", 1, Widget::number};
            if (key == "vignette_roundness") return {"Roundness", "Scene", {}, "%", 1, Widget::number};
            if (key == "vignette_intensity") return {"Intensity", "Scene", {}, "%", 1, Widget::number};
        }
        if (item.kind == Kind::render && key == "half_resolution_lighting") return {"Half-resolution lighting", "Render", {}, {}, 1, Widget::toggle};
        if (item.kind == Kind::emitter || item.kind == Kind::collider) {
            if (key == "emitter_emit_light" || key == "collider_emit_light") return {"Emit light", "Surface", {}, {}, 1, Widget::toggle};
            if (key == "emitter_emissive_intensity" || key == "collider_emissive_intensity") return {"Emission intensity", "Surface", {}, {}, 1, Widget::number};
            if (key == "collider_albedo") return {"Albedo", "Surface", {}, {}, 1, Widget::color};
            if (key == "collider_emissive") return {"Emission color", "Surface", {}, {}, 1, Widget::color};
            if (key == "show_collider") return {"Show collider", "Surface", {}, {}, 1, Widget::toggle};
            if (key == "shadow_caster") return {"Cast shadows", "Surface", {}, {}, 1, Widget::toggle};
        }
        return {};
    }
    void Graph::save(const std::filesystem::path& path) const {
        nlohmann::json document{{"format", "pyro-dense-node-10"}, {"output", this->output}, {"next_id", this->next_id}, {"nodes", nlohmann::json::array()}, {"links", nlohmann::json::array()}};
        auto encode = [](const Value& value) {
            nlohmann::json data;
            std::visit(
                [&](const auto& item) {
                    using T = std::decay_t<decltype(item)>;
                    if constexpr (std::is_same_v<T, std::string>) data = item;
                    else if constexpr (std::is_same_v<T, float>) data = std::bit_cast<std::uint32_t>(item);
                    else if constexpr (std::is_same_v<T, double>) data = std::bit_cast<std::uint64_t>(item);
                    else if constexpr (std::is_arithmetic_v<T>) data = item;
                    else {
                        data = nlohmann::json::array();
                        for (auto component : item) {
                            if constexpr (std::is_same_v<typename T::value_type, float>) data.push_back(std::bit_cast<std::uint32_t>(component));
                            else data.push_back(component);
                        }
                    }
                },
                value);
            return data;
        };
        auto encode_curve = [](const Curve& curve) {
            nlohmann::json keys = nlohmann::json::array();
            for (const auto& key : curve.keys) keys.push_back({{"position", key.position}, {"value", key.value}, {"handle_mode", key.handle_mode}, {"left", {{"interpolation", key.left.interpolation}, {"offset", key.left.offset}}}, {"right", {{"interpolation", key.right.interpolation}, {"offset", key.right.offset}}}});
            return nlohmann::json{{"name", curve.name}, {"keys", std::move(keys)}, {"repeat", curve.repeat}};
        };
        for (const auto& item : this->nodes) {
            nlohmann::json record{{"id", item.id}, {"kind", static_cast<int>(item.kind)}, {"name", item.name}, {"enabled", item.enabled}, {"parameters", nlohmann::json::array()}};
            for (const auto& p : item.parameters) {
                nlohmann::json value{{"key", p.key}, {"value", encode(p.value)}, {"automation", nlohmann::json::array()}, {"exposed", p.exposed}};
                value["bounds"]            = p.bounds;
                value["exponent"]          = p.exponent;
                value["modulation_bounds"] = p.modulation_bounds;
                for (const auto& curve : p.automation) value["automation"].push_back(encode_curve(curve));
                record["parameters"].push_back(std::move(value));
            }
            record["curves"]   = nlohmann::json::array();
            record["gradient"] = nlohmann::json::array();
            for (const auto& stop : item.gradient) record["gradient"].push_back({{"color", stop.color}, {"position", stop.position}});
            for (const auto& curve : item.curves) record["curves"].push_back(encode_curve(curve));
            document["nodes"].push_back(std::move(record));
        }
        for (const auto& link : this->links) document["links"].push_back({{"source", link.source}, {"target", link.target}, {"port", static_cast<int>(link.port)}, {"parameter", link.parameter}, {"output", link.output}});
        std::ofstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(path, std::ios::binary);
        file << document.dump(2) << '\n';
    }
    Graph Graph::load(const std::filesystem::path& path) {
        std::ifstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(path, std::ios::binary);
        auto document = nlohmann::json::parse(file);
        if (document.at("format") != "pyro-dense-node-10") throw std::runtime_error("Unsupported project format");
        Graph result;
        result.output  = document.at("output").get<std::uint64_t>();
        result.next_id = document.at("next_id").get<std::uint64_t>();
        auto decode    = [](const nlohmann::json& value, const Value& original) -> Value {
            return std::visit(
                [&](const auto& item) -> Value {
                    using T = std::decay_t<decltype(item)>;
                    if constexpr (std::is_same_v<T, std::string>) return value.get<std::string>();
                    else if constexpr (std::is_same_v<T, float>) return std::bit_cast<float>(value.get<std::uint32_t>());
                    else if constexpr (std::is_same_v<T, double>) return std::bit_cast<double>(value.get<std::uint64_t>());
                    else if constexpr (std::is_arithmetic_v<T>) return value.get<T>();
                    else {
                        T result;
                        for (std::size_t i = 0; i < result.size(); ++i) {
                            if constexpr (std::is_same_v<typename T::value_type, float>) result[i] = std::bit_cast<float>(value.at(i).get<std::uint32_t>());
                            else result[i] = value.at(i).get<typename T::value_type>();
                        }
                        return result;
                    }
                },
                original);
        };
        auto decode_curve = [](const nlohmann::json& curve) {
            Curve entry{curve.at("name").get<std::string>(), {}, curve.at("repeat").get<int>()};
            for (const auto& key : curve.at("keys")) entry.keys.push_back({{key.at("left").at("interpolation").get<int>(), key.at("left").at("offset").get<std::array<double, 2>>()}, {key.at("right").at("interpolation").get<int>(), key.at("right").at("offset").get<std::array<double, 2>>()}, key.at("handle_mode").get<int>(), key.at("value").get<double>(), key.at("position").get<double>()});
            return entry;
        };
        for (const auto& record : document.at("nodes")) {
            Kind kind = static_cast<Kind>(record.at("kind").get<int>());
            Node item{record.at("id").get<std::uint64_t>(), kind, record.at("name").get<std::string>(), record.at("enabled").get<bool>(), Definition::default_parameters(kind)};
            for (const auto& curve : record.at("curves")) item.curves.push_back(decode_curve(curve));
            for (const auto& stop : record.at("gradient")) item.gradient.push_back({stop.at("color").get<std::array<double, 4>>(), stop.at("position").get<double>()});
            for (const auto& value : record.at("parameters")) {
                auto& p   = item.parameter(value.at("key").get<std::string>());
                p.value   = decode(value.at("value"), p.value);
                p.exposed = value.at("exposed").get<bool>();
                if (value.contains("bounds")) p.bounds = value.at("bounds").get<std::array<double, 2>>();
                if (value.contains("exponent")) p.exponent = value.at("exponent").get<double>();
                if (value.contains("modulation_bounds")) p.modulation_bounds = value.at("modulation_bounds").get<std::array<std::array<double, 2>, 3>>();
                for (const auto& curve : value.at("automation")) p.automation.push_back(decode_curve(curve));
            }
            result.nodes.push_back(std::move(item));
        }
        for (const auto& record : document.at("links")) result.links.push_back({record.at("source").get<std::uint64_t>(), record.at("target").get<std::uint64_t>(), static_cast<Port>(record.at("port").get<int>()), record.at("parameter").get<std::string>(), record.at("output").get<std::size_t>()});
        return result;
    }
}
