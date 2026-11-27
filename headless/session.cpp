/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "playback/playback.cuh"
#include "render/interop.cuh"
#include "volume_process.cuh"
module headless.session;
import std;
import vulkan;
import render.renderer;
namespace headless {
    Session::Session(const node::Graph& graph, std::optional<vk::Extent2D> extent, bool present)
        : graph(graph),
          playback(graph, graph.compile()) {
        initialize();
        render_revision = graph.render_revision;
        if (extent) {
            cudaDeviceProp properties;
            if (auto error = cudaGetDeviceProperties(&properties, solver->device.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
            std::array<unsigned char, 16> uuid;
            std::memcpy(uuid.data(), properties.uuid.bytes, uuid.size());
            renderer.emplace(extent->width, extent->height, uuid, playback.domain, build_appearance(), present);
            interop = std::make_unique<render::Interop>(solver->grid, solver->stream, solver->pool, renderer->export_volume());
        }
    }
    Session::~Session() {
        if (renderer) renderer->wait();
        if (solver) solver->synchronize();
    }
    bool Session::refresh(bool reset) {
        bool topology_changed = playback.plan.topology_revision != graph.topology_revision;
        reset |= playback.reset_revision != graph.reset_revision;
        if (!reset && !topology_changed && render_revision == graph.render_revision && (!renderer || interop)) return false;

        // ============================================================================
        // Decide Whether the Simulation Allocation Can Be Reused
        // ============================================================================
        std::optional<Playback> initial;
        if (reset || topology_changed) {
            auto compiled = graph.compile();
            if (!reset) {
                node::Evaluation probe(graph, compiled, 0.0, false);
                reset = graph.nodes[compiled.simulation].id != playback.simulation_id || !playback.domain.same_allocation(Domain::from_graph(graph, compiled, probe));
            }
            if (reset) initial.emplace(graph, std::move(compiled));
            else playback.plan = std::move(compiled);
        }
        if (!reset) {
            playback.values.evaluate(graph, playback.plan, playback.timeline_time);
            if (topology_changed || graph.simulation_revision != playback.simulation_revision) playback.apply_inputs(graph, *solver, InputPhase::refresh, volume->masks);
            if (topology_changed || graph.volume_revision != volume->revision) {
                volume->configure(graph, playback.plan, playback.values, playback.domain.voxel_size, solver->config.advection.colored_smoke_mode, true);
                volume->dirty = true;
                ++publication;
            }
            if (renderer) renderer->appearance = build_appearance();
            if (!renderer || (interop && renderer->shared_particle_light == renderer->appearance.has_particle_input)) {
                render_revision = graph.render_revision;
                return false;
            }
        }

        // ============================================================================
        // Release Shared Volumes Before Replacing Their CUDA or Vulkan Resources
        // ============================================================================
        if (renderer) renderer->wait();
        solver->synchronize();
        interop.reset();
        if (initial) {
            volume.reset();
            solver.reset();
            playback = std::move(*initial);
            try {
                initialize();
            } catch (...) {
                if (solver) solver->synchronize();
                volume.reset();
                solver.reset();
                throw;
            }
            if (renderer) renderer->appearance = build_appearance();
        }
        if (renderer) {
            renderer->set_domain(playback.domain);
            interop = std::make_unique<render::Interop>(solver->grid, solver->stream, solver->pool, renderer->export_volume());
        }
        render_revision = graph.render_revision;
        return reset;
    }
    std::pair<int, double> Session::advance(unsigned int steps, bool profile_stages) {
        refresh();
        auto& core       = *solver;
        const auto& plan = playback.plan;
        if (interop) interop->wait_for_render(renderer->render_serial);
        if (!graph.nodes[plan.simulation].enabled) return {core.frame, core.time};
        for (unsigned int i = 0; i < steps; ++i) {
            // ============================================================================
            // Advance Time and Prepare Step Inputs
            // ============================================================================
            playback.advance_timeline(graph);
            bool bake_curves = playback.particle_sources.curves_pending;
            if (plan.animated_simulation || bake_curves) playback.apply_inputs(graph, core, InputPhase::advance, volume->masks);
            if (plan.animated_simulation || plan.animated_rendering || bake_curves) {
                volume->configure(graph, playback.plan, playback.values, playback.domain.voxel_size, core.config.advection.colored_smoke_mode, bake_curves);
                if (renderer) renderer->appearance = build_appearance();
            }
            if (std::get<bool>(playback.values.parameters[plan.simulation][plan.freeze_slot])) {
                playback.commit_pose(graph);
                core.time     = playback.simulation_time;
                volume->dirty = true;
                ++publication;
                continue;
            }

            // ============================================================================
            // Begin Timing and Run the Solver Step
            // ============================================================================
            auto timing   = std::ranges::find_if(timings, [](const auto& sample) { return sample.frame == 0; });
            bool profiled = profile_stages && timing != timings.end();
            if (timing != timings.end()) timing->start(core, profiled);
            if (profiled) {
                std::array<cudaEvent_t, 7> events;
                for (std::size_t stage = 0; stage < events.size(); ++stage) events[stage] = (*timing->stages)[stage].get();
                core.advance<true>(events.data());
                profile_stages = false;
            } else core.advance();

            // ============================================================================
            // Finish the Step and Publish the Result
            // ============================================================================
            if (timing != timings.end()) timing->finish(core);
            playback.commit_step(graph, core, volume->masks);
            volume->dirty = true;
            ++publication;
        }
        collect();
        return {core.frame, core.time};
    }
    bool Session::collect() {
        // ============================================================================
        // Collect Completed GPU Timing and Residual Samples
        // ============================================================================
        bool profile_pending = false;
        for (auto& timing : timings) {
            if (!timing.frame) continue;
            if (!(timing.profiled ? timing.residual_ready.is_done() : timing.end.is_done())) {
                profile_pending |= timing.profiled;
                continue;
            }
            if (timing.frame > timed_frame) {
                gpu_ms      = static_cast<double>((timing.end - timing.begin).count()) * 1e-6;
                timed_frame = timing.frame;
            }
            if (timing.profiled && timing.frame > stage_frame) {
                const auto& events = *timing.stages;
                stage_step_ms      = timing.frame == timed_frame ? gpu_ms : static_cast<double>((timing.end - timing.begin).count()) * 1e-6;
                for (std::size_t stage = 0; stage < stage_ms.size(); ++stage) stage_ms[stage] = static_cast<double>((events[stage + 1] - events[stage]).count()) * 1e-6;
                stage_frame       = timing.frame;
                stage_sampled_at  = timing.sampled_at;
                pressure_residual = *timing.residual;
            }
            timing.frame = 0;
        }
        return profile_pending;
    }

    unsigned int Session::draw(const std::array<float, 4>& viewport, float& distance) {
        volume->process(*solver);
        interop->publish(solver->particles, renderer->appearance.particle_lights, publication, renderer->last_use);
        const auto& scene = solver->scene;
        const render::FrameView frame{std::as_bytes(std::span(scene.emission_shapes)), std::as_bytes(std::span(scene.collision_shapes)), std::as_bytes(std::span(scene.particles)), static_cast<float>(solver->time), solver->frame};
        return renderer->draw_frame(frame, playback.domain, interop->slot, interop->version, viewport, distance);
    }
    void Session::Timing::start(pyro::Solver& solver, bool profile) {
        profiled = profile;
        if (profiled) {
            if (!stages) {
                residual_ready = ::cuda::event(solver.device);
                float2* pinned{};
                if (auto error = cudaMallocHost(&pinned, sizeof(float2)); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                residual.reset(pinned);
                stages.emplace(std::array{::cuda::timed_event(solver.device), ::cuda::timed_event(solver.device), ::cuda::timed_event(solver.device), ::cuda::timed_event(solver.device), ::cuda::timed_event(solver.device), ::cuda::timed_event(solver.device), ::cuda::timed_event(solver.device)});
            }
            sampled_at = std::chrono::steady_clock::now();
        }
        begin.record(solver.stream);
    }
    void Session::Timing::finish(pyro::Solver& solver) {
        end.record(solver.stream);
        if (profiled) {
            solver.pressure.measure_residual(solver.grid, residual.get(), solver.pool);
            residual_ready.record(solver.stream);
        }
        frame = solver.frame;
    }
    void Session::initialize() {
        const auto& domain = playback.domain;
        solver             = std::make_unique<pyro::Solver>(make_int3(domain.size[0], domain.size[1], domain.size[2]), domain.pressure_levels, playback.solver_config(graph));
        volume             = std::make_unique<VolumeProcess>(*solver);
        for (auto& timing : timings) {
            timing.frame = 0;
            timing.begin = ::cuda::timed_event(solver->device);
            timing.end   = ::cuda::timed_event(solver->device);
        }
        gpu_ms = stage_step_ms = -1;
        timed_frame = stage_frame = 0;
        stage_ms                  = {};
        pressure_residual         = {};
        playback.apply_inputs(graph, *solver, InputPhase::initialize, volume->masks);
        volume->configure(graph, playback.plan, playback.values, domain.voxel_size, solver->config.advection.colored_smoke_mode, true);
        ++publication;
    }
    render::Appearance Session::build_appearance() const {
        const auto& values = playback.values;
        const auto& plan   = playback.plan;

        // ============================================================================
        // Evaluate Camera, Lighting, and Shading
        // ============================================================================
        render::Appearance result;
        struct LightTargets {
            bool shading{};
            bool sky{};
        };
        std::vector<LightTargets> lights(graph.nodes.size());
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled || (item.kind != node::Kind::shading && item.kind != node::Kind::skybox)) continue;
            for (const auto& edge : plan.incoming[index]) {
                if (edge.is_parameter || edge.port != node::Port::lights) continue;
                if (item.kind == node::Kind::skybox) lights[edge.source].sky = true;
                else lights[edge.source].shading = true;
            }
        }
        const auto& simulation = graph.nodes[plan.simulation];
        result.colored_smoke   = std::get<bool>(values.parameters[plan.simulation][simulation.parameter_index("advection.colored_smoke_mode")]);
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled) continue;
            auto read = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            switch (item.kind) {
            case node::Kind::shading:
                for (const auto& edge : plan.incoming[index]) {
                    if (edge.is_parameter || graph.nodes[edge.source].kind != node::Kind::color_gradient || !graph.nodes[edge.source].enabled) continue;
                    int row = edge.port == node::Port::smoke_color ? 0 : edge.port == node::Port::flames_color ? 1 : -1;
                    if (row < 0) continue;
                    const auto& gradient = graph.nodes[edge.source];
                    int mode             = std::get<int>(values.parameters[edge.source][gradient.parameter_index("color_gradient.color_space")]);
                    auto data            = gradient.gradient.bake(mode);
                    std::copy(data.begin(), data.end(), result.gradients.begin() + row * 256);
                    result.gradient_flags |= 1u << row;
                }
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
                result.shading.direct_scattering_contribution           = std::get<double>(read("direct_scattering_contribution"));
                result.shading.flames_scattering_contribution_intensity = std::get<double>(read("flames_scattering_contribution_intensity"));
                result.shading.scattering_radius                        = std::get<double>(read("scattering_radius"));
                result.shading.particles_scattering_contribution        = std::get<double>(read("particles_scattering_contribution"));
                result.shading.scattering_occlusion                     = std::get<double>(read("scattering_occlusion"));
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
                result.shading.flames_alpha                             = std::get<double>(read("flames_alpha"));
                result.shading.element_smoke_level                      = std::get<bool>(read("element_smoke_level"));
                result.shading.color_single_smoke                       = std::get<std::array<double, 4>>(read("color_single_smoke"));
                result.shading.color_dense_smoke                        = std::get<std::array<double, 4>>(read("color_dense_smoke"));
                result.shading.color_thin_smoke                         = std::get<std::array<double, 4>>(read("color_thin_smoke"));
                result.shading.smoke_r_ramp                             = std::get<double>(read("smoke_R_ramp"));
                result.shading.smoke_g_ramp                             = std::get<double>(read("smoke_G_ramp"));
                result.shading.smoke_b_ramp                             = std::get<double>(read("smoke_B_ramp"));
                result.shading.smoke_coloring_source                    = std::get<int>(read("smoke_coloring_source"));
                result.shading.smoke_remap_range                        = std::get<std::array<double, 2>>(read("smoke_remap_range"));
                result.shading.smoke_remap_range_temp                   = std::get<std::array<double, 2>>(read("smoke_remap_range_temp"));
                result.shading.smoke_remap_ramp                         = std::get<double>(read("smoke_remap_ramp"));
                result.shading.smoke_remap_by_temp                      = std::get<bool>(read("smoke_remap_by_temp"));
                result.shading.element_fuel_level                       = std::get<bool>(read("element_fuel_level"));
                result.shading.color_fuel                               = std::get<std::array<double, 3>>(read("color_fuel"));
                break;
            case node::Kind::skybox:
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
            case node::Kind::ground:
                result.ground.ground_style      = std::get<int>(read("ground_style"));
                result.ground.ground_distance   = std::get<double>(read("ground_distance"));
                result.ground.ground_lit_radius = std::get<double>(read("ground_lit_radius"));
                result.ground.ground_shadow     = std::get<double>(read("ground_shadow"));
                result.ground.ground_scale      = std::get<double>(read("ground_scale"));
                result.ground.ground_primary    = std::get<std::array<double, 3>>(read("ground_primary"));
                result.ground.ground_secondary  = std::get<std::array<double, 3>>(read("ground_secondary"));
                break;
            case node::Kind::scene:
                result.has_particle_input         = std::ranges::any_of(plan.incoming[index], [&](const auto& edge) { return !edge.is_parameter && edge.port == node::Port::particles && edge.source == plan.simulation; });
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
            case node::Kind::camera:
                result.target             = std::get<std::array<float, 3>>(read("target"));
                result.yaw                = std::get<float>(read("yaw"));
                result.pitch              = std::get<float>(read("pitch"));
                result.lens               = std::get<float>(read("lens"));
                result.distance           = std::get<float>(read("distance"));
                result.auto_frame         = std::get<bool>(read("auto_frame"));
                result.orthographic       = std::get<bool>(read("orthographic"));
                result.orthographic_width = static_cast<float>(std::get<double>(read("orthographic_width")));
                break;
            case node::Kind::light:
                {
                    if (!std::get<bool>(read("active"))) break;
                    render::LightSettings light{};
                    light.mode                 = 0;
                    light.azimuth              = std::get<double>(read("light_azimuth"));
                    light.elevation            = std::get<double>(read("light_elevation"));
                    light.intensity            = std::get<double>(read("light_intensity"));
                    light.color                = std::get<std::array<double, 3>>(read("light_color"));
                    light.inherit_sky          = std::get<double>(read("light_inherit_sun"));
                    light.direction_definition = std::get<int>(read("light_dir_definition"));
                    light.position             = std::get<std::array<double, 3>>(read("light_source_position"));
                    light.target               = std::get<std::array<double, 3>>(read("light_target_position"));
                    if (lights[index].sky) result.sun = light;
                    if (lights[index].shading) result.lights.push_back(light);
                    break;
                }
            case node::Kind::light_ambient:
                {
                    if (!std::get<bool>(read("active"))) break;
                    render::LightSettings light{};
                    light.mode            = 3;
                    light.intensity       = std::get<double>(read("ambient_light_intensity"));
                    light.color           = std::get<std::array<double, 3>>(read("ambient_color"));
                    light.occlusion_color = std::get<std::array<double, 3>>(read("ambient_occlusion_color"));
                    light.shadowing       = std::get<double>(read("ambient_shadowing"));
                    light.inherit_sky     = std::get<double>(read("ambient_inherit_sky"));
                    if (lights[index].shading) result.lights.push_back(light);
                    break;
                }
            case node::Kind::light_point:
                {
                    if (!std::get<bool>(read("active"))) break;
                    render::LightSettings light{};
                    light.mode      = 1;
                    light.position  = std::get<std::array<double, 3>>(read("light_position"));
                    light.intensity = std::get<double>(read("light_intensity"));
                    light.color     = std::get<std::array<double, 3>>(read("light_color"));
                    light.bulb_size = std::get<double>(read("light_bulb_size"));
                    if (lights[index].shading) result.lights.push_back(light);
                    break;
                }
            case node::Kind::light_spot:
                {
                    if (!std::get<bool>(read("active"))) break;
                    render::LightSettings light{};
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
                    if (lights[index].shading) result.lights.push_back(light);
                    break;
                }
            case node::Kind::render:
                result.show_shapes              = std::get<bool>(read("show_shapes"));
                result.half_resolution_lighting = std::get<bool>(read("half_resolution_lighting"));
                result.checkerboard             = std::get<bool>(read("checkerboard_rendering"));
                result.fxaa                     = std::get<bool>(read("enable_fxaa"));
                result.step_length              = static_cast<float>(std::get<double>(read("raymarch_step_len")));
                result.dithering                = std::get<bool>(read("raymarch_dithering"));
                result.dithering_intensity      = static_cast<float>(std::get<double>(read("raymarch_dithering_intensity")));
                result.tricubic                 = std::get<bool>(read("raymarch_tricubic"));
                result.hq_gradients             = std::get<bool>(read("raymarch_HQgradients"));
                break;
            default: break;
            }
        }

        // ============================================================================
        // Compile Visible Surfaces and Force Masks
        // ============================================================================
        const auto& scene     = solver->scene;
        result.emitter_count  = scene.emitter_count;
        result.collider_count = scene.collider_count;
        for (int group = 0; group < 2; ++group) {
            const auto& nodes = group == 0 ? playback.emitter_nodes : playback.collider_nodes;
            int count         = group == 0 ? scene.emitter_count : scene.collider_count;
            auto& surfaces    = group == 0 ? result.emitter_surfaces : result.collider_surfaces;
            for (int slot = 0; slot < count; ++slot) {
                auto index       = nodes[slot];
                const auto& item = graph.nodes[index];
                auto read        = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
                auto albedo      = node::Parameter::components(read(group == 0 ? "emitter_albedo" : "collider_albedo"));
                auto emissive    = node::Parameter::components(read(group == 0 ? "emitter_emissive" : "collider_emissive"));
                bool enabled     = std::get<bool>(read(group == 0 ? "emitter_emit_light" : "collider_emit_light"));
                float intensity  = enabled ? static_cast<float>(std::get<double>(read(group == 0 ? "emitter_emissive_intensity" : "collider_emissive_intensity"))) : 0.f;
                for (int c = 0; c < 3; ++c) {
                    surfaces[slot].albedo[c]   = static_cast<float>(albedo[c]);
                    surfaces[slot].emissive[c] = static_cast<float>(emissive[c]) * intensity;
                }
                surfaces[slot].start_shapes = group == 0 ? scene.emitters[slot].start_shapes : scene.colliders[slot].start_shapes;
                surfaces[slot].num_shapes   = group == 0 ? scene.emitters[slot].num_shapes : scene.colliders[slot].num_shapes;
                surfaces[slot].flags        = group == 0 ? std::get<unsigned int>(read("flags")) : static_cast<unsigned int>(std::get<bool>(read("show_collider"))) | (static_cast<unsigned int>(std::get<bool>(read("shadow_caster"))) << 1) | (static_cast<unsigned int>(enabled) << 2);
            }
        }
        for (std::size_t i = 0; i < playback.force_nodes.size(); ++i) {
            auto index       = playback.force_nodes[i];
            const auto& item = graph.nodes[index];
            auto visible     = std::get<bool>(values.parameters[index][item.parameter_index("show_mask")]);
            result.force_masks.push_back({scene.forces[i].start_shapes, scene.forces[i].num_shapes, visible});
        }

        // ============================================================================
        // Compile Particle Light Sources
        // ============================================================================
        if (!result.has_particle_input) return result;
        for (const auto& slot : playback.particle_sources.slots) {
            if (!slot.node) {
                result.particle_lights.emplace_back();
                continue;
            }
            const auto index = *slot.node;
            const auto& item = graph.nodes[index];
            auto read        = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            auto color       = std::get<std::array<double, 4>>(read("particles_modulation_color"));
            auto attenuation = static_cast<float>(std::get<double>(read("particles_color_att"))) * .01f;
            auto boost       = static_cast<float>(std::get<double>(read("particles_color_boost"))) * .01f;
            bool enabled     = std::get<bool>(read("part_inject_light")) && std::get<int>(read("part_type")) == 1;
            result.has_particle_light |= enabled;
            result.particle_lights.push_back({static_cast<float>(color[0]), static_cast<float>(color[1]), static_cast<float>(color[2]), attenuation, boost, enabled});
        }
        return result;
    }
}
