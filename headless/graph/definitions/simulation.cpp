/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "simulation.hpp"
#include "graph/graph.hpp"
#include "physics_bindings.hpp"
#include <algorithm>
#include <cmath>

namespace node {
    constexpr std::array<std::string_view, 8> projection_parameters{"pressure.projection_iterations", "pressure.multigrid_cycles", "pressure.solve_iterations", "pressure.sor_iterations", "pressure.correction_iterations", "pressure.smooth_weight", "pressure.solve_weight", "pressure.sor_weight"};
    std::span<const ProjectionPreset> ProjectionPreset::all() {
        static constexpr ProjectionPreset presets[]{
            {"Fast", {1, 1, 24, 4, 2, 120, 170, 180}},
            {"Balanced", {1, 2, 28, 8, 3, 120, 170, 180}},
            {"Accurate", {1, 3, 32, 16, 4, 120, 170, 180}},
            {"Extreme", {1, 4, 36, 32, 4, 120, 170, 180}},
        };
        return presets;
    }
    bool ProjectionPreset::matches(const Node& item) const {
        for (std::size_t i = 0; i < values.size(); ++i)
            if (Parameter::components(item.parameter(projection_parameters[i]).value)[0] != values[i]) return false;
        return true;
    }
    void ProjectionPreset::apply(Node& item) const {
        for (std::size_t i = 0; i < values.size(); ++i) {
            auto& value = item.parameter(projection_parameters[i]).value;
            value       = Parameter::from_components(value, {values[i], 0, 0, 0});
        }
    }

    constexpr std::pair<std::string_view, Value> default_output_parameters[]{
        {"volume_post_process", 0},
        {"motionblur_intensity", 75.0},
        {"dilate_softness", 0.0},
        {"border_mask_ramp", 1.0},
    };

    constexpr OutputDefinition simulation_outputs[]{
        {"Volume", Payload::simulation},
        {"Particles", Payload::particles},
    };
    constexpr PortDefinition simulation_inputs[]{
        {Port::forces, "Forces", Payload::force, true},
        {Port::emitters, "Emitters", Payload::emitter, true},
        {Port::colliders, "Colliders", Payload::collider, true},
    };
    constexpr ParameterSpec simulation_fields[]{
        {"part_trail_type", ParameterRange{0, 0, 1, 2u}, {"Trail type", "Particles", "History trail|Sphere cloud", "", 1, Widget::choice}},
        {"part_trail_size", ParameterRange{0, 0, 1, 10u}, {"Particles per trail", "Particles", "1|2|4|8|16|32|64|128|256|512", "", 1, Widget::choice}},
        {"part_trail_folding", ParameterRange{0, 0, 1, 6u}, {"Trail folding", "Particles", "1|2|4|8|16|32", "", 1, Widget::choice}},
        {"part_trail_inertia", ParameterRange{-100, 100, 1, 0u}, {"Trail inertia", "Particles", "", "%", 1, Widget::number}},
        {"part_trail_inverted_ramp", ParameterRange{0, 0, 1, 0u}, {"Invert trail ramp", "Particles", "", "", 1, Widget::toggle}},
        {"part_trail_sphere_radius", ParameterRange{100, 3000, 1, 0u}, {"Sphere radius scale", "Particles", "", "%", 1, Widget::number}},
        {"part_trail_sphere_stretch", ParameterRange{0, 300, 1, 0u}, {"Sphere stretch", "Particles", "", "%", 1, Widget::number}},
        {"adv_mode", ParameterRange{0.0, 0.0, 1, 0u}},
        {"advection.advection_offset", ParameterRange{-15.0, 15.0, 1, 0u}},
        {"advection.backtrace_order", ParameterRange{0.0, 0.0, 1, 3u}},
        {"advection.colored_smoke_mode", ParameterRange{0.0, 0.0, 1, 2u}},
        {"advection.limit_velocity", ParameterRange{0.0, 0.0, 1, 0u}},
        {"advection.limit_voxels", ParameterRange{0.0, 0.0, 1, 0u}},
        {"advection.velocity_interpolation", ParameterRange{0.0, 0.0, 1, 2u}},
        {"advection.voxel_interpolation", ParameterRange{0.0, 0.0, 1, 2u}},
        {"position", ParameterRange{-512.0, 512.0, 1, 0u}, {"Domain Position", "Domain", {}, "m"}},
        {"diffusion.color_speed", ParameterRange{0.0, 3.0, 1, 0u}},
        {"diffusion.flames_speed", ParameterRange{0.0, 3.0, 1, 0u}},
        {"diffusion.fuel_speed", ParameterRange{0.0, 3.0, 1, 0u}},
        {"diffusion.smoke_speed", ParameterRange{0.0, 3.0, 1, 0u}},
        {"diffusion.temperature_speed", ParameterRange{0.0, 3.0, 1, 0u}},
        {"diffusion.velocity_speed", ParameterRange{0.0, 3.0, 1, 0u}},
        {"dissipation.flames", ParameterRange{0.0, 99.9999, 1, 0u}},
        {"dissipation.fuel", ParameterRange{0.0, 99.9999, 1, 0u}},
        {"dissipation.smoke", ParameterRange{0.0, 99.9999, 1, 0u}},
        {"dissipation.temperature", ParameterRange{0.0, 99.9999, 1, 0u}},
        {"dissipation.velocity", ParameterRange{0.0, 99.9999, 1, 0u}},
        {"fast_upscaler", ParameterRange{0.0, 0.0, 1, 0u}},
        {"freeze", ParameterRange{0.0, 0.0, 1, 0u}},
        {"grid_size", ParameterRange{0.0, 512.0, 1, 0u}, {}, Change::reset},
        {"master_expansion", ParameterRange{0.0, 100.0, 1, 0u}},
        {"master_flame", ParameterRange{0.0, 100.0, 1, 0u}},
        {"master_smoke", ParameterRange{0.0, 100.0, 1, 0u}},
        {"pressure.collider_removal_amplifier", ParameterRange{0.0, 100.0, 1, 0u}},
        {"pressure.correction_iterations", ParameterRange{0.0, 5.0, 1, 0u}},
        {"pressure.hourglass_filter_strength", ParameterRange{0.0, 200.0, 1, 0u}},
        {"pressure.multigrid_cycles", ParameterRange{0.0, 4.0, 1, 0u}},
        {"pressure.prevent_velocity_leakage", ParameterRange{0.0, 0.0, 1, 0u}},
        {"pressure.projection_iterations", ParameterRange{1.0, 4.0, 1, 0u}},
        {"pressure.reuse_solution", ParameterRange{0.0, 0.0, 1, 0u}},
        {"pressure.smooth_weight", ParameterRange{0.0, 200.0, 1, 0u}},
        {"pressure.solve_iterations", ParameterRange{0.0, 64.0, 1, 0u}},
        {"pressure.solve_weight", ParameterRange{0.0, 200.0, 1, 0u}},
        {"pressure.sor_iterations", ParameterRange{0.0, 20.0, 1, 0u}},
        {"pressure.sor_weight", ParameterRange{0.0, 200.0, 1, 0u}},
        {"projection_control_mode", ParameterRange{0.0, 0.0, 1, 2u}},
        {"simulation_fps", ParameterRange{0.0, 300.0, 1, 0u}},
        {"source.buoyancy", ParameterRange{0.0, 250.0, 1, 0u}},
        {"source.combustion_flames_gain", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.combustion_fuel_loss", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.combustion_gas_release", ParameterRange{0.0, 250.0, 1, 0u}},
        {"source.combustion_ignition_temperature", ParameterRange{0.0001, 6000.0, 1, 0u}},
        {"source.combustion_prog_combustion", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.combustion_prog_extinction", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.combustion_temperature_gain", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"source.extinction_flames_loss", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.extinction_smoke_gain", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.extinction_smoke_temperature", ParameterRange{0.0, 6000.0, 1, 0u}},
        {"source.flames_dissipation", ParameterRange{0.0, 1.0, 1, 0u}},
        {"source.flames_oxygen_weight", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.force_tightness", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.fuel_dissipation", ParameterRange{0.0, 1.0, 1, 0u}},
        {"source.fuel_oif", ParameterRange{0.0, 100.0, 1, 0u}},
        {"source.fuel_weight", ParameterRange{-250.0, 250.0, 1, 0u}},
        {"source.mask_distance", ParameterRange{0.0, 1.0, 1, 0u}},
        {"source.mask_intensity", ParameterRange{0.0, 1.0, 1, 0u}},
        {"source.mask_shape", ParameterRange{0.0, 0.0, 1, 3u}},
        {"source.overall_gravity", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"source.shredding_intensity", ParameterRange{0.0, 200.0, 1, 0u}},
        {"source.shredding_temp_threshold", ParameterRange{0.0, 8000.0, 1, 0u}},
        {"source.shredding_threshold_width", ParameterRange{0.0, 1000.0, 1, 0u}},
        {"source.smoke_dissipation", ParameterRange{0.0, 1.0, 1, 0u}},
        {"source.smoke_weight", ParameterRange{-250.0, 250.0, 1, 0u}},
        {"source.wind_chaos", ParameterRange{0.0, 2.0, 1, 0u}},
        {"source.wind_direction", ParameterRange{-1.0, 1.0, 1, 0u}},
        {"source.wind_randomization", ParameterRange{0.0, 1.0, 1, 0u}},
        {"source.wind_speed", ParameterRange{0.0, 10.0, 1, 0u}},
        {"upscale", ParameterRange{0.0, 0.0, 1, 4u}, {}, Change::reset},
        {"vorticity.large_vorticity", ParameterRange{0.0, 100.0, 1, 0u}},
        {"vorticity.vorticity", ParameterRange{0.0, 100.0, 1, 0u}},
        {"vorticity.vorticity_constant", ParameterRange{0.0, 100.0, 1, 0u}},
        {"vorticity.vorticity_ramp", ParameterRange{0.001, 5.0, 1, 0u}},
        {"vorticity.vorticity_smoke", ParameterRange{0.0, 100.0, 1, 0u}},
        {"vorticity.vorticity_smoke_thresholds", ParameterRange{0.0, 300.0, 1, 0u}},
        {"vorticity.vorticity_temperature", ParameterRange{0.0, 100.0, 1, 0u}},
        {"vorticity.vorticity_temperature_thresholds", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"vorticity.vorticity_velocity", ParameterRange{0.0, 100.0, 1, 0u}},
        {"voxel_size", ParameterRange{0.001, 2.0, 1, 0u}, {}, Change::reset},
        {"zero_position_x", ParameterRange{0.0, 0.0, 1, 3u}, {}, Change::reset},
        {"zero_position_y", ParameterRange{0.0, 0.0, 1, 3u}, {}, Change::reset},
        {"zero_position_z", ParameterRange{0.0, 0.0, 1, 3u}, {}, Change::reset},
    };

    constexpr OutputDefinition output_outputs[]{
        {"Volume", Payload::simulation},
    };
    constexpr PortDefinition output_inputs[]{
        {Port::simulation, "Volume", Payload::simulation, false, true},
        {Port::shapes, "Mask Shapes", Payload::shape, true},
    };
    constexpr ParameterSpec output_fields[]{
        {"border_mask_ramp", ParameterRange{0.2, 5.0, 1, 0u}},
        {"colored_smoke_mb_style", ParameterRange{0.0, 0.0, 1, 4u}},
        {"dilate_colored_smoke", ParameterRange{-250.0, 500.0, 1, 0u}},
        {"dilate_flames", ParameterRange{-250.0, 500.0, 1, 0u}},
        {"dilate_fuel", ParameterRange{-250.0, 500.0, 1, 0u}},
        {"dilate_smoke", ParameterRange{-250.0, 500.0, 1, 0u}},
        {"dilate_softness", ParameterRange{-250.0, 500.0, 1, 0u}},
        {"dilate_temperature", ParameterRange{-250.0, 500.0, 1, 0u}},
        {"flames_mb_style", ParameterRange{0.0, 0.0, 1, 4u}},
        {"fuel_mb_style", ParameterRange{0.0, 0.0, 1, 4u}},
        {"modulations.0.active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"modulations.0.constant_amplitude", ParameterRange{0.0, 1.0, 1, 0u}},
        {"modulations.0.mask_source", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.0.mask_source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.0.mask_target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.0.noise_gain", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.0.noise_lacunarity", ParameterRange{0.0, 10.0, 1, 0u}},
        {"modulations.0.noise_octaves", ParameterRange{1.0, 8.0, 1, 0u}},
        {"modulations.0.noise_position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"modulations.0.noise_seed", ParameterRange{0.0, 65536.0, 1, 0u}},
        {"modulations.0.noise_size", ParameterRange{0.25, 50.0, 1, 0u}},
        {"modulations.0.noise_speed", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.0.operator_combustion", ParameterRange{0.0, 0.0, 1, 5u}},
        {"modulations.0.source_combustion", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.0.source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.0.target_combustion", ParameterRange{0.0, 0.0, 1, 6u}},
        {"modulations.0.target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.1.active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"modulations.1.constant_amplitude", ParameterRange{0.0, 1.0, 1, 0u}},
        {"modulations.1.mask_source", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.1.mask_source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.1.mask_target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.1.noise_gain", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.1.noise_lacunarity", ParameterRange{0.0, 10.0, 1, 0u}},
        {"modulations.1.noise_octaves", ParameterRange{1.0, 8.0, 1, 0u}},
        {"modulations.1.noise_position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"modulations.1.noise_seed", ParameterRange{0.0, 65536.0, 1, 0u}},
        {"modulations.1.noise_size", ParameterRange{0.25, 50.0, 1, 0u}},
        {"modulations.1.noise_speed", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.1.operator_combustion", ParameterRange{0.0, 0.0, 1, 5u}},
        {"modulations.1.source_combustion", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.1.source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.1.target_combustion", ParameterRange{0.0, 0.0, 1, 6u}},
        {"modulations.1.target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.2.active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"modulations.2.constant_amplitude", ParameterRange{0.0, 1.0, 1, 0u}},
        {"modulations.2.mask_source", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.2.mask_source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.2.mask_target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.2.noise_gain", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.2.noise_lacunarity", ParameterRange{0.0, 10.0, 1, 0u}},
        {"modulations.2.noise_octaves", ParameterRange{1.0, 8.0, 1, 0u}},
        {"modulations.2.noise_position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"modulations.2.noise_seed", ParameterRange{0.0, 65536.0, 1, 0u}},
        {"modulations.2.noise_size", ParameterRange{0.25, 50.0, 1, 0u}},
        {"modulations.2.noise_speed", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.2.operator_combustion", ParameterRange{0.0, 0.0, 1, 5u}},
        {"modulations.2.source_combustion", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.2.source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.2.target_combustion", ParameterRange{0.0, 0.0, 1, 6u}},
        {"modulations.2.target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.3.active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"modulations.3.constant_amplitude", ParameterRange{0.0, 1.0, 1, 0u}},
        {"modulations.3.mask_source", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.3.mask_source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.3.mask_target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"modulations.3.noise_gain", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.3.noise_lacunarity", ParameterRange{0.0, 10.0, 1, 0u}},
        {"modulations.3.noise_octaves", ParameterRange{1.0, 8.0, 1, 0u}},
        {"modulations.3.noise_position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"modulations.3.noise_seed", ParameterRange{0.0, 65536.0, 1, 0u}},
        {"modulations.3.noise_size", ParameterRange{0.25, 50.0, 1, 0u}},
        {"modulations.3.noise_speed", ParameterRange{0.0, 2.0, 1, 0u}},
        {"modulations.3.operator_combustion", ParameterRange{0.0, 0.0, 1, 5u}},
        {"modulations.3.source_combustion", ParameterRange{0.0, 0.0, 1, 18u}},
        {"modulations.3.source_range", ParameterRange{0.0, 100.0, 1, 0u}},
        {"modulations.3.target_combustion", ParameterRange{0.0, 0.0, 1, 6u}},
        {"modulations.3.target_range", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"motionblur_intensity", ParameterRange{0.0, 250.0, 1, 0u}},
        {"sharpen_colored_smoke_intensity", ParameterRange{-200.0, 500.0, 1, 0u}},
        {"sharpen_flames_intensity", ParameterRange{-200.0, 500.0, 1, 0u}},
        {"sharpen_fuel_intensity", ParameterRange{-200.0, 500.0, 1, 0u}},
        {"sharpen_smoke_intensity", ParameterRange{-200.0, 500.0, 1, 0u}},
        {"sharpen_temperature_intensity", ParameterRange{-200.0, 500.0, 1, 0u}},
        {"smoke_mb_style", ParameterRange{0.0, 0.0, 1, 4u}},
        {"temperature_mb_style", ParameterRange{0.0, 0.0, 1, 4u}},
        {"volume_post_process", ParameterRange{0.0, 0.0, 1, 4u}},
        {"x_minus_border", ParameterRange{0.0, 100.0, 1, 0u}},
        {"x_minus_width", ParameterRange{0.0, 100.0, 1, 0u}},
        {"x_plus_border", ParameterRange{0.0, 100.0, 1, 0u}},
        {"x_plus_width", ParameterRange{0.0, 100.0, 1, 0u}},
        {"y_minus_border", ParameterRange{0.0, 100.0, 1, 0u}},
        {"y_minus_width", ParameterRange{0.0, 100.0, 1, 0u}},
        {"y_plus_border", ParameterRange{0.0, 100.0, 1, 0u}},
        {"y_plus_width", ParameterRange{0.0, 100.0, 1, 0u}},
        {"z_minus_border", ParameterRange{0.0, 100.0, 1, 0u}},
        {"z_minus_width", ParameterRange{0.0, 100.0, 1, 0u}},
        {"z_plus_border", ParameterRange{0.0, 100.0, 1, 0u}},
        {"z_plus_width", ParameterRange{0.0, 100.0, 1, 0u}},
        {"show_mask", {}, {}, Change::rendering},
    };

    struct SimulationNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, NodeDefaults& set) {
            if (kind == Kind::simulation) {
                pyro::Config config{.5f};
                const std::pair<std::string_view, Value> parameters[]{
                    {"part_trail_size", 0},
                    {"part_trail_type", 0},
                    {"part_trail_folding", 0},
                    {"part_trail_inertia", 0.0},
                    {"part_trail_inverted_ramp", false},
                    {"part_trail_sphere_radius", 1000.0},
                    {"part_trail_sphere_stretch", 100.0},
                    {"grid_size", std::array<int, 4>{192, 384, 256, 0}},
                    {"freeze", false},
                    {"adv_mode", false},
                    {"master_smoke", 100.0},
                    {"master_flame", 40.0},
                    {"master_expansion", 20.0},
                    {"voxel_size", static_cast<double>(config.voxel_size)},
                    {"position", std::array<double, 3>{0, 0, 0}},
                    {"zero_position_x", 1},
                    {"zero_position_y", 1},
                    {"zero_position_z", 0},
                    {"projection_control_mode", 0},
                };
                set.append(parameters);
                PhysicsBindings::bind_parameters(config, [&]<typename T>(std::string_view key, const T& value) {
                    Value output = PhysicsBindings::native_value(value);
                    if constexpr (std::is_same_v<T, float>) {
                        const double number = value;
                        if (key.starts_with("dissipation.")) output = 100.0 * (1.0 - std::pow(number, 60.0));
                        else if (key == "pressure.collider_removal_amplifier" || key == "source.flames_oxygen_weight") output = (1.0 - number) * 100.0;
                        else if (key == "vorticity.vorticity_ramp") output = 1.0 / number;
                        else if (key == "source.extinction_smoke_temperature") output = number - .001;
                        else if (key == "source.overall_gravity") output = number / .0005;
                        else if (key == "source.smoke_dissipation" || key == "source.fuel_dissipation" || key == "source.flames_dissipation") output = number * 60.0;
                        else if (PhysicsBindings::uses_source_percentage(key) || key.starts_with("vorticity.") || key == "pressure.hourglass_filter_strength" || (key.starts_with("pressure.") && key.ends_with("_weight"))) output = number * 100.0;
                        else output = number;
                    } else if constexpr (std::is_same_v<T, double>) {
                        if (key == "simulation_fps") output = 1.0 / value;
                    } else if constexpr (std::is_same_v<T, float3>) {
                        if (key == "source.wind_direction" || key == "source.wind_randomization" || key == "advection.advection_offset") output = std::array<double, 3>{value.x, value.y, value.z};
                    }
                    set.add(key, std::move(output));
                });
            } else {
                set.append(default_output_parameters);
                for (int slot = 0; slot < 4; ++slot)
                    for (auto name : {"per_octave", "source", "mask"}) set.add_curve("modulations." + std::to_string(slot) + "." + name, 0, 1);
                for (std::string_view channel : {"smoke", "temperature", "fuel", "flames", "colored_smoke"}) {
                    set.add(std::string(channel) + "_mb_style", 0);
                    set.add("sharpen_" + std::string(channel) + "_intensity", 100.0);
                    set.add("dilate_" + std::string(channel), 100.0);
                }
                for (std::string_view face : {"x_minus", "x_plus", "y_minus", "y_plus", "z_minus", "z_plus"}) {
                    set.add(std::string(face) + "_border", 0.0);
                    set.add(std::string(face) + "_width", 0.0);
                }
                for (int i = 0; i < 4; ++i) {
                    std::string prefix = "modulations." + std::to_string(i) + ".";
                    set.add(prefix + "active", false);
                    set.add(prefix + "source_combustion", 0);
                    set.add(prefix + "target_combustion", 0);
                    set.add(prefix + "operator_combustion", 0);
                    set.add(prefix + "mask_source", 0);
                    for (std::string_view range : {"source_range", "target_range", "mask_source_range", "mask_target_range"}) set.add(prefix + std::string(range), std::array<double, 2>{0, 100});
                    set.add(prefix + "noise_position", std::array<double, 3>{0, 0, 0});
                    set.add(prefix + "noise_size", 20.0);
                    set.add(prefix + "noise_speed", .2);
                    set.add(prefix + "noise_octaves", 3.0);
                    set.add(prefix + "noise_seed", 0.0);
                    set.add(prefix + "noise_lacunarity", 2.0);
                    set.add(prefix + "noise_gain", .5);
                    set.add(prefix + "constant_amplitude", 1.0);
                }
            }
        }

        static void derive(const Node& item, std::span<Value> values) {
            auto read = [&](std::string_view key) -> Value& { return values[item.parameter_index(key)]; };
            if (std::get<bool>(read("adv_mode"))) return;
            double smoke                                   = std::get<double>(read("master_smoke")) * .01;
            double flame                                   = std::get<double>(read("master_flame")) * .01;
            double expansion                               = std::get<double>(read("master_expansion")) * .01;
            read("source.fuel_oif")                        = flame * 100.0;
            read("source.combustion_ignition_temperature") = 2600.0;
            read("source.combustion_temperature_gain")     = 12000.0 * flame;
            read("source.combustion_flames_gain")          = 100.0;
            read("source.combustion_fuel_loss")            = (60.0 - flame * 20.0) - flame * 20.0;
            read("source.combustion_gas_release")          = expansion * 300.0;
            read("source.extinction_smoke_temperature")    = 2160.0;
            read("source.extinction_flames_loss")          = 100.0;
            read("source.extinction_smoke_gain")           = smoke * 100.0;
            read("source.combustion_prog_combustion")      = 50.0;
            read("source.combustion_prog_extinction")      = 50.0;
            read("source.flames_oxygen_weight")            = 100.0;
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (!declared.label.empty()) return declared;
            if (item.kind == Kind::simulation) {
                bool colored    = std::get<bool>(item.parameter("advection.colored_smoke_mode").value);
                bool combustion = key == "adv_mode" || key.starts_with("master_") || key.starts_with("source.combustion_") || key.starts_with("source.extinction_") || key == "source.fuel_oif" || key == "source.flames_oxygen_weight";
                if (colored && combustion) return {};
                if (colored && (key == "dissipation.temperature" || key == "dissipation.fuel" || key == "dissipation.flames" || key == "source.fuel_dissipation" || key == "source.flames_dissipation")) return {};
                if (colored && (key == "diffusion.temperature_speed" || key == "diffusion.fuel_speed" || key == "diffusion.flames_speed")) return {};
                if (!colored && key == "diffusion.color_speed") return {};
                if (key == "advection.limit_velocity" && std::get<int>(item.parameter("advection.velocity_interpolation").value) == 0) return {};
                if (key == "advection.limit_voxels" && std::get<int>(item.parameter("advection.voxel_interpolation").value) == 0) return {};
                if (key == "fast_upscaler") return std::get<int>(item.parameter("upscale").value) > 1 ? ParameterLayout{"Fast upscaler", "Domain", {}, {}, 1, Widget::toggle} : ParameterLayout{};
                if (key == "projection_control_mode") return {"Control Mode", "Projection", "Simple|Advanced", {}, 1, Widget::choice};
                if (std::ranges::find(projection_parameters, key) != projection_parameters.end() && std::get<int>(item.parameter("projection_control_mode").value) == 0) return {};
                if (key == "diffusion.smoke_speed") return {"Smoke diffusion speed", "Diffusion", {}, "m/s"};
                if (key == "diffusion.temperature_speed") return {"Temperature diffusion speed", "Diffusion", {}, "m/s"};
                if (key == "diffusion.fuel_speed") return {"Fuel diffusion speed", "Diffusion", {}, "m/s"};
                if (key == "diffusion.flames_speed") return {"Flames diffusion speed", "Diffusion", {}, "m/s"};
                if (key == "diffusion.color_speed") return {"Color diffusion speed", "Diffusion", {}, "m/s"};
                if (key == "diffusion.velocity_speed") return {"Velocity diffusion speed", "Diffusion", {}, "m/s"};
                bool advanced = std::get<bool>(item.parameter("adv_mode").value);
                if (key == "adv_mode") return {"Advanced", "Combustion", {}, {}, 1, Widget::toggle};
                if (key == "master_smoke") return advanced ? ParameterLayout{} : ParameterLayout{"Generated smoke", "Combustion", {}, "%"};
                if (key == "master_flame") return advanced ? ParameterLayout{} : ParameterLayout{"Flame intensity", "Combustion", {}, "%"};
                if (key == "master_expansion") return advanced ? ParameterLayout{} : ParameterLayout{"Expansion", "Combustion", {}, "%"};
                if (!advanced && (key.starts_with("source.combustion_") || key.starts_with("source.extinction_") || key == "source.fuel_oif" || key == "source.flames_oxygen_weight")) return {};
                if (key == "upscale") return {"Upscaling", "Domain", "None|X2|X3|X4", {}, 1, Widget::choice};
                struct Entry {
                    std::string_view key;
                    ParameterLayout layout;
                };
                static constexpr Entry entries[]{{"grid_size", {"Voxel count", "Domain"}}, {"voxel_size", {"Voxel size", "Domain", {}, "m"}}, {"zero_position_x", {"Zero position on X", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"zero_position_y", {"Zero position on Y", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"zero_position_z", {"Zero position on Z", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"simulation_fps", {"Timestep", "Time Control", {}, "Hz"}}, {"dissipation.temperature", {"Temperature dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.velocity", {"Velocity dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.smoke", {"Smoke dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.fuel", {"Fuel dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.flames", {"Flames dissipation (*)", "Dissipation", {}, "%/s"}},
                    {"advection.colored_smoke_mode", {"Mode", "Simulation", "Combustion|Colored Smoke", {}, 1, Widget::choice}}, {"advection.limit_voxels", {"Prevent voxel overshoots", "Simulation", {}, {}, 1, Widget::toggle}}, {"advection.velocity_interpolation", {"Velocity Advection method", "Simulation", "Linear|Cubic", {}, 1, Widget::choice}}, {"advection.voxel_interpolation", {"Voxel Advection method", "Simulation", "Linear|Cubic", {}, 1, Widget::choice}}, {"advection.backtrace_order", {"Advection accuracy", "Simulation", "First Order|Second Order|Fourth Order", {}, 1, Widget::choice}}, {"advection.limit_velocity", {"Prevent velocity overshoots", "Simulation", {}, {}, 1, Widget::toggle}}, {"advection.advection_offset", {"Advection offset", "Simulation", {}, "m/s"}}, {"pressure.hourglass_filter_strength", {"Hourglass Filter Strength", "Projection", {}, "%"}}, {"boundary_mask", {"Solid bounds", "Force", {}, {}, 1, Widget::boundaries}},
                    {"pressure.collider_removal_amplifier", {"Collider Removal Amplifier", "Projection", {}, "%"}}, {"pressure.reuse_solution", {"Reuse Projection Solution", "Projection", {}, {}, 1, Widget::toggle}}, {"pressure.prevent_velocity_leakage", {"Prevent Velocity Leakage", "Projection", {}, {}, 1, Widget::toggle}}, {"pressure.projection_iterations", {"Projection Iterations", "Projection"}}, {"pressure.multigrid_cycles", {"Multigrid Cycles", "Projection"}}, {"pressure.solve_iterations", {"Solve Iterations", "Projection"}}, {"pressure.sor_iterations", {"SOR Iterations", "Projection"}}, {"pressure.correction_iterations", {"Correction Iterations", "Projection"}}, {"pressure.smooth_weight", {"Smooth weight", "Projection", {}, "%"}}, {"pressure.solve_weight", {"Solve weight", "Projection", {}, "%"}}, {"pressure.sor_weight", {"SOR weight", "Projection", {}, "%"}}, {"source.fuel_oif", {"Oxygen in fuel", "Combustion", {}, "%"}},
                    {"source.flames_oxygen_weight", {"Oxygen in flames (*)", "Combustion", {}, "%"}}, {"source.combustion_ignition_temperature", {"Combustion ignition temp", "Combustion", {}, "K"}}, {"source.combustion_temperature_gain", {"Combustion temp gain", "Combustion", {}, "K"}}, {"source.combustion_flames_gain", {"Combustion flames gain", "Combustion", {}, "%"}}, {"source.combustion_fuel_loss", {"Combustion fuel loss", "Combustion", {}, "%"}}, {"source.combustion_gas_release", {"Combustion gas release", "Combustion", {}, "%"}}, {"source.extinction_flames_loss", {"Extinction flames loss", "Combustion", {}, "%"}}, {"source.extinction_smoke_temperature", {"Extinction smoke temp", "Combustion", {}, "K"}}, {"source.extinction_smoke_gain", {"Extinction smoke gain", "Combustion", {}, "%"}}, {"source.combustion_prog_combustion", {"Progressive ignition", "Combustion", {}, "%"}}, {"source.combustion_prog_extinction", {"Progressive extinction", "Combustion", {}, "%"}},
                    {"source.smoke_dissipation", {"Smoke dissipation (-)", "Dissipation", {}, "%/s"}}, {"source.fuel_dissipation", {"Fuel dissipation (-)", "Dissipation", {}, "%/s"}}, {"source.flames_dissipation", {"Flames dissipation (-)", "Dissipation", {}, "%/s"}}, {"vorticity.vorticity", {"Small-scale intensity", "Vorticity", {}, "%"}}, {"vorticity.large_vorticity", {"Large-scale intensity", "Vorticity", {}, "%"}}, {"vorticity.vorticity_velocity", {"Velocity mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_temperature", {"Temperature mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_smoke", {"Smoke mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_constant", {"Constant mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_temperature_thresholds", {"Temperature range", "Vorticity", {}, "K"}}, {"vorticity.vorticity_smoke_thresholds", {"Smoke range", "Vorticity"}}, {"vorticity.vorticity_ramp", {"Ramp", "Vorticity"}}, {"source.force_tightness", {"Tightness", "Force", {}, "%"}},
                    {"source.buoyancy", {"Buoyancy", "Force", {}, "%"}}, {"source.smoke_weight", {"Smoke weight", "Force", {}, "%"}}, {"source.fuel_weight", {"Fuel weight", "Force", {}, "%"}}, {"source.overall_gravity", {"Gravity", "Force"}}, {"source.wind_direction", {"Wind direction", "Wind"}}, {"source.wind_speed", {"Wind speed", "Wind"}}, {"source.wind_chaos", {"Wind chaos", "Wind"}}, {"source.wind_randomization", {"Wind randomization", "Wind"}}, {"source.shredding_intensity", {"Shredding intensity", "Shredding", {}, "%"}}, {"source.shredding_temp_threshold", {"Temperature threshold", "Shredding", {}, "K"}}, {"source.shredding_threshold_width", {"Threshold width", "Shredding", {}, "K"}}, {"source.mask_shape", {"Mask shape", "Mask", "Sphere|Box|Cylinder", {}, 1, Widget::choice}}, {"source.mask_intensity", {"Mask intensity", "Mask"}}, {"source.mask_distance", {"Mask distance", "Mask"}}, {"freeze", {"Freeze Simulation", "Time Control", {}, {}, 1, Widget::toggle}}};
                auto found = std::ranges::find(entries, key, &Entry::key);
                return found == std::end(entries) ? ParameterLayout{} : found->layout;
            }
            if (item.kind == Kind::output) {
                if (key == "volume_post_process") return {"Volume post process", "Post Process", "None|Motion Blur|Sharpen|Dilate", {}, 1, Widget::choice};
                int process = std::get<int>(item.parameter("volume_post_process").value);
                if (key == "motionblur_intensity" && process == 1) return {"Motion blur intensity", "Post Process", {}, "%"};
                if (key.ends_with("_mb_style") && process == 1) {
                    if (key == "smoke_mb_style") return {"Smoke style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                    if (key == "temperature_mb_style") return {"Temperature style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                    if (key == "fuel_mb_style") return {"Fuel style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                    if (key == "flames_mb_style") return {"Flames style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                    if (key == "colored_smoke_mb_style") return {"Colored smoke style", "Post Process", "None|Box|Gaussian|Max", {}, 1, Widget::choice};
                }
                if (process == 2) {
                    if (key == "sharpen_smoke_intensity") return {"Sharpen smoke", "Post Process", {}, "%"};
                    if (key == "sharpen_temperature_intensity") return {"Sharpen temperature", "Post Process", {}, "%"};
                    if (key == "sharpen_fuel_intensity") return {"Sharpen fuel", "Post Process", {}, "%"};
                    if (key == "sharpen_flames_intensity") return {"Sharpen flames", "Post Process", {}, "%"};
                    if (key == "sharpen_colored_smoke_intensity") return {"Sharpen colors", "Post Process", {}, "%"};
                }
                if (process == 3) {
                    if (key == "dilate_smoke") return {"Smoke dilate", "Post Process", {}, "%"};
                    if (key == "dilate_temperature") return {"Temperature dilate", "Post Process", {}, "%"};
                    if (key == "dilate_fuel") return {"Fuel dilate", "Post Process", {}, "%"};
                    if (key == "dilate_flames") return {"Flames dilate", "Post Process", {}, "%"};
                    if (key == "dilate_colored_smoke") return {"Colored smoke dilate", "Post Process", {}, "%"};
                    if (key == "dilate_softness") return {"Dilate softness", "Post Process", {}, "%"};
                }
                if (key.starts_with("modulations.")) {
                    int slot    = key[12] - '0';
                    auto suffix = key.substr(14);
                    constexpr std::string_view groups[]{"Post Modulation", "Post Modulation 2", "Post Modulation 3", "Post Modulation 4"};
                    auto group = groups[slot];
                    if (suffix == "active") return {"Active", group, {}, {}, 1, Widget::toggle};
                    if (!std::get<bool>(item.parameter("modulations." + std::to_string(slot) + ".active").value)) return {};
                    if (suffix == "source_combustion") return {"Source", group, "Smoke|Temperature|Fuel|Flames|Velocity|Vorticity|Height|Post Processed Smoke|Post Processed Temperature|Post Processed Fuel|Post Processed Flames|Pre Processed Smoke|Pre Processed Temperature|Pre Processed Fuel|Pre Processed Flames|Masking Shapes SDF|Noise|Constant", {}, 1, Widget::choice};
                    if (suffix == "target_combustion") return {"Target", group, "Smoke|Temperature|Flames|Fuel|Smoke and Flames|All", {}, 1, Widget::choice};
                    if (suffix == "operator_combustion") return {"Operator", group, "Replace|Add Sub|Min|Max|Multiply", {}, 1, Widget::choice};
                    if (suffix == "source_range") return {"Source Range", group, {}, "%"};
                    if (suffix == "target_range") return {"Target Range", group, {}, "%"};
                    if (suffix == "mask_source") return {"Masking Source", group, "None|Smoke|Temperature|Fuel|Flames|Velocity|Vorticity|Height|Post Processed Smoke|Post Processed Temperature|Post Processed Fuel|Post Processed Flames|Pre Processed Smoke|Pre Processed Temperature|Pre Processed Fuel|Pre Processed Flames|Masking Shapes SDF|Noise", {}, 1, Widget::choice};
                    int source = std::get<int>(item.parameter("modulations." + std::to_string(slot) + ".source_combustion").value);
                    int mask   = std::get<int>(item.parameter("modulations." + std::to_string(slot) + ".mask_source").value);
                    if (mask != 0) {
                        if (suffix == "mask_source_range") return {"Masking Source Range", group, {}, "%"};
                        if (suffix == "mask_target_range") return {"Masking Target Range", group, {}, "%"};
                    }
                    if (source == 17 && suffix == "constant_amplitude") return {"Constant Amplitude", group};
                    if (source == 16 || mask == 17) {
                        if (suffix == "noise_seed") return {"Noise Seed", group};
                        if (suffix == "noise_size") return {"Noise scale", group};
                        if (suffix == "noise_position") return {"Noise Position", group, {}, "m"};
                        if (suffix == "noise_speed") return {"Noise animation speed", group};
                        if (suffix == "noise_octaves") return {"Noise Octaves", group};
                        if (suffix == "noise_lacunarity") return {"Noise FBM Lacunarity", group};
                        if (suffix == "noise_gain") return {"Noise FBM Gain", group};
                    }
                    return {};
                }
                if (key == "border_mask_ramp") return {"Mask ramp", "Slicing Mask"};
                struct Face {
                    std::string_view name;
                    std::string_view width;
                    std::string_view border;
                };
                constexpr Face faces[]{{"x_minus", "X minimum width", "X minimum offset"}, {"x_plus", "X maximum width", "X maximum offset"}, {"y_minus", "Y minimum width", "Y minimum offset"}, {"y_plus", "Y maximum width", "Y maximum offset"}, {"z_minus", "Z minimum width", "Z minimum offset"}, {"z_plus", "Z maximum width", "Z maximum offset"}};
                for (auto face : faces) {
                    if (key == std::string(face.name) + "_width") return {face.width, "Slicing Mask", {}, "%"};
                    if (key == std::string(face.name) + "_border") return {face.border, "Slicing Mask", {}, "%"};
                }
                return {};
            }
            return {};
        }
        static ParameterLayout curve(const Node& item, std::size_t index) {
            auto pass = index / 3, slot = index % 3;
            auto prefix = "modulations." + std::to_string(pass) + ".";
            if (!std::get<bool>(item.parameter(prefix + "active").value)) return {};
            int source = std::get<int>(item.parameter(prefix + "source_combustion").value);
            int mask   = std::get<int>(item.parameter(prefix + "mask_source").value);
            if (slot == 0 && source != 16 && mask != 17 || slot == 2 && mask == 0) return {};
            constexpr std::string_view labels[]{"Per octave curve", "Remapping Curve", "Masking Curve"};
            constexpr std::string_view groups[]{"Post Modulation", "Post Modulation 2", "Post Modulation 3", "Post Modulation 4"};
            return {labels[slot], groups[pass]};
        }

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::simulation, "Simulation", "Simulation", simulation_outputs, simulation_inputs, simulation_fields, Change::simulation, populate, layout, {}, derive},
            {Kind::output, "Volume Processing", "Volume", output_outputs, output_inputs, output_fields, Change::volume, populate, layout, curve},
        };
    };
    constinit const std::span<const Definition> Definition::simulation{SimulationNodes::nodes};
}
