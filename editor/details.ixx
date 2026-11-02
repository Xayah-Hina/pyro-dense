module;
#include <graph.cuh>
export module editor.details;
import editor.nodes;
export namespace editor {
    void draw_details(node::Graph& graph, NodeEditor& editor, float dpi, double time);
}
