/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include <Windows.h>
#include <dwmapi.h>
#include <graph.cuh>
#include <imgui.h>
#include <imgui_impl_win32.h>
#include <interop.cuh>
#include <shobjidl.h>
#include <windowsx.h>
module editor;
import std;
import vulkan;
import render.renderer;
import render.output;
import editor.presentation;
import editor.ui;
import editor.project;
import editor.layout;
extern "C++" IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(HWND, UINT, WPARAM, LPARAM);
namespace editor {
    namespace {
        constexpr float default_window_width            = 2640.f;
        constexpr float default_window_aspect_ratio     = 2.2f;
        constexpr float default_window_work_area_margin = 100.f;
    }

    struct Editor {
        HWND window{};
        Project project;
        std::optional<node::Runtime> runtime;
        std::optional<render::Interop> interop;
        std::optional<render::Renderer> renderer;
        std::optional<Presentation> viewport;
        std::optional<Ui> ui;
        std::string graph_error;
        HANDLE pacing{};
        bool running{true};
        bool paused{};
        bool dragging{};
        bool resize_requested{};
        bool redraw{true};
        bool camera_changed{};
        bool rebuild_pending{};
        unsigned int width{};
        unsigned int height{};
        float dpi{1};
        float yaw{node::default_camera_yaw};
        float pitch{node::default_camera_pitch};
        float lens{node::default_camera_lens};
        float distance{node::default_camera_distance};
        float domain_scale{3};
        POINT mouse{};
        ~Editor() {
            if (viewport) viewport->wait();
            if (renderer) renderer->wait();
            interop.reset();
            ui.reset();
            viewport.reset();
            renderer.reset();
            runtime.reset();
            if (pacing) CloseHandle(pacing);
            if (window) DestroyWindow(window);
            UnregisterClassW(L"PyroEditor", GetModuleHandleW(nullptr));
        }
        static LRESULT CALLBACK window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam);
    };
    LRESULT CALLBACK Editor::window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam) {
        auto* app = reinterpret_cast<Editor*>(GetWindowLongPtrW(window, GWLP_USERDATA));
        if (message == WM_NCCREATE) {
            app = static_cast<Editor*>(reinterpret_cast<CREATESTRUCTW*>(lparam)->lpCreateParams);
            SetWindowLongPtrW(window, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(app));
        }
        if (app && message == WM_KEYDOWN && wparam == VK_SPACE && (!ImGui::GetCurrentContext() || !ImGui::GetIO().WantTextInput)) {
            if (!(lparam & (1ll << 30))) app->paused = !app->paused;
            app->redraw = true;
            return 0;
        }
        if (app && ((message >= WM_MOUSEFIRST && message <= WM_MOUSELAST) || message == WM_MOUSELEAVE || message == WM_CHAR || message == WM_KEYDOWN || message == WM_PAINT || message == WM_SIZE || message == WM_DPICHANGED)) app->redraw = true;
        if (ImGui::GetCurrentContext() && ImGui_ImplWin32_WndProcHandler(window, message, wparam, lparam)) return 1;
        switch (message) {
        case WM_NCCALCSIZE:
            if (wparam) return 0;
            break;
        case WM_NCHITTEST:
            {
                POINT p{GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};
                ScreenToClient(window, &p);
                RECT client{};
                GetClientRect(window, &client);
                int edge = static_cast<int>(7 * app->dpi);
                if (!IsZoomed(window)) {
                    bool left = p.x < edge, right = p.x >= client.right - edge;
                    bool top = p.y < edge, bottom = p.y >= client.bottom - edge;
                    if (top && left) return HTTOPLEFT;
                    if (top && right) return HTTOPRIGHT;
                    if (bottom && left) return HTBOTTOMLEFT;
                    if (bottom && right) return HTBOTTOMRIGHT;
                    if (left) return HTLEFT;
                    if (right) return HTRIGHT;
                    if (top) return HTTOP;
                    if (bottom) return HTBOTTOM;
                }
                if (app->ui) {
                    const auto& layout = app->ui->layout;
                    float x = static_cast<float>(p.x), y = static_cast<float>(p.y);
                    if (layout.vertical_split.contains(x, y) || ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopupId | ImGuiPopupFlags_AnyPopupLevel)) return HTCLIENT;
                    if (layout.drag_area.contains(x, y)) return HTCAPTION;
                }
                return HTCLIENT;
            }
        case WM_NCRBUTTONUP: return 0;
        case WM_GETMINMAXINFO:
            {
                auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
                MONITORINFO monitor{sizeof(MONITORINFO)};
                GetMonitorInfoW(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor);
                info->ptMaxPosition  = {monitor.rcWork.left - monitor.rcMonitor.left, monitor.rcWork.top - monitor.rcMonitor.top};
                info->ptMaxSize      = {monitor.rcWork.right - monitor.rcWork.left, monitor.rcWork.bottom - monitor.rcWork.top};
                float dpi            = GetDpiForWindow(window) / 96.f;
                info->ptMinTrackSize = {static_cast<LONG>(1120 * dpi), static_cast<LONG>(510 * dpi)};
                return 0;
            }
        case WM_SIZE:
            app->width            = LOWORD(lparam);
            app->height           = HIWORD(lparam);
            app->resize_requested = true;
            return 0;
        case WM_DPICHANGED:
            {
                app->dpi        = HIWORD(wparam) / 96.f;
                auto* rectangle = reinterpret_cast<RECT*>(lparam);
                SetWindowPos(window, nullptr, rectangle->left, rectangle->top, rectangle->right - rectangle->left, rectangle->bottom - rectangle->top, SWP_NOZORDER | SWP_NOACTIVATE);
                return 0;
            }
        case WM_LBUTTONDOWN:
            if (app->ui && app->ui->layout.viewport.contains(static_cast<float>(GET_X_LPARAM(lparam)), static_cast<float>(GET_Y_LPARAM(lparam))) && !app->ui->layout.vertical_split.contains(static_cast<float>(GET_X_LPARAM(lparam)), static_cast<float>(GET_Y_LPARAM(lparam))) && !ImGui::GetIO().WantCaptureMouse) {
                SetCapture(window);
                app->dragging = true;
                app->mouse    = {GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};
            }
            return 0;
        case WM_LBUTTONUP:
            if (app->dragging && GetCapture() == window) ReleaseCapture();
            app->dragging = false;
            return 0;
        case WM_CAPTURECHANGED: app->dragging = false; return 0;
        case WM_MOUSEMOVE:
            if (app->dragging) {
                POINT p{GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};
                app->yaw -= (p.x - app->mouse.x) * 0.004f / app->dpi;
                app->pitch          = std::clamp(app->pitch + (p.y - app->mouse.y) * 0.004f / app->dpi, -1.1f, 1.3f);
                app->mouse          = p;
                app->camera_changed = true;
            }
            return 0;
        case WM_MOUSEWHEEL:
            {
                POINT p{};
                GetCursorPos(&p);
                ScreenToClient(window, &p);
                if (app->ui && app->ui->layout.viewport.contains(static_cast<float>(p.x), static_cast<float>(p.y)) && !app->ui->layout.vertical_split.contains(static_cast<float>(p.x), static_cast<float>(p.y)) && !ImGui::GetIO().WantCaptureMouse) {
                    app->distance       = std::clamp(app->distance * std::exp(-GET_WHEEL_DELTA_WPARAM(wparam) / 120.f * .09f), app->domain_scale * (.65f / 3.f), app->domain_scale * 4.f);
                    app->camera_changed = true;
                }
                return 0;
            }
        case WM_KEYDOWN:
            if (wparam == 'W' && (GetKeyState(VK_CONTROL) & 0x8000)) app->running = false;
            return 0;
        case WM_SYSCOMMAND:
            if ((wparam & 0xfff0) == SC_CLOSE) return 0;
            break;
        case WM_CLOSE: return 0;
        case WM_ERASEBKGND: return 1;
        case WM_DESTROY:
            app->running = false;
            PostQuitMessage(0);
            return 0;
        case WM_NCDESTROY: app->window = nullptr; break;
        }
        return DefWindowProcW(window, message, wparam, lparam);
    }
    void Application::run_interactive(const std::filesystem::path& scene) {
        SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
        Editor app;
        app.project.graph = node::Graph::load(scene);
        if (scene != std::filesystem::path(PYRO_DEFAULT_PROJECT)) app.project.path = scene;
        app.dpi       = GetDpiForSystem() / 96.f;
        auto instance = GetModuleHandleW(nullptr);
        WNDCLASSEXW window_class{.cbSize = sizeof(WNDCLASSEXW), .style = CS_HREDRAW | CS_VREDRAW, .lpfnWndProc = Editor::window_event, .hInstance = instance, .hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512)), .lpszClassName = L"PyroEditor"};
        RegisterClassExW(&window_class);
        RECT work{};
        SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
        float margin       = default_window_work_area_margin * app.dpi;
        float window_width = std::min({default_window_width * app.dpi, (work.right - work.left) - margin, ((work.bottom - work.top) - margin) * default_window_aspect_ratio});
        app.width          = static_cast<unsigned int>(std::round(window_width));
        app.height         = static_cast<unsigned int>(std::round(window_width / default_window_aspect_ratio));
        app.window         = CreateWindowExW(WS_EX_APPWINDOW, window_class.lpszClassName, L"Pyro | Default Smoke", WS_POPUP | WS_THICKFRAME | WS_MAXIMIZEBOX | WS_MINIMIZEBOX, (work.left + work.right - app.width) / 2, (work.top + work.bottom - app.height) / 2, app.width, app.height, nullptr, nullptr, instance, &app);
        if (!app.project.path.empty()) SetWindowTextW(app.window, (L"Pyro | " + app.project.path.filename().wstring()).c_str());
        BOOL dark = true;
        DwmSetWindowAttribute(app.window, DWMWA_USE_IMMERSIVE_DARK_MODE, &dark, sizeof(dark));
        DWM_WINDOW_CORNER_PREFERENCE corners = DWMWCP_ROUND;
        DwmSetWindowAttribute(app.window, DWMWA_WINDOW_CORNER_PREFERENCE, &corners, sizeof(corners));
        COLORREF border = RGB(46, 46, 46);
        DwmSetWindowAttribute(app.window, DWMWA_BORDER_COLOR, &border, sizeof(border));
        app.runtime.emplace(app.project.graph);
        app.renderer.emplace(app.width, app.height, app.runtime->device_uuid, app.runtime->domain, app.runtime->appearance.has_particle_input, true);
        app.viewport.emplace(*app.renderer, app.window, app.width, app.height);
        auto& viewport = *app.viewport;
        auto& renderer = *app.renderer;
        app.interop.emplace(*app.runtime, renderer.export_volume());
        app.ui.emplace(renderer, viewport, app.window, app.dpi);
        ShowWindow(app.window, SW_SHOW);
        app.resize_requested = false;
        app.pacing           = CreateWaitableTimerExW(nullptr, nullptr, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS);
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
        ViewportStatistics statistics{.domain = app.runtime->domain};
        double accumulator               = 0;
        std::uint64_t attempted_topology = 0, attempted_simulation = 0, attempted_rendering = 0;
        std::optional<unsigned int> rendered_frame;
        Rectangle rendered_viewport;
        std::uint64_t rendered_publication{}, rendered_revision{}, presented_frames{};
        while (app.running) {
            MSG message;
            while (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
                if (message.message == WM_QUIT) app.running = false;
                TranslateMessage(&message);
                DispatchMessageW(&message);
            }
            if (!app.running) break;
            renderer.collect();
            app.runtime->collect();
            if (app.ui->performance_details && statistics.stage_frame != app.runtime->stage_frame) app.redraw = true;
            bool sample_pending = app.paused && app.ui->performance_details && std::ranges::any_of(app.runtime->timings, [](const auto& timing) { return timing.profiled && timing.frame != 0; });
            if (!app.width || !app.height || (app.paused && !app.redraw && !viewport.resize_requested && !sample_pending)) {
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
                SetWaitableTimerEx(app.pacing, &due, 0, nullptr, nullptr, nullptr, 0);
                MsgWaitForMultipleObjectsEx(1, &app.pacing, INFINITE, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
                continue;
            }
            next_frame += frame_period;
            if (next_frame <= begin) next_frame += frame_period * ((begin - next_frame) / frame_period + 1);
            if (app.resize_requested || viewport.resize_requested) {
                viewport.resize(app.width, app.height);
                rendered_frame.reset();
                app.resize_requested = false;
            }
            auto& controls           = *app.ui;
            bool rebuild             = app.rebuild_pending || controls.reset_requested;
            controls.reset_requested = false;
            if (controls.new_requested) {
                app.project.graph = node::Graph::load(PYRO_DEFAULT_PROJECT);
                app.project.path.clear();
                SetWindowTextW(app.window, L"Pyro | Default Smoke");
                controls.nodes     = {};
                controls.inspector = {};
                app.project.undo.clear();
                app.project.redo.clear();
                app.project.pending.clear();
                app.project.finish_edit();
                app.project.modified = false;
                controls.nodes.error.clear();
                controls.new_requested = false;
                rebuild                = true;
            }
            if (controls.open_requested || controls.save_requested || controls.save_as_requested) {
                bool save               = controls.save_requested || controls.save_as_requested;
                bool save_as            = controls.save_as_requested;
                controls.open_requested = controls.save_requested = controls.save_as_requested = false;
                if (save && !save_as && !app.project.path.empty()) {
                    try {
                        app.project.save(app.project.path);
                        app.project.modified = false;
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
                    if (SUCCEEDED(dialog->Show(app.window))) {
                        IShellItem* item{};
                        dialog->GetResult(&item);
                        PWSTR name{};
                        item->GetDisplayName(SIGDN_FILESYSPATH, &name);
                        std::filesystem::path path(name);
                        CoTaskMemFree(name);
                        item->Release();
                        try {
                            if (save) app.project.save(path);
                            else {
                                auto loaded        = node::Graph::load(path);
                                app.project.graph  = std::move(loaded);
                                controls.nodes     = {};
                                controls.inspector = {};
                                app.project.undo.clear();
                                app.project.redo.clear();
                                app.project.pending.clear();
                                app.project.finish_edit();
                                rebuild = true;
                            }
                            app.project.path     = path;
                            app.project.modified = false;
                            controls.nodes.error.clear();
                        } catch (const std::exception& error) {
                            controls.nodes.error = error.what();
                        }
                    }
                    dialog->Release();
                }
                auto title = L"Pyro | " + (app.project.path.empty() ? std::wstring(L"Node Workspace") : app.project.path.filename().wstring());
                SetWindowTextW(app.window, title.c_str());
                begin      = std::chrono::steady_clock::now();
                previous   = begin;
                next_frame = begin + frame_period;
            }
            if (app.camera_changed) {
                for (const auto& link : app.project.graph.links)
                    if (link.target == app.project.graph.output && link.parameter.empty() && link.port == node::Port::camera) {
                        app.project.edit("viewport/camera", node::Change::rendering);
                        auto& camera                         = app.project.graph.nodes[app.project.graph.node_index(link.source)];
                        camera.parameter("yaw").value        = app.yaw;
                        camera.parameter("pitch").value      = app.pitch;
                        camera.parameter("lens").value       = app.lens;
                        camera.parameter("distance").value   = app.distance;
                        camera.parameter("auto_frame").value = false;
                        app.project.graph.touch(node::Change::rendering);
                        app.project.modified = true;
                        break;
                    }
                app.camera_changed = false;
            }
            if (!app.dragging && app.project.edit_key == "viewport/camera") app.project.finish_edit();
            bool changed        = attempted_topology != app.project.graph.topology_revision || attempted_simulation != app.project.graph.simulation_revision || attempted_rendering != app.project.graph.render_revision;
            app.rebuild_pending = rebuild;
            if (rebuild || app.runtime->reset_revision != app.project.graph.reset_revision || changed) {
                bool structure_changed = attempted_topology != app.project.graph.topology_revision;
                attempted_topology     = app.project.graph.topology_revision;
                attempted_simulation   = app.project.graph.simulation_revision;
                attempted_rendering    = app.project.graph.render_revision;
                try {
                    bool reset = rebuild || app.runtime->reset_revision != app.project.graph.reset_revision;
                    if (structure_changed || reset) {
                        auto plan = app.project.graph.compile();
                        node::Evaluation values{app.project.graph, plan, 0.0, false};
                        reset |= node::Domain{app.project.graph, plan, values} != app.runtime->domain || app.project.graph.nodes[plan.simulation].id != app.runtime->simulation_id;
                    }
                    if (reset) {
                        viewport.wait();
                        renderer.wait();
                        app.interop.reset();
                        app.runtime.reset();
                        app.runtime.emplace(app.project.graph);
                    } else app.runtime->refresh(app.project.graph);
                    const bool particle_input = app.runtime->appearance.has_particle_input;
                    if (reset || particle_input != renderer.shared_particle_light) {
                        if (!reset) {
                            viewport.wait();
                            renderer.wait();
                            app.interop.reset();
                        }
                        renderer.set_domain(app.runtime->domain, particle_input);
                        rendered_frame.reset();
                        app.interop.emplace(*app.runtime, renderer.export_volume());
                    }
                    if (reset) {
                        app.rebuild_pending = false;
                        begin               = std::chrono::steady_clock::now();
                        previous            = begin;
                        next_frame          = begin + frame_period;
                        samples.clear();
                        accumulator       = 0;
                        statistics        = ViewportStatistics{.domain = app.runtime->domain};
                        next_stage_sample = begin + std::chrono::milliseconds(250);
                    }
                    app.graph_error.clear();
                } catch (const std::exception& error) {
                    if (!app.runtime) throw;
                    app.graph_error = error.what();
                    app.paused      = true;
                }
            }
            double elapsed  = std::chrono::duration<double>(begin - previous).count();
            previous        = begin;
            double timestep = app.runtime->domain.timestep;
            accumulator     = app.paused || !app.graph_error.empty() ? 0 : std::min(accumulator + elapsed, 2 * timestep);
            auto steps      = static_cast<unsigned int>(accumulator / timestep);
            bool single_step = controls.step_requested;
            if (single_step && app.graph_error.empty()) steps = 1;
            controls.step_requested = false;
            if (steps && app.graph_error.empty()) {
                try {
                    app.interop->wait_for_render(renderer.render_serial);
                    bool sample     = single_step || begin >= next_stage_sample;
                    bool profile    = sample && controls.performance_details && (single_step || app.runtime->solver->frame >= 2);
                    auto cpu_begin  = sample ? std::chrono::steady_clock::now() : std::chrono::steady_clock::time_point{};
                    int first_frame = app.runtime->solver->frame;
                    app.runtime->advance(app.project.graph, steps, profile);
                    if (sample) {
                        auto cpu_end      = std::chrono::steady_clock::now();
                        int advanced      = app.runtime->solver->frame - first_frame;
                        statistics.cpu_ms = advanced ? std::chrono::duration<double, std::milli>(cpu_end - cpu_begin).count() / advanced : -1;
                        next_stage_sample = cpu_end + std::chrono::milliseconds(250);
                    }
                    accumulator = std::max(0., accumulator - steps * timestep);
                } catch (const std::exception& error) {
                    app.graph_error = error.what();
                    app.paused      = true;
                }
            }
            for (int c = 0; c < 3; ++c) renderer.minimum[c] = static_cast<float>(app.runtime->domain.minimum[c]);
            auto now = std::chrono::steady_clock::now();
            samples.push_back({now, renderer.total_gpu_ms, renderer.completed_frames, presented_frames});
            while (samples.size() > 2 && now - samples[1].time >= std::chrono::seconds(1)) samples.pop_front();
            if (now >= next_statistics) {
                statistics.simulation_ms = app.runtime->gpu_ms;
                if (samples.size() > 1) {
                    const auto& first = samples.front();
                    const auto& last  = samples.back();
                    auto count        = last.render_frames - first.render_frames;
                    if (count) statistics.render_ms = (last.render_ms - first.render_ms) / count;
                    statistics.fps = (last.presented_frames - first.presented_frames) / std::chrono::duration<double>(last.time - first.time).count();
                }
                next_statistics = now + std::chrono::milliseconds(250);
            }
            statistics.domain        = app.runtime->domain;
            statistics.frame         = app.runtime->solver->frame;
            statistics.time          = app.runtime->solver->time;
            statistics.stage_frame   = app.runtime->stage_frame;
            statistics.stage_ms      = app.runtime->stage_ms;
            statistics.stage_step_ms = app.runtime->stage_step_ms;
            statistics.pressure_residual = {app.runtime->pressure_residual.x, app.runtime->pressure_residual.y};
            if (statistics.stage_frame) statistics.stage_age = std::chrono::duration<double>(now - app.runtime->stage_sampled_at).count();
            statistics.viewport_idle      = app.paused && !app.dragging && rendered_frame && rendered_publication == app.runtime->publication && rendered_revision == app.runtime->render_revision && rendered_viewport == controls.layout.viewport;
            app.redraw                    = false;
            auto utf8_name                = app.project.path.stem().u8string();
            std::string_view project_name = app.project.path.empty() ? std::string_view("Default Smoke") : std::string_view(reinterpret_cast<const char*>(utf8_name.data()), utf8_name.size());
            auto pending_count            = app.project.pending.size();
            auto previous_cursor          = ImGui::GetMouseCursor();
            app.ui->draw(app.project, app.graph_error.empty() ? &app.runtime->values : nullptr, app.dpi, app.paused, statistics, app.runtime->timeline_time, app.graph_error, project_name);
            if (pending_count != app.project.pending.size() || attempted_topology != app.project.graph.topology_revision || attempted_simulation != app.project.graph.simulation_revision || attempted_rendering != app.project.graph.render_revision || controls.open_requested || controls.save_requested || controls.save_as_requested || controls.new_requested || controls.reset_requested || controls.step_requested) app.redraw = true;
            if (controls.inspector.scrolling || controls.nodes.reveal_requested || ImGui::GetMouseCursor() != previous_cursor || ImGui::IsAnyItemActive() || ImGui::IsAnyMouseDown() || ImGui::IsMouseReleased(ImGuiMouseButton_Left) || ImGui::IsMouseReleased(ImGuiMouseButton_Middle) || ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopupId | ImGuiPopupFlags_AnyPopupLevel)) app.redraw = true;
            const auto& pose      = app.runtime->appearance;
            app.yaw               = pose.yaw;
            app.pitch             = pose.pitch;
            app.lens              = pose.lens;
            app.distance          = pose.distance;
            app.domain_scale      = static_cast<float>(std::ranges::max(app.runtime->domain.size)) * app.runtime->domain.voxel_size;
            const auto& rectangle = controls.layout.viewport;
            auto camera           = render::Camera::from_scene(pose, app.runtime->domain, {rectangle.x, rectangle.y, rectangle.width, rectangle.height}, app.distance);
            if (!rendered_frame || rendered_publication != app.runtime->publication || rendered_revision != app.runtime->render_revision || rendered_viewport != rectangle) {
                app.interop->publish(renderer.last_use);
                auto& presentation = viewport.frames[renderer.render_serial % renderer.frames.size()];
                if (presentation.in_flight) {
                    static_cast<void>(renderer.device.waitForFences(*presentation.fence, true, std::numeric_limits<std::uint64_t>::max()));
                    presentation.in_flight = false;
                }
                rendered_frame       = renderer.draw(camera, app.interop->slot, app.interop->version, pose);
                rendered_publication = app.runtime->publication;
                rendered_revision    = app.runtime->render_revision;
                rendered_viewport    = rectangle;
            }
            viewport.present(*rendered_frame);
            if (!viewport.resize_requested) ++presented_frames;
        }
    }
    void Application::run_batch(const BatchOptions& options) {
        auto graph = node::Graph::load(options.scene);
        if (!options.camera.empty()) {
            auto selected = std::ranges::find_if(graph.nodes, [&](const auto& item) { return item.kind == node::Kind::camera && item.name == options.camera; });
            if (selected == graph.nodes.end()) throw std::runtime_error("Camera node not found: " + options.camera);
            graph.connect({.source = selected->id, .target = graph.output, .port = node::Port::camera});
        }
        std::filesystem::create_directories(options.output);
        std::ofstream statistics;
        statistics.exceptions(std::ios::badbit | std::ios::failbit);
        statistics.open(options.output / "frames.csv");
        statistics << "output_frame,simulation_frame,simulation_seconds,timeline_seconds,width,height,simulation_timed_frame,simulation_step_gpu_ms,render_gpu_ms,render_wait_readback_ms,png_ms,hdr_write_ms\n";
        node::Runtime runtime(graph);
        render::Renderer renderer(options.width, options.height, runtime.device_uuid, runtime.domain, runtime.appearance.has_particle_input);
        render::Interop interop(runtime, renderer.export_volume());
        render::ImageWriter writer(renderer);
        unsigned int advanced = 0, written = 0;
        auto begin = std::chrono::steady_clock::now();
        for (unsigned int frame = options.start_frame; frame <= options.end_frame; frame += options.frame_step) {
            for (; advanced < frame; ++advanced) runtime.advance(graph, 1);
            for (int c = 0; c < 3; ++c) renderer.minimum[c] = static_cast<float>(runtime.domain.minimum[c]);
            interop.publish(renderer.last_use);
            float distance;
            auto camera      = render::Camera::from_scene(runtime.appearance, runtime.domain, {0, 0, static_cast<float>(options.width), static_cast<float>(options.height)}, distance);
            auto previous_ms = renderer.total_gpu_ms;
            auto frame_index = renderer.draw(camera, interop.slot, interop.version, runtime.appearance);
            writer.write(frame_index, options.output / std::format("frame_{:06}.png", frame));
            auto readback_ms    = writer.readback_ms;
            auto png_ms         = writer.encode_ms;
            double hdr_write_ms = 0;
            if (options.linear_output) {
                writer.write(frame_index, options.output / std::format("frame_{:06}.rgba32f", frame), true);
                readback_ms += writer.readback_ms;
                hdr_write_ms = writer.encode_ms;
            }
            renderer.collect();
            runtime.collect();
            statistics << std::format("{},{},{:.9f},{:.9f},{},{},{},{:.6f},{:.6f},{:.6f},{:.6f},{:.6f}\n", frame, runtime.solver->frame, runtime.solver->time, runtime.timeline_time, options.width, options.height, runtime.timed_frame, runtime.gpu_ms, renderer.total_gpu_ms - previous_ms, readback_ms, png_ms, hdr_write_ms);
            ++written;
        }
        renderer.wait();
        auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count();
        std::println("status=complete frames={} width={} height={} output={} wall_seconds={:.6f} render_gpu_ms_per_frame={:.6f}", written, options.width, options.height, std::filesystem::absolute(options.output).string(), seconds, written ? renderer.total_gpu_ms / written : 0);
    }
}
