/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "graph/graph.hpp"
export module editor.document;
import std;
export namespace editor {
    struct PendingParameter {
        std::uint64_t node_id{};
        std::string key;
        node::Value value;
    };
    struct EditSnapshot {
        node::Graph graph;
        std::vector<PendingParameter> pending;
        std::optional<node::Change> impact;
        bool topology{};
    };
    struct Document {
        node::Graph graph;
        std::filesystem::path path;
        std::vector<EditSnapshot> undo;
        std::vector<EditSnapshot> redo;
        std::vector<PendingParameter> pending;
        std::vector<node::Node> clipboard_nodes;
        std::vector<node::Link> clipboard_links;
        std::string edit_key;
        bool modified{};
        void create();
        void open(const std::filesystem::path& source);
        void remember(std::optional<node::Change> impact = node::Change::simulation, bool topology = false);
        void edit(std::string_view key, std::optional<node::Change> impact = node::Change::simulation);
        void finish_edit();
        bool restore(bool forward);
        void copy(std::span<const std::uint64_t> ids);
        std::vector<std::uint64_t> paste();
        void apply_pending();
        void cancel_pending();
        void save(const std::filesystem::path& destination);

    private:
        void replace(node::Graph next, std::filesystem::path source);
    };
}
