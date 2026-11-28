/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include "interop.cuh"
#include <simulation/simulation.cuh>
module render.volume_view;
import std;
import render.renderer;

namespace render {
    VolumeView::VolumeView(Device& gpu, runtime::Simulation& simulation, const scene::RenderSettings& settings, unsigned int width, unsigned int height)
        : renderer(gpu, width, height, simulation.scene.domain, make_appearance(settings, simulation)),
          simulation(simulation),
          interop(simulation.solver.grid, simulation.solver.stream, simulation.solver.pool, renderer.export_volume()) {}

    VolumeView::~VolumeView() { renderer.wait(); }

    RenderedFrame VolumeView::draw(const scene::RenderSettings& settings, std::uint64_t timeline_step, bool full_frame) {
        renderer.appearance = make_appearance(settings, simulation);
        if (full_frame) renderer.appearance.checkerboard = false;
        auto& solver = simulation.solver;
        simulation.volume.process(solver);
        interop.publish(solver.particles, renderer.appearance.particle_lights, simulation.volume.version, renderer.last_use);
        const auto& inputs = solver.scene;
        FrameView frame{std::as_bytes(std::span(inputs.emission_shapes)), std::as_bytes(std::span(inputs.collision_shapes)), std::as_bytes(std::span(inputs.particles)), static_cast<float>(timeline_step * simulation.scene.domain.timestep), static_cast<int>(timeline_step)};
        return renderer.draw_frame(frame, simulation.scene.domain, interop.slot, interop.version, {0, 0, static_cast<float>(renderer.extent.width), static_cast<float>(renderer.extent.height)});
    }

    Appearance VolumeView::make_appearance(const scene::RenderSettings& settings, const runtime::Simulation& simulation) {
        const auto& inputs = simulation.solver.scene;
        Appearance result{};

        // ============================================================================
        // Volume Shading and Illumination
        // ============================================================================
        result.has_shading                           = true;
        result.shading.element_flames_level          = settings.fire_intensity;
        result.shading.color_single_smoke            = {settings.smoke_color[0], settings.smoke_color[1], settings.smoke_color[2], 1};
        result.shading.advanced_extinction_color     = settings.extinction_color;
        result.shading.advanced_shadowing_scattering = settings.shadow_scattering;
        result.scene.exposure = std::exp2(settings.exposure);
        result.scene.bloom_intensity = settings.bloom;
        result.checkerboard = result.half_resolution_lighting = settings.preview;
        result.tricubic = result.hq_gradients = !settings.preview;
        result.step_length = static_cast<float>(settings.step_length);
        result.shading.advanced_shadowing_intensity = 100.0 * settings.shadow_intensity;
        result.shading.scattering = settings.scattering;
        result.shading.flames_masking_by_density = 100;
        result.shading.flames_masking_by_flames = 100;
        result.shading.flames_scattering_contribution_intensity *= settings.fire_intensity;
        result.shading.flames_coloring_source = 0;
        result.shading.flames_remap_range = {0, 4500};
        for (const auto& light : settings.lights) {
            auto& source = result.lights.emplace_back();
            source.mode = static_cast<int>(light.kind);
            source.position = light.position;
            source.color = light.color;
            source.intensity = light.intensity;
            source.azimuth = light.azimuth;
            source.elevation = light.elevation;
            source.inherit_sky = 100.0 * light.sky_color_weight;
            source.bulb_size = light.radius;
            source.opening_angle = 2 * light.cone_angle;
            source.penumbra = source.opening_angle * light.softness;
        }

        // ============================================================================
        // Sky Background and Ground Grid
        // ============================================================================
        result.has_skybox = true;
        if (settings.atmosphere) {
            const auto& sky = *settings.atmosphere;
            result.sky.background_style = 2;
            result.sky.background_atm_color = sky.color;
            result.sky.background_intensity = 100.0 * sky.intensity;
            result.sky.background_atm_rayleigh = 100.0 * sky.rayleigh;
            result.sky.background_atm_mie = 100.0 * sky.mie;
            if (sky.sun) result.sun = result.lights[*sky.sun];
        } else {
            result.sky.background_style = 1;
            result.sky.background_color = settings.background_color;
            result.sky.background_intensity = 100;
        }
        if (settings.ground_grid) {
            const auto& grid = *settings.ground_grid;
            result.ground.ground_style = 1;
            result.ground.ground_scale = 1.0 / grid.spacing;
            result.ground.ground_distance = -grid.offset;
            result.ground.ground_lit_radius = grid.lit_radius;
            result.ground.ground_shadow = 100.0 * grid.shadow;
        }

        // ============================================================================
        // Bake Scene-Linear Color Stops into the Renderer Gradient Rows
        // ============================================================================
        for (unsigned int row = 0; row < 2; ++row) {
            const auto& ramp = row ? settings.fire_ramp : settings.smoke_ramp;
            if (ramp.positions.empty()) continue;
            result.gradient_flags |= 1u << row;
            if (ramp.held) result.gradient_flags |= 4u << row;
            const std::array<double, 2> range = ramp.positions.size() == 1 ? std::array{0.0, 1.0} : std::array<double, 2>{ramp.positions.front(), ramp.positions.back()};
            if (row) {
                result.shading.flames_coloring_source = 2;
                result.shading.flames_remap_range = range;
            } else {
                result.shading.smoke_coloring_source = 2;
                result.shading.smoke_remap_range = range;
            }
            for (int x = 0; x < 256; ++x) {
                const auto coordinate = static_cast<float>(std::lerp(range[0], range[1], (row ? x : 255 - x) / 255.0));
                const auto next = std::upper_bound(ramp.positions.begin(), ramp.positions.end(), coordinate);
                const auto lo = next == ramp.positions.begin() ? 0u : static_cast<std::size_t>(next - ramp.positions.begin() - 1);
                const auto hi = std::min(lo + 1, ramp.positions.size() - 1);
                const float mix = ramp.held || hi == lo ? 0.f : (coordinate - ramp.positions[lo]) / (ramp.positions[hi] - ramp.positions[lo]);
                auto& color = result.gradients[row * 256 + x];
                for (int c = 0; c < 3; ++c) color[c] = static_cast<float>(std::lerp(ramp.colors.at(lo)[c], ramp.colors.at(hi)[c], mix));
                color[3] = 1.f;
            }
        }

        // ============================================================================
        // Camera and Emitter Surfaces
        // ============================================================================
        result.has_particle_input = !simulation.scene.particle_emitters.empty();
        for (const auto& source : simulation.scene.particle_emitters) {
            const auto& color = source.light_color;
            result.has_particle_light |= source.light_enabled;
            result.particle_lights.push_back({static_cast<float>(color[0]), static_cast<float>(color[1]), static_cast<float>(color[2]), 0.f,
                static_cast<float>(source.light_gain), source.light_enabled});
        }
        result.camera = settings.camera;
        result.aperture_policy = settings.aperture_policy;
        result.pixel_aspect = settings.pixel_aspect;
        result.emitter_count = inputs.emitter_count;
        for (int i = 0; i < result.emitter_count; ++i) {
            const auto& source                      = inputs.emitters[i];
            result.emitter_surfaces[i].start_shapes = source.start_shapes;
            result.emitter_surfaces[i].num_shapes   = source.num_shapes;
        }
        return result;
    }
}
