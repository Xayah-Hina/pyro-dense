module;
#include <asset.cuh>
#include <graph.cuh>
#include <imgui.h>
module editor.details;
import std;
import editor.nodes;
import editor.curve;
namespace editor {
    void draw_details(node::Graph& graph, NodeEditor& state, float dpi, double time) {
        if (!state.drawer_open || (state.selection.size() != 1 && state.selected_link >= graph.links.size())) return;
        auto& item         = graph.nodes[node::node_index(graph, state.selection.size() == 1 ? state.selection.front() : graph.links[state.selected_link].source)];
        auto simulation    = std::ranges::find(graph.nodes, node::Kind::simulation, &node::Node::kind);
        bool colored_smoke = simulation != graph.nodes.end() && std::get<bool>(node::parameter(*simulation, "advection.colored_smoke_mode").value);
        auto rectangle     = state.drawer;
        ImGui::SetNextWindowPos({rectangle[0], rectangle[1]});
        ImGui::SetNextWindowSize({rectangle[2], rectangle[3]});
        ImGui::PushStyleVar(ImGuiStyleVar_WindowRounding, 4 * dpi);
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {14 * dpi, 12 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 2 * dpi);
        ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, {7 * dpi, 3 * dpi});
        ImGui::PushStyleColor(ImGuiCol_WindowBg, {.137f, .145f, .145f, 1});
        ImGui::PushStyleColor(ImGuiCol_FrameBg, {.202f, .21f, .21f, 1});
        constexpr auto flags = ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse;
        ImGui::Begin("Node Details", nullptr, flags);
        ImGui::PushID(static_cast<int>(item.id));
        auto start = ImGui::GetCursorScreenPos();
        ImGui::InvisibleButton("Drawer height", {rectangle[2] - 32 * dpi, 5 * dpi});
        if (ImGui::IsItemHovered() || ImGui::IsItemActive()) ImGui::SetMouseCursor(ImGuiMouseCursor_ResizeNS);
        if (ImGui::IsItemActive()) state.drawer_fraction = std::clamp(state.drawer_fraction - ImGui::GetIO().MouseDelta.y / ImGui::GetIO().DisplaySize.y, .28f, .78f);
        ImGui::GetWindowDrawList()->AddLine({start.x, start.y + 3 * dpi}, {start.x + rectangle[2] - 50 * dpi, start.y + 3 * dpi}, IM_COL32(68, 74, 74, 255));
        ImGui::PushStyleColor(ImGuiCol_FrameBg, {0, 0, 0, 0});
        std::array<char, 128> name{};
        std::copy_n(item.name.data(), std::min(item.name.size(), name.size() - 1), name.data());
        ImGui::SetNextItemWidth(rectangle[2] - 72 * dpi);
        if (ImGui::InputText("##name", name.data(), name.size())) {
            state.remember(graph);
            item.name = name.data();
        }
        ImGui::PopStyleColor();
        ImGui::SameLine();
        if (ImGui::ArrowButton("Close", ImGuiDir_Down)) state.drawer_open = false;
        ImGui::SetNextItemWidth(-1);
        ImGui::InputTextWithHint("##search", "Search parameters", state.parameter_search.data(), state.parameter_search.size());
        std::string search(state.parameter_search.data());
        std::ranges::transform(search, search.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        std::vector<std::string_view> groups;
        if (item.kind == node::Kind::simulation) groups = {"Domain", "Simulation", "Time Control", "Projection", "Combustion", "Dissipation", "Diffusion", "Vorticity", "Force", "Wind", "Shredding", "Mask"};
        else if (item.kind == node::Kind::force_vorticles) groups = {"Main", "Transform", "Position", "Orientation", "Life", "Force", "Size"};
        else if (item.kind == node::Kind::shape_burst) groups = {"Main", "Transform", "Positions", "Shapes"};
        else if (item.kind == node::Kind::shape_noise) groups = {"Main"};
        else if ((item.kind == node::Kind::render ? node::Payload::render : node::definition(item.kind).outputs.front().payload) == node::Payload::shape) groups = {"Main", "Transform"};
        else if (item.kind == node::Kind::emitter) groups = {"Activity", "Transform", "Emission", "Velocity", "Pressure"};
        else if (item.kind == node::Kind::output) {
            groups = {"Post Process", "Post Modulation"};
            constexpr std::string_view modulation_groups[]{"Post Modulation 2", "Post Modulation 3", "Post Modulation 4"};
            for (int pass = 1; pass < 4; ++pass) {
                if (!std::get<bool>(node::parameter(item, "modulations." + std::to_string(pass - 1) + ".active").value)) break;
                groups.push_back(modulation_groups[pass - 1]);
            }
            groups.push_back("Slicing Mask");
        } else {
            for (const auto& parameter : item.parameters) {
                auto layout = node::parameter_layout(item, parameter.key);
                if (!layout.label.empty() && std::ranges::find(groups, layout.group) == groups.end()) groups.push_back(layout.group);
            }
        }
        if ((item.kind == node::Kind::render ? node::Payload::render : node::definition(item.kind).outputs.front().payload) == node::Payload::signal) groups.push_back("Output");
        if (item.kind == node::Kind::simulation && std::get<bool>(node::parameter(item, "advection.colored_smoke_mode").value)) std::erase(groups, "Combustion");
        int jump              = -1;
        float available_width = ImGui::GetContentRegionAvail().x;
        int columns           = std::max(1, static_cast<int>(available_width / (112 * dpi)));
        float button_width    = (available_width - (columns - 1) * 2 * dpi) / columns;
        ImGui::PushStyleVar(ImGuiStyleVar_ItemSpacing, {2 * dpi, 2 * dpi});
        for (std::size_t g = 0; g < groups.size(); ++g) {
            if (g % columns) ImGui::SameLine();
            ImGui::PushStyleColor(ImGuiCol_Button, state.details_tab == static_cast<int>(g) ? ImVec4{0, .39f, .65f, 1} : ImVec4{.19f, .20f, .20f, 1});
            if (ImGui::Button(groups[g].data(), {button_width, 23 * dpi})) jump = state.details_tab = static_cast<int>(g);
            ImGui::PopStyleColor();
        }
        ImGui::PopStyleVar();
        ImGui::Spacing();
        if (item.kind == node::Kind::force_vector_field) {
            if (state.asset_input[0] == '\0' && !item.asset_path.empty()) std::copy_n(item.asset_path.data(), std::min(item.asset_path.size(), state.asset_input.size() - 1), state.asset_input.data());
            ImGui::SetNextItemWidth(-75 * dpi);
            ImGui::InputTextWithHint("##fga", "Filename (.fga)", state.asset_input.data(), state.asset_input.size());
            ImGui::SameLine();
            if (ImGui::Button("Load", {62 * dpi, 0})) try {
                    state.remember(graph);
                    node::load_vector_field(graph, item.id, std::filesystem::path(state.asset_input.data()));
                    state.error.clear();
                } catch (const std::exception& error) {
                    state.error = error.what();
                }
            ImGui::TextDisabled("%d x %d x %d", item.data_size[0], item.data_size[1], item.data_size[2]);
        }
        float footer = state.pending.empty() ? 0 : 40 * dpi;
        ImGui::BeginChild("Parameters", {0, -footer});
        for (std::size_t group = 0; group < groups.size(); ++group) {
            if (jump == static_cast<int>(group)) ImGui::SetScrollHereY(0);
            bool has_results = search.empty();
            for (const auto& parameter : item.parameters) {
                auto layout = node::parameter_layout(item, parameter.key);
                std::string label(layout.label);
                std::ranges::transform(label, label.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
                has_results |= layout.group == groups[group] && label.contains(search);
            }
            if (!has_results) continue;
            ImGui::PushID(static_cast<int>(group));
            ImGui::SetNextItemOpen(true, ImGuiCond_Once);
            if (ImGui::CollapsingHeader(groups[group].data())) {
                if (groups[group] == "Output") {
                    for (std::size_t i = 0; i < graph.links.size(); ++i) {
                        auto& link = graph.links[i];
                        if (link.source != item.id || link.parameter.empty()) continue;
                        const auto& target = graph.nodes[node::node_index(graph, link.target)];
                        ImGui::PushID(static_cast<int>(i));
                        auto label = node::parameter_layout(target, link.parameter).label;
                        ImGui::Text("%s / %s", target.name.c_str(), label.empty() ? link.parameter.c_str() : label.data());
                        auto& driven = node::parameter(graph.nodes[node::node_index(graph, link.target)], link.parameter);
                        auto bounds  = driven.modulation_bounds;
                        bool changed = false;
                        for (int c = 0; c < 3; ++c) {
                            ImGui::PushID(c);
                            ImGui::SetNextItemWidth(-1);
                            changed |= ImGui::DragScalarN("##bounds", ImGuiDataType_Double, bounds[c].data(), 2, .01f);
                            ImGui::PopID();
                        }
                        if (changed) {
                            state.remember(graph);
                            driven.modulation_bounds = bounds;
                            node::touch(graph, node::Change::simulation);
                        }
                        if (ImGui::SmallButton("Disconnect")) {
                            state.remember(graph);
                            node::disconnect(graph, i);
                            state.selected_link = std::numeric_limits<std::size_t>::max();
                            ImGui::PopID();
                            break;
                        }
                        ImGui::Separator();
                        ImGui::PopID();
                    }
                    ImGui::PopID();
                    continue;
                }
                if (item.kind == node::Kind::simulation && groups[group] == "Domain") {
                    auto size = std::get<std::array<int, 4>>(node::parameter(item, "grid_size").value);
                    ImGui::TextDisabled("Current Size   %d x %d x %d", (size[0] + 31) / 32 * 32, (size[1] + 31) / 32 * 32, (size[2] + 31) / 32 * 32);
                }
                if (item.kind == node::Kind::simulation && groups[group] == "Projection") {
                    constexpr std::array<const char*, 4> names{"Fast", "Balanced", "Accurate", "Extreme"};
                    int selected = -1;
                    for (int preset = 0; preset < 4; ++preset) {
                        bool matches = true;
                        for (int field = 0; field < 8; ++field) matches &= node::components(node::parameter(item, node::projection_parameters[field]).value)[0] == node::projection_presets[preset][field];
                        if (matches) selected = preset;
                    }
                    ImGui::TextUnformatted("Projection Quality");
                    ImGui::SetNextItemWidth(-1);
                    if (ImGui::BeginCombo("##projection_quality", selected == -1 ? "Custom" : names[selected])) {
                        for (int preset = 0; preset < 4; ++preset)
                            if (ImGui::Selectable(names[preset], selected == preset)) {
                                state.remember(graph);
                                node::apply_projection_preset(graph, item.id, preset);
                            }
                        ImGui::EndCombo();
                    }
                }
                if (item.kind == node::Kind::shape_burst && groups[group] == "Shapes") draw_curve(item.curves[0], graph, state, dpi, "Remapping Curve");
                if (item.kind == node::Kind::output && groups[group].starts_with("Post Modulation")) {
                    int pass           = groups[group] == "Post Modulation" ? 0 : groups[group].back() - '1';
                    std::string prefix = "modulations." + std::to_string(pass) + ".";
                    if (std::get<bool>(node::parameter(item, prefix + "active").value)) {
                        int source = std::get<int>(node::parameter(item, prefix + "source_combustion").value);
                        int mask   = std::get<int>(node::parameter(item, prefix + "mask_source").value);
                        if (source == 16 || mask == 17) draw_curve(item.curves[pass * 3], graph, state, dpi, "Per octave curve");
                        draw_curve(item.curves[pass * 3 + 1], graph, state, dpi, "Remapping Curve");
                        if (mask != 0) draw_curve(item.curves[pass * 3 + 2], graph, state, dpi, "Masking Curve");
                    }
                }
                if (ImGui::BeginTable("Fields", 2, ImGuiTableFlags_SizingStretchProp)) {
                    ImGui::TableSetupColumn("Label", ImGuiTableColumnFlags_WidthStretch, .53f);
                    ImGui::TableSetupColumn("Value", ImGuiTableColumnFlags_WidthStretch, .47f);
                    for (std::size_t p = 0; p < item.parameters.size(); ++p) {
                        auto& parameter = item.parameters[p];
                        if (item.kind == node::Kind::output && !parameter.key.starts_with("modulations.")) {
                            if (!colored_smoke && parameter.key.contains("colored_smoke")) continue;
                            if (colored_smoke && (parameter.key.contains("temperature") || parameter.key.contains("fuel") || parameter.key.contains("flames"))) continue;
                        }
                        auto layout = node::parameter_layout(item, parameter.key);
                        if (layout.label.empty() || layout.group != groups[group]) continue;
                        std::string label(layout.label);
                        std::ranges::transform(label, label.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
                        if (!search.empty() && !label.contains(search)) continue;
                        ImGui::PushID(static_cast<int>(p));
                        ImGui::TableNextRow(0, 29 * dpi);
                        ImGui::TableSetColumnIndex(0);
                        ImGui::AlignTextToFramePadding();
                        ImGui::TextUnformatted(layout.label.data());
                        ImGui::TableSetColumnIndex(1);
                        auto impact        = node::parameter_change(item.kind, parameter.key);
                        auto deferred      = std::ranges::find_if(state.pending, [&](const auto& value) { return value.node_id == item.id && value.key == parameter.key; });
                        node::Value edited = deferred == state.pending.end() ? parameter.value : deferred->value;
                        bool driven        = std::ranges::any_of(graph.links, [&](const auto& edge) { return edge.target == item.id && edge.parameter == parameter.key; });
                        auto widget        = [&](node::Value& value) {
                            if (auto expression = std::get_if<std::string>(&value)) {
                                std::array<char, 4096> text{};
                                std::ranges::copy(*expression, text.begin());
                                ImGui::SetNextItemWidth(-1);
                                if (!ImGui::InputText("##expression", text.data(), text.size())) return false;
                                *expression = text.data();
                                return true;
                            }
                            auto components = node::components(value);
                            bool changed    = false;
                            ImGui::SetNextItemWidth(-1);
                            if (layout.widget == node::Widget::toggle) {
                                bool enabled = components[0] != 0;
                                changed      = ImGui::Checkbox("##value", &enabled);
                                components.fill(enabled ? 1 : 0);
                            } else if (layout.widget == node::Widget::boundaries) {
                                constexpr const char* names[]{"Ground", "Ceiling", "Wall -X", "Wall +X", "Wall -Y", "Wall +Y"};
                                auto mask = static_cast<unsigned int>(components[0]);
                                for (int face = 0; face < 6; ++face) {
                                    bool solid = (mask & (1u << face)) != 0;
                                    if (ImGui::Checkbox(names[face], &solid)) {
                                        mask    = (mask & ~(1u << face)) | (static_cast<unsigned int>(solid) << face);
                                        changed = true;
                                    }
                                }
                                components.fill(mask);
                            } else if (layout.widget == node::Widget::choice) {
                                std::vector<std::string_view> options;
                                auto remaining = layout.options;
                                while (!remaining.empty()) {
                                    auto end = remaining.find('|');
                                    options.push_back(remaining.substr(0, end));
                                    if (end == std::string_view::npos) break;
                                    remaining.remove_prefix(end + 1);
                                }
                                int base = 0;
                                if (parameter.key == "upscale") base = 1;
                                int selected = static_cast<int>(components[0]) - base;
                                std::string preview(options[selected]);
                                if (ImGui::BeginCombo("##value", preview.c_str())) {
                                    for (std::size_t i = 0; i < options.size(); ++i) {
                                        std::string option(options[i]);
                                        if (ImGui::Selectable(option.c_str(), selected == static_cast<int>(i))) {
                                            components.fill(static_cast<double>(i + base));
                                            changed = true;
                                        }
                                    }
                                    ImGui::EndCombo();
                                }
                            } else if (layout.widget == node::Widget::color) {
                                std::array<float, 3> color{static_cast<float>(components[0]), static_cast<float>(components[1]), static_cast<float>(components[2])};
                                changed = ImGui::ColorEdit3("##value", color.data(), ImGuiColorEditFlags_Float);
                                for (int c = 0; c < 3; ++c) components[c] = color[c];
                            } else {
                                int count = std::visit(
                                    [](const auto& v) {
                                        if constexpr (requires { v.size(); }) return static_cast<int>(v.size());
                                        else return 1;
                                    },
                                    value);
                                if (parameter.key == "grid_size") count = 3;
                                std::string format = layout.unit.empty() ? "%.5g" : "%.5g " + std::string(layout.unit);
                                if (layout.unit == "%" || layout.unit == "%/s") format = layout.unit == "%" ? "%.3f %%" : "%.3f %%/s";
                                for (auto& c : components) c *= layout.display_scale;
                                changed = ImGui::DragScalarN("##value", ImGuiDataType_Double, components.data(), count, parameter.value.index() < 3 ? 1.f : .01f, nullptr, nullptr, format.c_str());
                                for (auto& c : components) c /= layout.display_scale;
                            }
                            if (changed) value = node::from_components(value, components);
                            return changed;
                        };
                        bool pressure_locked = item.kind == node::Kind::simulation && std::get<bool>(node::parameter(item, "pressure.prevent_velocity_leakage").value) && (parameter.key == "pressure.multigrid_cycles" || parameter.key == "pressure.solve_iterations" || parameter.key == "pressure.smooth_weight" || parameter.key == "pressure.solve_weight");
                        ImGui::BeginDisabled(driven || pressure_locked);
                        bool changed     = widget(edited);
                        bool deactivated = ImGui::IsItemDeactivated();
                        ImGui::EndDisabled();
                        if (changed) {
                            if (impact == node::Change::reset) {
                                if (deferred == state.pending.end()) state.pending.push_back({item.id, parameter.key, edited});
                                else deferred->value = edited;
                            } else {
                                if (!state.editing_parameter) state.remember(graph);
                                state.editing_parameter = true;
                                if (item.kind == node::Kind::simulation && parameter.key == "adv_mode" && std::get<bool>(edited)) {
                                    std::vector<node::Value> values;
                                    for (const auto& entry : item.parameters) values.push_back(entry.value);
                                    node::evaluate_combustion(item, values);
                                    for (std::size_t index = 0; index < values.size(); ++index) item.parameters[index].value = values[index];
                                }
                                parameter.value = edited;
                                node::touch(graph, impact);
                            }
                        }
                        if (deactivated) state.editing_parameter = false;
                        if (ImGui::BeginPopupContextItem("Actions")) {
                            if (ImGui::MenuItem("Reset parameter")) {
                                state.remember(graph);
                                auto defaults   = node::default_parameters(item.kind);
                                parameter.value = std::ranges::find(defaults, parameter.key, &node::Parameter::key)->value;
                                node::touch(graph, impact);
                            }
                            ImGui::BeginDisabled(impact == node::Change::reset || !parameter.modulatable);
                            if (ImGui::MenuItem(parameter.exposed ? "Hide modulator input" : "Expose modulator input")) {
                                state.remember(graph);
                                parameter.exposed = !parameter.exposed;
                            }
                            if (ImGui::MenuItem("Set keyframe")) {
                                state.remember(graph);
                                auto values       = node::components(parameter.value);
                                std::size_t count = std::visit(
                                    [](const auto& value) -> std::size_t {
                                        if constexpr (requires { value.size(); }) return value.size();
                                        else return 1;
                                    },
                                    parameter.value);
                                parameter.automation.resize(count);
                                for (std::size_t c = 0; c < count; ++c) {
                                    auto& curve = parameter.automation[c];
                                    double normalized;
                                    if (parameter.choices) normalized = (static_cast<double>(parameter.choices) - .5 - values[c]) / parameter.choices;
                                    else if (std::holds_alternative<bool>(parameter.value)) normalized = values[c];
                                    else {
                                        double minimum = parameter.bounds[0], maximum = parameter.bounds[1];
                                        if (minimum >= 0) normalized = std::pow((values[c] - minimum) / (maximum - minimum), 1.0 / parameter.exponent);
                                        else {
                                            double zero = -minimum / (maximum - minimum);
                                            normalized  = values[c] < 0 ? zero * (1.0 - std::pow(values[c] / minimum, 1.0 / parameter.exponent)) : zero + (1.0 - zero) * std::pow(values[c] / maximum, 1.0 / parameter.exponent);
                                        }
                                    }
                                    auto key = std::ranges::lower_bound(curve.keys, time, {}, &node::CurveKey::position);
                                    if (key != curve.keys.end() && key->position == time) key->value = normalized;
                                    else curve.keys.insert(key, {{2, {}}, {2, {}}, 2, normalized, time});
                                    node::update_curve_handles(curve.keys);
                                }
                                node::touch(graph, impact);
                            }
                            ImGui::EndDisabled();
                            ImGui::EndPopup();
                        }
                        if (!parameter.automation.empty() && ImGui::TreeNode("Automation")) {
                            for (std::size_t c = 0; c < parameter.automation.size(); ++c) {
                                ImGui::PushID(static_cast<int>(c));
                                auto& curve = parameter.automation[c];
                                draw_curve(curve, graph, state, dpi, std::format("Channel {}", c + 1).c_str());
                                if (ImGui::Combo("Repeat", &curve.repeat, "None\0Repeat\0Ping pong\0")) node::touch(graph, impact);
                                ImGui::PopID();
                            }
                            if (ImGui::SmallButton("Remove automation")) {
                                state.remember(graph);
                                parameter.automation.clear();
                                node::touch(graph, impact);
                            }
                            ImGui::TreePop();
                        }
                        ImGui::PopID();
                    }
                    ImGui::EndTable();
                }
            }
            ImGui::PopID();
        }
        ImGui::EndChild();
        if (!state.pending.empty()) {
            if (ImGui::Button("Apply domain changes", {-1, 30 * dpi})) {
                state.remember(graph);
                for (const auto& value : state.pending) node::parameter(graph.nodes[node::node_index(graph, value.node_id)], value.key).value = value.value;
                state.pending.clear();
                node::touch(graph, node::Change::reset);
            }
        }
        ImGui::PopID();
        ImGui::End();
        ImGui::PopStyleColor(2);
        ImGui::PopStyleVar(4);
    }
}
