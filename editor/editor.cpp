module;
#include "simulation.cuh"
#include <Windows.h>
#include <dwmapi.h>
#include <imgui.h>
#include <imgui_impl_win32.h>
#include <windowsx.h>
module editor;
import std;
import vulkan;
import editor.renderer;
import editor.ui;
extern "C++" IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(HWND, UINT, WPARAM, LPARAM);
namespace editor {
    struct Editor {
        HWND window{};
        std::optional<Renderer> renderer;
        std::optional<Ui> ui;
        HANDLE pacing{};
        bool running{true};
        bool paused{};
        bool dragging{};
        bool resize_requested{};
        bool redraw{true};
        unsigned int width{1680};
        unsigned int height{1040};
        float dpi{1};
        float yaw{0.22f};
        float pitch{0.13f};
        float lens{0.325f};
        float distance{};
        float domain_scale{};
        POINT mouse{};

        ~Editor() {
            if (renderer) renderer->wait();
            release_simulation();
            ui.reset();
            renderer.reset();
            if (pacing) CloseHandle(pacing);
            if (window) DestroyWindow(window);
            UnregisterClassW(L"PyroEditor", GetModuleHandleW(nullptr));
        }
    };

    LRESULT CALLBACK window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam) {
        auto* app = reinterpret_cast<Editor*>(GetWindowLongPtrW(window, GWLP_USERDATA));
        if (message == WM_NCCREATE) {
            app = static_cast<Editor*>(reinterpret_cast<CREATESTRUCTW*>(lparam)->lpCreateParams);
            SetWindowLongPtrW(window, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(app));
        }
        if (ImGui::GetCurrentContext()) ImGui_ImplWin32_WndProcHandler(window, message, wparam, lparam);
        if (app && (message == WM_MOUSEMOVE || message == WM_MOUSELEAVE || message == WM_LBUTTONDOWN || message == WM_LBUTTONUP || message == WM_MOUSEWHEEL || message == WM_KEYDOWN || message == WM_PAINT || message == WM_SIZE || message == WM_DPICHANGED)) app->redraw = true;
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
                return p.y < static_cast<int>(23 * app->dpi) ? HTCAPTION : HTCLIENT;
            }
        case WM_GETMINMAXINFO:
            {
                auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
                MONITORINFO monitor{sizeof(MONITORINFO)};
                GetMonitorInfoW(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor);
                info->ptMaxPosition  = {monitor.rcWork.left - monitor.rcMonitor.left, monitor.rcWork.top - monitor.rcMonitor.top};
                info->ptMaxSize      = {monitor.rcWork.right - monitor.rcWork.left, monitor.rcWork.bottom - monitor.rcWork.top};
                info->ptMinTrackSize = {800, 600};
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
            if (!ImGui::GetCurrentContext() || !ImGui::GetIO().WantCaptureMouse) {
                app->dragging = true;
                app->mouse    = {GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};
            }
            return 0;
        case WM_LBUTTONUP: app->dragging = false; return 0;
        case WM_CAPTURECHANGED: app->dragging = false; return 0;
        case WM_MOUSEMOVE:
            if (app->dragging) {
                POINT p{GET_X_LPARAM(lparam), GET_Y_LPARAM(lparam)};
                app->yaw -= (p.x - app->mouse.x) * 0.004f / app->dpi;
                app->pitch = std::clamp(app->pitch + (p.y - app->mouse.y) * 0.004f / app->dpi, -1.1f, 1.3f);
                app->mouse = p;
            }
            return 0;
        case WM_MOUSEWHEEL:
            if (!ImGui::GetCurrentContext() || !ImGui::GetIO().WantCaptureMouse) app->distance = std::clamp(app->distance * std::exp(-GET_WHEEL_DELTA_WPARAM(wparam) / 120.f * 0.09f), app->domain_scale * (0.65f / 3.f), app->domain_scale * 4.f);
            return 0;
        case WM_KEYDOWN:
            if (wparam == 'W' && (GetKeyState(VK_CONTROL) & 0x8000)) app->running = false;
            else if (wparam == VK_SPACE && !(lparam & (1ll << 30))) app->paused = !app->paused;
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
        SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
        Editor app;
        app.dpi       = GetDpiForSystem() / 96.f;
        auto instance = GetModuleHandleW(nullptr);
        WNDCLASSEXW window_class{.cbSize = sizeof(WNDCLASSEXW), .style = CS_HREDRAW | CS_VREDRAW, .lpfnWndProc = window_event, .hInstance = instance, .hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512)), .lpszClassName = L"PyroEditor"};
        RegisterClassExW(&window_class);
        RECT work{};
        SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
        app.width  = std::min(1680L, work.right - work.left - 100);
        app.height = std::min(1040L, work.bottom - work.top - 100);
        app.window = CreateWindowExW(WS_EX_APPWINDOW, window_class.lpszClassName, L"Pyro | Default Flame", WS_POPUP | WS_THICKFRAME | WS_MAXIMIZEBOX | WS_MINIMIZEBOX, (work.left + work.right - app.width) / 2, (work.top + work.bottom - app.height) / 2, app.width, app.height, nullptr, nullptr, instance, &app);
        BOOL dark  = true;
        DwmSetWindowAttribute(app.window, DWMWA_USE_IMMERSIVE_DARK_MODE, &dark, sizeof(dark));
        DWM_WINDOW_CORNER_PREFERENCE corners = DWMWCP_ROUND;
        DwmSetWindowAttribute(app.window, DWMWA_WINDOW_CORNER_PREFERENCE, &corners, sizeof(corners));
        COLORREF border = RGB(33, 39, 48);
        DwmSetWindowAttribute(app.window, DWMWA_BORDER_COLOR, &border, sizeof(border));
        ShowWindow(app.window, SW_SHOW);
        SceneConfig scene;
        auto device_uuid     = initialize_simulation(scene);
        auto simulation_info = collect_simulation();
        app.domain_scale     = static_cast<float>(std::ranges::max(scene.size)) * scene.voxel_size;
        app.renderer.emplace(app.window, app.width, app.height, device_uuid, scene);
        auto& renderer = *app.renderer;
        {
            float cp = std::cos(app.pitch), sp = std::sin(app.pitch), sy = std::sin(app.yaw), cy = std::cos(app.yaw);
            float hx          = .5f * scene.size[0] * scene.voxel_size;
            float hy          = .5f * scene.size[1] * scene.voxel_size;
            float hz          = .5f * scene.size[2] * scene.voxel_size;
            float half_width  = std::abs(cy) * hx + std::abs(sy) * hy;
            float half_height = std::abs(sp * sy) * hx + std::abs(sp * cy) * hy + std::abs(cp) * hz;
            float half_depth  = std::abs(cp * sy) * hx + std::abs(cp * cy) * hy + std::abs(sp) * hz;
            float aspect      = static_cast<float>(renderer.extent.width) / renderer.extent.height;
            app.distance      = half_depth + 1.05f * std::max(half_height / app.lens, half_width / (app.lens * aspect));
        }
        SharedVolume shared;
        for (unsigned int i = 0; i < 2; ++i) {
            shared.memory[i]           = renderer.device.getMemoryWin32HandleKHR({.memory = *renderer.volumes[i].density.memory, .handleType = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32});
            shared.allocation_bytes[i] = renderer.volumes[i].density.image.getMemoryRequirements().size;
        }
        shared.ready    = renderer.device.getSemaphoreWin32HandleKHR({.semaphore = *renderer.ready, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
        shared.consumed = renderer.device.getSemaphoreWin32HandleKHR({.semaphore = *renderer.consumed, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
        connect_simulation(shared);
        app.ui.emplace(renderer, app.window, app.dpi);
        app.resize_requested = false;
        app.pacing           = CreateWaitableTimerExW(nullptr, nullptr, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS);
        struct PerformanceSample {
            std::chrono::steady_clock::time_point time;
            double render_ms;
            std::uint64_t completed_frames;
        };
        std::deque<PerformanceSample> samples;
        constexpr auto frame_period = std::chrono::nanoseconds(16666667);
        auto previous               = std::chrono::steady_clock::now();
        auto next_frame             = previous;
        auto next_statistics        = previous + std::chrono::milliseconds(250);
        double simulation_ms        = -1;
        double render_ms            = -1;
        double fps                  = -1;
        double accumulator          = 0;
        while (app.running) {
            MSG message;
            while (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
                if (message.message == WM_QUIT) app.running = false;
                TranslateMessage(&message);
                DispatchMessageW(&message);
            }
            if (!app.running) break;
            renderer.collect();
            if (!app.width || !app.height || (app.paused && !app.redraw && !renderer.resize_requested)) {
                WaitMessage();
                previous        = std::chrono::steady_clock::now();
                next_frame      = previous;
                next_statistics = previous + std::chrono::milliseconds(250);
                samples.clear();
                simulation_ms = -1;
                render_ms     = -1;
                fps           = -1;
                accumulator   = 0;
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
            if (app.resize_requested || renderer.resize_requested) {
                if (app.width != renderer.extent.width || app.height != renderer.extent.height || renderer.resize_requested) renderer.resize(app.width, app.height);
                app.resize_requested = false;
            }
            double elapsed = std::chrono::duration<double>(begin - previous).count();
            previous       = begin;
            accumulator    = app.paused ? 0 : std::min(accumulator + elapsed, 2.0 * simulation_info.timestep);
            auto steps     = static_cast<unsigned int>(accumulator / simulation_info.timestep);
            if (steps || simulation_info.version == 0) {
                simulation_info = advance_simulation(steps, renderer.last_use);
                accumulator -= steps * simulation_info.timestep;
            }
            simulation_info  = collect_simulation();
            auto sample_time = std::chrono::steady_clock::now();
            if (app.paused) {
                samples.clear();
                next_statistics = sample_time + std::chrono::milliseconds(250);
                simulation_ms   = -1;
                render_ms       = -1;
                fps             = -1;
            } else {
                samples.push_back({sample_time, renderer.total_gpu_ms, renderer.completed_frames});
                while (samples.size() > 2 && sample_time - samples[1].time >= std::chrono::seconds(1)) samples.pop_front();
                if (sample_time >= next_statistics && samples.size() > 1) {
                    const auto& first = samples.front();
                    const auto& last  = samples.back();
                    auto frames       = last.completed_frames - first.completed_frames;
                    simulation_ms     = simulation_info.gpu_ms;
                    render_ms         = frames ? (last.render_ms - first.render_ms) / static_cast<double>(frames) : -1;
                    fps               = static_cast<double>(frames) / std::chrono::duration<double>(last.time - first.time).count();
                    next_statistics   = sample_time + std::chrono::milliseconds(250);
                }
            }
            app.redraw = false;
            app.ui->draw(app.dpi, app.paused, simulation_ms, render_ms, fps);
            Camera camera;
            float cp = std::cos(app.pitch), sp = std::sin(app.pitch), sy = std::sin(app.yaw), cy = std::cos(app.yaw);
            camera.eye     = {scene.domain_min[0] + .5f * scene.size[0] * scene.voxel_size + app.distance * cp * sy, scene.domain_min[1] + .5f * scene.size[1] * scene.voxel_size - app.distance * cp * cy, scene.domain_min[2] + .5f * scene.size[2] * scene.voxel_size + app.distance * sp, 0};
            camera.forward = {-cp * sy, cp * cy, -sp, 0};
            float aspect   = static_cast<float>(renderer.extent.width) / renderer.extent.height;
            camera.right   = {cy * app.lens * aspect, sy * app.lens * aspect, 0, 0};
            camera.up      = {-sp * sy * app.lens, sp * cy * app.lens, cp * app.lens, 0};
            renderer.draw(camera, simulation_info.slot, simulation_info.version);
        }
        return 0;
    } catch (const std::exception& error) {
        std::ofstream(std::filesystem::path(PYRO_EDITOR_SHADER_DIR).parent_path() / "editor.log", std::ios::app) << error.what() << '\n';
        MessageBoxA(nullptr, error.what(), "Pyro", MB_OK | MB_ICONERROR);
        return 1;
    }
}
