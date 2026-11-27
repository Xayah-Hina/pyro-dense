/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "graph/definitions/physics_bindings.hpp"
#include "shape_inputs.cuh"
#include "transform.cuh"
#include <algorithm>
#include <bit>
#include <cmath>

namespace headless {
    void ShapeInputs::prepare(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, const Domain& domain, bool advancing, double time, bool changed, std::vector<pyro::Particle>& destination) {
        current.clear();
        moving           = false;
        float voxel_size = static_cast<float>(domain.voxel_size);
        float3 minimum   = make_float3(static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2]));
        float3 maximum   = make_float3(minimum.x + domain.size[0] * voxel_size, minimum.y + domain.size[1] * voxel_size, minimum.z + domain.size[2] * voxel_size);
        destination.clear();
        std::erase_if(particles, [&](const auto& state) { return std::ranges::none_of(graph.nodes, [&](const auto& item) { return item.kind == node::Kind::shape_particles && item.id == state.id; }); });
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            if (item.kind != node::Kind::shape_particles) continue;
            auto state = std::ranges::find(particles, item.id, &ShapeParticlesState::id);
            if (state == particles.end()) state = particles.emplace(particles.end(), ShapeParticlesState{item.id});
            auto config = ShapeParticlesConfig::from_node(item, values.parameters[index], values.evaluate_transform(graph, index));
            if (advancing) state->advance(config, time, static_cast<float>(domain.timestep), minimum, maximum);
            if (plan.simulation_nodes[index]) {
                for (std::size_t i = 0; i < config.curve_modes.size(); ++i) {
                    if (!changed && state->curve_modes[i] == config.curve_modes[i]) continue;
                    state->curves[i]      = item.curves[i].bake(config.curve_modes[i]);
                    state->curve_modes[i] = config.curve_modes[i];
                }
            }
            state->append(config, voxel_size, make_float3(-minimum.x, -minimum.y, -minimum.z), destination);
        }
    }
    void ShapeInputs::apply_feedback(const node::Graph& graph, const node::Evaluation& values, const Domain& domain, std::span<const pyro::ShapeParticleFeedback> feedback) {
        for (auto& state : particles) {
            auto index       = graph.node_index(state.id);
            const auto& item = graph.nodes[index];
            if (!item.enabled || !std::get<bool>(values.parameters[index][item.parameter_index("shape_active")])) continue;
            state.apply_feedback(feedback.subspan(state.offset, state.particles.size()), static_cast<float>(domain.voxel_size), domain.minimum);
        }
    }
    void ShapeInputs::commit_pose() { previous = current; }
    std::pair<int, int> ShapeInputs::append(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, const Domain& domain, double time, bool preview_bursts, std::size_t target, std::vector<pyro::DistanceOp>& destination) {
        const float voxel_size = static_cast<float>(domain.voxel_size);

        // ============================================================================
        // Append Connected Shapes in Grid Coordinates
        // ============================================================================
        std::size_t first = destination.size();
        bool has_shape    = false;
        Pose parent, previous_parent;
        bool parent_animated = false;
        const auto& item     = graph.nodes[target];
        bool tethered_force  = node::Definition::for_kind(item.kind).outputs.front().payload == node::Payload::force && std::get<bool>(values.parameters[target][item.parameter_index("tether_shape")]);
        if (item.kind == node::Kind::emitter || item.kind == node::Kind::collider || tethered_force) {
            parent          = Pose::from_transform(values.evaluate_transform(graph, target));
            previous_parent = parent;
            auto transform  = std::ranges::find(values.transforms, item.id, &node::TransformState::id);
            if (transform != values.transforms.end()) {
                parent_animated          = transform->position_animated || transform->rotation_animated;
                const auto previous_pose = Pose::from_transform(transform->previous);
                if (transform->position_animated) previous_parent.position = previous_pose.position;
                if (transform->rotation_animated) previous_parent.rotation = previous_pose.rotation;
            }
        }
        for (const auto& edge : plan.incoming[target]) {
            if (edge.is_parameter || edge.port != node::Port::shapes) continue;
            const auto before = destination.size();
            append_shape(graph, plan, values, domain, time, preview_bursts, edge.source, edge.output, parent, previous_parent, parent_animated, item.id, destination);
            if (destination.size() == before) continue;
            if (has_shape) destination.push_back({.type = 200});
            has_shape = true;
        }
        const std::array minimum{static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2])};
        for (std::size_t i = first; i < destination.size(); ++i) {
            auto& operation = destination[i];
            if (operation.type >= 100 && (operation.type < 110 || operation.type > 114)) continue;
            operation.pos          = make_float3((operation.pos.x - minimum[0]) / voxel_size, (operation.pos.y - minimum[1]) / voxel_size, (operation.pos.z - minimum[2]) / voxel_size);
            operation.previous_pos = make_float3((operation.previous_pos.x - minimum[0]) / voxel_size, (operation.previous_pos.y - minimum[1]) / voxel_size, (operation.previous_pos.z - minimum[2]) / voxel_size);
            for (int channel = 0; channel < 4; ++channel) {
                if (operation.type == 13 || operation.type == 14 || operation.type == 15 || operation.type == 17) continue;
                if (operation.type == 7 && channel == 2) continue;
                if (operation.type == 12 && (channel == 1 || channel == 3)) continue;
                if (operation.type == 0 && channel == 1) continue;
                operation.params[channel] /= voxel_size;
            }
        }
        return {static_cast<int>(first), static_cast<int>(destination.size() - first)};
    }

    void ShapeInputs::append_shape(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, const Domain& domain, double time, bool preview_bursts, std::size_t index, std::size_t output, Pose parent, Pose previous_parent, bool parent_animated, std::uint64_t instance, std::vector<pyro::DistanceOp>& destination) {
        const float fps = static_cast<float>(1.0 / domain.timestep);

        // ============================================================================
        // Build Shape Operations and Track Motion
        // ============================================================================
        const auto& item = graph.nodes[index];
        bool active      = item.enabled && std::get<bool>(values.parameters[index][item.parameter_index("shape_active")]);
        if (!active && (item.kind == node::Kind::shape || item.kind == node::Kind::shape_noise || item.kind == node::Kind::shape_transform || item.kind == node::Kind::shape_burst)) return;
        instance = (instance * 1099511628211ull) ^ item.id;
        if (item.kind == node::Kind::shape_transform && active) {
            const auto local = Pose::from_transform(values.evaluate_transform(graph, index));
            parent           = parent.compose(local);
            previous_parent  = previous_parent.compose(local);
        }
        int operands = 0;
        for (node::Port input : {node::Port::first, node::Port::second, node::Port::shapes}) {
            if (!active && item.kind == node::Kind::blend && input != node::Port::first) continue;
            for (const auto& edge : plan.incoming[index]) {
                if (edge.is_parameter || edge.port != input) continue;
                const auto first = destination.size();
                append_shape(graph, plan, values, domain, time, preview_bursts, edge.source, edge.output, parent, previous_parent, parent_animated, instance, destination);
                if (destination.size() == first) continue;
                ++operands;
                if (item.kind == node::Kind::shape_transform && operands > 1) destination.push_back({.type = 200});
            }
        }
        if (!active) return;

        // ============================================================================
        // Emit Particle and Burst Shapes
        // ============================================================================
        if (item.kind == node::Kind::shape_particles) {
            auto state = std::ranges::find(particles, item.id, &ShapeParticlesState::id);
            if (state->particles.empty()) return;
            auto read = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            pyro::DistanceOp operation{};
            const auto pose        = parent.compose(Pose::from_transform(values.evaluate_transform(graph, index)));
            operation.pos          = pose.position;
            operation.rot          = pose.rotation;
            operation.previous_pos = operation.pos;
            operation.previous_rot = operation.rot;
            operation.scale = operation.previous_scale = 1;
            auto before                                = std::ranges::find(previous, instance, &ShapeState::id);
            if (before != previous.end()) {
                operation.previous_pos = before->value.pos;
                operation.previous_rot = before->value.rot;
            }
            if (std::ranges::find(current, instance, &ShapeState::id) == current.end()) current.push_back({instance, operation, 0});
            operation.type           = output == 0 ? std::get<bool>(read("capsules")) ? 14 : 13 : 17;
            operation.params[0]      = fps;
            operation.params[5]      = static_cast<float>(std::get<double>(read("force_pc")) * .01);
            operation.params[6]      = static_cast<float>(std::get<double>(read("capsules_stretching")) * .01);
            operation.particles_info = static_cast<int>((state->offset << 16) | state->particles.size());
            destination.push_back(operation);
            return;
        }
        if (item.kind == node::Kind::shape_burst) {
            node::BurstConfig config;
            node::PhysicsBindings::bind_parameters(config, [&](std::string_view key, auto& value) {
                auto p = item.parameter_index(key);
                node::PhysicsBindings::assign_native(value, values.parameters[index][p]);
            });
            auto transform  = values.evaluate_transform(graph, index);
            config.position = transform.position;
            config.rotation = transform.rotation;
            auto growth     = item.curves[0].samples();
            auto state      = std::ranges::find(bursts, item.id, &std::pair<std::uint64_t, BurstState>::first);
            if (state == bursts.end()) state = bursts.emplace(bursts.end(), item.id, BurstState{});
            auto preview = state->second;
            auto& burst  = preview_bursts ? preview : state->second;
            burst.append(config, growth, time, fps, domain.voxel_size, parent, destination);
            return;
        }

        // ============================================================================
        // Compile Primitives and Shape Operators
        // ============================================================================
        if (item.kind == node::Kind::shape_transform) return;
        if (item.kind == node::Kind::modifier && operands == 0) return;
        if (item.kind == node::Kind::blend && operands < 2) return;
        pyro::DistanceOp value{};
        auto read   = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
        auto number = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))); };
        if (item.kind == node::Kind::shape) {
            value.type    = std::get<int>(read("type"));
            auto position = std::get<std::array<double, 3>>(read("position"));
            value.pos     = make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2]));
            value.rot     = Pose::rotation_from_degrees(std::get<std::array<double, 3>>(read("rotation")));
            value.scale   = 1.f;
            switch (value.type) {
            case 0: value.params[0] = value.params[2] = number("sphere_radius"); break;
            case 1:
            case 2:
            case 10:
                {
                    auto size = std::get<std::array<double, 3>>(read(value.type == 1 ? "box_size" : value.type == 2 ? "rounded_box_size" : "ellipsoid_radius"));
                    for (int i = 0; i < 3; ++i) value.params[i] = static_cast<float>(size[i]);
                    if (value.type == 2) value.params[3] = number("rounded_box_bevel");
                    break;
                }
            case 3:
                value.params[0] = number("capsule_length");
                value.params[1] = number("capsule_radius");
                break;
            case 4:
                value.params[0] = number("torus_outer_radius");
                value.params[1] = number("torus_inner_radius");
                break;
            case 5:
                value.params[0] = number("cylinder_radius");
                value.params[1] = number("cylinder_height");
                break;
            case 6:
                value.params[0] = number("rounded_cylinder_radius");
                value.params[1] = number("rounded_cylinder_height");
                value.params[3] = number("rounded_cylinder_bevel");
                break;
            case 7:
                value.params[0] = number("tube_radius");
                value.params[1] = number("tube_height");
                value.params[2] = static_cast<float>(static_cast<int>(std::get<bool>(read("tube_cap_one"))) + 2 * static_cast<int>(std::get<bool>(read("tube_cap_two"))));
                value.params[3] = number("tube_thickness");
                break;
            case 8:
                value.params[0] = number("cone_radius_one");
                value.params[1] = number("cone_radius_two");
                value.params[2] = number("cone_height");
                break;
            case 9:
                value.params[0] = number("rounded_cone_radius_one");
                value.params[1] = number("rounded_cone_radius_two");
                value.params[2] = number("rounded_cone_height");
                break;
            case 11: value.params[0] = number("hemisphere_radius"); break;
            case 12:
                value.params[0] = number("spiral_radius");
                value.params[1] = number("spiral_revolutions");
                value.params[2] = number("spiral_height");
                value.params[3] = static_cast<float>(std::get<double>(read("spiral_pinching")) * .01);
                break;
            }
        } else if (item.kind == node::Kind::shape_noise) {
            value.type      = 15;
            value.rot       = make_float4(0, 0, 0, 1);
            value.scale     = number("scale");
            auto seed       = static_cast<std::uint32_t>(static_cast<std::int64_t>(std::get<double>(read("seed"))));
            auto octaves    = static_cast<std::uint32_t>(static_cast<std::int64_t>(std::get<double>(read("octaves"))));
            value.params[0] = std::bit_cast<float>((octaves << 24) | ((seed * 0x60b7a437u) >> 16));
            constexpr std::string_view keys[]{"lacunarity", "gain", "amplitude", "bias", "animation_speed"};
            for (int i = 0; i < 5; ++i) value.params[1 + i] = number(keys[i]);
        } else {
            int type    = std::get<int>(read("type"));
            value.rot   = make_float4(0, 0, 0, 1);
            value.scale = 1.f;
            if (item.kind == node::Kind::modifier) {
                value.type      = type + 100;
                value.params[0] = number("thickness");
                value.params[1] = number("frequency");
                value.params[2] = number("amplitude");
                if (type == 2) value.params[3] = number("offset");
                if (type == 3) {
                    float thickness = number("shell_thickness");
                    int direction   = std::get<int>(read("shell_alignment"));
                    value.params[3] = .5f * thickness;
                    value.params[4] = direction == 0 ? thickness * -.5f : direction == 2 ? value.params[3] : 0.f;
                }
            } else {
                value.type      = type + 200;
                value.params[0] = number(type == 6 ? "range" : "smoothness");
                value.params[2] = number("amplitude");
                value.params[3] = number(type == 7 ? "weight" : "bias");
            }
        }

        // ============================================================================
        // Apply Parent Transforms and Motion History
        // ============================================================================
        auto previous_local_position = value.pos;
        auto previous_local_rotation = value.rot;
        auto transform               = std::ranges::find(values.transforms, item.id, &node::TransformState::id);
        bool position_animated       = transform != values.transforms.end() && transform->position_animated;
        bool rotation_animated       = transform != values.transforms.end() && transform->rotation_animated;
        if (position_animated) previous_local_position = make_float3(static_cast<float>(transform->previous.position[0]), static_cast<float>(transform->previous.position[1]), static_cast<float>(transform->previous.position[2]));
        if (rotation_animated) previous_local_rotation = Pose::rotation_from_degrees(transform->previous.rotation);
        if (value.type < 100 && (parent.position.x != 0 || parent.position.y != 0 || parent.position.z != 0 || parent.rotation.x != 0 || parent.rotation.y != 0 || parent.rotation.z != 0 || parent.rotation.w != 1)) {
            const auto pose = parent.compose({value.pos, value.rot});
            value.pos       = pose.position;
            value.rot       = pose.rotation;
        }
        value.previous_rot   = value.rot;
        value.previous_pos   = value.pos;
        value.previous_scale = value.scale;
        if (value.type == 0) value.params[2] = value.params[0];
        auto before = std::ranges::find(previous, instance, &ShapeState::id);
        if (before != previous.end()) {
            value.previous_rot   = before->value.rot;
            value.previous_pos   = before->value.pos;
            value.previous_scale = before->value.scale;
            if (value.type == 0) value.params[2] = static_cast<float>(before->sphere_radius);
        }
        if (value.type < 100 && (position_animated || parent_animated)) value.previous_pos = previous_parent.apply_point(previous_local_position);
        if (value.type < 100 && (rotation_animated || parent_animated)) value.previous_rot = previous_parent.apply_rotation(previous_local_rotation);
        value.is_moving = std::memcmp(&value.rot, &value.previous_rot, sizeof(float4)) || std::memcmp(&value.pos, &value.previous_pos, sizeof(float3)) || value.scale != value.previous_scale;
        moving |= value.is_moving != 0;
        double sphere_radius = item.kind == node::Kind::shape ? std::get<double>(values.parameters[index][item.parameter_index("sphere_radius")]) : 0;
        if (item.kind == node::Kind::shape && value.type == 0) {
            bool trace = std::get<bool>(values.parameters[index][item.parameter_index("sphere_trace")]);
            float dx = value.pos.x - value.previous_pos.x, dy = value.pos.y - value.previous_pos.y, dz = value.pos.z - value.previous_pos.z;
            float distance      = std::sqrt(dz * dz + (dy * dy + dx * dx));
            bool changed_radius = before != previous.end() && std::abs(sphere_radius - before->sphere_radius) >= 1e-6;
            value.params[1]     = std::bit_cast<float>(trace && distance >= 1e-6f ? changed_radius ? 1u : 2u : 0u);
        }
        if (std::ranges::find(current, instance, &ShapeState::id) == current.end()) current.push_back({instance, value, sphere_radius});
        destination.push_back(value);
    }
}
