#include "../solver/math.cuh"
#include "schema.cuh"
#include <algorithm>
#include <bit>
#include <numbers>
#include <string>
namespace node {
    ParameterLayout parameter_layout(const Node& item, std::string_view key) {
        auto payload = item.kind == Kind::render ? Payload::render : definition(item.kind).outputs.front().payload;
        if (item.kind == Kind::shading) {
            if (key == "element_smoke_level") return {"Render smoke", "Density", {}, {}, 1, Widget::toggle};
            if (key == "smoke_density_scale") return {"Smoke density scale", "Density", {}, "%"};
            if (key == "smoke_density_min") return {"Smoke density min limit", "Density", {}, "%"};
            if (key == "smoke_density_clamp") return {"Smoke density clamp", "Density", {}, "%"};
            if (key == "element_flames_level") return {"Render flames", "Density", {}, {}, 1, Widget::toggle};
            if (key == "flames_density_scale") return {"Flames density scale", "Density", {}, "%"};
            if (key == "flames_density_min") return {"Flames density min limit", "Density", {}, "%"};
            if (key == "element_fuel_level") return {"Render fuel", "Density", {}, {}, 1, Widget::toggle};
            if (key == "fuel_density_scale") return {"Fuel density scale", "Density", {}, "%"};
            if (key == "fuel_density_min") return {"Fuel density min limit", "Density", {}, "%"};
        }
        if (key == "shape_active") return {"Shape Activity", "Main", {}, {}, 1, Widget::toggle};
        if (key == "force_active") return {"Force activity", item.kind == Kind::force_vorticles ? "Main" : "General", {}, {}, 1, Widget::toggle};
        if (payload == Payload::force && key == "mode") return {"Mode", "General", "Volume & Particles|Volume|Particles", {}, 1, Widget::choice};
        if (item.kind == Kind::shape_noise) {
            if (key == "scale") return {"Scale", "Main"};
            if (key == "seed") return {"Seed", "Main"};
            if (key == "octaves") return {"Octaves", "Main"};
            if (key == "lacunarity") return {"Lacunarity", "Main"};
            if (key == "gain") return {"Gain", "Main"};
            if (key == "amplitude") return {"Amplitude", "Main"};
            if (key == "bias") return {"Bias", "Main"};
            if (key == "animation_speed") return {"Animation speed", "Main"};
            return {};
        }
        if (key == "position") return {"Position", "Transform", {}, "m"};
        if (key == "rotation") return {"Rotation", "Transform", {}, "deg"};
        if (key == "rot") return {};
        if (key == "pos") return {"Position", "Transform", {}, "m"};
        if (key == "scale") {
            if (payload == Payload::force && item.kind != Kind::force_noise && item.kind != Kind::force_vector_field) return {"Additional pressure rate", "General"};
            return {"Scale", "Transform"};
        }
        if (item.kind == Kind::force_vorticles) {
            if (key == "seed") return {"Vorticles seed", "Main"};
            if (key == "count") return {"Vorticles count", "Main"};
            if (key == "spawn_position_type") return {"Position spawn shape", "Position", "Fill Volume|Box|Sphere|Line|Spiral", {}, 1, Widget::choice};
            int shape = std::get<int>(parameter(item, "spawn_position_type").value);
            if (key == "box_size" && shape == 1) return {"Size", "Position", {}, "m"};
            if (key == "surface" && shape == 1) return {"Spawn on surface", "Position", {}, {}, 1, Widget::toggle};
            if (key == "sphere_radius" && shape == 2) return {"Radius", "Position", {}, "m"};
            if (key == "line_length" && shape == 3) return {"Length", "Position", {}, "m"};
            if (shape == 4) {
                if (key == "spiral_radius") return {"Radius", "Position", {}, "m"};
                if (key == "spiral_revolutions") return {"Revolutions", "Position"};
                if (key == "spiral_height") return {"Height", "Position", {}, "m"};
                if (key == "spiral_pinching") return {"Pinching", "Position", {}, "%"};
            }
            if (key == "randomize_position") return {"Randomize position", "Position", {}, "m"};
            if (key == "advection") return {"Advection intensity", "Position", {}, "%"};
            if (key == "damping") return {"Orientation damping", "Orientation", {}, "%"};
            if (key == "spawn_rotation_type") return {"Orientation spawn type", "Orientation", "Constant|Shape Aligned|Point to Center|Random", {}, 1, Widget::choice};
            int orientation = std::get<int>(parameter(item, "spawn_rotation_type").value);
            if (key == "orientation_const" && orientation == 0) return {"Orientation", "Orientation"};
            if (key == "spawn_rotation_axis" && (orientation == 1 || orientation == 2)) return {"Orientation axis", "Orientation", "Primary|Secondary|Tertiary", {}, 1, Widget::choice};
            if (key == "invert_rotation_axis") return {"Invert direction", "Orientation", {}, {}, 1, Widget::toggle};
            if (key == "randomize_rotation_axis") return {"Randomize direction", "Orientation", {}, {}, 1, Widget::toggle};
            if (key == "randomize_orientation") return {"Randomize orientation", "Orientation", {}, "%"};
            if (key == "min_life") return {"Min life", "Life", {}, "s"};
            if (key == "max_life") return {"Max life", "Life", {}, "s"};
            if (key == "ramp") return {"Force attenuation", "Force"};
            if (key == "min_velocity") return {"Min twist velocity", "Force"};
            if (key == "max_velocity") return {"Max twist velocity", "Force"};
            if (key == "min_push_velocity") return {"Min push velocity", "Force"};
            if (key == "max_push_velocity") return {"Max push velocity", "Force"};
            if (key == "min_size") return {"Vorticles min radius", "Size", {}, "voxels"};
            if (key == "max_size") return {"Vorticles max radius", "Size", {}, "voxels"};
            if (key == "size_spreading" && (shape == 3 || shape == 4)) return {"Min max usage", "Size", "Random|Ramp Up|Ramp Down", {}, 1, Widget::choice};
            return {};
        }
        if (item.kind == Kind::shape_transform) return {};
        if (item.kind == Kind::shape_burst) {
            static constexpr std::string_view distribution = "Evenly Distributed|Random|Center To Outside|Outside To Center|X Axis Upward|X Axis Downward|Y Axis Upward|Y Axis Downward|Z Axis Upward|Z Axis Downward";
            if (key == "element_count") return {"Amount of shapes", "Main"};
            if (key == "seed") return {"Random seed", "Main"};
            if (key == "emission") return {"Emission type", "Main", "Single Burst|Repeated Bursts", {}, 1, Widget::choice};
            if (key == "trigger" && std::get<int>(parameter(item, "emission").value) == 0) return {"Trigger", "Main", {}, {}, 1, Widget::toggle};
            if (key == "burst_duration") return {"Burst duration", "Main", {}, "s"};
            if (key == "interval" && std::get<int>(parameter(item, "emission").value) == 1) return {"Burst interval", "Main", {}, "s"};
            if (key == "expansion_duration") return {"Range of shapes duration", "Main", {}, "s"};
            if (key == "distribution") return {"Distribution shape", "Positions", "Box Random|Box Evenly Distributed On X|Box Evenly Distributed On Y|Box Evenly Distributed On Z|Ellipsoid Random|Ellipsoid Evenly Distributed", {}, 1, Widget::choice};
            if (key == "extents") return {"Extend on X, Y, Z-axis", "Positions", {}, "m"};
            if (key == "trigger_order") return {"Trigger order", "Shapes", "Evenly Distributed|Random|Center To Outside|Outside To Center|X Axis Upward|X Axis Downward|Y Axis Upward|Y Axis Downward|Z Axis Upward|Z Axis Downward|Simultaneous", {}, 1, Widget::choice};
            if (key == "initial_radius") return {"Initial radius", "Shapes", {}, "m"};
            if (key == "size_distribution") return {"Size distribution", "Shapes", distribution, {}, 1, Widget::choice};
            if (key == "expansion_range") return {"Range of expansion", "Shapes", {}, "%"};
            if (key == "shape") return {"Shape type", "Shapes", "Sphere|Cylinder|Ring|Hollow Sphere|Spike", {}, 1, Widget::choice};
            int shape = std::get<int>(parameter(item, "shape").value);
            if (shape == 1 || shape == 2 || shape == 4) {
                bool relative = std::get<bool>(parameter(item, "relative_thickness").value);
                if (key == "relative_thickness") return {"Thickness is relative", "Shapes", {}, {}, 1, Widget::toggle};
                if (key == "thickness_percent" && relative) return {"Relative thickness", "Shapes", {}, "%"};
                if (key == "thickness" && !relative) return {"Absolute thickness", "Shapes", {}, "m"};
                if (key == "shape_rotation") return {"Shape rotation", "Shapes", {}, "deg"};
                if (key == "rotation_randomness") return {"Rotation randomness", "Shapes", {}, "deg"};
            }
            if (shape == 2 || shape == 3) {
                bool relative = std::get<bool>(parameter(item, "relative_width").value);
                if (key == "relative_width") return {"Width is relative", "Shapes", {}, {}, 1, Widget::toggle};
                if (key == "width_percent" && relative) return {"Relative width", "Shapes", {}, "%"};
                if (key == "width" && !relative) return {"Absolute width", "Shapes", {}, "m"};
            }
            if (key == "velocity_injection") return {"Velocity injection", "Shapes", {}, "%"};
            return {};
        }
        if (item.kind == Kind::simulation) {
            bool colored    = std::get<bool>(parameter(item, "advection.colored_smoke_mode").value);
            bool combustion = key == "adv_mode" || key.starts_with("master_") || key.starts_with("source.combustion_") || key.starts_with("source.extinction_") || key == "source.fuel_oif" || key == "source.flames_oxygen_weight";
            if (colored && combustion) return {};
            if (colored && (key == "dissipation.temperature" || key == "dissipation.fuel" || key == "dissipation.flames" || key == "source.fuel_dissipation" || key == "source.flames_dissipation")) return {};
            if (colored && (key == "diffusion.temperature_speed" || key == "diffusion.fuel_speed" || key == "diffusion.flames_speed")) return {};
            if (!colored && key == "diffusion.color_speed") return {};
            if (key == "advection.limit_velocity" && std::get<int>(parameter(item, "advection.velocity_interpolation").value) == 0) return {};
            if (key == "advection.limit_voxels" && std::get<int>(parameter(item, "advection.voxel_interpolation").value) == 0) return {};
            if (key == "fast_upscaler") return std::get<int>(parameter(item, "upscale").value) > 1 ? ParameterLayout{"Fast upscaler", "Domain", {}, {}, 1, Widget::toggle} : ParameterLayout{};
            if (key == "projection_control_mode") return {"Control Mode", "Projection", "Simple|Advanced", {}, 1, Widget::choice};
            if (std::ranges::find(projection_parameters, key) != projection_parameters.end() && std::get<int>(parameter(item, "projection_control_mode").value) == 0) return {};
            if (key == "diffusion.smoke_speed") return {"Smoke diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.temperature_speed") return {"Temperature diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.fuel_speed") return {"Fuel diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.flames_speed") return {"Flames diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.color_speed") return {"Color diffusion speed", "Diffusion", {}, "m/s"};
            if (key == "diffusion.velocity_speed") return {"Velocity diffusion speed", "Diffusion", {}, "m/s"};
            bool advanced = std::get<bool>(parameter(item, "adv_mode").value);
            if (key == "adv_mode") return {"Advanced", "Combustion", {}, {}, 1, Widget::toggle};
            if (key == "master_smoke") return advanced ? ParameterLayout{} : ParameterLayout{"Generated smoke", "Combustion", {}, "%"};
            if (key == "master_flame") return advanced ? ParameterLayout{} : ParameterLayout{"Flame intensity", "Combustion", {}, "%"};
            if (key == "master_expansion") return advanced ? ParameterLayout{} : ParameterLayout{"Expansion", "Combustion", {}, "%"};
            if (!advanced && (key.starts_with("source.combustion_") || key.starts_with("source.extinction_") || key == "source.fuel_oif" || key == "source.flames_oxygen_weight")) return {};
            if (key == "upscale") return {"Upscaling", "Domain", "None|X2|X3|X4", {}, 1, Widget::choice};
            if (key == "looping_mode") return {"Looping Mode", "Time Control", "No Looping|Loop Simulation|Repeat Simulation", {}, 1, Widget::choice};
            if (key == "loop_bounds" || key == "blending_mode" || key == "blending_curve") {
                if (std::get<int>(parameter(item, "looping_mode").value) != 1) return {};
                if (key == "loop_bounds") return {"Loop Bounds", "Time Control", {}, "frames"};
                if (key == "blending_mode") return {"Blending Mode", "Time Control", "1st Interval|2nd Interval|Static Blend|Dynamic Blend", {}, 1, Widget::choice};
                return {"Blending Curve", "Time Control", "Linear|Smoothstep|Quadratic Smoothstep|Quadratic|Cubic|Quintic", {}, 1, Widget::choice};
            }
            if (key == "repeat_frames") return std::get<int>(parameter(item, "looping_mode").value) == 2 ? ParameterLayout{"Repeat Frame", "Time Control", {}, "frames"} : ParameterLayout{};
            struct Entry {
                std::string_view key;
                ParameterLayout layout;
            };
            static constexpr Entry entries[]{{"grid_size", {"Voxel count", "Domain"}}, {"voxel_size", {"Voxel size", "Domain", {}, "m"}}, {"bounds_position", {"Bounds Position", "Domain", {}, "m"}}, {"zero_position_x", {"Zero position on X", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"zero_position_y", {"Zero position on Y", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"zero_position_z", {"Zero position on Z", "Domain", "Min|Center|Max", {}, 1, Widget::choice}}, {"simulation_fps", {"Timestep", "Time Control", {}, "Hz"}}, {"dissipation.temperature", {"Temperature dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.velocity", {"Velocity dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.smoke", {"Smoke dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.fuel", {"Fuel dissipation (*)", "Dissipation", {}, "%/s"}}, {"dissipation.flames", {"Flames dissipation (*)", "Dissipation", {}, "%/s"}},
                {"advection.colored_smoke_mode", {"Mode", "Simulation", "Combustion|Colored Smoke", {}, 1, Widget::choice}}, {"advection.limit_voxels", {"Prevent voxel overshoots", "Simulation", {}, {}, 1, Widget::toggle}}, {"advection.velocity_interpolation", {"Velocity Advection method", "Simulation", "Linear|Cubic", {}, 1, Widget::choice}}, {"advection.voxel_interpolation", {"Voxel Advection method", "Simulation", "Linear|Cubic", {}, 1, Widget::choice}}, {"advection.backtrace_order", {"Advection accuracy", "Simulation", "First Order|Second Order|Fourth Order", {}, 1, Widget::choice}}, {"advection.limit_velocity", {"Prevent velocity overshoots", "Simulation", {}, {}, 1, Widget::toggle}}, {"advection.advection_offset", {"Advection offset", "Simulation", {}, "m/s"}}, {"pressure.hourglass_filter_strength", {"Hourglass Filter Strength", "Projection", {}, "%"}}, {"boundary_mask", {"Solid bounds", "Force", {}, {}, 1, Widget::boundaries}},
                {"pressure.collider_removal_amplifier", {"Collider Removal Amplifier", "Projection", {}, "%"}}, {"pressure.reuse_solution", {"Reuse Projection Solution", "Projection", {}, {}, 1, Widget::toggle}}, {"pressure.prevent_velocity_leakage", {"Prevent Velocity Leakage", "Projection", {}, {}, 1, Widget::toggle}}, {"pressure.projection_iterations", {"Projection Iterations", "Projection"}}, {"pressure.multigrid_cycles", {"Multigrid Cycles", "Projection"}}, {"pressure.solve_iterations", {"Solve Iterations", "Projection"}}, {"pressure.sor_iterations", {"SOR Iterations", "Projection"}}, {"pressure.correction_iterations", {"Correction Iterations", "Projection"}}, {"pressure.smooth_weight", {"Smooth weight", "Projection", {}, "%"}}, {"pressure.solve_weight", {"Solve weight", "Projection", {}, "%"}}, {"pressure.sor_weight", {"SOR weight", "Projection", {}, "%"}}, {"source.fuel_oif", {"Oxygen in fuel", "Combustion", {}, "%"}}, {"source.flames_oxygen_weight", {"Oxygen in flames (*)", "Combustion", {}, "%"}},
                {"source.combustion_ignition_temperature", {"Combustion ignition temp", "Combustion", {}, "K"}}, {"source.combustion_temperature_gain", {"Combustion temp gain", "Combustion", {}, "K"}}, {"source.combustion_flames_gain", {"Combustion flames gain", "Combustion", {}, "%"}}, {"source.combustion_fuel_loss", {"Combustion fuel loss", "Combustion", {}, "%"}}, {"source.combustion_gas_release", {"Combustion gas release", "Combustion", {}, "%"}}, {"source.extinction_flames_loss", {"Extinction flames loss", "Combustion", {}, "%"}}, {"source.extinction_smoke_temperature", {"Extinction smoke temp", "Combustion", {}, "K"}}, {"source.extinction_smoke_gain", {"Extinction smoke gain", "Combustion", {}, "%"}}, {"source.combustion_prog_combustion", {"Progressive ignition", "Combustion", {}, "%"}}, {"source.combustion_prog_extinction", {"Progressive extinction", "Combustion", {}, "%"}}, {"source.smoke_dissipation", {"Smoke dissipation (-)", "Dissipation", {}, "%/s"}},
                {"source.fuel_dissipation", {"Fuel dissipation (-)", "Dissipation", {}, "%/s"}}, {"source.flames_dissipation", {"Flames dissipation (-)", "Dissipation", {}, "%/s"}}, {"vorticity.vorticity", {"Small-scale intensity", "Vorticity", {}, "%"}}, {"vorticity.large_vorticity", {"Large-scale intensity", "Vorticity", {}, "%"}}, {"vorticity.vorticity_velocity", {"Velocity mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_temperature", {"Temperature mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_smoke", {"Smoke mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_constant", {"Constant mask", "Vorticity", {}, "%"}}, {"vorticity.vorticity_temperature_thresholds", {"Temperature range", "Vorticity", {}, "K"}}, {"vorticity.vorticity_smoke_thresholds", {"Smoke range", "Vorticity"}}, {"vorticity.vorticity_ramp", {"Ramp", "Vorticity"}}, {"source.force_tightness", {"Tightness", "Force", {}, "%"}}, {"source.buoyancy", {"Buoyancy", "Force", {}, "%"}},
                {"source.smoke_weight", {"Smoke weight", "Force", {}, "%"}}, {"source.fuel_weight", {"Fuel weight", "Force", {}, "%"}}, {"source.overall_gravity", {"Gravity", "Force"}}, {"source.wind_direction", {"Wind direction", "Wind"}}, {"source.wind_speed", {"Wind speed", "Wind"}}, {"source.wind_chaos", {"Wind chaos", "Wind"}}, {"source.wind_randomization", {"Wind randomization", "Wind"}}, {"source.shredding_intensity", {"Shredding intensity", "Shredding", {}, "%"}}, {"source.shredding_temp_threshold", {"Temperature threshold", "Shredding", {}, "K"}}, {"source.shredding_threshold_width", {"Threshold width", "Shredding", {}, "K"}}, {"source.mask_shape", {"Mask shape", "Mask", "Sphere|Box|Cylinder", {}, 1, Widget::choice}}, {"source.mask_intensity", {"Mask intensity", "Mask"}}, {"source.mask_distance", {"Mask distance", "Mask"}}, {"freeze", {"Freeze Simulation", "Time Control", {}, {}, 1, Widget::toggle}}};
            auto found = std::ranges::find(entries, key, &Entry::key);
            return found == std::end(entries) ? ParameterLayout{} : found->layout;
        }
        if (payload == Payload::force) {
            if (key == "tether_shape") return {"Tether Mask Shapes", "General", {}, {}, 1, Widget::toggle};
            if (key == "mask_smoke") return {"Smoke mask", "Masking", {}, "%"};
            if (key == "mask_temperature") return {"Temperature mask", "Masking", {}, "%"};
            if (key == "mask_velocity") return {"Velocity mask", "Masking", {}, "%"};
            if (key == "mask_constant") return {"Constant mask", "Masking", {}, "%"};
            if (key == "range_smoke") return {"Smoke Range", "Masking", {}, "%"};
            if (key == "range_temperature") return {"Temperature Range", "Masking", {}, "K"};
            if (key == "push_strength") return {"Push Strength", "General"};
            if (key == "twist_strength") return {"Twist Strength", "General"};
            if (key == "repel_strength") return {"Repel Strength", "General"};
            if (key == "additional_pressure_rate") return {"Additional pressure rate", "General"};
            if (key == "radius") return {"Radius", "General", {}, "m"};
            if (key == "falloff") return {"Falloff", "General", "None|Linear|Quadratic|Cubic|Custom", {}, 1, Widget::choice};
            if (key.starts_with("falloff_") || key == "inverse_falloff" || key == "use_segment" || key == "segment_length") {
                int falloff = std::get<int>(parameter(item, "falloff").value);
                if (falloff == 0) return {};
                if (key == "inverse_falloff") return {"Inverse falloff", "General", {}, {}, 1, Widget::toggle};
                if (key == "falloff_percent") return {"Falloff percent", "General", {}, "%"};
                if (key == "falloff_distance") return {"Falloff distance", "General", {}, "m"};
                if (key == "falloff_inner_bound") return {"Falloff inner bound", "General", {}, "m"};
                if (key == "falloff_exponent" && falloff == 4) return {"Falloff exponent", "General"};
                if (key == "use_segment") return {"Use segment", "General", {}, {}, 1, Widget::toggle};
                if (key == "segment_length" && std::get<bool>(parameter(item, "use_segment").value)) return {"Segment length", "General", {}, "m"};
                return {};
            }
            if (key == "chaos_scale") return {"Chaos scale", "Chaos"};
            if (key == "chaos_animation_speed") return {"Chaos animation speed", "Chaos"};
            if (key == "chaos_intensity") return {"Chaos intensity", "Chaos", {}, "%"};
            if (key == "chaos_seed") return {"Chaos seed", "Chaos"};
            if (key == "seed") return {"Seed", "General"};
            if (key == "octaves") return {"Octaves", "General"};
            if (key == "lacunarity") return {"Lacunarity", "General"};
            if (key == "gain") return {"Gain", "General"};
            if (key == "amplitude") return {"Amplitude", "General"};
            if (key == "bias") return {"Bias", "General"};
            if (key == "animation_speed") return {"Animation speed", "General"};
            if (key == "curl_noise") return {"Curl noise", "General", {}, {}, 1, Widget::toggle};
            return {};
        }
        if (item.kind == Kind::emitter || item.kind == Kind::collider) {
            if (item.kind == Kind::collider && key == "mode") return {"Mode", "General", "Volume and Particles|Volume|Particles", {}, 1, Widget::choice};
            if (key == "emit_active") return {"Emitter activity", "Activity", {}, {}, 1, Widget::toggle};
            if (key == "collider_active") return {"Collider activity", "General", {}, {}, 1, Widget::toggle};
            if (key == "ignore_collisions") return {"Ignore collisions", "General", {}, {}, 1, Widget::toggle};
            if (key == "burst_duration") return {"Duration of burst", "Activity", {}, "s"};
            if (key == "burst_interval") return {"Burst interval", "Activity", {}, "s"};
            if (item.kind == Kind::emitter) {
                constexpr std::string_view channels[]{"temperature", "fuel", "smoke"};
                constexpr std::string_view methods[]{"Temperature emission type", "Fuel emission type", "Smoke emission type"};
                for (int c = 0; c < 3; ++c) {
                    std::string prefix(channels[c]);
                    if (key == prefix + "_emission_type") return {methods[c], "Emission", "No Emission|Add|Add Clamped|Replace", {}, 1, Widget::choice};
                    int method = std::get<int>(parameter(item, prefix + "_emission_type").value);
                    if ((key == prefix + "_strength" && method != 3) || (key == prefix + "_rate" && method != 1 && method != 2) || (key == prefix + "_max" && method < 2)) return {};
                }
            }
            if (key == "divergence_rnd_intensity") return {"Pressure random intensity", "Pressure", {}, "%"};
            if (key == "divergence_rnd_scale") return {"Pressure random scale", "Pressure"};
            if (key == "divergence_rnd_seed") return {"Pressure random seed", "Pressure"};
            if (key == "divergence_rnd_speed") return {"Pressure random speed", "Pressure"};
            if (key == "smoke_strength") return {"Smoke", "Emission", {}, "%"};
            if (key == "fuel_strength") return {"Fuel", "Emission", {}, "%"};
            if (key == "temperature_strength") return {"Temperature", "Emission", {}, "K"};
            if (key == "temperature_rate") return {"Temperature rate", "Emission", {}, "K/s"};
            if (key == "smoke_rate") return {"Smoke Rate", "Emission", {}, "%/s"};
            if (key == "fuel_rate") return {"Fuel Rate", "Emission", {}, "%/s"};
            if (key == "smoke_max") return {"Max smoke", "Emission", {}, "%"};
            if (key == "fuel_max") return {"Max fuel", "Emission", {}, "%"};
            if (key == "temperature_max") return {"Max temperature", "Emission", {}, "K"};
            if (key == "smoke_tightness") return {"Smoke tightness", "Emission", {}, "%", 100};
            if (key == "fuel_tightness") return {"Fuel tightness", "Emission", {}, "%", 100};
            if (key == "temperature_tightness") return {"Temperature tightness", "Emission", {}, "%", 100};
            if (key == "velocity_transfer") return {"Velocity transfer", item.kind == Kind::emitter ? "Velocity" : "Physics", {}, "%"};
            if (key == "divergence_rate") return {"Additional pressure rate", "Pressure"};
            if (key == "emission_smoothness") return {"Emission gradient", "Emission"};
            if (key == "smoke_primary_color") return {"Smoke color", "Emission", {}, {}, 1, Widget::color};
            return {};
        }
        if (payload == Payload::shape) {
            if (key == "type" && item.kind == Kind::shape) return {"Shape", "Main", "Sphere|Box|Rounded Box|Capsule|Torus|Cylinder|Rounded Cylinder|Tube|Cone|Rounded Cone|Ellipsoid|Hemisphere|Spiral", {}, 1, Widget::choice};
            if (key == "type" && item.kind == Kind::modifier) return {"Type", "Main", "Rounding|Golf ball|Invert|Shell", {}, 1, Widget::choice};
            if (key == "type" && item.kind == Kind::blend) return {"Type", "Main", "Union|Smooth Union|Subtraction|Smooth Subtraction|Intersection|Smooth Intersection|Add|Morph", {}, 1, Widget::choice};
            int type = std::get<int>(parameter(item, "type").value);
            if (item.kind == Kind::shape) {
                struct Entry {
                    int type;
                    std::string_view key;
                    std::string_view label;
                };
                static constexpr Entry entries[]{{0, "sphere_radius", "Radius"}, {0, "sphere_trace", "Trace"}, {1, "box_size", "Size"}, {2, "rounded_box_size", "Size"}, {2, "rounded_box_bevel", "Bevel"}, {3, "capsule_radius", "Radius"}, {3, "capsule_length", "Length"}, {4, "torus_inner_radius", "Inner radius"}, {4, "torus_outer_radius", "Outer radius"}, {5, "cylinder_radius", "Radius"}, {5, "cylinder_height", "Height"}, {6, "rounded_cylinder_radius", "Radius"}, {6, "rounded_cylinder_height", "Height"}, {6, "rounded_cylinder_bevel", "Bevel"}, {7, "tube_radius", "Radius"}, {7, "tube_height", "Height"}, {7, "tube_cap_one", "Cap one"}, {7, "tube_cap_two", "Cap two"}, {7, "tube_thickness", "Thickness"}, {8, "cone_radius_one", "Radius one"}, {8, "cone_radius_two", "Radius two"}, {8, "cone_height", "Height"}, {9, "rounded_cone_radius_one", "Radius one"}, {9, "rounded_cone_radius_two", "Radius two"}, {9, "rounded_cone_height", "Height"}, {10, "ellipsoid_radius", "Radius"}, {11, "hemisphere_radius", "Radius"},
                    {12, "spiral_radius", "Radius"}, {12, "spiral_revolutions", "Revolutions"}, {12, "spiral_height", "Height"}, {12, "spiral_pinching", "Pinching"}};
                for (const auto& entry : entries)
                    if (entry.type == type && entry.key == key) {
                        if (key == "sphere_trace" || key.starts_with("tube_cap_")) return {entry.label, "Main", {}, {}, 1, Widget::toggle};
                        return {entry.label, "Main", {}, key == "spiral_pinching" ? "%" : key == "spiral_revolutions" ? "" : "m"};
                    }
            } else if (item.kind == Kind::modifier) {
                if (type == 0 && key == "thickness") return {"Thickness", "Main"};
                if (type == 1 && key == "frequency") return {"Frequency", "Main"};
                if (type == 1 && key == "amplitude") return {"Amplitude", "Main"};
                if (type == 2 && key == "offset") return {"Offset", "Main"};
                if (type == 3 && key == "shell_thickness") return {"Thickness", "Main"};
                if (type == 3 && key == "shell_alignment") return {"Direction", "Main", "Inward|Centered|Outward", {}, 1, Widget::choice};
            } else if (item.kind == Kind::blend) {
                if ((type == 1 || type == 3 || type == 5) && key == "smoothness") return {"Smoothness", "Main"};
                if ((type == 2 || type == 3 || type == 6) && key == "bias") return {"Bias", "Main"};
                if (type == 6 && key == "range") return {"Range", "Main"};
                if (type == 6 && key == "amplitude") return {"Amplitude", "Main"};
                if (type == 7 && key == "weight") return {"Weight", "Main"};
            }
            if (key == "seed") return {"Seed", "Main"};
            if (key == "octaves") return {"Octaves", "Main"};
            return {};
        }
        if (item.kind == Kind::output) {
            if (key == "volume_post_process") return {"Volume post process", "Post Process", "None|Motion Blur|Sharpen|Dilate", {}, 1, Widget::choice};
            int process = std::get<int>(parameter(item, "volume_post_process").value);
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
                if (!std::get<bool>(parameter(item, "modulations." + std::to_string(slot) + ".active").value)) return {};
                if (suffix == "source_combustion") return {"Source", group, "Smoke|Temperature|Fuel|Flames|Velocity|Vorticity|Height|Post Processed Smoke|Post Processed Temperature|Post Processed Fuel|Post Processed Flames|Pre Processed Smoke|Pre Processed Temperature|Pre Processed Fuel|Pre Processed Flames|Masking Shapes SDF|Noise|Constant", {}, 1, Widget::choice};
                if (suffix == "target_combustion") return {"Target", group, "Smoke|Temperature|Flames|Fuel|Smoke and Flames|All", {}, 1, Widget::choice};
                if (suffix == "operator_combustion") return {"Operator", group, "Replace|Add Sub|Min|Max|Multiply", {}, 1, Widget::choice};
                if (suffix == "source_range") return {"Source Range", group, {}, "%"};
                if (suffix == "target_range") return {"Target Range", group, {}, "%"};
                if (suffix == "mask_source") return {"Masking Source", group, "None|Smoke|Temperature|Fuel|Flames|Velocity|Vorticity|Height|Post Processed Smoke|Post Processed Temperature|Post Processed Fuel|Post Processed Flames|Pre Processed Smoke|Pre Processed Temperature|Pre Processed Fuel|Pre Processed Flames|Masking Shapes SDF|Noise", {}, 1, Widget::choice};
                int source = std::get<int>(parameter(item, "modulations." + std::to_string(slot) + ".source_combustion").value);
                int mask   = std::get<int>(parameter(item, "modulations." + std::to_string(slot) + ".mask_source").value);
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
        if (key == "target") return {"Target", "Camera"};
        if (key == "yaw") return {"Yaw", "Camera", {}, "deg", 57.29577951308232};
        if (key == "pitch") return {"Pitch", "Camera", {}, "deg", 57.29577951308232};
        if (key == "distance") return {"Distance", "Camera", {}, "m"};
        if (key == "auto_frame") return {"Auto frame", "Camera", {}, {}, 1, Widget::toggle};
        if (key == "lens") return {"Lens", "Camera"};
        if (key == "direction") return {"Direction", "Light"};
        if (key == "intensity") return {"Intensity", "Light"};
        if (key == "background") return {"Background", "Display", {}, {}, 1, Widget::color};
        if (key == "exposure") return {"Exposure", "Display"};
        if (key == "extinction") return {"Extinction", "Volume"};
        if (key == "flame_emission") return {"Flame emission", "Volume"};
        if (key == "top_fade") return {"Top fade", "Volume"};
        if (key == "scattering") return {"Scattering", "Volume"};
        if (key == "value") return {"Value", "Main"};
        if (key == "frequency") return {"Frequency", "Main", {}, "Hz"};
        if (key == "amplitude") return {"Amplitude", "Main"};
        if (key == "base") return {"Base", "Main"};
        if (key == "phase") return {"Phase", "Main"};
        if (key == "offset") return {"Offset", "Main", {}, "s"};
        if (key == "waveform") return {"Waveform", "Main", "Sine|Triangle|Sawtooth|Square", {}, 1, Widget::choice};
        if (key == "operation") return {"Operation", "Main", "Add|Subtract|Multiply|Divide|Minimum|Maximum|Mix", {}, 1, Widget::choice};
        if (key == "a") return {"A", "Main"};
        if (key == "b") return {"B", "Main"};
        if (key == "mix") return {"Mix", "Main"};
        return {};
    }
    void compile_primitive(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values) {
        auto read      = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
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
    void convert_shape_to_grid(pyro::DistanceOp& operation, std::array<float, 3> minimum, float voxel_size) {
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
    void compile_force(pyro::Force& force, const Node& item, std::span<const Value> values, double voxel_size) {
        auto read   = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
        auto number = [&](std::string_view key) { return std::get<double>(read(key)); };
        force       = {};
        force.type  = item.kind == Kind::force_point ? 0 : item.kind == Kind::force_line ? 1 : item.kind == Kind::force_noise ? 2 : item.kind == Kind::force_vector_field ? 3 : 4;
        force.rot   = make_float4(0, 0, 0, 1);
        if (item.kind != Kind::force_point) {
            auto angles = std::get<std::array<double, 3>>(read("rotation"));
            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            force.rot = rotation_quaternion(angles);
        }
        auto position = std::get<std::array<double, 3>>(read("pos"));
        force.pos     = make_float3(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2]));
        if (item.kind == Kind::force_noise || item.kind == Kind::force_vector_field) {
            force.scale = static_cast<float>(item.kind == Kind::force_noise ? number("scale") : number("scale") / voxel_size);
            auto bias   = std::get<std::array<double, 3>>(read("bias"));
            if (item.kind == Kind::force_noise) {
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
                force.params[0] = static_cast<float>(number("amplitude") * .01);
                for (int c = 0; c < 3; ++c) force.params[1 + c] = static_cast<float>(bias[c]);
            }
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
    void compile_noise_shape(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values) {
        auto number    = [&](std::string_view key) { return std::get<double>(values[&parameter(item, key) - item.parameters.data()]); };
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
    void compile_shape_operator(pyro::DistanceOp& operation, const Node& item, std::span<const Value> values) {
        auto read     = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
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
    void compile_output(pyro::OutputConfig& output, const Node& item, std::span<const Value> values, double voxel_size, bool colored_smoke) {
        auto read                  = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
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

}
