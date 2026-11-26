/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include <graph.cuh>
#include <imgui.h>
export module editor.details;
import std;
import editor.nodes;
import editor.project;
import editor.layout;
namespace editor {
    inline constexpr bool default_curve_view_normalized = true;
}

export namespace editor {
    inline constexpr std::array<double, 4> default_curve_view{0, -.1, 1, 1.1};

    struct CurveEditor {
        std::uint64_t node_id{};
        std::string selected_curve;
        int selected_curve_key{-1};
        int selected_curve_handle{};
        bool dragging_curve{};
        bool editing_curve{};
        std::array<double, 4> curve_view{default_curve_view};
        void draw(node::Curve& curve, Project& project, float dpi, const char* label, bool normalized = default_curve_view_normalized, node::Change impact = node::Change::simulation, std::string_view identity = {}, double cursor = -1);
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
