/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include "evaluation.hpp"
#include <algorithm>
#include <cmath>
#include <numbers>
#include <stdexcept>

namespace node {
    void Node::evaluate_shading(std::span<Value> values) const {
        auto read = [&](std::string_view key) -> Value& { return values[&this->parameter(key) - this->parameters.data()]; };
        if (std::get<bool>(read("adv_mode"))) return;
        double sharpness                                   = std::max(0.0, 1.0 - std::get<double>(read("master_shadowing_sharpness")) * .01);
        double ao                                          = std::get<double>(read("master_ao")) * .01;
        read("adv_parameters.shadowing_intensity")         = std::get<double>(read("master_shadowing_intensity"));
        read("adv_parameters.shapes_shadowing_intensity")  = 100.0;
        read("adv_parameters.shadowing_scattering")        = sharpness * 2.5;
        read("adv_parameters.max_shadow_density")          = std::get<double>(read("master_smoke_thickness")) * .005 + .01;
        read("adv_parameters.extinction_color")            = std::get<std::array<double, 3>>(read("master_extinction_color"));
        read("adv_parameters.scattering_tinting")          = std::get<std::array<double, 3>>(read("master_extinction_color"));
        read("adv_parameters.ao_extinction")               = std::get<std::array<double, 3>>(read("master_extinction_color"));
        read("adv_parameters.mopf_attenuation")            = 95.0;
        read("adv_parameters.mopf_contribution")           = 85.0;
        read("adv_parameters.mopf_phase_attenuation")      = 10.0;
        read("adv_parameters.mopf_octaves")                = 15.0;
        read("adv_parameters.mopf_phase_excentricity")     = std::get<double>(read("master_lighting_anisotropy"));
        read("adv_parameters.scattering_intensity")        = 150.0;
        read("adv_parameters.scattering_intensity_shapes") = 100.0;
        read("adv_parameters.scattering_intensity_ground") = 25.0;
        read("adv_parameters.scattering_attenuation")      = 0.0;
        read("adv_parameters.powder_intensity")            = 0.0;
        read("adv_parameters.ao_active")                   = ao > 0;
        read("adv_parameters.ao_intensity")                = ao * 100;
        read("adv_parameters.ao_intensity_dl")             = 100.0;
        read("adv_parameters.ao_intensity_em")             = 100.0;
        read("adv_parameters.ao_max_attenuation_dl")       = 35 + 60 * ao * ao;
        read("adv_parameters.ao_max_attenuation_em")       = 35 + 60 * ao * ao;
        read("adv_parameters.ao_radius")                   = 1.0;
    }
    void Node::evaluate_combustion(std::span<Value> values) const {
        auto read = [&](std::string_view key) -> Value& { return values[&this->parameter(key) - this->parameters.data()]; };
        if (std::get<bool>(read("adv_mode"))) return;
        double smoke                                   = std::get<double>(read("master_smoke")) * .01;
        double flame                                   = std::get<double>(read("master_flame")) * .01;
        double expansion                               = std::get<double>(read("master_expansion")) * .01;
        read("source.fuel_oif")                        = flame * 100.0;
        read("source.combustion_ignition_temperature") = 2600.0;
        read("source.combustion_temperature_gain")     = 12000.0 * flame;
        read("source.combustion_flames_gain")          = 100.0;
        read("source.combustion_fuel_loss")            = (60.0 - flame * 20.0) - flame * 20.0;
        read("source.combustion_gas_release")          = expansion * 300.0;
        read("source.extinction_smoke_temperature")    = 2160.0;
        read("source.extinction_flames_loss")          = 100.0;
        read("source.extinction_smoke_gain")           = smoke * 100.0;
        read("source.combustion_prog_combustion")      = 50.0;
        read("source.combustion_prog_extinction")      = 50.0;
        read("source.flames_oxygen_weight")            = 100.0;
    }
    namespace {
        struct EvaluationContext {
            const Graph& graph;
            const Plan& plan;
            double time;
            Evaluation& result;
            std::vector<std::vector<unsigned char>> ready;
            EvaluationContext(const Graph& graph, const Plan& plan, double time, Evaluation& result)
                : graph(graph),
                  plan(plan),
                  time(time),
                  result(result),
                  ready(graph.nodes.size()) {
                result.signals.clear();
                for (std::size_t index = 0; index < graph.nodes.size(); ++index) ready[index].resize(graph.nodes[index].parameters.size(), 1);
                for (const auto& edge : plan.connections)
                    if (edge.is_parameter) ready[edge.target][edge.parameter] = 0;
            }
            Value sample_parameter(const Parameter& item, double sample_time, const Value& current) {
                auto output = Parameter::components(current);
                for (std::size_t c = 0; c < item.automation.size(); ++c) {
                    const auto& curve = item.automation[c];
                    if (curve.keys.empty()) continue;
                    output[c] = item.from_normalized(curve.sample(sample_time, curve.repeat));
                }
                return Parameter::from_components(current, output);
            }
            Value value_at(std::size_t index, std::size_t parameter_index, double) {
                if (ready[index][parameter_index]) return result.parameters[index][parameter_index];
                const auto& original = graph.nodes[index].parameters[parameter_index];
                std::array<double, 3> sum{};
                bool driven = false;
                for (const auto& edge : plan.incoming[index])
                    if (edge.is_parameter && edge.parameter == parameter_index && graph.nodes[edge.source].enabled) {
                        for (std::size_t p = 0; p < graph.nodes[edge.source].parameters.size(); ++p) value_at(edge.source, p, time);
                        auto payload = Definition::for_kind(graph.nodes[edge.source].kind).outputs[edge.output].payload;
                        if (payload == Payload::gradient) continue;
                        if (payload == Payload::color) {
                            auto color                                = color_at(edge.source);
                            result.parameters[index][parameter_index] = Parameter::from_components(original.value, color);
                            ready[index][parameter_index]             = 1;
                            return result.parameters[index][parameter_index];
                        }
                        auto cached = std::ranges::find(result.signals, edge.source, &SignalSample::index);
                        std::array<double, 3> signal;
                        if (cached == result.signals.end()) {
                            signal = signal_at(edge.source, time);
                            result.signals.push_back({edge.source, signal});
                        } else signal = cached->value;
                        for (int c = 0; c < 3; ++c) sum[c] += signal[c];
                        driven = true;
                    }
                Value value = result.parameters[index][parameter_index];
                if (driven) {
                    std::array<double, 4> output{};
                    for (int c = 0; c < 3; ++c) {
                        double normalized = (sum[c] + 1.0) * .5;
                        auto bounds       = original.modulation_bounds[c];
                        output[c]         = original.from_normalized((bounds[1] - bounds[0]) * normalized + bounds[0]);
                    }
                    value = Parameter::from_components(original.value, output);
                }
                ready[index][parameter_index]             = 1;
                result.parameters[index][parameter_index] = value;
                return value;
            }
            std::array<double, 4> color_at(std::size_t index) {
                const auto& item = graph.nodes[index];
                if (item.kind == Kind::color_constant) return std::get<std::array<double, 4>>(result.parameters[index][item.parameter_index("RGBA")]);
                auto edge = std::ranges::find_if(plan.connections, [&](const auto& link) { return link.target == index && !link.is_parameter && link.port == Port::first && graph.nodes[link.source].enabled; });
                if (edge == plan.connections.end()) return {};
                const auto& gradient = graph.nodes[edge->source];
                for (std::size_t p = 0; p < gradient.parameters.size(); ++p) value_at(edge->source, p, time);
                int space       = std::get<int>(result.parameters[edge->source][gradient.parameter_index("color_gradient.color_space")]);
                double position = std::get<double>(result.parameters[index][item.parameter_index("position")]) / 100.0;
                auto sorted     = gradient.gradient;
                std::ranges::stable_sort(sorted.stops, {}, &GradientStop::position);
                return sorted.sample(space, position);
            }
            std::array<double, 3> signal_at(std::size_t index, double sample_time) {
                const auto& item = graph.nodes[index];
                auto read        = [&](std::string_view key) { return result.parameters[index][item.parameter_index(key)]; };
                auto input       = [&](Port port, std::array<double, 3> initial, double input_time) {
                    std::array<double, 3> sum{};
                    bool connected = false;
                    for (const auto& edge : plan.incoming[index])
                        if (!edge.is_parameter && edge.port == port) {
                            auto value = signal_at(edge.source, input_time);
                            for (int c = 0; c < 3; ++c) sum[c] += value[c];
                            connected = true;
                        }
                    return connected ? sum : initial;
                };
                std::array<double, 3> signal{};
                if (item.enabled) switch (item.kind) {
                    case Kind::constant:
                        switch (std::get<int>(read("mode"))) {
                        case 0: signal.fill(std::get<double>(read("value_single")) / 100.0); break;
                        case 1: signal.fill(((std::get<double>(read("value_unsigned_single")) - 50.0) * 2.0) / 100.0); break;
                        case 2:
                            signal = std::get<std::array<double, 3>>(read("value"));
                            for (auto& component : signal) component /= 100.0;
                            break;
                        case 3: signal.fill(std::get<bool>(read("value_checkbox")) ? 1.0 : -1.0); break;
                        }
                        break;
                    case Kind::oscillator:
                        {
                            auto base = std::get<std::array<double, 3>>(read("base")), amount = std::get<std::array<double, 3>>(read("amount")), frequency = std::get<std::array<double, 3>>(read("frequency")), phase = std::get<std::array<double, 3>>(read("phase"));
                            std::array<int, 3> waveforms;
                            for (int c = 0; c < 3; ++c) waveforms[c] = std::get<int>(read("waveforms." + std::to_string(c)));
                            double attenuation = std::get<double>(read("attenuation"));
                            auto random        = [](std::uint32_t index) {
                                index = index * 0x2000u ^ index;
                                return static_cast<double>(((index * index * 0x3d73u + 0xc0ae5u) * index + 0x5208dd0du) & 0x7fffffffu) * -9.313225746154785e-10 + 1.0;
                            };
                            for (int c = 0; c < 3; ++c) {
                                double t        = frequency[c] * sample_time, integral;
                                double fraction = std::modf(phase[c] / 360.0 + t, &integral), value = 0.0;
                                switch (waveforms[c]) {
                                case 1: value = std::sin(fraction * (2.0 * std::numbers::pi)); break;
                                case 2: value = 1.0 - ((1.0 - fraction) + (1.0 - fraction)); break;
                                case 3: value = fraction < .5 ? -1.0 : 1.0; break;
                                case 4:
                                    {
                                        double whole;
                                        double f          = std::modf(t + t, &whole);
                                        auto random_index = static_cast<std::uint32_t>(static_cast<std::int64_t>(whole)) + static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0));
                                        double y0 = random(random_index), y1 = random(random_index + 1u), y2 = random(random_index + 2u), y3 = random(random_index + 3u);
                                        double p     = ((y3 - y2) - y0) + y1;
                                        double cubic = p * f, linear = (y2 - y0) * f, square = f * f;
                                        cubic *= square;
                                        double quadratic = ((y0 - y1) - p) * square;
                                        quadratic += cubic;
                                        linear += quadratic;
                                        value = linear + y1;
                                        break;
                                    }
                                case 5:
                                    value = fraction * (random(static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0 + integral))) + 1.0) * .5;
                                    value = value + value - 1.0;
                                    break;
                                case 6:
                                    value = (random(static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0 + integral))) + 1.0) * .5 * (fraction < .5 ? 0.0 : 1.0);
                                    value = value + value - 1.0;
                                    break;
                                case 7: value = random(static_cast<std::uint32_t>(static_cast<std::int64_t>(phase[c] * 10000.0 + integral))); break;
                                case 8:
                                    {
                                        auto curve = std::ranges::find(item.curves, "custom_waveform", &Curve::name);
                                        value      = curve == item.curves.end() ? 0.0 : curve->sample(fraction);
                                        value      = value + value - 1.0;
                                        break;
                                    }
                                }
                                value     = std::clamp(value, -1.0, 1.0);
                                signal[c] = (attenuation / 100.0) * (amount[c] / 100.0) * value + base[c] / 100.0;
                            }
                            break;
                        }
                    case Kind::cycle:
                        {
                            std::array<int, 3> modes;
                            for (int c = 0; c < 3; ++c) modes[c] = std::get<int>(read("modes." + std::to_string(c)));
                            auto frequency = std::get<std::array<double, 3>>(read("frequency")), phase = std::get<std::array<double, 3>>(read("phase"));
                            for (int c = 0; c < 3; ++c) {
                                double integral, value = phase[c] / 360.0;
                                if (modes[c]) value = std::modf(frequency[c] * sample_time + value, &integral);
                                if (modes[c] == 2) value = 1.0 - value;
                                signal[c] = value + value - 1.0;
                            }
                            break;
                        }
                    case Kind::combine:
                        {
                            auto a = input(Port::first, {}, sample_time), b = input(Port::second, {}, sample_time);
                            double mix = std::get<double>(read("mix")) / 100.0;
                            int mode   = std::get<int>(read("mode"));
                            for (int c = 0; c < 3; ++c) {
                                a[c] *= std::min(1.0, 1.0 - mix);
                                b[c] *= std::min(1.0, 1.0 + mix);
                                signal[c] = mode == 0 ? a[c] + b[c] : mode == 1 ? a[c] - b[c] : a[c] * b[c];
                            }
                            break;
                        }
                    case Kind::adsr:
                        {
                            auto state   = std::ranges::find(result.envelopes, item.id, &EnvelopeState::id);
                            double level = state == result.envelopes.end() ? 0.0 : state->level;
                            auto base = std::get<std::array<double, 3>>(read("base")), amount = std::get<std::array<double, 3>>(read("amount"));
                            for (int c = 0; c < 3; ++c) {
                                double value = level * (amount[c] / 100.0);
                                signal[c]    = value + value + base[c] / 100.0;
                            }
                            break;
                        }
                    case Kind::math:
                        {
                            auto math_input = [&](int port) {
                                std::string key = "ins." + std::to_string(port);
                                auto p          = item.parameter_index(key);
                                std::array<double, 3> sum{};
                                bool connected = false;
                                for (const auto& edge : plan.incoming[index])
                                    if (edge.is_parameter && edge.parameter == p) {
                                        auto source = signal_at(edge.source, sample_time);
                                        for (int c = 0; c < 3; ++c) sum[c] += source[c];
                                        connected = true;
                                    }
                                return connected ? sum : std::get<std::array<double, 3>>(read(key));
                            };
                            for (int c = 0; c < 3; ++c) signal[c] = Expression(std::get<std::string>(read("expressions." + std::to_string(c))), math_input, c, sample_time, result.random).evaluate();
                            break;
                        }
                    case Kind::time_shift: signal = input(Port::first, {}, sample_time * (std::get<double>(read("scale")) / 100.0) + std::get<double>(read("offset"))); break;
                    default: break;
                    }
                return signal;
            }
        };
    }
    Evaluation::Evaluation(const Graph& graph, const Plan& plan, double time, bool advance_state) { evaluate(graph, plan, time, advance_state); }
    Transform Evaluation::evaluate_transform(const Graph& graph, std::size_t index) const {
        const auto& item              = graph.nodes[index];
        auto read                     = [&](std::string_view key) -> const Value& { return this->parameters[index][item.parameter_index(key)]; };
        std::string_view position_key = item.kind == Kind::shape || item.kind == Kind::force_point || item.kind == Kind::force_line || item.kind == Kind::force_noise || item.kind == Kind::force_toroidal ? "pos" : item.kind == Kind::simulation ? "bounds_position" : "position";
        Transform result{std::get<std::array<double, 3>>(read(position_key)), {}};
        if (item.kind != Kind::force_point && item.kind != Kind::simulation) result.rotation = std::get<std::array<double, 3>>(read("rotation"));
        return result;
    }
    void Evaluation::evaluate(const Graph& graph, const Plan& plan, double time, bool advance_state) {
        if (this->node_ids.size() != graph.nodes.size() || !std::ranges::equal(this->node_ids, graph.nodes, {}, std::identity{}, &Node::id)) {
            std::vector<std::vector<Value>> retained_values(graph.nodes.size()), authored(graph.nodes.size());
            for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
                auto previous = std::ranges::find(this->node_ids, graph.nodes[index].id);
                if (previous != this->node_ids.end()) {
                    auto old               = static_cast<std::size_t>(previous - this->node_ids.begin());
                    retained_values[index] = std::move(this->parameters[old]);
                    authored[index]        = std::move(this->authored_parameters[old]);
                }
            }
            this->parameters          = std::move(retained_values);
            this->authored_parameters = std::move(authored);
            this->node_ids.clear();
            for (const auto& item : graph.nodes) this->node_ids.push_back(item.id);
            std::erase_if(this->envelopes, [&](const auto& entry) { return std::ranges::find(this->node_ids, entry.id) == this->node_ids.end(); });
            std::erase_if(this->transforms, [&](const auto& entry) { return std::ranges::find(this->node_ids, entry.id) == this->node_ids.end(); });
        }
        EvaluationContext context{graph, plan, time, (*this)};
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            auto& values   = this->parameters[index];
            auto& authored = this->authored_parameters[index];
            auto previous  = authored.size();
            values.resize(graph.nodes[index].parameters.size());
            authored.resize(graph.nodes[index].parameters.size());
            for (std::size_t p = 0; p < values.size(); ++p) {
                const auto& parameter = graph.nodes[index].parameters[p];
                if (p >= previous || authored[p] != parameter.value) values[p] = parameter.value;
                authored[p] = parameter.value;
                if (!parameter.automation.empty()) values[p] = context.sample_parameter(parameter, time, values[p]);
            }
        }
        for (std::size_t index = 0; index < graph.nodes.size(); ++index)
            for (std::size_t p = 0; p < graph.nodes[index].parameters.size(); ++p) context.value_at(index, p, time);
        for (std::size_t index = 0; index < graph.nodes.size(); ++index) {
            const auto& item = graph.nodes[index];
            auto& values     = this->parameters[index];
            if (advance_state && item.kind == Kind::adsr) {
                auto entry = std::ranges::find(this->envelopes, item.id, &EnvelopeState::id);
                if (entry == this->envelopes.end()) {
                    this->envelopes.push_back({item.id});
                    entry = this->envelopes.end() - 1;
                }
                auto& state = *entry;
                auto read   = [&](std::string_view key) -> const Value& { return values[item.parameter_index(key)]; };
                bool active = std::get<bool>(read("active"));
                if (!state.previous_active && active) {
                    state.stage = 1;
                    state.level = state.elapsed = 0.0;
                } else if (state.previous_active && !active) {
                    state.stage         = 4;
                    state.release_level = state.level;
                    state.elapsed       = 0.0;
                }
                state.previous_active = active;
                auto slopes           = std::get<std::array<double, 3>>(read("slopes"));
                double attack = std::get<double>(read("attack")), decay = std::get<double>(read("decay")), sustain = std::get<double>(read("sustain")), release = std::get<double>(read("release"));
                switch (state.stage) {
                case 1:
                    if (state.elapsed < attack) {
                        double exponent = slopes[0] >= 0.0 ? slopes[0] + 1.0 : -1.0 / (slopes[0] - 1.0);
                        state.level     = std::pow(state.elapsed / attack, exponent);
                        state.elapsed += 1.0 / 60.0;
                    } else {
                        state.level   = 1.0;
                        state.elapsed = 0.0;
                        state.stage   = 2;
                    }
                    break;
                case 2:
                    if (state.elapsed < decay) {
                        double exponent = slopes[1] <= 0.0 ? 1.0 - slopes[1] : -1.0 / (-1.0 - slopes[1]);
                        state.level     = sustain + (1.0 - sustain) * std::pow(1.0 - state.elapsed / decay, exponent);
                        state.elapsed += 1.0 / 60.0;
                    } else {
                        state.level   = sustain;
                        state.elapsed = 0.0;
                        state.stage   = 3;
                    }
                    break;
                case 3: state.level = sustain; break;
                case 4:
                    if (state.elapsed < release) {
                        double exponent = slopes[2] <= 0.0 ? 1.0 - slopes[2] : -1.0 / (-1.0 - slopes[2]);
                        state.level     = state.release_level * std::pow(1.0 - state.elapsed / release, exponent);
                        state.elapsed += 1.0 / 60.0;
                    } else {
                        state.level = state.elapsed = 0.0;
                        state.stage                 = 0;
                    }
                    break;
                default: state.level = 0.0;
                }
            }
            if (item.kind == Kind::simulation) item.evaluate_combustion(values);
            if (item.kind == Kind::shading) item.evaluate_shading(values);
            if ((item.kind == Kind::shape || item.kind == Kind::collider || item.kind == Kind::emitter || item.kind == Kind::emitter_particles) && plan.simulation < graph.nodes.size() && graph.nodes[plan.simulation].kind == Kind::simulation && index < plan.simulation_nodes.size() && plan.simulation_nodes[index]) {
                auto entry             = std::ranges::find(this->transforms, item.id, &TransformState::id);
                bool initial_transform = entry == this->transforms.end();
                if (initial_transform) entry = this->transforms.emplace(this->transforms.end(), TransformState{item.id});
                auto& state = *entry;
                if (advance_state) state.previous = state.current;
                auto position           = item.parameter_index(item.kind == Kind::shape ? "pos" : "position");
                auto rotation           = item.parameter_index("rotation");
                state.current           = this->evaluate_transform(graph, index);
                Transform initial       = state.current;
                bool position_animated  = (!item.parameters[position].automation.empty() || std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.is_parameter && edge.target == index && edge.parameter == position; }));
                bool rotation_animated  = (!item.parameters[rotation].automation.empty() || std::ranges::any_of(plan.connections, [&](const auto& edge) { return edge.is_parameter && edge.target == index && edge.parameter == rotation; }));
                state.position_animated = position_animated;
                state.rotation_animated = rotation_animated;
                if (initial_transform) state.previous = initial;
                double timestep = 1.0 / std::get<double>(this->parameters[plan.simulation][plan.fps_slot]);
                if (position_animated) this->sample_parameter(graph, plan, index, position, time + timestep);
                if (rotation_animated) this->sample_parameter(graph, plan, index, rotation, time + timestep);
                if (position_animated) {
                    const auto future = this->evaluate_transform(graph, index).position;
                    for (int axis = 0; axis < 3; ++axis) state.previous.position[axis] = initial.position[axis] - (future[axis] - initial.position[axis]);
                    this->sample_parameter(graph, plan, index, position, time);
                }
                if (rotation_animated) {
                    const auto future = this->evaluate_transform(graph, index).rotation;
                    for (int axis = 0; axis < 3; ++axis) state.previous.rotation[axis] = initial.rotation[axis] - (future[axis] - initial.rotation[axis]);
                    this->sample_parameter(graph, plan, index, rotation, time);
                }
                state.current = this->evaluate_transform(graph, index);
            }
        }
    }
    void Evaluation::sample_parameter(const Graph& graph, const Plan& plan, std::size_t index, std::size_t field, double time) {
        EvaluationContext context{graph, plan, time, (*this)};
        const auto& parameter = graph.nodes[index].parameters[field];
        if (!parameter.automation.empty()) this->parameters[index][field] = context.sample_parameter(parameter, time, this->parameters[index][field]);
        context.ready[index][field] = 0;
        context.value_at(index, field, time);
    }
}
