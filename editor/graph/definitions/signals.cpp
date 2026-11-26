/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "graph/graph.hpp"

namespace node {
    // ============================================================================
    // Color Defaults
    // ============================================================================
    constexpr std::array<double, 4> default_constant_color{1.0, 1.0, 1.0, 1.0};
    constexpr int default_gradient_color_space       = 1;
    constexpr double default_color_selector_position = 0.0;

    // ============================================================================
    // Modulator Defaults
    // ============================================================================
    constexpr std::pair<std::string_view, Value> default_constant_parameters[]{
        {"mode", 0},
        {"value", std::array<double, 3>{}},
        {"value_single", 0.0},
        {"value_unsigned_single", 50.0},
        {"value_checkbox", false},
    };

    constexpr std::pair<std::string_view, Value> default_combine_parameters[]{
        {"mode", 0},
        {"mix", 0.0},
    };

    constexpr std::pair<std::string_view, Value> default_adsr_parameters[]{
        {"active", false},
        {"base", std::array<double, 3>{}},
        {"amount", std::array<double, 3>{100, 100, 100}},
        {"attack", .1},
        {"decay", .1},
        {"sustain", .5},
        {"release", .1},
        {"slopes", std::array<double, 3>{}},
    };

    constexpr std::pair<std::string_view, Value> default_time_shift_parameters[]{
        {"offset", 0.0},
        {"scale", 100.0},
    };

    constexpr int default_oscillator_waveform = 1;

    constexpr std::pair<std::string_view, Value> default_oscillator_parameters[]{
        {"frequency", std::array<double, 3>{1, 1, 1}},
        {"phase", std::array<double, 3>{}},
        {"base", std::array<double, 3>{}},
        {"amount", std::array<double, 3>{100, 100, 100}},
        {"attenuation", 100.0},
    };

    constexpr int default_cycle_mode = 1;

    constexpr std::pair<std::string_view, Value> default_cycle_parameters[]{
        {"frequency", std::array<double, 3>{1, 1, 1}},
        {"phase", std::array<double, 3>{}},
    };

    constexpr std::array<double, 3> default_math_input{};
    constexpr std::string_view default_math_expression = "a";

    constexpr OutputDefinition constant_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr ParameterSpec constant_fields[]{
        {"mode", ParameterRange{0.0, 0.0, 1, 4u}, {"Mode", "Main", "Signed scalar|Unsigned scalar|Vector|Boolean", {}, 1, Widget::choice}},
        {"value", ParameterRange{-100.0, 100.0, 1, 0u}, {"Value", "Main", {}, "%"}},
        {"value_single", ParameterRange{-100.0, 100.0, 1, 0u}, {"Value", "Main", {}, "%"}},
        {"value_unsigned_single", ParameterRange{0.0, 100.0, 1, 0u}, {"Value", "Main", {}, "%"}},
        {"value_checkbox", ParameterRange{0.0, 0.0, 1, 0u}, {"Value", "Main", {}, {}, 1, Widget::toggle}},
    };

    constexpr OutputDefinition oscillator_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr ParameterSpec oscillator_fields[]{
        {"waveforms.0", ParameterRange{0, 0, 1, 9u}, {"Waveform X", "Waveform", "None|Sine|Sawtooth|Square|Smooth random|Random sawtooth|Random square|Random step|Custom curve", {}, 1, Widget::choice}},
        {"waveforms.1", ParameterRange{0, 0, 1, 9u}, {"Waveform Y", "Waveform", "None|Sine|Sawtooth|Square|Smooth random|Random sawtooth|Random square|Random step|Custom curve", {}, 1, Widget::choice}},
        {"waveforms.2", ParameterRange{0, 0, 1, 9u}, {"Waveform Z", "Waveform", "None|Sine|Sawtooth|Square|Smooth random|Random sawtooth|Random square|Random step|Custom curve", {}, 1, Widget::choice}},
        {"amount", ParameterRange{-100.0, 100.0, 1, 0u}, {"Amplitude", "Main", {}, "%"}},
        {"attenuation", ParameterRange{0.0, 100.0, 1, 0u}, {"Attenuation", "Main", {}, "%"}},
        {"base", ParameterRange{-100.0, 100.0, 1, 0u}},
        {"frequency", ParameterRange{0.001, 10.0, 2, 0u}},
        {"phase", ParameterRange{0.0, 360.0, 1, 0u}},
    };

    constexpr OutputDefinition math_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr ParameterSpec math_fields[]{
        {"ins.0", ParameterRange{-1.0, 1.0, 1, 0u}, {"Input A", "Inputs"}},
        {"ins.1", ParameterRange{-1.0, 1.0, 1, 0u}, {"Input B", "Inputs"}},
        {"ins.2", ParameterRange{-1.0, 1.0, 1, 0u}, {"Input C", "Inputs"}},
        {"expressions.0", ParameterRange{0.0, 0.0, 1, 0u}, {"Expression X", "Expressions"}},
        {"expressions.1", ParameterRange{0.0, 0.0, 1, 0u}, {"Expression Y", "Expressions"}},
        {"expressions.2", ParameterRange{0.0, 0.0, 1, 0u}, {"Expression Z", "Expressions"}},
    };

    constexpr OutputDefinition time_shift_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr PortDefinition time_shift_inputs[]{
        {Port::first, "Input", Payload::signal, true},
    };
    constexpr ParameterSpec time_shift_fields[]{
        {"scale", ParameterRange{0.0, 300.0, 2, 0u}, {"Time scale", "Main", {}, "%"}},
        {"offset", ParameterRange{-2.0, 2.0, 3, 0u}},
    };

    constexpr OutputDefinition cycle_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr ParameterSpec cycle_fields[]{
        {"modes.0", ParameterRange{0, 0, 1, 3u}, {"Cycle X", "Main", "Static|Forward|Reverse", {}, 1, Widget::choice}},
        {"modes.1", ParameterRange{0, 0, 1, 3u}, {"Cycle Y", "Main", "Static|Forward|Reverse", {}, 1, Widget::choice}},
        {"modes.2", ParameterRange{0, 0, 1, 3u}, {"Cycle Z", "Main", "Static|Forward|Reverse", {}, 1, Widget::choice}},
        {"frequency", ParameterRange{0.001, 10.0, 2, 0u}},
        {"phase", ParameterRange{0.0, 360.0, 1, 0u}},
    };

    constexpr OutputDefinition combine_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr PortDefinition combine_inputs[]{
        {Port::first, "A", Payload::signal, true},
        {Port::second, "B", Payload::signal, true},
    };
    constexpr ParameterSpec combine_fields[]{
        {"mode", ParameterRange{0.0, 0.0, 1, 3u}, {"Operation", "Main", "Add|Subtract|Multiply", {}, 1, Widget::choice}},
        {"mix", ParameterRange{-100.0, 100.0, 1, 0u}},
    };

    constexpr OutputDefinition adsr_outputs[]{
        {"Signal", Payload::signal},
    };
    constexpr ParameterSpec adsr_fields[]{
        {"active", ParameterRange{0.0, 0.0, 1, 0u}, {"Trigger", "Main", {}, {}, 1, Widget::toggle}},
        {"amount", ParameterRange{-100.0, 100.0, 1, 0u}, {"Amplitude", "Main", {}, "%"}},
        {"attack", ParameterRange{0.0, 4.0, 2, 0u}, {"Attack", "Envelope", {}, "s"}},
        {"decay", ParameterRange{0.0, 4.0, 2, 0u}, {"Decay", "Envelope", {}, "s"}},
        {"sustain", ParameterRange{0.0, 1.0, 1, 0u}, {"Sustain", "Envelope"}},
        {"release", ParameterRange{0.0, 4.0, 2, 0u}, {"Release", "Envelope", {}, "s"}},
        {"slopes", ParameterRange{-5.0, 5.0, 1, 0u}, {"Attack / decay / release slopes", "Envelope"}},
        {"base", ParameterRange{-100.0, 100.0, 1, 0u}},
    };

    constexpr OutputDefinition color_constant_outputs[]{
        {"Color", Payload::color},
    };
    constexpr ParameterSpec color_constant_fields[]{
        {"RGBA", ParameterRange{0.0, 1.0, 1, 0u}, {"Color", "Color", "", "", 1, Widget::color}},
    };

    constexpr OutputDefinition color_gradient_outputs[]{
        {"Color", Payload::gradient},
    };
    constexpr ParameterSpec color_gradient_fields[]{
        {"color_gradient.color_space", ParameterRange{0.0, 0.0, 1, 5u}, {"Interpolation", "Color", "RGB|Gamma RGB|HSV|Constant|CIELAB", "", 1, Widget::choice}},
    };

    constexpr OutputDefinition color_selector_outputs[]{
        {"Color", Payload::color},
    };
    constexpr PortDefinition color_selector_inputs[]{
        {Port::first, "Color gradient", Payload::gradient},
    };
    constexpr ParameterSpec color_selector_fields[]{
        {"position", ParameterRange{0.0, 100.0, 1, 0u}, {"Position", "Gradient", "", "%", 1, Widget::number}},
    };

    struct SignalNodes {
        // ============================================================================
        // Parameter Defaults
        // ============================================================================
        static void populate(Kind kind, ParameterSet& set) {
            switch (kind) {
            case Kind::color_constant: set.add("RGBA", default_constant_color); break;
            case Kind::color_gradient: set.add("color_gradient.color_space", default_gradient_color_space); break;
            case Kind::color_selector: set.add("position", default_color_selector_position); break;
            case Kind::constant: set.append(default_constant_parameters); break;
            case Kind::oscillator:
                for (int c = 0; c < 3; ++c) set.add("waveforms." + std::to_string(c), default_oscillator_waveform);
                set.append(default_oscillator_parameters);
                break;
            case Kind::cycle:
                for (int c = 0; c < 3; ++c) set.add("modes." + std::to_string(c), default_cycle_mode);
                set.append(default_cycle_parameters);
                break;
            case Kind::combine: set.append(default_combine_parameters); break;
            case Kind::adsr: set.append(default_adsr_parameters); break;
            case Kind::math:
                for (int c = 0; c < 3; ++c) set.add("ins." + std::to_string(c), default_math_input);
                for (int c = 0; c < 3; ++c) set.add("expressions." + std::to_string(c), std::string(default_math_expression));
                break;
            case Kind::time_shift: set.append(default_time_shift_parameters); break;
            default: std::unreachable();
            }
        }

        // ============================================================================
        // Inspector Layout
        // ============================================================================
        static ParameterLayout layout(const Node& item, std::string_view key, ParameterLayout declared) {
            if (item.kind == Kind::constant && key != "mode") {
                constexpr std::string_view values[]{"value_single", "value_unsigned_single", "value", "value_checkbox"};
                if (key != values[std::get<int>(item.parameter("mode").value)]) return {};
            }
            if (!declared.label.empty()) return declared;
            if (key == "frequency") return {"Frequency", "Main", {}, "Hz"};
            if (key == "base") return {"Base", "Main"};
            if (key == "phase") return {"Phase", "Main", {}, "deg"};
            if (key == "offset") return {"Offset", "Main", {}, "s"};
            if (key == "mix") return {"Mix", "Main", {}, "%"};
            return {};
        }
        static ParameterLayout curve(const Node& item, std::size_t) {
            bool custom = false;
            for (int channel = 0; channel < 3; ++channel) custom |= std::get<int>(item.parameter("waveforms." + std::to_string(channel)).value) == 8;
            return custom ? ParameterLayout{"Custom waveform", "Waveform"} : ParameterLayout{};
        }

        // ============================================================================
        // Node Definitions
        // ============================================================================
        static constexpr Definition nodes[]{
            {Kind::constant, "Mod: Constant", "Modulators", constant_outputs, {}, constant_fields, Change::simulation, populate, layout},
            {Kind::oscillator, "Mod: Oscillator", "Modulators", oscillator_outputs, {}, oscillator_fields, Change::simulation, populate, layout, curve},
            {Kind::math, "Mod: Math", "Modulators", math_outputs, {}, math_fields, Change::simulation, populate, layout},
            {Kind::time_shift, "Mod: Time Shift", "Modulators", time_shift_outputs, time_shift_inputs, time_shift_fields, Change::simulation, populate, layout},
            {Kind::cycle, "Mod: Cycle", "Modulators", cycle_outputs, {}, cycle_fields, Change::simulation, populate, layout},
            {Kind::combine, "Mod: Combine", "Modulators", combine_outputs, combine_inputs, combine_fields, Change::simulation, populate, layout},
            {Kind::adsr, "Mod: ADSR", "Modulators", adsr_outputs, {}, adsr_fields, Change::simulation, populate, layout},
            {Kind::color_constant, "Color: Constant", "Color", color_constant_outputs, {}, color_constant_fields, Change::simulation, populate, layout},
            {Kind::color_gradient, "Color: Gradient", "Color", color_gradient_outputs, {}, color_gradient_fields, Change::simulation, populate, layout},
            {Kind::color_selector, "Color Selector", "Color", color_selector_outputs, color_selector_inputs, color_selector_fields, Change::simulation, populate, layout},
        };
    };
    constinit const std::span<const Definition> Definition::signals{SignalNodes::nodes};
}
