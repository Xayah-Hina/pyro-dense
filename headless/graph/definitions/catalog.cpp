/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include "graph/graph.hpp"
#include <algorithm>

namespace node {
    void NodeDefaults::add_curve(std::string name, double first, double last, int interpolation) {
        auto& curve = curves.emplace_back(Curve{std::move(name), {{{interpolation, {}}, {interpolation, {}}, 2, first, 0}, {{interpolation, {}}, {interpolation, {}}, 2, last, 1}}});
        curve.update_handles();
    }
    void NodeDefaults::add(std::string_view key, Value value) { parameters.push_back({std::string(key), std::move(value), {}}); }
    void NodeDefaults::append(std::span<const std::pair<std::string_view, Value>> values) {
        for (const auto& [key, value] : values) add(key, value);
    }

    std::span<const Definition> Definition::all() {
        static const auto nodes = [] {
            std::vector<Definition> result;
            for (auto family : {shapes, particles, sources, forces, simulation, signals, rendering}) result.insert(result.end(), family.begin(), family.end());
            std::ranges::sort(result, {}, &Definition::kind);
            return result;
        }();
        return nodes;
    }
    const Definition& Definition::for_kind(Kind kind) { return Definition::all()[static_cast<std::size_t>(kind)]; }
    ParameterLayout Definition::parameter_layout(const Node& item, std::string_view key) {
        const auto& definition   = for_kind(item.kind);
        const auto field         = std::ranges::find(definition.fields, key, &ParameterSpec::key);
        ParameterLayout declared = field == definition.fields.end() ? ParameterLayout{} : field->layout;
        if (declared.label.empty()) {
            if (key == "shape_active") declared = {"Shape Activity", "Main", {}, {}, 1, Widget::toggle};
            else if (item.kind != Kind::shape_noise) {
                if (key == "position") declared = {"Position", "Transform", {}, "m"};
                else if (key == "rotation") declared = {"Rotation", "Transform", {}, "deg"};
                else if (key == "scale") declared = {"Scale", "Transform"};
            }
        }
        return definition.layout(item, key, declared);
    }
    ParameterLayout Definition::curve_layout(const Node& item, std::size_t index) {
        const auto& definition = for_kind(item.kind);
        return definition.curve ? definition.curve(item, index) : ParameterLayout{};
    }
    const NodeDefaults& Definition::defaults(Kind kind) {
        static const auto sets = [] {
            std::vector<NodeDefaults> result(all().size());
            for (const auto& definition : all()) {
                auto& set = result[static_cast<std::size_t>(definition.kind)];
                definition.populate(definition.kind, set);
                for (std::size_t slot = 0; slot < set.parameters.size(); ++slot) {
                    auto& parameter = set.parameters[slot];
                    set.slots.emplace(parameter.key, slot);
                    auto field = std::ranges::find(definition.fields, parameter.key, &ParameterSpec::key);
                    if (field == definition.fields.end() || !field->range) continue;
                    parameter.bounds      = {field->range->minimum, field->range->maximum};
                    parameter.exponent    = field->range->exponent;
                    parameter.choices     = field->range->choices;
                    parameter.modulatable = !std::holds_alternative<std::string>(parameter.value) && parameter_change(definition.kind, parameter.key) != Change::reset;
                }
            }
            return result;
        }();
        return sets[static_cast<std::size_t>(kind)];
    }
    Change Definition::parameter_change(Kind kind, std::string_view key) {
        const auto& definition = for_kind(kind);
        if (key.empty() && kind == Kind::output) return Change::simulation;
        if (key.empty() && kind == Kind::shading) return Change::volume;
        auto field = std::ranges::find(definition.fields, key, &ParameterSpec::key);
        return field != definition.fields.end() && field->impact ? *field->impact : definition.impact;
    }
    bool Definition::accepts_input(Kind source, std::size_t output, Kind target, Port port, std::string_view key) {
        auto payload = Definition::for_kind(source).outputs[output].payload;
        if (!key.empty()) return payload == Payload::signal || payload == Payload::color || (payload == Payload::gradient && target == Kind::emitter_particles && key == "particles_initial_color");
        const auto& inputs = Definition::for_kind(target).inputs;
        auto input         = std::ranges::find(inputs, port, &PortDefinition::port);
        return input != inputs.end() && input->payload == payload && !(target == Kind::emitter_particles && port == Port::first && source != Kind::shape);
    }
}
