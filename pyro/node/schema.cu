/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#include "../solver/math.cuh"
#include "schema.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <numbers>
#include <string>
namespace node {
    void SceneCompiler::compile_primitive(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values) {
        auto read      = [&](std::string_view key) -> const Value& { return values[&item.parameter(key) - item.parameters.data()]; };
        auto number    = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))); };
        operation      = {};
        operation.type = std::get<int>(read("type"));
        auto position  = std::get<std::array<double, 3>>(read("pos"));
        operation.pos  = make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2]));
        auto angles    = std::get<std::array<double, 3>>(read("rotation"));
        for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
        operation.rot   = rotation_quaternion(angles);
        operation.scale = 1.f;
        switch (operation.type) {
        case 0: operation.params[0] = operation.params[2] = number("sphere_radius"); break;
        case 1:
        case 2:
        case 10:
            {
                auto size = std::get<std::array<double, 3>>(read(operation.type == 1 ? "box_size" : operation.type == 2 ? "rounded_box_size" : "ellipsoid_radius"));
                for (int i = 0; i < 3; ++i) operation.params[i] = static_cast<float>(size[i]);
                if (operation.type == 2) operation.params[3] = number("rounded_box_bevel");
                break;
            }
        case 3:
            operation.params[0] = number("capsule_radius");
            operation.params[1] = number("capsule_length");
            break;
        case 4:
            operation.params[0] = number("torus_outer_radius");
            operation.params[1] = number("torus_inner_radius");
            break;
        case 5:
            operation.params[0] = number("cylinder_radius");
            operation.params[1] = number("cylinder_height");
            break;
        case 6:
            operation.params[0] = number("rounded_cylinder_radius");
            operation.params[1] = number("rounded_cylinder_height");
            operation.params[3] = number("rounded_cylinder_bevel");
            break;
        case 7:
            operation.params[0] = number("tube_radius");
            operation.params[1] = number("tube_height");
            operation.params[2] = static_cast<float>(static_cast<int>(std::get<bool>(read("tube_cap_one"))) + 2 * static_cast<int>(std::get<bool>(read("tube_cap_two"))));
            operation.params[3] = number("tube_thickness");
            break;
        case 8:
            operation.params[0] = number("cone_radius_one");
            operation.params[1] = number("cone_radius_two");
            operation.params[2] = number("cone_height");
            break;
        case 9:
            operation.params[0] = number("rounded_cone_radius_one");
            operation.params[1] = number("rounded_cone_radius_two");
            operation.params[2] = number("rounded_cone_height");
            break;
        case 11: operation.params[0] = number("hemisphere_radius"); break;
        case 12:
            operation.params[0] = number("spiral_radius");
            operation.params[1] = number("spiral_revolutions");
            operation.params[2] = number("spiral_height");
            operation.params[3] = static_cast<float>(std::get<double>(read("spiral_pinching")) * .01);
            break;
        }
        operation.previous_rot   = operation.rot;
        operation.previous_pos   = operation.pos;
        operation.previous_scale = operation.scale;
    }
    void SceneCompiler::convert_shape_to_grid(pyro::DistanceOp& operation, std::array<float, 3> minimum, float voxel_size) {
        if (operation.type >= 100 && (operation.type < 110 || operation.type > 114)) return;
        operation.pos          = make_float3((operation.pos.x - minimum[0]) / voxel_size, (operation.pos.y - minimum[1]) / voxel_size, (operation.pos.z - minimum[2]) / voxel_size);
        operation.previous_pos = make_float3((operation.previous_pos.x - minimum[0]) / voxel_size, (operation.previous_pos.y - minimum[1]) / voxel_size, (operation.previous_pos.z - minimum[2]) / voxel_size);
        for (int i = 0; i < 4; ++i) {
            if (operation.type == 13 || operation.type == 14 || operation.type == 15 || operation.type == 17) continue;
            if (operation.type == 7 && i == 2) continue;
            if (operation.type == 12 && (i == 1 || i == 3)) continue;
            if (operation.type == 16 && i == 3) continue;
            operation.params[i] /= voxel_size;
        }
    }
    void SceneCompiler::compile_force(pyro::Force& force, const Node& item, std::span<const Value> values, double voxel_size) {
        auto read   = [&](std::string_view key) -> const Value& { return values[&item.parameter(key) - item.parameters.data()]; };
        auto number = [&](std::string_view key) { return std::get<double>(read(key)); };
        force       = {};
        force.type  = item.kind == Kind::force_point ? 0 : item.kind == Kind::force_line ? 1 : item.kind == Kind::force_noise ? 2 : 3;
        force.rot   = make_float4(0, 0, 0, 1);
        if (item.kind != Kind::force_point) {
            auto angles = std::get<std::array<double, 3>>(read("rotation"));
            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            force.rot = rotation_quaternion(angles);
        }
        auto position = std::get<std::array<double, 3>>(read("pos"));
        force.pos     = make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2]));
        if (item.kind == Kind::force_noise) {
            force.scale     = static_cast<float>(number("scale"));
            auto bias       = std::get<std::array<double, 3>>(read("bias"));
            auto seed       = static_cast<std::uint32_t>(static_cast<std::int64_t>(number("seed")));
            auto octaves    = static_cast<std::uint32_t>(static_cast<std::int64_t>(number("octaves")));
            force.params[0] = std::bit_cast<float>((octaves << 24) | ((seed * 0x60b7a437u) >> 16));
            force.params[1] = static_cast<float>(number("lacunarity"));
            force.params[2] = static_cast<float>(number("gain"));
            force.params[3] = static_cast<float>(number("amplitude"));
            for (int c = 0; c < 3; ++c) force.params[4 + c] = static_cast<float>(bias[c]);
            force.params[7]  = static_cast<float>(number("animation_speed"));
            force.curl_noise = std::get<bool>(read("curl_noise"));
        } else {
            force.scale = item.kind == Kind::force_point ? static_cast<float>(number("additional_pressure_rate") * .01) : static_cast<float>(number("additional_pressure_rate")) * .01f;
            if (item.kind == Kind::force_point) force.params[0] = static_cast<float>(number("repel_strength"));
            else {
                force.params[0] = static_cast<float>(number("push_strength"));
                force.params[1] = static_cast<float>(number("twist_strength"));
                force.params[2] = static_cast<float>(number("repel_strength"));
            }
            int falloff     = std::get<int>(read("falloff"));
            double exponent = falloff == 2 ? 2.0 : falloff == 3 ? 3.0 : falloff == 4 ? number("falloff_exponent") : 1.0;
            float remaining = falloff == 0 ? 1.f : static_cast<float>(1.0 - number("falloff_percent") * .01);
            bool inverse    = std::get<bool>(read("inverse_falloff"));
            force.params[3] = inverse ? remaining : 1.f;
            force.params[4] = inverse ? 1.f : remaining;
            force.params[5] = static_cast<float>(1.0 / exponent);
            force.params[6] = falloff == 0 ? 1.f : static_cast<float>(number("falloff_distance") / voxel_size);
            force.params[7] = falloff == 0 ? 0.f : static_cast<float>(number("falloff_inner_bound") / voxel_size);
            if (item.kind == Kind::force_line) force.params[8] = std::get<bool>(read("use_segment")) ? static_cast<float>(std::max(0.0, number("segment_length") / voxel_size)) : -1.f;
            if (item.kind == Kind::force_toroidal) force.params[8] = static_cast<float>(number("radius") / voxel_size);
        }
        if (item.kind != Kind::force_noise) {
            force.chaos_params[0] = static_cast<float>(voxel_size * (1.0 / std::max(.001, number("chaos_scale"))));
            force.chaos_params[1] = static_cast<float>(number("chaos_animation_speed"));
            force.chaos_params[2] = static_cast<float>(number("chaos_intensity") * .01);
            force.chaos_params[3] = static_cast<float>(number("chaos_seed"));
        }
        auto pack                 = [](double a, double b) { return static_cast<unsigned int>(__half_as_ushort(__float2half_rn(static_cast<float>(a)))) | (static_cast<unsigned int>(__half_as_ushort(__float2half_rn(static_cast<float>(b)))) << 16); };
        force.weighting_params[0] = pack(number("mask_smoke") * .01, number("mask_temperature") * .01);
        force.weighting_params[1] = pack(number("mask_velocity") * .01, number("mask_constant") * .01);
        auto smoke = std::get<std::array<double, 2>>(read("range_smoke")), temperature = std::get<std::array<double, 2>>(read("range_temperature"));
        force.weighting_params[2] = pack(smoke[0] * .04, smoke[1] * .04);
        force.weighting_params[3] = pack(temperature[0] * .00025, temperature[1] * .00025);
        force.should_display      = std::get<bool>(read("show_mask"));
    }
    void SceneCompiler::compile_noise_shape(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values) {
        auto number    = [&](std::string_view key) { return std::get<double>(values[&item.parameter(key) - item.parameters.data()]); };
        operation      = {};
        operation.type = 15;
        operation.rot = operation.previous_rot = make_float4(0, 0, 0, 1);
        operation.scale = operation.previous_scale = static_cast<float>(number("scale"));
        auto seed                                  = static_cast<std::uint32_t>(static_cast<std::int64_t>(number("seed")));
        auto octaves                               = static_cast<std::uint32_t>(static_cast<std::int64_t>(number("octaves")));
        operation.params[0]                        = std::bit_cast<float>((octaves << 24) | ((seed * 0x60b7a437u) >> 16));
        constexpr std::string_view keys[]{"lacunarity", "gain", "amplitude", "bias", "animation_speed"};
        for (int i = 0; i < 5; ++i) operation.params[1 + i] = static_cast<float>(number(keys[i]));
    }
    void SceneCompiler::compile_shape_operator(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values) {
        auto read     = [&](std::string_view key) -> const Value& { return values[&item.parameter(key) - item.parameters.data()]; };
        auto number   = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))); };
        int type      = std::get<int>(read("type"));
        operation     = {};
        operation.rot = operation.previous_rot = make_float4(0, 0, 0, 1);
        operation.scale = operation.previous_scale = 1.f;
        if (item.kind == Kind::modifier) {
            operation.type      = type + 100;
            operation.params[0] = number("thickness");
            operation.params[1] = number("frequency");
            operation.params[2] = number("amplitude");
            if (type == 2) operation.params[3] = number("offset");
            if (type == 3) {
                float thickness     = number("shell_thickness");
                int direction       = std::get<int>(read("shell_alignment"));
                operation.params[3] = .5f * thickness;
                operation.params[4] = direction == 0 ? thickness * -.5f : direction == 2 ? operation.params[3] : 0.f;
            }
        } else {
            operation.type      = type + 200;
            operation.params[0] = number(type == 6 ? "range" : "smoothness");
            operation.params[2] = number("amplitude");
            operation.params[3] = number(type == 7 ? "weight" : "bias");
        }
    }
    void SceneCompiler::compile_output(pyro::OutputConfig& output, const Node& item, std::span<const Value> values, double voxel_size, bool colored_smoke) {
        auto read                  = [&](std::string_view key) -> const Value& { return values[&item.parameter(key) - item.parameters.data()]; };
        auto number                = [&](std::string_view key) { return std::get<double>(read(key)); };
        output                     = {};
        output.colored_smoke_mode  = colored_smoke;
        output.volume_post_process = std::get<int>(read("volume_post_process"));
        output.border_mask_ramp    = static_cast<float>(number("border_mask_ramp"));
        constexpr std::string_view borders[]{"x_minus_border", "x_plus_border", "y_minus_border", "y_plus_border", "z_minus_border", "z_plus_border", "x_minus_width", "x_plus_width", "y_minus_width", "y_plus_width", "z_minus_width", "z_plus_width"};
        float* fields[]{&output.x_minus_border, &output.x_plus_border, &output.y_minus_border, &output.y_plus_border, &output.z_minus_border, &output.z_plus_border, &output.x_minus_width, &output.x_plus_width, &output.y_minus_width, &output.y_plus_width, &output.z_minus_width, &output.z_plus_width};
        for (int i = 0; i < 12; ++i) *fields[i] = static_cast<float>(number(borders[i]) * .01);
        output.motionblur_intensity = static_cast<float>(number("motionblur_intensity") * .01);
        output.dilate_softness      = static_cast<float>(number("dilate_softness") * .01);
        output.weight_box = output.weight_max = output.weight_gaussian = {};
        constexpr std::string_view channels[]{"smoke", "temperature", "fuel", "flames"};
        for (int c = 0; c < 4; ++c) {
            std::string channel(colored_smoke && c != 0 ? "colored_smoke" : channels[c]);
            int style = std::get<int>(read(channel + "_mb_style"));
            if (output.volume_post_process == 1 || c == 0) {
                pyro::component(output.weight_box, c)      = style == 1 ? 1.f : 0.f;
                pyro::component(output.weight_gaussian, c) = style == 2 ? 1.f : 0.f;
                pyro::component(output.weight_max, c)      = style == 3 ? 1.f : 0.f;
            }
            if (output.volume_post_process == 2) pyro::component(output.weight_sharpen, c) = -static_cast<float>(number("sharpen_" + channel + "_intensity") * .01);
            if (output.volume_post_process == 3) pyro::component(output.weight_dilate, c) = static_cast<float>(number("dilate_" + channel) * .01);
        }
        for (int slot = 0; slot < 4; ++slot) {
            std::string prefix = "modulations." + std::to_string(slot) + ".";
            if (!std::get<bool>(read(prefix + "active"))) continue;
            int index  = output.modulation_count++;
            int source = std::get<int>(read(prefix + "source_combustion"));
            int mask   = std::get<int>(read(prefix + "mask_source"));
            int target = std::get<int>(read(prefix + "target_combustion")) + std::get<int>(read(prefix + "operator_combustion")) * 10;
            if (colored_smoke && ((mask < 12 && ((0xe1c >> mask) & 1)) || (source < 11 && ((0x70e >> source) & 1)) || static_cast<unsigned int>(target - 1) < 5 || (source < 46 && ((0x3e0f83e0f800ull >> source) & 1)))) target = 1000;
            pyro::component(output.modulation_source_combustion, index) = source;
            pyro::component(output.modulation_mask_source, index)       = mask;
            pyro::component(output.modulation_target_combustion, index) = target;
            constexpr std::string_view ranges[]{"source_range", "target_range", "mask_source_range", "mask_target_range"};
            float4* minima[]{&output.modulation_source_min, &output.modulation_min_intensity, &output.modulation_mask_min, &output.modulation_target_mask_min};
            float4* maxima[]{&output.modulation_source_max, &output.modulation_max_intensity, &output.modulation_mask_max, &output.modulation_target_mask_max};
            for (int i = 0; i < 4; ++i) {
                auto range                         = std::get<std::array<double, 2>>(read(prefix + std::string(ranges[i])));
                pyro::component(*minima[i], index) = static_cast<float>(range[0] * .01);
                pyro::component(*maxima[i], index) = static_cast<float>(range[1] * .01);
            }
            auto position                                                = std::get<std::array<double, 3>>(read(prefix + "noise_position"));
            output.modulation_noise_position[index]                      = make_float4(static_cast<float>(position[0] / voxel_size), static_cast<float>(position[1] / voxel_size), static_cast<float>(position[2] / voxel_size), 0);
            pyro::component(output.modulation_noise_size, index)         = 1.f / static_cast<float>(number(prefix + "noise_size"));
            pyro::component(output.modulation_noise_adv, index)          = 0.f;
            pyro::component(output.modulation_noise_speed, index)        = static_cast<float>(number(prefix + "noise_speed"));
            pyro::component(output.modulation_noise_octaves, index)      = static_cast<int>(std::round(number(prefix + "noise_octaves")));
            pyro::component(output.modulation_noise_seed, index)         = static_cast<int>(std::round(number(prefix + "noise_seed")));
            pyro::component(output.modulation_noise_lacunarity, index)   = static_cast<float>(number(prefix + "noise_lacunarity"));
            pyro::component(output.modulation_noise_gain, index)         = static_cast<float>(number(prefix + "noise_gain"));
            pyro::component(output.modulation_constant_amplitude, index) = static_cast<float>(number(prefix + "constant_amplitude"));
            pyro::component(output.modulation_per_octave_ramp, index)    = index * 3;
            pyro::component(output.modulation_source_ramp, index)        = index * 3 + 1;
            pyro::component(output.modulation_mask_ramp, index)          = index * 3 + 2;
        }
    }
    pyro::ParticleSource SceneCompiler::compile_particle_source(const Node& item, std::span<const Value> values, const Transform& transform, const Node* shape, std::span<const Value> shape_values, const Transform& shape_transform, unsigned int shape_count) {
        auto read   = [&](std::string_view key) -> const Value& { return values[&item.parameter(key) - item.parameters.data()]; };
        auto number = [&](std::string_view key) { return std::get<double>(read(key)); };
        auto real   = [&](std::string_view key) { return static_cast<float>(number(key)); };
        auto flag   = [&](std::string_view key) { return std::get<bool>(read(key)); };
        auto choice = [&](std::string_view key) { return std::get<int>(read(key)); };
        auto vector = [&](std::string_view key) {
            auto v = std::get<std::array<double, 3>>(read(key));
            return make_float3(static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2]));
        };
        auto color = [&](std::string_view key) {
            auto v = std::get<std::array<double, 4>>(read(key));
            return make_float4(static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2]), static_cast<float>(v[3]));
        };
        pyro::ParticleSource result;
        result.rate       = static_cast<float>(number("part_emission_rate") * (1.0 / shape_count));
        result.burst_size = static_cast<float>(number("part_emission_burst_size") * (1.0 / shape_count));
        result.active     = flag("part_emitter_active");
        result.burst      = flag("part_emitter_burst");
        auto& spawn       = result.spawn;
        auto angles       = transform.rotation;
        for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
        spawn.spawn_rotation = rotation_quaternion(angles);
        spawn.spawn_position = make_float3(static_cast<float>(transform.position[0]), static_cast<float>(transform.position[1]), static_cast<float>(transform.position[2]));
        if (shape) {
            auto shape_read   = [&](std::string_view key) -> const Value& { return shape_values[&shape->parameter(key) - shape->parameters.data()]; };
            auto shape_real   = [&](std::string_view key) { return static_cast<float>(std::get<double>(shape_read(key))); };
            auto shape_vector = [&](std::string_view key) {
                auto v = std::get<std::array<double, 3>>(shape_read(key));
                return make_float3(static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2]));
            };
            constexpr int types[]{2, 1, 10, 12, 7, 5, 13, 11, 14, 15, 3, 4, 6};
            int type            = std::get<int>(shape_read("type"));
            spawn.emission_type = types[type];
            switch (type) {
            case 0: spawn.emission_sphere_radius = shape_real("sphere_radius"); break;
            case 1:
                {
                    auto v                  = shape_vector("box_size");
                    spawn.emission_box_size = make_float3(v.x * .5f, v.y * .5f, v.z * .5f);
                    break;
                }
            case 2:
                {
                    auto v                   = shape_vector("rounded_box_size");
                    spawn.emission_box_size  = make_float3(v.x * .5f, v.y * .5f, v.z * .5f);
                    spawn.emission_box_bevel = shape_real("rounded_box_bevel") * .5f;
                    break;
                }
            case 3: spawn.emission_box_size = make_float3(shape_real("capsule_radius"), shape_real("capsule_length"), 0); break;
            case 4:
                spawn.emission_torus_minor_radius = shape_real("torus_inner_radius");
                spawn.emission_torus_major_radius = shape_real("torus_outer_radius");
                break;
            case 5:
                spawn.emission_cylinder_radius = shape_real("cylinder_radius");
                {
                    double height                  = std::get<double>(shape_read("cylinder_height"));
                    spawn.emission_cylinder_height = static_cast<float>(height + height);
                }
                break;
            case 6: spawn.emission_box_size = make_float3(shape_real("rounded_cylinder_radius"), shape_real("rounded_cylinder_height"), shape_real("rounded_cylinder_bevel")); break;
            case 7:
                spawn.emission_cylinder_radius = shape_real("tube_radius");
                {
                    double height                  = std::get<double>(shape_read("tube_height"));
                    spawn.emission_cylinder_height = static_cast<float>(height + height);
                }
                spawn.emission_tube_thickness = shape_real("tube_thickness");
                break;
            case 8: spawn.emission_box_size = make_float3(shape_real("cone_radius_one"), shape_real("cone_radius_two"), shape_real("cone_height")); break;
            case 9: spawn.emission_box_size = make_float3(shape_real("rounded_cone_radius_one"), shape_real("rounded_cone_radius_two"), shape_real("rounded_cone_height")); break;
            case 10:
                {
                    auto v                        = shape_vector("ellipsoid_radius");
                    spawn.emission_ellipsoid_size = v;
                    break;
                }
            case 11: spawn.emission_sphere_radius = shape_real("hemisphere_radius"); break;
            case 12:
                spawn.emission_spiral_radius      = shape_real("spiral_radius");
                spawn.emission_spiral_revolutions = shape_real("spiral_revolutions");
                spawn.emission_spiral_height      = shape_real("spiral_height");
                spawn.emission_spiral_pinching    = shape_real("spiral_pinching") * .01f;
                break;
            }
            auto offset          = rotate_position(make_float3(static_cast<float>(shape_transform.position[0]), static_cast<float>(shape_transform.position[1]), static_cast<float>(shape_transform.position[2])), spawn.spawn_rotation);
            spawn.spawn_position = make_float3(offset.x + spawn.spawn_position.x, offset.y + spawn.spawn_position.y, offset.z + spawn.spawn_position.z);
            auto shape_angles    = shape_transform.rotation;
            for (auto& angle : shape_angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            spawn.spawn_rotation = quaternion_product(spawn.spawn_rotation, rotation_quaternion(shape_angles));
            if (!std::get<bool>(shape_read("shape_active"))) result.rate = result.burst_size = 0.f;
        } else spawn.spawn_rotation = make_float4(0, 0, 0, 0);
        spawn.emission_style               = choice("part_emission_style");
        spawn.emission_cond                = choice("part_emission_cond");
        spawn.reference_velocity           = real("part_emission_velocity_ref");
        spawn.entangled_count              = static_cast<int>(std::round(number("part_style_entangled_count")));
        spawn.clumped_count                = static_cast<int>(std::round(number("part_style_clumped_count")));
        spawn.clumped_size                 = real("part_style_clumped_size") * .01f;
        spawn.emission_surface             = flag("part_emission_surface");
        spawn.emission_jitter              = real("part_emission_jitter");
        spawn.emit_frozen                  = flag("part_emission_frozen");
        spawn.part_initial_velocity_type   = choice("part_initial_velocity_type");
        spawn.part_cone_direction          = vector("part_cone_direction");
        spawn.part_cone_inherited          = flag("part_cone_inherited");
        spawn.pos_force_offset             = vector("pos_force_offset");
        spawn.part_min_speed               = vector("part_min_speed");
        spawn.part_max_speed               = vector("part_max_speed");
        spawn.part_extreme_speed           = flag("part_extreme_speed");
        spawn.part_cone_spread             = static_cast<float>((number("part_cone_spread") * std::numbers::pi) / 180.0);
        spawn.part_cone_filled             = static_cast<float>(number("part_cone_filled") * .01);
        spawn.part_cone_rounding           = static_cast<float>(number("part_cone_rounding") * .01);
        auto emit_limits                   = std::get<std::array<double, 2>>(read("part_emit_limits"));
        spawn.part_emit_min                = static_cast<float>(emit_limits[0]);
        spawn.part_emit_max                = static_cast<float>(emit_limits[1]);
        spawn.part_speed_scale             = real("part_speed_scale");
        spawn.part_inject_smoke            = static_cast<float>(number("part_inject_smoke") * .01);
        spawn.part_inject_flames           = static_cast<float>(number("part_inject_flames") * .01);
        spawn.part_inject_fuel             = static_cast<float>(number("part_inject_fuel") * .01);
        spawn.part_inject_velocity         = static_cast<float>(number("part_inject_velocity") * .01);
        spawn.inject_components            = flag("part_injection");
        spawn.particles_velocity_transfer  = static_cast<float>(number("particles_velocity_transfer") * .01);
        spawn.particles_force_rnd_coherent = static_cast<float>(number("particles_force_rnd_coherent") * .01);
        auto midpoint                      = [&](std::string_view key, float& mean, float& randomization, float minimum) {
            auto range = std::get<std::array<double, 2>>(read(key));
            float low = static_cast<float>(range[0]), high = static_cast<float>(range[1]);
            if (key == "particles_physics_limits") {
                low  = static_cast<float>(1.0 - range[1] * .01);
                high = static_cast<float>(1.0 - range[0] * .01);
            }
            mean = (low + high) * .5f;
            if (mean <= 0.f) mean = minimum;
            randomization = ((high - low) * .5f) / mean;
        };
        midpoint("particles_size_limits", spawn.particles_size, spawn.particles_size_rnd, .0001f);
        midpoint("particles_mass_limits", spawn.particles_mass, spawn.particles_mass_rnd, .0001f);
        midpoint("particles_physics_limits", spawn.particles_physics, spawn.particles_physics_rnd, .0001f);
        midpoint("particles_lifetime_limits", spawn.particles_lifetime, spawn.particles_lifetime_rnd, 1.f / 60.f);
        spawn.particles_initial_color            = color("particles_initial_color");
        spawn.particles_alpha                    = real("particles_alpha") * .01f;
        spawn.particles_initial_color_type       = choice("particles_initial_color_type");
        spawn.particles_initial_temperature_type = choice("particles_initial_temperature_type");
        auto temperature                         = std::get<std::array<double, 2>>(read("part_inject_temperature"));
        spawn.part_inject_temperature_min        = static_cast<float>(temperature[0]);
        spawn.part_inject_temperature_max        = static_cast<float>(temperature[1]);
        if (!spawn.particles_initial_temperature_type) spawn.part_inject_temperature_min = spawn.part_inject_temperature_max = real("part_uniform_temperature");
        spawn.particles_time_rnd                   = real("particles_time_rnd") * .01f;
        spawn.particles_max_speed                  = real("particles_max_speed");
        spawn.particles_inv_cycle_duration         = 1.f / real("particles_cycle_duration");
        spawn.particles_inv_noise_frequency        = 1.f / real("particles_noise_frequency");
        spawn.particles_noise_speed                = real("particles_noise_speed");
        spawn.particles_fading_probability         = real("particles_fading_probability") * .01f;
        auto bounce                                = std::get<std::array<double, 2>>(read("particles_bounciness_limits"));
        spawn.particles_bounciness_min             = static_cast<float>(bounce[0] * .01);
        spawn.particles_bounciness_max             = static_cast<float>(bounce[1] * .01);
        auto friction                              = std::get<std::array<double, 2>>(read("particles_friction_limits"));
        spawn.particles_friction_min               = static_cast<float>(friction[0] * .01);
        spawn.particles_friction_max               = static_cast<float>(friction[1] * .01);
        spawn.particles_occlusion                  = real("particles_occlusion");
        spawn.emitter_seed                         = static_cast<int>(number("seed"));
        auto& physics                              = result.physics;
        physics.fading_rate                        = real("particles_fading_rate") * .01f;
        physics.velocity_scale                     = real("particles_velocity_scale") * .01f;
        physics.alpha_att                          = real("particles_alpha_att") * .01f;
        physics.particles_occlusion                = real("particles_occlusion") * .01f;
        physics.roundness                          = real("particles_roundness") * .01f + 1.f;
        int render_type                            = choice("particles_render_type");
        physics.blur_type                          = render_type < 2 ? 0 : choice("particles_blur_type") + 1;
        physics.velocity_limit                     = real("particles_velocity_limit");
        physics.sharpness                          = real("particles_sharpness") * .01f;
        physics.fixed_size                         = render_type == 1 || render_type == 3 ? 1.f : 0.f;
        physics.particles_color_filter_type        = choice("particles_color_filter_type");
        physics.part_smoke_fading_rate             = real("part_smoke_fading_rate") * .01f;
        physics.part_flames_fading_rate            = real("part_flames_fading_rate") * .01f;
        physics.part_temperature_fading_rate       = real("part_temperature_fading_rate") * .01f;
        physics.part_fuel_fading_rate              = real("part_fuel_fading_rate") * .01f;
        physics.part_velocity_fading_rate          = real("part_velocity_fading_rate") * .01f;
        physics.part_bounce_randomization          = real("part_bounce_randomization") * .01f;
        physics.part_tightness                     = real("part_tightness") * .01f;
        physics.particles_modulation_color         = color("particles_modulation_color");
        physics.part_display_scale                 = static_cast<float>(number("part_display_scale") * .01);
        physics.part_gravity_intensity             = real("part_gravity_intensity");
        physics.part_velocity_damping              = real("part_velocity_damping") * .01f;
        physics.color_att                          = real("particles_color_att") * .01f;
        physics.part_colliders_repulsion_distance  = real("part_colliders_repulsion_distance");
        physics.part_colliders_repulsion_intensity = static_cast<float>(number("part_colliders_repulsion_intensity") * .01);
        physics.part_blend_type                    = choice("part_blend_type");
        physics.flags                              = (flag("part_render") ? 1 : 0) | (flag("part_inject_light") && choice("part_type") == 1 ? 2 : 0) | (flag("part_inject_occlusion") && choice("part_type") == 0 ? 4 : 0) | (flag("part_injection") ? 8 : 0) | (choice("part_type") == 0 ? 32 : 64) | (flag("part_pause_until_unfreeze") ? 256 : 0) | (flag("part_unfreeze_with_collision") ? 512 : 0) | (flag("part_unfreeze_with_mask") ? 1024 : 0);
        physics.part_bound_type                    = choice("part_bound_type");
        physics.part_ground_type                   = choice("part_ground_type");
        physics.particles_color_boost              = real("particles_color_boost") * .01f;
        physics.seed                               = spawn.emitter_seed;
        physics.part_unfreeze_min_simulation_force = real("part_unfreeze_min_simulation_force");
        physics.part_unfreeze_min_particles_force  = real("part_unfreeze_min_particles_force");
        if (physics.particles_color_filter_type >= 1 && physics.particles_color_filter_type <= 3) {
            constexpr std::string_view limits[]{"particles_filter_life_limits", "particles_filter_size_limits", "particles_filter_speed_limits"};
            auto range                   = std::get<std::array<double, 2>>(read(limits[physics.particles_color_filter_type - 1]));
            physics.particles_filter_min = static_cast<float>(range[flag("particles_color_filter_flip") ? 1 : 0]);
            physics.particles_filter_max = static_cast<float>(range[flag("particles_color_filter_flip") ? 0 : 1]);
        }
        return result;
    }
}
