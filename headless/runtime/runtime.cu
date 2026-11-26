/*
 * Last Review: 2026-11-06
 * Last Update: 2026-11-27
 */

#include "runtime.cuh"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <cuda/algorithm>
#include <fstream>
#include <math.cuh>
#include <stdexcept>
#include <utility>
namespace headless {
    Runtime::Runtime(const node::Graph& graph)
        : plan(graph.compile()),
          values(graph, plan, 0.0, true),
          simulation_id(graph.nodes[plan.simulation].id),
          reset_revision(graph.reset_revision),
          domain(Domain::from_graph(graph, plan, values)),
          solver(make_int3(domain.size[0], domain.size[1], domain.size[2]), domain.pressure_levels, SceneInputs::solver_config(graph.nodes[plan.simulation], values.parameters[plan.simulation], domain.voxel_size)),
          inputs{.previous_position = values.evaluate_transform(graph, plan.simulation).position},
          volume(solver) {
        // ============================================================================
        // Initialize Timing Events and Read the Device UUID
        // ============================================================================
        for (auto& timing : timings) {
            timing.begin = ::cuda::timed_event(solver.device);
            timing.end   = ::cuda::timed_event(solver.device);
        }

        cudaDeviceProp properties;
        if (auto error = cudaGetDeviceProperties(&properties, solver.device.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        std::memcpy(device_uuid.data(), properties.uuid.bytes, device_uuid.size());

        // ============================================================================
        // Prepare Frame Zero
        // ============================================================================
        inputs.update(graph, *this, false, InputPhase::initialize);
        volume.configure(graph, *this, false);
        update_appearance(graph);
        render_revision        = graph.render_revision;
        inputs.shapes.previous = inputs.shapes.current;
    }
    Runtime::~Runtime() { solver.synchronize(); }
    void Runtime::refresh(const node::Graph& graph) {
        bool topology_changed = plan.topology_revision != graph.topology_revision;
        if (!topology_changed && render_revision == graph.render_revision) return;
        if (topology_changed) plan = graph.compile();
        if (graph.nodes[plan.simulation].id != simulation_id || graph.reset_revision != reset_revision) throw std::runtime_error("Recreate Runtime after changing the Simulation or its domain");
        values.evaluate(graph, plan, timeline_time);
        bool simulation_changed = topology_changed || inputs.simulation_revision != graph.simulation_revision;
        bool volume_changed     = topology_changed || volume.revision != graph.volume_revision;
        if (simulation_changed) inputs.update(graph, *this, topology_changed, InputPhase::refresh);
        if (volume_changed) {
            volume.configure(graph, *this, true);
            volume.dirty = true;
            ++publication;
        }
        update_appearance(graph);
        render_revision = graph.render_revision;
    }
    void Runtime::advance(const node::Graph& graph, unsigned int steps, bool profile_stages) {
        if (!graph.nodes[plan.simulation].enabled) return;
        for (unsigned int i = 0; i < steps; ++i) {
            // ============================================================================
            // Advance Time and Prepare Step Inputs
            // ============================================================================
            timeline_time += 1.0 / static_cast<float>(1.0 / domain.timestep);
            if (plan.animated_simulation || plan.animated_rendering) values.evaluate(graph, plan, timeline_time, true);
            auto& core = solver;
            simulation_time += 1.0 / static_cast<float>(std::get<double>(values.parameters[plan.simulation][plan.fps_slot]));
            if (plan.animated_simulation || plan.animated_rendering || inputs.particle_sources.curves_pending) {
                bool bake_curves = inputs.particle_sources.curves_pending;
                if (plan.animated_simulation || inputs.particle_sources.curves_pending) inputs.update(graph, *this, false, InputPhase::advance);
                volume.configure(graph, *this, bake_curves);
                update_appearance(graph);
            }

            // ============================================================================
            // Invalidate Frozen Volume Output TODO: REVIEW
            // ============================================================================
            if (std::get<bool>(values.parameters[plan.simulation][plan.freeze_slot])) {
                inputs.shapes.previous   = inputs.shapes.current;
                inputs.previous_position = values.evaluate_transform(graph, plan.simulation).position;
                core.time                = simulation_time;
                volume.dirty             = true;
                ++publication;
                continue;
            }

            // ============================================================================
            // Begin Timing and Run the Solver Step
            // ============================================================================
            auto timing   = std::ranges::find_if(timings, [](const auto& sample) { return sample.frame == 0; });
            bool profiled = profile_stages && timing != timings.end();
            if (timing != timings.end()) {
                timing->profiled = profiled;
                if (profiled) {
                    if (!timing->stages) {
                        timing->residual_ready = ::cuda::event(core.device);
                        float2* residual{};
                        if (auto error = cudaMallocHost(&residual, sizeof(float2)); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
                        timing->residual.reset(residual);
                        timing->stages.emplace(std::array{::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device), ::cuda::timed_event(core.device)});
                    }
                    timing->sampled_at = std::chrono::steady_clock::now();
                }
                timing->begin.record(core.stream);
            }
            if (profiled) {
                std::array<cudaEvent_t, 7> events;
                for (std::size_t stage = 0; stage < events.size(); ++stage) events[stage] = (*timing->stages)[stage].get();
                core.advance<true>(events.data());
                profile_stages = false;
            } else core.advance();

            // ============================================================================
            // Finish the Step and Publish the Result
            // ============================================================================
            inputs.shapes.previous = inputs.shapes.current;
            inputs.particle_sources.commit_transforms();
            inputs.previous_position = values.evaluate_transform(graph, plan.simulation).position;

            if (inputs.shapes.moving && !plan.animated_simulation) {
                auto clear_motion = [](auto& operations) {
                    for (auto& shape : operations) {
                        shape.previous_rot   = shape.rot;
                        shape.previous_pos   = shape.pos;
                        shape.previous_scale = shape.scale;
                        shape.is_moving      = 0;
                    }
                };
                clear_motion(solver.scene.emission_shapes);
                clear_motion(solver.scene.collision_shapes);
                clear_motion(volume.masks);
                solver.scene.upload();
                inputs.shapes.moving = false;
            }
            if (inputs.moving_domain && !plan.animated_simulation) {
                auto offset                            = std::get<std::array<double, 3>>(values.parameters[plan.simulation][plan.advection_offset_slot]);
                core.config.advection.advection_offset = make_float3(static_cast<float>(offset[0]), static_cast<float>(offset[1]), static_cast<float>(offset[2]));
                inputs.moving_domain                   = false;
            }

            if (timing != timings.end()) {
                timing->end.record(solver.stream);
                if (profiled) {
                    core.pressure.measure_residual(core.grid, timing->residual.get(), core.pool);
                    timing->residual_ready.record(core.stream);
                }
                timing->frame = solver.frame;
            }
            volume.dirty = true;
            ++publication;
        }

        collect();
    }
    bool Runtime::collect() {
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

    void Runtime::write_fields(const std::filesystem::path& directory, double stream_ms, double wall_ms) {
        std::filesystem::create_directories(directory);
        auto write = [&](auto field, std::string_view name, std::size_t element_bytes) {
            cudaResourceDesc resource;
            cudaGetSurfaceObjectResourceDesc(&resource, field.surface);
            std::vector<std::byte> data(static_cast<std::size_t>(field.size.x) * field.size.y * field.size.z * element_bytes);
            cudaMemcpy3DParms copy{};
            copy.srcArray = resource.res.array.array;
            copy.dstPtr   = make_cudaPitchedPtr(data.data(), field.size.x * element_bytes, field.size.x, field.size.y);
            copy.extent   = make_cudaExtent(field.size.x, field.size.y, field.size.z);
            copy.kind     = cudaMemcpyDeviceToHost;
            if (auto error = cudaMemcpy3D(&copy); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
            std::ofstream file;
            file.exceptions(std::ios::badbit | std::ios::failbit);
            file.open(directory / name, std::ios::binary);
            file.write(reinterpret_cast<const char*>(data.data()), data.size());
        };

        volume.process(solver);
        solver.synchronize();
        write(solver.grid.state.velocity, "velocity.rgba16f", 8);
        write(solver.grid.state.scalars, "scalars.rgba16f", 8);
        write(solver.pressure.levels[0].solution, "pressure.r16f", 2);
        write(solver.pressure.levels[0].obstacles, "obstacles.r8ui", 1);
        write(solver.config.upscale > 1 ? solver.grid.upscaled_scalars[1] : solver.grid.next.scalars, "output.rgba16f", 8);

        std::ofstream state(directory / "state.txt");
        state.precision(17);
        state << "size=" << solver.grid.size.x << ',' << solver.grid.size.y << ',' << solver.grid.size.z << "\nupscale=" << solver.config.upscale << "\nframe=" << solver.frame << "\ntime=" << solver.time << "\nvoxel_size=" << domain.voxel_size << "\nstream_ms=" << stream_ms << "\nwall_ms=" << wall_ms << '\n';
    }
    void Runtime::update_appearance(const node::Graph& graph) {
        const auto& scene = solver.scene;

        // ============================================================================
        // Evaluate Camera, Lighting, and Shading
        // ============================================================================
        render::Appearance result;
        const auto& simulation = graph.nodes[plan.simulation];
        result.colored_smoke   = std::get<bool>(values.parameters[plan.simulation][simulation.parameter_index("advection.colored_smoke_mode")]);
        for (auto index : plan.order) {
            const auto& item = graph.nodes[index];
            if (!item.enabled) continue;
            auto read = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            switch (item.kind) {
            case node::Kind::shading:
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
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == node::Port::lights && graph.nodes[edge.target].kind == node::Kind::skybox; })) result.sun = light;
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == node::Port::lights && graph.nodes[edge.target].kind == node::Kind::shading; })) result.lights.push_back(light);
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
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == node::Port::lights && graph.nodes[edge.target].kind == node::Kind::shading; })) result.lights.push_back(light);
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
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == node::Port::lights && graph.nodes[edge.target].kind == node::Kind::shading; })) result.lights.push_back(light);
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
                    if (std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.source == index && !edge.is_parameter && edge.port == node::Port::lights && graph.nodes[edge.target].kind == node::Kind::shading; })) result.lights.push_back(light);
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
        for (const auto& edge : plan.connections) {
            if (!edge.is_parameter && edge.port == node::Port::particles && edge.source == plan.simulation && graph.nodes[edge.target].kind == node::Kind::scene && graph.nodes[edge.target].enabled) result.has_particle_input = true;
            if (edge.is_parameter || graph.nodes[edge.target].kind != node::Kind::shading || graph.nodes[edge.source].kind != node::Kind::color_gradient || !graph.nodes[edge.source].enabled) continue;
            int row = edge.port == node::Port::smoke_color ? 0 : edge.port == node::Port::flames_color ? 1 : -1;
            if (row < 0) continue;
            const auto& gradient = graph.nodes[edge.source];
            int mode             = std::get<int>(values.parameters[edge.source][gradient.parameter_index("color_gradient.color_space")]);
            auto data            = gradient.gradient.bake(mode);
            std::copy(data.begin(), data.end(), result.gradients.begin() + row * 256);
            result.gradient_flags |= 1u << row;
        }
        appearance = std::move(result);

        // ============================================================================
        // Compile Visible Surfaces and Force Masks
        // ============================================================================
        appearance.emitter_count  = scene.emitter_count;
        appearance.collider_count = scene.collider_count;
        for (int group = 0; group < 2; ++group) {
            const auto& ids = group == 0 ? inputs.emitter_ids : inputs.collider_ids;
            int count       = group == 0 ? scene.emitter_count : scene.collider_count;
            auto& surfaces  = group == 0 ? appearance.emitter_surfaces : appearance.collider_surfaces;
            for (int slot = 0; slot < count; ++slot) {
                auto index       = graph.node_index(ids[slot]);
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
        appearance.force_masks.clear();
        for (std::size_t i = 0; i < inputs.force_nodes.size(); ++i) {
            auto index       = inputs.force_nodes[i];
            const auto& item = graph.nodes[index];
            auto visible     = std::get<bool>(values.parameters[index][item.parameter_index("show_mask")]);
            appearance.force_masks.push_back({scene.forces[i].start_shapes, scene.forces[i].num_shapes, visible});
        }

        // ============================================================================
        // Compile Particle Light Sources
        // ============================================================================
        appearance.particle_lights.clear();
        appearance.has_particle_light = false;
        if (!appearance.has_particle_input || !solver.particles.capacity) return;
        for (auto index : inputs.particle_sources.nodes) {
            const auto& item = graph.nodes[index];
            auto read        = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            auto color       = std::get<std::array<double, 4>>(read("particles_modulation_color"));
            auto attenuation = static_cast<float>(std::get<double>(read("particles_color_att"))) * .01f;
            auto boost       = static_cast<float>(std::get<double>(read("particles_color_boost"))) * .01f;
            bool enabled     = std::get<bool>(read("part_inject_light")) && std::get<int>(read("part_type")) == 1;
            appearance.has_particle_light |= enabled;
            appearance.particle_lights.push_back({static_cast<float>(color[0]), static_cast<float>(color[1]), static_cast<float>(color[2]), attenuation, boost, enabled});
        }
    }
}
