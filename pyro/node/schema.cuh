/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_NODE_SCHEMA_CUH
#define PYRO_NODE_SCHEMA_CUH
#include "burst.cuh"
#include "graph.cuh"
#include "math.cuh"
#include <cmath>
#include <solver.cuh>
#include <type_traits>
namespace node {
    struct SceneCompiler {
        SceneCompiler() = delete;
        static void compile_primitive(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values);
        static void convert_shape_to_grid(pyro::DistanceOp& operation, std::array<float, 3> minimum, float voxel_size);
        static void compile_force(pyro::Force& force, const Node& item, std::span<const Value> values, double voxel_size);
        static void compile_noise_shape(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values);
        static void compile_shape_operator(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values);
        static void compile_output(pyro::OutputConfig& output, const Node& item, std::span<const Value> values, double voxel_size, bool colored_smoke);
        static pyro::ParticleSource compile_particle_source(const Node& item, std::span<const Value> values, const Transform& transform, const Node* shape, std::span<const Value> shape_values, const Transform& shape_transform, unsigned int shape_count);
        template <typename T>
        static Value native_value(const T& value) {
            if constexpr (std::is_same_v<T, float2>) return std::array<float, 2>{value.x, value.y};
            else if constexpr (std::is_same_v<T, float3>) return std::array<float, 3>{value.x, value.y, value.z};
            else if constexpr (std::is_same_v<T, float4>) return std::array<float, 4>{value.x, value.y, value.z, value.w};
            else if constexpr (std::is_same_v<T, int4>) return std::array<int, 4>{value.x, value.y, value.z, value.w};
            else return value;
        }
        template <typename T>
        static void assign_native(T& target, const Value& value) {
            if constexpr (std::is_same_v<T, float2>) {
                auto v = std::get<std::array<float, 2>>(value);
                target = make_float2(v[0], v[1]);
            } else if constexpr (std::is_same_v<T, float3>) {
                auto v = std::get<std::array<float, 3>>(value);
                target = make_float3(v[0], v[1], v[2]);
            } else if constexpr (std::is_same_v<T, float4>) {
                auto v = std::get<std::array<float, 4>>(value);
                target = make_float4(v[0], v[1], v[2], v[3]);
            } else if constexpr (std::is_same_v<T, int4>) {
                auto v = std::get<std::array<int, 4>>(value);
                target = make_int4(v[0], v[1], v[2], v[3]);
            } else target = std::get<T>(value);
        }
        template <typename T>
        static void compile_parameter(T& target, const Value& value, std::string_view key, double timestep, double voxel_size) {
            if constexpr (std::is_same_v<T, float3>) {
                if (key == "advection.advection_offset") {
                    auto offset = std::get<std::array<double, 3>>(value);
                    target      = make_float3(static_cast<float>(offset[0]), static_cast<float>(offset[1]), static_cast<float>(offset[2]));
                    return;
                }
            }
            if constexpr (std::is_same_v<T, float3>)
                if (key == "source.wind_direction" || key == "source.wind_randomization") {
                    auto vector = std::get<std::array<double, 3>>(value);
                    target      = make_float3(static_cast<float>(vector[0]), static_cast<float>(vector[1]), static_cast<float>(vector[2]));
                    return;
                }
            if constexpr (std::is_same_v<T, float2>)
                if (key == "vorticity.vorticity_smoke_thresholds") {
                    auto range = std::get<std::array<float, 2>>(value);
                    target     = make_float2(range[0] * .01f, range[1] * .01f);
                    return;
                }
            if constexpr (std::is_same_v<T, float>) {
                if (std::holds_alternative<double>(value)) {
                    double number = std::get<double>(value);
                    if (key == "pressure.collider_removal_amplifier") target = 1.f - static_cast<float>(number / 100.0);
                    else if (key == "vorticity.vorticity_ramp") target = 1.f / static_cast<float>(number);
                    else if (key.starts_with("dissipation.")) target = std::pow(static_cast<float>(1.0 - number * .01), static_cast<float>(timestep));
                    else if (key == "source.flames_oxygen_weight") target = static_cast<float>(1.0 - number * .01);
                    else if (key == "source.extinction_smoke_temperature") target = static_cast<float>(number + .001);
                    else if (key == "source.overall_gravity") target = static_cast<float>(((number * static_cast<double>(voxel_size)) * .1) * .01);
                    else if (key == "source.smoke_dissipation" || key == "source.fuel_dissipation" || key == "source.flames_dissipation") target = static_cast<float>(number) * static_cast<float>(timestep);
                    else if (key == "source.buoyancy" || key == "source.combustion_flames_gain" || key == "source.combustion_fuel_loss" || key == "source.combustion_gas_release" || key == "source.combustion_prog_combustion" || key == "source.combustion_prog_extinction" || key == "source.extinction_flames_loss" || key == "source.extinction_smoke_gain" || key == "source.force_tightness" || key == "source.fuel_oif" || key == "source.fuel_weight" || key == "source.shredding_intensity" || key == "source.smoke_weight") target = static_cast<float>(number * .01);
                    else if (key == "vorticity.large_vorticity") target = (static_cast<float>(number) * .01f) * .25f;
                    else if (key.starts_with("vorticity.")) target = static_cast<float>(number) * .01f;
                    else if (key.starts_with("pressure.")) target = static_cast<float>(number / 100.0);
                    else target = static_cast<float>(number);
                    return;
                }
            }
            if constexpr (std::is_same_v<T, double>) {
                if (key == "simulation_fps") {
                    target = 1.0 / std::get<double>(value);
                    return;
                }
            }
            assign_native(target, value);
        }
        template <typename F>
        static void bind_parameters(BurstConfig& value, F&& bind) {
            bind("element_count", value.element_count);
            bind("seed", value.seed);
            bind("shape", value.shape);
            bind("relative_thickness", value.relative_thickness);
            bind("thickness_percent", value.thickness_percent);
            bind("thickness", value.thickness);
            bind("relative_width", value.relative_width);
            bind("width_percent", value.width_percent);
            bind("width", value.width);
            bind("shape_rotation", value.shape_rotation);
            bind("rotation_randomness", value.rotation_randomness);
            bind("emission", value.emission);
            bind("distribution", value.distribution);
            bind("extents", value.extents);
            bind("initial_radius", value.initial_radius);
            bind("size_distribution", value.size_distribution);
            bind("trigger", value.trigger);
            bind("trigger_order", value.trigger_order);
            bind("burst_duration", value.burst_duration);
            bind("interval", value.interval);
            bind("expansion_duration", value.expansion_duration);
            bind("expansion_range", value.expansion_range);
            bind("velocity_injection", value.velocity_injection);
            bind("position", value.position);
            bind("rotation", value.rotation);
        }
        template <typename F>
        static void bind_parameters(pyro::Emitter& value, F&& bind) {
            bind("emit_pulse_cycle", value.emit_pulse_cycle);
            bind("temperature_strength", value.temperature_strength);
            bind("fuel_strength", value.fuel_strength);
            bind("smoke_strength", value.smoke_strength);
            bind("fuel_max", value.fuel_max);
            bind("smoke_max", value.smoke_max);
            bind("temperature_max", value.temperature_max);
            bind("fuel_rate", value.fuel_rate);
            bind("smoke_rate", value.smoke_rate);
            bind("temperature_rate", value.temperature_rate);
            bind("smoke_primary_color", value.smoke_primary_color);
            bind("fuel_tightness", value.fuel_tightness);
            bind("emit_active", value.emit_active);
            bind("smoke_tightness", value.smoke_tightness);
            bind("emit_pulse_active", value.emit_pulse_active);
            bind("temperature_tightness", value.temperature_tightness);
            bind("divergence_rate", value.divergence_rate);
            bind("velocity_transfer", value.velocity_transfer);
            bind("divergence_rnd_scale", value.divergence_rnd_scale);
            bind("divergence_rnd_intensity", value.divergence_rnd_intensity);
            bind("divergence_rnd_seed", value.divergence_rnd_seed);
            bind("divergence_rnd_speed", value.divergence_rnd_speed);
            bind("emitter_albedo", value.emitter_albedo);
            bind("emitter_emissive", value.emitter_emissive);
            bind("flags", value.flags);
            bind("emission_smoothness", value.emission_smoothness);
        }
        template <typename F>
        static void bind_parameters(pyro::Config& value, F&& bind) {
            bind("simulation_fps", value.timestep);
            bind("upscale", value.upscale);
            bind("fast_upscaler", value.fast_upscaler);
            bind("boundary_mask", value.boundary_mask);
            bind("advection.advection_offset", value.advection.advection_offset);
            bind("advection.colored_smoke_mode", value.advection.colored_smoke_mode);
            bind("advection.limit_voxels", value.advection.limit_voxels);
            bind("advection.limit_velocity", value.advection.limit_velocity);
            bind("advection.velocity_interpolation", value.advection.velocity_interpolation);
            bind("advection.voxel_interpolation", value.advection.voxel_interpolation);
            bind("advection.backtrace_order", value.advection.backtrace_order);
            bind("source.buoyancy", value.source.buoyancy);
            bind("source.smoke_weight", value.source.smoke_weight);
            bind("source.fuel_weight", value.source.fuel_weight);
            bind("source.overall_gravity", value.source.overall_gravity);
            bind("source.force_tightness", value.source.force_tightness);
            bind("dissipation.velocity", value.source.force_dissipation_rate);
            bind("source.wind_direction", value.source.wind_direction);
            bind("source.wind_speed", value.source.wind_speed);
            bind("source.wind_chaos", value.source.wind_chaos);
            bind("source.wind_randomization", value.source.wind_randomization);
            bind("dissipation.temperature", value.source.temperature_cooling);
            bind("source.smoke_dissipation", value.source.smoke_dissipation);
            bind("dissipation.smoke", value.source.smoke_dissipation_rate);
            bind("source.fuel_dissipation", value.source.fuel_dissipation);
            bind("dissipation.fuel", value.source.fuel_dissipation_rate);
            bind("source.flames_dissipation", value.source.flames_dissipation);
            bind("dissipation.flames", value.source.flames_dissipation_rate);
            bind("source.combustion_ignition_temperature", value.source.combustion_ignition_temperature);
            bind("source.combustion_prog_combustion", value.source.combustion_prog_combustion);
            bind("source.combustion_fuel_loss", value.source.combustion_fuel_loss);
            bind("source.combustion_flames_gain", value.source.combustion_flames_gain);
            bind("source.combustion_temperature_gain", value.source.combustion_temperature_gain);
            bind("source.combustion_gas_release", value.source.combustion_gas_release);
            bind("source.fuel_oif", value.source.fuel_oif);
            bind("source.flames_oxygen_weight", value.source.flames_oxygen_weight);
            bind("source.extinction_smoke_temperature", value.source.extinction_smoke_temperature);
            bind("source.combustion_prog_extinction", value.source.combustion_prog_extinction);
            bind("source.extinction_flames_loss", value.source.extinction_flames_loss);
            bind("source.extinction_smoke_gain", value.source.extinction_smoke_gain);
            bind("source.shredding_intensity", value.source.shredding_intensity);
            bind("source.shredding_temp_threshold", value.source.shredding_temp_threshold);
            bind("source.shredding_threshold_width", value.source.shredding_threshold_width);
            bind("source.mask_shape", value.source.mask_shape);
            bind("source.mask_intensity", value.source.mask_intensity);
            bind("source.mask_distance", value.source.mask_distance);
            bind("vorticity.vorticity", value.vorticity.vorticity);
            bind("vorticity.large_vorticity", value.vorticity.large_vorticity);
            bind("vorticity.vorticity_velocity", value.vorticity.vorticity_velocity);
            bind("vorticity.vorticity_temperature", value.vorticity.vorticity_temperature);
            bind("vorticity.vorticity_smoke", value.vorticity.vorticity_smoke);
            bind("vorticity.vorticity_constant", value.vorticity.vorticity_constant);
            bind("vorticity.vorticity_temperature_thresholds", value.vorticity.vorticity_temperature_thresholds);
            bind("vorticity.vorticity_smoke_thresholds", value.vorticity.vorticity_smoke_thresholds);
            bind("vorticity.vorticity_ramp", value.vorticity.vorticity_ramp);
            bind("pressure.solve_iterations", value.pressure.solve_iterations);
            bind("pressure.projection_iterations", value.pressure.projection_iterations);
            bind("pressure.multigrid_cycles", value.pressure.multigrid_cycles);
            bind("pressure.sor_iterations", value.pressure.sor_iterations);
            bind("pressure.correction_iterations", value.pressure.correction_iterations);
            bind("pressure.smooth_weight", value.pressure.smooth_weight);
            bind("pressure.solve_weight", value.pressure.solve_weight);
            bind("pressure.sor_weight", value.pressure.sor_weight);
            bind("pressure.hourglass_filter_strength", value.pressure.hourglass_filter_strength);
            bind("pressure.reuse_solution", value.pressure.reuse_solution);
            bind("pressure.prevent_velocity_leakage", value.pressure.prevent_velocity_leakage);
            bind("pressure.collider_removal_amplifier", value.pressure.collider_removal_amplifier);
            bind("diffusion.smoke_speed", value.diffusion.speed.x);
            bind("diffusion.temperature_speed", value.diffusion.speed.y);
            bind("diffusion.fuel_speed", value.diffusion.speed.z);
            bind("diffusion.flames_speed", value.diffusion.speed.w);
            bind("diffusion.color_speed", value.diffusion.color_speed);
            bind("diffusion.velocity_speed", value.diffusion.velocity_speed);
        }
    };
}
#endif
