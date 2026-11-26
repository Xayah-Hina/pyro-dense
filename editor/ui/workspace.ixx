/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "render/interop.cuh"
#include "runtime/runtime.cuh"
export module editor.workspace;
import std;
import render.renderer;
import editor.document;
import editor.presentation;
import editor.ui;
import editor.window;

export namespace editor {
    struct Workspace {
        Workspace();
        Workspace(const Workspace&)            = delete;
        Workspace& operator=(const Workspace&) = delete;
        ~Workspace();
        void run(const std::filesystem::path& scene);

    private:
        Window window;
        Document project;
        std::unique_ptr<Runtime> runtime;
        std::unique_ptr<render::Interop> interop;
        std::optional<render::Renderer> renderer;
        std::optional<Presentation> viewport;
        std::optional<Ui> ui;
        std::string graph_error;
        bool rebuild_pending{};
        float lens{render::default_camera_lens};
    };
}
