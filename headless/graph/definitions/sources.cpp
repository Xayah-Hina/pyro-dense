/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph/graph.hpp"
#include "physics_bindings.hpp"
#include <scene.cuh>

namespace node {
    constexpr std::pair<std::string_view, Value> default_volume_emitter_parameters[]{
        {"temperature_emission_type", 3},
        {"fuel_emission_type", 1},
        {"smoke_emission_type", 1},
        {"burst_duration", .5},
        {"burst_interval", 0.0},
    };

    constexpr std::pair<std::string_view, Value> default_collider_parameters[]{
        {"mode", 0},
        {"collider_active", true},
        {"ignore_collisions", false},
        {"velocity_transfer", 100.0},
    };
    constexpr std::pair<std::string_view, Value> default_emitter_render_parameters[]{
        {"emitter_emit_light", false},
        {"emitter_emissive_intensity", 100.0},
    };

    constexpr std::pair<std::string_view, Value> default_collider_render_parameters[]{
        {"show_collider", true},
        {"shadow_caster", true},
        {"collider_emit_light", false},
        {"collider_albedo", std::array<double, 3>{.05, .05, .05}},
        {"collider_emissive", std::array<double, 3>{1, 1, 1}},
        {"collider_emissive_intensity", 100.0},
    };

    constexpr OutputDefinition emitter_outputs[]{
        {"Emitter", Payload::emitter},
    };
    constexpr PortDefinition emitter_inputs[]{
        {Port::shapes, "Shapes", Payload::shape, true, true},
        {Port::forces, "Forces", Payload::force, true},
    };
    constexpr ParameterSpec emitter_fields[]{
        {"burst_duration", ParameterRange{0.0, 10.0, 1, 0u}},
        {"burst_interval", ParameterRange{0.0, 10.0, 1, 0u}},
        {"divergence_rate", ParameterRange{-1000.0, 1000.0, 1, 0u}},
        {"divergence_rnd_intensity", ParameterRange{0.0, 100.0, 1, 0u}},
        {"divergence_rnd_scale", ParameterRange{0.0, 1.0, 1, 0u}},
        {"divergence_rnd_seed", ParameterRange{0.0, 65536.0, 1, 0u}},
        {"divergence_rnd_speed", ParameterRange{0.0, 20.0, 1, 0u}},
        {"emission_smoothness", ParameterRange{0.0, 100.0, 1, 0u}},
        {"emit_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"emitter_albedo", ParameterRange{0.0, 1.0, 1, 0u}, {}, Change::rendering},
        {"emitter_emissive", ParameterRange{0.0, 1.0, 1, 0u}, {}, Change::rendering},
        {"fuel_emission_type", ParameterRange{0.0, 0.0, 1, 4u}},
        {"fuel_max", ParameterRange{0.0, 200.0, 1, 0u}},
        {"fuel_rate", ParameterRange{0.0, 1500.0, 1, 0u}},
        {"fuel_strength", ParameterRange{0.0, 120.0, 1, 0u}},
        {"position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"smoke_emission_type", ParameterRange{0.0, 0.0, 1, 4u}},
        {"smoke_max", ParameterRange{0.0, 1000.0, 1, 0u}},
        {"smoke_primary_color", ParameterRange{0.0, 1.0, 1, 0u}},
        {"smoke_rate", ParameterRange{0.0, 1500.0, 1, 0u}},
        {"smoke_strength", ParameterRange{0.0, 120.0, 1, 0u}},
        {"temperature_emission_type", ParameterRange{0.0, 0.0, 1, 4u}},
        {"temperature_max", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"temperature_rate", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"temperature_strength", ParameterRange{0.0, 10000.0, 1, 0u}},
        {"velocity_transfer", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"flags", {}, {}, Change::rendering},
        {"emitter_emit_light", {}, {}, Change::rendering},
        {"emitter_emissive_intensity", {}, {}, Change::rendering},
    };

    constexpr OutputDefinition collider_outputs[]{
        {"Collider", Payload::collider},
    };
    constexpr PortDefinition collider_inputs[]{
        {Port::shapes, "Shapes", Payload::shape, true, true},
    };
    constexpr ParameterSpec collider_fields[]{
        {"collider_active", ParameterRange{0.0, 0.0, 1, 0u}},
        {"ignore_collisions", ParameterRange{0.0, 0.0, 1, 0u}},
        {"position", ParameterRange{-50.0, 50.0, 1, 0u}},
        {"rotation", ParameterRange{-360.0, 360.0, 1, 0u}},
        {"velocity_transfer", ParameterRange{-200.0, 200.0, 1, 0u}},
        {"mode", ParameterRange{0.0, 0.0, 1, 3u}},
        {"show_collider", {}, {}, Change::rendering},
        {"shadow_caster", {}, {}, Change::rendering},
        {"collider_albedo", {}, {}, Change::rendering},
        {"collider_emissive", {}, {}, Change::rendering},
        {"collider_emissive_intensity", {}, {}, Change::rendering},
        {"collider_emit_light", {}, {}, Change::rendering},
    };

    struct SourceNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, ParameterSet& set) {
            if (kind == Kind::emitter) {
                pyro::Emitter value{
                    .emit_pulse_cycle    = 1.f,
                    .fuel_max            = 100000.f,
                    .smoke_max           = 100000.f,
                    .temperature_max     = 6000.f,
                    .smoke_rate          = 1.f,
                    .emit_active         = 1.f,
                    .emit_pulse_active   = 1.f,
                    .emission_smoothness = 50.f,
                };
                PhysicsBindings::bind_parameters(value, [&](std::string_view key, const auto& field) {
                    Value output = PhysicsBindings::native_value(field);
                    if (key.ends_with("_tightness") || key == "emit_pulse_cycle" || key == "emit_pulse_active") return;
                    if constexpr (std::is_same_v<std::decay_t<decltype(field)>, float>) {
                        if (key == "emit_active") output = field != 0;
                        else {
                            double multiplier = key == "velocity_transfer" ? 20.0 : key.starts_with("fuel_") || key.starts_with("smoke_") || key == "divergence_rate" || key == "divergence_rnd_intensity" ? 100.0 : 1.0;
                            output            = static_cast<double>(field) * multiplier;
                        }
                    }
                    if constexpr (std::is_arithmetic_v<std::decay_t<decltype(field)>>)
                        if (key == "divergence_rnd_seed") output = static_cast<double>(field);
                    set.add(key, std::move(output));
                });
                set.add("emitter_albedo", std::array<float, 3>{});
                set.add("emitter_emissive", std::array<float, 3>{});
                set.add("flags", 3u);
                set.append(default_volume_emitter_parameters);
            } else set.append(default_collider_parameters);
            set.add("position", std::array<double, 3>{});
            set.add("rotation", std::array<double, 3>{});
            if (kind == Kind::emitter) set.append(default_emitter_render_parameters);
            else set.append(default_collider_render_parameters);
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (!declared.label.empty()) return declared;
            if (key == "emitter_emit_light" || key == "collider_emit_light") return {"Emit light", "Surface", {}, {}, 1, Widget::toggle};
            if (key == "emitter_emissive_intensity" || key == "collider_emissive_intensity") return {"Emission intensity", "Surface", {}, {}, 1, Widget::number};
            if (key == "collider_albedo") return {"Albedo", "Surface", {}, {}, 1, Widget::color};
            if (key == "collider_emissive") return {"Emission color", "Surface", {}, {}, 1, Widget::color};
            if (key == "show_collider") return {"Show collider", "Surface", {}, {}, 1, Widget::toggle};
            if (key == "shadow_caster") return {"Cast shadows", "Surface", {}, {}, 1, Widget::toggle};
            if (item.kind == Kind::collider && key == "mode") return {"Mode", "General", "Volume and Particles|Volume|Particles", {}, 1, Widget::choice};
            if (key == "emit_active") return {"Emitter activity", "Activity", {}, {}, 1, Widget::toggle};
            if (key == "collider_active") return {"Collider activity", "General", {}, {}, 1, Widget::toggle};
            if (key == "ignore_collisions") return {"Ignore collisions", "General", {}, {}, 1, Widget::toggle};
            if (key == "burst_duration") return {"Duration of burst", "Activity", {}, "s"};
            if (key == "burst_interval") return {"Burst interval", "Activity", {}, "s"};
            if (item.kind == Kind::emitter) {
                constexpr std::string_view channels[]{"temperature", "fuel", "smoke"};
                constexpr std::string_view methods[]{"Temperature emission type", "Fuel emission type", "Smoke emission type"};
                for (int c = 0; c < 3; ++c) {
                    std::string prefix(channels[c]);
                    if (key == prefix + "_emission_type") return {methods[c], "Emission", "No Emission|Add|Add Clamped|Replace", {}, 1, Widget::choice};
                    int method = std::get<int>(item.parameter(prefix + "_emission_type").value);
                    if ((key == prefix + "_strength" && method != 3) || (key == prefix + "_rate" && method != 1 && method != 2) || (key == prefix + "_max" && method < 2)) return {};
                }
            }
            if (key == "divergence_rnd_intensity") return {"Pressure random intensity", "Pressure", {}, "%"};
            if (key == "divergence_rnd_scale") return {"Pressure random scale", "Pressure"};
            if (key == "divergence_rnd_seed") return {"Pressure random seed", "Pressure"};
            if (key == "divergence_rnd_speed") return {"Pressure random speed", "Pressure"};
            if (key == "smoke_strength") return {"Smoke", "Emission", {}, "%"};
            if (key == "fuel_strength") return {"Fuel", "Emission", {}, "%"};
            if (key == "temperature_strength") return {"Temperature", "Emission", {}, "K"};
            if (key == "temperature_rate") return {"Temperature rate", "Emission", {}, "K/s"};
            if (key == "smoke_rate") return {"Smoke Rate", "Emission", {}, "%/s"};
            if (key == "fuel_rate") return {"Fuel Rate", "Emission", {}, "%/s"};
            if (key == "smoke_max") return {"Max smoke", "Emission", {}, "%"};
            if (key == "fuel_max") return {"Max fuel", "Emission", {}, "%"};
            if (key == "temperature_max") return {"Max temperature", "Emission", {}, "K"};
            if (key == "smoke_tightness") return {"Smoke tightness", "Emission", {}, "%", 100};
            if (key == "fuel_tightness") return {"Fuel tightness", "Emission", {}, "%", 100};
            if (key == "temperature_tightness") return {"Temperature tightness", "Emission", {}, "%", 100};
            if (key == "velocity_transfer") return {"Velocity transfer", item.kind == Kind::emitter ? "Velocity" : "Physics", {}, "%"};
            if (key == "divergence_rate") return {"Additional pressure rate", "Pressure"};
            if (key == "emission_smoothness") return {"Emission gradient", "Emission"};
            if (key == "smoke_primary_color") return {"Smoke color", "Emission", {}, {}, 1, Widget::color};
            return {};
        }

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::emitter, "Emitter: Volume", "Emitter", emitter_outputs, emitter_inputs, emitter_fields, Change::simulation, populate, layout},
            {Kind::collider, "Collider", "Simulation", collider_outputs, collider_inputs, collider_fields, Change::simulation, populate, layout},
        };
    };
    constinit const std::span<const Definition> Definition::sources{SourceNodes::nodes};
}
