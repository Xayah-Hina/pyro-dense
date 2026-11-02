#include "graph.cuh"
#include "schema.cuh"
#include "transform.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <functional>
#include <limits>
#include <numbers>
#include <stdexcept>
#include <type_traits>
namespace node {
    void MidiInput::apply(unsigned char status, unsigned char first, unsigned char second) {
        int channel = status & 15;
        switch (status & 0xf0) {
        case 0x80: notes[channel][first] = 0; break;
        case 0x90: notes[channel][first] = second; break;
        case 0xb0: controllers[channel][first] = second; break;
        }
    }
    std::span<const Definition> definitions() {
        static const std::vector<Definition> items = [] {
            std::vector<Definition> items{{Kind::shape, "Shape: Primitive", "Shape", {{"Shape", Payload::shape}}, {}}, {Kind::modifier, "Shape: Modifier", "Shape", {{"Shape", Payload::shape}}, {{Port::shapes, "Shape", Payload::shape, false, true}}}, {Kind::blend, "Shape: Blend", "Shape", {{"Shape", Payload::shape}}, {{Port::first, "First", Payload::shape, false, true}, {Port::second, "Second", Payload::shape, false, true}}}, {Kind::emitter, "Emitter: Volume", "Emitter", {{"Emitter", Payload::emitter}}, {{Port::shapes, "Shapes", Payload::shape, true, true}, {Port::forces, "Forces", Payload::force, true}}}, {Kind::collider, "Collider", "Simulation", {{"Collider", Payload::collider}}, {{Port::shapes, "Shapes", Payload::shape, true, true}}}, {Kind::force_point, "Force: Point", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}},
                {Kind::simulation, "Simulation", "Simulation", {{"Volume", Payload::simulation}}, {{Port::forces, "Forces", Payload::force, true}, {Port::emitters, "Emitters", Payload::emitter, true}, {Port::colliders, "Colliders", Payload::collider, true}}}, {Kind::output, "Volume Processing", "Volume", {{"Volume", Payload::simulation}}, {{Port::simulation, "Volume", Payload::simulation, false, true}, {Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::constant, "Mod: Constant", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::oscillator, "Mod: Oscillator", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::math, "Mod: Math", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::time_shift, "Mod: Time Shift", "Modulators", {{"Signal", Payload::signal}}, {{Port::first, "Input", Payload::signal, true}}}, {Kind::camera, "Camera", "Rendering", {{"Camera", Payload::camera}}, {}}, {Kind::light, "Light: Directional", "Rendering", {{"Light", Payload::light}}, {}},
                {Kind::shading, "Shading", "Rendering", {{"Shading", Payload::shading}}, {{Port::lights, "Lights", Payload::light, true}}}, {Kind::scene, "Scene", "Rendering", {{"Scene", Payload::scene}}, {{Port::shading, "Shading", Payload::shading}, {Port::simulation, "Volume", Payload::simulation, false, true}}}, {Kind::render, "Render", "Rendering", {}, {{Port::camera, "Camera", Payload::camera}, {Port::scene, "Scene", Payload::scene, false, true}}}, {Kind::force_line, "Force: Line", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::force_noise, "Force: Noise", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::force_vector_field, "Force: Vector Field", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}}, {Kind::force_toroidal, "Force: Toroidal", "Force", {{"Force", Payload::force}}, {{Port::shapes, "Mask Shapes", Payload::shape, true}}},
                {Kind::shape_noise, "Shape: Noise", "Shape", {{"Shape", Payload::shape}}, {}}, {Kind::shape_transform, "Shape: Transform", "Shape", {{"Shape", Payload::shape}}, {{Port::shapes, "Shapes", Payload::shape, true, true}}}, {Kind::shape_burst, "Shape: Burst", "Shape", {{"Shape", Payload::shape}}, {}}, {Kind::force_vorticles, "Force: Vorticles", "Force", {{"Force", Payload::force}}, {}}, {Kind::cycle, "Mod: Cycle", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::combine, "Mod: Combine", "Modulators", {{"Signal", Payload::signal}}, {{Port::first, "A", Payload::signal, true}, {Port::second, "B", Payload::signal, true}}}, {Kind::adsr, "Mod: ADSR", "Modulators", {{"Signal", Payload::signal}}, {}}, {Kind::import_geometry, "Import", "Input", {{"Geometry", Payload::shape}, {"Mask 1", Payload::shape}, {"Mask 2", Payload::shape}, {"Mask 3", Payload::shape}, {"Mask 4", Payload::shape}, {"Transform", Payload::control}}, {}}};
            items.push_back({Kind::emitter_particles, "Emitter: Particles", "Emitter", {{"Particle Emitter", Payload::emitter}}, {{Port::first, "Shape", Payload::shape, true}, {Port::shapes, "Mask Shapes", Payload::shape, true}, {Port::control, "Control", Payload::control}}});
            items.push_back({Kind::color_constant, "Color: Constant", "Color", {{"Color", Payload::color}}, {}});
            items.push_back({Kind::color_gradient, "Color: Gradient", "Color", {{"Color", Payload::gradient}}, {}});
            items.push_back({Kind::color_selector, "Color Selector", "Color", {{"Color", Payload::color}}, {{Port::first, "Color gradient", Payload::gradient}}});
            items.push_back({Kind::midi, "Mod: MIDI", "Modulators", {{"Signal", Payload::signal}}, {}});
            items.push_back({Kind::shape_particles, "Shape: Particles", "Shape", {{"Shape", Payload::shape}, {"Impact shape", Payload::shape}}, {{Port::control, "Control", Payload::control}}});
            items[static_cast<std::size_t>(Kind::simulation)].outputs.push_back({"Particles", Payload::particles});
            for (auto& item : items)
                if (item.kind == Kind::shape || item.kind == Kind::emitter || item.kind == Kind::collider || item.kind == Kind::force_point || item.kind == Kind::force_line || item.kind == Kind::force_noise || item.kind == Kind::force_vector_field || item.kind == Kind::force_toroidal || item.kind == Kind::force_vorticles || item.kind == Kind::shape_transform || item.kind == Kind::shape_burst || item.kind == Kind::simulation) item.inputs.push_back({Port::control, "Control", Payload::control});
            return items;
        }();
        return items;
    }
    const Definition& definition(Kind kind) {
        return definitions()[static_cast<std::size_t>(kind)];
    }
    std::vector<Parameter> default_parameters(Kind kind) {
        std::vector<Parameter> result;
        auto bind = [&](std::string_view key, const auto& value) {
            Value output = native_value(value);
            if (kind == Kind::simulation && key == "voxel_size") {
                result.push_back({std::string(key), output, {}});
                return;
            }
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
        auto payload = kind == Kind::render ? Payload::render : definition(kind).outputs.front().payload;
        if (payload == Payload::shape && kind != Kind::import_geometry) bind("shape_active", true);
        if (payload == Payload::force) bind("force_active", true);
        if (payload == Payload::force && kind != Kind::force_vorticles) {
            bind("mode", 0);
            result.back().choices = 3;
        }
        switch (kind) {
        case Kind::shape_particles:
            bind("size_scale_life_interpolation", 1);
            bind("advection_scale_life_interpolation", 1);
            bind("tightness_scale_life_interpolation", 1);
            bind("drag_scale_life_interpolation", 1);
            bind("chaos_scale_life_interpolation", 1);
            bind("size_scale_by_life", false);
            bind("advection_scale_by_life", false);
            bind("tightness_scale_by_life", false);
            bind("drag_scale_by_life", false);
            bind("chaos_scale_by_life", false);
            bind("position", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("rotation", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("parent_control", false);
            bind("position_offset", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("rotation_offset", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("position_inherit", std::array<bool, 3>{true, true, true});
            bind("rotation_inherit", std::array<bool, 3>{true, true, true});
            bind("scale_inherit", std::array<bool, 3>{true, true, true});
            bind("spawn_type", 0);
            bind("spawn_rate", 5.0);
            bind("time_between_bursts", 1.0);
            bind("burst_size", 10.0);
            bind("emission", true);
            bind("seed", 100.0);
            bind("min_speed", std::array<double, 3>{-3.0, -3.0, 8.0});
            bind("max_speed", std::array<double, 3>{3.0, 3.0, 12.0});
            bind("speed_scale", 1.0);
            bind("capsules", true);
            bind("capsules_stretching", 150.0);
            bind("extreme_speed", false);
            bind("initial_speed_type", 0);
            bind("initial_pos_type", 0);
            bind("pos_range", std::array<double, 3>{1.5, 1.5, 1.5});
            bind("pos_radius", 0.5);
            bind("pos_surface", false);
            bind("cone_direction", std::array<double, 3>{0.0, 0.0, 1.0});
            bind("cone_spread", 45.0);
            bind("emit_min", 2.0);
            bind("emit_max", 5.0);
            bind("size_range", std::array<double, 2>{0.3, 0.6});
            bind("life_range", std::array<double, 2>{1.5, 3.0});
            bind("dragging_pc_range", std::array<double, 2>{0.0, 0.0});
            bind("chaos_range", std::array<double, 2>{0.0, 0.0});
            bind("force_pc", 100.0);
            bind("gravity", -6.0);
            bind("min_init_rotation_speed", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("max_init_rotation_speed", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("impact_decay", 0.1);
            bind("impact_velocity_scale_life_reduction", 0.0);
            bind("impact_velocity_scale_size", 0.0);
            bind("impact_life_reduction", 0.0);
            bind("impact_scale", 300.0);
            bind("advection", 0.0);
            bind("tightness", 0.0);
            bind("collisions_friction", 15.0);
            bind("collisions_transfer", 0.0);
            bind("collisions_bounce", 80.0);
            bind("collisions_shapes", 0);
            bind("collisions_z_minus", 0);
            bind("collisions_z_plus", 0);
            bind("collisions_y_minus", 0);
            bind("collisions_y_plus", 0);
            bind("collisions_x_minus", 0);
            bind("collisions_x_plus", 0);
            break;
        case Kind::midi:
            bind("node_width", 0);
            bind("control_type", 0);
            bind("attenuation", 100.0);
            bind("base", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("amount", std::array<double, 3>{25.0, 25.0, 25.0});
            bind("decay_rate", std::array<double, 3>{0.5, 0.5, 0.5});
            bind("note", std::array<double, 3>{60.0, 62.0, 64.0});
            bind("control_id", std::array<double, 3>{60.0, 62.0, 64.0});
            bind("channel", std::array<double, 3>{-1.0, -1.0, -1.0});
            bind("base_solo", 0.0);
            bind("amount_solo", 25.0);
            bind("decay_rate_solo", 0.5);
            bind("note_solo", 60.0);
            bind("control_id_solo", 60.0);
            bind("channel_solo", -1.0);
            break;
        case Kind::color_constant: bind("RGBA", std::array<double, 4>{1.0, 1.0, 1.0, 1.0}); break;
        case Kind::color_gradient: bind("color_gradient.color_space", 1); break;
        case Kind::color_selector: bind("position", 0.0); break;
        case Kind::emitter_particles:
            bind("part_gravity_intensity", 10.0);
            bind("part_velocity_damping", 10.0);
            bind("position", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("rotation", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("parent_control", false);
            bind("position_offset", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("rotation_offset", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("position_inherit", std::array<bool, 3>{true, true, true});
            bind("rotation_inherit", std::array<bool, 3>{true, true, true});
            bind("scale_inherit", std::array<bool, 3>{true, true, true});
            bind("part_emission_rate", 125000.0);
            bind("part_emitter_active", true);
            bind("seed", 0.0);
            bind("part_emission_burst_size", 1000000.0);
            bind("part_emitter_burst", false);
            bind("part_emitter_burst_reset", false);
            bind("part_type", 0);
            bind("part_blend_type", 0);
            bind("part_emission_cond", 0);
            bind("part_emission_style", 0);
            bind("part_style_entangled_count", 5000.0);
            bind("part_style_clumped_count", 5000.0);
            bind("part_style_clumped_size", 10.0);
            bind("part_emission_density", 50.0);
            bind("part_emission_cluster_size", 0.3);
            bind("part_emission_velocity_ref", 0.3);
            bind("particles_physics_limits", std::array<double, 2>{55.0, 75.0});
            bind("particles_mass_limits", std::array<double, 2>{0.8, 1.0});
            bind("particles_size_limits", std::array<double, 2>{0.015, 0.025});
            bind("part_display_scale", 100.0);
            bind("particles_lifetime_limits", std::array<double, 2>{3.0, 4.0});
            bind("particles_initial_color_type", 0);
            bind("particles_initial_temperature_type", 0);
            bind("particles_color_filter_type", 0);
            bind("particles_color_filter_flip", false);
            bind("particles_filter_life_limits", std::array<double, 2>{0.0, 1.0});
            bind("particles_filter_size_limits", std::array<double, 2>{0.001, 0.015});
            bind("particles_filter_speed_limits", std::array<double, 2>{0.0, 10.0});
            bind("particles_initial_color", std::array<double, 4>{0.75, 0.75, 0.75, 1.0});
            bind("particles_modulation_color", std::array<double, 4>{1.0, 1.0, 1.0, 1.0});
            bind("particles_color_boost", 500.0);
            bind("particles_alpha", 80.0);
            bind("particles_alpha_att", 100.0);
            bind("particles_color_att", 0.0);
            bind("particles_time_rnd", 0.0);
            bind("particles_cycle_duration", 1.0);
            bind("particles_max_speed", 1.0);
            bind("particles_noise_frequency", 1.0);
            bind("particles_noise_speed", 0.0);
            bind("particles_fading_rate", 100.0);
            bind("part_smoke_fading_rate", 0.0);
            bind("part_flames_fading_rate", 0.0);
            bind("part_temperature_fading_rate", 0.0);
            bind("part_fuel_fading_rate", 0.0);
            bind("part_bounce_randomization", 0.0);
            bind("part_tightness", 0.0);
            bind("part_velocity_fading_rate", 0.0);
            bind("particles_fading_probability", 0.0);
            bind("particles_velocity_scale", 100.0);
            bind("particles_render_type", 0);
            bind("particles_blur_type", 0);
            bind("particles_velocity_limit", 25.0);
            bind("particles_sharpness", 0.0);
            bind("particles_roundness", 0.0);
            bind("part_emission_jitter", 0.0);
            bind("part_emission_frozen", false);
            bind("part_unfreeze_with_collision", false);
            bind("part_pause_until_unfreeze", false);
            bind("part_unfreeze_with_mask", false);
            bind("part_unfreeze_min_simulation_force", 5.0);
            bind("part_unfreeze_min_particles_force", 5.0);
            bind("part_emission_surface", false);
            bind("part_cone_inherited", false);
            bind("part_cone_direction", std::array<double, 3>{0.0, 0.0, 1.0});
            bind("pos_force_offset", std::array<double, 3>{0.0, 0.0, 0.0});
            bind("part_cone_spread", 45.0);
            bind("part_cone_filled", 100.0);
            bind("part_cone_rounding", 100.0);
            bind("part_emit_limits", std::array<double, 2>{2.0, 5.0});
            bind("part_min_speed", std::array<double, 3>{-3.0, -3.0, 8.0});
            bind("part_max_speed", std::array<double, 3>{3.0, 3.0, 12.0});
            bind("part_speed_scale", 1.0);
            bind("particles_velocity_transfer", 100.0);
            bind("part_colliders_repulsion_distance", 0.0);
            bind("part_colliders_repulsion_intensity", 0.0);
            bind("part_inject_smoke", 0.0);
            bind("part_inject_temperature", std::array<double, 2>{2000.0, 6000.0});
            bind("part_uniform_temperature", 4000.0);
            bind("part_inject_fuel", 0.0);
            bind("part_inject_flames", 0.0);
            bind("part_inject_velocity", 0.0);
            bind("particles_bounciness_limits", std::array<double, 2>{50.0, 75.0});
            bind("particles_friction_limits", std::array<double, 2>{20.0, 30.0});
            bind("particles_occlusion", 100.0);
            bind("particles_force_rnd_coherent", 0.0);
            bind("part_render", true);
            bind("part_inject_light", true);
            bind("part_inject_occlusion", true);
            bind("part_extreme_speed", false);
            bind("part_initial_velocity_type", 0);
            bind("part_injection", true);
            bind("part_bound_type", 0);
            bind("part_ground_type", 3);
            break;
        case Kind::import_geometry:
            bind("curr_xform.pivot", std::array<double, 3>{});
            bind("curr_xform.master_scale", 4);
            bind("curr_xform.scale", 100.0);
            bind("curr_xform.position", std::array<double, 3>{});
            bind("curr_xform.rotation", std::array<double, 3>{});
            bind("thickness_emission", 0.0);
            bind("thickness_collision", 0.0);
            bind("frame_offset", 0.0);
            bind("duration_offset", 0.0);
            bind("loop_animation", true);
            bind("override_fps", false);
            bind("fps", 30.0);
            bind("animated", true);
            bind("animation_index", 0);
            for (int mask = 0; mask < 4; ++mask) {
                bind("mask_modes." + std::to_string(mask), 0);
                for (int channel = 0; channel < 4; ++channel) {
                    bind("mask_colors." + std::to_string(mask) + "." + std::to_string(channel), false);
                    bind("mask_refs." + std::to_string(mask) + "." + std::to_string(channel), 0.0);
                }
            }
            break;
        case Kind::shape_burst:
            {
                BurstConfig value;
                bind_parameters(value, bind);
                break;
            }
        case Kind::shape:
            bind("pos", std::array<double, 3>{0, 0, 0});
            bind("rotation", std::array<double, 3>{0, 0, 0});
            bind("type", 0);
            bind("sphere_radius", 5.0);
            bind("sphere_trace", false);
            bind("hemisphere_radius", 2.5);
            bind("spiral_radius", 2.5);
            bind("spiral_revolutions", 2.0);
            bind("spiral_height", 1.0);
            bind("spiral_pinching", 100.0);
            bind("box_size", std::array<double, 3>{6.0, 6.0, 6.0});
            bind("rounded_box_size", std::array<double, 3>{6.0, 6.0, 6.0});
            bind("rounded_box_bevel", 1.0);
            bind("capsule_radius", 3.0);
            bind("capsule_length", 3.5);
            bind("torus_inner_radius", 1.0);
            bind("torus_outer_radius", 3.125);
            bind("cylinder_radius", 3.0);
            bind("cylinder_height", 4.0);
            bind("rounded_cylinder_radius", 3.0);
            bind("rounded_cylinder_height", 4.0);
            bind("rounded_cylinder_bevel", 1.0);
            bind("tube_radius", 3.0);
            bind("tube_height", 4.0);
            bind("tube_cap_one", true);
            bind("tube_cap_two", false);
            bind("tube_thickness", 0.25);
            bind("cone_radius_one", 3.0);
            bind("cone_radius_two", 1.0);
            bind("cone_height", 2.0);
            bind("rounded_cone_radius_one", 3.0);
            bind("rounded_cone_radius_two", 1.0);
            bind("rounded_cone_height", 4.0);
            bind("ellipsoid_radius", std::array<double, 3>{1.0, 2.0, 3.0});
            break;
        case Kind::shape_noise:
            bind("scale", 10.0);
            bind("seed", 0.0);
            bind("octaves", 4.0);
            bind("lacunarity", 2.0);
            bind("gain", .5);
            bind("amplitude", 1.0);
            bind("bias", 0.0);
            bind("animation_speed", 0.0);
            break;
        case Kind::modifier:
            bind("type", 0);
            bind("thickness", 1.0);
            bind("offset", 0.0);
            bind("frequency", 100.0);
            bind("amplitude", .5);
            bind("shell_thickness", 1.0);
            bind("shell_alignment", 1);
            break;
        case Kind::blend:
            bind("type", 0);
            bind("range", 1.5);
            bind("smoothness", 1.5);
            bind("amplitude", 2.0);
            bind("bias", 0.0);
            bind("weight", 0.0);
            break;
        case Kind::emitter:
            {
                pyro::Emitter value{};
                value.emit_active = value.emit_pulse_active = 1;
                value.emit_pulse_cycle                      = 1;
                value.smoke_rate                            = 1;
                value.smoke_max = value.fuel_max = 100000;
                value.temperature_max            = 6000;
                value.flags                      = 3;
                value.emission_smoothness        = 50;
                bind_parameters(value, bind);
                bind("temperature_emission_type", 3);
                bind("fuel_emission_type", 1);
                bind("smoke_emission_type", 1);
                bind("burst_duration", .5);
                bind("burst_interval", 0.0);
                break;
            }
        case Kind::collider:
            bind("mode", 0);
            bind("collider_active", true);
            bind("ignore_collisions", false);
            bind("velocity_transfer", 100.0);
            break;
        case Kind::force_vorticles:
            bind("position", std::array<double, 3>{0, 0, 0});
            bind("rotation", std::array<double, 3>{0, 0, 0});
            bind("seed", 0.0);
            bind("count", 50.0);
            bind("min_size", 10.0);
            bind("max_size", 15.0);
            bind("ramp", 1.0);
            bind("min_velocity", 1.0);
            bind("max_velocity", 2.0);
            bind("min_push_velocity", 0.0);
            bind("max_push_velocity", 0.0);
            bind("min_life", 1.0);
            bind("max_life", 2.0);
            bind("advection", 50.0);
            bind("damping", 50.0);
            bind("spawn_position_type", 0);
            bind("box_size", std::array<double, 3>{5, 5, 5});
            bind("sphere_radius", 2.5);
            bind("line_length", 5.0);
            bind("spiral_radius", 2.5);
            bind("spiral_revolutions", 1.0);
            bind("spiral_height", 0.0);
            bind("spiral_pinching", 0.0);
            bind("surface", false);
            bind("spawn_rotation_type", 0);
            bind("spawn_rotation_axis", 0);
            bind("orientation_const", std::array<double, 3>{0, 0, 1});
            bind("invert_rotation_axis", false);
            bind("randomize_rotation_axis", false);
            bind("randomize_position", std::array<double, 3>{0, 0, 0});
            bind("randomize_orientation", 0.0);
            bind("size_spreading", 0);
            break;
        case Kind::force_point:
        case Kind::force_line:
        case Kind::force_noise:
        case Kind::force_vector_field:
        case Kind::force_toroidal:
            bind("pos", std::array<double, 3>{0, 0, 0});
            if (kind != Kind::force_point) bind("rotation", std::array<double, 3>{0, 0, 0});
            bind("tether_shape", false);
            bind("show_mask", false);
            bind("mask_smoke", 0.0);
            bind("mask_temperature", 0.0);
            bind("mask_velocity", 0.0);
            bind("mask_constant", 100.0);
            bind("range_smoke", std::array<double, 2>{0, 300});
            bind("range_temperature", std::array<double, 2>{0, 8000});
            if (kind == Kind::force_noise || kind == Kind::force_vector_field) {
                bind("scale", 10.0);
                bind("amplitude", 1.0);
                bind("bias", std::array<double, 3>{0, 0, 0});
            } else {
                if (kind != Kind::force_point) {
                    bind("push_strength", 0.0);
                    bind("twist_strength", 0.0);
                }
                bind("repel_strength", 1.0);
                bind("additional_pressure_rate", 0.0);
                bind("falloff", 0);
                bind("inverse_falloff", false);
                bind("falloff_percent", 100.0);
                bind("falloff_distance", 5.0);
                bind("falloff_inner_bound", 0.0);
                bind("falloff_exponent", 1.0);
                if (kind == Kind::force_line) {
                    bind("use_segment", false);
                    bind("segment_length", 5.0);
                }
                if (kind == Kind::force_toroidal) bind("radius", 5.0);
            }
            if (kind == Kind::force_noise) {
                bind("seed", 0.0);
                bind("octaves", 4.0);
                bind("lacunarity", 2.0);
                bind("gain", .5);
                bind("animation_speed", 1.0);
                bind("curl_noise", true);
            } else {
                bind("chaos_scale", 10.0);
                bind("chaos_animation_speed", 1.0);
                bind("chaos_intensity", 0.0);
                bind("chaos_seed", 0.0);
            }
            break;
        case Kind::simulation:
            bind("part_trail_size", 0);
            bind("part_trail_type", 0);
            bind("part_trail_folding", 0);
            bind("part_trail_inertia", 0.0);
            bind("part_trail_inverted_ramp", false);
            bind("part_trail_sphere_radius", 1000.0);
            bind("part_trail_sphere_stretch", 100.0);
            {
                bind("grid_size", std::array<int, 4>{192, 384, 256, 0});
                bind("looping_mode", 0);
                bind("loop_bounds", std::array<double, 2>{160, 287});
                bind("blending_mode", 3);
                bind("blending_curve", 5);
                bind("repeat_frames", 120.0);
                bind("freeze", false);
                bind("adv_mode", false);
                bind("master_smoke", 100.0);
                bind("master_flame", 40.0);
                bind("master_expansion", 20.0);
                bind("voxel_size", .5);
                bind("bounds_position", std::array<double, 3>{0, 0, 0});
                bind("zero_position_x", 1);
                bind("zero_position_y", 1);
                bind("zero_position_z", 0);
                bind("warmup_steps", 180);
                bind("projection_control_mode", 0);
                pyro::Config value;
                bind_parameters(value, bind);
                break;
            }
        case Kind::output:
            bind("volume_post_process", 0);
            bind("motionblur_intensity", 75.0);
            bind("dilate_softness", 0.0);
            bind("border_mask_ramp", 1.0);
            for (std::string_view channel : {"smoke", "temperature", "fuel", "flames", "colored_smoke"}) {
                bind(std::string(channel) + "_mb_style", 0);
                bind("sharpen_" + std::string(channel) + "_intensity", 100.0);
                bind("dilate_" + std::string(channel), 100.0);
            }
            for (std::string_view face : {"x_minus", "x_plus", "y_minus", "y_plus", "z_minus", "z_plus"}) {
                bind(std::string(face) + "_border", 0.0);
                bind(std::string(face) + "_width", 0.0);
            }
            for (int i = 0; i < 4; ++i) {
                std::string prefix = "modulations." + std::to_string(i) + ".";
                bind(prefix + "active", false);
                bind(prefix + "source_combustion", 0);
                bind(prefix + "target_combustion", 0);
                bind(prefix + "operator_combustion", 0);
                bind(prefix + "mask_source", 0);
                for (std::string_view range : {"source_range", "target_range", "mask_source_range", "mask_target_range"}) bind(prefix + std::string(range), std::array<double, 2>{0, 100});
                bind(prefix + "noise_position", std::array<double, 3>{0, 0, 0});
                bind(prefix + "noise_size", 20.0);
                bind(prefix + "noise_speed", .2);
                bind(prefix + "noise_octaves", 3.0);
                bind(prefix + "noise_seed", 0.0);
                bind(prefix + "noise_lacunarity", 2.0);
                bind(prefix + "noise_gain", .5);
                bind(prefix + "constant_amplitude", 1.0);
            }
            break;
        case Kind::shape_transform: break;
        case Kind::constant:
            bind("mode", 0);
            bind("value", std::array<double, 3>{});
            bind("value_single", 0.0);
            bind("value_unsigned_single", 50.0);
            bind("value_checkbox", false);
            break;
        case Kind::oscillator:
            for (int c = 0; c < 3; ++c) bind("waveforms." + std::to_string(c), 1);
            bind("frequency", std::array<double, 3>{1, 1, 1});
            bind("phase", std::array<double, 3>{});
            bind("base", std::array<double, 3>{});
            bind("amount", std::array<double, 3>{100, 100, 100});
            bind("attenuation", 100.0);
            break;
        case Kind::cycle:
            for (int c = 0; c < 3; ++c) bind("modes." + std::to_string(c), 1);
            bind("frequency", std::array<double, 3>{1, 1, 1});
            bind("phase", std::array<double, 3>{});
            break;
        case Kind::combine:
            bind("mode", 0);
            bind("mix", 0.0);
            break;
        case Kind::adsr:
            bind("active", false);
            bind("base", std::array<double, 3>{});
            bind("amount", std::array<double, 3>{100, 100, 100});
            bind("attack", .1);
            bind("decay", .1);
            bind("sustain", .5);
            bind("release", .1);
            bind("slopes", std::array<double, 3>{});
            break;
        case Kind::math:
            for (int c = 0; c < 3; ++c) bind("ins." + std::to_string(c), std::array<double, 3>{});
            for (int c = 0; c < 3; ++c) bind("expressions." + std::to_string(c), std::string("a"));
            break;
        case Kind::time_shift:
            bind("offset", 0.0);
            bind("scale", 100.0);
            break;
        case Kind::camera:
            bind("target", std::array<float, 3>{0, 0, 1});
            bind("yaw", .22f);
            bind("pitch", .13f);
            bind("lens", .325f);
            bind("distance", 3.6f);
            bind("auto_frame", true);
            break;
        case Kind::light:
            bind("direction", std::array<float, 3>{-.5f, -.45f, .73f});
            bind("intensity", 1.f);
            break;
        case Kind::shading:
            bind("extinction", 18.f);
            bind("flame_emission", 10.f);
            bind("top_fade", .085f);
            bind("scattering", .45f);
            bind("element_smoke_level", true);
            bind("smoke_density_scale", 100.0);
            bind("smoke_density_min", 0.0);
            bind("smoke_density_clamp", 100.0);
            bind("element_flames_level", true);
            bind("flames_density_scale", 100.0);
            bind("flames_density_min", 0.0);
            bind("element_fuel_level", false);
            bind("fuel_density_scale", 100.0);
            bind("fuel_density_min", 5.0);
            break;
        case Kind::scene:
            bind("background", std::array<float, 3>{.010f, .012f, .017f});
            bind("exposure", 1.3f);
            break;
        default: break;
        }
        if (kind == Kind::emitter || kind == Kind::collider || kind == Kind::shape_transform) {
            bind("position", std::array<double, 3>{0, 0, 0});
            bind("rotation", std::array<double, 3>{0, 0, 0});
        }
        if (std::ranges::any_of(definition(kind).inputs, [](const auto& input) { return input.port == Port::control; })) {
            bind("parent_control", false);
            bind("position_offset", std::array<double, 3>{});
            if (kind != Kind::force_point && kind != Kind::simulation) bind("rotation_offset", std::array<double, 3>{});
            bind("position_inherit", std::array<bool, 3>{true, true, true});
            bind("rotation_inherit", std::array<bool, 3>{true, true, true});
            bind("scale_inherit", std::array<bool, 3>{true, true, true});
            for (auto& p : result)
                if (p.key == "parent_control" || p.key.ends_with("_inherit") || p.key.ends_with("_offset") && (p.key == "position_offset" || p.key == "rotation_offset")) {
                    p.bounds      = p.key == "position_offset" ? std::array<double, 2>{-50, 50} : p.key == "rotation_offset" ? std::array<double, 2>{-360, 360} : std::array<double, 2>{};
                    p.modulatable = true;
                }
        }
        struct ParameterRange {
            Kind kind;
            std::string_view key;
            double minimum;
            double maximum;
            double exponent;
            unsigned int choices;
        };
        static constexpr ParameterRange ranges[]{
            {Kind::import_geometry, "curr_xform.pivot", -50.0, 50.0, 1, 0u},
            {Kind::import_geometry, "curr_xform.master_scale", 0.0, 0.0, 1, 9u},
            {Kind::import_geometry, "curr_xform.scale", 10.0, 1000.0, 1, 0u},
            {Kind::import_geometry, "curr_xform.position", -50.0, 50.0, 1, 0u},
            {Kind::import_geometry, "curr_xform.rotation", -360.0, 360.0, 1, 0u},
            {Kind::import_geometry, "thickness_emission", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "thickness_collision", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "frame_offset", -250.0, 250.0, 1, 0u},
            {Kind::import_geometry, "duration_offset", -250.0, 250.0, 1, 0u},
            {Kind::import_geometry, "loop_animation", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "override_fps", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "fps", -250.0, 250.0, 1, 0u},
            {Kind::import_geometry, "animated", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_modes.0", 0.0, 0.0, 1, 2u},
            {Kind::import_geometry, "mask_modes.1", 0.0, 0.0, 1, 2u},
            {Kind::import_geometry, "mask_modes.2", 0.0, 0.0, 1, 2u},
            {Kind::import_geometry, "mask_modes.3", 0.0, 0.0, 1, 2u},
            {Kind::import_geometry, "mask_colors.0.0", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.0.1", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.0.2", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.0.3", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.1.0", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.1.1", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.1.2", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.1.3", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.2.0", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.2.1", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.2.2", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.2.3", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.3.0", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.3.1", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.3.2", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_colors.3.3", 0.0, 0.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.0.0", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.0.1", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.0.2", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.0.3", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.1.0", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.1.1", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.1.2", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.1.3", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.2.0", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.2.1", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.2.2", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.2.3", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.3.0", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.3.1", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.3.2", 0.0, 1.0, 1, 0u},
            {Kind::import_geometry, "mask_refs.3.3", 0.0, 1.0, 1, 0u},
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
            {Kind::simulation, "blending_curve", 0.0, 0.0, 1, 6u},
            {Kind::simulation, "blending_mode", 0.0, 0.0, 1, 4u},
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
            {Kind::simulation, "loop_bounds", 0.0, 5000.0, 1, 0u},
            {Kind::simulation, "looping_mode", 0.0, 0.0, 1, 3u},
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
            {Kind::simulation, "repeat_frames", 0.0, 300.0, 1, 0u},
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
            {Kind::force_vector_field, "chaos_animation_speed", 0.0, 10.0, 1, 0u},
            {Kind::force_vector_field, "chaos_intensity", 0.0, 250.0, 1, 0u},
            {Kind::force_vector_field, "chaos_scale", 0.0, 10.0, 1, 0u},
            {Kind::force_vector_field, "chaos_seed", 1.0, 10000.0, 1, 0u},
            {Kind::force_vector_field, "force_active", 0.0, 0.0, 1, 0u},
            {Kind::force_vector_field, "mask_constant", -100.0, 100.0, 1, 0u},
            {Kind::force_vector_field, "mask_smoke", -100.0, 100.0, 1, 0u},
            {Kind::force_vector_field, "mask_temperature", -100.0, 100.0, 1, 0u},
            {Kind::force_vector_field, "mask_velocity", -100.0, 100.0, 1, 0u},
            {Kind::force_vector_field, "pos", -50.0, 50.0, 1, 0u},
            {Kind::force_vector_field, "range_smoke", 0.0, 300.0, 1, 0u},
            {Kind::force_vector_field, "range_temperature", 0.0, 10000.0, 1, 0u},
            {Kind::force_vector_field, "rotation", -360.0, 360.0, 1, 0u},
            {Kind::force_vector_field, "scale", 0.0, 5.0, 1, 0u},
            {Kind::force_vector_field, "show_mask", 0.0, 0.0, 1, 0u},
            {Kind::force_vector_field, "tether_shape", 0.0, 0.0, 1, 0u},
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
            {Kind::emitter_particles, "parent_control", 0, 0, 1, 0u},
            {Kind::emitter_particles, "position_offset", -50, 50, 1, 0u},
            {Kind::emitter_particles, "rotation_offset", -360, 360, 1, 0u},
            {Kind::emitter_particles, "position_inherit", 0, 0, 1, 0u},
            {Kind::emitter_particles, "rotation_inherit", 0, 0, 1, 0u},
            {Kind::emitter_particles, "scale_inherit", 0, 0, 1, 0u},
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
            {Kind::midi, "node_width", 0, 0, 1, 2u},
            {Kind::midi, "control_type", 0, 0, 1, 2u},
            {Kind::midi, "base", -100, 100, 1, 0u},
            {Kind::midi, "decay_rate", 0.001, 10, 5, 0u},
            {Kind::midi, "note", 0, 127, 1, 0u},
            {Kind::midi, "control_id", 0, 127, 1, 0u},
            {Kind::midi, "channel", -1, 15, 1, 0u},
            {Kind::midi, "amount", -100, 100, 1, 0u},
            {Kind::midi, "attenuation", 0, 100, 1, 0u},
            {Kind::midi, "base_solo", -100, 100, 1, 0u},
            {Kind::midi, "decay_rate_solo", 0.001, 10, 5, 0u},
            {Kind::midi, "note_solo", 0, 127, 1, 0u},
            {Kind::midi, "control_id_solo", 0, 127, 1, 0u},
            {Kind::midi, "channel_solo", -1, 15, 1, 0u},
            {Kind::midi, "amount_solo", -100, 100, 1, 0u},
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
            {Kind::shape_particles, "parent_control", 0, 0, 1, 0u},
            {Kind::shape_particles, "position_offset", -50, 50, 1, 0u},
            {Kind::shape_particles, "rotation_offset", -360, 360, 1, 0u},
            {Kind::shape_particles, "position_inherit", 0, 0, 1, 0u},
            {Kind::shape_particles, "rotation_inherit", 0, 0, 1, 0u},
            {Kind::shape_particles, "scale_inherit", 0, 0, 1, 0u},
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
            p.modulatable = p.value.index() != 11 && p.value.index() != 13 && parameter_change(kind, p.key) != Change::reset;
        }
        return result;
    }
    Parameter& parameter(Node& item, std::string_view key) {
        return *std::ranges::find(item.parameters, key, &Parameter::key);
    }
    const Parameter& parameter(const Node& item, std::string_view key) {
        return *std::ranges::find(item.parameters, key, &Parameter::key);
    }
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
    std::size_t node_index(const Graph& graph, std::uint64_t id) {
        auto found = std::ranges::find(graph.nodes, id, &Node::id);
        if (found == graph.nodes.end()) throw std::runtime_error("Node connection refers to a deleted node");
        return static_cast<std::size_t>(found - graph.nodes.begin());
    }
    Change parameter_change(Kind kind, std::string_view key) {
        if (kind == Kind::simulation && (key == "grid_size" || key == "upscale" || key == "voxel_size" || key.starts_with("zero_position_") || key == "warmup_steps")) return Change::reset;
        if (kind == Kind::shading && key != "extinction" && key != "flame_emission" && key != "top_fade" && key != "scattering" && key != "element_smoke_level" && key != "element_flames_level") return Change::simulation;
        if (kind == Kind::camera || kind == Kind::light || kind == Kind::shading || kind == Kind::scene || kind == Kind::render) return Change::rendering;
        return Change::simulation;
    }
    void touch(Graph& graph, Change change) {
        if (change == Change::reset) ++graph.reset_revision;
        if (change != Change::rendering) ++graph.simulation_revision;
        ++graph.render_revision;
    }
    Node& add(Graph& graph, Kind kind) {
        graph.nodes.push_back({graph.next_id++, kind, std::string(definition(kind).name), true, {}, default_parameters(kind)});
        graph.nodes.back().outputs = definition(kind).outputs;
        if (kind == Kind::math)
            for (auto& p : graph.nodes.back().parameters)
                if (p.key.starts_with("ins.")) p.exposed = true;
        auto& curves = graph.nodes.back().curves;
        if (kind == Kind::color_gradient) graph.nodes.back().gradient = {{{0, 0, 0, 1}, 0}, {{1, 1, 1, 1}, 1}};
        if (kind == Kind::shape_particles)
            for (std::string_view name : {"size", "advection", "tightness", "drag", "chaos"}) curves.push_back({std::string(name), {{{2, {}}, {2, {}}, 2, 0, 0}, {{2, {}}, {2, {}}, 2, 1, 1}}});
        if (kind == Kind::emitter_particles)
            for (std::string_view name : {"size", "temperature", "temperature_fade", "smoke_fade", "fuel_fade", "flames_fade", "velocity_fade"}) curves.push_back({std::string(name), {{{2, {}}, {2, {}}, 2, name == "temperature" ? 0.0 : 1.0, 0}, {{2, {}}, {2, {}}, 2, name == "size" || name == "temperature" ? 1.0 : 0.0, 1}}});
        if (kind == Kind::oscillator) curves.push_back({"custom_waveform", {{{3, {}}, {3, {}}, 2, 0, 0}, {{3, {}}, {3, {}}, 2, 1, 1}}});
        if (kind == Kind::shape_burst) curves.push_back({"growth", {{{2, {}}, {2, {}}, 2, 0, 0}, {{2, {}}, {2, {}}, 2, 1, 1}}});
        if (kind == Kind::output)
            for (int slot = 0; slot < 4; ++slot)
                for (std::string_view name : {"per_octave", "source", "mask"}) curves.push_back({"modulations." + std::to_string(slot) + "." + std::string(name), {{{2, {}}, {2, {}}, 2, 0, 0}, {{2, {}}, {2, {}}, 2, 1, 1}}});
        for (auto& curve : curves) update_curve_handles(curve.keys);
        ++graph.topology_revision;
        touch(graph, Change::simulation);
        return graph.nodes.back();
    }
    void erase(Graph& graph, std::span<const std::uint64_t> ids) {
        std::erase_if(graph.links, [&](const Link& link) { return std::ranges::find(ids, link.source) != ids.end() || std::ranges::find(ids, link.target) != ids.end(); });
        std::erase_if(graph.nodes, [&](const Node& item) { return std::ranges::find(ids, item.id) != ids.end(); });
        ++graph.topology_revision;
        touch(graph, Change::simulation);
    }
    void connect(Graph& graph, Link link) {
        auto source = node_index(graph, link.source), target = node_index(graph, link.target);
        const auto& output = graph.nodes[source].outputs[link.output];
        const auto& input  = definition(graph.nodes[target].kind);
        bool multiple      = !link.parameter.empty();
        if (!link.parameter.empty()) {
            if (output.payload != Payload::signal && output.payload != Payload::color && !(output.payload == Payload::gradient && graph.nodes[target].kind == Kind::emitter_particles && link.parameter == "particles_initial_color")) throw std::runtime_error("Incompatible parameter input");
            if (std::ranges::find(graph.nodes[target].parameters, link.parameter, &Parameter::key) == graph.nodes[target].parameters.end()) throw std::runtime_error("Unknown parameter pin");
            if (parameter_change(graph.nodes[target].kind, link.parameter) == Change::reset) throw std::runtime_error("A resource setting cannot be animated");
        } else {
            auto pin = std::ranges::find(input.inputs, link.port, &PortDefinition::port);
            if (pin == input.inputs.end() || pin->payload != output.payload) throw std::runtime_error("Incompatible node pins");
            if (graph.nodes[target].kind == Kind::emitter_particles && link.port == Port::first && graph.nodes[source].kind != Kind::shape && graph.nodes[source].kind != Kind::import_geometry) throw std::runtime_error("A particle emitter accepts a Primitive or Import as its source shape");
            multiple = pin->multiple;
        }
        std::vector<std::size_t> pending{target};
        std::vector<bool> visited(graph.nodes.size());
        while (!pending.empty()) {
            auto index = pending.back();
            pending.pop_back();
            if (index == source) throw std::runtime_error("Node connections must be acyclic");
            if (visited[index]) continue;
            visited[index] = true;
            for (const auto& edge : graph.links)
                if (edge.source == graph.nodes[index].id) pending.push_back(node_index(graph, edge.target));
        }
        if (!multiple) std::erase_if(graph.links, [&](const Link& existing) { return existing.target == link.target && existing.parameter == link.parameter && (!link.parameter.empty() || existing.port == link.port); });
        if (!link.parameter.empty()) parameter(graph.nodes[target], link.parameter).exposed = true;
        graph.links.push_back(std::move(link));
        ++graph.topology_revision;
        touch(graph, Change::simulation);
    }
    void disconnect(Graph& graph, std::size_t index) {
        graph.links.erase(graph.links.begin() + static_cast<std::ptrdiff_t>(index));
        ++graph.topology_revision;
        touch(graph, Change::simulation);
    }
    void apply_projection_preset(Graph& graph, std::uint64_t id, int preset) {
        auto& item = graph.nodes[node_index(graph, id)];
        for (std::size_t field = 0; field < projection_parameters.size(); ++field) {
            auto& value = parameter(item, projection_parameters[field]).value;
            value       = from_components(value, {projection_presets[preset][field], 0, 0, 0});
        }
        touch(graph, Change::simulation);
    }
    Plan compile(const Graph& graph) {
        if (std::ranges::count_if(graph.nodes, [](const auto& item) { return item.enabled && item.kind == Kind::force_vector_field; }) > 1) throw std::runtime_error("EmberGen's solver supports one active Vector Field node");
        Plan result;
        result.topology_revision = graph.topology_revision;
        result.simulation        = std::numeric_limits<std::size_t>::max();
        result.simulation_nodes.resize(graph.nodes.size());
        for (const auto& edge : graph.links) {
            Connection item;
            item.source       = node_index(graph, edge.source);
            item.target       = node_index(graph, edge.target);
            item.port         = edge.port;
            item.output       = edge.output;
            item.is_parameter = !edge.parameter.empty();
            if (item.is_parameter) item.parameter = static_cast<std::size_t>(std::ranges::find(graph.nodes[item.target].parameters, edge.parameter, &Parameter::key) - graph.nodes[item.target].parameters.begin());
            result.connections.push_back(item);
        }
        std::vector<unsigned char> state(graph.nodes.size());
        std::vector<int> shape_depth(graph.nodes.size());
        auto visit = [&](auto&& self, std::size_t index) -> void {
            if (state[index] == 1) throw std::runtime_error("Node graph contains a cycle");
            if (state[index] == 2) return;
            state[index]     = 1;
            const auto& item = graph.nodes[index];
            for (const auto& edge : result.connections)
                if (edge.target == index && (item.enabled || item.kind == Kind::simulation || (item.kind == Kind::modifier && !edge.is_parameter && edge.port == Port::shapes) || (item.kind == Kind::blend && !edge.is_parameter && edge.port == Port::first))) self(self, edge.source);
            if (graph.nodes[index].enabled)
                for (const auto& pin : definition(graph.nodes[index].kind).inputs) {
                    if (pin.required && !std::ranges::any_of(result.connections, [&](const auto& edge) { return edge.target == index && !edge.is_parameter && edge.port == pin.port; })) throw std::runtime_error(graph.nodes[index].name + ": connect " + std::string(pin.name));
                }
            if (item.kind == Kind::shape || item.kind == Kind::shape_noise || item.kind == Kind::shape_burst || item.kind == Kind::import_geometry) shape_depth[index] = item.enabled ? 1 : 0;
            else if (item.kind == Kind::modifier || item.kind == Kind::blend || item.kind == Kind::shape_transform) {
                int first = 0, second = 0;
                for (const auto& edge : result.connections)
                    if (edge.target == index && !edge.is_parameter) {
                        if (edge.port == Port::first || edge.port == Port::shapes) {
                            if (item.kind == Kind::shape_transform) first = std::max(first, (first != 0) + shape_depth[edge.source]);
                            else first = shape_depth[edge.source];
                        } else if (edge.port == Port::second && item.enabled) second = shape_depth[edge.source];
                    }
                shape_depth[index] = first && second ? std::max(first, 1 + second) : std::max(first, second);
            }
            if (item.kind == Kind::emitter || item.kind == Kind::collider || (!definition(item.kind).outputs.empty() && definition(item.kind).outputs.front().payload == Payload::force) || item.kind == Kind::output) {
                bool first = true;
                for (const auto& edge : result.connections)
                    if (edge.target == index && !edge.is_parameter && edge.port == Port::shapes && shape_depth[edge.source]) {
                        int limit = item.kind == Kind::collider ? 8 : 2;
                        if (shape_depth[edge.source] + !first > limit) throw std::runtime_error(item.name + ": shape expression exceeds the shader's SDF stack");
                        first = false;
                    }
            }
            state[index] = 2;
            result.order.push_back(index);
        };
        visit(visit, node_index(graph, graph.output));
        for (auto index : result.order)
            if (graph.nodes[index].kind == Kind::simulation) {
                if (result.simulation != std::numeric_limits<std::size_t>::max()) throw std::runtime_error("The current renderer supports one active Simulation");
                result.simulation = index;
            }
        if (result.simulation == std::numeric_limits<std::size_t>::max()) throw std::runtime_error("Connect a Simulation to the project output");
        auto mark = [&](auto&& self, std::size_t index) -> void {
            if (result.simulation_nodes[index]) return;
            result.simulation_nodes[index] = true;
            for (const auto& edge : result.connections)
                if (edge.target == index) self(self, edge.source);
        };
        mark(mark, result.simulation);
        for (auto index : result.order)
            if (graph.nodes[index].kind == Kind::output || graph.nodes[index].kind == Kind::shading) mark(mark, index);
        for (auto index : result.order) {
            const auto& item = graph.nodes[index];
            bool animated    = std::ranges::any_of(item.parameters, [](const auto& value) { return !value.automation.empty(); });
            animated |= item.kind == Kind::import_geometry && std::get<bool>(parameter(item, "animated").value) || item.kind == Kind::oscillator || item.kind == Kind::cycle || item.kind == Kind::midi || item.kind == Kind::adsr || item.kind == Kind::math || item.kind == Kind::time_shift || item.kind == Kind::shape_burst || item.kind == Kind::shape_particles;
            if (animated && result.simulation_nodes[index]) result.animated_simulation = true;
            if (animated && !result.simulation_nodes[index]) result.animated_rendering = true;
        }
        result.animated_simulation |= std::ranges::any_of(graph.nodes, [](const auto& item) { return item.kind == Kind::shape_particles; });
        return result;
    }
    void evaluate_combustion(const Node& item, std::span<Value> values) {
        auto read = [&](std::string_view key) -> Value& { return values[&parameter(item, key) - item.parameters.data()]; };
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
                    double normalized = std::clamp(sample_curve(curve.keys, sample_time, curve.repeat), 0.0, 1.0);
                    if (item.choices) output[c] = static_cast<double>(std::clamp(static_cast<int>(static_cast<double>(item.choices) * (1.0 - normalized)), 0, static_cast<int>(item.choices) - 1));
                    else if ((std::holds_alternative<bool>(item.value) || std::holds_alternative<std::array<bool, 3>>(item.value))) output[c] = normalized >= .5 ? 1.0 : 0.0;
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
                        auto payload = graph.nodes[edge.source].outputs[edge.output].payload;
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
                        else if ((std::holds_alternative<bool>(original.value) || std::holds_alternative<std::array<bool, 3>>(original.value))) output[c] = normalized >= .5 ? 1.0 : 0.0;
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
                if (item.kind == Kind::color_constant) return std::get<std::array<double, 4>>(result.parameters[index][&parameter(item, "RGBA") - item.parameters.data()]);
                auto edge = std::ranges::find_if(plan.connections, [&](const auto& link) { return link.target == index && !link.is_parameter && link.port == Port::first && graph.nodes[link.source].enabled; });
                if (edge == plan.connections.end()) return {};
                const auto& gradient = graph.nodes[edge->source];
                for (std::size_t p = 0; p < gradient.parameters.size(); ++p) value_at(edge->source, p, time);
                int space       = std::get<int>(result.parameters[edge->source][&parameter(gradient, "color_gradient.color_space") - gradient.parameters.data()]);
                double position = std::get<double>(result.parameters[index][&parameter(item, "position") - item.parameters.data()]) / 100.0;
                auto stops      = gradient.gradient;
                std::ranges::stable_sort(stops, {}, &GradientStop::position);
                return sample_gradient(stops, space, position);
            }
            std::array<double, 3> signal_at(std::size_t index, double sample_time) {
                const auto& item = graph.nodes[index];
                auto read        = [&](std::string_view key) { return result.parameters[index][static_cast<std::size_t>(&parameter(item, key) - item.parameters.data())]; };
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
                    case Kind::midi:
                        {
                            auto state         = std::ranges::find(result.midi, item.id, &MidiState::id);
                            auto levels        = state == result.midi.end() ? std::array<double, 3>{} : state->levels;
                            double attenuation = std::get<double>(read("attenuation")) / 100.0;
                            if (std::get<int>(read("node_width")) == 0) signal.fill((attenuation * (std::get<double>(read("amount_solo")) / 100.0)) * std::clamp(levels[0], -1.0, 1.0) + std::get<double>(read("base_solo")) / 100.0);
                            else {
                                auto base   = std::get<std::array<double, 3>>(read("base"));
                                auto amount = std::get<std::array<double, 3>>(read("amount"));
                                for (int i = 0; i < 3; ++i) signal[i] = ((amount[i] / 100.0) * attenuation) * std::clamp(levels[i], -1.0, 1.0) + base[i] / 100.0;
                            }
                            break;
                        }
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
                                        value      = curve == item.curves.end() ? 0.0 : sample_curve(curve->keys, fraction);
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
                                auto p          = static_cast<std::size_t>(&parameter(item, key) - item.parameters.data());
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
    void evaluate(const Graph& graph, const Plan& plan, double time, Evaluation& result, bool advance_state) {
        if (result.node_ids.size() != graph.nodes.size() || !std::ranges::equal(result.node_ids, graph.nodes, {}, std::identity{}, &Node::id)) {
            std::vector<std::vector<Value>> parameters(graph.nodes.size()), authored(graph.nodes.size());
            for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
                auto previous = std::ranges::find(result.node_ids, graph.nodes[index].id);
                if (previous != result.node_ids.end()) {
                    auto old          = static_cast<std::size_t>(previous - result.node_ids.begin());
                    parameters[index] = std::move(result.parameters[old]);
                    authored[index]   = std::move(result.authored_parameters[old]);
                }
            }
            result.parameters          = std::move(parameters);
            result.authored_parameters = std::move(authored);
            result.node_ids.clear();
            for (const auto& item : graph.nodes) result.node_ids.push_back(item.id);
            std::erase_if(result.envelopes, [&](const auto& entry) { return std::ranges::find(result.node_ids, entry.id) == result.node_ids.end(); });
            std::erase_if(result.transforms, [&](const auto& entry) { return std::ranges::find(result.node_ids, entry.id) == result.node_ids.end(); });
        }
        EvaluationContext context{graph, plan, time, result};
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            auto& values   = result.parameters[index];
            auto& authored = result.authored_parameters[index];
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
            auto& values     = result.parameters[index];
            if (advance_state && item.kind == Kind::adsr) {
                auto entry = std::ranges::find(result.envelopes, item.id, &EnvelopeState::id);
                if (entry == result.envelopes.end()) {
                    result.envelopes.push_back({item.id});
                    entry = result.envelopes.end() - 1;
                }
                auto& state = *entry;
                auto read   = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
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
            if (advance_state && item.kind == Kind::midi) {
                auto state = std::ranges::find(result.midi, item.id, &MidiState::id);
                if (state == result.midi.end()) state = result.midi.emplace(result.midi.end(), MidiState{item.id});
                auto read       = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
                bool solo       = std::get<int>(read("node_width")) == 0;
                bool controller = std::get<int>(read("control_type")) == 1;
                auto channels   = solo ? std::array<double, 3>{std::get<double>(read("channel_solo")), 0, 0} : std::get<std::array<double, 3>>(read("channel"));
                auto controls   = solo ? std::array<double, 3>{std::get<double>(read(controller ? "control_id_solo" : "note_solo")), 0, 0} : std::get<std::array<double, 3>>(read(controller ? "control_id" : "note"));
                auto decay      = solo ? std::array<double, 3>{std::get<double>(read("decay_rate_solo")), 0, 0} : std::get<std::array<double, 3>>(read("decay_rate"));
                bool solo_held  = false;
                for (int i = 0; i < (solo ? 1 : 3); ++i) {
                    int channel         = static_cast<int>(std::round(channels[i]));
                    int control         = static_cast<int>(std::round(controls[i]));
                    unsigned char value = 0;
                    if (channel < 0) {
                        for (int c = 0; c < 16; ++c) value = std::max(value, controller ? result.midi_input.controllers[c][control] : result.midi_input.notes[c][control]);
                    } else value = controller ? result.midi_input.controllers[channel][control] : result.midi_input.notes[channel][control];
                    if (solo) solo_held = value != 0;
                    if (controller) state->levels[i] = static_cast<double>(value) / 127.0;
                    else if (value) state->levels[i] = 1.0;
                    else state->levels[i] = std::max(0.0, solo ? state->levels[i] - decay[i] / 60.0 : state->levels[i] + decay[i] / -60.0);
                }
                if (solo && (controller || solo_held)) state->levels.fill(state->levels[0]);
                else if (solo)
                    for (int i = 1; i < 3; ++i) state->levels[i] = std::max(0.0, state->levels[i] - decay[0] / 60.0);
            }
            if (item.kind == Kind::simulation) evaluate_combustion(item, values);
            if ((item.kind == Kind::shape || item.kind == Kind::collider || item.kind == Kind::emitter || item.kind == Kind::emitter_particles) && plan.simulation < graph.nodes.size() && graph.nodes[plan.simulation].kind == Kind::simulation && index < plan.simulation_nodes.size() && plan.simulation_nodes[index]) {
                auto entry = std::ranges::find(result.transforms, item.id, &TransformState::id);
                bool initial_transform = entry == result.transforms.end();
                if (initial_transform) entry = result.transforms.emplace(result.transforms.end(), TransformState{item.id});
                auto& state             = *entry;
                if (advance_state) state.previous = state.current;
                auto position           = static_cast<std::size_t>(&parameter(item, item.kind == Kind::shape ? "pos" : "position") - item.parameters.data());
                auto rotation           = static_cast<std::size_t>(&parameter(item, "rotation") - item.parameters.data());
                state.current           = evaluate_transform(graph, plan, result, index);
                Transform initial       = state.current;
                bool controlled = std::get<bool>(values[&parameter(item, "parent_control") - item.parameters.data()]) && std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.target == index && !edge.is_parameter && edge.port == Port::control && graph.nodes[edge.source].enabled; });
                bool position_animated = !controlled && (!item.parameters[position].automation.empty() || std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.is_parameter && edge.target == index && edge.parameter == position; }));
                bool rotation_animated = !controlled && (!item.parameters[rotation].automation.empty() || std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.is_parameter && edge.target == index && edge.parameter == rotation; }));
                state.position_animated = position_animated || controlled;
                state.rotation_animated = rotation_animated || controlled;
                if (initial_transform) state.previous = initial;
                const auto& simulation  = graph.nodes[plan.simulation];
                double timestep         = 1.0 / std::get<double>(result.parameters[plan.simulation][&parameter(simulation, "simulation_fps") - simulation.parameters.data()]);
                if (position_animated) sample_parameter(graph, plan, index, position, time + timestep, result);
                if (rotation_animated) sample_parameter(graph, plan, index, rotation, time + timestep, result);
                if (position_animated) {
                    const auto future = evaluate_transform(graph, plan, result, index).position;
                    for (int axis = 0; axis < 3; ++axis) state.previous.position[axis] = initial.position[axis] - (future[axis] - initial.position[axis]);
                    sample_parameter(graph, plan, index, position, time, result);
                }
                if (rotation_animated) {
                    const auto future = evaluate_transform(graph, plan, result, index).rotation;
                    for (int axis = 0; axis < 3; ++axis) state.previous.rotation[axis] = initial.rotation[axis] - (future[axis] - initial.rotation[axis]);
                    sample_parameter(graph, plan, index, rotation, time, result);
                }
                state.current = evaluate_transform(graph, plan, result, index);
            }
        }
    }
    void sample_parameter(const Graph& graph, const Plan& plan, std::size_t index, std::size_t field, double time, Evaluation& result) {
        EvaluationContext context{graph, plan, time, result};
        const auto& parameter = graph.nodes[index].parameters[field];
        if (!parameter.automation.empty()) result.parameters[index][field] = context.sample_parameter(parameter, time, result.parameters[index][field]);
        context.ready[index][field] = 0;
        context.value_at(index, field, time);
    }
    Domain describe_domain(const Graph& graph, const Plan& plan, const Evaluation& values) {
        auto index = plan.simulation;
        auto read  = [&](std::string_view key) -> const Value& { return values.parameters[index][static_cast<std::size_t>(&parameter(graph.nodes[index], key) - graph.nodes[index].parameters.data())]; };
        Domain result;
        auto size = std::get<std::array<int, 4>>(read("grid_size"));
        for (int c = 0; c < 3; ++c) result.size[c] = (static_cast<unsigned int>(size[c]) + 31u) / 32u * 32u;
        result.pressure_levels = 3;
        for (int depth = 4; depth >= 3; --depth) {
            unsigned int divisor = 1u << (depth + 3);
            if (std::ranges::any_of(result.size, [=](unsigned int value) { return value < divisor || value % divisor != 0; })) continue;
            std::uint64_t coarse_voxels = 1;
            for (auto value : result.size) coarse_voxels *= value >> depth;
            if (coarse_voxels >= 16384) {
                result.pressure_levels = depth + 1;
                break;
            }
        }
        result.upscale    = std::get<int>(read("upscale"));
        result.timestep   = 1.0 / std::get<double>(read("simulation_fps"));
        result.voxel_size = std::get<double>(read("voxel_size"));
        result.minimum    = evaluate_transform(graph, plan, values, plan.simulation).position;
        constexpr std::string_view axes[]{"zero_position_x", "zero_position_y", "zero_position_z"};
        for (int c = 0; c < 3; ++c) result.minimum[c] -= static_cast<double>(std::get<int>(read(axes[c]))) * .5 * static_cast<double>(result.size[c]) * result.voxel_size;
        result.warmup_steps = std::get<int>(read("warmup_steps"));
        return result;
    }
    Appearance describe_appearance(const Graph& graph, const Plan& plan, const Evaluation& values) {
        Appearance result;
        const auto& simulation = graph.nodes[plan.simulation];
        result.colored_smoke   = std::get<bool>(values.parameters[plan.simulation][&parameter(simulation, "advection.colored_smoke_mode") - simulation.parameters.data()]);
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled) continue;
            auto read = [&](std::string_view key) -> const Value& { return values.parameters[index][static_cast<std::size_t>(&parameter(item, key) - item.parameters.data())]; };
            switch (item.kind) {
            case Kind::camera:
                result.target     = std::get<std::array<float, 3>>(read("target"));
                result.yaw        = std::get<float>(read("yaw"));
                result.pitch      = std::get<float>(read("pitch"));
                result.lens       = std::get<float>(read("lens"));
                result.distance   = std::get<float>(read("distance"));
                result.auto_frame = std::get<bool>(read("auto_frame"));
                break;
            case Kind::light:
                {
                    auto direction = std::get<std::array<float, 3>>(read("direction"));
                    result.sun     = {direction[0], direction[1], direction[2], std::get<float>(read("intensity"))};
                    break;
                }
            case Kind::shading:
                result.optics = {std::get<bool>(read("element_smoke_level")) ? std::get<float>(read("extinction")) : 0.f, std::get<bool>(read("element_flames_level")) ? std::get<float>(read("flame_emission")) : 0.f, std::get<float>(read("top_fade")), std::get<float>(read("scattering"))};
                break;
            case Kind::scene:
                {
                    auto color        = std::get<std::array<float, 3>>(read("background"));
                    result.background = {color[0], color[1], color[2], std::get<float>(read("exposure"))};
                    break;
                }
            default: break;
            }
        }
        return result;
    }
}
