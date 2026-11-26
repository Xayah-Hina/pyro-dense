/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
export module editor.curve_editor;
import std;
import editor.document;
export namespace editor {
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
        void draw(node::Curve& curve, Document& project, float dpi, const char* label, bool normalized = default_curve_view_normalized, node::Change impact = node::Change::simulation, std::string_view identity = {}, double cursor = -1);
    };
}
