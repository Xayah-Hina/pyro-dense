/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-09
 */

#include "graph.cuh"
#include "rendering.cuh"
#include <algorithm>
namespace node {
    void Appearance::compile_surfaces(const Graph& graph, const Evaluation& values, std::span<const std::uint64_t> emitters, std::span<const std::uint64_t> colliders) {
        for (int group = 0; group < 2; ++group) {
            auto ids       = group == 0 ? emitters : colliders;
            auto& surfaces = group == 0 ? this->emitter_surfaces : this->collider_surfaces;
            for (std::size_t slot = 0; slot < ids.size(); ++slot) {
                auto index       = graph.node_index(ids[slot]);
                const auto& item = graph.nodes[index];
                auto read        = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
                auto albedo      = components(read(group == 0 ? "emitter_albedo" : "collider_albedo"));
                auto emissive    = components(read(group == 0 ? "emitter_emissive" : "collider_emissive"));
                bool enabled     = std::get<bool>(read(group == 0 ? "emitter_emit_light" : "collider_emit_light"));
                float intensity  = enabled ? static_cast<float>(std::get<double>(read(group == 0 ? "emitter_emissive_intensity" : "collider_emissive_intensity"))) : 0.f;
                for (int c = 0; c < 3; ++c) {
                    surfaces[slot].albedo[c]   = static_cast<float>(albedo[c]);
                    surfaces[slot].emissive[c] = static_cast<float>(emissive[c]) * intensity;
                }
                surfaces[slot].flags = group == 0 ? std::get<unsigned int>(read("flags")) : static_cast<unsigned int>(std::get<bool>(read("show_collider"))) | (static_cast<unsigned int>(std::get<bool>(read("shadow_caster"))) << 1) | (static_cast<unsigned int>(enabled) << 2);
            }
        }
    }
    Appearance Appearance::from_graph(const Graph& graph, const Plan& plan, const Evaluation& values) {
        Appearance result;
        const auto& simulation      = graph.nodes[plan.simulation];
        result.colored_smoke        = std::get<bool>(values.parameters[plan.simulation][&simulation.parameter("advection.colored_smoke_mode") - simulation.parameters.data()]);
        result.sky.background_style = 0;
        result.ground.ground_style  = 0;
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled) continue;
            auto read = [&](std::string_view key) -> const Value& { return values.parameters[index][&item.parameter(key) - item.parameters.data()]; };
            switch (item.kind) {
            case Kind::shading:
                result.has_shading                                      = true;
                result.shading.advanced_shadowing_intensity             = std::get<double>(read("adv_parameters.shadowing_intensity"));
                result.shading.advanced_shapes_shadowing_intensity      = std::get<double>(read("adv_parameters.shapes_shadowing_intensity"));
                result.shading.advanced_shadowing_scattering            = std::get<double>(read("adv_parameters.shadowing_scattering"));
                result.shading.advanced_max_shadow_density              = std::get<double>(read("adv_parameters.max_shadow_density"));
                result.shading.advanced_extinction_color                = std::get<std::array<double, 3>>(read("adv_parameters.extinction_color"));
                result.shading.advanced_mopf_attenuation                = std::get<double>(read("adv_parameters.mopf_attenuation"));
                result.shading.advanced_mopf_contribution               = std::get<double>(read("adv_parameters.mopf_contribution"));
                result.shading.advanced_mopf_phase_attenuation          = std::get<double>(read("adv_parameters.mopf_phase_attenuation"));
                result.shading.advanced_mopf_octaves                    = std::get<double>(read("adv_parameters.mopf_octaves"));
                result.shading.advanced_mopf_phase_excentricity         = std::get<double>(read("adv_parameters.mopf_phase_excentricity"));
                result.shading.advanced_scattering_intensity            = std::get<double>(read("adv_parameters.scattering_intensity"));
                result.shading.advanced_scattering_intensity_shapes     = std::get<double>(read("adv_parameters.scattering_intensity_shapes"));
                result.shading.advanced_scattering_intensity_ground     = std::get<double>(read("adv_parameters.scattering_intensity_ground"));
                result.shading.advanced_scattering_attenuation          = std::get<double>(read("adv_parameters.scattering_attenuation"));
                result.shading.advanced_scattering_tinting              = std::get<std::array<double, 3>>(read("adv_parameters.scattering_tinting"));
                result.shading.advanced_powder_intensity                = std::get<double>(read("adv_parameters.powder_intensity"));
                result.shading.advanced_ao_active                       = std::get<bool>(read("adv_parameters.ao_active"));
                result.shading.advanced_ao_intensity                    = std::get<double>(read("adv_parameters.ao_intensity"));
                result.shading.advanced_ao_intensity_dl                 = std::get<double>(read("adv_parameters.ao_intensity_dl"));
                result.shading.advanced_ao_intensity_em                 = std::get<double>(read("adv_parameters.ao_intensity_em"));
                result.shading.advanced_ao_max_attenuation_em           = std::get<double>(read("adv_parameters.ao_max_attenuation_em"));
                result.shading.advanced_ao_max_attenuation_dl           = std::get<double>(read("adv_parameters.ao_max_attenuation_dl"));
                result.shading.advanced_ao_radius                       = std::get<double>(read("adv_parameters.ao_radius"));
                result.shading.advanced_ao_extinction                   = std::get<std::array<double, 3>>(read("adv_parameters.ao_extinction"));
                result.shading.adv_mode                                 = std::get<bool>(read("adv_mode"));
                result.shading.direct_scattering_contribution           = std::get<double>(read("direct_scattering_contribution"));
                result.shading.flames_scattering_contribution_intensity = std::get<double>(read("flames_scattering_contribution_intensity"));
                result.shading.scattering_radius                        = std::get<double>(read("scattering_radius"));
                result.shading.particles_scattering_contribution        = std::get<double>(read("particles_scattering_contribution"));
                result.shading.scattering_occlusion                     = std::get<double>(read("scattering_occlusion"));
                result.shading.master_extinction_color                  = std::get<std::array<double, 3>>(read("master_extinction_color"));
                result.shading.master_shadowing_intensity               = std::get<double>(read("master_shadowing_intensity"));
                result.shading.master_shadowing_sharpness               = std::get<double>(read("master_shadowing_sharpness"));
                result.shading.master_smoke_thickness                   = std::get<double>(read("master_smoke_thickness"));
                result.shading.master_lighting_anisotropy               = std::get<double>(read("master_lighting_anisotropy"));
                result.shading.master_ao                                = std::get<double>(read("master_ao"));
                result.shading.raymarch_sharpening                      = std::get<bool>(read("raymarch_sharpening"));
                result.shading.raymarch_sharpening_intensity_s          = std::get<double>(read("raymarch_sharpening_intensityS"));
                result.shading.raymarch_sharpening_intensity_f          = std::get<double>(read("raymarch_sharpening_intensityF"));
                result.shading.raymarch_sharpening_intensity_t          = std::get<double>(read("raymarch_sharpening_intensityT"));
                result.shading.masking_active                           = std::get<bool>(read("masking_active"));
                result.shading.masking_reference                        = std::get<double>(read("masking_reference"));
                result.shading.masking_width                            = std::get<double>(read("masking_width"));
                result.shading.masking_low_freq                         = std::get<double>(read("masking_low_freq"));
                result.shading.masking_med_freq                         = std::get<double>(read("masking_med_freq"));
                result.shading.masking_hi_freq                          = std::get<double>(read("masking_hi_freq"));
                result.shading.masking_ramp                             = std::get<double>(read("masking_ramp"));
                result.shading.masking_intensity                        = std::get<double>(read("masking_intensity"));
                result.shading.element_flames_level                     = std::get<bool>(read("element_flames_level"));
                result.shading.flames_coloring_source                   = std::get<int>(read("flames_coloring_source"));
                result.shading.flames_remap_range                       = std::get<std::array<double, 2>>(read("flames_remap_range"));
                result.shading.flames_remap_ramp                        = std::get<double>(read("flames_remap_ramp"));
                result.shading.flames_remap_clamp                       = std::get<bool>(read("flames_remap_clamp"));
                result.shading.flames_masking_by_flames                 = std::get<double>(read("flames_masking_by_flames"));
                result.shading.flames_masking_by_density                = std::get<double>(read("flames_masking_by_density"));
                result.shading.flames_ramp_color                        = std::get<std::array<double, 4>>(read("flames_Ramp_color"));
                result.shading.flames_r_ramp                            = std::get<double>(read("flames_R_ramp"));
                result.shading.flames_g_ramp                            = std::get<double>(read("flames_G_ramp"));
                result.shading.flames_b_ramp                            = std::get<double>(read("flames_B_ramp"));
                result.shading.flames_translucency_active               = std::get<bool>(read("flames_translucency_active"));
                result.shading.flames_translucency_level                = std::get<double>(read("flames_translucency_level"));
                result.shading.flames_translucency_width                = std::get<double>(read("flames_translucency_width"));
                result.shading.blackbody_scale                          = std::get<double>(read("blackbody_scale"));
                result.shading.flames_scattering_contribution           = std::get<bool>(read("flames_scattering_contribution"));
                result.shading.flames_density_scale                     = std::get<double>(read("flames_density_scale"));
                result.shading.flames_density_min                       = std::get<double>(read("flames_density_min"));
                result.shading.flames_alpha                             = std::get<double>(read("flames_alpha"));
                result.shading.element_smoke_level                      = std::get<bool>(read("element_smoke_level"));
                result.shading.color_single_smoke                       = std::get<std::array<double, 4>>(read("color_single_smoke"));
                result.shading.color_dense_smoke                        = std::get<std::array<double, 4>>(read("color_dense_smoke"));
                result.shading.color_thin_smoke                         = std::get<std::array<double, 4>>(read("color_thin_smoke"));
                result.shading.smoke_r_ramp                             = std::get<double>(read("smoke_R_ramp"));
                result.shading.smoke_g_ramp                             = std::get<double>(read("smoke_G_ramp"));
                result.shading.smoke_b_ramp                             = std::get<double>(read("smoke_B_ramp"));
                result.shading.smoke_density_scale                      = std::get<double>(read("smoke_density_scale"));
                result.shading.smoke_density_min                        = std::get<double>(read("smoke_density_min"));
                result.shading.smoke_density_clamp                      = std::get<double>(read("smoke_density_clamp"));
                result.shading.smoke_coloring_source                    = std::get<int>(read("smoke_coloring_source"));
                result.shading.smoke_remap_range                        = std::get<std::array<double, 2>>(read("smoke_remap_range"));
                result.shading.smoke_remap_range_temp                   = std::get<std::array<double, 2>>(read("smoke_remap_range_temp"));
                result.shading.smoke_remap_ramp                         = std::get<double>(read("smoke_remap_ramp"));
                result.shading.smoke_remap_by_temp                      = std::get<bool>(read("smoke_remap_by_temp"));
                result.shading.element_fuel_level                       = std::get<bool>(read("element_fuel_level"));
                result.shading.color_fuel                               = std::get<std::array<double, 3>>(read("color_fuel"));
                result.shading.fuel_density_scale                       = std::get<double>(read("fuel_density_scale"));
                result.shading.fuel_density_min                         = std::get<double>(read("fuel_density_min"));
                break;
            case Kind::skybox:
                result.has_skybox                     = true;
                result.sky.background_style           = std::get<int>(read("background_style"));
                result.sky.background_color           = std::get<std::array<double, 3>>(read("background_color"));
                result.sky.background_secondary_color = std::get<std::array<double, 3>>(read("background_secondary_color"));
                result.sky.background_intensity       = std::get<double>(read("background_intensity"));
                result.sky.background_atm_mie         = std::get<double>(read("background_atm_MIE"));
                result.sky.background_atm_rayleigh    = std::get<double>(read("background_atm_RAYLEIGH"));
                result.sky.background_atm_color       = std::get<std::array<double, 3>>(read("background_atm_color"));
                result.sky.background_shade_min       = std::get<double>(read("background_shade_min"));
                result.sky.background_shade_max       = std::get<double>(read("background_shade_max"));
                break;
            case Kind::ground:
                result.ground.ground_style      = std::get<int>(read("ground_style"));
                result.ground.ground_distance   = std::get<double>(read("ground_distance"));
                result.ground.ground_lit_radius = std::get<double>(read("ground_lit_radius"));
                result.ground.ground_shadow     = std::get<double>(read("ground_shadow"));
                result.ground.ground_scale      = std::get<double>(read("ground_scale"));
                result.ground.ground_primary    = std::get<std::array<double, 3>>(read("ground_primary"));
                result.ground.ground_secondary  = std::get<std::array<double, 3>>(read("ground_secondary"));
                break;
            case Kind::scene:
                result.scene.real_gamma           = std::get<double>(read("real_gamma"));
                result.scene.exposure             = std::get<double>(read("exposure"));
                result.scene.color_vibrance       = std::get<double>(read("color_vibrance"));
                result.scene.hdr_tonemapping_mode = std::get<int>(read("hdr_tonemapping_mode"));
                result.scene.contrast             = std::get<double>(read("contrast"));
                result.scene.brightness           = std::get<double>(read("brightness"));
                result.scene.saturation           = std::get<double>(read("saturation"));
                result.scene.bloom_intensity      = std::get<double>(read("bloom_intensity"));
                result.scene.bloom_radius         = std::get<double>(read("bloom_radius"));
                result.scene.translucency_limit   = std::get<double>(read("translucency_limit"));
                result.scene.translucency_sharpen = std::get<double>(read("translucency_sharpen"));
                result.scene.vignette_width       = std::get<double>(read("vignette_width"));
                result.scene.vignette_offset      = std::get<double>(read("vignette_offset"));
                result.scene.vignette_roundness   = std::get<double>(read("vignette_roundness"));
                result.scene.vignette_intensity   = std::get<double>(read("vignette_intensity"));
                break;
            case Kind::camera:
                result.target             = std::get<std::array<float, 3>>(read("target"));
                result.yaw                = std::get<float>(read("yaw"));
                result.pitch              = std::get<float>(read("pitch"));
                result.lens               = std::get<float>(read("lens"));
                result.distance           = std::get<float>(read("distance"));
                result.auto_frame         = std::get<bool>(read("auto_frame"));
                result.orthographic       = std::get<bool>(read("orthographic"));
                result.orthographic_width = static_cast<float>(std::get<double>(read("orthographic_width")));
                break;
            case Kind::light:
                {
                    if (!std::get<bool>(read("active"))) break;
                    LightSettings light;
                    light.mode                 = 0;
                    light.azimuth              = std::get<double>(read("light_azimuth"));
                    light.elevation            = std::get<double>(read("light_elevation"));
                    light.intensity            = std::get<double>(read("light_intensity"));
                    light.color                = std::get<std::array<double, 3>>(read("light_color"));
                    light.inherit_sky          = std::get<double>(read("light_inherit_sun"));
                    light.direction_definition = std::get<int>(read("light_dir_definition"));
                    light.position             = std::get<std::array<double, 3>>(read("light_source_position"));
                    light.target               = std::get<std::array<double, 3>>(read("light_target_position"));
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == Port::lights && graph.nodes[edge.target].kind == Kind::skybox; })) result.sun = light;
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == Port::lights && graph.nodes[edge.target].kind == Kind::shading; })) result.lights.push_back(light);
                    break;
                }
            case Kind::light_ambient:
                {
                    if (!std::get<bool>(read("active"))) break;
                    LightSettings light;
                    light.mode            = 3;
                    light.intensity       = std::get<double>(read("ambient_light_intensity"));
                    light.color           = std::get<std::array<double, 3>>(read("ambient_color"));
                    light.occlusion_color = std::get<std::array<double, 3>>(read("ambient_occlusion_color"));
                    light.shadowing       = std::get<double>(read("ambient_shadowing"));
                    light.inherit_sky     = std::get<double>(read("ambient_inherit_sky"));
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == Port::lights && graph.nodes[edge.target].kind == Kind::shading; })) result.lights.push_back(light);
                    break;
                }
            case Kind::light_point:
                {
                    if (!std::get<bool>(read("active"))) break;
                    LightSettings light;
                    light.mode      = 1;
                    light.position  = std::get<std::array<double, 3>>(read("light_position"));
                    light.intensity = std::get<double>(read("light_intensity"));
                    light.color     = std::get<std::array<double, 3>>(read("light_color"));
                    light.bulb_size = std::get<double>(read("light_bulb_size"));
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == Port::lights && graph.nodes[edge.target].kind == Kind::shading; })) result.lights.push_back(light);
                    break;
                }
            case Kind::light_spot:
                {
                    if (!std::get<bool>(read("active"))) break;
                    LightSettings light;
                    light.mode                 = 2;
                    light.position             = std::get<std::array<double, 3>>(read("light_position"));
                    light.target               = std::get<std::array<double, 3>>(read("light_target_position"));
                    light.direction_definition = std::get<int>(read("light_dir_definition"));
                    light.azimuth              = std::get<double>(read("light_azimuth"));
                    light.elevation            = std::get<double>(read("light_elevation"));
                    light.intensity            = std::get<double>(read("light_intensity"));
                    light.color                = std::get<std::array<double, 3>>(read("light_color"));
                    light.bulb_size            = std::get<double>(read("light_bulb_size"));
                    light.opening_angle        = std::get<double>(read("light_cone_angle"));
                    light.penumbra             = std::get<double>(read("light_penumbra_angle"));
                    light.cone_ramp            = std::get<double>(read("light_penumbra_ramp"));
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == Port::lights && graph.nodes[edge.target].kind == Kind::shading; })) result.lights.push_back(light);
                    break;
                }
            case Kind::render:
                result.show_shapes              = std::get<bool>(read("show_shapes"));
                result.half_resolution_lighting = std::get<bool>(read("half_resolution_lighting"));
                result.checkerboard             = std::get<bool>(read("checkerboard_rendering"));
                result.fxaa                     = std::get<bool>(read("enable_fxaa"));
                result.step_length              = static_cast<float>(std::get<double>(read("raymarch_step_len")));
                result.dithering           = std::get<bool>(read("raymarch_dithering"));
                result.dithering_intensity = static_cast<float>(std::get<double>(read("raymarch_dithering_intensity")));
                result.tricubic            = std::get<bool>(read("raymarch_tricubic"));
                result.hq_gradients        = std::get<bool>(read("raymarch_HQgradients"));
                break;
            default: break;
            }
        }
        for (const auto& edge : plan.connections) {
            if (!edge.is_parameter && edge.port == Port::particles && edge.source == plan.simulation && graph.nodes[edge.target].kind == Kind::scene && graph.nodes[edge.target].enabled) result.has_particle_input = true;
            if (edge.is_parameter || graph.nodes[edge.target].kind != Kind::shading || graph.nodes[edge.source].kind != Kind::color_gradient || !graph.nodes[edge.source].enabled) continue;
            int row = edge.port == Port::smoke_color ? 0 : edge.port == Port::flames_color ? 1 : -1;
            if (row < 0) continue;
            const auto& gradient = graph.nodes[edge.source];
            int mode             = std::get<int>(values.parameters[edge.source][&gradient.parameter("color_gradient.color_space") - gradient.parameters.data()]);
            auto data            = bake_gradient(gradient.gradient, mode);
            std::copy(data.begin(), data.end(), result.gradients.begin() + row * 256);
            result.gradient_flags |= 1u << row;
        }
        return result;
    }
}
