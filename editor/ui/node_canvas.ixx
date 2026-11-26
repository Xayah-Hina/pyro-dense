/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
#include <imgui.h>
export module editor.node_canvas;
import std;
import editor.document;
import editor.layout;
export namespace editor {
    inline constexpr int default_node_zoom_level = 1;

    struct Arrangement {
        std::map<std::uint64_t, Rectangle> nodes;
        std::array<Rectangle, 6> sections{};
        std::uint64_t topology_revision{};
    };
    struct NodeEditor {
        std::vector<std::uint64_t> selection;
        ImVec2 pan{};
        int zoom_level{default_node_zoom_level};
        ImVec2 view_size{};
        float view_dpi{};
        bool focus_requested{true};
        bool reveal_requested{};
        std::optional<node::Link> connecting;
        std::optional<node::Link> creation_connection;
        ImVec2 creation_position{};
        std::vector<std::pair<node::Kind, node::Link>> node_choices;
        std::string_view node_category;
        std::string_view node_destination;
        std::optional<node::Kind> expanded_kind;
        std::size_t selected_link{std::numeric_limits<std::size_t>::max()};
        bool box_selecting{};
        ImVec2 selection_origin{};
        std::vector<std::uint64_t> selection_base;
        std::string error;
        Arrangement arrangement;

        void draw(Document& project, const Rectangle& rectangle, float dpi, ImFont* heading_font, const std::string& execution_error);

    private:
        static float node_height(const node::Node& item);
        static float input_offset(const node::Node& item, node::Port port, std::string_view key);
        void arrange(const node::Graph& graph);
    };
}
