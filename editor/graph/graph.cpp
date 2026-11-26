/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph.hpp"
#include <algorithm>
#include <cmath>
#include <limits>
#include <stdexcept>

namespace node {
    namespace {
        // ============================================================================
        // Curve and Gradient Defaults
        // ============================================================================
        constexpr std::array<GradientStop, 2> default_gradient_stops{{
            {{0, 0, 0, 1}, 0},
            {{1, 1, 1, 1}, 1},
        }};
        constexpr CurveKey default_rising_curve_keys[]{
            {{2, {}}, {2, {}}, default_curve_handle_mode, 0, 0},
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 1},
        };
        constexpr CurveKey default_flat_curve_keys[]{
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 0},
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 1},
        };
        constexpr CurveKey default_falling_curve_keys[]{
            {{2, {}}, {2, {}}, default_curve_handle_mode, 1, 0},
            {{2, {}}, {2, {}}, default_curve_handle_mode, 0, 1},
        };
        constexpr CurveKey default_waveform_curve_keys[]{
            {{3, {}}, {3, {}}, default_curve_handle_mode, 0, 0},
            {{3, {}}, {3, {}}, default_curve_handle_mode, 1, 1},
        };

        constexpr std::string_view default_shape_particle_curves[]{"size", "advection", "tightness", "drag", "chaos"};
        constexpr std::pair<std::string_view, std::span<const CurveKey>> default_particle_emitter_curves[]{
            {"size", default_flat_curve_keys},
            {"temperature", default_rising_curve_keys},
            {"temperature_fade", default_falling_curve_keys},
            {"smoke_fade", default_falling_curve_keys},
            {"fuel_fade", default_falling_curve_keys},
            {"flames_fade", default_falling_curve_keys},
            {"velocity_fade", default_falling_curve_keys},
        };
        constexpr std::string_view default_output_modulation_curves[]{"per_octave", "source", "mask"};
        constexpr std::string_view default_oscillator_curve_name = "custom_waveform";
        constexpr std::string_view default_burst_curve_name      = "growth";

    }
    std::array<double, 4> Parameter::components(const Value& value) {
        return std::visit(
            [](const auto& item) {
                std::array<double, 4> result{};
                if constexpr (std::is_same_v<std::decay_t<decltype(item)>, std::string>) throw std::runtime_error("An expression has no numeric components");
                else if constexpr (std::is_arithmetic_v<std::decay_t<decltype(item)>>) result.fill(static_cast<double>(item));
                else
                    for (std::size_t i = 0; i < item.size(); ++i) result[i] = item[i];
                return result;
            },
            value);
    }
    Value Parameter::from_components(const Value& original, const std::array<double, 4>& values) {
        return std::visit(
            [&](const auto& item) -> Value {
                std::decay_t<decltype(item)> result{};
                if constexpr (std::is_same_v<decltype(result), std::string>) throw std::runtime_error("An expression cannot be driven by a numeric modulator");
                else if constexpr (std::is_arithmetic_v<decltype(result)>) result = static_cast<decltype(result)>(values[0]);
                else
                    for (std::size_t i = 0; i < result.size(); ++i) result[i] = static_cast<typename decltype(result)::value_type>(values[i]);
                return result;
            },
            original);
    }
    double Parameter::from_normalized(double normalized) const {
        normalized = std::clamp(normalized, 0.0, 1.0);
        if (choices) return static_cast<double>(std::clamp(static_cast<int>(static_cast<double>(choices) * (1.0 - normalized)), 0, static_cast<int>(choices) - 1));
        if (std::holds_alternative<bool>(value)) return normalized >= .5 ? 1.0 : 0.0;
        const double power = exponent == 0.0 ? 1.0 : exponent;
        if (bounds[0] >= 0.0) {
            double fraction = std::pow(normalized, power);
            return bounds[0] * (1.0 - fraction) + bounds[1] * fraction;
        }
        double zero = -bounds[0] / (bounds[1] - bounds[0]);
        if (normalized < zero) return bounds[0] * std::pow(1.0 - normalized / zero, power);
        if (normalized == zero) return 0.0;
        return bounds[1] * std::pow((normalized - zero) / (1.0 - zero), power);
    }
    std::size_t Node::parameter_index(std::string_view key) const { return Definition::parameters(kind).slots.at(key); }
    Parameter& Node::parameter(std::string_view key) { return parameters[parameter_index(key)]; }
    const Parameter& Node::parameter(std::string_view key) const { return parameters[parameter_index(key)]; }
    std::size_t Graph::node_index(std::uint64_t id) const {
        auto found = std::ranges::find(this->nodes, id, &Node::id);
        if (found == this->nodes.end()) throw std::runtime_error("Node connection refers to a deleted node");
        return static_cast<std::size_t>(found - this->nodes.begin());
    }
    void Graph::touch(Change change) {
        if (change == Change::reset) ++this->reset_revision;
        if (change == Change::simulation || change == Change::reset) ++this->simulation_revision;
        if (change != Change::rendering) ++this->volume_revision;
        ++this->render_revision;
    }
    Node& Graph::add(Kind kind) {
        this->nodes.push_back({this->next_id++, kind, std::string(Definition::for_kind(kind).name), default_node_enabled, Definition::parameters(kind).defaults});
        if (kind == Kind::math)
            for (auto& p : this->nodes.back().parameters)
                if (p.key.starts_with("ins.")) p.exposed = true;
        auto& curves   = this->nodes.back().curves;
        auto add_curve = [&](std::string name, std::span<const CurveKey> keys) { curves.push_back({std::move(name), {keys.begin(), keys.end()}}); };
        if (kind == Kind::color_gradient) this->nodes.back().gradient.stops.assign(default_gradient_stops.begin(), default_gradient_stops.end());
        if (kind == Kind::shape_particles)
            for (auto name : default_shape_particle_curves) add_curve(std::string(name), default_rising_curve_keys);
        if (kind == Kind::emitter_particles)
            for (const auto& [name, keys] : default_particle_emitter_curves) add_curve(std::string(name), keys);
        if (kind == Kind::oscillator) add_curve(std::string(default_oscillator_curve_name), default_waveform_curve_keys);
        if (kind == Kind::shape_burst) add_curve(std::string(default_burst_curve_name), default_rising_curve_keys);
        if (kind == Kind::output)
            for (int slot = 0; slot < 4; ++slot)
                for (auto name : default_output_modulation_curves) add_curve("modulations." + std::to_string(slot) + "." + std::string(name), default_rising_curve_keys);
        for (auto& curve : curves) curve.update_handles();
        ++this->topology_revision;
        this->touch(Change::simulation);
        return this->nodes.back();
    }
    void Graph::erase(std::span<const std::uint64_t> ids) {
        std::erase_if(this->links, [&](const Link& link) { return std::ranges::find(ids, link.source) != ids.end() || std::ranges::find(ids, link.target) != ids.end(); });
        std::erase_if(this->nodes, [&](const Node& item) { return std::ranges::find(ids, item.id) != ids.end(); });
        ++this->topology_revision;
        this->touch(Change::simulation);
    }
    void Graph::connect(Link link) {
        auto source = this->node_index(link.source), target = this->node_index(link.target);
        const auto& input = Definition::for_kind(this->nodes[target].kind);
        bool multiple     = !link.parameter.empty();
        if (!link.parameter.empty()) {
            if (!Definition::accepts_input(this->nodes[source].kind, link.output, this->nodes[target].kind, link.port, link.parameter)) throw std::runtime_error("Incompatible parameter input");
            if (std::ranges::find(this->nodes[target].parameters, link.parameter, &Parameter::key) == this->nodes[target].parameters.end()) throw std::runtime_error("Unknown parameter pin");
            if (Definition::parameter_change(this->nodes[target].kind, link.parameter) == Change::reset) throw std::runtime_error("A resource setting cannot be animated");
        } else {
            auto pin = std::ranges::find(input.inputs, link.port, &PortDefinition::port);
            if (!Definition::accepts_input(this->nodes[source].kind, link.output, this->nodes[target].kind, link.port)) throw std::runtime_error("Incompatible node pins");
            multiple = pin->multiple;
        }
        std::vector<std::size_t> pending{target};
        std::vector<bool> visited(this->nodes.size());
        while (!pending.empty()) {
            auto index = pending.back();
            pending.pop_back();
            if (index == source) throw std::runtime_error("Node connections must be acyclic");
            if (visited[index]) continue;
            visited[index] = true;
            for (const auto& edge : this->links)
                if (edge.source == this->nodes[index].id) pending.push_back(this->node_index(edge.target));
        }
        if (!multiple) std::erase_if(this->links, [&](const Link& existing) { return existing.target == link.target && existing.parameter == link.parameter && (!link.parameter.empty() || existing.port == link.port); });
        if (!link.parameter.empty()) this->nodes[target].parameter(link.parameter).exposed = true;
        this->links.push_back(std::move(link));
        ++this->topology_revision;
        this->touch(Change::simulation);
    }
    void Graph::disconnect(std::size_t index) {
        this->links.erase(this->links.begin() + static_cast<std::ptrdiff_t>(index));
        ++this->topology_revision;
        this->touch(Change::simulation);
    }
    void Graph::apply_projection_preset(std::uint64_t id, int preset) {
        auto& item = this->nodes[this->node_index(id)];
        for (std::size_t field = 0; field < projection_parameters.size(); ++field) {
            auto& value = item.parameter(projection_parameters[field]).value;
            value       = Parameter::from_components(value, {projection_presets[preset][field], 0, 0, 0});
        }
        this->touch(Change::simulation);
    }

    Plan Graph::compile() const {
        std::vector<std::size_t> order;
        std::vector<Connection> connections;
        std::vector<std::vector<Connection>> incoming(nodes.size());
        std::vector<bool> simulation_nodes(this->nodes.size());
        constexpr auto no_simulation = std::numeric_limits<std::size_t>::max();
        std::size_t simulation       = no_simulation;
        for (const auto& edge : this->links) {
            auto source           = this->node_index(edge.source);
            auto target           = this->node_index(edge.target);
            bool is_parameter     = !edge.parameter.empty();
            std::size_t parameter = is_parameter ? nodes[target].parameter_index(edge.parameter) : 0;
            auto& edge_binding    = connections.emplace_back(source, target, edge.port, parameter, is_parameter, edge.output);
            incoming[target].push_back(edge_binding);
        }
        std::vector<unsigned char> state(this->nodes.size());
        std::vector<int> shape_depth(this->nodes.size());
        auto visit = [&](auto&& self, std::size_t index) -> void {
            if (state[index] == 1) throw std::runtime_error("Node graph contains a cycle");
            if (state[index] == 2) return;
            state[index]     = 1;
            const auto& item = this->nodes[index];
            for (const auto& edge : connections)
                if (edge.target == index && (item.enabled || item.kind == Kind::simulation || (item.kind == Kind::modifier && !edge.is_parameter && edge.port == Port::shapes) || (item.kind == Kind::blend && !edge.is_parameter && edge.port == Port::first))) self(self, edge.source);
            if (this->nodes[index].enabled)
                for (const auto& pin : Definition::for_kind(this->nodes[index].kind).inputs) {
                    if (pin.required && !std::ranges::any_of(connections, [&](const auto& edge) { return edge.target == index && !edge.is_parameter && edge.port == pin.port; })) throw std::runtime_error(this->nodes[index].name + ": connect " + std::string(pin.name));
                }
            if (item.kind == Kind::shape || item.kind == Kind::shape_noise || item.kind == Kind::shape_burst) shape_depth[index] = item.enabled ? 1 : 0;
            else if (item.kind == Kind::modifier || item.kind == Kind::blend || item.kind == Kind::shape_transform) {
                int first = 0, second = 0;
                for (const auto& edge : connections)
                    if (edge.target == index && !edge.is_parameter) {
                        if (edge.port == Port::first || edge.port == Port::shapes) {
                            if (item.kind == Kind::shape_transform) first = std::max(first, (first != 0) + shape_depth[edge.source]);
                            else first = shape_depth[edge.source];
                        } else if (edge.port == Port::second && item.enabled) second = shape_depth[edge.source];
                    }
                shape_depth[index] = first && second ? std::max(first, 1 + second) : std::max(first, second);
            }
            if (item.kind == Kind::emitter || item.kind == Kind::collider || (!Definition::for_kind(item.kind).outputs.empty() && Definition::for_kind(item.kind).outputs.front().payload == Payload::force) || item.kind == Kind::output) {
                bool first = true;
                for (const auto& edge : connections)
                    if (edge.target == index && !edge.is_parameter && edge.port == Port::shapes && shape_depth[edge.source]) {
                        int limit = item.kind == Kind::collider ? 8 : 2;
                        if (shape_depth[edge.source] + !first > limit) throw std::runtime_error(item.name + ": shape expression exceeds the shader's SDF stack");
                        first = false;
                    }
            }
            state[index] = 2;
            order.push_back(index);
        };
        visit(visit, this->node_index(this->output));
        for (auto index : order)
            if (this->nodes[index].kind == Kind::simulation) {
                if (simulation != no_simulation) throw std::runtime_error("The current renderer supports one active Simulation");
                simulation = index;
            }
        if (simulation == no_simulation) throw std::runtime_error("Connect a Simulation to the project output");
        auto mark = [&](auto&& self, std::size_t index) -> void {
            if (simulation_nodes[index]) return;
            simulation_nodes[index] = true;
            for (const auto& edge : connections)
                if (edge.target == index) self(self, edge.source);
        };
        mark(mark, simulation);
        for (const auto& edge : connections)
            if (this->nodes[edge.target].kind == Kind::output && !edge.is_parameter && edge.port == Port::shapes) mark(mark, edge.source);
        bool animated_simulation{};
        bool animated_rendering{};
        for (auto index : order) {
            const auto& item = this->nodes[index];
            bool animated    = std::ranges::any_of(item.parameters, [](const auto& value) { return !value.automation.empty(); });
            animated |= item.kind == Kind::oscillator || item.kind == Kind::cycle || item.kind == Kind::adsr || item.kind == Kind::math || item.kind == Kind::time_shift || item.kind == Kind::shape_burst || item.kind == Kind::shape_particles;
            if (animated && simulation_nodes[index]) animated_simulation = true;
            if (animated && !simulation_nodes[index]) animated_rendering = true;
        }
        animated_simulation |= std::ranges::any_of(this->nodes, [](const auto& item) { return item.kind == Kind::shape_particles; });
        const auto& sim = nodes[simulation];
        return {.order = std::move(order), .connections = std::move(connections), .incoming = std::move(incoming), .simulation_nodes = std::move(simulation_nodes), .simulation = simulation, .fps_slot = sim.parameter_index("simulation_fps"), .freeze_slot = sim.parameter_index("freeze"), .advection_offset_slot = sim.parameter_index("advection.advection_offset"), .topology_revision = topology_revision, .animated_simulation = animated_simulation, .animated_rendering = animated_rendering};
    }
}
