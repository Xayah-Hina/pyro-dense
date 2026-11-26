/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
#include <imgui.h>
export module editor.inspector;
import std;
import editor.node_canvas;
import editor.document;
import editor.layout;
import editor.curve_editor;

export namespace editor {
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
        void draw(Document& project, NodeEditor& nodes, const node::Evaluation* evaluated, const Rectangle& rectangle, float dpi, ImFont* heading_font, double time);
    };
}
