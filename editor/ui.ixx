module;
#include <graph.cuh>
#include <imgui.h>
export module editor.ui;
import std;
import render.renderer;
import editor.viewport;
import editor.nodes;
export namespace editor {
    struct Ui {
        ImGuiContext* context{};
        ImFont* body{};
        ImFont* title{};
        float dpi{1};
        NodeEditor nodes;
        Ui(render::Renderer& renderer, Viewport& viewport, void* window, float scale);
        Ui(const Ui&)            = delete;
        Ui& operator=(const Ui&) = delete;
        ~Ui();
        void draw(node::Graph& graph, float scale, bool paused, double simulation_ms, double render_ms, double fps, double time, const std::string& error, std::string_view project_name);
    };
}
