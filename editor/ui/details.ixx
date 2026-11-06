/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

module;
#include <graph.cuh>
#include <imgui.h>
export module editor.details;
import std;
import editor.nodes;
import editor.project;
import editor.layout;
export namespace editor {
    struct CurveEditor {
        std::uint64_t node_id{};
        std::string selected_curve;
        int selected_curve_key{-1};
        int selected_curve_handle{};
        bool dragging_curve{};
        bool editing_curve{};
        std::array<double, 4> curve_view{0, -.1, 1, 1.1};
        void draw(node::Curve& curve, Project& project, float dpi, const char* label, bool normalized = true, node::Change impact = node::Change::simulation, std::string_view identity = {}, double cursor = -1);
    };
    struct InspectorView {
        std::string group;
        std::string destination;
        float scroll{};
    };
    struct Inspector {
        std::uint64_t inspected_id{};
        std::unordered_map<std::uint64_t, InspectorView> views;
        std::optional<node::Kind> default_kind;
        std::unordered_map<std::string, node::Value> default_values;
        CurveEditor curve_editor;
        int gradient_stop{-1};
        bool dragging_gradient{};
        bool renaming{};
        bool rename_requested{};
        std::string automation_parameter;
        int automation_channel{};
        bool scrolling{};
        void draw(Project& project, NodeEditor& nodes, const node::Evaluation* evaluated, const Rectangle& rectangle, float dpi, ImFont* heading_font, double time);
    };
}
