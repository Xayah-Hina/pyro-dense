/*
 * Last Review: 2026-11-06
 * Last Update: 2026-11-15
 */

#include "../solver/math.cuh"
#include "runtime.cuh"
#include "schema.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <cuda/algorithm>
#include <functional>
#include <numbers>
#include <stdexcept>
namespace node {
    Runtime::Runtime(const Graph& graph) {
        // ============================================================================
        // Prepare Initial Graph State
        // ============================================================================
        plan = graph.compile();
        values.evaluate(graph, plan, 0, true);
        domain            = Domain::from_graph(graph, plan, values);
        simulation_id     = graph.nodes[plan.simulation].id;
        reset_revision    = graph.reset_revision;
        previous_position = values.evaluate_transform(graph, plan.simulation).position;

        // ============================================================================
        // Create Solver
        // ============================================================================
        pyro::Config settings;
        SceneCompiler::bind_parameters(settings, [&](std::string_view key, auto& value) {
            auto& parameters = graph.nodes[plan.simulation].parameters;
            auto p           = std::ranges::find(parameters, key, &Parameter::key) - parameters.begin();
            SceneCompiler::compile_parameter(value, values.parameters[plan.simulation][p], key, domain.timestep, domain.voxel_size);
        });
        settings.voxel_size = domain.voxel_size;
        solver.emplace(make_int3(domain.size[0], domain.size[1], domain.size[2]), domain.pressure_levels, settings);

        // ============================================================================
        // Initialize Timing Events and Read the Device UUID
        // ============================================================================
        for (auto& timing : timings) {
            timing.begin = ::cuda::timed_event(solver->device);
            timing.end   = ::cuda::timed_event(solver->device);
        }

        cudaDeviceProp properties;
        if (auto error = cudaGetDeviceProperties(&properties, solver->device.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        std::memcpy(device_uuid.data(), properties.uuid.bytes, device_uuid.size());

        // ============================================================================
        // Prepare Frame Zero
        // ============================================================================
        apply(graph, 0, false);
        previous_shapes = shapes;
        pyro::ScalarOutput::finalize(solver->grid, solver->scene, solver->config.output, solver->grid.state.velocity, static_cast<float>(1.0 / solver->config.timestep), 0, solver->config.fast_upscaler, solver->stream);
    }
    Runtime::~Runtime() { solver.reset(); }
    void Runtime::apply(const Graph& graph, double time, bool evaluate_parameters, bool advance_inputs) {
        // ============================================================================
        // Refresh the Graph Plan and Appearance
        // ============================================================================
        bool topology_changed = plan.topology_revision != graph.topology_revision;
        if (topology_changed || simulation_revision != graph.simulation_revision || render_revision != graph.render_revision) plan = graph.compile();
        if (graph.nodes[plan.simulation].id != simulation_id || graph.reset_revision != reset_revision) throw std::runtime_error("Recreate Runtime after changing the Simulation or its domain");
        if (evaluate_parameters) values.evaluate(graph, plan, time);
        appearance = Appearance::from_graph(graph, plan, values);
        if (!topology_changed && simulation_revision == graph.simulation_revision && !plan.animated_simulation && !curves_pending) {
            appearance.compile_surfaces(graph, values, std::span(emitter_ids.data(), solver->scene.emitter_count), std::span(collider_ids.data(), solver->scene.collider_count));
            render_revision = graph.render_revision;
            return;
        }

        // ============================================================================
        // Define Solver Parameter Conversion
        // ============================================================================
        auto& core       = *solver;
        auto& scene      = core.scene;
        auto read_native = [&](auto& target, std::size_t index) {
            if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Force>) {
                SceneCompiler::compile_force(target, graph.nodes[index], values.parameters[index], domain.voxel_size);
                return;
            } else if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::OutputConfig>) {
                SceneCompiler::compile_output(target, graph.nodes[index], values.parameters[index], domain.voxel_size, core.config.advection.colored_smoke_mode);
                return;
            } else if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::DistanceOp>) {
                auto kind = graph.nodes[index].kind;
                if (kind == Kind::shape) SceneCompiler::compile_primitive(target, graph.nodes[index], values.parameters[index]);
                else if (kind == Kind::shape_noise) SceneCompiler::compile_noise_shape(target, graph.nodes[index], values.parameters[index]);
                else SceneCompiler::compile_shape_operator(target, graph.nodes[index], values.parameters[index]);
                return;
            } else if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Collider>) {
                const auto& item                  = graph.nodes[index];
                auto read                         = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
                target.collider_active            = std::get<bool>(read("collider_active")) && !std::get<bool>(read("ignore_collisions")) ? 1.f : 0.f;
                int mode                          = std::get<int>(read("mode"));
                float transfer                    = static_cast<float>(std::get<double>(read("velocity_transfer")) * .01);
                target.velocity_transfer_volume   = mode == 2 ? 0.f : transfer;
                target.velocity_transfer_particle = mode == 1 ? 0.f : transfer;
                target.flags                      = 3u | (target.collider_active > 0 ? 8u | (mode != 2 ? 16u : 0u) | (mode != 1 ? 32u : 0u) : 0u);
                return;
            } else {
                SceneCompiler::bind_parameters(target, [&](std::string_view key, auto& value) {
                    if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Emitter>)
                        if (key.ends_with("_tightness") || key == "emit_pulse_cycle" || key == "emit_pulse_active") return;
                    auto& parameters = graph.nodes[index].parameters;
                    auto p           = std::ranges::find(parameters, key, &Parameter::key) - parameters.begin();
                    if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Emitter>) {
                        if constexpr (std::is_same_v<std::decay_t<decltype(value)>, float>) {
                            if (key == "emit_active") value = std::get<bool>(values.parameters[index][p]) ? 1.f : 0.f;
                            else {
                                double multiplier = key == "velocity_transfer" ? .05 : key.starts_with("fuel_") || key.starts_with("smoke_") || key == "divergence_rate" || key == "divergence_rnd_intensity" ? .01 : 1.0;
                                value             = static_cast<float>(std::get<double>(values.parameters[index][p]) * multiplier);
                            }
                            return;
                        }
                        if constexpr (std::is_same_v<std::decay_t<decltype(value)>, int>) {
                            if (key == "divergence_rnd_seed") {
                                value = static_cast<int>(std::get<double>(values.parameters[index][p]));
                                return;
                            }
                        }
                    }
                    SceneCompiler::compile_parameter(value, values.parameters[index][p], key, core.config.timestep, domain.voxel_size);
                });
                if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Emitter>) {
                    const auto& item = graph.nodes[index];
                    auto read        = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
                    double duration = std::get<double>(read("burst_duration")), interval = std::get<double>(read("burst_interval"));
                    target.emit_pulse_cycle  = static_cast<float>(interval + duration);
                    target.emit_pulse_active = static_cast<float>(duration) / static_cast<float>(duration + interval + .001);
                    constexpr std::string_view channels[]{"temperature_emission_type", "fuel_emission_type", "smoke_emission_type"};
                    float* strength[]{&target.temperature_strength, &target.fuel_strength, &target.smoke_strength};
                    float* rate[]{&target.temperature_rate, &target.fuel_rate, &target.smoke_rate};
                    float* maximum[]{&target.temperature_max, &target.fuel_max, &target.smoke_max};
                    float* tightness[]{&target.temperature_tightness, &target.fuel_tightness, &target.smoke_tightness};
                    for (int channel = 0; channel < 3; ++channel) {
                        int method = std::get<int>(read(channels[channel]));
                        if (method != 3) *strength[channel] = 0;
                        if (method == 0 || method == 3) *rate[channel] = 0;
                        if (method < 2) *maximum[channel] = 100000.f;
                        *tightness[channel] = method == 3 ? 1.f : 0.f;
                    }
                }
            }
        };

        // ============================================================================
        // Update Simulation Settings and Domain Motion
        // ============================================================================
        read_native(core.config, plan.simulation);
        domain.timestep        = core.config.timestep;
        auto minimum           = Domain::from_graph(graph, plan, values).minimum;
        const auto& simulation = graph.nodes[plan.simulation];
        auto position          = values.evaluate_transform(graph, plan.simulation).position;
        float3 movement        = make_float3(static_cast<float>(position[0] - previous_position[0]), static_cast<float>(position[1] - previous_position[1]), static_cast<float>(position[2] - previous_position[2]));
        moving_domain          = movement.x != 0 || movement.y != 0 || movement.z != 0;
        float fps              = static_cast<float>(1.0 / core.config.timestep);
        core.config.advection.advection_offset.x += fps * movement.x;
        core.config.advection.advection_offset.y += fps * movement.y;
        core.config.advection.advection_offset.z += fps * movement.z;
        domain.minimum                     = minimum;
        float voxel_size                   = static_cast<float>(domain.voxel_size);
        core.config.source.pressure_offset = make_float3((0.f - static_cast<float>(minimum[0])) / voxel_size, (0.f - static_cast<float>(minimum[1])) / voxel_size, (0.f - static_cast<float>(minimum[2])) / voxel_size);
        {
            const auto& simulation = graph.nodes[plan.simulation];
            auto read              = [&](std::string_view key) -> const Value& { return values.parameters[plan.simulation][&simulation.parameter(key) - simulation.parameters.data()]; };
            auto direction         = std::get<std::array<double, 3>>(read("source.wind_direction"));
            double speed           = std::get<double>(read("source.wind_speed"));
            for (auto& component : direction) component *= speed;
            double length = std::sqrt(direction[2] * direction[2] + direction[1] * direction[1] + direction[0] * direction[0]);
            if (length != 0.0)
                for (auto& component : direction) component /= length;
            core.config.source.wind_direction = make_float3(static_cast<float>(direction[0]), static_cast<float>(direction[1]), static_cast<float>(direction[2]));
            core.config.source.wind_speed     = static_cast<float>(std::abs(speed));
        }
        core.config.voxel_size                = domain.voxel_size;
        core.config.source.colored_smoke_mode = core.config.advection.colored_smoke_mode;

        // ============================================================================
        // Prepare Particles Used as Shapes
        // ============================================================================
        scene.particles.clear();
        std::erase_if(shape_particles, [&](const auto& state) { return std::ranges::none_of(graph.nodes, [&](const auto& item) { return item.kind == Kind::shape_particles && item.id == state.id; }); });
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            if (item.kind != Kind::shape_particles) continue;
            auto state = std::ranges::find(shape_particles, item.id, &ShapeParticlesState::id);
            if (state == shape_particles.end()) {
                state              = shape_particles.emplace(shape_particles.end(), ShapeParticlesState{item.id});
                state->has_bursted = core.frame == 0 && !advance_inputs;
            }
            auto config    = ShapeParticlesConfig::from_node(item, values.parameters[index], values.evaluate_transform(graph, index));
            float timestep = static_cast<float>(domain.timestep);
            float3 minimum = make_float3(static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2]));
            float3 maximum = make_float3(minimum.x + core.grid.size.x * voxel_size, minimum.y + core.grid.size.y * voxel_size, minimum.z + core.grid.size.z * voxel_size);
            if (advance_inputs) {
                std::swap(config.curves, state->curves);
                state->advance(config, core.time + domain.timestep, timestep, minimum, maximum, core.frame == 0);
                std::swap(config.curves, state->curves);
            }
            if (plan.simulation_nodes[index]) state->curves = config.curves;
            state->append(config, voxel_size, make_float3(-minimum.x, -minimum.y, -minimum.z), scene.particles);
        }

        // ============================================================================
        // Compile Shape Inputs and Track Their Motion
        // ============================================================================
        shapes.clear();
        moving_shapes = false;
        scene.emission_shapes.clear();
        scene.collision_shapes.clear();
        auto root_transform = [&](std::size_t index) {
            const auto& item = graph.nodes[index];
            auto transform   = values.evaluate_transform(graph, index);
            auto position    = transform.position;
            auto angles      = transform.rotation;
            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            return std::pair{make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2])), rotation_quaternion(angles)};
        };
        std::function<void(std::size_t, std::vector<pyro::DistanceOp>&, float3, float4, float3, float4, bool, std::uint64_t)> append_shape;
        append_shape = [&](std::size_t index, std::vector<pyro::DistanceOp>& destination, float3 parent_position, float4 parent_rotation, float3 previous_parent_position, float4 previous_parent_rotation, bool parent_animated, std::uint64_t instance) {
            const auto& item = graph.nodes[index];
            bool active      = item.enabled && std::get<bool>(values.parameters[index][&item.parameter("shape_active") - item.parameters.data()]);
            if (!active && (item.kind == Kind::shape || item.kind == Kind::shape_noise || item.kind == Kind::shape_transform || item.kind == Kind::shape_burst)) return;
            instance = (instance * 1099511628211ull) ^ item.id;
            if (item.kind == Kind::shape_transform && active) {
                auto [position, rotation] = root_transform(index);
                auto offset               = rotate_position(position, parent_rotation);
                parent_position           = make_float3(parent_position.x + offset.x, parent_position.y + offset.y, parent_position.z + offset.z);
                parent_rotation           = quaternion_product(parent_rotation, rotation);
                auto previous_offset      = rotate_position(position, previous_parent_rotation);
                previous_parent_position  = make_float3(previous_parent_position.x + previous_offset.x, previous_parent_position.y + previous_offset.y, previous_parent_position.z + previous_offset.z);
                previous_parent_rotation  = quaternion_product(previous_parent_rotation, rotation);
            }
            int operands = 0;
            for (Port input : {Port::first, Port::second, Port::shapes})
                for (const auto& edge : plan.connections)
                    if (edge.target == index && !edge.is_parameter && edge.port == input && (active || item.kind != Kind::blend || input == Port::first)) {
                        auto first = destination.size();
                        append_shape(edge.source, destination, parent_position, parent_rotation, previous_parent_position, previous_parent_rotation, parent_animated, instance);
                        operands += destination.size() != first;
                        if (item.kind == Kind::shape_transform && operands > 1 && destination.size() != first) {
                            pyro::DistanceOp blend{};
                            blend.type = 200;
                            destination.push_back(blend);
                        }
                    }
            if (!active) return;
            if (item.kind == Kind::shape_particles) {
                if (!active) return;
                auto state = std::ranges::find(shape_particles, item.id, &ShapeParticlesState::id);
                if (state->particles.empty()) return;
                auto read = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
                pyro::DistanceOp operation{};
                auto [position, rotation] = root_transform(index);
                auto offset               = rotate_position(position, parent_rotation);
                operation.pos             = make_float3(offset.x + parent_position.x, offset.y + parent_position.y, offset.z + parent_position.z);
                operation.rot             = quaternion_product(parent_rotation, rotation);
                operation.previous_pos    = operation.pos;
                operation.previous_rot    = operation.rot;
                operation.scale = operation.previous_scale = 1;
                auto before                                = std::ranges::find(previous_shapes, instance, &ShapeState::id);
                if (before != previous_shapes.end()) {
                    operation.previous_pos = before->value.pos;
                    operation.previous_rot = before->value.rot;
                }
                if (std::ranges::find(shapes, instance, &ShapeState::id) == shapes.end()) shapes.push_back({instance, operation, 0});
                bool main_connected      = std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && edge.output == 0; });
                operation.type           = main_connected ? std::get<bool>(read("capsules")) ? 14 : 13 : 17;
                operation.params[0]      = fps;
                operation.params[5]      = static_cast<float>(std::get<double>(read("force_pc")) * .01);
                operation.params[6]      = static_cast<float>(std::get<double>(read("capsules_stretching")) * .01);
                operation.particles_info = static_cast<int>((state->offset << 16) | state->particles.size());
                destination.push_back(operation);
                return;
            }
            if (item.kind == Kind::shape_burst) {
                BurstConfig config;
                SceneCompiler::bind_parameters(config, [&](std::string_view key, auto& value) {
                    auto p = &item.parameter(key) - item.parameters.data();
                    SceneCompiler::assign_native(value, values.parameters[index][p]);
                });
                auto transform  = values.evaluate_transform(graph, index);
                config.position = transform.position;
                config.rotation = transform.rotation;
                config.growth   = item.curves[0].samples();
                auto state      = std::ranges::find(bursts, item.id, &std::pair<std::uint64_t, BurstState>::first);
                if (state == bursts.end()) state = bursts.emplace(bursts.end(), item.id, BurstState{});
                state->second.append(config, simulation_time, static_cast<float>(1.0 / core.config.timestep), domain.voxel_size, parent_position, parent_rotation, destination);
                return;
            }
            if (item.kind == Kind::shape_transform) return;
            if (item.kind == Kind::modifier && operands == 0) return;
            if (item.kind == Kind::blend && operands < 2) return;
            pyro::DistanceOp value{};
            read_native(value, index);
            auto previous_local_position = value.pos;
            auto previous_local_rotation = value.rot;
            auto transform               = std::ranges::find(values.transforms, item.id, &TransformState::id);
            bool position_animated       = transform != values.transforms.end() && transform->position_animated;
            bool rotation_animated       = transform != values.transforms.end() && transform->rotation_animated;
            if (position_animated) previous_local_position = make_float3(static_cast<float>(transform->previous.position[0]), static_cast<float>(transform->previous.position[1]), static_cast<float>(transform->previous.position[2]));
            if (rotation_animated) {
                auto angles = transform->previous.rotation;
                for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
                previous_local_rotation = rotation_quaternion(angles);
            }
            if (value.type < 100 && (parent_position.x != 0 || parent_position.y != 0 || parent_position.z != 0 || parent_rotation.x != 0 || parent_rotation.y != 0 || parent_rotation.z != 0 || parent_rotation.w != 1)) {
                auto position = rotate_position(value.pos, parent_rotation);
                value.pos     = make_float3(position.x + parent_position.x, position.y + parent_position.y, position.z + parent_position.z);
                value.rot     = quaternion_product(parent_rotation, value.rot);
            }
            value.previous_rot   = value.rot;
            value.previous_pos   = value.pos;
            value.previous_scale = value.scale;
            if (value.type == 0) value.params[2] = value.params[0];
            auto before = std::ranges::find(previous_shapes, instance, &ShapeState::id);
            if (before != previous_shapes.end()) {
                value.previous_rot   = before->value.rot;
                value.previous_pos   = before->value.pos;
                value.previous_scale = before->value.scale;
                if (value.type == 0) value.params[2] = static_cast<float>(before->sphere_radius);
            }
            if (value.type < 100 && (position_animated || parent_animated)) {
                auto position      = rotate_position(previous_local_position, previous_parent_rotation);
                value.previous_pos = make_float3(position.x + previous_parent_position.x, position.y + previous_parent_position.y, position.z + previous_parent_position.z);
            }
            if (value.type < 100 && (rotation_animated || parent_animated)) value.previous_rot = quaternion_product(previous_parent_rotation, previous_local_rotation);
            value.is_moving = std::memcmp(&value.rot, &value.previous_rot, sizeof(float4)) || std::memcmp(&value.pos, &value.previous_pos, sizeof(float3)) || value.scale != value.previous_scale;
            moving_shapes |= value.is_moving != 0;
            double sphere_radius = item.kind == Kind::shape ? std::get<double>(values.parameters[index][&item.parameter("sphere_radius") - item.parameters.data()]) : 0;
            if (item.kind == Kind::shape && value.type == 0) {
                bool trace = std::get<bool>(values.parameters[index][&item.parameter("sphere_trace") - item.parameters.data()]);
                float dx = value.pos.x - value.previous_pos.x, dy = value.pos.y - value.previous_pos.y, dz = value.pos.z - value.previous_pos.z;
                float distance      = std::sqrt(dz * dz + (dy * dy + dx * dx));
                bool changed_radius = before != previous_shapes.end() && std::abs(sphere_radius - before->sphere_radius) >= 1e-6;
                value.params[1]     = std::bit_cast<float>(trace && distance >= 1e-6f ? changed_radius ? 1u : 2u : 0u);
            }
            if (std::ranges::find(shapes, instance, &ShapeState::id) == shapes.end()) shapes.push_back({instance, value, sphere_radius});
            destination.push_back(value);
        };
        auto append_inputs = [&](std::size_t target, Port port, std::vector<pyro::DistanceOp>& destination) {
            std::size_t first      = destination.size();
            bool has_shape         = false;
            auto position          = make_float3(0, 0, 0);
            auto rotation          = make_float4(0, 0, 0, 1);
            auto previous_position = position;
            auto previous_rotation = rotation;
            bool parent_animated   = false;
            const auto& item       = graph.nodes[target];
            bool tethered_force    = Definition::for_kind(item.kind).outputs.front().payload == Payload::force && std::get<bool>(values.parameters[target][&item.parameter("tether_shape") - item.parameters.data()]);
            if (item.kind == Kind::emitter || item.kind == Kind::collider || tethered_force) {
                auto root         = root_transform(target);
                position          = root.first;
                rotation          = root.second;
                previous_position = position;
                previous_rotation = rotation;
                auto transform    = std::ranges::find(values.transforms, item.id, &TransformState::id);
                if (transform != values.transforms.end()) {
                    parent_animated = transform->position_animated || transform->rotation_animated;
                    if (transform->position_animated) previous_position = make_float3(static_cast<float>(transform->previous.position[0]), static_cast<float>(transform->previous.position[1]), static_cast<float>(transform->previous.position[2]));
                    if (transform->rotation_animated) {
                        auto angles = transform->previous.rotation;
                        for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
                        previous_rotation = rotation_quaternion(angles);
                    }
                }
            }
            for (const auto& edge : plan.connections)
                if (edge.target == target && !edge.is_parameter && edge.port == port) {
                    std::size_t before = destination.size();
                    append_shape(edge.source, destination, position, rotation, previous_position, previous_rotation, parent_animated, graph.nodes[target].id);
                    if (destination.size() == before) continue;
                    if (has_shape) {
                        pyro::DistanceOp blend{};
                        blend.type = 200;
                        destination.push_back(blend);
                    }
                    has_shape = true;
                }
            for (std::size_t i = first; i < destination.size(); ++i) {
                auto& operation = destination[i];
                SceneCompiler::convert_shape_to_grid(operation, {static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2])}, static_cast<float>(domain.voxel_size));
            }
            return std::pair{static_cast<int>(first), static_cast<int>(destination.size() - first)};
        };

        // ============================================================================
        // Compile Forces and Set the Global Force Range
        // ============================================================================
        scene.forces.clear();
        scene.particle_forces.clear();
        auto append_force = [&](std::size_t index, std::size_t parent) {
            bool global = parent == plan.simulation;
            if (!graph.nodes[index].enabled || graph.nodes[index].kind == Kind::force_vorticles) return;
            if (!std::get<bool>(values.parameters[index][&graph.nodes[index].parameter("force_active") - graph.nodes[index].parameters.data()])) return;
            int mode = std::get<int>(values.parameters[index][&graph.nodes[index].parameter("mode") - graph.nodes[index].parameters.data()]);
            if (!global && mode == 2) return;
            pyro::Force force{};
            read_native(force, index);
            if (!global) {
                auto [position, rotation] = root_transform(parent);
                auto offset               = rotate_position(force.pos, rotation);
                force.pos                 = make_float3(offset.x + position.x, offset.y + position.y, offset.z + position.z);
                force.rot                 = quaternion_product(rotation, force.rot);
            }
            force.pos          = make_float3((force.pos.x - static_cast<float>(domain.minimum[0])) / voxel_size, (force.pos.y - static_cast<float>(domain.minimum[1])) / voxel_size, (force.pos.z - static_cast<float>(domain.minimum[2])) / voxel_size);
            auto range         = append_inputs(index, Port::shapes, scene.emission_shapes);
            force.start_shapes = range.first;
            force.num_shapes   = range.second;
            if (mode != 2) scene.forces.push_back(force);
            if (global && mode != 1) scene.particle_forces.push_back(force);
        };
        for (auto& force : core.vorticles) force.enabled = false;
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled || item.kind != Kind::force_vorticles) continue;
            if (!std::get<bool>(values.parameters[index][&item.parameter("force_active") - item.parameters.data()])) continue;
            if (core.vorticles.empty()) core.vorticles.emplace_back(item.id, core.stream, core.pool);
            auto& force   = core.vorticles.front();
            force.id      = item.id;
            force.enabled = true;
            auto& config  = force.config;
            auto read     = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
            config.count  = static_cast<int>(std::min(512.0, std::get<double>(read("count"))));
            config.seed   = static_cast<int>(std::get<double>(read("seed")));
            constexpr std::string_view scalar_keys[]{"min_size", "max_size", "ramp", "min_velocity", "max_velocity", "min_push_velocity", "max_push_velocity", "min_life", "max_life", "advection", "damping", "randomize_orientation"};
            float* scalars[]{&config.min_size, &config.max_size, &config.ramp, &config.min_velocity, &config.max_velocity, &config.min_push_velocity, &config.max_push_velocity, &config.min_life, &config.max_life, &config.advection, &config.damping, &config.randomize_orientation};
            for (int c = 0; c < 12; ++c) *scalars[c] = static_cast<float>(std::get<double>(read(scalar_keys[c])));
            config.advection *= .01f;
            config.damping *= .01f;
            config.randomize_orientation *= .01f;
            config.spawn_position_type     = std::get<int>(read("spawn_position_type"));
            config.spawn_rotation_type     = std::get<int>(read("spawn_rotation_type"));
            config.spawn_rotation_axis     = std::get<int>(read("spawn_rotation_axis"));
            config.size_spreading          = std::get<int>(read("size_spreading"));
            config.surface                 = std::get<bool>(read("surface"));
            config.invert_rotation_axis    = std::get<bool>(read("invert_rotation_axis"));
            config.randomize_rotation_axis = std::get<bool>(read("randomize_rotation_axis"));
            auto transform                 = values.evaluate_transform(graph, index);
            auto position                  = transform.position;
            config.position                = make_float3(static_cast<float>((position[0] - domain.minimum[0]) / domain.voxel_size), static_cast<float>((position[1] - domain.minimum[1]) / domain.voxel_size), static_cast<float>((position[2] - domain.minimum[2]) / domain.voxel_size));
            auto angles                    = transform.rotation;
            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            config.rotation           = rotation_quaternion(angles);
            auto orientation          = std::get<std::array<double, 3>>(read("orientation_const"));
            config.orientation_const  = make_float3(static_cast<float>(orientation[0]), static_cast<float>(orientation[1]), static_cast<float>(orientation[2]));
            auto random               = std::get<std::array<double, 3>>(read("randomize_position"));
            config.randomize_position = make_float3(static_cast<float>(random[0] / domain.voxel_size), static_cast<float>(random[1] / domain.voxel_size), static_cast<float>(random[2] / domain.voxel_size));
            config.param0 = config.param1 = config.param2 = config.param3 = 0;
            if (config.spawn_position_type == 1) {
                auto size     = std::get<std::array<double, 3>>(read("box_size"));
                config.param0 = static_cast<float>(size[0] / domain.voxel_size);
                config.param1 = static_cast<float>(size[1] / domain.voxel_size);
                config.param2 = static_cast<float>(size[2] / domain.voxel_size);
            } else if (config.spawn_position_type == 2) config.param0 = static_cast<float>(std::get<double>(read("sphere_radius")) / domain.voxel_size);
            else if (config.spawn_position_type == 3) config.param0 = static_cast<float>(std::get<double>(read("line_length")) / domain.voxel_size);
            else if (config.spawn_position_type == 4) {
                config.param0 = static_cast<float>(std::get<double>(read("spiral_radius")) / domain.voxel_size);
                config.param1 = static_cast<float>(std::get<double>(read("spiral_revolutions")));
                config.param2 = static_cast<float>(std::get<double>(read("spiral_height")) / domain.voxel_size);
                config.param3 = static_cast<float>(std::get<double>(read("spiral_pinching")) * .01);
            }
            break;
        }
        core.config.source.start_forces = 0;
        for (const auto& edge : plan.connections)
            if (edge.target == plan.simulation && !edge.is_parameter && edge.port == Port::forces) append_force(edge.source, plan.simulation);
        core.config.source.num_forces = static_cast<int>(scene.forces.size());

        // ============================================================================
        // Build Emitters, Colliders, and Particle Settings
        // ============================================================================
        scene.emitter_count = scene.collider_count = 0;
        std::erase_if(particle_transforms, [&](const auto& state) { return std::ranges::none_of(graph.nodes, [&](const auto& item) { return item.id == state.id && (item.kind == Kind::shape || item.kind == Kind::emitter_particles); }); });
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            if (item.kind != Kind::shape && item.kind != Kind::emitter_particles) continue;
            auto transform = values.evaluate_transform(graph, index);
            auto state     = std::ranges::find(particle_transforms, item.id, &ParticleTransformState::id);
            if (state == particle_transforms.end()) state = particle_transforms.emplace(particle_transforms.end(), ParticleTransformState{item.id, transform, transform, transform});
            else state->current = transform;
            if (advance_inputs) {
                auto motion = std::ranges::find(values.transforms, item.id, &TransformState::id);
                if (motion != values.transforms.end()) {
                    if (motion->position_animated) state->previous.position = motion->previous.position;
                    if (motion->rotation_animated) state->previous.rotation = motion->previous.rotation;
                }
            }
        }

        std::vector<std::size_t> particle_nodes;
        core.particles.sources.clear();
        core.particles.shapes.clear();
        core.particles.inject = false;
        for (const auto& edge : plan.connections)
            if (edge.target == plan.simulation && !edge.is_parameter && graph.nodes[edge.source].enabled) {
                if (edge.port == Port::emitters && graph.nodes[edge.source].kind == Kind::emitter_particles) {
                    std::vector<std::size_t> source_shapes;
                    for (const auto& shape : plan.connections)
                        if (shape.target == edge.source && !shape.is_parameter && shape.port == Port::first && graph.nodes[shape.source].enabled) source_shapes.push_back(shape.source);
                    unsigned int count = static_cast<unsigned int>(std::max(std::size_t(1), source_shapes.size()));
                    for (unsigned int source_index = 0; source_index < count; ++source_index) {
                        auto shape_index           = source_shapes.empty() ? edge.source : source_shapes[source_index];
                        const auto* shape          = source_shapes.empty() ? nullptr : &graph.nodes[shape_index];
                        auto shape_transform       = shape && shape->kind == Kind::shape ? values.evaluate_transform(graph, shape_index) : Transform{};
                        auto source                = SceneCompiler::compile_particle_source(graph.nodes[edge.source], values.parameters[edge.source], values.evaluate_transform(graph, edge.source), shape, values.parameters[shape_index], shape_transform, count);
                        auto masks                 = append_inputs(edge.source, Port::shapes, core.particles.shapes);
                        source.spawn.start_shapes  = masks.first;
                        source.spawn.num_shapes    = masks.second;
                        source.physics.start_shape = masks.first;
                        source.physics.num_shapes  = masks.second;
                        auto emitter_history       = std::ranges::find(particle_transforms, graph.nodes[edge.source].id, &ParticleTransformState::id);
                        auto shape_history         = shape && shape->kind == Kind::shape ? std::ranges::find(particle_transforms, shape->id, &ParticleTransformState::id) : particle_transforms.end();
                        const Transform* emitter_poses[]{&emitter_history->previous, &emitter_history->penultimate};
                        const Transform* shape_poses[]{shape_history == particle_transforms.end() ? nullptr : &shape_history->previous, shape_history == particle_transforms.end() ? nullptr : &shape_history->penultimate};
                        float3* positions[]{&source.spawn.spawn_previous_position, &source.spawn.spawn_penultimate_position};
                        float4* rotations[]{&source.spawn.spawn_previous_rotation, &source.spawn.spawn_penultimate_rotation};
                        for (int history = 0; history < 2; ++history) {
                            auto angles = emitter_poses[history]->rotation;
                            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
                            *rotations[history]  = rotation_quaternion(angles);
                            const auto& position = emitter_poses[history]->position;
                            *positions[history]  = make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2]));
                            if (shape_poses[history]) {
                                const auto& position = shape_poses[history]->position;
                                auto local           = rotate_position(make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2])), *rotations[history]);
                                positions[history]->x += local.x;
                                positions[history]->y += local.y;
                                positions[history]->z += local.z;
                                angles = shape_poses[history]->rotation;
                                for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
                                *rotations[history] = quaternion_product(*rotations[history], rotation_quaternion(angles));
                            } else if (!shape) *rotations[history] = make_float4(0, 0, 0, 0);
                        }
                        int curve                                 = 12 + static_cast<int>(core.particles.sources.size()) * 7;
                        source.physics.size_curve                 = curve;
                        source.spawn.part_inject_temperature_ramp = curve + 1;
                        source.physics.curve_fade_id              = curve + 2;
                        core.particles.inject |= source.spawn.inject_components;
                        core.particles.sources.push_back(source);
                        particle_nodes.push_back(edge.source);
                    }
                } else if (edge.port == Port::emitters) {
                    if (scene.emitter_count == 8) throw std::runtime_error("The current solver supports eight active emitters");
                    emitter_ids[scene.emitter_count] = graph.nodes[edge.source].id;
                    auto& emitter                    = scene.emitters[scene.emitter_count++];
                    emitter                          = {};
                    read_native(emitter, edge.source);
                    auto range           = append_inputs(edge.source, Port::shapes, scene.emission_shapes);
                    emitter.start_shapes = range.first;
                    emitter.num_shapes   = range.second;
                    if (range.second == 0) {
                        --scene.emitter_count;
                        continue;
                    }
                    emitter.start_forces = static_cast<int>(scene.forces.size());
                    for (const auto& local : plan.connections)
                        if (local.target == edge.source && !local.is_parameter && local.port == Port::forces) append_force(local.source, edge.source);
                    emitter.num_forces = static_cast<int>(scene.forces.size()) - emitter.start_forces;
                } else if (edge.port == Port::colliders) {
                    if (scene.collider_count == 8) throw std::runtime_error("The current solver supports eight active colliders");
                    collider_ids[scene.collider_count] = graph.nodes[edge.source].id;
                    auto& collider                     = scene.colliders[scene.collider_count++];
                    collider                           = {};
                    read_native(collider, edge.source);
                    auto range            = append_inputs(edge.source, Port::shapes, scene.collision_shapes);
                    collider.start_shapes = range.first;
                    collider.num_shapes   = range.second;
                    if (range.second == 0) --scene.collider_count;
                }
            }
        core.particles.enabled = !core.particles.sources.empty();
        if (core.particles.enabled) {
            const auto& simulation = graph.nodes[plan.simulation];
            auto read              = [&](std::string_view key) -> const Value& { return values.parameters[plan.simulation][&simulation.parameter(key) - simulation.parameters.data()]; };
            constexpr int groups[]{1, 4, 8, 16, 32, 64, 128, 256, 512, 1024};
            core.particles.dynamics.part_trail_group          = groups[std::get<int>(read("part_trail_size"))];
            core.particles.dynamics.part_trail_folding        = 1 << std::get<int>(read("part_trail_folding"));
            core.particles.dynamics.part_trail_type           = std::get<int>(read("part_trail_type"));
            core.particles.dynamics.part_trail_inertia        = static_cast<float>(std::get<double>(read("part_trail_inertia"))) * .01f;
            core.particles.dynamics.part_trail_inverted_ramp  = std::get<bool>(read("part_trail_inverted_ramp")) ? 1.f : 0.f;
            core.particles.dynamics.part_trail_sphere_radius  = static_cast<float>(std::get<double>(read("part_trail_sphere_radius"))) * .01f;
            core.particles.dynamics.part_trail_sphere_stretch = static_cast<float>(std::get<double>(read("part_trail_sphere_stretch"))) * .01f;
            core.particles.dynamics.part_simulation_connected = 1.f;
            core.particles.minimum                            = make_float3(static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2]));
            core.particles.maximum                            = make_float3(core.particles.minimum.x + core.grid.size.x * core.config.voxel_size, core.particles.minimum.y + core.grid.size.y * core.config.voxel_size, core.particles.minimum.z + core.grid.size.z * core.config.voxel_size);
        }

        // ============================================================================
        // Compile Volume Output Settings
        // ============================================================================
        core.config.output = {};
        scene.mask_shapes.clear();
        for (auto index : plan.order)
            if (graph.nodes[index].kind == Kind::output && graph.nodes[index].enabled) {
                read_native(core.config.output, index);
                auto range                      = append_inputs(index, Port::shapes, scene.mask_shapes);
                core.config.output.start_shapes = range.first;
                core.config.output.num_shapes   = range.second;
            }
        for (auto index : plan.order)
            if (graph.nodes[index].kind == Kind::shading && graph.nodes[index].enabled) {
                const auto& item            = graph.nodes[index];
                auto read                   = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
                auto number                 = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))) * .01f; };
                auto& output                = core.config.output;
                output.smoke_density_scale  = number("smoke_density_scale");
                output.smoke_density_min    = number("smoke_density_min");
                output.smoke_density_clamp  = number("smoke_density_clamp");
                output.flames_density_scale = number("flames_density_scale");
                output.flames_density_min   = number("flames_density_min");
                output.fuel_density_scale   = std::get<bool>(read("element_fuel_level")) ? number("fuel_density_scale") : 0.f;
                output.fuel_density_min     = number("fuel_density_min");
            }
        core.config.output.colored_smoke_mode = core.config.advection.colored_smoke_mode;

        // ============================================================================
        // Bake and Upload Curves and Particle Gradients
        // ============================================================================
        if ((!curves_pending || advance_inputs) && (curves_pending || topology_changed || simulation_revision != graph.simulation_revision)) {
            int height = std::max(64, 12 + static_cast<int>(core.particles.sources.size()) * 7);
            std::vector<float> samples(256 * height);
            for (int row = 0; row < 12; ++row)
                for (int x = 0; x < 256; ++x) samples[row * 256 + x] = static_cast<float>(x / 255.0);
            for (auto index : plan.order)
                if (graph.nodes[index].kind == Kind::output && graph.nodes[index].enabled)
                    for (std::size_t curve = 0; curve < graph.nodes[index].curves.size(); ++curve) {
                        auto row = graph.nodes[index].curves[curve].samples();
                        std::copy(row.begin(), row.end(), samples.begin() + curve * 256);
                    }
            for (std::size_t i = 0; i < particle_nodes.size(); ++i) {
                const auto& item = graph.nodes[particle_nodes[i]];
                for (std::size_t curve = 0; curve < item.curves.size(); ++curve) {
                    auto row = item.curves[curve].samples();
                    std::copy(row.begin(), row.end(), samples.begin() + (12 + i * 7 + curve) * 256);
                }
            }
            scene.upload_curves(make_int2(256, height), samples);
            curves_pending = false;
        }
        std::vector<int> gradient_modes(particle_nodes.size(), -1);
        for (std::size_t i = 0; i < particle_nodes.size() && i < 5; ++i) {
            auto link = std::ranges::find_if(plan.connections, [&](const auto& edge) { return edge.target == particle_nodes[i] && edge.is_parameter && graph.nodes[edge.target].parameters[edge.parameter].key == "particles_initial_color" && graph.nodes[edge.source].kind == Kind::color_gradient && graph.nodes[edge.source].enabled; });
            if (link == plan.connections.end()) continue;
            const auto& item  = graph.nodes[link->source];
            gradient_modes[i] = std::get<int>(values.parameters[link->source][&item.parameter("color_gradient.color_space") - item.parameters.data()]);
        }
        if (topology_changed || simulation_revision != graph.simulation_revision || gradient_modes != particle_gradient_modes) {
            core.particles.gradient_flags = 0;
            std::vector<float4> gradients;
            for (std::size_t i = 0; i < gradient_modes.size(); ++i) {
                if (gradient_modes[i] < 0) continue;
                if (gradients.empty()) gradients.resize(256 * 64);
                auto link = std::ranges::find_if(plan.connections, [&](const auto& edge) { return edge.target == particle_nodes[i] && edge.is_parameter && graph.nodes[edge.target].parameters[edge.parameter].key == "particles_initial_color" && graph.nodes[edge.source].kind == Kind::color_gradient && graph.nodes[edge.source].enabled; });
                auto row  = bake_gradient(graph.nodes[link->source].gradient, gradient_modes[i]);
                for (std::size_t x = 0; x < row.size(); ++x) gradients[(7 + i) * 256 + x] = make_float4(row[x][0], row[x][1], row[x][2], row[x][3]);
                core.particles.gradient_flags |= 1u << (7 + i);
            }
            if (!gradients.empty()) core.particles.upload_gradients(make_int2(256, 64), gradients);
            particle_gradient_modes = std::move(gradient_modes);
        }

        // ============================================================================
        // Upload Scene Data and Finalize the Update
        // ============================================================================
        scene.upload();
        if (!scene.particles.empty()) {
            std::vector<pyro::ShapeParticleFeedback> feedback(scene.particles.size());
            scene.sample_shape_particles(core.grid.state.velocity, feedback, static_cast<float>(core.time + domain.timestep));
            for (auto& state : shape_particles) {
                const auto& item = graph.nodes[graph.node_index(state.id)];
                if (!item.enabled || !std::get<bool>(values.parameters[graph.node_index(state.id)][&item.parameter("shape_active") - item.parameters.data()])) continue;
                for (std::size_t i = 0; i < state.particles.size(); ++i) {
                    auto& particle              = state.particles[i];
                    const auto& value           = feedback[state.offset + i];
                    particle.feedback_collision = value.collision > 0;
                    particle.feedback_velocity  = make_float3(voxel_size * value.velocity.x, voxel_size * value.velocity.y, voxel_size * value.velocity.z);
                    particle.feedback_normal    = value.normal;
                    particle.feedback_position  = make_float3(voxel_size * value.position.x + static_cast<float>(domain.minimum[0]), voxel_size * value.position.y + static_cast<float>(domain.minimum[1]), voxel_size * value.position.z + static_cast<float>(domain.minimum[2]));
                }
            }
        }

        appearance.compile_surfaces(graph, values, std::span(emitter_ids.data(), scene.emitter_count), std::span(collider_ids.data(), scene.collider_count));
        simulation_revision = graph.simulation_revision;
        render_revision     = graph.render_revision;
    }
    void Runtime::refresh(const Graph& graph) {
        // ============================================================================
        // Apply Graph Changes at the Current Frame
        // ============================================================================
        if (graph.topology_revision != plan.topology_revision || graph.simulation_revision != simulation_revision || graph.render_revision != render_revision) {
            bool update_output = graph.topology_revision != plan.topology_revision || graph.simulation_revision != simulation_revision;
            apply(graph, timeline_time);
            if (update_output) {
                auto& core = *solver;
                pyro::ScalarOutput::finalize(core.grid, core.scene, core.config.output, core.grid.state.velocity, static_cast<float>(1.0 / core.config.timestep), static_cast<float>(core.time), core.config.fast_upscaler, core.stream);
                ++publication;
            }
        }
    }
    void Runtime::advance(const Graph& graph, unsigned int steps, bool profile_stages) {
        refresh(graph);
        if (!graph.nodes[plan.simulation].enabled) return;
        for (unsigned int i = 0; i < steps; ++i) {
            // ============================================================================
            // Advance Time and Prepare Step Inputs
            // ============================================================================
            timeline_time += 1.0 / static_cast<float>(1.0 / domain.timestep);
            if (plan.animated_simulation || plan.animated_rendering) values.evaluate(graph, plan, timeline_time, true);
            auto& simulation = graph.nodes[plan.simulation];
            auto read        = [&](std::string_view key) -> const Value& { return values.parameters[plan.simulation][&simulation.parameter(key) - simulation.parameters.data()]; };
            auto& core       = *solver;
            simulation_time += 1.0 / static_cast<float>(std::get<double>(read("simulation_fps")));
            if (plan.animated_simulation || plan.animated_rendering || core.particles.enabled || curves_pending) apply(graph, timeline_time, false, true);

            // ============================================================================
            // Refresh Frozen Simulation Output
            // ============================================================================
            if (std::get<bool>(read("freeze"))) {
                previous_shapes   = shapes;
                previous_position = values.evaluate_transform(graph, plan.simulation).position;
                core.time         = simulation_time;
                pyro::ScalarOutput::finalize(core.grid, core.scene, core.config.output, core.grid.state.velocity, static_cast<float>(1.0 / core.config.timestep), static_cast<float>(core.time), core.config.fast_upscaler, core.stream);
                ++publication;
                continue;
            }

            // ============================================================================
            // Begin Timing and Run the Solver Step
            // ============================================================================
            auto timing   = std::ranges::find_if(timings, [](const auto& sample) { return sample.frame == 0; });
            bool profiled = profile_stages && timing != timings.end();
            if (timing != timings.end()) {
                timing->profiled = profiled;
                if (profiled) {
                    if (!timing->stages) {
                        timing->residual_ready = ::cuda::event(core.device);
                        float2* residual{};
                        if (auto error = cudaMallocHost(&residual, sizeof(float2)); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                        timing->residual.reset(residual);
                        timing->stages.emplace(std::array{::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device)});
                    }
                    timing->sampled_at = std::chrono::steady_clock::now();
                }
                timing->begin.record(core.stream);
            }
            if (profiled) {
                std::array<cudaEvent_t, 7> events;
                for (std::size_t stage = 0; stage < events.size(); ++stage) events[stage] = (*timing->stages)[stage].get();
                core.advance<true>(events.data());
                profile_stages = false;
            } else core.advance();

            // ============================================================================
            // Finish the Step and Publish the Result
            // ============================================================================
            previous_shapes = shapes;
            for (auto& history : particle_transforms) {
                history.penultimate = history.previous;
                history.previous    = history.current;
            }
            previous_position = values.evaluate_transform(graph, plan.simulation).position;

            if (moving_shapes && !plan.animated_simulation) {
                auto clear_motion = [](auto& operations) {
                    for (auto& shape : operations) {
                        shape.previous_rot   = shape.rot;
                        shape.previous_pos   = shape.pos;
                        shape.previous_scale = shape.scale;
                        shape.is_moving      = 0;
                    }
                };
                clear_motion(solver->scene.emission_shapes);
                clear_motion(solver->scene.collision_shapes);
                clear_motion(solver->scene.mask_shapes);
                solver->scene.upload();
                moving_shapes = false;
            }
            if (moving_domain && !plan.animated_simulation) {
                auto offset                            = std::get<std::array<double, 3>>(read("advection.advection_offset"));
                core.config.advection.advection_offset = make_float3(static_cast<float>(offset[0]), static_cast<float>(offset[1]), static_cast<float>(offset[2]));
                moving_domain                          = false;
            }

            if (timing != timings.end()) {
                timing->end.record(solver->stream);
                if (profiled) {
                    core.pressure.measure_residual(core.grid, timing->residual.get(), core.pool);
                    timing->residual_ready.record(core.stream);
                }
                timing->frame = solver->frame;
            }
            ++publication;
        }

        collect();
    }
    void Runtime::collect() {
        // ============================================================================
        // Collect Completed GPU Timing and Residual Samples TODO: REVIEW
        // ============================================================================
        for (auto& timing : timings) {
            if (!timing.frame || !(timing.profiled ? timing.residual_ready.is_done() : timing.end.is_done())) continue;
            if (timing.frame > timed_frame) {
                gpu_ms      = static_cast<double>((timing.end - timing.begin).count()) * 1e-6;
                timed_frame = timing.frame;
            }
            if (timing.profiled && timing.frame > stage_frame) {
                const auto& events = *timing.stages;
                stage_step_ms      = timing.frame == timed_frame ? gpu_ms : static_cast<double>((timing.end - timing.begin).count()) * 1e-6;
                for (std::size_t stage = 0; stage < stage_ms.size(); ++stage) stage_ms[stage] = static_cast<double>((events[stage + 1] - events[stage]).count()) * 1e-6;
                stage_frame      = timing.frame;
                stage_sampled_at = timing.sampled_at;
                pressure_residual = *timing.residual;
            }
            timing.frame = 0;
        }
    }
}
