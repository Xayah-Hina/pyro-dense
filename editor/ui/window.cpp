/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include <Windows.h>
#include <dwmapi.h>
#include <imgui.h>
#include <imgui_impl_win32.h>
#include <windowsx.h>
module editor.window;
import std;
import editor.ui;
extern "C++" IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(HWND, UINT, WPARAM, LPARAM);

namespace editor {
    namespace {
        constexpr float default_window_width            = 2640.f;
        constexpr float default_window_aspect_ratio     = 2.2f;
        constexpr float default_window_work_area_margin = 100.f;
    }

    Window::Window() {
        SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
        dpi           = GetDpiForSystem() / 96.f;
        auto instance = GetModuleHandleW(nullptr);
        WNDCLASSEXW window_class{.cbSize = sizeof(WNDCLASSEXW), .style = CS_HREDRAW | CS_VREDRAW, .lpfnWndProc = Window::window_event, .hInstance = instance, .hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512)), .lpszClassName = L"PyroEditor"};
        RegisterClassExW(&window_class);
        RECT work{};
        SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
        float margin       = default_window_work_area_margin * dpi;
        float window_width = std::min({default_window_width * dpi, (work.right - work.left) - margin, ((work.bottom - work.top) - margin) * default_window_aspect_ratio});
        width              = static_cast<unsigned int>(std::round(window_width));
        height             = static_cast<unsigned int>(std::round(window_width / default_window_aspect_ratio));
        handle             = CreateWindowExW(WS_EX_APPWINDOW, window_class.lpszClassName, L"Pyro | Default Smoke", WS_POPUP | WS_THICKFRAME | WS_MAXIMIZEBOX | WS_MINIMIZEBOX, (work.left + work.right - width) / 2, (work.top + work.bottom - height) / 2, width, height, nullptr, nullptr, instance, this);
        BOOL dark          = true;
        DwmSetWindowAttribute(handle, DWMWA_USE_IMMERSIVE_DARK_MODE, &dark, sizeof(dark));
        DWM_WINDOW_CORNER_PREFERENCE corners = DWMWCP_ROUND;
        DwmSetWindowAttribute(handle, DWMWA_WINDOW_CORNER_PREFERENCE, &corners, sizeof(corners));
        COLORREF border = RGB(46, 46, 46);
        DwmSetWindowAttribute(handle, DWMWA_BORDER_COLOR, &border, sizeof(border));
        pacing = CreateWaitableTimerExW(nullptr, nullptr, CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, TIMER_ALL_ACCESS);
    }
    Window::~Window() {
        if (pacing) CloseHandle(pacing);
        if (handle) DestroyWindow(handle);
        UnregisterClassW(L"PyroEditor", GetModuleHandleW(nullptr));
    }
    LRESULT CALLBACK Window::window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam) {
        auto* app = reinterpret_cast<Window*>(GetWindowLongPtrW(window, GWLP_USERDATA));
        if (message == WM_NCCREATE) {
            app = static_cast<Window*>(reinterpret_cast<CREATESTRUCTW*>(lparam)->lpCreateParams);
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
        case WM_NCDESTROY: app->handle = nullptr; break;
        }
        return DefWindowProcW(window, message, wparam, lparam);
    }
}
