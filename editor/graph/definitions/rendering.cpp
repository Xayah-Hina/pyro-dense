/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph/graph.hpp"
#include "render/scene.hpp"

namespace node {
    // ============================================================================
    // Rendering Defaults
    // ============================================================================
    constexpr std::pair<std::string_view, Value> default_camera_parameters[]{
        {"target", render::default_camera_target},
        {"yaw", render::default_camera_yaw},
        {"pitch", render::default_camera_pitch},
        {"lens", render::default_camera_lens},
        {"distance", render::default_camera_distance},
        {"auto_frame", render::default_camera_auto_frame},
        {"orthographic", render::default_camera_orthographic},
        {"orthographic_width", render::default_camera_orthographic_width},
    };

    constexpr std::pair<std::string_view, Value> default_shading_parameters[]{
        {"element_smoke_level", true},
        {"smoke_density_scale", 100.0},
        {"smoke_density_min", 0.0},
        {"smoke_density_clamp", 100.0},
        {"element_flames_level", true},
        {"flames_density_scale", 100.0},
        {"flames_density_min", 0.0},
        {"element_fuel_level", false},
        {"fuel_density_scale", 100.0},
        {"fuel_density_min", 5.0},
    };

    constexpr std::pair<std::string_view, Value> default_light_parameters[]{
        {"active", true},
        {"light_azimuth", render::default_light_settings.azimuth},
        {"light_elevation", render::default_light_settings.elevation},
        {"light_intensity", render::default_light_settings.intensity},
        {"light_color", render::default_light_settings.color},
        {"light_inherit_sun", render::default_light_settings.inherit_sky},
        {"light_dir_definition", render::default_light_settings.direction_definition},
        {"light_source_position", render::default_light_settings.position},
        {"light_target_position", render::default_light_settings.target},
    };

    constexpr std::pair<std::string_view, Value> default_light_ambient_parameters[]{
        {"active", true},
        {"ambient_light_intensity", 2.2666666666666635},
        {"ambient_color", std::array<double, 3>{0.5, 0.5, 0.5}},
        {"ambient_occlusion_color", render::default_light_settings.occlusion_color},
        {"ambient_shadowing", render::default_light_settings.shadowing},
        {"ambient_inherit_sky", render::default_light_settings.inherit_sky},
    };

    constexpr std::pair<std::string_view, Value> default_light_point_parameters[]{
        {"active", true},
        {"light_position", std::array<double, 3>{0.0, 0.0, 100.0}},
        {"light_intensity", render::default_light_settings.intensity},
        {"light_color", render::default_light_settings.color},
        {"light_bulb_size", render::default_light_settings.bulb_size},
    };

    constexpr std::pair<std::string_view, Value> default_light_spot_parameters[]{
        {"active", true},
        {"light_position", std::array<double, 3>{0.0, 0.0, 100.0}},
        {"light_target_position", render::default_light_settings.target},
        {"light_dir_definition", render::default_light_settings.direction_definition},
        {"light_azimuth", 0.0},
        {"light_elevation", 45.0},
        {"light_intensity", render::default_light_settings.intensity},
        {"light_color", render::default_light_settings.color},
        {"light_bulb_size", render::default_light_settings.bulb_size},
        {"light_cone_angle", render::default_light_settings.opening_angle},
        {"light_penumbra_angle", render::default_light_settings.penumbra},
        {"light_penumbra_ramp", render::default_light_settings.cone_ramp},
    };
    constexpr std::pair<std::string_view, Value> default_render_node_parameters[]{
        {"show_shapes", render::default_render_show_shapes},
        {"half_resolution_lighting", render::default_render_half_resolution_lighting},
        {"checkerboard_rendering", render::default_render_checkerboard},
        {"enable_fxaa", render::default_render_fxaa},
        {"raymarch_step_len", render::default_render_step_length},
        {"raymarch_dithering", render::default_render_dithering},
        {"raymarch_dithering_intensity", render::default_render_dithering_intensity},
        {"raymarch_tricubic", render::default_render_tricubic},
        {"raymarch_HQgradients", render::default_render_hq_gradients},
    };

    constexpr OutputDefinition camera_outputs[]{
        {"Camera", Payload::camera},
    };
    constexpr ParameterSpec camera_fields[]{
        {"distance", ParameterRange{0.001, 100.0, 1, 0u}},
    };

    constexpr OutputDefinition light_outputs[]{
        {"Light", Payload::light},
    };

    constexpr OutputDefinition shading_outputs[]{
        {"Shading", Payload::shading},
    };
    constexpr PortDefinition shading_inputs[]{
        {Port::lights, "Lights", Payload::light, true},
        {Port::smoke_color, "Smoke Color", Payload::gradient},
        {Port::flames_color, "Flames Color", Payload::gradient},
    };
    constexpr ParameterSpec shading_fields[]{
        {"element_smoke_level", ParameterRange{0.0, 0.0, 1, 0u}},
        {"smoke_density_scale", ParameterRange{0.0, 300.0, 1, 0u}, {}, Change::volume},
        {"smoke_density_min", ParameterRange{0.0, 100.0, 1, 0u}, {}, Change::volume},
        {"smoke_density_clamp", ParameterRange{0.0, 1000.0, 1, 0u}, {}, Change::volume},
        {"element_flames_level", ParameterRange{0.0, 0.0, 1, 0u}},
        {"flames_density_scale", ParameterRange{0.0, 300.0, 1, 0u}, {}, Change::volume},
        {"flames_density_min", ParameterRange{0.0, 100.0, 1, 0u}, {}, Change::volume},
        {"element_fuel_level", ParameterRange{0.0, 0.0, 1, 0u}, {}, Change::volume},
        {"fuel_density_scale", ParameterRange{0.0, 300.0, 1, 0u}, {}, Change::volume},
        {"fuel_density_min", ParameterRange{0.0, 100.0, 1, 0u}, {}, Change::volume},
    };

    constexpr OutputDefinition scene_outputs[]{
        {"Scene", Payload::scene},
    };
    constexpr PortDefinition scene_inputs[]{
        {Port::shading, "Shading", Payload::shading},
        {Port::simulation, "Volume", Payload::simulation, false, true},
        {Port::skybox, "Skybox", Payload::skybox},
        {Port::ground, "Ground", Payload::ground},
        {Port::particles, "Particles", Payload::particles},
    };
    constexpr ParameterSpec scene_fields[]{
        {"exposure", ParameterRange{0.1, 5.0, 1, 0u}},
    };

    constexpr PortDefinition render_inputs[]{
        {Port::camera, "Camera", Payload::camera},
        {Port::scene, "Scene", Payload::scene, false, true},
    };

    constexpr OutputDefinition light_ambient_outputs[]{
        {"Light", Payload::light},
    };

    constexpr OutputDefinition light_point_outputs[]{
        {"Light", Payload::light},
    };

    constexpr OutputDefinition light_spot_outputs[]{
        {"Light", Payload::light},
    };

    constexpr OutputDefinition skybox_outputs[]{
        {"Skybox", Payload::skybox},
    };
    constexpr PortDefinition skybox_inputs[]{
        {Port::lights, "Sun", Payload::light},
    };

    constexpr OutputDefinition ground_outputs[]{
        {"Ground", Payload::ground},
    };

    struct RenderingNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, ParameterSet& set) {
            switch (kind) {
            case Kind::shading:
                set.append(default_shading_parameters);
                {
                    const auto& defaults = render::default_shading_settings;
                    set.defaults.push_back({"adv_parameters.shadowing_intensity", defaults.advanced_shadowing_intensity, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"adv_parameters.shapes_shadowing_intensity", defaults.advanced_shapes_shadowing_intensity, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"adv_parameters.shadowing_scattering", defaults.advanced_shadowing_scattering, {}, false, {0, 2.5}, 1});
                    set.defaults.push_back({"adv_parameters.max_shadow_density", defaults.advanced_max_shadow_density, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"adv_parameters.extinction_color", defaults.advanced_extinction_color, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"adv_parameters.mopf_attenuation", defaults.advanced_mopf_attenuation, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.mopf_contribution", defaults.advanced_mopf_contribution, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.mopf_phase_attenuation", defaults.advanced_mopf_phase_attenuation, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.mopf_octaves", defaults.advanced_mopf_octaves, {}, false, {1, 50}, 1});
                    set.defaults.push_back({"adv_parameters.mopf_phase_excentricity", defaults.advanced_mopf_phase_excentricity, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.scattering_intensity", defaults.advanced_scattering_intensity, {}, false, {0, 400}, 1});
                    set.defaults.push_back({"adv_parameters.scattering_intensity_shapes", defaults.advanced_scattering_intensity_shapes, {}, false, {0, 400}, 1});
                    set.defaults.push_back({"adv_parameters.scattering_intensity_ground", defaults.advanced_scattering_intensity_ground, {}, false, {0, 400}, 1});
                    set.defaults.push_back({"adv_parameters.scattering_attenuation", defaults.advanced_scattering_attenuation, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"adv_parameters.scattering_tinting", defaults.advanced_scattering_tinting, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"adv_parameters.powder_intensity", defaults.advanced_powder_intensity, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"adv_parameters.ao_active", defaults.advanced_ao_active, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"adv_parameters.ao_intensity", defaults.advanced_ao_intensity, {}, false, {0, 150}, 1});
                    set.defaults.push_back({"adv_parameters.ao_intensity_dl", defaults.advanced_ao_intensity_dl, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.ao_intensity_em", defaults.advanced_ao_intensity_em, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.ao_max_attenuation_em", defaults.advanced_ao_max_attenuation_em, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.ao_max_attenuation_dl", defaults.advanced_ao_max_attenuation_dl, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"adv_parameters.ao_radius", defaults.advanced_ao_radius, {}, false, {0.5, 3}, 1});
                    set.defaults.push_back({"adv_parameters.ao_extinction", defaults.advanced_ao_extinction, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"adv_mode", defaults.adv_mode, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"direct_scattering_contribution", defaults.direct_scattering_contribution, {}, false, {0, 200}, 1});
                    set.defaults.push_back({"flames_scattering_contribution_intensity", defaults.flames_scattering_contribution_intensity, {}, false, {0, 1000}, 1});
                    set.defaults.push_back({"scattering_radius", defaults.scattering_radius, {}, false, {1, 20}, 1});
                    set.defaults.push_back({"particles_scattering_contribution", defaults.particles_scattering_contribution, {}, false, {0, 1000}, 1});
                    set.defaults.push_back({"scattering_occlusion", defaults.scattering_occlusion, {}, false, {0, 10}, 1});
                    set.defaults.push_back({"master_extinction_color", defaults.master_extinction_color, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"master_shadowing_intensity", defaults.master_shadowing_intensity, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"master_shadowing_sharpness", defaults.master_shadowing_sharpness, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"master_smoke_thickness", defaults.master_smoke_thickness, {}, false, {0, 100}, 4});
                    set.defaults.push_back({"master_lighting_anisotropy", defaults.master_lighting_anisotropy, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"master_ao", defaults.master_ao, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"raymarch_sharpening", defaults.raymarch_sharpening, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"raymarch_sharpening_intensityS", defaults.raymarch_sharpening_intensity_s, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"raymarch_sharpening_intensityF", defaults.raymarch_sharpening_intensity_f, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"raymarch_sharpening_intensityT", defaults.raymarch_sharpening_intensity_t, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"masking_active", defaults.masking_active, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"masking_reference", defaults.masking_reference, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"masking_width", defaults.masking_width, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"masking_low_freq", defaults.masking_low_freq, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"masking_med_freq", defaults.masking_med_freq, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"masking_hi_freq", defaults.masking_hi_freq, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"masking_ramp", defaults.masking_ramp, {}, false, {0.01, 1}, 1});
                    set.defaults.push_back({"masking_intensity", defaults.masking_intensity, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"flames_coloring_source", defaults.flames_coloring_source, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"flames_remap_range", defaults.flames_remap_range, {}, false, {0, 10000}, 1});
                    set.defaults.push_back({"flames_remap_ramp", defaults.flames_remap_ramp, {}, false, {0.01, 15}, 1});
                    set.defaults.push_back({"flames_remap_clamp", defaults.flames_remap_clamp, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"flames_masking_by_flames", defaults.flames_masking_by_flames, {}, false, {0, 5000}, 1});
                    set.defaults.push_back({"flames_masking_by_density", defaults.flames_masking_by_density, {}, false, {0, 5000}, 1});
                    set.defaults.push_back({"flames_Ramp_color", defaults.flames_ramp_color, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"flames_R_ramp", defaults.flames_r_ramp, {}, false, {0.01, 15}, 4});
                    set.defaults.push_back({"flames_G_ramp", defaults.flames_g_ramp, {}, false, {0.01, 15}, 4});
                    set.defaults.push_back({"flames_B_ramp", defaults.flames_b_ramp, {}, false, {0.01, 15}, 4});
                    set.defaults.push_back({"flames_translucency_active", defaults.flames_translucency_active, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"flames_translucency_level", defaults.flames_translucency_level, {}, false, {0, 10000}, 1});
                    set.defaults.push_back({"flames_translucency_width", defaults.flames_translucency_width, {}, false, {0, 2000}, 1});
                    set.defaults.push_back({"blackbody_scale", defaults.blackbody_scale, {}, false, {20, 500}, 1});
                    set.defaults.push_back({"flames_scattering_contribution", defaults.flames_scattering_contribution, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"flames_alpha", defaults.flames_alpha, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"color_single_smoke", defaults.color_single_smoke, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"color_dense_smoke", defaults.color_dense_smoke, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"color_thin_smoke", defaults.color_thin_smoke, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"smoke_R_ramp", defaults.smoke_r_ramp, {}, false, {0.01, 15}, 4});
                    set.defaults.push_back({"smoke_G_ramp", defaults.smoke_g_ramp, {}, false, {0.01, 15}, 4});
                    set.defaults.push_back({"smoke_B_ramp", defaults.smoke_b_ramp, {}, false, {0.01, 15}, 4});
                    set.defaults.push_back({"smoke_coloring_source", defaults.smoke_coloring_source, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"smoke_remap_range", defaults.smoke_remap_range, {}, false, {0, 2}, 1});
                    set.defaults.push_back({"smoke_remap_range_temp", defaults.smoke_remap_range_temp, {}, false, {0, 10000}, 1});
                    set.defaults.push_back({"smoke_remap_ramp", defaults.smoke_remap_ramp, {}, false, {0.01, 15}, 1});
                    set.defaults.push_back({"smoke_remap_by_temp", defaults.smoke_remap_by_temp, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"color_fuel", defaults.color_fuel, {}, false, {0, 1}, 1});
                    break;
                }
            case Kind::skybox:
                {
                    const auto& defaults = render::default_skybox_node_settings;
                    set.defaults.push_back({"background_style", defaults.background_style, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"background_color", defaults.background_color, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"background_secondary_color", defaults.background_secondary_color, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"background_intensity", defaults.background_intensity, {}, false, {0, 500}, 1});
                    set.defaults.push_back({"background_atm_MIE", defaults.background_atm_mie, {}, false, {0.01, 100}, 1});
                    set.defaults.push_back({"background_atm_RAYLEIGH", defaults.background_atm_rayleigh, {}, false, {0.01, 100}, 1});
                    set.defaults.push_back({"background_atm_color", defaults.background_atm_color, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"background_shade_min", defaults.background_shade_min, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"background_shade_max", defaults.background_shade_max, {}, false, {0, 100}, 1});
                    break;
                }
            case Kind::ground:
                {
                    const auto& defaults = render::default_ground_node_settings;
                    set.defaults.push_back({"ground_style", defaults.ground_style, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"ground_distance", defaults.ground_distance, {}, false, {-50, 50}, 1});
                    set.defaults.push_back({"ground_lit_radius", defaults.ground_lit_radius, {}, false, {0, 50000}, 4});
                    set.defaults.push_back({"ground_shadow", defaults.ground_shadow, {}, false, {0, 250}, 1});
                    set.defaults.push_back({"ground_scale", defaults.ground_scale, {}, false, {0.05, 2}, 1});
                    set.defaults.push_back({"ground_primary", defaults.ground_primary, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"ground_secondary", defaults.ground_secondary, {}, false, {0, 1}, 1});
                    break;
                }
            case Kind::scene:
                {
                    const auto& defaults = render::default_scene_settings;
                    set.defaults.push_back({"real_gamma", defaults.real_gamma, {}, false, {0.5, 4}, 1});
                    set.defaults.push_back({"exposure", defaults.exposure, {}, false, {0.1, 5}, 1});
                    set.defaults.push_back({"color_vibrance", defaults.color_vibrance, {}, false, {-1, 1}, 1});
                    set.defaults.push_back({"hdr_tonemapping_mode", defaults.hdr_tonemapping_mode, {}, false, {0, 0}, 1});
                    set.defaults.push_back({"contrast", defaults.contrast, {}, false, {-1, 1}, 1});
                    set.defaults.push_back({"brightness", defaults.brightness, {}, false, {-1, 1}, 1});
                    set.defaults.push_back({"saturation", defaults.saturation, {}, false, {-1, 1}, 1});
                    set.defaults.push_back({"bloom_intensity", defaults.bloom_intensity, {}, false, {0, 5}, 1});
                    set.defaults.push_back({"bloom_radius", defaults.bloom_radius, {}, false, {0.01, 1}, 1});
                    set.defaults.push_back({"translucency_limit", defaults.translucency_limit, {}, false, {0, 1}, 1});
                    set.defaults.push_back({"translucency_sharpen", defaults.translucency_sharpen, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"vignette_width", defaults.vignette_width, {}, false, {1, 400}, 1});
                    set.defaults.push_back({"vignette_offset", defaults.vignette_offset, {}, false, {0, 1500}, 1});
                    set.defaults.push_back({"vignette_roundness", defaults.vignette_roundness, {}, false, {0, 100}, 1});
                    set.defaults.push_back({"vignette_intensity", defaults.vignette_intensity, {}, false, {0, 100}, 1});
                    break;
                }
            case Kind::light: set.append(default_light_parameters); break;
            case Kind::light_ambient: set.append(default_light_ambient_parameters); break;
            case Kind::light_point: set.append(default_light_point_parameters); break;
            case Kind::light_spot: set.append(default_light_spot_parameters); break;
            case Kind::render: set.append(default_render_node_parameters); break;
            case Kind::camera: set.append(default_camera_parameters); break;
            default: std::unreachable();
            }
            for (auto& value : set.defaults) {
                if (kind == Kind::shading && value.key == "flames_coloring_source") value.choices = 3;
                if (kind == Kind::shading && value.key == "smoke_coloring_source") value.choices = 3;
                if (kind == Kind::skybox && value.key == "background_style") value.choices = 4;
                if (kind == Kind::ground && value.key == "ground_style") value.choices = 5;
                if (kind == Kind::scene && value.key == "hdr_tonemapping_mode") value.choices = 10;
                if (kind == Kind::light && value.key == "light_dir_definition") value.choices = 2;
                if (kind == Kind::light_spot && value.key == "light_dir_definition") value.choices = 2;
            }
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (!declared.label.empty()) return declared;
            if (item.kind == Kind::shading && key == "flames_coloring_source") return {"Flames coloring", "Settings", "Blackbody|Color Ramp|Exposed Color Gradient", {}, 1, Widget::choice};
            if (item.kind == Kind::shading && key == "smoke_coloring_source") return {"Smoke coloring", "Settings", "Single Color|Color Ramp|Exposed Color Gradient", {}, 1, Widget::choice};
            if (item.kind == Kind::skybox && key == "background_style") return {"Sky", "Settings", "None|Uniform Color|Atmosphere|Shade", {}, 1, Widget::choice};
            if (item.kind == Kind::ground && key == "ground_style") return {"Ground material", "Settings", "None|Grid|Checkerboard|Noise|Uniform Color", {}, 1, Widget::choice};
            if (item.kind == Kind::scene && key == "hdr_tonemapping_mode") return {"HDR Tonemapping", "Settings", "Linear|ACES|Hable|Reinhard|Reinhard2|Reinhard Jodie|Hejl|Uchimura|Lottes|ACES fitted", {}, 1, Widget::choice};
            if (item.kind == Kind::light && key == "light_dir_definition") return {"Direction definition", "Settings", "Angles|Positions", {}, 1, Widget::choice};
            if (item.kind == Kind::light_spot && key == "light_dir_definition") return {"Direction definition", "Settings", "Angles|Positions", {}, 1, Widget::choice};
            if (item.kind == Kind::shading) {
                if (key == "adv_parameters.shadowing_intensity") return {"Volumetric shadow intensity", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.shapes_shadowing_intensity") return {"Shapes shadow intensity", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.shadowing_scattering") return {"Shadow scattering", "Multiple scattering", {}, "m", 1, Widget::number};
                if (key == "adv_parameters.max_shadow_density") return {"Shadow density clamping", "Multiple scattering", {}, "", 1, Widget::number};
                if (key == "adv_parameters.extinction_color") return {"Extinction color", "Multiple scattering", {}, "", 1, Widget::color};
                if (key == "adv_parameters.mopf_attenuation") return {"Light attenuation", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.mopf_contribution") return {"Light contribution", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.mopf_phase_attenuation") return {"Phase attenuation", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.mopf_octaves") return {"Octave count", "Multiple scattering", {}, "", 1, Widget::number};
                if (key == "adv_parameters.mopf_phase_excentricity") return {"Lighting anisotropy", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.scattering_intensity") return {"Smoke scattering intensity", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.scattering_intensity_shapes") return {"Shapes scattering intensity", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.scattering_intensity_ground") return {"Ground scattering intensity", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.scattering_attenuation") return {"Scattering occlusion attenuation", "Multiple scattering", {}, "", 1, Widget::number};
                if (key == "adv_parameters.scattering_tinting") return {"Scattering tinting", "Multiple scattering", {}, "", 1, Widget::color};
                if (key == "adv_parameters.powder_intensity") return {"Cloud powder effect", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.ao_active") return {"AO active", "Multiple scattering", {}, "", 1, Widget::toggle};
                if (key == "adv_parameters.ao_intensity") return {"AO overall intensity", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.ao_intensity_dl") return {"Direct light occlusion scale", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.ao_intensity_em") return {"Emissive occlusion scale", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.ao_max_attenuation_em") return {"Emissive max occlusion", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.ao_max_attenuation_dl") return {"Direct light max occlusion", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "adv_parameters.ao_radius") return {"AO radius", "Multiple scattering", {}, "", 1, Widget::number};
                if (key == "adv_parameters.ao_extinction") return {"AO extinction tinting", "Multiple scattering", {}, "", 1, Widget::color};
                if (key == "adv_mode") return {"Advanced parameters", "Lighting", {}, "", 1, Widget::toggle};
                if (key == "direct_scattering_contribution") return {"Direct light contribution", "Lighting", {}, "%", 1, Widget::number};
                if (key == "flames_scattering_contribution_intensity") return {"Flames contribution", "Flames", {}, "%", 1, Widget::number};
                if (key == "scattering_radius") return {"Scattering radius", "Lighting", {}, "m", 1, Widget::number};
                if (key == "particles_scattering_contribution") return {"Particles contribution", "Multiple scattering", {}, "%", 1, Widget::number};
                if (key == "scattering_occlusion") return {"Scattering occlusion", "Lighting", {}, "", 1, Widget::number};
                if (key == "master_extinction_color") return {"Extinction color", "Lighting", {}, "", 1, Widget::color};
                if (key == "master_shadowing_intensity") return {"Smoke shadow density", "Lighting", {}, "%", 1, Widget::number};
                if (key == "master_shadowing_sharpness") return {"Shadowing sharpness", "Lighting", {}, "%", 1, Widget::number};
                if (key == "master_smoke_thickness") return {"Smoke shadow intensity", "Smoke", {}, "%", 1, Widget::number};
                if (key == "master_lighting_anisotropy") return {"Lighting anisotropy", "Lighting", {}, "%", 1, Widget::number};
                if (key == "master_ao") return {"Ambient occlusion", "Lighting", {}, "%", 1, Widget::number};
                if (key == "raymarch_sharpening") return {"Raymarch sharpening", "Lighting", {}, "", 1, Widget::toggle};
                if (key == "raymarch_sharpening_intensityS") return {"Smoke sharpening", "Lighting", {}, "%", 1, Widget::number};
                if (key == "raymarch_sharpening_intensityF") return {"Flames sharpening", "Lighting", {}, "%", 1, Widget::number};
                if (key == "raymarch_sharpening_intensityT") return {"Temperature sharpening", "Lighting", {}, "%", 1, Widget::number};
                if (key == "masking_active") return {"Masking Active", "Lighting", {}, "", 1, Widget::toggle};
                if (key == "masking_reference") return {"Density reference", "Lighting", {}, "", 1, Widget::number};
                if (key == "masking_width") return {"Width", "Lighting", {}, "", 1, Widget::number};
                if (key == "masking_low_freq") return {"Low frequencies", "Lighting", {}, "%", 1, Widget::number};
                if (key == "masking_med_freq") return {"Medium frequencies", "Lighting", {}, "%", 1, Widget::number};
                if (key == "masking_hi_freq") return {"High frequencies", "Lighting", {}, "%", 1, Widget::number};
                if (key == "masking_ramp") return {"Masking ramp", "Lighting", {}, "", 1, Widget::number};
                if (key == "masking_intensity") return {"Masking intensity", "Lighting", {}, "%", 1, Widget::number};
                if (key == "flames_coloring_source") return {"Flames coloring", "Flames", {}, "", 1, Widget::number};
                if (key == "flames_remap_range") return {"Coloring remap range", "Flames", {}, "", 1, Widget::number};
                if (key == "flames_remap_ramp") return {"Coloring remap ramp", "Flames", {}, "", 1, Widget::number};
                if (key == "flames_remap_clamp") return {"Clamp the remapping", "Flames", {}, "", 1, Widget::toggle};
                if (key == "flames_masking_by_flames") return {"Shaping by flames", "Flames", {}, "%", 1, Widget::number};
                if (key == "flames_masking_by_density") return {"Shaping by density", "Flames", {}, "%", 1, Widget::number};
                if (key == "flames_Ramp_color") return {"Fire color", "Flames", {}, "", 1, Widget::color};
                if (key == "flames_R_ramp") return {"Red ramp", "Flames", {}, "", 1, Widget::number};
                if (key == "flames_G_ramp") return {"Green ramp", "Flames", {}, "", 1, Widget::number};
                if (key == "flames_B_ramp") return {"Blue ramp", "Flames", {}, "", 1, Widget::number};
                if (key == "flames_translucency_active") return {"Flames translucency", "Flames", {}, "", 1, Widget::toggle};
                if (key == "flames_translucency_level") return {"Translucency level", "Flames", {}, "%", 1, Widget::number};
                if (key == "flames_translucency_width") return {"Translucency width", "Flames", {}, "%", 1, Widget::number};
                if (key == "blackbody_scale") return {"Blackbody ramp scale", "Flames", {}, "%", 1, Widget::number};
                if (key == "flames_scattering_contribution") return {"Scattering contribution", "Flames", {}, "", 1, Widget::toggle};
                if (key == "flames_alpha") return {"Flames opacity", "Flames", {}, "%", 1, Widget::number};
                if (key == "color_single_smoke") return {"Smoke color", "Smoke", {}, "", 1, Widget::color};
                if (key == "color_dense_smoke") return {"Max color", "Smoke", {}, "", 1, Widget::color};
                if (key == "color_thin_smoke") return {"Min color", "Smoke", {}, "", 1, Widget::color};
                if (key == "smoke_R_ramp") return {"Red ramp", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_G_ramp") return {"Green ramp", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_B_ramp") return {"Blue ramp", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_coloring_source") return {"Smoke coloring", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_remap_range") return {"Coloring remap range", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_remap_range_temp") return {"Coloring remap range", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_remap_ramp") return {"Coloring remap ramp", "Smoke", {}, "", 1, Widget::number};
                if (key == "smoke_remap_by_temp") return {"Remap by temperature", "Smoke", {}, "", 1, Widget::toggle};
                if (key == "color_fuel") return {"Fuel color", "Lighting", {}, "%", 1, Widget::color};
            }
            if (item.kind == Kind::skybox) {
                if (key == "background_style") return {"Sky", "Sky", {}, "", 1, Widget::number};
                if (key == "background_color") return {"Background color", "Sky", {}, "", 1, Widget::color};
                if (key == "background_secondary_color") return {"Background secondary color", "Sky", {}, "", 1, Widget::color};
                if (key == "background_intensity") return {"Sky intensity", "Sky", {}, "", 1, Widget::number};
                if (key == "background_atm_MIE") return {"Atmosphere mie", "Sky", {}, "%", 1, Widget::number};
                if (key == "background_atm_RAYLEIGH") return {"Atmosphere rayleigh", "Sky", {}, "%", 1, Widget::number};
                if (key == "background_atm_color") return {"Atmosphere color", "Sky", {}, "", 1, Widget::color};
                if (key == "background_shade_min") return {"Shade start pos", "Sky", {}, "%", 1, Widget::number};
                if (key == "background_shade_max") return {"Shade end pos", "Sky", {}, "%", 1, Widget::number};
            }
            if (item.kind == Kind::ground) {
                if (key == "ground_style") return {"Ground material", "Ground", {}, "", 1, Widget::number};
                if (key == "ground_distance") return {"Ground distance", "Ground", {}, "m", 1, Widget::number};
                if (key == "ground_lit_radius") return {"Ground lit radius", "Ground", {}, "m", 1, Widget::number};
                if (key == "ground_shadow") return {"Ground shadow", "Ground", {}, "%", 1, Widget::number};
                if (key == "ground_scale") return {"Ground material scale", "Ground", {}, "tile/m", 1, Widget::number};
                if (key == "ground_primary") return {"Ground primary color", "Ground", {}, "", 1, Widget::color};
                if (key == "ground_secondary") return {"Ground secondary color", "Ground", {}, "", 1, Widget::color};
            }
            if (item.kind == Kind::scene) {
                if (key == "real_gamma") return {"Gamma", "Scene", {}, "", 1, Widget::number};
                if (key == "exposure") return {"Exposure", "Scene", {}, "", 1, Widget::number};
                if (key == "color_vibrance") return {"Color vibrance", "Scene", {}, "", 1, Widget::number};
                if (key == "hdr_tonemapping_mode") return {"HDR Tonemapping", "Scene", {}, "", 1, Widget::number};
                if (key == "contrast") return {"Contrast", "Scene", {}, "", 1, Widget::number};
                if (key == "brightness") return {"Brightness", "Scene", {}, "", 1, Widget::number};
                if (key == "saturation") return {"Saturation", "Scene", {}, "", 1, Widget::number};
                if (key == "bloom_intensity") return {"Bloom Intensity", "Scene", {}, "", 1, Widget::number};
                if (key == "bloom_radius") return {"Bloom Radius", "Scene", {}, "", 1, Widget::number};
                if (key == "translucency_limit") return {"Translucency limit", "Flames", {}, "", 1, Widget::number};
                if (key == "translucency_sharpen") return {"Translucency sharpening", "Flames", {}, "", 1, Widget::number};
                if (key == "vignette_width") return {"Width", "Scene", {}, "pixels", 1, Widget::number};
                if (key == "vignette_offset") return {"Offset", "Scene", {}, "pixels", 1, Widget::number};
                if (key == "vignette_roundness") return {"Roundness", "Scene", {}, "%", 1, Widget::number};
                if (key == "vignette_intensity") return {"Intensity", "Scene", {}, "%", 1, Widget::number};
            }
            if (item.kind == Kind::render && key == "half_resolution_lighting") return {"Half-resolution lighting", "Render", {}, {}, 1, Widget::toggle};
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
            return {};
        }

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::camera, "Camera", "Rendering", camera_outputs, {}, camera_fields, Change::rendering, populate, layout},
            {Kind::light, "Light: Directional", "Rendering", light_outputs, {}, {}, Change::rendering, populate, layout},
            {Kind::shading, "Shading", "Rendering", shading_outputs, shading_inputs, shading_fields, Change::rendering, populate, layout},
            {Kind::scene, "Scene", "Rendering", scene_outputs, scene_inputs, scene_fields, Change::rendering, populate, layout},
            {Kind::render, "Render", "Rendering", {}, render_inputs, {}, Change::rendering, populate, layout},
            {Kind::light_ambient, "Light: Ambient", "Rendering", light_ambient_outputs, {}, {}, Change::rendering, populate, layout},
            {Kind::light_point, "Light: Point", "Rendering", light_point_outputs, {}, {}, Change::rendering, populate, layout},
            {Kind::light_spot, "Light: Spot", "Rendering", light_spot_outputs, {}, {}, Change::rendering, populate, layout},
            {Kind::skybox, "Skybox", "Rendering", skybox_outputs, skybox_inputs, {}, Change::rendering, populate, layout},
            {Kind::ground, "Ground", "Rendering", ground_outputs, {}, {}, Change::rendering, populate, layout},
        };
    };
    constinit const std::span<const Definition> Definition::rendering{RenderingNodes::nodes};
}
