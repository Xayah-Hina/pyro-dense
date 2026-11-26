/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
#include "runtime/domain.hpp"
#include <imgui.h>
export module editor.ui;
import std;
import render.renderer;
import editor.presentation;
import editor.node_canvas;
import editor.document;
import editor.layout;
import editor.inspector;
export namespace editor {
    inline constexpr bool default_performance_details = true;

    struct ViewportStatistics {
        Domain domain;
        int frame{};
        int stage_frame{};
        double time{};
        double simulation_ms{-1};
        double render_ms{-1};
        double cpu_ms{-1};
        double fps{-1};
        std::array<double, 6> stage_ms{};
        double stage_step_ms{-1};
        double stage_age{};
        std::array<float, 2> pressure_residual{};
        bool viewport_idle{};
    };
    struct Ui {
        ImGuiContext* context{};
        ImFont* body{};
        ImFont* title{};
        ImFont* brand{};
        float dpi;
        NodeEditor nodes;
        Inspector inspector;
        Layout layout;
        bool performance_details{default_performance_details};
        bool new_requested{}, open_requested{}, save_requested{}, save_as_requested{}, reset_requested{}, step_requested{};
        Ui(render::Renderer& renderer, Presentation& viewport, void* window, float scale);
        Ui(const Ui&)            = delete;
        Ui& operator=(const Ui&) = delete;
        ~Ui();
        void draw(Document& project, const node::Evaluation* evaluated, float scale, bool paused, const ViewportStatistics& statistics, double timeline_time, const std::string& error, std::string_view project_name);
    };
}
