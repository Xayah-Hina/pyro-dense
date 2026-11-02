module;
#include <interop.cuh>
#include <Windows.h>
#include <dwmapi.h>
#include <imgui.h>
#include <imgui_impl_win32.h>
#include <project.cuh>
#include <shobjidl.h>
#include <windowsx.h>
module editor;
import std;
import vulkan;
import render.renderer;
import editor.viewport;
import editor.ui;
extern "C++" IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(HWND, UINT, WPARAM, LPARAM);
namespace editor {
    struct Editor {
        HWND window{};
        node::Graph graph;
        std::optional<node::Runtime> runtime;
        std::optional<render::Interop> interop;
        std::optional<render::Renderer> renderer;
        std::optional<Viewport> viewport;
        std::optional<Ui> ui;
        std::filesystem::path project_path;
        std::string graph_error;
        HANDLE pacing{};
        bool running{true};
        bool paused{};
        bool dragging{};
        bool resize_requested{};
        bool redraw{true};
        bool camera_changed{};
        bool rebuild_pending{};
        unsigned int width{1760};
        unsigned int height{800};
        float dpi{1};
        float yaw{.22f};
        float pitch{.13f};
        float lens{.325f};
        float distance{3.6f};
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
            CoUninitialize();
        }
    };

    LRESULT CALLBACK window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam) {
        auto* app = reinterpret_cast<Editor*>(GetWindowLongPtrW(window, GWLP_USERDATA));
        if (message == WM_NCCREATE) {
            app = static_cast<Editor*>(reinterpret_cast<CREATESTRUCTW*>(lparam)->lpCreateParams);
            SetWindowLongPtrW(window, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(app));
        }
        if (ImGui::GetCurrentContext()) ImGui_ImplWin32_WndProcHandler(window, message, wparam, lparam);
        if (app && ((message >= WM_MOUSEFIRST && message <= WM_MOUSELAST) || message == WM_MOUSELEAVE || message == WM_CHAR || message == WM_KEYDOWN || message == WM_PAINT || message == WM_SIZE || message == WM_DPICHANGED)) app->redraw = true;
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
                return p.y < static_cast<int>(14 * app->dpi) ? HTCAPTION : HTCLIENT;
            }
        case WM_GETMINMAXINFO:
            {
                auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
                MONITORINFO monitor{sizeof(MONITORINFO)};
                GetMonitorInfoW(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor);
                info->ptMaxPosition  = {monitor.rcWork.left - monitor.rcMonitor.left, monitor.rcWork.top - monitor.rcMonitor.top};
                info->ptMaxSize      = {monitor.rcWork.right - monitor.rcWork.left, monitor.rcWork.bottom - monitor.rcWork.top};
                float dpi = GetDpiForWindow(window) / 96.f;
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
            if (app->ui && GET_X_LPARAM(lparam) >= 0 && GET_Y_LPARAM(lparam) > 60 * app->dpi && GET_X_LPARAM(lparam) < app->ui->nodes.viewport[2] - 6 * app->dpi && GET_Y_LPARAM(lparam) < app->ui->nodes.viewport[3] && !ImGui::GetIO().WantCaptureMouse) {
                app->dragging = true;
                SetCapture(window);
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
                if (app->ui && p.x >= 0 && p.y >= 0 && p.x < app->ui->nodes.viewport[2] - 6 * app->dpi && p.y < app->ui->nodes.viewport[3] && !ImGui::GetIO().WantCaptureMouse) {
                    app->distance = std::clamp(app->distance * std::exp(-GET_WHEEL_DELTA_WPARAM(wparam) / 120.f * .09f), app->domain_scale * (.65f / 3.f), app->domain_scale * 4.f);
                    app->camera_changed = true;
                }
                return 0;
            }
        case WM_KEYDOWN:
            if (wparam == 'W' && (GetKeyState(VK_CONTROL) & 0x8000)) app->running = false;
            else if (wparam == VK_SPACE && !(lparam & (1ll << 30)) && (!ImGui::GetCurrentContext() || !ImGui::GetIO().WantTextInput)) app->paused = !app->paused;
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

    int run() try {
        CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
        SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
        Editor app;
        app.graph     = node::load(PYRO_EDITOR_DEFAULT_PROJECT);
        app.dpi       = GetDpiForSystem() / 96.f;
        auto instance = GetModuleHandleW(nullptr);
        WNDCLASSEXW window_class{.cbSize = sizeof(WNDCLASSEXW), .style = CS_HREDRAW | CS_VREDRAW, .lpfnWndProc = window_event, .hInstance = instance, .hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512)), .lpszClassName = L"PyroEditor"};
        RegisterClassExW(&window_class);
        RECT work{};
        SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
        float window_width = std::min({1760 * app.dpi, (work.right - work.left) - 100 * app.dpi, ((work.bottom - work.top) - 100 * app.dpi) * 2.2f});
        app.width = static_cast<unsigned int>(std::round(window_width));
        app.height = static_cast<unsigned int>(std::round(window_width / 2.2f));
        app.window = CreateWindowExW(WS_EX_APPWINDOW, window_class.lpszClassName, L"Pyro | Default Flame", WS_POPUP | WS_THICKFRAME | WS_MAXIMIZEBOX | WS_MINIMIZEBOX, (work.left + work.right - app.width) / 2, (work.top + work.bottom - app.height) / 2, app.width, app.height, nullptr, nullptr, instance, &app);
        BOOL dark  = true;
        DwmSetWindowAttribute(app.window, DWMWA_USE_IMMERSIVE_DARK_MODE, &dark, sizeof(dark));
        DWM_WINDOW_CORNER_PREFERENCE corners = DWMWCP_ROUND;
        DwmSetWindowAttribute(app.window, DWMWA_WINDOW_CORNER_PREFERENCE, &corners, sizeof(corners));
        COLORREF border = RGB(33, 39, 48);
        DwmSetWindowAttribute(app.window, DWMWA_BORDER_COLOR, &border, sizeof(border));
        app.runtime.emplace(app.graph);
        app.renderer.emplace(app.width, app.height, app.runtime->device_uuid, app.runtime->domain, true);
        app.viewport.emplace(*app.renderer, app.window, app.width, app.height);
        auto& viewport = *app.viewport;
        auto& renderer       = *app.renderer;
        auto connect_interop = [&] {
            render::SharedVolume shared;
            for (unsigned int i = 0; i < 2; ++i) {
                shared.memory[i]           = renderer.device.getMemoryWin32HandleKHR({.memory = *renderer.volumes[i].density.memory, .handleType = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32});
                shared.allocation_bytes[i] = renderer.volumes[i].density.image.getMemoryRequirements().size;
            }
            shared.ready    = renderer.device.getSemaphoreWin32HandleKHR({.semaphore = *renderer.ready, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
            shared.consumed = renderer.device.getSemaphoreWin32HandleKHR({.semaphore = *renderer.consumed, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
            app.interop.emplace(*app.runtime, shared);
        };
        connect_interop();
        app.ui.emplace(renderer, viewport, app.window, app.dpi);
        ShowWindow(app.window, SW_SHOW);
        app.resize_requested = false;
        app.pacing           = CreateWaitableTimerExW(nullptr, nullptr, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS);
        struct Sample {
            std::chrono::steady_clock::time_point time;
            double render_ms;
            std::uint64_t frames;
        };
        std::deque<Sample> samples;
        constexpr auto frame_period = std::chrono::nanoseconds(16666667);
        auto previous = std::chrono::steady_clock::now(), next_frame = previous, next_statistics = previous + std::chrono::milliseconds(250);
        double accumulator = 0, simulation_ms = -1, render_ms = -1, fps = -1;
        std::uint64_t attempted_topology = 0, attempted_simulation = 0, attempted_rendering = 0;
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
            if (!app.width || !app.height || (app.paused && !app.redraw && !viewport.resize_requested)) {
                WaitMessage();
                previous        = std::chrono::steady_clock::now();
                next_frame      = previous;
                next_statistics = previous + std::chrono::milliseconds(250);
                samples.clear();
                accumulator   = 0;
                simulation_ms = render_ms = fps = -1;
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
                app.resize_requested = false;
            }
            auto& controls           = app.ui->nodes;
            bool rebuild             = app.rebuild_pending || controls.reset_requested;
            controls.reset_requested = false;
            if (controls.new_requested) {
                app.graph = node::load(PYRO_EDITOR_DEFAULT_PROJECT);
                app.project_path.clear();
                SetWindowTextW(app.window, L"Pyro | Default Flame");
                controls.selection.clear();
                controls.drawer_open = false;
                controls.frame_requested = true;
                controls.connecting = controls.drag_candidate = 0;
                controls.dragging                             = false;
                controls.selected_link                        = std::numeric_limits<std::size_t>::max();
                controls.undo.clear();
                controls.redo.clear();
                controls.pending.clear();
                controls.modified = false;
                controls.error.clear();
                controls.new_requested = false;
                rebuild                = true;
            }
            if (controls.open_requested || controls.save_requested) {
                bool save               = controls.save_requested;
                controls.open_requested = controls.save_requested = false;
                if (save && !app.project_path.empty()) {
                    try {
                        node::save(app.graph, app.project_path);
                        controls.modified = false;
                        controls.error.clear();
                    } catch (const std::exception& error) {
                        controls.error = error.what();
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
                            if (save) node::save(app.graph, path);
                            else {
                                auto loaded = node::load(path);
                                app.graph   = std::move(loaded);
                                controls.selection.clear();
                                controls.drawer_open = false;
                                controls.frame_requested = true;
                                controls.connecting = controls.drag_candidate = 0;
                                controls.dragging                             = false;
                                controls.selected_link                        = std::numeric_limits<std::size_t>::max();
                                controls.undo.clear();
                                controls.redo.clear();
                                controls.pending.clear();
                                rebuild = true;
                            }
                            app.project_path  = path;
                            controls.modified = false;
                            controls.error.clear();
                        } catch (const std::exception& error) {
                            controls.error = error.what();
                        }
                    }
                    dialog->Release();
                }
                auto title = L"Pyro | " + (app.project_path.empty() ? std::wstring(L"Node Workspace") : app.project_path.filename().wstring());
                SetWindowTextW(app.window, title.c_str());
                begin      = std::chrono::steady_clock::now();
                previous   = begin;
                next_frame = begin + frame_period;
            }
            if (app.camera_changed) {
                for (const auto& link : app.graph.links)
                    if (link.target == app.graph.output && link.parameter.empty() && link.port == node::Port::camera) {
                        auto& camera                                = app.graph.nodes[node::node_index(app.graph, link.source)];
                        node::parameter(camera, "yaw").value        = app.yaw;
                        node::parameter(camera, "pitch").value      = app.pitch;
                        node::parameter(camera, "lens").value       = app.lens;
                        node::parameter(camera, "distance").value   = app.distance;
                        node::parameter(camera, "auto_frame").value = false;
                        node::touch(app.graph, node::Change::rendering);
                        controls.modified = true;
                        break;
                    }
                app.camera_changed = false;
            }
            bool changed        = attempted_topology != app.graph.topology_revision || attempted_simulation != app.graph.simulation_revision || attempted_rendering != app.graph.render_revision;
            app.rebuild_pending = rebuild;
            if (rebuild || app.runtime->reset_revision != app.graph.reset_revision || changed) {
                bool structure_changed = attempted_topology != app.graph.topology_revision;
                attempted_topology     = app.graph.topology_revision;
                attempted_simulation   = app.graph.simulation_revision;
                attempted_rendering    = app.graph.render_revision;
                try {
                    bool reset = rebuild || app.runtime->reset_revision != app.graph.reset_revision;
                    if (structure_changed || reset) {
                        auto plan = node::compile(app.graph);
                        node::Evaluation values;
                        node::evaluate(app.graph, plan, 0, values);
                        reset |= node::describe_domain(app.graph, plan, values) != app.runtime->domain || app.graph.nodes[plan.simulation].id != app.runtime->simulation_id;
                    }
                    if (reset) {
                        viewport.wait();
                        renderer.wait();
                        app.interop.reset();
                        app.runtime.reset();
                        app.runtime.emplace(app.graph);
                        renderer.set_domain(app.runtime->domain);
                        connect_interop();
                        app.rebuild_pending = false;
                        begin               = std::chrono::steady_clock::now();
                        previous            = begin;
                        next_frame          = begin + frame_period;
                        samples.clear();
                        accumulator   = 0;
                        simulation_ms = render_ms = fps = -1;
                    } else app.runtime->refresh(app.graph);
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
            if (controls.step_requested && app.graph_error.empty()) steps = 1;
            controls.step_requested = false;
            if (steps && app.graph_error.empty()) {
                try {
                    app.runtime->advance(app.graph, steps);
                    accumulator = std::max(0., accumulator - steps * timestep);
                } catch (const std::exception& error) {
                    app.graph_error = error.what();
                    app.paused      = true;
                }
            }
            for (int c = 0; c < 3; ++c) renderer.domain.minimum[c] = static_cast<float>(app.runtime->domain.minimum[c]);
            app.interop->publish(renderer.last_use);
            auto now = std::chrono::steady_clock::now();
            if (!app.paused) {
                samples.push_back({now, renderer.total_gpu_ms, renderer.completed_frames});
                while (samples.size() > 2 && now - samples[1].time >= std::chrono::seconds(1)) samples.pop_front();
                if (now >= next_statistics && samples.size() > 1) {
                    const auto& first = samples.front();
                    const auto& last  = samples.back();
                    auto count        = last.frames - first.frames;
                    simulation_ms     = app.runtime->gpu_ms;
                    render_ms         = count ? (last.render_ms - first.render_ms) / count : -1;
                    fps               = count / std::chrono::duration<double>(last.time - first.time).count();
                    next_statistics   = now + std::chrono::milliseconds(250);
                }
            } else {
                samples.clear();
                simulation_ms = render_ms = fps = -1;
            }
            app.redraw = false;
            auto utf8_name = app.project_path.stem().u8string();
            std::string_view project_name = app.project_path.empty() ? std::string_view("Default Flame") : std::string_view(reinterpret_cast<const char*>(utf8_name.data()), utf8_name.size());
            app.ui->draw(app.graph, app.dpi, app.paused, simulation_ms, render_ms, fps, app.runtime->timeline_time, app.graph_error, project_name);
            if (attempted_topology != app.graph.topology_revision || attempted_simulation != app.graph.simulation_revision || attempted_rendering != app.graph.render_revision || controls.open_requested || controls.save_requested || controls.new_requested || controls.reset_requested || controls.step_requested) app.redraw = true;
            if (ImGui::IsAnyItemActive() || ImGui::IsAnyMouseDown()) app.redraw = true;
            const auto& pose = app.runtime->appearance;
            app.yaw          = pose.yaw;
            app.pitch        = pose.pitch;
            app.lens         = pose.lens;
            app.distance     = pose.distance;
            app.domain_scale = static_cast<float>(std::ranges::max(app.runtime->domain.size)) * app.runtime->domain.voxel_size;
            auto camera = render::make_camera(pose, app.runtime->domain, controls.viewport, app.distance);
            auto frame_index = renderer.draw(camera, app.interop->slot, app.interop->version, pose);
            viewport.present(frame_index);
        }
        return 0;
    } catch (const std::exception& error) {
        std::ofstream(std::filesystem::path(PYRO_EDITOR_DEFAULT_PROJECT).parent_path().parent_path() / "editor.log", std::ios::app) << error.what() << '\n';
        MessageBoxA(nullptr, error.what(), "Pyro", MB_OK | MB_ICONERROR);
        return 1;
    }
}
