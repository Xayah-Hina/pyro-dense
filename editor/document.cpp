/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "graph/graph.hpp"
module editor.document;
import std;
import headless.scene_file;
namespace editor {
    void Document::remember(std::optional<node::Change> impact, bool topology) {
        undo.push_back({graph, pending, impact, topology});
        if (undo.size() > 32) undo.erase(undo.begin());
        redo.clear();
        edit_key.clear();
        modified = true;
    }
    void Document::edit(std::string_view key, std::optional<node::Change> impact) {
        if (edit_key == key) return;
        remember(impact);
        edit_key = key;
    }
    void Document::finish_edit() { edit_key.clear(); }
    bool Document::restore(bool forward) {
        auto& from = forward ? redo : undo;
        auto& to   = forward ? undo : redo;
        if (from.empty()) return false;
        auto snapshot = std::move(from.back());
        from.pop_back();
        to.push_back({std::move(graph), std::move(pending), snapshot.impact, snapshot.topology});
        const auto& previous      = to.back().graph;
        graph                     = std::move(snapshot.graph);
        pending                   = std::move(snapshot.pending);
        graph.topology_revision   = previous.topology_revision;
        graph.simulation_revision = previous.simulation_revision;
        graph.volume_revision     = previous.volume_revision;
        graph.render_revision     = previous.render_revision;
        graph.reset_revision      = previous.reset_revision;
        if (snapshot.topology) ++graph.topology_revision;
        if (snapshot.impact) graph.touch(*snapshot.impact);
        edit_key.clear();
        modified = true;
        return true;
    }
    void Document::copy(std::span<const std::uint64_t> ids) {
        clipboard_nodes.clear();
        clipboard_links.clear();
        for (const auto& item : graph.nodes)
            if (std::ranges::find(ids, item.id) != ids.end()) clipboard_nodes.push_back(item);
        for (const auto& value : pending) {
            auto copied = std::ranges::find(clipboard_nodes, value.node_id, &node::Node::id);
            if (copied != clipboard_nodes.end()) copied->parameter(value.key).value = value.value;
        }
        for (const auto& link : graph.links)
            if (std::ranges::find(ids, link.source) != ids.end() && std::ranges::find(ids, link.target) != ids.end()) clipboard_links.push_back(link);
    }
    std::vector<std::uint64_t> Document::paste() {
        std::vector<std::uint64_t> ids;
        if (clipboard_nodes.empty()) return ids;
        remember(node::Change::simulation, true);
        for (const auto& item : clipboard_nodes) {
            auto duplicate = item;
            duplicate.id   = graph.next_id++;
            ids.push_back(duplicate.id);
            graph.nodes.push_back(std::move(duplicate));
        }
        for (auto link : clipboard_links) {
            link.source = ids[std::ranges::find(clipboard_nodes, link.source, &node::Node::id) - clipboard_nodes.begin()];
            link.target = ids[std::ranges::find(clipboard_nodes, link.target, &node::Node::id) - clipboard_nodes.begin()];
            graph.links.push_back(std::move(link));
        }
        ++graph.topology_revision;
        graph.touch(node::Change::simulation);
        return ids;
    }
    void Document::apply_pending() {
        if (pending.empty()) return;
        remember(node::Change::reset);
        for (const auto& value : pending) graph.nodes[graph.node_index(value.node_id)].parameter(value.key).value = value.value;
        pending.clear();
        graph.touch(node::Change::reset);
    }
    void Document::cancel_pending() {
        if (pending.empty()) return;
        remember(std::nullopt);
        pending.clear();
    }
    void Document::save(const std::filesystem::path& destination) {
        auto document = graph;
        for (const auto& value : pending) document.nodes[document.node_index(value.node_id)].parameter(value.key).value = value.value;
        node::SceneFile::save(document, destination);
        path     = destination;
        modified = false;
    }
}
