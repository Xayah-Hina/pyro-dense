/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_EDITOR_RENDER_SCENE_HPP
#define PYRO_EDITOR_RENDER_SCENE_HPP
#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string_view>
#include <vector>
namespace render {
    // ============================================================================
    // Rendering Defaults
    // ============================================================================
    namespace shading_defaults {
        inline constexpr double advanced_shadowing_intensity               = 100.0;
        inline constexpr double advanced_shapes_shadowing_intensity        = 100.0;
        inline constexpr double advanced_shadowing_scattering              = 0.0;
        inline constexpr double advanced_max_shadow_density                = 1.0;
        inline constexpr std::array<double, 3> advanced_extinction_color   = {0.38959237618139514, 0.2097805102545651, 0.0};
        inline constexpr double advanced_mopf_attenuation                  = 95.0;
        inline constexpr double advanced_mopf_contribution                 = 85.0;
        inline constexpr double advanced_mopf_phase_attenuation            = 10.0;
        inline constexpr double advanced_mopf_octaves                      = 50.0;
        inline constexpr double advanced_mopf_phase_excentricity           = 50.0;
        inline constexpr double advanced_scattering_intensity              = 294.6666666666668;
        inline constexpr double advanced_scattering_intensity_shapes       = 100.0;
        inline constexpr double advanced_scattering_intensity_ground       = 100.0;
        inline constexpr double advanced_scattering_attenuation            = 0.0;
        inline constexpr std::array<double, 3> advanced_scattering_tinting = {0.5354760502169074, 0.535451335937667, 0.5354225026118857};
        inline constexpr double advanced_powder_intensity                  = 0.0;
        inline constexpr bool advanced_ao_active                           = false;
        inline constexpr double advanced_ao_intensity                      = 0.0;
        inline constexpr double advanced_ao_intensity_dl                   = 100.0;
        inline constexpr double advanced_ao_intensity_em                   = 100.0;
        inline constexpr double advanced_ao_max_attenuation_em             = 35.0;
        inline constexpr double advanced_ao_max_attenuation_dl             = 35.0;
        inline constexpr double advanced_ao_radius                         = 1.0;
        inline constexpr std::array<double, 3> advanced_ao_extinction      = {0.5354760502169074, 0.535451335937667, 0.5354225026118857};
        inline constexpr bool adv_mode                                     = true;
        inline constexpr double direct_scattering_contribution             = 5.0;
        inline constexpr double flames_scattering_contribution_intensity   = 46.6666666666667;
        inline constexpr double scattering_radius                          = 20.0;
        inline constexpr double particles_scattering_contribution          = 100.0;
        inline constexpr double scattering_occlusion                       = 5.633333333333331;
        inline constexpr std::array<double, 3> master_extinction_color     = {0.5354760502169074, 0.535451335937667, 0.5354225026118857};
        inline constexpr double master_shadowing_intensity                 = 81.66666666666684;
        inline constexpr double master_shadowing_sharpness                 = 100.0;
        inline constexpr double master_smoke_thickness                     = 100.0;
        inline constexpr double master_lighting_anisotropy                 = 50.0;
        inline constexpr double master_ao                                  = 0.0;
        inline constexpr bool raymarch_sharpening                          = true;
        inline constexpr double raymarch_sharpening_intensity_s            = 250.0;
        inline constexpr double raymarch_sharpening_intensity_f            = 100.0;
        inline constexpr double raymarch_sharpening_intensity_t            = 100.0;
        inline constexpr bool masking_active                               = false;
        inline constexpr double masking_reference                          = 0.3;
        inline constexpr double masking_width                              = 0.3;
        inline constexpr double masking_low_freq                           = 50.0;
        inline constexpr double masking_med_freq                           = 50.0;
        inline constexpr double masking_hi_freq                            = 50.0;
        inline constexpr double masking_ramp                               = 0.4;
        inline constexpr double masking_intensity                          = 100.0;
        inline constexpr bool element_flames_level                         = true;
        inline constexpr int flames_coloring_source                        = 1;
        inline constexpr std::array<double, 2> flames_remap_range          = {1200.0, 4300.0};
        inline constexpr double flames_remap_ramp                          = 1.0;
        inline constexpr bool flames_remap_clamp                           = true;
        inline constexpr double flames_masking_by_flames                   = 1000.0;
        inline constexpr double flames_masking_by_density                  = 0.0;
        inline constexpr std::array<double, 4> flames_ramp_color           = {0.92, 0.5, 0.2, 1.0};
        inline constexpr double flames_r_ramp                              = 0.5;
        inline constexpr double flames_g_ramp                              = 2.0;
        inline constexpr double flames_b_ramp                              = 4.0;
        inline constexpr bool flames_translucency_active                   = false;
        inline constexpr double flames_translucency_level                  = 3500.0;
        inline constexpr double flames_translucency_width                  = 400.0;
        inline constexpr double blackbody_scale                            = 100.0;
        inline constexpr bool flames_scattering_contribution               = true;
        inline constexpr double flames_density_scale                       = 100.0;
        inline constexpr double flames_density_min                         = 0.0;
        inline constexpr double flames_alpha                               = 0.0;
        inline constexpr bool element_smoke_level                          = true;
        inline constexpr std::array<double, 4> color_single_smoke          = {0.23703424180886062, 0.23701053838467975, 0.23701053838467975, 1.0};
        inline constexpr std::array<double, 4> color_dense_smoke           = {0.2, 0.2, 0.2, 1.0};
        inline constexpr std::array<double, 4> color_thin_smoke            = {0.2, 0.2, 0.2, 1.0};
        inline constexpr double smoke_r_ramp                               = 1.0;
        inline constexpr double smoke_g_ramp                               = 1.0;
        inline constexpr double smoke_b_ramp                               = 1.0;
        inline constexpr double smoke_density_scale                        = 100.0;
        inline constexpr double smoke_density_min                          = 0.0;
        inline constexpr double smoke_density_clamp                        = 100.0;
        inline constexpr int smoke_coloring_source                         = 0;
        inline constexpr std::array<double, 2> smoke_remap_range           = {0.0, 1.0};
        inline constexpr std::array<double, 2> smoke_remap_range_temp      = {0.0, 4500.0};
        inline constexpr double smoke_remap_ramp                           = 1.0;
        inline constexpr bool smoke_remap_by_temp                          = false;
        inline constexpr bool element_fuel_level                           = false;
        inline constexpr std::array<double, 3> color_fuel                  = {0.12000000000000001, 0.12000000000000001, 1.0};
        inline constexpr double fuel_density_scale                         = 100.0;
        inline constexpr double fuel_density_min                           = 5.0;
    }

    namespace skybox_defaults {
        inline constexpr int background_style                             = 2;
        inline constexpr std::array<double, 3> background_color           = {0.19, 0.39, 1.0};
        inline constexpr std::array<double, 3> background_secondary_color = {0.2, 0.1, 0.8};
        inline constexpr double background_intensity                      = 75.0;
        inline constexpr double background_atm_mie                        = 2.5;
        inline constexpr double background_atm_rayleigh                   = 10.0;
        inline constexpr std::array<double, 3> background_atm_color       = {0.19, 0.39, 1.0};
        inline constexpr double background_shade_min                      = 50.0;
        inline constexpr double background_shade_max                      = 100.0;
    }

    namespace ground_defaults {
        inline constexpr int ground_style                       = 1;
        inline constexpr double ground_distance                 = 0.0;
        inline constexpr double ground_lit_radius               = 50000.0;
        inline constexpr double ground_shadow                   = 100.0;
        inline constexpr double ground_scale                    = 0.5;
        inline constexpr std::array<double, 3> ground_primary   = {0.2, 0.2, 0.2};
        inline constexpr std::array<double, 3> ground_secondary = {0.4, 0.4, 0.4};
    }

    namespace scene_defaults {
        inline constexpr double real_gamma           = 2.2;
        inline constexpr double exposure             = 1.0;
        inline constexpr double color_vibrance       = 0.0;
        inline constexpr int hdr_tonemapping_mode    = 7;
        inline constexpr double contrast             = 0.0;
        inline constexpr double brightness           = 0.0;
        inline constexpr double saturation           = 0.0;
        inline constexpr double bloom_intensity      = 1.5;
        inline constexpr double bloom_radius         = 0.2;
        inline constexpr double translucency_limit   = 0.5;
        inline constexpr double translucency_sharpen = 0.0;
        inline constexpr double vignette_width       = 300.0;
        inline constexpr double vignette_offset      = 100.0;
        inline constexpr double vignette_roundness   = 50.0;
        inline constexpr double vignette_intensity   = 0.0;
    }

    namespace light_defaults {
        inline constexpr int mode                              = 0;
        inline constexpr std::array<double, 3> position        = {};
        inline constexpr std::array<double, 3> target          = {};
        inline constexpr std::array<double, 3> color           = {1, 1, 1};
        inline constexpr std::array<double, 3> occlusion_color = {.2, .2, .2};
        inline constexpr double intensity                      = 5;
        inline constexpr double azimuth                        = -145.3432635144475;
        inline constexpr double elevation                      = 57.3;
        inline constexpr double bulb_size                      = 1;
        inline constexpr double opening_angle                  = 45;
        inline constexpr double penumbra                       = 20;
        inline constexpr double cone_ramp                      = 1;
        inline constexpr double shadowing                      = 200;
        inline constexpr double inherit_sky                    = 0.0;
        inline constexpr int direction_definition              = 0;
    }

    inline constexpr std::array<float, 3> default_camera_target = {0, 0, 1};
    inline constexpr float default_camera_yaw                   = .22f;
    inline constexpr float default_camera_pitch                 = .13f;
    inline constexpr float default_camera_lens                  = .325f;
    inline constexpr float default_camera_distance              = 3.6f;
    inline constexpr bool default_camera_auto_frame             = true;
    inline constexpr bool default_camera_orthographic           = false;
    inline constexpr double default_camera_orthographic_width   = 100.0;

    inline constexpr bool default_render_show_shapes              = false;
    inline constexpr bool default_render_half_resolution_lighting = false;
    inline constexpr bool default_render_checkerboard             = true;
    inline constexpr bool default_render_fxaa                     = true;
    inline constexpr double default_render_step_length            = .5;
    inline constexpr bool default_render_dithering                = true;
    inline constexpr double default_render_dithering_intensity    = .5;
    inline constexpr bool default_render_tricubic                 = true;
    inline constexpr bool default_render_hq_gradients             = true;

    struct ShadingSettings {
        double advanced_shadowing_intensity{shading_defaults::advanced_shadowing_intensity};
        double advanced_shapes_shadowing_intensity{shading_defaults::advanced_shapes_shadowing_intensity};
        double advanced_shadowing_scattering{shading_defaults::advanced_shadowing_scattering};
        double advanced_max_shadow_density{shading_defaults::advanced_max_shadow_density};
        std::array<double, 3> advanced_extinction_color{shading_defaults::advanced_extinction_color};
        double advanced_mopf_attenuation{shading_defaults::advanced_mopf_attenuation};
        double advanced_mopf_contribution{shading_defaults::advanced_mopf_contribution};
        double advanced_mopf_phase_attenuation{shading_defaults::advanced_mopf_phase_attenuation};
        double advanced_mopf_octaves{shading_defaults::advanced_mopf_octaves};
        double advanced_mopf_phase_excentricity{shading_defaults::advanced_mopf_phase_excentricity};
        double advanced_scattering_intensity{shading_defaults::advanced_scattering_intensity};
        double advanced_scattering_intensity_shapes{shading_defaults::advanced_scattering_intensity_shapes};
        double advanced_scattering_intensity_ground{shading_defaults::advanced_scattering_intensity_ground};
        double advanced_scattering_attenuation{shading_defaults::advanced_scattering_attenuation};
        std::array<double, 3> advanced_scattering_tinting{shading_defaults::advanced_scattering_tinting};
        double advanced_powder_intensity{shading_defaults::advanced_powder_intensity};
        bool advanced_ao_active{shading_defaults::advanced_ao_active};
        double advanced_ao_intensity{shading_defaults::advanced_ao_intensity};
        double advanced_ao_intensity_dl{shading_defaults::advanced_ao_intensity_dl};
        double advanced_ao_intensity_em{shading_defaults::advanced_ao_intensity_em};
        double advanced_ao_max_attenuation_em{shading_defaults::advanced_ao_max_attenuation_em};
        double advanced_ao_max_attenuation_dl{shading_defaults::advanced_ao_max_attenuation_dl};
        double advanced_ao_radius{shading_defaults::advanced_ao_radius};
        std::array<double, 3> advanced_ao_extinction{shading_defaults::advanced_ao_extinction};
        bool adv_mode{shading_defaults::adv_mode};
        double direct_scattering_contribution{shading_defaults::direct_scattering_contribution};
        double flames_scattering_contribution_intensity{shading_defaults::flames_scattering_contribution_intensity};
        double scattering_radius{shading_defaults::scattering_radius};
        double particles_scattering_contribution{shading_defaults::particles_scattering_contribution};
        double scattering_occlusion{shading_defaults::scattering_occlusion};
        std::array<double, 3> master_extinction_color{shading_defaults::master_extinction_color};
        double master_shadowing_intensity{shading_defaults::master_shadowing_intensity};
        double master_shadowing_sharpness{shading_defaults::master_shadowing_sharpness};
        double master_smoke_thickness{shading_defaults::master_smoke_thickness};
        double master_lighting_anisotropy{shading_defaults::master_lighting_anisotropy};
        double master_ao{shading_defaults::master_ao};
        bool raymarch_sharpening{shading_defaults::raymarch_sharpening};
        double raymarch_sharpening_intensity_s{shading_defaults::raymarch_sharpening_intensity_s};
        double raymarch_sharpening_intensity_f{shading_defaults::raymarch_sharpening_intensity_f};
        double raymarch_sharpening_intensity_t{shading_defaults::raymarch_sharpening_intensity_t};
        bool masking_active{shading_defaults::masking_active};
        double masking_reference{shading_defaults::masking_reference};
        double masking_width{shading_defaults::masking_width};
        double masking_low_freq{shading_defaults::masking_low_freq};
        double masking_med_freq{shading_defaults::masking_med_freq};
        double masking_hi_freq{shading_defaults::masking_hi_freq};
        double masking_ramp{shading_defaults::masking_ramp};
        double masking_intensity{shading_defaults::masking_intensity};
        bool element_flames_level{shading_defaults::element_flames_level};
        int flames_coloring_source{shading_defaults::flames_coloring_source};
        std::array<double, 2> flames_remap_range{shading_defaults::flames_remap_range};
        double flames_remap_ramp{shading_defaults::flames_remap_ramp};
        bool flames_remap_clamp{shading_defaults::flames_remap_clamp};
        double flames_masking_by_flames{shading_defaults::flames_masking_by_flames};
        double flames_masking_by_density{shading_defaults::flames_masking_by_density};
        std::array<double, 4> flames_ramp_color{shading_defaults::flames_ramp_color};
        double flames_r_ramp{shading_defaults::flames_r_ramp};
        double flames_g_ramp{shading_defaults::flames_g_ramp};
        double flames_b_ramp{shading_defaults::flames_b_ramp};
        bool flames_translucency_active{shading_defaults::flames_translucency_active};
        double flames_translucency_level{shading_defaults::flames_translucency_level};
        double flames_translucency_width{shading_defaults::flames_translucency_width};
        double blackbody_scale{shading_defaults::blackbody_scale};
        bool flames_scattering_contribution{shading_defaults::flames_scattering_contribution};
        double flames_density_scale{shading_defaults::flames_density_scale};
        double flames_density_min{shading_defaults::flames_density_min};
        double flames_alpha{shading_defaults::flames_alpha};
        bool element_smoke_level{shading_defaults::element_smoke_level};
        std::array<double, 4> color_single_smoke{shading_defaults::color_single_smoke};
        std::array<double, 4> color_dense_smoke{shading_defaults::color_dense_smoke};
        std::array<double, 4> color_thin_smoke{shading_defaults::color_thin_smoke};
        double smoke_r_ramp{shading_defaults::smoke_r_ramp};
        double smoke_g_ramp{shading_defaults::smoke_g_ramp};
        double smoke_b_ramp{shading_defaults::smoke_b_ramp};
        double smoke_density_scale{shading_defaults::smoke_density_scale};
        double smoke_density_min{shading_defaults::smoke_density_min};
        double smoke_density_clamp{shading_defaults::smoke_density_clamp};
        int smoke_coloring_source{shading_defaults::smoke_coloring_source};
        std::array<double, 2> smoke_remap_range{shading_defaults::smoke_remap_range};
        std::array<double, 2> smoke_remap_range_temp{shading_defaults::smoke_remap_range_temp};
        double smoke_remap_ramp{shading_defaults::smoke_remap_ramp};
        bool smoke_remap_by_temp{shading_defaults::smoke_remap_by_temp};
        bool element_fuel_level{shading_defaults::element_fuel_level};
        std::array<double, 3> color_fuel{shading_defaults::color_fuel};
        double fuel_density_scale{shading_defaults::fuel_density_scale};
        double fuel_density_min{shading_defaults::fuel_density_min};
    };
    struct SkySettings {
        int background_style{skybox_defaults::background_style};
        std::array<double, 3> background_color{skybox_defaults::background_color};
        std::array<double, 3> background_secondary_color{skybox_defaults::background_secondary_color};
        double background_intensity{skybox_defaults::background_intensity};
        double background_atm_mie{skybox_defaults::background_atm_mie};
        double background_atm_rayleigh{skybox_defaults::background_atm_rayleigh};
        std::array<double, 3> background_atm_color{skybox_defaults::background_atm_color};
        double background_shade_min{skybox_defaults::background_shade_min};
        double background_shade_max{skybox_defaults::background_shade_max};
    };
    struct GroundSettings {
        int ground_style{ground_defaults::ground_style};
        double ground_distance{ground_defaults::ground_distance};
        double ground_lit_radius{ground_defaults::ground_lit_radius};
        double ground_shadow{ground_defaults::ground_shadow};
        double ground_scale{ground_defaults::ground_scale};
        std::array<double, 3> ground_primary{ground_defaults::ground_primary};
        std::array<double, 3> ground_secondary{ground_defaults::ground_secondary};
    };
    struct SceneSettings {
        double real_gamma{scene_defaults::real_gamma};
        double exposure{scene_defaults::exposure};
        double color_vibrance{scene_defaults::color_vibrance};
        int hdr_tonemapping_mode{scene_defaults::hdr_tonemapping_mode};
        double contrast{scene_defaults::contrast};
        double brightness{scene_defaults::brightness};
        double saturation{scene_defaults::saturation};
        double bloom_intensity{scene_defaults::bloom_intensity};
        double bloom_radius{scene_defaults::bloom_radius};
        double translucency_limit{scene_defaults::translucency_limit};
        double translucency_sharpen{scene_defaults::translucency_sharpen};
        double vignette_width{scene_defaults::vignette_width};
        double vignette_offset{scene_defaults::vignette_offset};
        double vignette_roundness{scene_defaults::vignette_roundness};
        double vignette_intensity{scene_defaults::vignette_intensity};
    };
    struct LightSettings {
        int mode{light_defaults::mode};
        std::array<double, 3> position{light_defaults::position};
        std::array<double, 3> target{light_defaults::target};
        std::array<double, 3> color{light_defaults::color};
        std::array<double, 3> occlusion_color{light_defaults::occlusion_color};
        double intensity{light_defaults::intensity};
        double azimuth{light_defaults::azimuth};
        double elevation{light_defaults::elevation};
        double bulb_size{light_defaults::bulb_size};
        double opening_angle{light_defaults::opening_angle};
        double penumbra{light_defaults::penumbra};
        double cone_ramp{light_defaults::cone_ramp};
        double shadowing{light_defaults::shadowing};
        double inherit_sky{light_defaults::inherit_sky};
        int direction_definition{light_defaults::direction_definition};
    };
    struct alignas(16) SurfaceSettings {
        std::array<float, 3> albedo{};
        int start_shapes{};
        std::array<float, 3> emissive{};
        int num_shapes{};
        unsigned int flags{};
        std::array<std::byte, 12> padding{};
    };
    static_assert(sizeof(SurfaceSettings) == 48);
    struct ForceMask {
        int start_shapes{};
        int num_shapes{};
        unsigned int visible{};
    };
    struct ParticleLight {
        float red, green, blue, attenuation;
        float boost;
        unsigned int enabled;
    };

    // ============================================================================
    // Rendering Presets
    // ============================================================================
    inline constexpr ShadingSettings default_shading_settings{};
    inline constexpr SkySettings default_skybox_node_settings{};
    inline constexpr GroundSettings default_ground_node_settings{};
    inline constexpr SceneSettings default_scene_settings{};
    inline constexpr LightSettings default_light_settings{};
    inline constexpr SkySettings default_sky_settings_without_node{.background_style = 0};
    inline constexpr GroundSettings default_ground_settings_without_node{.ground_style = 0};

    struct Appearance {
        bool has_shading{};
        bool has_skybox{};
        bool has_particle_input{};
        bool has_particle_light{};
        std::array<SurfaceSettings, 8> emitter_surfaces;
        std::array<SurfaceSettings, 8> collider_surfaces;
        bool colored_smoke{};
        std::array<float, 3> target{default_camera_target};
        float yaw{default_camera_yaw};
        float pitch{default_camera_pitch};
        float lens{default_camera_lens};
        float distance{default_camera_distance};
        bool auto_frame{default_camera_auto_frame};
        bool orthographic{default_camera_orthographic};
        float orthographic_width{static_cast<float>(default_camera_orthographic_width)};
        ShadingSettings shading{default_shading_settings};
        SkySettings sky{default_sky_settings_without_node};
        GroundSettings ground{default_ground_settings_without_node};
        SceneSettings scene{default_scene_settings};
        std::vector<LightSettings> lights;
        std::optional<LightSettings> sun;
        std::array<std::array<float, 4>, 512> gradients{};
        unsigned int gradient_flags{};
        std::vector<ForceMask> force_masks;
        std::vector<ParticleLight> particle_lights;
        int emitter_count{};
        int collider_count{};
        bool show_shapes{default_render_show_shapes};
        bool half_resolution_lighting{default_render_half_resolution_lighting};
        bool checkerboard{default_render_checkerboard};
        bool fxaa{default_render_fxaa};
        float step_length{static_cast<float>(default_render_step_length)};
        bool dithering{default_render_dithering};
        float dithering_intensity{static_cast<float>(default_render_dithering_intensity)};
        bool tricubic{default_render_tricubic};
        bool hq_gradients{default_render_hq_gradients};
    };
    struct FrameView {
        const Appearance& settings;
        std::span<const std::byte> emission_shapes;
        std::span<const std::byte> collision_shapes;
        std::span<const std::byte> particles;
        float time{};
        int frame{};
    };
}
#endif
