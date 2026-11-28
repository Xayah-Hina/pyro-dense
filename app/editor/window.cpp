/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <Windows.h>
#include <dwmapi.h>
#include <windowsx.h>
module editor.window;
import std;

namespace editor {
    Window::Window() {
        SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
        dpi           = GetDpiForSystem() / 96.f;
        auto instance = GetModuleHandleW(nullptr);
        WNDCLASSEXW window_class{.cbSize = sizeof(WNDCLASSEXW), .style = CS_HREDRAW | CS_VREDRAW, .lpfnWndProc = Window::window_event, .hInstance = instance, .hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512)), .lpszClassName = L"PyroEditor"};
        RegisterClassExW(&window_class);
        RECT work{};
        SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
        constexpr float aspect_ratio = 2.2f;
        float margin                 = 100.f * dpi;
        float window_width           = std::min({2640.f * dpi, (work.right - work.left) - margin, ((work.bottom - work.top) - margin) * aspect_ratio});
        width                        = static_cast<unsigned int>(std::round(window_width));
        height                       = static_cast<unsigned int>(std::round(window_width / aspect_ratio));
        handle                       = CreateWindowExW(WS_EX_APPWINDOW, window_class.lpszClassName, L"Pyro", WS_POPUP | WS_SYSMENU | WS_THICKFRAME | WS_MAXIMIZEBOX | WS_MINIMIZEBOX, (work.left + work.right - width) / 2, (work.top + work.bottom - height) / 2, width, height, nullptr, nullptr, instance, this);
        BOOL dark                    = true;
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
                if (p.y < static_cast<int>(40 * app->dpi)) return HTCAPTION;
                return HTCLIENT;
            }
        case WM_GETMINMAXINFO:
            {
                auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
                MONITORINFO monitor{sizeof(MONITORINFO)};
                GetMonitorInfoW(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor);
                info->ptMaxPosition  = {monitor.rcWork.left - monitor.rcMonitor.left, monitor.rcWork.top - monitor.rcMonitor.top};
                info->ptMaxSize      = {monitor.rcWork.right - monitor.rcWork.left, monitor.rcWork.bottom - monitor.rcWork.top};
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
        case WM_KEYDOWN:
            if (wparam == 'W' && GetKeyState(VK_CONTROL) < 0 && GetKeyState(VK_SHIFT) >= 0 && GetKeyState(VK_MENU) >= 0) return SendMessageW(window, WM_CLOSE, 0, 0);
            break;
        case WM_CLOSE:
            app->running = false;
            return 0;
        case WM_PAINT:
            ValidateRect(window, nullptr);
            app->redraw_requested = true;
            return 0;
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
