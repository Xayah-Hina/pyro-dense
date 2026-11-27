/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "graph/graph.hpp"
#include "physics_bindings.hpp"

namespace node {
    // ============================================================================
    // Shape Defaults
    // ============================================================================
    constexpr std::pair<std::string_view, Value> default_shape_parameters[]{
        {"position", std::array<double, 3>{0, 0, 0}},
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

    constexpr OutputDefinition shape_outputs[]{
        {"Shape", Payload::shape},
    };
    constexpr ParameterSpec shape_fields[]{
        {"box_size", ParameterRange{0.0, 50.0, 1, 0u}},
        {"capsule_length", ParameterRange{0.0, 50.0, 1, 0u}},
        {"capsule_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"cone_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"cone_radius_one", ParameterRange{0.0, 50.0, 1, 0u}},
        {"cone_radius_two", ParameterRange{0.0, 50.0, 1, 0u}},
        {"cylinder_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"cylinder_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"ellipsoid_radius", ParameterRange{0.001, 50.0, 1, 0u}},
        {"hemisphere_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"rounded_box_bevel", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_box_size", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_cone_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_cone_radius_one", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_cone_radius_two", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_cylinder_bevel", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_cylinder_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"rounded_cylinder_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"shape_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"sphere_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"sphere_trace", ParameterRange{0.0, 0.0, 1, 0u}},
        {"spiral_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"spiral_pinching", ParameterRange{0.0, 100.0, 1, 0u}},
        {"spiral_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"spiral_revolutions", ParameterRange{0.0, 5.0, 1, 0u}},
        {"torus_inner_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"torus_outer_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"tube_cap_one", ParameterRange{0.0, 0.0, 1, 0u}},
        {"tube_cap_two", ParameterRange{0.0, 0.0, 1, 0u}},
        {"tube_height", ParameterRange{0.0, 50.0, 1, 0u}},
        {"tube_radius", ParameterRange{0.0, 50.0, 1, 0u}},
        {"tube_thickness", ParameterRange{0.001, 5.0, 1, 0u}},
        {"type", ParameterRange{0.0, 0.0, 1, 13u}},
    };

    constexpr OutputDefinition modifier_outputs[]{
        {"Shape", Payload::shape},
    };
    constexpr PortDefinition modifier_inputs[]{
        {Port::shapes, "Shape", Payload::shape, false, true},
    };
    constexpr ParameterSpec modifier_fields[]{
        {"amplitude", ParameterRange{-10.0, 10.0, 1, 0u}},
        {"frequency", ParameterRange{0.0, 250.0, 1, 0u}},
        {"offset", ParameterRange{-20.0, 20.0, 1, 0u}},
        {"shape_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"shell_alignment", ParameterRange{0.0, 0.0, 1, 3u}},
        {"shell_thickness", ParameterRange{0.0, 20.0, 1, 0u}},
        {"thickness", ParameterRange{0.0, 20.0, 1, 0u}},
        {"type", ParameterRange{0.0, 0.0, 1, 4u}},
    };

    constexpr OutputDefinition blend_outputs[]{
        {"Shape", Payload::shape},
    };
    constexpr PortDefinition blend_inputs[]{
        {Port::first, "First", Payload::shape, false, true},
        {Port::second, "Second", Payload::shape, false, true},
    };
    constexpr ParameterSpec blend_fields[]{
        {"amplitude", ParameterRange{0.0, 10.0, 1, 0u}},
        {"bias", ParameterRange{-2.0, 2.0, 1, 0u}},
        {"range", ParameterRange{0.01, 2.0, 1, 0u}},
        {"shape_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"smoothness", ParameterRange{0.01, 10.0, 1, 0u}},
        {"type", ParameterRange{0.0, 0.0, 1, 8u}},
        {"weight", ParameterRange{0.0, 1.0, 1, 0u}},
    };

    constexpr OutputDefinition shape_noise_outputs[]{
        {"Shape", Payload::shape},
    };
    constexpr ParameterSpec shape_noise_fields[]{
        {"amplitude", ParameterRange{0.0, 10.0, 1, 0u}},
        {"animation_speed", ParameterRange{-2.0, 2.0, 1, 0u}},
        {"bias", ParameterRange{-10.0, 10.0, 1, 0u}},
        {"gain", ParameterRange{0.0, 2.0, 1, 0u}},
        {"lacunarity", ParameterRange{0.0, 10.0, 1, 0u}},
        {"octaves", ParameterRange{1.0, 8.0, 1, 0u}},
        {"scale", ParameterRange{0.0, 100.0, 1, 0u}},
        {"seed", ParameterRange{0.0, 65536.0, 1, 0u}},
        {"shape_active", ParameterRange{0.0, 0.0, 1, 0u}},
    };

    constexpr OutputDefinition shape_transform_outputs[]{
        {"Shape", Payload::shape},
    };
    constexpr PortDefinition shape_transform_inputs[]{
        {Port::shapes, "Shapes", Payload::shape, true, true},
    };
    constexpr ParameterSpec shape_transform_fields[]{
        {"position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"shape_active", ParameterRange{0.0, 0.0, 1, 0u}},
    };

    constexpr OutputDefinition shape_burst_outputs[]{
        {"Shape", Payload::shape},
    };
    constexpr ParameterSpec shape_burst_fields[]{
        {"burst_duration", ParameterRange{0.0, 10.0, 2, 0u}},
        {"distribution", ParameterRange{0.0, 0.0, 1, 6u}},
        {"element_count", ParameterRange{1.0, 20.0, 1, 0u}},
        {"emission", ParameterRange{0.0, 0.0, 1, 2u}},
        {"expansion_duration", ParameterRange{0.01, 2.0, 2, 0u}},
        {"expansion_range", ParameterRange{0.0, 250.0, 1, 0u}},
        {"initial_radius", ParameterRange{0.05, 10.0, 1, 0u}},
        {"interval", ParameterRange{0.0, 10.0, 2, 0u}},
        {"position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"relative_thickness", ParameterRange{0.0, 0.0, 1, 0u}},
        {"relative_width", ParameterRange{0.0, 0.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"rotation_randomness", ParameterRange{0.0, 180.0, 1, 0u}},
        {"seed", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"shape", ParameterRange{0.0, 0.0, 1, 5u}},
        {"shape_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"shape_rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"size_distribution", ParameterRange{0.0, 0.0, 1, 10u}},
        {"thickness", ParameterRange{0.0, 10.0, 1, 0u}},
        {"thickness_percent", ParameterRange{0.0, 100.0, 1, 0u}},
        {"trigger", ParameterRange{0.0, 0.0, 1, 0u}},
        {"trigger_order", ParameterRange{0.0, 0.0, 1, 11u}},
        {"velocity_injection", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"width", ParameterRange{0.0, 10.0, 1, 0u}},
        {"width_percent", ParameterRange{0.0, 100.0, 1, 0u}},
    };

    struct ShapeNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, NodeDefaults& set) {
            set.add("shape_active", true);
            switch (kind) {
            case Kind::shape_burst:
                {
                    set.add_curve("growth", 0, 1);
                    BurstConfig value{};
                    PhysicsBindings::bind_parameters(value, [&](std::string_view key, const auto& field) { set.add(key, PhysicsBindings::native_value(field)); });
                    break;
                }
            case Kind::shape: set.append(default_shape_parameters); break;
            case Kind::shape_noise: set.append(default_shape_noise_parameters); break;
            case Kind::modifier: set.append(default_modifier_parameters); break;
            case Kind::blend: set.append(default_blend_parameters); break;
            case Kind::shape_transform:
                set.add("position", std::array<double, 3>{});
                set.add("rotation", std::array<double, 3>{});
                break;
            default: std::unreachable();
            }
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (!declared.label.empty()) return declared;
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
            return {};
        }
        static ParameterLayout curve(const Node&, std::size_t) { return {"Remapping Curve", "Shapes"}; }

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::shape, "Shape: Primitive", "Shape", shape_outputs, {}, shape_fields, Change::simulation, populate, layout},
            {Kind::modifier, "Shape: Modifier", "Shape", modifier_outputs, modifier_inputs, modifier_fields, Change::simulation, populate, layout},
            {Kind::blend, "Shape: Blend", "Shape", blend_outputs, blend_inputs, blend_fields, Change::simulation, populate, layout},
            {Kind::shape_noise, "Shape: Noise", "Shape", shape_noise_outputs, {}, shape_noise_fields, Change::simulation, populate, layout},
            {Kind::shape_transform, "Shape: Transform", "Shape", shape_transform_outputs, shape_transform_inputs, shape_transform_fields, Change::simulation, populate, layout},
            {Kind::shape_burst, "Shape: Burst", "Shape", shape_burst_outputs, {}, shape_burst_fields, Change::simulation, populate, layout, curve},
        };
    };
    constinit const std::span<const Definition> Definition::shapes{ShapeNodes::nodes};
}
