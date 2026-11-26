/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph/graph.hpp"
#include <vorticles.cuh>

namespace node {
    constexpr bool default_force_active = true;
    constexpr int default_force_mode    = 0;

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

    constexpr OutputDefinition force_point_outputs[]{
        {"Force", Payload::force},
    };
    constexpr PortDefinition force_point_inputs[]{
        {Port::shapes, "Mask Shapes", Payload::shape, true},
    };
    constexpr ParameterSpec force_point_fields[]{
        {"additional_pressure_rate", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"chaos_animation_speed", ParameterRange{0.0, 10.0, 1, 0u}},
        {"chaos_intensity", ParameterRange{0.0, 250.0, 1, 0u}},
        {"chaos_scale", ParameterRange{0.0, 10.0, 1, 0u}},
        {"chaos_seed", ParameterRange{1.0, 10000.0, 1, 0u}},
        {"falloff", ParameterRange{0.0, 0.0, 1, 5u}},
        {"falloff_distance", ParameterRange{0.0, 50.0, 1, 0u}},
        {"falloff_exponent", ParameterRange{0.025, 10.0, 1, 0u}},
        {"falloff_inner_bound", ParameterRange{0.0, 50.0, 1, 0u}},
        {"falloff_percent", ParameterRange{0.0, 100.0, 1, 0u}},
        {"force_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"inverse_falloff", ParameterRange{0.0, 0.0, 1, 0u}},
        {"mask_constant", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_smoke", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_temperature", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_velocity", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"pos", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"range_smoke", ParameterRange{0.0, 300.0, 1, 0u}},
        {"range_temperature", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"repel_strength", ParameterRange{-2.0, 2.0, 1, 0u}},
        {"show_mask", ParameterRange{0.0, 0.0, 1, 0u}, {}, Change::rendering},
        {"tether_shape", ParameterRange{0.0, 0.0, 1, 0u}},
    };

    constexpr OutputDefinition force_line_outputs[]{
        {"Force", Payload::force},
    };
    constexpr PortDefinition force_line_inputs[]{
        {Port::shapes, "Mask Shapes", Payload::shape, true},
    };
    constexpr ParameterSpec force_line_fields[]{
        {"additional_pressure_rate", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"chaos_animation_speed", ParameterRange{0.0, 10.0, 1, 0u}},
        {"chaos_intensity", ParameterRange{0.0, 250.0, 1, 0u}},
        {"chaos_scale", ParameterRange{0.0, 10.0, 1, 0u}},
        {"chaos_seed", ParameterRange{1.0, 10000.0, 1, 0u}},
        {"falloff", ParameterRange{0.0, 0.0, 1, 5u}},
        {"falloff_distance", ParameterRange{0.0, 50.0, 1, 0u}},
        {"falloff_exponent", ParameterRange{0.025, 10.0, 1, 0u}},
        {"falloff_inner_bound", ParameterRange{0.0, 50.0, 1, 0u}},
        {"falloff_percent", ParameterRange{0.0, 100.0, 1, 0u}},
        {"force_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"inverse_falloff", ParameterRange{0.0, 0.0, 1, 0u}},
        {"mask_constant", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_smoke", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_temperature", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_velocity", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"pos", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"push_strength", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"range_smoke", ParameterRange{0.0, 300.0, 1, 0u}},
        {"range_temperature", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"repel_strength", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"segment_length", ParameterRange{0.0, 50.0, 1, 0u}},
        {"show_mask", ParameterRange{0.0, 0.0, 1, 0u}, {}, Change::rendering},
        {"tether_shape", ParameterRange{0.0, 0.0, 1, 0u}},
        {"twist_strength", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"use_segment", ParameterRange{0.0, 0.0, 1, 0u}},
    };

    constexpr OutputDefinition force_noise_outputs[]{
        {"Force", Payload::force},
    };
    constexpr PortDefinition force_noise_inputs[]{
        {Port::shapes, "Mask Shapes", Payload::shape, true},
    };
    constexpr ParameterSpec force_noise_fields[]{
        {"amplitude", ParameterRange{0.0, 10.0, 1, 0u}},
        {"animation_speed", ParameterRange{-2.0, 2.0, 1, 0u}},
        {"bias", ParameterRange{-10.0, 10.0, 1, 0u}},
        {"curl_noise", ParameterRange{0.0, 0.0, 1, 0u}},
        {"force_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"gain", ParameterRange{0.0, 2.0, 1, 0u}},
        {"lacunarity", ParameterRange{0.0, 10.0, 1, 0u}},
        {"mask_constant", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_smoke", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_temperature", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_velocity", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"octaves", ParameterRange{1.0, 8.0, 1, 0u}},
        {"pos", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"range_smoke", ParameterRange{0.0, 300.0, 1, 0u}},
        {"range_temperature", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"scale", ParameterRange{0.0, 100.0, 1, 0u}},
        {"seed", ParameterRange{0.0, 1000.0, 1, 0u}},
        {"show_mask", ParameterRange{0.0, 0.0, 1, 0u}, {}, Change::rendering},
        {"tether_shape", ParameterRange{0.0, 0.0, 1, 0u}},
    };

    constexpr OutputDefinition force_toroidal_outputs[]{
        {"Force", Payload::force},
    };
    constexpr PortDefinition force_toroidal_inputs[]{
        {Port::shapes, "Mask Shapes", Payload::shape, true},
    };
    constexpr ParameterSpec force_toroidal_fields[]{
        {"additional_pressure_rate", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"chaos_animation_speed", ParameterRange{0.0, 10.0, 1, 0u}},
        {"chaos_intensity", ParameterRange{0.0, 250.0, 1, 0u}},
        {"chaos_scale", ParameterRange{0.0, 10.0, 1, 0u}},
        {"chaos_seed", ParameterRange{1.0, 10000.0, 1, 0u}},
        {"falloff", ParameterRange{0.0, 0.0, 1, 5u}},
        {"falloff_distance", ParameterRange{0.0, 50.0, 1, 0u}},
        {"falloff_exponent", ParameterRange{0.025, 10.0, 1, 0u}},
        {"falloff_inner_bound", ParameterRange{0.0, 50.0, 1, 0u}},
        {"falloff_percent", ParameterRange{0.0, 100.0, 1, 0u}},
        {"force_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"inverse_falloff", ParameterRange{0.0, 0.0, 1, 0u}},
        {"mask_constant", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_smoke", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_temperature", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"mask_velocity", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"pos", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"push_strength", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"range_smoke", ParameterRange{0.0, 300.0, 1, 0u}},
        {"range_temperature", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"repel_strength", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"show_mask", ParameterRange{0.0, 0.0, 1, 0u}, {}, Change::rendering},
        {"tether_shape", ParameterRange{0.0, 0.0, 1, 0u}},
        {"twist_strength", ParameterRange{-5.0, 5.0, 1, 0u}},
    };

    constexpr OutputDefinition force_vorticles_outputs[]{
        {"Force", Payload::force},
    };
    constexpr ParameterSpec force_vorticles_fields[]{
        {"advection", ParameterRange{0.0, 100.0, 1, 0u}},
        {"box_size", ParameterRange{0.0, 50.0, 1, 0u}},
        {"count", ParameterRange{1.0, 512.0, 1, 0u}},
        {"damping", ParameterRange{0.0, 100.0, 1, 0u}},
        {"force_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"invert_rotation_axis", ParameterRange{0.0, 0.0, 1, 0u}},
        {"line_length", ParameterRange{0.0, 50.0, 1, 0u}},
        {"max_life", ParameterRange{0.0, 10.0, 1, 0u}},
        {"max_push_velocity", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"max_size", ParameterRange{1.0, 100.0, 1, 0u}},
        {"max_velocity", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"min_life", ParameterRange{0.0, 10.0, 1, 0u}},
        {"min_push_velocity", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"min_size", ParameterRange{1.0, 100.0, 1, 0u}},
        {"min_velocity", ParameterRange{-5.0, 5.0, 1, 0u}},
        {"orientation_const", ParameterRange{-1.0, 1.0, 1, 0u}},
        {"position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"ramp", ParameterRange{0.1, 10.0, 1, 0u}},
        {"randomize_orientation", ParameterRange{0.0, 100.0, 1, 0u}},
        {"randomize_position", ParameterRange{0.0, 50.0, 1, 0u}},
        {"randomize_rotation_axis", ParameterRange{0.0, 0.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"seed", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"size_spreading", ParameterRange{0.0, 0.0, 1, 5u}},
        {"spawn_position_type", ParameterRange{0.0, 0.0, 1, 5u}},
        {"spawn_rotation_axis", ParameterRange{0.0, 0.0, 1, 3u}},
        {"spawn_rotation_type", ParameterRange{0.0, 0.0, 1, 4u}},
        {"sphere_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"spiral_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"spiral_pinching", ParameterRange{0.0, 100.0, 1, 0u}},
        {"spiral_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"spiral_revolutions", ParameterRange{0.0, 5.0, 1, 0u}},
        {"surface", ParameterRange{0.0, 0.0, 1, 0u}},
        {"show_mask", {}, {}, Change::rendering},
    };

    struct ForceNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, ParameterSet& set) {
            set.add("force_active", default_force_active);
            if (kind != Kind::force_vorticles) {
                set.add("mode", default_force_mode);
                set.defaults.back().choices = 3;
            }
            switch (kind) {
            case Kind::force_vorticles: set.append(default_vorticle_parameters); break;
            case Kind::force_point:
            case Kind::force_line:
            case Kind::force_noise:
            case Kind::force_toroidal:
                set.add("pos", default_force_position);
                if (kind != Kind::force_point) set.add("rotation", default_force_rotation);
                set.append(default_force_mask_parameters);
                if (kind == Kind::force_noise) {
                    set.append(default_noise_force_transform_parameters);
                } else {
                    if (kind != Kind::force_point) set.append(default_force_twist_parameters);
                    set.append(default_force_falloff_parameters);
                    if (kind == Kind::force_line) set.append(default_line_force_segment_parameters);
                    if (kind == Kind::force_toroidal) set.add("radius", default_toroidal_force_radius);
                }
                if (kind == Kind::force_noise) set.append(default_noise_force_parameters);
                else set.append(default_force_chaos_parameters);
                break;
            default: std::unreachable();
            }
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (!declared.label.empty()) return declared;
            if (key == "force_active") return {"Force activity", item.kind == Kind::force_vorticles ? "Main" : "General", {}, {}, 1, Widget::toggle};
            if (key == "mode") return {"Mode", "General", "Volume & Particles|Volume|Particles", {}, 1, Widget::choice};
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

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::force_point, "Force: Point", "Force", force_point_outputs, force_point_inputs, force_point_fields, Change::simulation, populate, layout},
            {Kind::force_line, "Force: Line", "Force", force_line_outputs, force_line_inputs, force_line_fields, Change::simulation, populate, layout},
            {Kind::force_noise, "Force: Noise", "Force", force_noise_outputs, force_noise_inputs, force_noise_fields, Change::simulation, populate, layout},
            {Kind::force_toroidal, "Force: Toroidal", "Force", force_toroidal_outputs, force_toroidal_inputs, force_toroidal_fields, Change::simulation, populate, layout},
            {Kind::force_vorticles, "Force: Vorticles", "Force", force_vorticles_outputs, {}, force_vorticles_fields, Change::simulation, populate, layout},
        };
    };
    constinit const std::span<const Definition> Definition::forces{ForceNodes::nodes};
}
