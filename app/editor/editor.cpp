/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#include <Windows.h>
#include <shellapi.h>
#include <simulation/simulation.cuh>
#include <pxr/usd/usdGeom/xformCache.h>
import std;
import scene.document;
import runtime.playback;
import vulkan;
import render.device;
import render.volume_view;
import render.renderer;
import editor.window;
import editor.presentation;

namespace editor {
    struct Editor {
        static Editor open(const std::filesystem::path& path);
        void run();

    private:
        scene::Document document;
        Window window;
        runtime::Playback playback;
        render::Device gpu;
        std::optional<render::VolumeView> view;
        Presentation presentation;

        explicit Editor(scene::Document source);
    };

    Editor Editor::open(const std::filesystem::path& path) {
        return Editor(scene::Document::open(path));
    }

    void Editor::run() {
        ShowWindow(window.handle, SW_SHOW);
        const auto& simulation = playback.simulation;
        const std::chrono::duration<double> timestep(simulation ? simulation->scene.domain.timestep : 0.0);

        // ============================================================================
        // Present Viewport Changes and Advance Active Simulations TODO: REVIEW
        // ============================================================================
        std::chrono::duration<double> elapsed{};
        auto previous = std::chrono::steady_clock::now();
        while (window.running) {
            MSG message;
            while (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
                if (message.message == WM_QUIT) window.running = false;
                TranslateMessage(&message);
                DispatchMessageW(&message);
            }
            if (!window.running) break;
            if (!window.width || !window.height) {
                WaitMessage();
                previous = std::chrono::steady_clock::now();
                elapsed  = {};
                continue;
            }
            if (window.resize_requested || presentation.resize_requested) {
                presentation.resize(window.width, window.height);
                if (view && view->renderer.extent != presentation.extent) view->renderer.resize(presentation.extent.width, presentation.extent.height);
                window.resize_requested = false;
                window.redraw_requested = true;
            }
            if (view) {
                const auto now = std::chrono::steady_clock::now();
                elapsed = std::min(elapsed + std::chrono::duration<double>(now - previous), 2 * timestep);
                previous = now;
                const auto steps = static_cast<unsigned int>(elapsed / timestep);
                if (!window.redraw_requested && !steps) {
                    LARGE_INTEGER due{.QuadPart = -std::max(1ll, std::chrono::duration_cast<std::chrono::nanoseconds>(timestep - elapsed).count() / 100)};
                    SetWaitableTimerEx(window.pacing, &due, 0, nullptr, nullptr, nullptr, 0);
                    MsgWaitForMultipleObjectsEx(1, &window.pacing, INFINITE, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
                    continue;
                }
                elapsed -= steps * timestep;
                playback.advance(steps);
            } else if (!window.redraw_requested) {
                WaitMessage();
                continue;
            }

            presentation.wait_for_frame(view ? view->renderer.next_frame_index() : 0u);
            const auto frame = view ? view->draw(playback.reader.read_render_settings(), playback.step) : render::RenderedFrame{};
            presentation.present(frame.index, frame.color);
            window.redraw_requested = false;
        }
    }

    Editor::Editor(scene::Document source)
        : document(std::move(source)), playback(document),
          gpu(true, playback.simulation ? std::optional(playback.simulation->solver.device.get()) : std::nullopt),
          presentation(gpu, window) {
        if (playback.simulation) view.emplace(gpu, *playback.simulation, playback.reader.read_render_settings(), presentation.extent.width, presentation.extent.height);
    }
}

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    try {
        int count{};
        std::unique_ptr<wchar_t*, decltype(&LocalFree)> args(CommandLineToArgvW(GetCommandLineW(), &count), LocalFree);
        if (!args || count > 2) throw std::runtime_error("Usage: pyro_editor [SCENE.usda]");
        std::filesystem::path input = PYRO_DEFAULT_SCENE;
        if (count == 2) input = args.get()[1];
        auto editor = editor::Editor::open(input);
        editor.run();
        return 0;
    } catch (const std::exception& error) {
        MessageBoxA(nullptr, error.what(), "Pyro", MB_OK | MB_ICONERROR);
        return 1;
    }
}
