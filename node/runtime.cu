#include "../solver/math.cuh"
#include "../solver/shape_particles.cuh"
#include "runtime.cuh"
#include "schema.cuh"
#include "transform.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <cuda/algorithm>
#include <functional>
#include <numbers>
#include <stdexcept>
namespace node {
    void GeometryState::capture_history() {
        previous                 = current;
        previous_import          = current_import;
        previous_bones           = current_bones;
        committed_vertex_offsets = vertex_offsets;
        sampled_vertices         = pending_sampled_vertices;
    }
    Runtime::Runtime(const Graph& graph) {
        plan = compile(graph);
        evaluate(graph, plan, 0, values, true);
        domain            = describe_domain(graph, plan, values);
        previous_position = evaluate_transform(graph, plan, values, plan.simulation).position;
        simulation_id     = graph.nodes[plan.simulation].id;
        appearance        = describe_appearance(graph, plan, values);
        pyro::Config settings;
        bind_parameters(settings, [&](std::string_view key, auto& value) {
            auto& parameters = graph.nodes[plan.simulation].parameters;
            auto p           = std::ranges::find(parameters, key, &Parameter::key) - parameters.begin();
            compile_parameter(value, values.parameters[plan.simulation][p], key, domain.timestep, domain.voxel_size);
        });
        settings.voxel_size = domain.voxel_size;
        solver.emplace(make_int3(domain.size[0], domain.size[1], domain.size[2]), domain.pressure_levels, settings);
        for (auto& timing : timings) {
            timing.begin = ::cuda::timed_event(solver->device);
            timing.end   = ::cuda::timed_event(solver->device);
        }
        cudaDeviceProp properties;
        if (auto error = cudaGetDeviceProperties(&properties, solver->device.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        std::memcpy(device_uuid.data(), properties.uuid.bytes, device_uuid.size());
        reset_revision = graph.reset_revision;
        apply(graph, 0, false);
        pyro::finalize_scalars(solver->grid, solver->scene, solver->config.output, solver->grid.state.velocity, static_cast<float>(1.0 / solver->config.timestep), 0, solver->config.fast_upscaler, solver->stream);
        previous_shapes = shapes;
        for (auto& geometry : geometries) geometry.capture_history();
        for (int i = 0; i < domain.warmup_steps; ++i) advance(graph, 1);
    }
    void Runtime::apply(const Graph& graph, double time, bool evaluate_parameters, bool advance_inputs) {
        bool topology_changed = plan.topology_revision != graph.topology_revision;
        if (topology_changed || simulation_revision != graph.simulation_revision || render_revision != graph.render_revision) plan = compile(graph);
        if (graph.nodes[plan.simulation].id != simulation_id || graph.reset_revision != reset_revision) throw std::runtime_error("Recreate Runtime after changing the Simulation or its domain");
        if (evaluate_parameters) evaluate(graph, plan, time, values);
        appearance = describe_appearance(graph, plan, values);
        if (!topology_changed && simulation_revision == graph.simulation_revision && !plan.animated_simulation && !moving_geometry && !curves_pending) {
            render_revision = graph.render_revision;
            return;
        }
        shapes.clear();
        moving_shapes    = false;
        auto& core       = *solver;
        auto& scene      = core.scene;
        auto read_native = [&](auto& target, std::size_t index) {
            if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Force>) {
                compile_force(target, graph.nodes[index], values.parameters[index], domain.voxel_size);
                if (std::get<bool>(values.parameters[index][&parameter(graph.nodes[index], "parent_control") - graph.nodes[index].parameters.data()])) {
                    auto transform = evaluate_transform(graph, plan, values, index);
                    target.pos     = make_float3(static_cast<float>(transform.position[0]), static_cast<float>(transform.position[1]), static_cast<float>(transform.position[2]));
                    for (auto& angle : transform.rotation) angle = ((angle * std::numbers::pi) / 180.0) * .5;
                    target.rot = rotation_quaternion(transform.rotation);
                }
                return;
            } else if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::OutputConfig>) {
                compile_output(target, graph.nodes[index], values.parameters[index], domain.voxel_size, core.config.advection.colored_smoke_mode);
                return;
            } else if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::DistanceOp>) {
                auto kind = graph.nodes[index].kind;
                if (kind == Kind::shape) {
                    compile_primitive(target, graph.nodes[index], values.parameters[index]);
                    if (std::get<bool>(values.parameters[index][&parameter(graph.nodes[index], "parent_control") - graph.nodes[index].parameters.data()])) {
                        auto transform = evaluate_transform(graph, plan, values, index);
                        target.pos     = make_float3(static_cast<float>(transform.position[0]), static_cast<float>(transform.position[1]), static_cast<float>(transform.position[2]));
                        for (auto& angle : transform.rotation) angle = ((angle * std::numbers::pi) / 180.0) * .5;
                        target.rot = rotation_quaternion(transform.rotation);
                    }
                } else if (kind == Kind::shape_noise) compile_noise_shape(target, graph.nodes[index], values.parameters[index]);
                else compile_shape_operator(target, graph.nodes[index], values.parameters[index]);
                return;
            } else if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Collider>) {
                const auto& item                  = graph.nodes[index];
                auto read                         = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
                target.collider_active            = std::get<bool>(read("collider_active")) && !std::get<bool>(read("ignore_collisions")) ? 1.f : 0.f;
                int mode                          = std::get<int>(read("mode"));
                float transfer                    = static_cast<float>(std::get<double>(read("velocity_transfer")) * .01);
                target.velocity_transfer_volume   = mode == 2 ? 0.f : transfer;
                target.velocity_transfer_particle = mode == 1 ? 0.f : transfer;
                target.flags                      = 3u | (target.collider_active > 0 ? 8u | (mode != 2 ? 16u : 0u) | (mode != 1 ? 32u : 0u) : 0u);
                return;
            } else {
                bind_parameters(target, [&](std::string_view key, auto& value) {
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
                    compile_parameter(value, values.parameters[index][p], key, core.config.timestep, domain.voxel_size);
                });
                if constexpr (std::is_same_v<std::decay_t<decltype(target)>, pyro::Emitter>) {
                    const auto& item = graph.nodes[index];
                    auto read        = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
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
        read_native(core.config, plan.simulation);
        domain.timestep        = core.config.timestep;
        auto minimum           = describe_domain(graph, plan, values).minimum;
        const auto& simulation = graph.nodes[plan.simulation];
        auto position          = evaluate_transform(graph, plan, values, plan.simulation).position;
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
            auto read              = [&](std::string_view key) -> const Value& { return values.parameters[plan.simulation][&parameter(simulation, key) - simulation.parameters.data()]; };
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
        bool had_geometry                     = !geometries.empty();
        auto uses_geometry                    = [&](const Node& item) {
            if (!item.enabled || item.kind != Kind::import_geometry) return false;
            auto index = node_index(graph, item.id);
            return plan.simulation_nodes[index] && std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.output < 5; });
        };
        if (std::ranges::any_of(geometries, [&](const auto& state) { return !std::ranges::any_of(graph.nodes, [&](const auto& item) { return item.id == state.id && uses_geometry(item) && state.asset == item.geometry; }); })) {
            core.stream.sync();
            std::erase_if(geometries, [&](const auto& state) { return !std::ranges::any_of(graph.nodes, [&](const auto& item) { return item.id == state.id && uses_geometry(item) && state.asset == item.geometry; }); });
        }
        moving_geometry = false;
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!uses_geometry(item)) continue;
            auto found = std::ranges::find(geometries, item.id, &GeometryState::id);
            if (found == geometries.end()) {
                std::vector<pyro::MeshVertex> vertices;
                for (const auto& mesh : item.geometry->meshes) vertices.insert(vertices.end(), mesh.vertices.begin(), mesh.vertices.end());
                bool deforming = std::ranges::any_of(item.geometry->meshes, &GeometryMesh::deforming);
                found          = geometries.emplace(geometries.end(), item.id, item.geometry, pyro::Geometry(core.pool, core.stream, ::cuda::std::span<const pyro::MeshVertex>(vertices.data(), vertices.size()), core.grid.size, static_cast<unsigned int>(item.geometry->bones.size()), deforming));
            }
            auto& state             = *found;
            auto read               = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
            auto imported_transform = compile_import_transform(item, values.parameters[index]);
            auto import_matrix      = compose_transform(imported_transform.scale, imported_transform.position, imported_transform.rotation);
            unsigned int offset     = 0;
            bool initial            = state.previous.empty();
            state.current_import    = import_matrix;
            if (initial) state.previous_import = import_matrix;
            if (initial) state.previous.resize(state.asset->meshes.size());
            state.current.resize(state.asset->meshes.size());
            state.vertex_offsets.resize(state.asset->meshes.size());
            if (initial) state.sampled_vertices.assign(state.asset->meshes.size(), false);
            state.pending_sampled_vertices = state.sampled_vertices;
            if (!state.asset->bones.empty()) {
                auto count         = state.asset->bones.size();
                bool initial_bones = state.current_bones.empty();
                state.current_bones.resize(count);
                int animation_index = std::get<int>(read("animation_index"));
                bool animated       = std::get<bool>(read("animated")) && animation_index >= 0 && !state.asset->animations.empty();
                AnimationSample frame;
                if (animated) frame = sample_animation(state.asset->animations[animation_index], item, values.parameters[index], time);
                std::vector<float4> masks(count, make_float4(1, 1, 1, 1));
                for (std::size_t bone = 0; bone < count; ++bone) {
                    std::array<float, 16> matrix;
                    if (animated) {
                        const auto& animation = state.asset->animations[animation_index];
                        const auto& a         = animation.skinning[frame.first * count + bone];
                        const auto& b         = animation.skinning[frame.second * count + bone];
                        for (int component = 0; component < 16; ++component) matrix[component] = b[component] * frame.weight + a[component] * (1.f - frame.weight);
                    } else if (initial_bones) matrix = multiply_transform(state.asset->bones[bone].rest, state.asset->bones[bone].inverse_bind);
                    if (animated || initial_bones) state.current_bones[bone] = std::bit_cast<::cuda::std::array<float4, 4>>(matrix);
                    for (int mask = 0; mask < 4; ++mask)
                        if (std::get<int>(read("mask_modes." + std::to_string(mask))) == 1) pyro::component(masks[bone], mask) = std::ranges::find(item.mask_bones[mask], bone) != item.mask_bones[mask].end() ? 1.f : 0.f;
                }
                if (state.previous_bones.empty()) state.previous_bones = state.current_bones;
                moving_geometry |= std::memcmp(state.current_bones.data(), state.previous_bones.data(), count * 64) != 0;
                ::cuda::copy_bytes(core.stream, ::cuda::std::span<const ::cuda::std::array<float4, 4>>(state.current_bones.data(), count), ::cuda::std::span(state.gpu.current_bones.data(), count), {.src_access_order = ::cuda::source_access_order::during_api_call});
                ::cuda::copy_bytes(core.stream, ::cuda::std::span<const ::cuda::std::array<float4, 4>>(state.previous_bones.data(), count), ::cuda::std::span(state.gpu.previous_bones.data(), count), {.src_access_order = ::cuda::source_access_order::during_api_call});
                ::cuda::copy_bytes(core.stream, ::cuda::std::span<const float4>(masks.data(), count), ::cuda::std::span(state.gpu.bone_masks.data(), count), {.src_access_order = ::cuda::source_access_order::during_api_call});
            }
            for (std::size_t mesh_index = 0; mesh_index < state.asset->meshes.size(); ++mesh_index) {
                const auto& mesh          = state.asset->meshes[mesh_index];
                bool skinned              = mesh.skinned && std::get<bool>(read("animated")) && std::get<int>(read("animation_index")) >= 0 && !state.asset->animations.empty();
                state.current[mesh_index] = multiply_transform(import_matrix, sample_asset_transform(*state.asset, item, values.parameters[index], mesh_index, time));
                if (initial) state.previous[mesh_index] = skinned ? state.current[mesh_index] : std::array<float, 16>{};
                const auto& current  = skinned ? import_matrix : state.current[mesh_index];
                const auto& previous = skinned ? state.previous_import : state.previous[mesh_index];
                auto normal          = inverse_transpose(current);
                moving_geometry |= state.previous[mesh_index] != state.current[mesh_index] || state.previous_import != import_matrix;
                pyro::MeshTransform config{};
                std::memcpy(config.current.data(), current.data(), sizeof(current));
                std::memcpy(config.previous.data(), previous.data(), sizeof(previous));
                std::memcpy(config.normal.data(), normal.data(), sizeof(normal));
                config.voxel_scale    = 1.f / static_cast<float>(domain.voxel_size);
                config.current_offset = config.previous_offset = offset;
                config.skinned                                 = skinned;
                if (mesh.deforming) {
                    auto count          = static_cast<unsigned int>(state.gpu.transformed.size());
                    int animation_index = std::get<int>(read("animation_index"));
                    bool animated       = std::get<bool>(read("animated")) && animation_index >= 0 && !state.asset->animations[animation_index].meshes[mesh_index].vertices.empty();
                    auto& offsets       = state.vertex_offsets[mesh_index];
                    offsets             = initial ? std::array<unsigned int, 2>{0, 0} : animated ? std::array<unsigned int, 2>{count - state.committed_vertex_offsets[mesh_index][0], state.committed_vertex_offsets[mesh_index][0]} : state.committed_vertex_offsets[mesh_index];
                    if (animated && !state.sampled_vertices[mesh_index]) offsets[1] = offsets[0];
                    state.pending_sampled_vertices[mesh_index] = state.sampled_vertices[mesh_index] || animated;
                    config.current_offset += offsets[0];
                    config.previous_offset += offsets[1];
                    if (animated) {
                        const auto& animation = state.asset->animations[animation_index];
                        auto frame            = sample_animation(animation, item, values.parameters[index], time);
                        const auto& a         = animation.meshes[mesh_index].vertices[frame.first];
                        const auto& b         = animation.meshes[mesh_index].vertices[frame.second];
                        ::cuda::copy_bytes(core.stream, ::cuda::std::span<const pyro::MeshVertex>(a.data(), a.size()), ::cuda::std::span(state.gpu.vertices.data() + config.current_offset, a.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
                        if (frame.weight != 0.f) {
                            ::cuda::copy_bytes(core.stream, ::cuda::std::span<const pyro::MeshVertex>(b.data(), b.size()), ::cuda::std::span(state.gpu.vertices.data() + count * 2 + offset, b.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
                            state.gpu.interpolate(config.current_offset, static_cast<unsigned int>(a.size()), frame.weight, core.stream);
                        }
                    }
                }
                for (int mask = 0; mask < 4; ++mask) {
                    bool selected                           = std::get<int>(read("mask_modes." + std::to_string(mask))) == 1 || std::ranges::find(item.mask_meshes[mask], mesh_index) != item.mask_meshes[mask].end();
                    pyro::component(config.mesh_mask, mask) = selected ? 1.f : 0.f;
                    for (int channel = 0; channel < 4; ++channel) {
                        bool enabled                                         = std::get<bool>(read("mask_colors." + std::to_string(mask) + "." + std::to_string(channel)));
                        pyro::component(config.color_weights[mask], channel) = enabled ? 1.f : 0.f;
                        if (enabled) pyro::component(config.color_mask, mask) = 1.f;
                        pyro::component(config.references[mask], channel) = static_cast<float>(std::get<double>(read("mask_refs." + std::to_string(mask) + "." + std::to_string(channel))));
                    }
                }
                state.gpu.transform(config, offset, static_cast<unsigned int>(mesh.vertices.size()), core.stream);
                offset += static_cast<unsigned int>(mesh.vertices.size());
            }
            float thickness = static_cast<float>(std::max(std::get<double>(read("thickness_collision")), std::get<double>(read("thickness_emission"))) / domain.voxel_size);
            state.gpu.voxelize(make_float3(-static_cast<float>(domain.minimum[0]), -static_cast<float>(domain.minimum[1]), -static_cast<float>(domain.minimum[2])), 1.f / static_cast<float>(domain.voxel_size), thickness, core.stream);
            auto slot                      = static_cast<std::size_t>(found - geometries.begin());
            scene.animation_velocity[slot] = state.gpu.velocity_distance;
            scene.animation_mask[slot]     = state.gpu.mask;
        }
        if (had_geometry || !geometries.empty()) {
            std::array<const pyro::Geometry*, 4> sources{};
            for (std::size_t i = 0; i < geometries.size(); ++i) sources[i] = &geometries[i].gpu;
            pyro::merge_geometry_collision(core.grid.voxelization_groups, ::cuda::std::span<const pyro::Geometry* const>(sources.data(), geometries.size()), core.stream);
        }
        values.asset_time   = time;
        core.config.output  = {};
        scene.emitter_count = scene.collider_count = 0;
        scene.emission_shapes.clear();
        scene.collision_shapes.clear();
        scene.mask_shapes.clear();
        scene.forces.clear();
        scene.particle_forces.clear();
        std::erase_if(particle_transforms, [&](const auto& state) { return std::ranges::none_of(graph.nodes, [&](const auto& item) { return item.id == state.id && (item.kind == Kind::shape || item.kind == Kind::emitter_particles); }); });
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            if (item.kind != Kind::shape && item.kind != Kind::emitter_particles) continue;
            auto transform = evaluate_transform(graph, plan, values, index);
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
        scene.particles.clear();
        std::erase_if(shape_particles, [&](const auto& state) { return std::ranges::none_of(graph.nodes, [&](const auto& item) { return item.kind == Kind::shape_particles && item.id == state.id; }); });
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            if (item.kind != Kind::shape_particles) continue;
            auto state = std::ranges::find(shape_particles, item.id, &ShapeParticlesState::id);
            if (state == shape_particles.end()) {
                state = shape_particles.emplace(shape_particles.end(), ShapeParticlesState{item.id});
                state->has_bursted = core.frame == 0 && !advance_inputs;
            }
            auto config    = compile_shape_particles(item, values.parameters[index], evaluate_transform(graph, plan, values, index));
            float timestep = static_cast<float>(domain.timestep);
            float3 minimum = make_float3(static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2]));
            float3 maximum = make_float3(minimum.x + core.grid.size.x * voxel_size, minimum.y + core.grid.size.y * voxel_size, minimum.z + core.grid.size.z * voxel_size);
            if (advance_inputs) {
                std::swap(config.curves, state->curves);
                advance_shape_particles(config, *state, core.time + domain.timestep, timestep, minimum, maximum, core.frame == 0);
                std::swap(config.curves, state->curves);
            }
            if (plan.simulation_nodes[index]) state->curves = config.curves;
            append_shape_particles(config, *state, voxel_size, make_float3(-minimum.x, -minimum.y, -minimum.z), scene.particles);
        }
        auto root_transform = [&](std::size_t index) {
            const auto& item = graph.nodes[index];
            auto transform   = evaluate_transform(graph, plan, values, index);
            auto position    = transform.position;
            auto angles      = transform.rotation;
            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            return std::pair{make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2])), rotation_quaternion(angles)};
        };
        std::function<void(std::size_t, std::vector<pyro::DistanceOp>&, float3, float4, float3, float4, bool, std::uint64_t, std::size_t)> append_shape;
        append_shape = [&](std::size_t index, std::vector<pyro::DistanceOp>& destination, float3 parent_position, float4 parent_rotation, float3 previous_parent_position, float4 previous_parent_rotation, bool parent_animated, std::uint64_t instance, std::size_t output) {
            const auto& item = graph.nodes[index];
            bool active      = item.enabled && (item.kind == Kind::import_geometry || std::get<bool>(values.parameters[index][&parameter(item, "shape_active") - item.parameters.data()]));
            if (item.kind == Kind::import_geometry) {
                if (!item.enabled) return;
                auto entry = std::ranges::find(geometries, item.id, &GeometryState::id);
                pyro::DistanceOp operation{};
                operation.type = 16;
                operation.rot = operation.previous_rot = make_float4(0, 0, 0, 1);
                operation.scale = operation.previous_scale = 1;
                operation.params[0]                        = static_cast<float>(std::get<double>(values.parameters[index][&parameter(item, "thickness_collision") - item.parameters.data()]));
                operation.params[2]                        = static_cast<float>(std::get<double>(values.parameters[index][&parameter(item, "thickness_emission") - item.parameters.data()]));
                operation.params[3]                        = std::bit_cast<float>(static_cast<int>(output) - 1);
                operation.params[4]                        = std::bit_cast<float>(static_cast<int>(entry - geometries.begin()));
                destination.push_back(operation);
                return;
            }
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
                        append_shape(edge.source, destination, parent_position, parent_rotation, previous_parent_position, previous_parent_rotation, parent_animated, instance, edge.output);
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
                auto read = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
                pyro::DistanceOp operation{};
                auto [position, rotation] = root_transform(index);
                auto offset               = rotate_position(position, parent_rotation);
                operation.pos             = make_float3(offset.x + parent_position.x, offset.y + parent_position.y, offset.z + parent_position.z);
                operation.rot             = quaternion_product(parent_rotation, rotation);
                operation.previous_pos    = operation.pos;
                operation.previous_rot    = operation.rot;
                operation.scale = operation.previous_scale = 1;
                auto before = std::ranges::find(previous_shapes, instance, &ShapeState::id);
                if (before != previous_shapes.end()) {
                    operation.previous_pos = before->value.pos;
                    operation.previous_rot = before->value.rot;
                }
                if (std::ranges::find(shapes, instance, &ShapeState::id) == shapes.end()) shapes.push_back({instance, operation, 0});
                bool main_connected                        = std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && edge.output == 0; });
                operation.type                             = main_connected ? std::get<bool>(read("capsules")) ? 14 : 13 : 17;
                operation.params[0]                        = fps;
                operation.params[5]                        = static_cast<float>(std::get<double>(read("force_pc")) * .01);
                operation.params[6]                        = static_cast<float>(std::get<double>(read("capsules_stretching")) * .01);
                operation.particles_info                   = static_cast<int>((state->offset << 16) | state->particles.size());
                destination.push_back(operation);
                return;
            }
            if (item.kind == Kind::shape_burst) {
                BurstConfig config;
                bind_parameters(config, [&](std::string_view key, auto& value) {
                    auto p = &parameter(item, key) - item.parameters.data();
                    assign_native(value, values.parameters[index][p]);
                });
                auto transform  = evaluate_transform(graph, plan, values, index);
                config.position = transform.position;
                config.rotation = transform.rotation;
                config.growth   = sample_curve(item.curves[0].keys);
                auto state      = std::ranges::find(bursts, item.id, &std::pair<std::uint64_t, BurstState>::first);
                if (state == bursts.end()) state = bursts.emplace(bursts.end(), item.id, BurstState{});
                append_burst(config, state->second, playback.time, static_cast<float>(1.0 / core.config.timestep), domain.voxel_size, parent_position, parent_rotation, destination);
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
            double sphere_radius = item.kind == Kind::shape ? std::get<double>(values.parameters[index][&parameter(item, "sphere_radius") - item.parameters.data()]) : 0;
            if (item.kind == Kind::shape && value.type == 0) {
                bool trace = std::get<bool>(values.parameters[index][&parameter(item, "sphere_trace") - item.parameters.data()]);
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
            bool tethered_force    = definition(item.kind).outputs.front().payload == Payload::force && std::get<bool>(values.parameters[target][&parameter(item, "tether_shape") - item.parameters.data()]);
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
                    append_shape(edge.source, destination, position, rotation, previous_position, previous_rotation, parent_animated, graph.nodes[target].id, edge.output);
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
                convert_shape_to_grid(operation, {static_cast<float>(domain.minimum[0]), static_cast<float>(domain.minimum[1]), static_cast<float>(domain.minimum[2])}, static_cast<float>(domain.voxel_size));
            }
            return std::pair{static_cast<int>(first), static_cast<int>(destination.size() - first)};
        };
        auto append_force = [&](std::size_t index, std::size_t parent) {
            bool global = parent == plan.simulation;
            if (!graph.nodes[index].enabled || graph.nodes[index].kind == Kind::force_vorticles) return;
            if (!std::get<bool>(values.parameters[index][&parameter(graph.nodes[index], "force_active") - graph.nodes[index].parameters.data()])) return;
            int mode = std::get<int>(values.parameters[index][&parameter(graph.nodes[index], "mode") - graph.nodes[index].parameters.data()]);
            if (!global && mode == 2) return;
            pyro::Force force{};
            read_native(force, index);
            if (!global) {
                auto [position, rotation] = root_transform(parent);
                auto offset               = rotate_position(force.pos, rotation);
                force.pos                 = make_float3(offset.x + position.x, offset.y + position.y, offset.z + position.z);
                force.rot                 = quaternion_product(rotation, force.rot);
            }
            force.pos = make_float3((force.pos.x - static_cast<float>(domain.minimum[0])) / voxel_size, (force.pos.y - static_cast<float>(domain.minimum[1])) / voxel_size, (force.pos.z - static_cast<float>(domain.minimum[2])) / voxel_size);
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
            if (!std::get<bool>(values.parameters[index][&parameter(item, "force_active") - item.parameters.data()])) continue;
            if (core.vorticles.empty()) core.vorticles.emplace_back(item.id, core.stream, core.pool);
            auto& force   = core.vorticles.front();
            force.id      = item.id;
            force.enabled = true;
            auto& config  = force.config;
            auto read     = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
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
            auto transform                 = evaluate_transform(graph, plan, values, index);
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
        for (const auto& edge : plan.connections)
            if (edge.target == plan.simulation && !edge.is_parameter && graph.nodes[edge.source].enabled) {
                if (edge.port == Port::emitters && graph.nodes[edge.source].kind == Kind::emitter_particles) {
                    std::vector<std::size_t> source_shapes;
                    for (const auto& shape : plan.connections)
                        if (shape.target == edge.source && !shape.is_parameter && shape.port == Port::first && graph.nodes[shape.source].enabled) source_shapes.push_back(shape.source);
                    unsigned int count = static_cast<unsigned int>(std::max(std::size_t(1), source_shapes.size()));
                    for (unsigned int source_index = 0; source_index < count; ++source_index) {
                        auto shape_index     = source_shapes.empty() ? edge.source : source_shapes[source_index];
                        const auto* shape    = source_shapes.empty() ? nullptr : &graph.nodes[shape_index];
                        auto shape_transform = shape && shape->kind == Kind::shape ? evaluate_transform(graph, plan, values, shape_index) : Transform{};
                        auto source          = compile_particle_source(graph.nodes[edge.source], values.parameters[edge.source], evaluate_transform(graph, plan, values, edge.source), shape, values.parameters[shape_index], shape_transform, count);
                        if (shape && shape->kind == Kind::import_geometry) {
                            auto geometry                       = std::ranges::find(geometries, shape->id, &GeometryState::id);
                            source.vertices                     = reinterpret_cast<const float4*>(geometry->gpu.transformed.data());
                            source.spawn.triangle_count         = static_cast<int>(geometry->gpu.transformed.size() / 3);
                            source.spawn.to_voxel_scale         = 1.f / static_cast<float>(domain.voxel_size);
                            auto connection                     = std::ranges::find_if(plan.connections, [&](const auto& link) { return link.source == shape_index && link.target == edge.source && !link.is_parameter && link.port == Port::first; });
                            source.spawn.polygons_emission_mask = static_cast<int>(connection->output);
                        }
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
                    auto& emitter = scene.emitters[scene.emitter_count++];
                    emitter       = {};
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
                    auto& collider = scene.colliders[scene.collider_count++];
                    collider       = {};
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
            auto read              = [&](std::string_view key) -> const Value& { return values.parameters[plan.simulation][&parameter(simulation, key) - simulation.parameters.data()]; };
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
        for (auto index : plan.order)
            if (graph.nodes[index].kind == Kind::output && graph.nodes[index].enabled) {
                read_native(core.config.output, index);
                auto range                      = append_inputs(index, Port::shapes, scene.mask_shapes);
                core.config.output.start_shapes = range.first;
                core.config.output.num_shapes   = range.second;
            }
        for (auto index : plan.order)
            if (graph.nodes[index].kind == Kind::shading && graph.nodes[index].enabled) {
                const auto& item = graph.nodes[index];
                auto read = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
                auto number = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))) * .01f; };
                auto& output = core.config.output;
                output.smoke_density_scale = number("smoke_density_scale");
                output.smoke_density_min = number("smoke_density_min");
                output.smoke_density_clamp = number("smoke_density_clamp");
                output.flames_density_scale = number("flames_density_scale");
                output.flames_density_min = number("flames_density_min");
                output.fuel_density_scale = std::get<bool>(read("element_fuel_level")) ? number("fuel_density_scale") : 0.f;
                output.fuel_density_min = number("fuel_density_min");
            }
        if ((!curves_pending || advance_inputs) && (curves_pending || topology_changed || simulation_revision != graph.simulation_revision)) {
            int height = std::max(64, 12 + static_cast<int>(core.particles.sources.size()) * 7);
            std::vector<float> samples(256 * height);
            for (int row = 0; row < 12; ++row)
                for (int x = 0; x < 256; ++x) samples[row * 256 + x] = static_cast<float>(x / 255.0);
            for (auto index : plan.order)
                if (graph.nodes[index].kind == Kind::output && graph.nodes[index].enabled)
                    for (std::size_t curve = 0; curve < graph.nodes[index].curves.size(); ++curve) {
                        auto row = sample_curve(graph.nodes[index].curves[curve].keys);
                        std::copy(row.begin(), row.end(), samples.begin() + curve * 256);
                    }
            for (std::size_t i = 0; i < particle_nodes.size(); ++i) {
                const auto& item = graph.nodes[particle_nodes[i]];
                for (std::size_t curve = 0; curve < item.curves.size(); ++curve) {
                    auto row = sample_curve(item.curves[curve].keys);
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
            gradient_modes[i] = std::get<int>(values.parameters[link->source][&parameter(item, "color_gradient.color_space") - item.parameters.data()]);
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
        core.config.output.colored_smoke_mode = core.config.advection.colored_smoke_mode;
        bool has_vector_field                 = false;
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled || item.kind != Kind::force_vector_field) continue;
            has_vector_field = true;
            if (vector_field_id != item.id || vector_field_size != item.data_size || vector_field_data != item.data) {
                if (item.data->empty()) {
                    std::array<float4, 1> empty{};
                    scene.upload_vector_field(make_int3(1, 1, 1), empty);
                } else scene.upload_vector_field(make_int3(item.data_size[0], item.data_size[1], item.data_size[2]), ::cuda::std::span(reinterpret_cast<const float4*>(item.data->data()), item.data->size() / sizeof(float4)));
                vector_field_id   = item.id;
                vector_field_size = item.data_size;
                vector_field_data = item.data;
            }
        }
        if (!has_vector_field && vector_field_id) {
            std::array<float4, 1> empty{};
            scene.upload_vector_field(make_int3(1, 1, 1), empty);
            vector_field_id   = 0;
            vector_field_size = {};
            vector_field_data.reset();
        }
        scene.upload();
        if (!scene.particles.empty()) {
            std::vector<pyro::ShapeParticleFeedback> feedback(scene.particles.size());
            pyro::sample_shape_particles(scene, core.grid.state.velocity, feedback, static_cast<float>(core.time + domain.timestep), core.stream);
            for (auto& state : shape_particles) {
                const auto& item = graph.nodes[node_index(graph, state.id)];
                if (!item.enabled || !std::get<bool>(values.parameters[node_index(graph, state.id)][&parameter(item, "shape_active") - item.parameters.data()])) continue;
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
        simulation_revision = graph.simulation_revision;
        render_revision     = graph.render_revision;
    }
    void Runtime::refresh(const Graph& graph) {
        if (graph.topology_revision != plan.topology_revision || graph.simulation_revision != simulation_revision || graph.render_revision != render_revision) {
            bool update_output = graph.topology_revision != plan.topology_revision || graph.simulation_revision != simulation_revision;
            apply(graph, timeline_time);
            if (update_output) {
                auto& core = *solver;
                pyro::finalize_scalars(core.grid, core.scene, core.config.output, core.grid.state.velocity, static_cast<float>(1.0 / core.config.timestep), static_cast<float>(core.time), core.config.fast_upscaler, core.stream);
                ++publication;
            }
        }
    }
    void Runtime::advance(const Graph& graph, unsigned int steps) {
        refresh(graph);
        if (!graph.nodes[plan.simulation].enabled) return;
        for (unsigned int i = 0; i < steps; ++i) {
            timeline_time += 1.0 / static_cast<float>(1.0 / domain.timestep);
            if (plan.animated_simulation || plan.animated_rendering) evaluate(graph, plan, timeline_time, values, true);
            auto& simulation = graph.nodes[plan.simulation];
            auto read        = [&](std::string_view key) -> const Value& { return values.parameters[plan.simulation][&parameter(simulation, key) - simulation.parameters.data()]; };
            int mode         = std::get<int>(read("looping_mode"));
            auto& core       = *solver;
            playback.advance(mode, std::get<std::array<double, 2>>(read("loop_bounds")), std::get<double>(read("repeat_frames")), std::get<int>(read("blending_mode")), std::get<int>(read("blending_curve")), std::get<double>(read("simulation_fps")), std::get<bool>(read("freeze")));
            if (plan.animated_simulation || plan.animated_rendering || moving_geometry || core.particles.enabled || curves_pending) apply(graph, timeline_time, false, true);
            if (mode == 1 && std::ranges::any_of(core.vorticles, [](const auto& force) { return force.enabled; })) throw std::runtime_error("Loop Simulation cannot be used with Force: Vorticles");
            if (mode == 1 && core.config.upscale != 1) throw std::runtime_error("Loop Simulation cannot be used with scalar upscaling");
            if (mode == 1 && !loop) loop.emplace(core.grid.size, core.stream);
            if (mode != 1 && loop) {
                core.stream.sync();
                loop.reset();
            }
            if (playback.reset) {
                core.reset();
                shapes.clear();
                previous_shapes.clear();
                bursts.clear();
                particle_transforms.clear();
                shape_particles.clear();
                for (auto& geometry : geometries) {
                    geometry.previous.clear();
                    geometry.previous_bones.clear();
                }
                timeline_time = 0;
                timed_frame   = 0;
                gpu_ms        = -1;
                for (auto& timing : timings) timing.frame = 0;
                simulation_revision = 0;
                apply(graph, 0, false);
                previous_shapes = shapes;
                for (auto& geometry : geometries) geometry.capture_history();
                previous_position                      = evaluate_transform(graph, plan, values, plan.simulation).position;
                auto offset                            = std::get<std::array<double, 3>>(read("advection.advection_offset"));
                core.config.advection.advection_offset = make_float3(static_cast<float>(offset[0]), static_cast<float>(offset[1]), static_cast<float>(offset[2]));
                moving_domain                          = false;
                pyro::finalize_scalars(core.grid, core.scene, core.config.output, core.grid.state.velocity, static_cast<float>(1.0 / core.config.timestep), 0, core.config.fast_upscaler, core.stream);
                ++publication;
                continue;
            }
            if (mode != 1 && !playback.step) {
                previous_shapes = shapes;
                for (auto& geometry : geometries) geometry.capture_history();
                previous_position = evaluate_transform(graph, plan, values, plan.simulation).position;
                core.time         = playback.time;
                pyro::finalize_scalars(core.grid, core.scene, core.config.output, core.grid.state.velocity, static_cast<float>(1.0 / core.config.timestep), static_cast<float>(core.time), core.config.fast_upscaler, core.stream);
                ++publication;
                continue;
            }
            auto timing = std::ranges::find_if(timings, [](const auto& sample) { return sample.frame == 0; });
            if (timing != timings.end()) timing->begin.record(core.stream);
            if (mode == 1) {
                core.time = playback.time;
                if (playback.secondary) {
                    pyro::swap_loop_fields(core.grid.state, loop->interval, core.stream);
                    core.advance<false, true>();
                    pyro::swap_loop_fields(core.grid.state, loop->interval, core.stream);
                }
                if (playback.step) core.advance<false, true>();
                if (playback.capture) {
                    pyro::copy_loop_fields(core.grid.state, loop->synchronized, core.stream);
                    pyro::copy_loop_fields(core.grid.state, loop->interval, core.stream);
                } else if (playback.restore) {
                    pyro::copy_loop_fields(loop->interval, core.grid.state, core.stream);
                    pyro::copy_loop_fields(loop->synchronized, loop->interval, core.stream);
                }
                int blending = std::get<int>(read("blending_mode"));
                if (blending != 2 && loop->blended.velocity.surface) {
                    core.stream.sync();
                    loop->blended    = {};
                    loop->storage[4] = {};
                    loop->storage[5] = {};
                }
                if (blending == 2 && !loop->blended.velocity.surface) {
                    loop->blended.velocity = pyro::create_field<pyro::Format::half4>(loop->storage[4], core.grid.size);
                    loop->blended.scalars  = pyro::create_field<pyro::Format::half4>(loop->storage[5], core.grid.size, true);
                    for (auto field : {loop->blended.velocity, loop->blended.scalars}) pyro::clear_field(field, make_float4(0, 0, 0, 0), core.stream);
                }
                if (playback.blend && (blending == 2 || blending == 3)) pyro::blend_loop_fields(core.grid.state, loop->interval, blending == 2 ? loop->blended : core.grid.state, playback.weight, core.stream);
                if (playback.swap_first) pyro::swap_loop_fields(core.grid.state, loop->interval, core.stream);
                else if (playback.swap_blend) pyro::swap_loop_fields(core.grid.state, loop->blended, core.stream);
                std::swap(core.grid.state.velocity, core.grid.next.velocity);
                core.particles.advance(core.grid, core.scene, static_cast<float>(1.0 / core.config.timestep), core.config.voxel_size, static_cast<float>(core.time));
                std::swap(core.grid.state.velocity, core.grid.next.velocity);
                pyro::finalize_scalars(core.grid, core.scene, core.config.output, core.grid.state.velocity, static_cast<float>(1.0 / core.config.timestep), static_cast<float>(core.time), core.config.fast_upscaler, core.stream);
            } else core.advance();
            previous_shapes = shapes;
            for (auto& history : particle_transforms) {
                history.penultimate = history.previous;
                history.previous    = history.current;
            }
            for (auto& geometry : geometries) geometry.capture_history();
            previous_position = evaluate_transform(graph, plan, values, plan.simulation).position;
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
                timing->frame = solver->frame;
            }
            ++publication;
        }
        collect();
    }
    void Runtime::collect() {
        for (auto& timing : timings) {
            if (!timing.frame || !timing.end.is_done()) continue;
            if (timing.frame > timed_frame) {
                gpu_ms      = static_cast<double>((timing.end - timing.begin).count()) * 1e-6;
                timed_frame = timing.frame;
            }
            timing.frame = 0;
        }
    }
}
