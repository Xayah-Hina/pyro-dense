#include "math.cuh"
#include "particles.cuh"
#include <algorithm>
#include <cmath>
#include <numbers>
namespace node {
    pyro::ParticleSource compile_particle_source(const Node& item, std::span<const Value> values, const Transform& transform, const Node* shape, std::span<const Value> shape_values, const Transform& shape_transform, unsigned int shape_count) {
        auto read   = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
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
            auto shape_read   = [&](std::string_view key) -> const Value& { return shape_values[&parameter(*shape, key) - shape->parameters.data()]; };
            auto shape_real   = [&](std::string_view key) { return static_cast<float>(std::get<double>(shape_read(key))); };
            auto shape_vector = [&](std::string_view key) {
                auto v = std::get<std::array<double, 3>>(shape_read(key));
                return make_float3(static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2]));
            };
            if (shape->kind == Kind::shape) {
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
            } else spawn.emission_type = 8;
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
