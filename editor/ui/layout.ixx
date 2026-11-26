/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

export module editor.layout;
import std;
export namespace editor {
    inline constexpr float default_workspace_fraction = .38f;
    inline constexpr float default_graph_fraction     = .60f;

    struct Rectangle {
        float x{}, y{}, width{}, height{};
        bool operator==(const Rectangle&) const = default;
        bool contains(float px, float py) const { return px >= x && py >= y && px < x + width && py < y + height; }
    };
    struct Layout {
        static constexpr float drag_height = 40;
        float workspace_fraction{default_workspace_fraction};
        float graph_fraction{default_graph_fraction};
        Rectangle drag_area, viewport, nodes, details, vertical_split, horizontal_split;
        void update(float width, float height, float dpi) {
            float hit_width    = std::round(24 * dpi);
            float workspace    = std::round(std::clamp(width * workspace_fraction, 420 * dpi, width * .56f));
            workspace_fraction = workspace / width;
            float left         = width - workspace;
            float graph_height = std::round(height * graph_fraction);
            drag_area          = {0, 0, width, drag_height * dpi};
            viewport           = {0, 0, left, height};
            vertical_split     = {left - hit_width * .5f, 0, hit_width, height};
            nodes              = {left, 0, workspace, graph_height};
            horizontal_split   = {left, graph_height - hit_width * .5f, workspace, hit_width};
            details            = {left, graph_height, workspace, height - graph_height};
        }
    };
}
