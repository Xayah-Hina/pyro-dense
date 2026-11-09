/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-09
 */

#ifndef PYRO_NODE_RENDERING_CUH
#define PYRO_NODE_RENDERING_CUH
#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string_view>
#include <vector>
namespace node {
    enum struct Kind;
    struct Parameter;
    struct ParameterLayout;
    struct Node;
    struct Graph;
    struct Plan;
    struct Evaluation;
    struct ShadingSettings {
        double advanced_shadowing_intensity               = 100.0;
        double advanced_shapes_shadowing_intensity        = 100.0;
        double advanced_shadowing_scattering              = 0.0;
        double advanced_max_shadow_density                = 1.0;
        std::array<double, 3> advanced_extinction_color   = {0.38959237618139514, 0.2097805102545651, 0.0};
        double advanced_mopf_attenuation                  = 95.0;
        double advanced_mopf_contribution                 = 85.0;
        double advanced_mopf_phase_attenuation            = 10.0;
        double advanced_mopf_octaves                      = 50.0;
        double advanced_mopf_phase_excentricity           = 50.0;
        double advanced_scattering_intensity              = 294.6666666666668;
        double advanced_scattering_intensity_shapes       = 100.0;
        double advanced_scattering_intensity_ground       = 100.0;
        double advanced_scattering_attenuation            = 0.0;
        std::array<double, 3> advanced_scattering_tinting = {0.5354760502169074, 0.535451335937667, 0.5354225026118857};
        double advanced_powder_intensity                  = 0.0;
        bool advanced_ao_active                           = false;
        double advanced_ao_intensity                      = 0.0;
        double advanced_ao_intensity_dl                   = 100.0;
        double advanced_ao_intensity_em                   = 100.0;
        double advanced_ao_max_attenuation_em             = 35.0;
        double advanced_ao_max_attenuation_dl             = 35.0;
        double advanced_ao_radius                         = 1.0;
        std::array<double, 3> advanced_ao_extinction      = {0.5354760502169074, 0.535451335937667, 0.5354225026118857};
        bool adv_mode                                     = true;
        double direct_scattering_contribution             = 5.0;
        double flames_scattering_contribution_intensity   = 46.6666666666667;
        double scattering_radius                          = 20.0;
        double particles_scattering_contribution = 100.0;
        double scattering_occlusion                       = 5.633333333333331;
        std::array<double, 3> master_extinction_color     = {0.5354760502169074, 0.535451335937667, 0.5354225026118857};
        double master_shadowing_intensity                 = 81.66666666666684;
        double master_shadowing_sharpness                 = 100.0;
        double master_smoke_thickness                     = 100.0;
        double master_lighting_anisotropy                 = 50.0;
        double master_ao                                  = 0.0;
        bool raymarch_sharpening                          = true;
        double raymarch_sharpening_intensity_s            = 250.0;
        double raymarch_sharpening_intensity_f            = 100.0;
        double raymarch_sharpening_intensity_t            = 100.0;
        bool masking_active                               = false;
        double masking_reference                          = 0.3;
        double masking_width                              = 0.3;
        double masking_low_freq                           = 50.0;
        double masking_med_freq                           = 50.0;
        double masking_hi_freq                            = 50.0;
        double masking_ramp                               = 0.4;
        double masking_intensity                          = 100.0;
        bool element_flames_level                         = true;
        int flames_coloring_source                        = 1;
        std::array<double, 2> flames_remap_range          = {1200.0, 4300.0};
        double flames_remap_ramp                          = 1.0;
        bool flames_remap_clamp                           = true;
        double flames_masking_by_flames                   = 1000.0;
        double flames_masking_by_density                  = 0.0;
        std::array<double, 4> flames_ramp_color           = {0.92, 0.5, 0.2, 1.0};
        double flames_r_ramp                              = 0.5;
        double flames_g_ramp                              = 2.0;
        double flames_b_ramp                              = 4.0;
        bool flames_translucency_active                   = false;
        double flames_translucency_level                  = 3500.0;
        double flames_translucency_width                  = 400.0;
        double blackbody_scale                            = 100.0;
        bool flames_scattering_contribution               = true;
        double flames_density_scale                       = 100.0;
        double flames_density_min                         = 0.0;
        double flames_alpha                               = 0.0;
        bool element_smoke_level                          = true;
        std::array<double, 4> color_single_smoke          = {0.23703424180886062, 0.23701053838467975, 0.23701053838467975, 1.0};
        std::array<double, 4> color_dense_smoke           = {0.2, 0.2, 0.2, 1.0};
        std::array<double, 4> color_thin_smoke            = {0.2, 0.2, 0.2, 1.0};
        double smoke_r_ramp                               = 1.0;
        double smoke_g_ramp                               = 1.0;
        double smoke_b_ramp                               = 1.0;
        double smoke_density_scale                        = 100.0;
        double smoke_density_min                          = 0.0;
        double smoke_density_clamp                        = 100.0;
        int smoke_coloring_source                         = 0;
        std::array<double, 2> smoke_remap_range           = {0.0, 1.0};
        std::array<double, 2> smoke_remap_range_temp      = {0.0, 4500.0};
        double smoke_remap_ramp                           = 1.0;
        bool smoke_remap_by_temp                          = false;
        bool element_fuel_level                           = false;
        std::array<double, 3> color_fuel                  = {0.12000000000000001, 0.12000000000000001, 1.0};
        double fuel_density_scale                         = 100.0;
        double fuel_density_min                           = 5.0;
    };
    struct SkySettings {
        int background_style                             = 2;
        std::array<double, 3> background_color           = {0.19, 0.39, 1.0};
        std::array<double, 3> background_secondary_color = {0.2, 0.1, 0.8};
        double background_intensity                      = 75.0;
        double background_atm_mie                        = 2.5;
        double background_atm_rayleigh                   = 10.0;
        std::array<double, 3> background_atm_color       = {0.19, 0.39, 1.0};
        double background_shade_min                      = 50.0;
        double background_shade_max                      = 100.0;
    };
    struct GroundSettings {
        int ground_style                       = 1;
        double ground_distance                 = 0.0;
        double ground_lit_radius               = 50000.0;
        double ground_shadow                   = 100.0;
        double ground_scale                    = 0.5;
        std::array<double, 3> ground_primary   = {0.2, 0.2, 0.2};
        std::array<double, 3> ground_secondary = {0.4, 0.4, 0.4};
    };
    struct SceneSettings {
        double real_gamma           = 2.2;
        double exposure             = 1.0;
        double color_vibrance       = 0.0;
        int hdr_tonemapping_mode    = 7;
        double contrast             = 0.0;
        double brightness           = 0.0;
        double saturation           = 0.0;
        double bloom_intensity      = 1.5;
        double bloom_radius         = 0.2;
        double translucency_limit   = 0.5;
        double translucency_sharpen = 0.0;
        double vignette_width       = 300.0;
        double vignette_offset      = 100.0;
        double vignette_roundness   = 50.0;
        double vignette_intensity   = 0.0;
    };
    struct LightSettings {
        int mode{};
        std::array<double, 3> position{};
        std::array<double, 3> target{};
        std::array<double, 3> color{1, 1, 1};
        std::array<double, 3> occlusion_color{.2, .2, .2};
        double intensity{5};
        double azimuth{-145.3432635144475};
        double elevation{57.3};
        double bulb_size{1};
        double opening_angle{45};
        double penumbra{20};
        double cone_ramp{1};
        double shadowing{200};
        double inherit_sky{};
        int direction_definition{};
    };
    struct SurfaceSettings {
        std::array<float, 3> albedo{};
        std::array<float, 3> emissive{};
        unsigned int flags{};
    };
    struct Appearance {
        bool has_shading{};
        bool has_skybox{};
        bool has_particle_input{};
        bool has_particle_light{};
        std::array<SurfaceSettings, 8> emitter_surfaces;
        std::array<SurfaceSettings, 8> collider_surfaces;
        bool colored_smoke{};
        std::array<float, 3> target{0, 0, 1};
        float yaw{.22f};
        float pitch{.13f};
        float lens{.325f};
        float distance{3.6f};
        bool auto_frame{true};
        bool orthographic{};
        float orthographic_width{100};
        ShadingSettings shading;
        SkySettings sky;
        GroundSettings ground;
        SceneSettings scene;
        std::vector<LightSettings> lights;
        std::optional<LightSettings> sun;
        std::array<std::array<float, 4>, 512> gradients{};
        unsigned int gradient_flags{};
        std::vector<std::byte> emission_shapes;
        std::vector<std::byte> collision_shapes;
        std::vector<std::byte> particles;
        std::vector<std::byte> forces;
        std::array<std::byte, 1408> emitters{};
        std::array<std::byte, 384> colliders{};
        int emitter_count{};
        int collider_count{};
        float time{};
        int frame{};
        bool show_shapes{};
        bool half_resolution_lighting{};
        bool checkerboard{true};
        bool fxaa{true};
        float step_length{.5f};
        bool dithering{true};
        float dithering_intensity{.5f};
        bool tricubic{true};
        bool hq_gradients{true};
        void compile_surfaces(const Graph& graph, const Evaluation& values, std::span<const std::uint64_t> emitters, std::span<const std::uint64_t> colliders);
        static Appearance from_graph(const Graph& graph, const Plan& plan, const Evaluation& values);
    };
}
#endif
