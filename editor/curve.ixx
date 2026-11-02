module;
#include <graph.cuh>
export module editor.curve;
import std;
import editor.nodes;
export namespace editor {
    void draw_curve(node::Curve& curve, node::Graph& graph, NodeEditor& state, float dpi, const char* label);
}
