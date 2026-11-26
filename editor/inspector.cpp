/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/evaluation.hpp"
#include <imgui.h>
#include <misc/cpp/imgui_stdlib.h>
module editor.inspector;
import std;
import editor.node_canvas;
import editor.curve_editor;
namespace editor {
    void Inspector::draw(Document& project, NodeEditor& nodes, const node::Evaluation* evaluated, const Rectangle& rectangle, float dpi, ImFont* heading_font, double time) {
        auto& graph          = project.graph;
        bool follow_category = std::exchange(scrolling, false);
        ImGui::SetNextWindowPos({rectangle.x, rectangle.y});
        ImGui::SetNextWindowSize({rectangle.width, rectangle.height});
        constexpr auto flags = ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse | ImGuiWindowFlags_NoBringToFrontOnFocus;
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {20 * dpi, 16 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_ItemSpacing, {10 * dpi, 7 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, {8 * dpi, 5 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_FrameRounding, 3 * dpi);
        ImGui::PushStyleColor(ImGuiCol_WindowBg, ImGui::GetStyleColorVec4(ImGuiCol_ChildBg));
        ImGui::PushStyleColor(ImGuiCol_FrameBg, {.065f, .065f, .065f, 1});
        ImGui::PushStyleColor(ImGuiCol_Border, {.16f, .16f, .16f, 1});
        ImGui::PushFont(nullptr, 16);
        ImGui::Begin("Inspector", nullptr, flags);
        if (nodes.selection.size() != 1) {
            ImGui::PushFont(heading_font, 18);
            ImGui::TextUnformatted(nodes.selected_link < graph.links.size() ? "Connection" : "Properties");
            ImGui::PopFont();
            ImGui::Spacing();
            ImGui::Separator();
            ImGui::Spacing();
            if (nodes.selected_link < graph.links.size()) {
                const auto& link   = graph.links[nodes.selected_link];
                const auto& source = graph.nodes[graph.node_index(link.source)];
                const auto& target = graph.nodes[graph.node_index(link.target)];
                ImGui::TextDisabled("FROM");
                ImGui::TextWrapped("%s / %s", source.name.c_str(), node::Definition::for_kind(source.kind).outputs[link.output].name.data());
                ImGui::Spacing();
                ImGui::TextDisabled("TO");
                auto label = link.parameter.empty() ? std::string_view{} : node::Definition::parameter_layout(target, link.parameter).label;
                if (link.parameter.empty()) {
                    const auto& inputs = node::Definition::for_kind(target.kind).inputs;
                    label              = std::ranges::find(inputs, link.port, &node::PortDefinition::port)->name;
                }
                ImGui::TextWrapped("%s / %s", target.name.c_str(), label.data());
                ImGui::Spacing();
                if (ImGui::Button("Disconnect", {112 * dpi, 30 * dpi})) {
                    project.remember(node::Change::simulation, true);
                    graph.disconnect(nodes.selected_link);
                    nodes.selected_link = std::numeric_limits<std::size_t>::max();
                }
            } else if (nodes.selection.empty()) ImGui::TextDisabled("Select a node to view its properties.");
            else ImGui::TextDisabled("%zu nodes selected", nodes.selection.size());
        } else {
            auto& item             = graph.nodes[graph.node_index(nodes.selection.front())];
            const auto& definition = node::Definition::for_kind(item.kind);
            const auto& defaults   = node::Definition::parameters(item.kind).defaults;
            bool node_changed      = inspected_id != item.id;
            if (node_changed) {
                inspected_id         = item.id;
                curve_editor         = {};
                curve_editor.node_id = item.id;
                gradient_stop        = -1;
                dragging_gradient = renaming = rename_requested = false;
                automation_parameter.clear();
                automation_channel = 0;
                std::erase_if(views, [&](const auto& entry) { return std::ranges::find(graph.nodes, entry.first, &node::Node::id) == graph.nodes.end(); });
            }
            auto simulation    = std::ranges::find(graph.nodes, node::Kind::simulation, &node::Node::kind);
            bool colored_smoke = simulation != graph.nodes.end() && std::get<bool>(simulation->parameter("advection.colored_smoke_mode").value);
            const std::vector<node::Value>* live_parameters{};
            if (evaluated) {
                auto live = std::ranges::find(evaluated->node_ids, item.id);
                if (live != evaluated->node_ids.end()) live_parameters = &evaluated->parameters[live - evaluated->node_ids.begin()];
            }
            ImGui::PushID(static_cast<int>(item.id));
            ImGui::PushFont(heading_font, 18);
            if (renaming) {
                if (rename_requested) {
                    ImGui::SetKeyboardFocusHere();
                    rename_requested = false;
                }
                auto name = item.name;
                ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x);
                if (ImGui::InputText("##name", &name)) {
                    project.edit(std::format("{}/name", item.id), std::nullopt);
                    item.name = name;
                }
                if (ImGui::IsItemDeactivatedAfterEdit() || ImGui::IsKeyPressed(ImGuiKey_Enter) || ImGui::IsKeyPressed(ImGuiKey_Escape)) {
                    project.finish_edit();
                    renaming = false;
                }
            } else {
                auto origin = ImGui::GetCursorScreenPos();
                ImGui::PushClipRect(origin, {origin.x + ImGui::GetContentRegionAvail().x, origin.y + ImGui::GetTextLineHeight()}, true);
                ImGui::TextUnformatted(item.name.c_str());
                ImGui::PopClipRect();
                if (ImGui::IsItemHovered() && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) renaming = rename_requested = true;
            }
            ImGui::PopFont();
            if (item.name != definition.name) ImGui::TextDisabled("%s", definition.name.data());
            ImGui::Spacing();
            ImGui::Separator();
            ImGui::Spacing();

            // ============================================================================
            // Collect Visible Parameter Groups
            // ============================================================================
            std::vector<std::string_view> groups;
            if (item.kind == node::Kind::simulation) groups = {"Domain", "Simulation", "Time Control", "Projection", "Combustion", "Dissipation", "Diffusion", "Vorticity", "Force", "Wind", "Shredding", "Mask"};
            else if (item.kind == node::Kind::force_vorticles) groups = {"Main", "Transform", "Position", "Orientation", "Life", "Force", "Size"};
            else if (item.kind == node::Kind::shape_burst) groups = {"Main", "Transform", "Positions", "Shapes"};
            else if (item.kind == node::Kind::shape_noise) groups = {"Main"};
            else if ((item.kind == node::Kind::render ? node::Payload::render : node::Definition::for_kind(item.kind).outputs.front().payload) == node::Payload::shape) groups = {"Main", "Transform"};
            else if (item.kind == node::Kind::emitter) groups = {"Activity", "Transform", "Emission", "Velocity", "Pressure"};
            else if (item.kind == node::Kind::output) {
                groups = {"Post Process", "Post Modulation"};
                constexpr std::string_view modulation_groups[]{"Post Modulation 2", "Post Modulation 3", "Post Modulation 4"};
                for (int pass = 1; pass < 4; ++pass) {
                    if (!std::get<bool>(item.parameter("modulations." + std::to_string(pass - 1) + ".active").value)) break;
                    groups.push_back(modulation_groups[pass - 1]);
                }
                groups.push_back("Slicing Mask");
            }
            for (const auto& parameter : item.parameters) {
                auto layout = node::Definition::parameter_layout(item, parameter.key);
                if (!layout.label.empty() && std::ranges::find(groups, layout.group) == groups.end()) groups.push_back(layout.group);
            }
            for (std::size_t i = 0; i < item.curves.size(); ++i) {
                auto layout = node::Definition::curve_layout(item, i);
                if (!layout.label.empty() && std::ranges::find(groups, layout.group) == groups.end()) groups.push_back(layout.group);
            }
            if (item.kind == node::Kind::color_gradient) groups.push_back("Gradient");
            if ((item.kind == node::Kind::render ? node::Payload::render : node::Definition::for_kind(item.kind).outputs.front().payload) == node::Payload::signal) groups.push_back("Output");
            if (item.kind == node::Kind::simulation && std::get<bool>(item.parameter("advection.colored_smoke_mode").value)) std::erase(groups, "Combustion");
            std::erase_if(groups, [&](std::string_view group) {
                if (item.kind == node::Kind::output && group.starts_with("Post Modulation ")) {
                    for (int pass = 0; pass < group.back() - '1'; ++pass)
                        if (!std::get<bool>(item.parameter("modulations." + std::to_string(pass) + ".active").value)) return true;
                }
                if ((item.kind == node::Kind::color_gradient && group == "Gradient") || (group == "Output" && (item.kind == node::Kind::render ? node::Payload::render : node::Definition::for_kind(item.kind).outputs.front().payload) == node::Payload::signal)) return false;
                for (const auto& p : item.parameters) {
                    auto layout = node::Definition::parameter_layout(item, p.key);
                    if (!layout.label.empty() && layout.group == group) return false;
                }
                for (std::size_t i = 0; i < item.curves.size(); ++i) {
                    auto layout = node::Definition::curve_layout(item, i);
                    if (!layout.label.empty() && layout.group == group) return false;
                }
                return true;
            });
            auto& view = views[item.id];
            if (std::ranges::find(groups, view.group) == groups.end()) {
                view.group = groups.empty() ? "" : groups.front();
            }
            if (node_changed || std::ranges::find(groups, view.destination) == groups.end()) view.destination.clear();
            float footer          = project.pending.empty() ? 0 : 50 * dpi;
            float body_height     = std::max(1.f, ImGui::GetContentRegionAvail().y - footer);
            float category_width  = std::clamp(rectangle.width * .18f, 128 * dpi, 168 * dpi);
            auto directory        = ImGui::GetCursorScreenPos();
            bool category_hovered = ImGui::IsWindowHovered(ImGuiHoveredFlags_ChildWindows | ImGuiHoveredFlags_AllowWhenBlockedByActiveItem) && ImGui::IsMouseHoveringRect(directory, {directory.x + category_width, directory.y + body_height});
            ImGui::PushStyleColor(ImGuiCol_ScrollbarGrab, category_hovered ? ImGui::GetStyleColorVec4(ImGuiCol_ScrollbarGrab) : ImVec4{0, 0, 0, 0});
            ImGui::BeginChild("Categories", {category_width, body_height});
            ImGui::PopStyleColor();
            ImGui::PushFont(heading_font, 15);
            ImGui::PushStyleVar(ImGuiStyleVar_ItemSpacing, {0, 1 * dpi});
            ImGui::PushStyleColor(ImGuiCol_Header, {0, 0, 0, 0});
            ImGui::PushStyleColor(ImGuiCol_HeaderHovered, {.10f, .10f, .10f, 1});
            ImGui::PushStyleColor(ImGuiCol_HeaderActive, {.13f, .13f, .13f, 1});
            for (std::size_t i = 0; i < groups.size(); ++i) {
                auto group_name = groups[i];
                bool selected   = view.group == group_name;
                ImGui::PushID(group_name.data());
                if (ImGui::Selectable("##category", selected, 0, {0, 32 * dpi})) {
                    view.group = view.destination = group_name;
                }
                auto a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
                float center_y = (a.y + b.y) * .5f;
                auto* draw     = ImGui::GetWindowDrawList();
                draw->AddLine({a.x + 4 * dpi, i ? a.y - dpi : center_y}, {a.x + 4 * dpi, i + 1 == groups.size() ? center_y : b.y + dpi}, ImGui::GetColorU32(ImGuiCol_Border), dpi);
                if (selected) draw->AddCircleFilled({a.x + 4 * dpi, center_y}, 3 * dpi, ImGui::GetColorU32(ImGuiCol_Text), 12);
                else draw->AddCircle({a.x + 4 * dpi, center_y}, 2.5f * dpi, ImGui::GetColorU32(ImGuiCol_TextDisabled), 12, dpi);
                draw->AddText({a.x + 16 * dpi, a.y + (b.y - a.y - ImGui::GetFontSize()) * .5f}, ImGui::GetColorU32(selected || ImGui::IsItemHovered() ? ImGuiCol_Text : ImGuiCol_TextDisabled), group_name.data());
                if (selected && follow_category && (a.y < directory.y || b.y > directory.y + body_height)) {
                    ImGui::SetScrollHereY(.5f);
                    scrolling = true;
                }
                if (ImGui::CalcTextSize(group_name.data()).x > category_width - 28 * dpi) ImGui::SetItemTooltip("%s", group_name.data());
                ImGui::PopID();
            }
            ImGui::PopStyleColor(3);
            ImGui::PopStyleVar();
            ImGui::PopFont();
            ImGui::EndChild();
            ImGui::GetWindowDrawList()->AddLine({directory.x + category_width + 8 * dpi, directory.y}, {directory.x + category_width + 8 * dpi, directory.y + body_height}, ImGui::GetColorU32(ImGuiCol_Border));
            ImGui::SameLine(0, 20 * dpi);
            if (node_changed) ImGui::SetNextWindowScroll({0, view.scroll * dpi});
            ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 4 * dpi});
            auto parameters_position = ImGui::GetCursorScreenPos();
            bool parameters_hovered  = ImGui::IsWindowHovered(ImGuiHoveredFlags_ChildWindows | ImGuiHoveredFlags_AllowWhenBlockedByActiveItem) && ImGui::IsMouseHoveringRect(parameters_position, {parameters_position.x + ImGui::GetContentRegionAvail().x, parameters_position.y + body_height});
            ImGui::PushStyleColor(ImGuiCol_ScrollbarGrab, parameters_hovered ? ImGui::GetStyleColorVec4(ImGuiCol_ScrollbarGrab) : ImVec4{0, 0, 0, 0});
            ImGui::BeginChild("Parameters", {0, body_height}, ImGuiChildFlags_AlwaysUseWindowPadding);
            ImGui::PopStyleColor();
            auto& io           = ImGui::GetIO();
            bool manual_scroll = ImGui::IsWindowHovered(ImGuiHoveredFlags_AllowWhenBlockedByActiveItem) && (io.MouseWheel != 0 || ImGui::IsMouseDown(ImGuiMouseButton_Left));
            manual_scroll |= ImGui::IsWindowFocused(ImGuiFocusedFlags_ChildWindows) && !io.WantTextInput && (ImGui::IsKeyPressed(ImGuiKey_PageUp) || ImGui::IsKeyPressed(ImGuiKey_PageDown) || ImGui::IsKeyPressed(ImGuiKey_Home) || ImGui::IsKeyPressed(ImGuiKey_End) || ImGui::IsKeyPressed(ImGuiKey_UpArrow) || ImGui::IsKeyPressed(ImGuiKey_DownArrow));
            if (manual_scroll) view.destination.clear();
            std::vector<std::pair<std::string_view, float>> anchors;

            // ============================================================================
            // Draw Parameters and Animation Curves
            // ============================================================================
            for (auto group_name : groups) {
                if (!anchors.empty()) {
                    ImGui::Dummy({0, 16 * dpi});
                    ImGui::Separator();
                    ImGui::Spacing();
                }
                anchors.emplace_back(group_name, ImGui::GetCursorPosY() - ImGui::GetStyle().WindowPadding.y);
                ImGui::PushID(group_name.data());
                ImGui::PushFont(heading_font, 17);
                ImGui::TextUnformatted(group_name.data());
                ImGui::PopFont();
                ImGui::Spacing();
                float row_width   = ImGui::GetContentRegionAvail().x - 8 * dpi;
                bool stacked      = row_width < 500 * dpi;
                float label_width = stacked ? 0 : row_width - 320 * dpi;
                if (item.kind == node::Kind::color_gradient && group_name == "Gradient") {
                    auto origin = ImGui::GetCursorScreenPos();
                    ImVec2 size{ImGui::GetContentRegionAvail().x, 40 * dpi};
                    ImGui::InvisibleButton("Gradient stops", size, ImGuiButtonFlags_MouseButtonLeft);
                    auto* draw      = ImGui::GetWindowDrawList();
                    int color_space = std::get<int>(item.parameter("color_gradient.color_space").value);
                    for (int i = 0; i < 128; ++i) {
                        auto color = item.gradient.sample(color_space, (i + .5) / 128.0);
                        float x    = origin.x + size.x * i / 128.f;
                        draw->AddRectFilled({x, origin.y}, {origin.x + size.x * (i + 1) / 128.f, origin.y + 25 * dpi}, ImGui::ColorConvertFloat4ToU32({static_cast<float>(color[0]), static_cast<float>(color[1]), static_cast<float>(color[2]), static_cast<float>(color[3])}));
                    }
                    int hit    = -1;
                    auto mouse = ImGui::GetIO().MousePos;
                    for (std::size_t i = 0; i < item.gradient.stops.size(); ++i) {
                        float x    = origin.x + size.x * static_cast<float>(item.gradient.stops[i].position);
                        auto color = ImGui::GetColorU32(static_cast<int>(i) == gradient_stop ? ImGuiCol_SliderGrabActive : ImGuiCol_TextDisabled);
                        draw->AddTriangleFilled({x, origin.y + 26 * dpi}, {x - 5 * dpi, origin.y + 36 * dpi}, {x + 5 * dpi, origin.y + 36 * dpi}, color);
                        if (std::abs(mouse.x - x) < 8 * dpi && mouse.y >= origin.y && mouse.y <= origin.y + size.y) hit = static_cast<int>(i);
                    }
                    if (ImGui::IsItemHovered() && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                        gradient_stop     = hit;
                        dragging_gradient = hit >= 0;
                    }
                    bool add = ImGui::IsItemHovered() && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) && hit < 0;
                    if (dragging_gradient && ImGui::IsMouseDragging(ImGuiMouseButton_Left) && ImGui::GetIO().MouseDelta.x != 0) {
                        project.edit(std::format("{}/gradient/position", item.id));
                        auto index                          = static_cast<std::size_t>(gradient_stop);
                        double minimum                      = index ? item.gradient.stops[index - 1].position : 0;
                        double maximum                      = index + 1 < item.gradient.stops.size() ? item.gradient.stops[index + 1].position : 1;
                        item.gradient.stops[index].position = std::clamp(static_cast<double>((mouse.x - origin.x) / size.x), minimum, maximum);
                        graph.touch(node::Change::simulation);
                    }
                    if (ImGui::IsMouseReleased(ImGuiMouseButton_Left) && dragging_gradient) {
                        dragging_gradient = false;
                        project.finish_edit();
                    }
                    add |= ImGui::SmallButton("Add stop");
                    ImGui::SameLine();
                    ImGui::BeginDisabled(gradient_stop < 0 || item.gradient.stops.size() == 1);
                    bool remove = ImGui::SmallButton("Remove stop");
                    ImGui::EndDisabled();
                    if (add) {
                        double position = ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left) ? std::clamp(static_cast<double>((mouse.x - origin.x) / size.x), 0.0, 1.0) : .5;
                        auto color      = item.gradient.sample(color_space, position);
                        project.remember();
                        auto at       = std::ranges::lower_bound(item.gradient.stops, position, {}, &node::GradientStop::position);
                        gradient_stop = static_cast<int>(at - item.gradient.stops.begin());
                        item.gradient.stops.insert(at, {color, position});
                        graph.touch(node::Change::simulation);
                    }
                    if (remove) {
                        project.remember();
                        item.gradient.stops.erase(item.gradient.stops.begin() + gradient_stop);
                        gradient_stop = -1;
                        graph.touch(node::Change::simulation);
                    }
                    if (gradient_stop >= 0 && static_cast<std::size_t>(gradient_stop) < item.gradient.stops.size()) {
                        auto index      = static_cast<std::size_t>(gradient_stop);
                        auto& stop      = item.gradient.stops[index];
                        double position = stop.position;
                        double minimum  = index ? item.gradient.stops[index - 1].position : 0;
                        double maximum  = index + 1 < item.gradient.stops.size() ? item.gradient.stops[index + 1].position : 1;
                        if (ImGui::DragScalar("Position", ImGuiDataType_Double, &position, .002f, &minimum, &maximum, "%.4f", ImGuiSliderFlags_AlwaysClamp)) {
                            project.edit(std::format("{}/gradient/position", item.id));
                            stop.position = position;
                            graph.touch(node::Change::simulation);
                        }
                        if (ImGui::IsItemDeactivated()) project.finish_edit();
                        std::array<float, 4> color;
                        for (int c = 0; c < 4; ++c) color[c] = static_cast<float>(stop.color[c]);
                        if (ImGui::ColorEdit4("Color", color.data(), ImGuiColorEditFlags_Float | ImGuiColorEditFlags_HDR | ImGuiColorEditFlags_AlphaBar)) {
                            project.edit(std::format("{}/gradient/color", item.id));
                            for (int c = 0; c < 4; ++c) stop.color[c] = color[c];
                            graph.touch(node::Change::simulation);
                        }
                        if (ImGui::IsItemDeactivated()) project.finish_edit();
                    }
                }
                if (group_name == "Output") {
                    for (std::size_t i = 0; i < graph.links.size(); ++i) {
                        auto& link = graph.links[i];
                        if (link.source != item.id || link.parameter.empty()) continue;
                        const auto& target = graph.nodes[graph.node_index(link.target)];
                        ImGui::PushID(static_cast<int>(i));
                        auto label = node::Definition::parameter_layout(target, link.parameter).label;
                        ImGui::Text("%s / %s", target.name.c_str(), label.empty() ? link.parameter.c_str() : label.data());
                        auto& driven = graph.nodes[graph.node_index(link.target)].parameter(link.parameter);
                        auto impact  = node::Definition::parameter_change(target.kind, link.parameter);
                        auto bounds  = driven.modulation_bounds;
                        bool changed = false;
                        for (int c = 0; c < 3; ++c) {
                            ImGui::PushID(c);
                            ImGui::SetNextItemWidth(-1);
                            changed |= ImGui::DragScalarN("##bounds", ImGuiDataType_Double, bounds[c].data(), 2, .01f);
                            if (ImGui::IsItemDeactivated()) project.finish_edit();
                            ImGui::PopID();
                        }
                        if (changed) {
                            project.edit(std::format("{}/bounds/{}", link.target, link.parameter), impact);
                            driven.modulation_bounds = bounds;
                            graph.touch(impact);
                        }
                        if (ImGui::SmallButton("Disconnect")) {
                            project.remember(impact, true);
                            graph.disconnect(i);
                            nodes.selected_link = std::numeric_limits<std::size_t>::max();
                            ImGui::PopID();
                            break;
                        }
                        ImGui::Separator();
                        ImGui::PopID();
                    }
                }
                if (item.kind == node::Kind::simulation && group_name == "Domain") {
                    auto size = std::get<std::array<int, 4>>(item.parameter("grid_size").value);
                    ImGui::TextDisabled("Current Size   %d x %d x %d", (size[0] + 31) / 32 * 32, (size[1] + 31) / 32 * 32, (size[2] + 31) / 32 * 32);
                }
                if (item.kind == node::Kind::simulation && group_name == "Projection") {
                    constexpr std::array<const char*, 4> names{"Fast", "Balanced", "Accurate", "Extreme"};
                    int selected = -1;
                    for (int preset = 0; preset < 4; ++preset) {
                        bool matches = true;
                        for (int field = 0; field < 8; ++field) matches &= node::Parameter::components(item.parameter(node::projection_parameters[field]).value)[0] == node::projection_presets[preset][field];
                        if (matches) selected = preset;
                    }
                    ImGui::TextDisabled("QUALITY");
                    auto origin = ImGui::GetCursorScreenPos();
                    if (!stacked) ImGui::AlignTextToFramePadding();
                    ImGui::TextDisabled("Preset");
                    if (!stacked) ImGui::SameLine(0, 0);
                    ImGui::SetCursorScreenPos({origin.x + label_width, stacked ? ImGui::GetCursorScreenPos().y : origin.y});
                    ImGui::SetNextItemWidth(row_width - label_width - 64 * dpi);
                    if (ImGui::BeginCombo("##projection_quality", selected == -1 ? "Custom" : names[selected])) {
                        for (int preset = 0; preset < 4; ++preset)
                            if (ImGui::Selectable(names[preset], selected == preset)) {
                                project.remember();
                                graph.apply_projection_preset(item.id, preset);
                            }
                        ImGui::EndCombo();
                    }
                }
                std::vector<std::pair<int, std::size_t>> parameters;
                bool projection = item.kind == node::Kind::simulation && group_name == "Projection";
                for (std::size_t p = 0; p < item.parameters.size(); ++p) {
                    const auto& parameter = item.parameters[p];
                    if (item.kind == node::Kind::output && !parameter.key.starts_with("modulations.")) {
                        if (!colored_smoke && parameter.key.contains("colored_smoke")) continue;
                        if (colored_smoke && (parameter.key.contains("temperature") || parameter.key.contains("fuel") || parameter.key.contains("flames"))) continue;
                    }
                    auto layout = node::Definition::parameter_layout(item, parameter.key);
                    if (layout.label.empty() || layout.group != group_name) continue;
                    int section = 0;
                    if (projection) {
                        if (parameter.key == "projection_control_mode") section = 0;
                        else if (parameter.key.ends_with("iterations") || parameter.key.ends_with("cycles")) section = 1;
                        else if (parameter.key.ends_with("weight")) section = 2;
                        else if (parameter.key == "pressure.reuse_solution" || parameter.key == "pressure.prevent_velocity_leakage") section = 3;
                        else section = 4;
                    }
                    parameters.emplace_back(section, p);
                }
                std::ranges::stable_sort(parameters, {}, &std::pair<int, std::size_t>::first);
                int previous_section = projection ? 0 : -1;
                for (auto [section, p] : parameters) {
                    auto& parameter = item.parameters[p];
                    auto layout     = node::Definition::parameter_layout(item, parameter.key);
                    if (projection && section != previous_section) {
                        constexpr const char* names[]{"", "ITERATIONS", "WEIGHTS", "SAFEGUARDS", "FILTERING"};
                        ImGui::Spacing();
                        ImGui::PushFont(heading_font, 15);
                        ImGui::TextDisabled("%s", names[section]);
                        ImGui::PopFont();
                        previous_section = section;
                    }
                    ImGui::PushID(static_cast<int>(p));
                    auto impact          = node::Definition::parameter_change(item.kind, parameter.key);
                    auto deferred        = std::ranges::find_if(project.pending, [&](const auto& value) { return value.node_id == item.id && value.key == parameter.key; });
                    auto driver          = std::ranges::find_if(graph.links, [&](const auto& edge) { return edge.target == item.id && edge.parameter == parameter.key; });
                    bool driven          = driver != graph.links.end();
                    bool animated        = !parameter.automation.empty();
                    bool pending         = deferred != project.pending.end();
                    bool pressure_locked = item.kind == node::Kind::simulation && std::get<bool>(item.parameter("pressure.prevent_velocity_leakage").value) && (parameter.key == "pressure.multigrid_cycles" || parameter.key == "pressure.solve_iterations" || parameter.key == "pressure.smooth_weight" || parameter.key == "pressure.solve_weight");
                    node::Value edited   = pending ? deferred->value : driven && live_parameters ? (*live_parameters)[p] : parameter.value;
                    auto row             = ImGui::GetCursorScreenPos();
                    ImGui::BeginGroup();
                    if (!stacked) ImGui::AlignTextToFramePadding();
                    ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(pending ? ImGuiCol_Text : ImGuiCol_TextDisabled));
                    ImGui::PushTextWrapPos(stacked ? 0 : ImGui::GetCursorPosX() + label_width - 12 * dpi);
                    ImGui::TextUnformatted(layout.label.data());
                    ImGui::PopTextWrapPos();
                    ImGui::PopStyleColor();
                    if (stacked) ImGui::SetCursorPosY(ImGui::GetCursorPosY() - 4 * dpi);
                    else ImGui::SameLine(0, 0);
                    float control_x = row.x + (stacked ? 0 : label_width);
                    ImGui::SetCursorScreenPos({control_x, stacked ? ImGui::GetCursorScreenPos().y : row.y});
                    float status_width  = (driven || animated ? 56 : 28) * dpi;
                    float control_width = row_width - (stacked ? 0 : label_width) - status_width - 8 * dpi;
                    auto control_origin = ImGui::GetCursorScreenPos();
                    bool deactivated    = false;
                    auto widget         = [&](node::Value& value) {
                        ImGui::SetNextItemWidth(control_width);
                        if (auto expression = std::get_if<std::string>(&value)) {
                            bool changed = ImGui::InputText("##expression", expression);
                            deactivated  = ImGui::IsItemDeactivated();
                            return changed;
                        }
                        auto components = node::Parameter::components(value);
                        bool changed    = false;
                        if (layout.widget == node::Widget::toggle) {
                            bool enabled = components[0] != 0;
                            ImGui::PushFont(nullptr, 14);
                            ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, {3 * dpi, 3 * dpi});
                            ImGui::SetCursorScreenPos({control_origin.x + control_width - 28 * dpi - ImGui::GetFrameHeight(), control_origin.y + 3 * dpi});
                            changed     = ImGui::Checkbox("##value", &enabled);
                            deactivated = ImGui::IsItemDeactivated();
                            ImGui::PopStyleVar();
                            ImGui::PopFont();
                            components.fill(enabled ? 1 : 0);
                        } else if (layout.widget == node::Widget::boundaries) {
                            constexpr const char* names[]{"Ground", "Ceiling", "Wall -X", "Wall +X", "Wall -Y", "Wall +Y"};
                            auto mask = static_cast<unsigned int>(components[0]);
                            float x   = ImGui::GetCursorPosX();
                            ImGui::PushFont(nullptr, 14);
                            ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, {3 * dpi, 3 * dpi});
                            for (int face = 0; face < 6; ++face) {
                                if (face % 2) ImGui::SameLine(x + control_width * .5f);
                                else ImGui::SetCursorPosX(x);
                                bool solid = (mask & (1u << face)) != 0;
                                if (ImGui::Checkbox(names[face], &solid)) {
                                    mask    = (mask & ~(1u << face)) | (static_cast<unsigned int>(solid) << face);
                                    changed = true;
                                }
                                deactivated |= ImGui::IsItemDeactivated();
                            }
                            ImGui::PopStyleVar();
                            ImGui::PopFont();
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
                            int base     = parameter.key == "upscale" ? 1 : 0;
                            int selected = static_cast<int>(components[0]) - base;
                            ImGui::SetNextItemWidth(control_width - 28 * dpi);
                            if (ImGui::BeginCombo("##value", std::string(options[selected]).c_str())) {
                                for (std::size_t i = 0; i < options.size(); ++i)
                                    if (ImGui::Selectable(std::string(options[i]).c_str(), selected == static_cast<int>(i))) {
                                        components.fill(static_cast<double>(i + base));
                                        changed = true;
                                    }
                                ImGui::EndCombo();
                            }
                            deactivated = ImGui::IsItemDeactivated();
                        } else if (layout.widget == node::Widget::color) {
                            std::array<float, 4> color{static_cast<float>(components[0]), static_cast<float>(components[1]), static_cast<float>(components[2]), static_cast<float>(components[3])};
                            bool alpha       = std::holds_alternative<std::array<double, 4>>(value) || std::holds_alternative<std::array<float, 4>>(value);
                            auto color_flags = ImGuiColorEditFlags_Float | ImGuiColorEditFlags_HDR | ImGuiColorEditFlags_AlphaBar | ImGuiColorEditFlags_AlphaPreviewHalf;
                            if (ImGui::ColorButton("##value", {color[0], color[1], color[2], color[3]}, color_flags, {control_width - 28 * dpi, ImGui::GetFrameHeight()})) ImGui::OpenPopup("Color");
                            if (ImGui::BeginPopup("Color")) {
                                ImGui::SetNextItemWidth(260 * dpi);
                                changed     = alpha ? ImGui::ColorPicker4("##color", color.data(), color_flags) : ImGui::ColorPicker3("##color", color.data(), color_flags);
                                deactivated = ImGui::IsItemDeactivated();
                                ImGui::EndPopup();
                            }
                            for (int c = 0; c < (alpha ? 4 : 3); ++c) components[c] = color[c];
                        } else {
                            int count = std::visit(
                                [](const auto& v) {
                                    if constexpr (requires { v.size(); }) return static_cast<int>(v.size());
                                    else return 1;
                                },
                                value);
                            if (parameter.key == "grid_size") count = 3;
                            float unit_width = layout.unit.empty() ? 28 * dpi : std::max(28 * dpi, ImGui::CalcTextSize(layout.unit.data()).x + 12 * dpi);
                            float width      = control_width - unit_width;
                            bool vertical    = count > 1 && width / count < 68 * dpi;
                            bool range       = count == 2 && (parameter.key.contains("range") || parameter.key.contains("threshold") || parameter.key.contains("bounds"));
                            for (auto& component : components) component *= layout.display_scale;
                            for (int c = 0; c < count; ++c) {
                                ImGui::PushID(c);
                                if (c && !vertical) ImGui::SameLine(0, 6 * dpi);
                                if (vertical) ImGui::SetCursorScreenPos({control_origin.x, ImGui::GetCursorScreenPos().y});
                                if (count > 1) {
                                    constexpr const char* axes[]{"X", "Y", "Z", "W"};
                                    ImGui::AlignTextToFramePadding();
                                    ImGui::TextDisabled("%s", range ? (c ? "Max" : "Min") : axes[c]);
                                    ImGui::SameLine(0, 5 * dpi);
                                }
                                float component_width = (vertical ? width : (width - (count - 1) * 6 * dpi) / count) - (count > 1 ? (range ? 30 : 14) * dpi : 0);
                                ImGui::SetNextItemWidth(component_width);
                                bool integral = std::holds_alternative<int>(value) || std::holds_alternative<unsigned int>(value) || std::holds_alternative<std::array<int, 4>>(value);
                                changed |= ImGui::DragScalar("##value", ImGuiDataType_Double, &components[c], integral ? 1.f : .01f, nullptr, nullptr, integral ? "%.0f" : "%.5g");
                                deactivated |= ImGui::IsItemDeactivated();
                                ImGui::PopID();
                            }
                            if (!layout.unit.empty()) {
                                ImGui::SameLine(0, 10 * dpi);
                                ImGui::AlignTextToFramePadding();
                                ImGui::TextDisabled("%s", layout.unit.data());
                            }
                            for (auto& component : components) component /= layout.display_scale;
                        }
                        if (changed) value = node::Parameter::from_components(value, components);
                        return changed;
                    };
                    ImGui::BeginDisabled(driven || pressure_locked);
                    bool changed = widget(edited);
                    ImGui::EndDisabled();
                    float control_bottom = ImGui::GetItemRectMax().y;
                    if (changed) {
                        if (impact == node::Change::reset) {
                            project.edit(std::format("{}/{}", item.id, parameter.key), std::nullopt);
                            if (deferred == project.pending.end()) project.pending.push_back({item.id, parameter.key, edited});
                            else deferred->value = edited;
                        } else {
                            project.edit(std::format("{}/{}", item.id, parameter.key), impact);
                            if ((item.kind == node::Kind::simulation || item.kind == node::Kind::shading) && parameter.key == "adv_mode" && std::get<bool>(edited)) {
                                std::vector<node::Value> values;
                                for (const auto& entry : item.parameters) values.push_back(entry.value);
                                if (item.kind == node::Kind::simulation) item.evaluate_combustion(values);
                                else item.evaluate_shading(values);
                                for (std::size_t index = 0; index < values.size(); ++index) item.parameters[index].value = values[index];
                            }
                            parameter.value = edited;
                            graph.touch(impact);
                        }
                    }
                    if (deactivated) project.finish_edit();
                    if (driven || animated) {
                        ImGui::SetCursorScreenPos({row.x + row_width - 56 * dpi, control_origin.y});
                        ImGui::PushStyleColor(ImGuiCol_Button, {0, 0, 0, 0});
                        if (ImGui::Button(driven ? ">" : "~", {24 * dpi, ImGui::GetFrameHeight()})) {
                            if (driven) {
                                nodes.selection        = {driver->source};
                                nodes.reveal_requested = true;
                            } else {
                                automation_parameter = automation_parameter == parameter.key ? "" : parameter.key;
                                automation_channel   = 0;
                            }
                        }
                        ImGui::PopStyleColor();
                        if (ImGui::IsItemHovered()) {
                            std::string status = driven ? "Driven by " + graph.nodes[graph.node_index(driver->source)].name + "\nClick to locate source" : "Animated\nClick to edit curve";
                            if (live_parameters) {
                                const auto& value = (*live_parameters)[p];
                                int count         = std::visit(
                                    [](const auto& v) {
                                        if constexpr (requires { v.size(); }) return static_cast<int>(v.size());
                                        else return 1;
                                    },
                                    value);
                                if (!std::holds_alternative<std::string>(value)) {
                                    auto values = node::Parameter::components(value);
                                    status += "\nCurrent: ";
                                    for (int c = 0; c < count; ++c) status += std::format("{}{:.5g}", c ? " / " : "", values[c] * layout.display_scale);
                                    if (!layout.unit.empty()) status += " " + std::string(layout.unit);
                                }
                            }
                            ImGui::SetTooltip("%s", status.c_str());
                        }
                    }
                    ImGui::SetCursorScreenPos({row.x + row_width - 24 * dpi, control_origin.y});
                    const auto& default_value = defaults[p].value;
                    bool modified             = edited != default_value;
                    if (modified) {
                        if (ImGui::InvisibleButton("Reset parameter", {24 * dpi, ImGui::GetFrameHeight()})) {
                            if (impact == node::Change::reset) {
                                project.remember(std::nullopt);
                                deferred = std::ranges::find_if(project.pending, [&](const auto& entry) { return entry.node_id == item.id && entry.key == parameter.key; });
                                if (deferred == project.pending.end()) project.pending.push_back({item.id, parameter.key, default_value});
                                else deferred->value = default_value;
                            } else {
                                project.remember(impact);
                                parameter.value = default_value;
                                graph.touch(impact);
                            }
                        }
                    } else ImGui::Dummy({24 * dpi, ImGui::GetFrameHeight()});
                    bool reset_hovered = modified && ImGui::IsItemHovered();
                    bool reset_active  = modified && ImGui::IsItemActive();
                    bool row_hovered   = ImGui::IsMouseHoveringRect(row, {row.x + row_width, std::max(control_bottom, ImGui::GetItemRectMax().y)});
                    auto* draw         = ImGui::GetWindowDrawList();
                    ImVec2 center{row.x + row_width - 12 * dpi, control_origin.y + ImGui::GetFrameHeight() * .5f};
                    auto color = ImGui::GetColorU32(reset_hovered || reset_active ? ImGuiCol_Text : ImGuiCol_TextDisabled, row_hovered || reset_active ? 1.f : .45f);
                    if (modified) {
                        draw->PathArcTo(center, 5 * dpi, -.5f * std::numbers::pi_v<float>, std::numbers::pi_v<float>, 20);
                        draw->PathStroke(color, 1.2f * dpi);
                        draw->PathLineTo({center.x + 2 * dpi, center.y - 7 * dpi});
                        draw->PathLineTo({center.x - .5f * dpi, center.y - 5 * dpi});
                        draw->PathLineTo({center.x + 2 * dpi, center.y - 2.5f * dpi});
                        draw->PathStroke(color, 1.2f * dpi);
                    }
                    if (pending) draw->AddCircleFilled({row.x + row_width - 3 * dpi, control_origin.y + 4 * dpi}, 1.5f * dpi, ImGui::GetColorU32(ImGuiCol_Text), 8);
                    ImGui::SetCursorScreenPos({row.x, std::max(control_bottom, control_origin.y + ImGui::GetFrameHeight())});
                    ImGui::Dummy({0, 0});
                    ImGui::EndGroup();
                    if (row_hovered && pressure_locked && !reset_hovered) ImGui::SetTooltip("Controlled by Prevent Velocity Leakage.");
                    else if (row_hovered && pending && !reset_hovered) ImGui::SetTooltip("Pending change. Apply & Restart resets the simulation.");
                    if (automation_parameter == parameter.key && !parameter.automation.empty()) {
                        ImGui::Spacing();
                        if (parameter.automation.size() > 1 && ImGui::BeginTabBar("Channels")) {
                            constexpr const char* axes[]{"X", "Y", "Z", "W"};
                            for (std::size_t c = 0; c < parameter.automation.size(); ++c)
                                if (ImGui::BeginTabItem(axes[c])) {
                                    automation_channel = static_cast<int>(c);
                                    ImGui::EndTabItem();
                                }
                            ImGui::EndTabBar();
                        }
                        auto& curve = parameter.automation[automation_channel];
                        curve_editor.draw(curve, project, dpi, "", false, impact, std::format("{}/{}", parameter.key, automation_channel), time);
                        int repeat = curve.repeat;
                        ImGui::SetNextItemWidth(180 * dpi);
                        if (ImGui::Combo("Repeat", &repeat, "None\0Repeat\0Ping pong\0")) {
                            project.remember(impact);
                            curve.repeat = repeat;
                            graph.touch(impact);
                        }
                        ImGui::Spacing();
                    }
                    ImGui::PopID();
                }
                for (std::size_t i = 0; i < item.curves.size(); ++i) {
                    auto layout = node::Definition::curve_layout(item, i);
                    if (layout.group == group_name && !layout.label.empty() && ImGui::CollapsingHeader(layout.label.data())) curve_editor.draw(item.curves[i], project, dpi, "", true, item.kind == node::Kind::output ? node::Change::volume : node::Change::simulation);
                }
                ImGui::PopID();
            }
            float position = ImGui::GetScrollY(), maximum = ImGui::GetScrollMaxY();
            if (!view.destination.empty()) {
                auto anchor    = std::ranges::find(anchors, view.destination, &std::pair<std::string_view, float>::first);
                float target   = std::floor(std::clamp(anchor->second, 0.f, maximum));
                float distance = target - position;
                float step     = std::min(std::abs(distance), std::ceil(std::abs(distance) * (1 - std::exp(-22 * std::min(io.DeltaTime, 1.f / 30)))));
                float next     = position + std::copysign(step, distance);
                ImGui::SetScrollY(next);
                scrolling |= next != position;
            } else if (!anchors.empty()) {
                auto active = anchors.front().first;
                for (const auto& [group_name, offset] : anchors)
                    if (offset <= position + 12 * dpi) active = group_name;
                if (maximum > 0 && position >= maximum - .5f) active = anchors.back().first;
                scrolling |= view.group != active;
                view.group = active;
            }
            view.scroll = position / dpi;
            ImGui::EndChild();
            ImGui::PopStyleVar();
            ImGui::PopID();
        }

        // ============================================================================
        // Confirm Changes That Restart the Simulation
        // ============================================================================
        if (!project.pending.empty()) {
            ImGui::SetCursorPosY(ImGui::GetWindowSize().y - ImGui::GetStyle().WindowPadding.y - 42 * dpi);
            ImGui::Separator();
            ImGui::Spacing();
            ImGui::AlignTextToFramePadding();
            ImGui::TextDisabled("%zu pending", project.pending.size());
            float right = ImGui::GetWindowSize().x - ImGui::GetStyle().WindowPadding.x;
            ImGui::SameLine(right - 230 * dpi);
            if (ImGui::Button("Discard", {76 * dpi, 30 * dpi})) project.cancel_pending();
            ImGui::SameLine(0, 10 * dpi);
            if (ImGui::Button("Apply & Restart", {144 * dpi, 30 * dpi})) project.apply_pending();
        }
        ImGui::End();
        ImGui::PopFont();
        ImGui::PopStyleColor(3);
        ImGui::PopStyleVar(4);
    }
}
