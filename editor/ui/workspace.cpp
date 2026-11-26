/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
#include "render/interop.cuh"
#include "runtime/runtime.cuh"
#include <Windows.h>
#include <imgui.h>
#include <shobjidl.h>
module editor.workspace;
import std;
import editor.scene_file;
import vulkan;
import render.renderer;
import editor.presentation;
import editor.ui;
import editor.document;
import editor.layout;
import editor.window;

namespace editor {
    Workspace::Workspace() = default;
    Workspace::~Workspace() {
        if (viewport) viewport->wait();
        if (renderer) renderer->wait();
        interop.reset();
        window.ui = nullptr;
        ui.reset();
        viewport.reset();
        renderer.reset();
        runtime.reset();
    }
    void Workspace::run(const std::filesystem::path& scene) {
        project.graph = node::SceneFile::load(scene);
        if (scene != std::filesystem::path(PYRO_DEFAULT_PROJECT)) project.path = scene;
        if (!project.path.empty()) SetWindowTextW(window.handle, (L"Pyro | " + project.path.filename().wstring()).c_str());
        runtime = std::make_unique<Runtime>(project.graph);
        renderer.emplace(window.width, window.height, runtime->device_uuid, runtime->domain, runtime->appearance.has_particle_input, true);
        viewport.emplace(*renderer, window.handle, window.width, window.height);
        interop = std::make_unique<render::Interop>(runtime->solver.grid, runtime->solver.stream, runtime->solver.pool, renderer->export_volume());
        ui.emplace(*renderer, *viewport, window.handle, window.dpi);
        window.ui = &*ui;
        ShowWindow(window.handle, SW_SHOW);
        window.resize_requested = false;

        // ============================================================================
        // Frame Timing and Presentation State
        // ============================================================================
        struct Sample {
            std::chrono::steady_clock::time_point time;
            double render_ms;
            std::uint64_t render_frames;
            std::uint64_t presented_frames;
        };
        std::deque<Sample> samples;
        constexpr auto frame_period = std::chrono::nanoseconds(16666667);
        auto previous = std::chrono::steady_clock::now(), next_frame = previous, next_statistics = previous + std::chrono::milliseconds(250);
        auto next_stage_sample = previous + std::chrono::milliseconds(250);
        ViewportStatistics statistics{.domain = runtime->domain};
        double accumulator               = 0;
        std::uint64_t attempted_topology = 0, attempted_simulation = 0, attempted_rendering = 0;
        std::optional<unsigned int> rendered_frame;
        Rectangle rendered_viewport;
        std::uint64_t rendered_publication{}, rendered_revision{}, presented_frames{};
        while (window.running) {
            MSG message;
            while (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
                if (message.message == WM_QUIT) window.running = false;
                TranslateMessage(&message);
                DispatchMessageW(&message);
            }
            if (!window.running) break;
            renderer->collect();
            runtime->collect();
            if (ui->performance_details && statistics.stage_frame != runtime->stage_frame) window.redraw = true;
            bool sample_pending = window.paused && ui->performance_details && std::ranges::any_of(runtime->timings, [](const auto& timing) { return timing.profiled && timing.frame != 0; });
            if (!window.width || !window.height || (window.paused && !window.redraw && !viewport->resize_requested && !sample_pending)) {
                WaitMessage();
                previous        = std::chrono::steady_clock::now();
                next_frame      = previous;
                next_statistics = previous + std::chrono::milliseconds(250);
                samples.clear();
                accumulator    = 0;
                statistics.fps = -1;
                continue;
            }
            auto begin = std::chrono::steady_clock::now();
            if (begin < next_frame) {
                LARGE_INTEGER due{.QuadPart = -std::max(1ll, std::chrono::duration_cast<std::chrono::nanoseconds>(next_frame - begin).count() / 100)};
                SetWaitableTimerEx(window.pacing, &due, 0, nullptr, nullptr, nullptr, 0);
                MsgWaitForMultipleObjectsEx(1, &window.pacing, INFINITE, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
                continue;
            }
            next_frame += frame_period;
            if (next_frame <= begin) next_frame += frame_period * ((begin - next_frame) / frame_period + 1);
            if (window.resize_requested || viewport->resize_requested) {
                viewport->resize(window.width, window.height);
                rendered_frame.reset();
                window.resize_requested = false;
            }

            // ============================================================================
            // Handle Document Commands
            // ============================================================================
            auto& controls           = *ui;
            bool rebuild             = rebuild_pending || controls.reset_requested;
            controls.reset_requested = false;
            if (controls.new_requested) {
                project.graph = node::SceneFile::load(PYRO_DEFAULT_PROJECT);
                project.path.clear();
                SetWindowTextW(window.handle, L"Pyro | Default Smoke");
                controls.nodes     = {};
                controls.inspector = {};
                project.undo.clear();
                project.redo.clear();
                project.pending.clear();
                project.finish_edit();
                project.modified = false;
                controls.nodes.error.clear();
                controls.new_requested = false;
                rebuild                = true;
            }
            if (controls.open_requested || controls.save_requested || controls.save_as_requested) {
                bool save               = controls.save_requested || controls.save_as_requested;
                bool save_as            = controls.save_as_requested;
                controls.open_requested = controls.save_requested = controls.save_as_requested = false;
                if (save && !save_as && !project.path.empty()) {
                    try {
                        project.save(project.path);
                        project.modified = false;
                        controls.nodes.error.clear();
                    } catch (const std::exception& error) {
                        controls.nodes.error = error.what();
                    }
                } else {
                    IFileDialog* dialog{};
                    HRESULT created = CoCreateInstance(save ? CLSID_FileSaveDialog : CLSID_FileOpenDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dialog));
                    if (FAILED(created)) throw std::runtime_error("Cannot create the project file dialog");
                    COMDLG_FILTERSPEC type{L"Pyro project", L"*.pyro"};
                    dialog->SetFileTypes(1, &type);
                    dialog->SetDefaultExtension(L"pyro");
                    if (SUCCEEDED(dialog->Show(window.handle))) {
                        IShellItem* item{};
                        dialog->GetResult(&item);
                        PWSTR name{};
                        item->GetDisplayName(SIGDN_FILESYSPATH, &name);
                        std::filesystem::path path(name);
                        CoTaskMemFree(name);
                        item->Release();
                        try {
                            if (save) project.save(path);
                            else {
                                auto loaded        = node::SceneFile::load(path);
                                project.graph      = std::move(loaded);
                                controls.nodes     = {};
                                controls.inspector = {};
                                project.undo.clear();
                                project.redo.clear();
                                project.pending.clear();
                                project.finish_edit();
                                rebuild = true;
                            }
                            project.path     = path;
                            project.modified = false;
                            controls.nodes.error.clear();
                        } catch (const std::exception& error) {
                            controls.nodes.error = error.what();
                        }
                    }
                    dialog->Release();
                }
                auto title = L"Pyro | " + (project.path.empty() ? std::wstring(L"Node Workspace") : project.path.filename().wstring());
                SetWindowTextW(window.handle, title.c_str());
                begin      = std::chrono::steady_clock::now();
                previous   = begin;
                next_frame = begin + frame_period;
            }
            if (window.camera_changed) {
                for (const auto& link : project.graph.links)
                    if (link.target == project.graph.output && link.parameter.empty() && link.port == node::Port::camera) {
                        project.edit("viewport/camera", node::Change::rendering);
                        auto& camera                         = project.graph.nodes[project.graph.node_index(link.source)];
                        camera.parameter("yaw").value        = window.yaw;
                        camera.parameter("pitch").value      = window.pitch;
                        camera.parameter("lens").value       = lens;
                        camera.parameter("distance").value   = window.distance;
                        camera.parameter("auto_frame").value = false;
                        project.graph.touch(node::Change::rendering);
                        project.modified = true;
                        break;
                    }
                window.camera_changed = false;
            }
            if (!window.dragging && project.edit_key == "viewport/camera") project.finish_edit();

            // ============================================================================
            // Refresh or Rebuild the Simulation
            // ============================================================================
            bool changed    = attempted_topology != project.graph.topology_revision || attempted_simulation != project.graph.simulation_revision || attempted_rendering != project.graph.render_revision;
            rebuild_pending = rebuild;
            if (rebuild || runtime->reset_revision != project.graph.reset_revision || changed) {
                bool structure_changed = attempted_topology != project.graph.topology_revision;
                attempted_topology     = project.graph.topology_revision;
                attempted_simulation   = project.graph.simulation_revision;
                attempted_rendering    = project.graph.render_revision;
                try {
                    bool reset = rebuild || runtime->reset_revision != project.graph.reset_revision;
                    if (structure_changed || reset) {
                        auto plan = project.graph.compile();
                        node::Evaluation values{project.graph, plan, 0.0, false};
                        reset |= !runtime->domain.same_allocation(Domain::from_graph(project.graph, plan, values)) || project.graph.nodes[plan.simulation].id != runtime->simulation_id;
                    }
                    if (reset) {
                        viewport->wait();
                        renderer->wait();
                        interop.reset();
                        runtime.reset();
                        runtime = std::make_unique<Runtime>(project.graph);
                    } else runtime->refresh(project.graph);
                    const bool particle_input = runtime->appearance.has_particle_input;
                    if (reset || particle_input != renderer->shared_particle_light) {
                        if (!reset) {
                            viewport->wait();
                            renderer->wait();
                            interop.reset();
                        }
                        renderer->set_domain(runtime->domain, particle_input);
                        rendered_frame.reset();
                        interop = std::make_unique<render::Interop>(runtime->solver.grid, runtime->solver.stream, runtime->solver.pool, renderer->export_volume());
                    }
                    if (reset) {
                        rebuild_pending = false;
                        begin           = std::chrono::steady_clock::now();
                        previous        = begin;
                        next_frame      = begin + frame_period;
                        samples.clear();
                        accumulator       = 0;
                        statistics        = ViewportStatistics{.domain = runtime->domain};
                        next_stage_sample = begin + std::chrono::milliseconds(250);
                    }
                    graph_error.clear();
                } catch (const std::exception& error) {
                    if (!runtime) throw;
                    graph_error   = error.what();
                    window.paused = true;
                }
            }

            // ============================================================================
            // Advance the Simulation Clock
            // ============================================================================
            double elapsed   = std::chrono::duration<double>(begin - previous).count();
            previous         = begin;
            double timestep  = runtime->domain.timestep;
            accumulator      = window.paused || !graph_error.empty() ? 0 : std::min(accumulator + elapsed, 2 * timestep);
            auto steps       = static_cast<unsigned int>(accumulator / timestep);
            bool single_step = controls.step_requested;
            if (single_step && graph_error.empty()) steps = 1;
            controls.step_requested = false;
            if (steps && graph_error.empty()) {
                try {
                    interop->wait_for_render(renderer->render_serial);
                    bool sample     = single_step || begin >= next_stage_sample;
                    bool profile    = sample && controls.performance_details && (single_step || runtime->solver.frame >= 2);
                    auto cpu_begin  = sample ? std::chrono::steady_clock::now() : std::chrono::steady_clock::time_point{};
                    int first_frame = runtime->solver.frame;
                    runtime->advance(project.graph, steps, profile);
                    if (sample) {
                        auto cpu_end      = std::chrono::steady_clock::now();
                        int advanced      = runtime->solver.frame - first_frame;
                        statistics.cpu_ms = advanced ? std::chrono::duration<double, std::milli>(cpu_end - cpu_begin).count() / advanced : -1;
                        next_stage_sample = cpu_end + std::chrono::milliseconds(250);
                    }
                    accumulator = std::max(0., accumulator - steps * timestep);
                } catch (const std::exception& error) {
                    graph_error   = error.what();
                    window.paused = true;
                }
            }

            // ============================================================================
            // Collect Frame Statistics
            // ============================================================================
            auto now = std::chrono::steady_clock::now();
            samples.push_back({now, renderer->total_gpu_ms, renderer->completed_frames, presented_frames});
            while (samples.size() > 2 && now - samples[1].time >= std::chrono::seconds(1)) samples.pop_front();
            if (now >= next_statistics) {
                statistics.simulation_ms = runtime->gpu_ms;
                if (samples.size() > 1) {
                    const auto& first = samples.front();
                    const auto& last  = samples.back();
                    auto count        = last.render_frames - first.render_frames;
                    if (count) statistics.render_ms = (last.render_ms - first.render_ms) / count;
                    statistics.fps = (last.presented_frames - first.presented_frames) / std::chrono::duration<double>(last.time - first.time).count();
                }
                next_statistics = now + std::chrono::milliseconds(250);
            }
            statistics.domain            = runtime->domain;
            statistics.frame             = runtime->solver.frame;
            statistics.time              = runtime->solver.time;
            statistics.stage_frame       = runtime->stage_frame;
            statistics.stage_ms          = runtime->stage_ms;
            statistics.stage_step_ms     = runtime->stage_step_ms;
            statistics.pressure_residual = {runtime->pressure_residual.x, runtime->pressure_residual.y};
            if (statistics.stage_frame) statistics.stage_age = std::chrono::duration<double>(now - runtime->stage_sampled_at).count();
            statistics.viewport_idle = window.paused && !window.dragging && rendered_frame && rendered_publication == runtime->publication && rendered_revision == runtime->render_revision && rendered_viewport == controls.layout.viewport;
            window.redraw            = false;

            // ============================================================================
            // Draw the Editor and Present the Viewport
            // ============================================================================
            auto utf8_name                = project.path.stem().u8string();
            std::string_view project_name = project.path.empty() ? std::string_view("Default Smoke") : std::string_view(reinterpret_cast<const char*>(utf8_name.data()), utf8_name.size());
            auto pending_count            = project.pending.size();
            auto previous_cursor          = ImGui::GetMouseCursor();
            ui->draw(project, graph_error.empty() ? &runtime->values : nullptr, window.dpi, window.paused, statistics, runtime->timeline_time, graph_error, project_name);
            if (pending_count != project.pending.size() || attempted_topology != project.graph.topology_revision || attempted_simulation != project.graph.simulation_revision || attempted_rendering != project.graph.render_revision || controls.open_requested || controls.save_requested || controls.save_as_requested || controls.new_requested || controls.reset_requested || controls.step_requested) window.redraw = true;
            if (controls.inspector.scrolling || controls.nodes.reveal_requested || ImGui::GetMouseCursor() != previous_cursor || ImGui::IsAnyItemActive() || ImGui::IsAnyMouseDown() || ImGui::IsMouseReleased(ImGuiMouseButton_Left) || ImGui::IsMouseReleased(ImGuiMouseButton_Middle) || ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopupId | ImGuiPopupFlags_AnyPopupLevel)) window.redraw = true;
            const auto& pose      = runtime->appearance;
            window.yaw            = pose.yaw;
            window.pitch          = pose.pitch;
            lens                  = pose.lens;
            window.domain_scale   = static_cast<float>(std::ranges::max(runtime->domain.size)) * runtime->domain.voxel_size;
            const auto& rectangle = controls.layout.viewport;
            if (!rendered_frame || rendered_publication != runtime->publication || rendered_revision != runtime->render_revision || rendered_viewport != rectangle) {
                auto& presentation = viewport->frames[renderer->render_serial % renderer->frames.size()];
                if (presentation.in_flight) {
                    static_cast<void>(renderer->device.waitForFences(*presentation.fence, true, std::numeric_limits<std::uint64_t>::max()));
                    presentation.in_flight = false;
                }
                rendered_frame       = renderer->draw_frame(*runtime, *interop, {rectangle.x, rectangle.y, rectangle.width, rectangle.height}, window.distance);
                rendered_publication = runtime->publication;
                rendered_revision    = runtime->render_revision;
                rendered_viewport    = rectangle;
            }
            viewport->present(*rendered_frame);
            if (!viewport->resize_requested) ++presented_frames;
        }
    }
}
