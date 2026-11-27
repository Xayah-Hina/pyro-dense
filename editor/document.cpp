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
    void Document::create() {
        node::Graph initial;
        auto add_node = [&](node::Kind kind, std::initializer_list<std::pair<std::string_view, node::Value>> parameters) {
            auto& item = initial.add(kind);
            for (const auto& [key, value] : parameters) item.parameter(key).value = value;
            return item.id;
        };

        // ============================================================================
        // Smoke Source and Simulation
        // The sphere is centered on the bottom face of the domain. Smoke is added
        // continuously and temperature is maintained inside the source.
        // ============================================================================
        const auto sphere = add_node(node::Kind::shape, {{"sphere_radius", 2.0}});
        const auto emitter = add_node(node::Kind::emitter, {
            {"smoke_rate", 745.0},
            {"temperature_strength", 4100.0},
            {"fuel_emission_type", 0},
            {"emission_smoothness", 2.0},
            {"flags", 0u},
        });
        const auto simulation = add_node(node::Kind::simulation, {
            {"grid_size", std::array{128, 128, 192, 0}},
            {"voxel_size", 0.25},
            {"vorticity.vorticity", 12.0},
        });
        initial.connect({.source = sphere, .target = emitter, .port = node::Port::shapes});
        initial.connect({.source = emitter, .target = simulation, .port = node::Port::emitters});

        // ============================================================================
        // Lighting and Camera
        // ============================================================================
        const auto light = add_node(node::Kind::light, {
            {"light_azimuth", -75.0},
            {"light_elevation", 45.0},
            {"light_intensity", 3.0},
        });
        const auto shading = add_node(node::Kind::shading, {
            {"element_flames_level", false},
            {"color_single_smoke", std::array{0.72, 0.72, 0.72, 1.0}},
            {"adv_parameters.extinction_color", std::array{0.5, 0.5, 0.5}},
            {"adv_parameters.shadowing_scattering", 0.5},
        });
        const auto sky = add_node(node::Kind::skybox, {
            {"background_style", 1},
            {"background_color", std::array{0.06, 0.06, 0.06}},
        });
        const auto camera = add_node(node::Kind::camera, {{"target", std::array{0.f, 0.f, 20.f}}});
        const auto scene   = initial.add(node::Kind::scene).id;
        initial.output     = initial.add(node::Kind::render).id;
        initial.connect({.source = light, .target = shading, .port = node::Port::lights});
        initial.connect({.source = shading, .target = scene, .port = node::Port::shading});
        initial.connect({.source = sky, .target = scene, .port = node::Port::skybox});
        initial.connect({.source = simulation, .target = scene, .port = node::Port::simulation});
        initial.connect({.source = scene, .target = initial.output, .port = node::Port::scene});
        initial.connect({.source = camera, .target = initial.output, .port = node::Port::camera});
        replace(std::move(initial), {});
    }
    void Document::open(const std::filesystem::path& source) { replace(node::SceneFile::load(source), source); }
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
        if (pending.empty()) node::SceneFile::save(graph, destination);
        else {
            auto document = graph;
            for (const auto& value : pending) document.nodes[document.node_index(value.node_id)].parameter(value.key).value = value.value;
            node::SceneFile::save(document, destination);
        }
        path     = destination;
        modified = false;
    }
    void Document::replace(node::Graph next, std::filesystem::path source) {
        graph = std::move(next);
        path  = std::move(source);
        undo.clear();
        redo.clear();
        pending.clear();
        finish_edit();
        modified = false;
    }
}
