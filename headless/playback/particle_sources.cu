/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "particle_sources.cuh"
#include "transform.cuh"
#include <algorithm>
#include <numbers>

namespace headless {
    void ParticleSources::prepare(const node::Graph& graph, const node::Evaluation& values, pyro::Particles& particles, bool advancing) {
        std::erase_if(transforms, [&](const auto& state) { return std::ranges::none_of(graph.nodes, [&](const auto& item) { return item.id == state.id && (item.kind == node::Kind::shape || item.kind == node::Kind::emitter_particles); }); });
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            if (item.kind != node::Kind::shape && item.kind != node::Kind::emitter_particles) continue;
            auto transform = values.evaluate_transform(graph, index);
            auto state     = std::ranges::find(transforms, item.id, &ParticleTransformState::id);
            if (state == transforms.end()) state = transforms.emplace(transforms.end(), ParticleTransformState{item.id, transform, transform, transform});
            else state->current = transform;
            if (advancing) {
                auto motion = std::ranges::find(values.transforms, item.id, &node::TransformState::id);
                if (motion != values.transforms.end()) {
                    if (motion->position_animated) state->previous.position = motion->previous.position;
                    if (motion->rotation_animated) state->previous.rotation = motion->previous.rotation;
                }
            }
        }

        for (std::size_t i = 0; i < slots.size(); ++i) {
            slots[i].node.reset();
            auto& source              = particles.sources[i];
            source.active             = false;
            source.burst              = false;
            source.physics.num_shapes = 0;
        }
        particles.shapes.clear();
    }
    void ParticleSources::append(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, pyro::Particles& particles, std::size_t index, std::pair<int, int> masks) {
        const auto& item           = graph.nodes[index];
        const auto emitter_pose    = Pose::from_transform(values.evaluate_transform(graph, index));
        const auto emitter_history = std::ranges::find(transforms, item.id, &ParticleTransformState::id);
        auto read                  = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
        auto number                = [&](std::string_view key) { return std::get<double>(read(key)); };
        auto real                  = [&](std::string_view key) { return static_cast<float>(number(key)); };
        auto flag                  = [&](std::string_view key) { return std::get<bool>(read(key)); };
        auto choice                = [&](std::string_view key) { return std::get<int>(read(key)); };
        auto vector                = [&](std::string_view key) {
            auto v = std::get<std::array<double, 3>>(read(key));
            return make_float3(static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2]));
        };
        auto color = [&](std::string_view key) {
            auto v = std::get<std::array<double, 4>>(read(key));
            return make_float4(static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2]), static_cast<float>(v[3]));
        };

        // ============================================================================
        // Find Emission Shapes
        // ============================================================================
        std::vector<std::size_t> source_shapes;
        for (const auto& shape : plan.incoming[index])
            if (!shape.is_parameter && shape.port == node::Port::first && graph.nodes[shape.source].enabled) source_shapes.push_back(shape.source);
        unsigned int count = static_cast<unsigned int>(std::max(std::size_t(1), source_shapes.size()));
        for (unsigned int source_index = 0; source_index < count; ++source_index) {
            const auto* shape = source_shapes.empty() ? nullptr : &graph.nodes[source_shapes[source_index]];

            // ============================================================================
            // Build Spawn and Dynamics Settings
            // ============================================================================
            float rate       = static_cast<float>(number("part_emission_rate") * (1.0 / count));
            float burst_size = static_cast<float>(number("part_emission_burst_size") * (1.0 / count));
            bool active      = flag("part_emitter_active");
            bool burst       = flag("part_emitter_burst");
            pyro::ParticleSpawnConfig spawn;
            spawn.spawn_position = emitter_pose.position;
            spawn.spawn_rotation = emitter_pose.rotation;
            if (shape) {
                const auto& shape_values   = values.parameters[source_shapes[source_index]];
                const auto shape_transform = shape->kind == node::Kind::shape ? values.evaluate_transform(graph, source_shapes[source_index]) : node::Transform{};
                auto shape_read            = [&](std::string_view key) -> const node::Value& { return shape_values[shape->parameter_index(key)]; };
                auto shape_real            = [&](std::string_view key) { return static_cast<float>(std::get<double>(shape_read(key))); };
                auto shape_vector          = [&](std::string_view key) {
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
                case 3: spawn.emission_box_size = make_float3(shape_real("capsule_length"), shape_real("capsule_radius"), 0); break;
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
                const auto pose      = emitter_pose.compose(Pose::from_transform(shape_transform));
                spawn.spawn_position = pose.position;
                spawn.spawn_rotation = pose.rotation;
                if (!std::get<bool>(shape_read("shape_active"))) rate = burst_size = 0.f;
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
            spawn.particles_time_rnd            = real("particles_time_rnd") * .01f;
            spawn.particles_max_speed           = real("particles_max_speed");
            spawn.particles_inv_cycle_duration  = 1.f / real("particles_cycle_duration");
            spawn.particles_inv_noise_frequency = 1.f / real("particles_noise_frequency");
            spawn.particles_noise_speed         = real("particles_noise_speed");
            spawn.particles_fading_probability  = real("particles_fading_probability") * .01f;
            auto bounce                         = std::get<std::array<double, 2>>(read("particles_bounciness_limits"));
            spawn.particles_bounciness_min      = static_cast<float>(bounce[0] * .01);
            spawn.particles_bounciness_max      = static_cast<float>(bounce[1] * .01);
            auto friction                       = std::get<std::array<double, 2>>(read("particles_friction_limits"));
            spawn.particles_friction_min        = static_cast<float>(friction[0] * .01);
            spawn.particles_friction_max        = static_cast<float>(friction[1] * .01);
            spawn.particles_occlusion           = real("particles_occlusion");
            spawn.emitter_seed                  = static_cast<int>(number("seed"));
            pyro::ParticleEmitter physics{};
            physics.part_bounce_randomization          = real("part_bounce_randomization") * .01f;
            physics.part_tightness                     = real("part_tightness") * .01f;
            physics.part_gravity_intensity             = real("part_gravity_intensity");
            physics.part_velocity_damping              = real("part_velocity_damping") * .01f;
            physics.part_colliders_repulsion_distance  = real("part_colliders_repulsion_distance");
            physics.part_colliders_repulsion_intensity = static_cast<float>(number("part_colliders_repulsion_intensity") * .01);
            physics.flags                              = (flag("part_pause_until_unfreeze") ? 256 : 0) | (flag("part_unfreeze_with_collision") ? 512 : 0) | (flag("part_unfreeze_with_mask") ? 1024 : 0);
            physics.part_bound_type                    = choice("part_bound_type");
            physics.part_ground_type                   = choice("part_ground_type");
            physics.seed                               = spawn.emitter_seed;
            physics.part_unfreeze_min_simulation_force = real("part_unfreeze_min_simulation_force");
            physics.part_unfreeze_min_particles_force  = real("part_unfreeze_min_particles_force");

            // ============================================================================
            // Attach Masks, Motion History, and Curves
            // ============================================================================
            spawn.start_shapes  = masks.first;
            spawn.num_shapes    = masks.second;
            physics.start_shape = masks.first;
            physics.num_shapes  = masks.second;
            auto shape_history  = shape && shape->kind == node::Kind::shape ? std::ranges::find(transforms, shape->id, &ParticleTransformState::id) : transforms.end();
            const node::Transform* emitter_poses[]{&emitter_history->previous, &emitter_history->penultimate};
            const node::Transform* shape_poses[]{shape_history == transforms.end() ? nullptr : &shape_history->previous, shape_history == transforms.end() ? nullptr : &shape_history->penultimate};
            float3* positions[]{&spawn.spawn_previous_position, &spawn.spawn_penultimate_position};
            float4* rotations[]{&spawn.spawn_previous_rotation, &spawn.spawn_penultimate_rotation};
            for (int history = 0; history < 2; ++history) {
                auto pose = Pose::from_transform(*emitter_poses[history]);
                if (shape_poses[history]) pose = pose.compose(Pose::from_transform(*shape_poses[history]));
                else if (!shape) pose.rotation = make_float4(0, 0, 0, 0);
                *positions[history] = pose.position;
                *rotations[history] = pose.rotation;
            }
            std::pair<std::uint64_t, std::uint64_t> identity{item.id, shape ? shape->id : 0};
            auto slot                          = std::ranges::find_if(slots, [&](const auto& source) { return source.identity == identity && !source.node; });
            auto i                             = static_cast<std::size_t>(slot - slots.begin());
            int curve                          = static_cast<int>(i) * 7;
            physics.size_curve                 = curve;
            spawn.part_inject_temperature_ramp = curve + 1;
            physics.curve_fade_id              = curve + 2;
            pyro::ParticleSource source{spawn, physics, rate, burst_size, active, burst};
            if (slot == slots.end()) {
                slots.push_back({identity, index});
                particles.sources.push_back(source);
            } else {
                slot->node           = index;
                particles.sources[i] = source;
            }
        }
    }

    void ParticleSources::upload_curves(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, pyro::Particles& particles, pyro::CurveTable& curves, ::cuda::stream_ref stream, bool advancing, bool changed) {
        // ============================================================================
        // Bake and Upload Curves and Particle Gradients
        // ============================================================================
        changed |= curve_topology != graph.topology_revision;
        if ((!curves_pending || advancing) && (curves_pending || changed)) {
            int height = static_cast<int>(slots.size()) * 7;
            curve_samples.resize(256ull * height);
            for (std::size_t i = 0; i < slots.size(); ++i) {
                if (!slots[i].node) continue;
                const auto& item = graph.nodes[*slots[i].node];
                for (std::size_t curve = 0; curve < item.curves.size(); ++curve) {
                    auto row = item.curves[curve].samples();
                    std::copy(row.begin(), row.end(), curve_samples.begin() + (i * 7 + curve) * 256);
                }
            }
            if (height) curves.upload(make_int2(256, height), curve_samples, stream);
            curves_pending = false;
            curve_topology = graph.topology_revision;
        }
        std::vector<std::pair<std::size_t, int>> gradients;
        for (std::size_t i = 0; i < slots.size(); ++i) {
            if (!slots[i].node) continue;
            const auto index = *slots[i].node;
            for (const auto& edge : plan.incoming[index]) {
                const auto& source = graph.nodes[edge.source];
                if (!edge.is_parameter || graph.nodes[index].parameters[edge.parameter].key != "particles_initial_color" || source.kind != node::Kind::color_gradient || !source.enabled) continue;
                particles.sources[i].spawn.gradient_row = static_cast<int>(gradients.size());
                gradients.emplace_back(edge.source, std::get<int>(values.parameters[edge.source][source.parameter_index("color_gradient.color_space")]));
                break;
            }
        }
        if (changed || gradients != gradient_sources) {
            std::vector<float4> samples(gradients.size() * 256);
            for (std::size_t i = 0; i < gradients.size(); ++i) {
                const auto [source, mode] = gradients[i];
                const auto row            = graph.nodes[source].gradient.bake(mode);
                for (std::size_t x = 0; x < row.size(); ++x) samples[i * 256 + x] = make_float4(row[x][0], row[x][1], row[x][2], row[x][3]);
            }
            if (!gradients.empty()) particles.upload_gradients(make_int2(256, static_cast<int>(gradients.size())), samples);
            gradient_sources = std::move(gradients);
        }
    }

    void ParticleSources::commit_transforms(pyro::Particles& particles) {
        for (auto& history : transforms) {
            history.penultimate = history.previous;
            history.previous    = history.current;
        }
        for (auto& source : particles.sources) {
            auto& spawn                      = source.spawn;
            spawn.spawn_penultimate_position = spawn.spawn_previous_position;
            spawn.spawn_penultimate_rotation = spawn.spawn_previous_rotation;
            spawn.spawn_previous_position    = spawn.spawn_position;
            spawn.spawn_previous_rotation    = spawn.spawn_rotation;
        }
    }
}
