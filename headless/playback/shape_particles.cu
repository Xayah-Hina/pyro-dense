/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "shape_particles.cuh"
#include "transform.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <numbers>
namespace headless {
    ShapeParticlesConfig ShapeParticlesConfig::from_node(const node::Node& item, std::span<const node::Value> values, const node::Transform& transform) {
        ShapeParticlesConfig result;
        auto read = [&](std::string_view key) -> const node::Value& { return values[item.parameter_index(key)]; };

        // ============================================================================
        // Read Node Parameters
        // ============================================================================
        result.shape_active                         = std::get<bool>(read("shape_active")) && item.enabled;
        result.emission                             = std::get<bool>(read("emission"));
        result.spawn_type                           = std::get<int>(read("spawn_type"));
        result.spawn_rate                           = std::get<double>(read("spawn_rate"));
        result.time_between_bursts                  = std::get<double>(read("time_between_bursts"));
        result.burst_size                           = std::get<double>(read("burst_size"));
        result.seed                                 = std::get<double>(read("seed"));
        result.initial_pos_type                     = std::get<int>(read("initial_pos_type"));
        result.pos_range                            = std::get<std::array<double, 3>>(read("pos_range"));
        result.pos_radius                           = std::get<double>(read("pos_radius"));
        result.pos_surface                          = std::get<bool>(read("pos_surface"));
        result.initial_speed_type                   = std::get<int>(read("initial_speed_type"));
        result.min_speed                            = std::get<std::array<double, 3>>(read("min_speed"));
        result.max_speed                            = std::get<std::array<double, 3>>(read("max_speed"));
        result.extreme_speed                        = std::get<bool>(read("extreme_speed"));
        result.cone_direction                       = std::get<std::array<double, 3>>(read("cone_direction"));
        result.cone_spread                          = std::get<double>(read("cone_spread"));
        result.emit_min                             = std::get<double>(read("emit_min"));
        result.emit_max                             = std::get<double>(read("emit_max"));
        result.speed_scale                          = std::get<double>(read("speed_scale"));
        result.size_range                           = std::get<std::array<double, 2>>(read("size_range"));
        result.life_range                           = std::get<std::array<double, 2>>(read("life_range"));
        result.dragging_pc_range                    = std::get<std::array<double, 2>>(read("dragging_pc_range"));
        result.chaos_range                          = std::get<std::array<double, 2>>(read("chaos_range"));
        result.min_init_rotation_speed              = std::get<std::array<double, 3>>(read("min_init_rotation_speed"));
        result.max_init_rotation_speed              = std::get<std::array<double, 3>>(read("max_init_rotation_speed"));
        result.gravity                              = std::get<double>(read("gravity"));
        result.advection                            = std::get<double>(read("advection"));
        result.tightness                            = std::get<double>(read("tightness"));
        result.collisions_friction                  = std::get<double>(read("collisions_friction"));
        result.collisions_bounce                    = std::get<double>(read("collisions_bounce"));
        result.collisions_transfer                  = std::get<double>(read("collisions_transfer"));
        result.impact_decay                         = std::get<double>(read("impact_decay"));
        result.impact_scale                         = std::get<double>(read("impact_scale"));
        result.impact_life_reduction                = std::get<double>(read("impact_life_reduction"));
        result.impact_velocity_scale_life_reduction = std::get<double>(read("impact_velocity_scale_life_reduction"));
        result.impact_velocity_scale_size           = std::get<double>(read("impact_velocity_scale_size"));
        result.transform                            = transform;

        // ============================================================================
        // Read Collision Modes and Bake Curves
        // ============================================================================
        constexpr std::string_view collision_keys[]{"collisions_shapes", "collisions_z_minus", "collisions_z_plus", "collisions_y_minus", "collisions_y_plus", "collisions_x_minus", "collisions_x_plus"};
        for (std::size_t i = 0; i < result.collision_modes.size(); ++i) result.collision_modes[i] = std::get<int>(read(collision_keys[i]));
        constexpr std::string_view curve_keys[]{"size", "advection", "tightness", "drag", "chaos"};
        for (std::size_t i = 0; i < result.curve_modes.size(); ++i) {
            auto key                = std::string(curve_keys[i]);
            result.curve_enabled[i] = std::get<bool>(read(key + "_scale_by_life"));
            result.curve_modes[i]   = std::get<int>(read(key + "_scale_life_interpolation"));
        }
        return result;
    }
    void ShapeParticlesState::advance(const ShapeParticlesConfig& config, double time, float timestep, float3 minimum, float3 maximum) {
        auto shape_random = [](std::uint64_t& state) {
            std::uint64_t product = state * 0x8088405ull;
            auto adjusted         = static_cast<std::int64_t>(product + 1) >= 0 ? product + 1 : product + 0x100000000ull;
            double value          = std::abs(static_cast<double>(static_cast<std::int64_t>((product - (adjusted & 0xffffffff00000000ull)) + 1)) * 0x1p-32);
            value -= std::round(value);
            if (value < 0) value += 1;
            float result = std::abs(static_cast<float>(value));
            state += (static_cast<std::int64_t>(state * 9) > 1) + static_cast<std::int64_t>(static_cast<double>(result) * static_cast<double>(static_cast<std::int64_t>(state)));
            return result;
        };
        std::size_t births = 0;
        if (!config.emission) {
            this->has_bursted    = false;
            this->emission_accum = 0;
            this->next_burst     = -timestep;
        } else {
            this->next_burst -= timestep;
            if (config.shape_active) {
                if (config.spawn_type == 2) {
                    float count          = static_cast<float>(config.spawn_rate) * timestep + this->emission_accum;
                    births               = static_cast<std::size_t>(count);
                    this->emission_accum = count - static_cast<float>(births);
                } else if (config.spawn_type == 1 && this->next_burst <= 0) {
                    births           = static_cast<std::size_t>(config.burst_size);
                    this->next_burst = static_cast<float>(config.time_between_bursts);
                } else if (config.spawn_type == 0 && !this->has_bursted) {
                    births            = static_cast<std::size_t>(config.burst_size);
                    this->has_bursted = true;
                }
            }
        }
        if (!config.shape_active) return;

        // ============================================================================
        // Spawn Particles in World Space
        // ============================================================================
        births             = std::min(births, 1024 - this->particles.size());
        std::uint64_t seed = static_cast<std::int64_t>(time * 60.0) + static_cast<std::int64_t>(config.seed) * 0x16489ull;
        auto angles        = config.transform.rotation;
        for (auto& angle : angles) angle = (angle * (std::numbers::pi / 180.0)) * .5;
        auto rotation = Pose::rotation_from_half_angles(angles);
        double qx = rotation.x, qy = rotation.y, qz = rotation.z, qw = rotation.w;
        std::array<double, 9> matrix{1.0 - (qy * qy + qz * qz) * 2.0, (qx * qy + qz * qw) * 2.0, (qx * qz - qy * qw) * 2.0, (qx * qy - qz * qw) * 2.0, 1.0 - (qx * qx + qz * qz) * 2.0, (qy * qz + qx * qw) * 2.0, (qx * qz + qy * qw) * 2.0, (qy * qz - qx * qw) * 2.0, 1.0 - (qx * qx + qy * qy) * 2.0};
        for (std::size_t i = 0; i < births; ++i) {
            std::array<float, 15> random;
            for (auto& value : random) value = shape_random(seed);
            std::array<float, 3> position{}, velocity{};
            if (config.initial_pos_type == 1) {
                if (config.pos_surface) {
                    auto middle    = (random[0] > random[1] && random[0] > random[2]) || (random[0] < random[1] && random[0] < random[2]) ? 0 : (random[1] > random[0] && random[1] > random[2]) || (random[1] < random[0] && random[1] < random[2]) ? 1 : 2;
                    random[middle] = random[middle] < .5f ? 0.f : 1.f;
                }
                for (int axis = 0; axis < 3; ++axis) position[axis] = static_cast<float>(config.pos_range[axis]) * ((random[axis] + random[axis]) - 1.f);
            } else if (config.initial_pos_type == 2) {
                float x = (random[0] + random[0]) - 1.f, y = (random[1] + random[1]) - 1.f, z = (random[2] + random[2]) - 1.f;
                float length = std::sqrt((y * y + x * x) + z * z);
                random[0]    = x / length;
                random[1]    = y / length;
                random[2]    = z / length;
                float radius = static_cast<float>(config.pos_radius);
                if (!config.pos_surface) radius *= random[3];
                for (int axis = 0; axis < 3; ++axis) position[axis] = random[axis] * radius;
            }
            if (config.initial_speed_type == 0) {
                std::array<float, 3> direction{random[7], random[8], random[9]};
                if (config.extreme_speed) {
                    for (auto& value : direction) value -= .5f;
                    float length = std::sqrt(direction[2] * direction[2] + (direction[0] * direction[0] + direction[1] * direction[1]));
                    for (auto& value : direction) value = ((value / length) + 1.f) * .5f;
                }
                for (int axis = 0; axis < 3; ++axis) velocity[axis] = static_cast<float>(config.max_speed[axis] - config.min_speed[axis]) * direction[axis] + static_cast<float>(config.min_speed[axis]);
            } else if (config.initial_speed_type == 2) {
                float length = std::sqrt((position[1] * position[1] + position[0] * position[0]) + position[2] * position[2]);
                if (length != 0) {
                    float speed = static_cast<float>(config.emit_max - config.emit_min) * random[7] + static_cast<float>(config.emit_min);
                    for (int axis = 0; axis < 3; ++axis) velocity[axis] = (speed * position[axis]) / length;
                }
            } else {
                auto direction = config.cone_direction;
                std::array<double, 3> tangent{direction[1] * direction[1] - direction[2] * direction[0], direction[2] * direction[1] + direction[0] * direction[0], -direction[2] * direction[2] - direction[0] * direction[1]};
                std::array<double, 3> axis{direction[2] * tangent[0] - tangent[1] * direction[0], direction[1] * tangent[1] - tangent[2] * direction[2], direction[0] * tangent[2] - tangent[0] * direction[1]};
                double length = std::sqrt((axis[1] * axis[1] + axis[0] * axis[0]) + axis[2] * axis[2]);
                if (length > 0)
                    for (auto& value : axis) value /= length;
                double angle_cos = std::cos((config.cone_spread * std::numbers::pi) / 180.0);
                float z          = static_cast<float>(angle_cos) + static_cast<float>(1.0 - angle_cos) * random[7];
                float radius     = std::sqrt(1.f - z * z);
                float azimuth    = (random[8] + random[8]) * std::numbers::pi_v<float>;
                float x = radius * std::sin(azimuth), y = radius * std::cos(azimuth);
                float speed = static_cast<float>(config.emit_max - config.emit_min) * random[7] + static_cast<float>(config.emit_min);
                velocity[0] = speed * ((y * static_cast<float>(direction[1] * axis[2] - direction[2] * axis[0]) + static_cast<float>(axis[1]) * x) + z * static_cast<float>(direction[0]));
                velocity[1] = speed * ((x * static_cast<float>(axis[0]) + static_cast<float>(axis[1] * direction[2] - direction[0] * axis[2]) * y) + z * static_cast<float>(direction[1]));
                velocity[2] = ((static_cast<float>(axis[2]) * x + static_cast<float>(direction[0] * axis[0] - direction[1] * axis[1]) * y) + static_cast<float>(direction[2]) * z) * speed;
            }
            ShapeParticle particle;
            particle.init_lifetime = static_cast<float>(config.life_range[0]) + random[4] * static_cast<float>(config.life_range[1] - config.life_range[0]);
            particle.init_size     = static_cast<float>(config.size_range[0]) + random[5] * static_cast<float>(config.size_range[1] - config.size_range[0]);
            particle.size          = particle.init_size;
            particle.dragging      = static_cast<float>(config.dragging_pc_range[1] - config.dragging_pc_range[0]) * random[10] + static_cast<float>(config.dragging_pc_range[0]);
            std::array<float, 3> world_position, world_velocity, rotational_speed;
            for (int axis = 0; axis < 3; ++axis) {
                world_position[axis]   = static_cast<float>(((static_cast<double>(position[1]) * matrix[3 + axis] + static_cast<double>(position[0]) * matrix[axis]) + static_cast<double>(position[2]) * matrix[6 + axis]) + 0.0) + static_cast<float>(config.transform.position[axis]);
                world_velocity[axis]   = static_cast<float>(config.speed_scale) * static_cast<float>(((static_cast<double>(velocity[1]) * matrix[3 + axis] + static_cast<double>(velocity[0]) * matrix[axis]) + static_cast<double>(velocity[2]) * matrix[6 + axis]) + 0.0);
                rotational_speed[axis] = ((static_cast<float>(config.max_init_rotation_speed[axis] - config.min_init_rotation_speed[axis]) * random[12 + axis] + static_cast<float>(config.min_init_rotation_speed[axis])) * timestep * std::numbers::pi_v<float>) / 180.f;
            }
            particle.position         = make_float3(world_position[0], world_position[1], world_position[2]);
            particle.velocity         = make_float3(world_velocity[0], world_velocity[1], world_velocity[2]);
            particle.rotational_speed = make_float3(rotational_speed[0], rotational_speed[1], rotational_speed[2]);
            this->particles.push_back(particle);
        }
        constexpr float epsilon = .0001f;

        // ============================================================================
        // Advance Particles and Apply Collision Feedback
        // ============================================================================
        for (std::size_t index = 0; index < this->particles.size(); ++index) {
            auto& particle            = this->particles[index];
            particle.impact_intensity = std::max(0.f, particle.impact_intensity - timestep / static_cast<float>(config.impact_decay + .0001));
            float friction = static_cast<float>(1.0 - config.collisions_friction * .01), bounce = static_cast<float>(config.collisions_bounce * .01);
            float chaos       = (static_cast<float>(config.chaos_range[1] - config.chaos_range[0]) + static_cast<float>(config.chaos_range[0])) * timestep;
            float speed       = std::sqrt((particle.velocity.y * particle.velocity.y + particle.velocity.x * particle.velocity.x) + particle.velocity.z * particle.velocity.z);
            float impact_size = (static_cast<float>(config.impact_velocity_scale_size) * .01f * speed + 1.f) * particle.size;
            auto impact       = [&](bool feedback) {
                particle.impact_intensity   = 1;
                particle.impact_stored_size = impact_size;
                particle.impact_position    = feedback ? particle.feedback_position : particle.position;
            };
            auto reduce_life = [&] {
                float reduction = static_cast<float>(config.impact_life_reduction) * ((particle.init_lifetime - particle.current_life) - static_cast<float>(config.impact_velocity_scale_life_reduction) * .01f * speed) * .01f;
                particle.current_life += std::max(0.f, reduction);
            };
            float fraction = particle.current_life / (particle.init_lifetime + epsilon);
            int sample     = static_cast<int>(std::clamp(fraction, 0.f, 1.f) * 255.f);
            if (!particle.feedback_collision || particle.current_life >= particle.init_lifetime) {
                particle.velocity.z += static_cast<float>(config.gravity) * timestep;
                float advection     = config.curve_enabled[1] ? curves[1][sample] : 1.f;
                float tightness     = static_cast<float>(config.tightness * .01) * (config.curve_enabled[2] ? curves[2][sample] : 1.f);
                float intensity     = static_cast<float>(config.advection * .01);
                particle.velocity.x = tightness * (particle.feedback_velocity.x / timestep) + (1.f - tightness) * (particle.velocity.x + particle.feedback_velocity.x * intensity * advection);
                particle.velocity.y = tightness * (particle.feedback_velocity.y / timestep) + (1.f - tightness) * (intensity * particle.feedback_velocity.y * advection + particle.velocity.y);
                particle.velocity.z = tightness * (particle.feedback_velocity.z / timestep) + (1.f - tightness) * (intensity * particle.feedback_velocity.z * advection + particle.velocity.z);
                particle.id         = 0;
            } else if (config.collision_modes[0] >= 3) {
                float velocity_z      = particle.velocity.z + static_cast<float>(config.gravity) * timestep;
                float normal_velocity = (particle.velocity.x * particle.feedback_normal.x + particle.velocity.y * particle.feedback_normal.y) + velocity_z * particle.feedback_normal.z;
                chaos                 = 0;
                if (normal_velocity < 0) {
                    float x = normal_velocity * particle.feedback_normal.x, y = normal_velocity * particle.feedback_normal.y, z = normal_velocity * particle.feedback_normal.z;
                    particle.velocity = make_float3(friction * (particle.velocity.x - x) - bounce * x, friction * (particle.velocity.y - y) - bounce * y, friction * (velocity_z - z) - bounce * z);
                    particle.id       = 0;
                    particle.position = particle.feedback_position;
                    reduce_life();
                    if (config.collision_modes[0] == 4) impact(true);
                    float transfer = static_cast<float>(config.collisions_transfer * .01);
                    particle.velocity.x += (transfer * particle.feedback_velocity.x) / timestep;
                    particle.velocity.y += (transfer * particle.feedback_velocity.y) / timestep;
                    particle.velocity.z += (transfer * particle.feedback_velocity.z) / timestep;
                }
            } else if (config.collision_modes[0] == 1 || config.collision_modes[0] == 2) {
                particle.current_life = particle.init_lifetime + epsilon;
                if (config.collision_modes[0] == 2) impact(true);
            }
            fraction = particle.current_life / (particle.init_lifetime + epsilon);
            sample   = static_cast<int>(std::clamp(fraction, 0.f, 1.f) * 255.f);
            particle.current_life += timestep;
            particle.size            = (config.curve_enabled[0] ? curves[0][sample] : 1.f) * particle.init_size;
            std::uint64_t chaos_seed = index * 10 + static_cast<std::int64_t>(config.seed) * 0x16489ull + static_cast<std::int64_t>(time * 60.0);
            float noise_x = shape_random(chaos_seed) - .5f, noise_y = shape_random(chaos_seed) - .5f, noise_z = shape_random(chaos_seed) - .5f;
            float chaos_curve = config.curve_enabled[4] ? curves[4][sample] : 1.f;
            particle.velocity.x += chaos_curve * (chaos * (noise_x + noise_x));
            particle.velocity.y += chaos_curve * (chaos * (noise_y + noise_y));
            particle.velocity.z += chaos_curve * (chaos * (noise_z + noise_z));
            float drag_curve = config.curve_enabled[3] ? curves[3][sample] : 1.f;
            float drag       = ((particle.dragging * -.6f) * timestep) * drag_curve + 1.f;
            particle.velocity.x *= drag;
            particle.velocity.y *= drag;
            particle.velocity.z *= drag;
            particle.position.x = particle.velocity.x * timestep + particle.position.x;
            particle.position.y = particle.velocity.y * timestep + particle.position.y;
            particle.position.z = particle.velocity.z * timestep + particle.position.z;
            float* positions[]{&particle.position.z, &particle.position.y, &particle.position.x};
            float* velocities[]{&particle.velocity.z, &particle.velocity.y, &particle.velocity.x};
            const float limits[]{minimum.z, maximum.z, minimum.y, maximum.y, minimum.x, maximum.x};
            for (int boundary = 0; boundary < 6; ++boundary) {
                int axis    = boundary / 2;
                bool upper  = boundary & 1;
                float limit = upper ? limits[boundary] - particle.size : limits[boundary] + particle.size;
                if ((upper ? *positions[axis] < limit : *positions[axis] > limit) || particle.current_life >= particle.init_lifetime) continue;
                int mode = config.collision_modes[boundary + 1];
                if (mode >= 3) {
                    reduce_life();
                    *velocities[axis] = ::copysignf(*velocities[axis], upper ? -1.f : 1.f) * bounce;
                    *positions[axis]  = limit;
                    *velocities[(axis + 1) % 3] *= friction;
                    *velocities[(axis + 2) % 3] *= friction;
                    if (mode == 4) impact(false);
                } else if (mode == 1 || mode == 2) {
                    particle.current_life = particle.init_lifetime + epsilon;
                    if (mode == 2) impact(false);
                }
            }
        }
        for (std::size_t i = 0; i < this->particles.size();) {
            if (this->particles[i].current_life <= this->particles[i].init_lifetime || this->particles[i].impact_intensity > 0) ++i;
            else {
                this->particles[i] = this->particles.back();
                this->particles.pop_back();
            }
        }
    }
    void ShapeParticlesState::append(const ShapeParticlesConfig& config, float voxel_size, float3 grid_offset, std::vector<pyro::Particle>& destination) {
        this->offset = destination.size();
        if (!config.shape_active) return;
        for (const auto& particle : this->particles) {
            std::array<double, 3> angles{particle.rotational_speed.x * .5, particle.rotational_speed.y * .5, particle.rotational_speed.z * .5};
            float impact_size = particle.impact_stored_size * (particle.impact_intensity * static_cast<float>(config.impact_scale * .01));
            destination.push_back({make_float3((particle.position.x + grid_offset.x) / voxel_size, (particle.position.y + grid_offset.y) / voxel_size, (particle.position.z + grid_offset.z) / voxel_size), particle.init_lifetime <= particle.current_life ? -10000.f : particle.size / voxel_size, make_float3(particle.velocity.x * voxel_size, particle.velocity.y * voxel_size, particle.velocity.z * voxel_size), particle.current_life, Pose::rotation_from_half_angles(angles), make_float3((particle.impact_position.x + grid_offset.x) / voxel_size, (particle.impact_position.y + grid_offset.y) / voxel_size, (particle.impact_position.z + grid_offset.z) / voxel_size), std::max(0.f, impact_size) / voxel_size});
        }
    }
    void ShapeParticlesState::apply_feedback(std::span<const pyro::ShapeParticleFeedback> feedback, float voxel_size, const std::array<double, 3>& minimum) {
        for (std::size_t i = 0; i < particles.size(); ++i) {
            auto& particle              = particles[i];
            const auto& value           = feedback[i];
            particle.feedback_collision = value.collision > 0;
            particle.feedback_velocity  = make_float3(voxel_size * value.velocity.x, voxel_size * value.velocity.y, voxel_size * value.velocity.z);
            particle.feedback_normal    = value.normal;
            particle.feedback_position  = make_float3(voxel_size * value.position.x + static_cast<float>(minimum[0]), voxel_size * value.position.y + static_cast<float>(minimum[1]), voxel_size * value.position.z + static_cast<float>(minimum[2]));
        }
    }
}
