module;
#include <graph.cuh>
#include <imgui.h>
export module editor.nodes;
import std;
export namespace editor {
    struct PendingParameter {
        std::uint64_t node_id{};
        std::string key;
        node::Value value;
    };
    struct NodeEditor {
        std::vector<std::uint64_t> selection;
        std::vector<node::Graph> undo;
        std::vector<node::Graph> redo;
        std::vector<PendingParameter> pending;
        ImVec2 pan{};
        float zoom{1};
        float workspace_fraction{.37f};
        float drawer_fraction{.43f};
        std::array<float, 4> viewport{};
        std::array<float, 4> drawer{};
        std::uint64_t inspected_id{};
        int details_tab{};
        bool drawer_open{};
        bool frame_requested{true};
        std::uint64_t connecting{};
        std::size_t connecting_output{};
        std::uint64_t drag_candidate{};
        std::size_t selected_link{std::numeric_limits<std::size_t>::max()};
        bool dragging{};
        bool editing_parameter{};
        bool new_requested{};
        bool open_requested{};
        bool save_requested{};
        bool reset_requested{};
        bool step_requested{};
        bool modified{};
        std::string error;
        std::string selected_curve;
        int selected_curve_key{-1};
        int selected_curve_handle{};
        bool dragging_curve{};
        bool editing_curve{};
        std::array<double, 4> curve_view{0, -.1, 1, 1.1};
        std::array<char, 512> asset_input{};
        std::array<char, 96> node_search{};
        std::array<char, 96> parameter_search{};
        ImVec2 creation_position{};

        void remember(const node::Graph& graph);
        void draw(node::Graph& graph, float dpi, bool paused, const std::string& execution_error);
    };
    ImU32 node_color(node::Payload type);
}
