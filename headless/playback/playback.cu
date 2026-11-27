/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "graph/definitions/physics_bindings.hpp"
#include "playback.cuh"
#include "transform.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cuda/algorithm>
#include <math.cuh>
#include <stdexcept>

namespace headless {
    Playback::Playback(const node::Graph& graph, node::Plan compiled)
        : plan(std::move(compiled)),
          values(graph, plan, 0.0, true),
          domain(Domain::from_graph(graph, plan, values)),
          simulation_id(graph.nodes[plan.simulation].id),
          reset_revision(graph.reset_revision),
          previous_domain_position(values.evaluate_transform(graph, plan.simulation).position) {}
    pyro::Config Playback::solver_config(const node::Graph& graph) const {
        const auto index = plan.simulation;
        const auto& item = graph.nodes[index];
        pyro::Config settings{static_cast<float>(domain.voxel_size)};
        node::PhysicsBindings::bind_parameters(settings, [&](std::string_view key, auto& target) { compile_parameter(target, values.parameters[index][item.parameter_index(key)], key, settings.timestep, domain.voxel_size); });
        return settings;
    }
    void Playback::advance_timeline(const node::Graph& graph) {
        timeline_time += 1.0 / static_cast<float>(1.0 / domain.timestep);
        if (plan.animated_simulation || plan.animated_rendering) values.evaluate(graph, plan, timeline_time, true);
        simulation_time += 1.0 / static_cast<float>(std::get<double>(values.parameters[plan.simulation][plan.fps_slot]));
    }
    void Playback::apply_inputs(const node::Graph& graph, pyro::Solver& core, InputPhase phase, std::vector<pyro::DistanceOp>& output_masks) {
        auto& scene = core.scene;
        const bool advancing      = phase == InputPhase::advance;
        const bool preview_bursts = phase == InputPhase::refresh;

        // ============================================================================
        // Update Simulation Settings and Domain Motion
        // ============================================================================
        core.config            = solver_config(graph);
        domain.timestep        = core.config.timestep;
        const auto& simulation = graph.nodes[plan.simulation];
        auto position          = values.evaluate_transform(graph, plan.simulation).position;
        float3 movement        = make_float3(static_cast<float>(position[0] - previous_domain_position[0]), static_cast<float>(position[1] - previous_domain_position[1]), static_cast<float>(position[2] - previous_domain_position[2]));
        advection_offset       = core.config.advection.advection_offset;
        float fps              = static_cast<float>(1.0 / core.config.timestep);
        core.config.advection.advection_offset.x += fps * movement.x;
        core.config.advection.advection_offset.y += fps * movement.y;
        core.config.advection.advection_offset.z += fps * movement.z;
        domain.update_minimum(graph, plan, values, position);
        const auto& minimum                = domain.minimum;
        float voxel_size                   = static_cast<float>(domain.voxel_size);
        core.config.source.pressure_offset = make_float3((0.f - static_cast<float>(minimum[0])) / voxel_size, (0.f - static_cast<float>(minimum[1])) / voxel_size, (0.f - static_cast<float>(minimum[2])) / voxel_size);
        {
            auto read      = [&](std::string_view key) -> const node::Value& { return values.parameters[plan.simulation][simulation.parameter_index(key)]; };
            auto direction = std::get<std::array<double, 3>>(read("source.wind_direction"));
            double speed   = std::get<double>(read("source.wind_speed"));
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
        // Prepare Shapes and Reset Solver Shape Lists TODO: REVIEW
        // ============================================================================
        shapes.prepare(graph, plan, values, domain, advancing, core.time + domain.timestep, simulation_revision != graph.simulation_revision, scene.particles);

        scene.emission_shapes.clear();
        scene.collision_shapes.clear();

        // ============================================================================
        // Compile Forces and Set the Global Force Range
        // ============================================================================
        force_nodes.clear();
        scene.forces.clear();
        scene.particle_forces.clear();
        std::size_t slot = 0;
        for (const auto& edge : plan.incoming[plan.simulation]) {
            const auto index = edge.source;
            const auto& item = graph.nodes[index];
            if (edge.is_parameter || edge.port != node::Port::forces || item.kind != node::Kind::force_vorticles) continue;
            auto found           = std::ranges::find(vorticle_ids, item.id);
            std::size_t previous = found - vorticle_ids.begin();
            if (previous < slot) continue;
            if (found == vorticle_ids.end()) {
                core.vorticles.emplace_back(core.stream, core.pool);
                vorticle_ids.push_back(item.id);
            }
            if (previous != slot) {
                std::swap(core.vorticles[previous], core.vorticles[slot]);
                std::swap(vorticle_ids[previous], vorticle_ids[slot]);
            }
            auto& force   = core.vorticles[slot++];
            force.enabled = item.enabled && std::get<bool>(values.parameters[index][item.parameter_index("force_active")]);
            if (!force.enabled) continue;
            auto& config = force.config;
            auto read    = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            config.count = static_cast<int>(std::min(512.0, std::get<double>(read("count"))));
            config.seed  = static_cast<int>(std::get<double>(read("seed")));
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
            config.rotation                = Pose::rotation_from_degrees(transform.rotation);
            auto orientation               = std::get<std::array<double, 3>>(read("orientation_const"));
            config.orientation_const       = make_float3(static_cast<float>(orientation[0]), static_cast<float>(orientation[1]), static_cast<float>(orientation[2]));
            auto random                    = std::get<std::array<double, 3>>(read("randomize_position"));
            config.randomize_position      = make_float3(static_cast<float>(random[0] / domain.voxel_size), static_cast<float>(random[1] / domain.voxel_size), static_cast<float>(random[2] / domain.voxel_size));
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
        }
        core.vorticles.erase(core.vorticles.begin() + slot, core.vorticles.end());
        vorticle_ids.resize(slot);
        core.config.source.start_forces = 0;
        for (const auto& edge : plan.incoming[plan.simulation])
            if (!edge.is_parameter && edge.port == node::Port::forces) append_force(graph, scene, preview_bursts, edge.source, plan.simulation);
        core.config.source.num_forces = static_cast<int>(scene.forces.size());

        // ============================================================================
        // Build Emitters, Colliders, and Particle Settings
        // ============================================================================
        scene.emitter_count = scene.collider_count = 0;
        particle_sources.prepare(graph, values, core.particles, advancing);
        for (const auto& edge : plan.connections)
            if (edge.target == plan.simulation && !edge.is_parameter && graph.nodes[edge.source].enabled) {
                if (edge.port == node::Port::emitters && graph.nodes[edge.source].kind == node::Kind::emitter_particles) {
                    auto masks = shapes.append(graph, plan, values, domain, simulation_time, preview_bursts, edge.source, core.particles.shapes);
                    particle_sources.append(graph, plan, values, core.particles, edge.source, masks);
                } else if (edge.port == node::Port::emitters) {
                    if (scene.emitter_count == 8) throw std::runtime_error("The current solver supports eight active emitters");
                    const auto& item                   = graph.nodes[edge.source];
                    emitter_nodes[scene.emitter_count] = edge.source;
                    auto& emitter                      = scene.emitters[scene.emitter_count++];
                    emitter                            = {};
                    node::PhysicsBindings::bind_parameters(emitter, [&](std::string_view key, auto& field) {
                        if (key.ends_with("_tightness") || key == "emit_pulse_cycle" || key == "emit_pulse_active") return;
                        const auto& value = values.parameters[edge.source][item.parameter_index(key)];
                        if constexpr (std::is_same_v<std::decay_t<decltype(field)>, float>) {
                            if (key == "emit_active") field = std::get<bool>(value) ? 1.f : 0.f;
                            else {
                                double scale = key == "velocity_transfer" ? .05 : key.starts_with("fuel_") || key.starts_with("smoke_") || key == "divergence_rate" || key == "divergence_rnd_intensity" ? .01 : 1.0;
                                field        = static_cast<float>(std::get<double>(value) * scale);
                            }
                        } else if constexpr (std::is_same_v<std::decay_t<decltype(field)>, int>) {
                            if (key == "divergence_rnd_seed") field = static_cast<int>(std::get<double>(value));
                            else compile_parameter(field, value, key, core.config.timestep, domain.voxel_size);
                        } else compile_parameter(field, value, key, core.config.timestep, domain.voxel_size);
                    });
                    auto read       = [&](std::string_view key) -> const node::Value& { return values.parameters[edge.source][item.parameter_index(key)]; };
                    double duration = std::get<double>(read("burst_duration")), interval = std::get<double>(read("burst_interval"));
                    emitter.emit_pulse_cycle  = static_cast<float>(interval + duration);
                    emitter.emit_pulse_active = static_cast<float>(duration) / static_cast<float>(duration + interval + .001);
                    constexpr std::string_view channels[]{"temperature_emission_type", "fuel_emission_type", "smoke_emission_type"};
                    float* strength[]{&emitter.temperature_strength, &emitter.fuel_strength, &emitter.smoke_strength};
                    float* rate[]{&emitter.temperature_rate, &emitter.fuel_rate, &emitter.smoke_rate};
                    float* maximum[]{&emitter.temperature_max, &emitter.fuel_max, &emitter.smoke_max};
                    float* tightness[]{&emitter.temperature_tightness, &emitter.fuel_tightness, &emitter.smoke_tightness};
                    for (int channel = 0; channel < 3; ++channel) {
                        int method = std::get<int>(read(channels[channel]));
                        if (method != 3) *strength[channel] = 0;
                        if (method == 0 || method == 3) *rate[channel] = 0;
                        if (method < 2) *maximum[channel] = 100000.f;
                        *tightness[channel] = method == 3 ? 1.f : 0.f;
                    }
                    auto range           = shapes.append(graph, plan, values, domain, simulation_time, preview_bursts, edge.source, scene.emission_shapes);
                    emitter.start_shapes = range.first;
                    emitter.num_shapes   = range.second;
                    if (range.second == 0) {
                        --scene.emitter_count;
                        continue;
                    }
                    emitter.start_forces = static_cast<int>(scene.forces.size());
                    for (const auto& local : plan.connections)
                        if (local.target == edge.source && !local.is_parameter && local.port == node::Port::forces) append_force(graph, scene, preview_bursts, local.source, edge.source);
                    emitter.num_forces = static_cast<int>(scene.forces.size()) - emitter.start_forces;
                } else if (edge.port == node::Port::colliders) {
                    if (scene.collider_count == 8) throw std::runtime_error("The current solver supports eight active colliders");
                    const auto& item                     = graph.nodes[edge.source];
                    collider_nodes[scene.collider_count] = edge.source;
                    auto& collider                       = scene.colliders[scene.collider_count++];
                    collider                             = {};
                    auto read                            = [&](std::string_view key) -> const node::Value& { return values.parameters[edge.source][item.parameter_index(key)]; };
                    collider.collider_active             = std::get<bool>(read("collider_active")) && !std::get<bool>(read("ignore_collisions")) ? 1.f : 0.f;
                    int mode                             = std::get<int>(read("mode"));
                    float transfer                       = static_cast<float>(std::get<double>(read("velocity_transfer")) * .01);
                    collider.velocity_transfer_volume    = mode == 2 ? 0.f : transfer;
                    collider.velocity_transfer_particle  = mode == 1 ? 0.f : transfer;
                    collider.flags                       = collider.collider_active > 0 ? 8u | (mode != 2 ? 16u : 0u) | (mode != 1 ? 32u : 0u) : 0u;
                    auto range                           = shapes.append(graph, plan, values, domain, simulation_time, preview_bursts, edge.source, scene.collision_shapes);
                    collider.start_shapes                = range.first;
                    collider.num_shapes                  = range.second;
                    if (range.second == 0) --scene.collider_count;
                }
            }
        core.particles.enabled = !core.particles.sources.empty();
        core.particles.inject  = std::ranges::any_of(core.particles.sources, [](const auto& source) { return source.spawn.inject_components; });
        if (core.particles.enabled) {
            const auto& simulation = graph.nodes[plan.simulation];
            auto read              = [&](std::string_view key) -> const node::Value& { return values.parameters[plan.simulation][simulation.parameter_index(key)]; };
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

        particle_sources.upload_curves(graph, plan, values, core.particles, scene.curves, core.stream, advancing, simulation_revision != graph.simulation_revision);

        // ============================================================================
        // Upload Scene Data and Finalize the Update
        // ============================================================================
        scene.upload();
        if (phase != InputPhase::refresh && !scene.particles.empty()) {
            std::vector<pyro::ShapeParticleFeedback> feedback(scene.particles.size());
            scene.sample_shape_particles(core.grid.state.velocity, feedback, static_cast<float>(core.time + domain.timestep));
            shapes.apply_feedback(graph, values, domain, feedback);
        }

        // ============================================================================
        // Evaluate Output Masks Before Committing Shape History
        // ============================================================================
        output_masks.clear();
        for (auto index : plan.order) {
            if (graph.nodes[index].kind != node::Kind::output || !graph.nodes[index].enabled) continue;
            output_masks.clear();
            shapes.append(graph, plan, values, domain, simulation_time, preview_bursts, index, output_masks);
        }
        if (phase == InputPhase::initialize) commit_pose(graph);
        simulation_revision = graph.simulation_revision;
    }

    void Playback::commit_pose(const node::Graph& graph) {
        previous_domain_position = values.evaluate_transform(graph, plan.simulation).position;
        shapes.commit_pose();
    }
    void Playback::commit_step(const node::Graph& graph, pyro::Solver& core, std::span<pyro::DistanceOp> output_masks) {
        commit_pose(graph);
        particle_sources.commit_transforms(core.particles);
        if (plan.animated_simulation) return;

        // ============================================================================
        // Settle Static Motion After Its Single Physics Step TODO: REVIEW
        // ============================================================================
        core.config.advection.advection_offset = advection_offset;
        if (!shapes.moving) return;
        auto settle = [](std::span<pyro::DistanceOp> operations) {
            bool changed = false;
            for (auto& op : operations) {
                if (!op.is_moving) continue;
                op.previous_pos   = op.pos;
                op.previous_rot   = op.rot;
                op.previous_scale = op.scale;
                op.is_moving      = 0;
                if (op.type == 0) {
                    op.params[1] = 0.f;
                    op.params[2] = op.params[0];
                }
                changed = true;
            }
            return changed;
        };
        auto upload = [&](auto& host, auto& device) {
            if (settle(host)) ::cuda::copy_bytes(core.stream, ::cuda::std::span(host.data(), host.size()), ::cuda::std::span(device.data(), host.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
        };
        upload(core.scene.emission_shapes, core.scene.emission_storage);
        upload(core.scene.collision_shapes, core.scene.collision_storage);
        settle(core.particles.shapes);
        settle(output_masks);
        shapes.moving = false;
    }

    template <typename T>
    void Playback::compile_parameter(T& target, const node::Value& value, std::string_view key, double timestep, double voxel_size) {
        if constexpr (std::is_same_v<T, float3>) {
            if (key == "advection.advection_offset" || key == "source.wind_direction" || key == "source.wind_randomization") {
                const auto& vector = std::get<std::array<double, 3>>(value);
                target             = make_float3(static_cast<float>(vector[0]), static_cast<float>(vector[1]), static_cast<float>(vector[2]));
                return;
            }
        } else if constexpr (std::is_same_v<T, float2>) {
            if (key == "vorticity.vorticity_smoke_thresholds") {
                auto range = std::get<std::array<float, 2>>(value);
                target     = make_float2(range[0] * .01f, range[1] * .01f);
                return;
            }
        } else if constexpr (std::is_same_v<T, float>) {
            if (const auto* authored = std::get_if<double>(&value)) {
                const double number = *authored;
                if (key == "pressure.collider_removal_amplifier") target = 1.f - static_cast<float>(number / 100.0);
                else if (key == "vorticity.vorticity_ramp") target = 1.f / static_cast<float>(number);
                else if (key.starts_with("dissipation.")) target = std::pow(static_cast<float>(1.0 - number * .01), static_cast<float>(timestep));
                else if (key == "source.flames_oxygen_weight") target = static_cast<float>(1.0 - number * .01);
                else if (key == "source.extinction_smoke_temperature") target = static_cast<float>(number + .001);
                else if (key == "source.overall_gravity") target = static_cast<float>(((number * voxel_size) * .1) * .01);
                else if (key == "source.smoke_dissipation" || key == "source.fuel_dissipation" || key == "source.flames_dissipation") target = static_cast<float>(number) * static_cast<float>(timestep);
                else if (node::PhysicsBindings::uses_source_percentage(key)) target = static_cast<float>(number * .01);
                else if (key == "vorticity.large_vorticity") target = (static_cast<float>(number) * .01f) * .25f;
                else if (key.starts_with("vorticity.")) target = static_cast<float>(number) * .01f;
                else if (key.starts_with("pressure.")) target = static_cast<float>(number / 100.0);
                else target = static_cast<float>(number);
                return;
            }
        } else if constexpr (std::is_same_v<T, double>) {
            if (key == "simulation_fps") {
                target = 1.0 / std::get<double>(value);
                return;
            }
        }
        node::PhysicsBindings::assign_native(target, value);
    }

    void Playback::append_force(const node::Graph& graph, pyro::Scene& scene, bool preview_bursts, std::size_t index, std::size_t parent) {
        const float voxel_size = static_cast<float>(domain.voxel_size);
        const auto& item       = graph.nodes[index];
        if (!item.enabled || item.kind == node::Kind::force_vorticles) return;
        auto read = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
        if (!std::get<bool>(read("force_active"))) return;
        const bool global = parent == plan.simulation;
        int mode          = std::get<int>(read("mode"));
        if (!global && mode == 2) return;

        pyro::Force force{};
        auto number = [&](std::string_view key) { return std::get<double>(read(key)); };
        force.type  = item.kind == node::Kind::force_point ? 0 : item.kind == node::Kind::force_line ? 1 : item.kind == node::Kind::force_noise ? 2 : 3;
        force.rot   = make_float4(0, 0, 0, 1);
        if (item.kind != node::Kind::force_point) force.rot = Pose::rotation_from_degrees(std::get<std::array<double, 3>>(read("rotation")));
        auto origin = std::get<std::array<double, 3>>(read("position"));
        force.pos   = make_float3(static_cast<float>(origin[0]), static_cast<float>(origin[1]), static_cast<float>(origin[2]));
        if (item.kind == node::Kind::force_noise) {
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
            force.scale = item.kind == node::Kind::force_point ? static_cast<float>(number("additional_pressure_rate") * .01) : static_cast<float>(number("additional_pressure_rate")) * .01f;
            if (item.kind == node::Kind::force_point) force.params[0] = static_cast<float>(number("repel_strength"));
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
            force.params[6] = falloff == 0 ? 1.f : static_cast<float>(number("falloff_distance") / domain.voxel_size);
            force.params[7] = falloff == 0 ? 0.f : static_cast<float>(number("falloff_inner_bound") / domain.voxel_size);
            if (item.kind == node::Kind::force_line) force.params[8] = std::get<bool>(read("use_segment")) ? static_cast<float>(std::max(0.0, number("segment_length") / domain.voxel_size)) : -1.f;
            if (item.kind == node::Kind::force_toroidal) force.params[8] = static_cast<float>(number("radius") / domain.voxel_size);
        }
        if (item.kind != node::Kind::force_noise) {
            force.chaos_params[0] = static_cast<float>(domain.voxel_size * (1.0 / std::max(.001, number("chaos_scale"))));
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
        if (!global) {
            const auto parent_pose = Pose::from_transform(values.evaluate_transform(graph, parent));
            const auto pose        = parent_pose.compose({force.pos, force.rot});
            force.pos              = pose.position;
            force.rot              = pose.rotation;
        }
        force.pos          = make_float3((force.pos.x - static_cast<float>(domain.minimum[0])) / voxel_size, (force.pos.y - static_cast<float>(domain.minimum[1])) / voxel_size, (force.pos.z - static_cast<float>(domain.minimum[2])) / voxel_size);
        auto range         = shapes.append(graph, plan, values, domain, simulation_time, preview_bursts, index, scene.emission_shapes);
        force.start_shapes = range.first;
        force.num_shapes   = range.second;
        if (mode != 2) {
            scene.forces.push_back(force);
            force_nodes.push_back(index);
        }
        if (global && mode != 1) scene.particle_forces.push_back(force);
    }
}
