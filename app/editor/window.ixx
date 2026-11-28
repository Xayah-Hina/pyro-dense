/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <Windows.h>
export module editor.window;

export namespace editor {
    struct Window {
        HWND handle{};
        HANDLE pacing{};
        bool running{true};
        bool resize_requested{};
        bool redraw_requested{true};
        unsigned int width{};
        unsigned int height{};
        float dpi{1};
        Window();
        Window(const Window&)            = delete;
        Window& operator=(const Window&) = delete;
        ~Window();
        static LRESULT CALLBACK window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam);
    };
}
