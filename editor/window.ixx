/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include <Windows.h>
export module editor.window;
import std;
import editor.ui;

export namespace editor {
    struct Window {
        HWND handle{};
        HANDLE pacing{};
        Ui* ui{};
        bool running{true};
        bool paused{};
        bool dragging{};
        bool resize_requested{};
        bool redraw{true};
        bool camera_changed{};
        unsigned int width{};
        unsigned int height{};
        float dpi{1};
        float yaw{.22f};
        float pitch{.13f};
        float distance{3.6f};
        float domain_scale{3};
        POINT mouse{};
        Window();
        Window(const Window&)            = delete;
        Window& operator=(const Window&) = delete;
        ~Window();
        static LRESULT CALLBACK window_event(HWND window, UINT message, WPARAM wparam, LPARAM lparam);
    };
}
