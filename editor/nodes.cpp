module;
#include <graph.cuh>
#include <imgui.h>
module editor.nodes;
import std;
namespace editor {
    void NodeEditor::remember(const node::Graph& graph) {
        undo.push_back(graph);
        if (undo.size() > 32) undo.erase(undo.begin());
        redo.clear();
        modified = true;
    }
    void NodeEditor::draw(node::Graph& graph, float dpi, bool paused, const std::string& execution_error) {
        auto& io    = ImGui::GetIO();
        float width = io.DisplaySize.x, height = io.DisplaySize.y;
        constexpr auto flags  = ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse;
        float workspace_width = std::clamp(width * workspace_fraction, 360 * dpi, width * .54f);
        float split           = width - workspace_width;
        ImGui::SetNextWindowPos({split - 3 * dpi, 14 * dpi});
        ImGui::SetNextWindowSize({6 * dpi, height - 14 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 0});
        ImGui::Begin("Workspace split", nullptr, flags | ImGuiWindowFlags_NoBackground);
        ImGui::InvisibleButton("split", {6 * dpi, height - 14 * dpi});
        if (ImGui::IsItemHovered() || ImGui::IsItemActive()) ImGui::SetMouseCursor(ImGuiMouseCursor_ResizeEW);
        if (ImGui::IsItemActive()) workspace_fraction = std::clamp(workspace_fraction - io.MouseDelta.x / width, .28f, .54f);
        ImGui::End();
        ImGui::PopStyleVar();
        workspace_width = std::clamp(width * workspace_fraction, 360 * dpi, width * .54f);
        split           = width - workspace_width;
        viewport        = {0, 0, split, height};
        drawer          = {split + 12 * dpi, height - std::clamp(height * drawer_fraction, 220 * dpi, height * .68f) - 12 * dpi, workspace_width - 24 * dpi, std::clamp(height * drawer_fraction, 220 * dpi, height * .68f)};
        auto restore    = [&](std::vector<node::Graph>& from, std::vector<node::Graph>& to) {
            if (from.empty()) return;
            to.push_back(graph);
            auto topology = graph.topology_revision, simulation = graph.simulation_revision, rendering = graph.render_revision, reset = graph.reset_revision;
            graph = std::move(from.back());
            from.pop_back();
            graph.topology_revision   = topology + 1;
            graph.simulation_revision = simulation + 1;
            graph.render_revision     = rendering + 1;
            graph.reset_revision      = reset;
            pending.clear();
            selected_curve.clear();
            selected_curve_key = -1;
            dragging_curve = editing_curve = false;
            frame_requested                = true;
            modified                       = true;
        };
        if (!io.WantTextInput && ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_Z)) restore(undo, redo);
        if (!io.WantTextInput && ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_Y)) restore(redo, undo);
        if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_N)) new_requested = true;
        if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_O)) open_requested = true;
        if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_S)) save_requested = true;
        if (!io.WantTextInput && ImGui::IsKeyPressed(ImGuiKey_R)) reset_requested = true;
        if (!io.WantTextInput && ImGui::IsKeyPressed(ImGuiKey_Z) && !io.KeyCtrl && paused) step_requested = true;
        std::erase_if(selection, [&](auto id) { return std::ranges::find(graph.nodes, id, &node::Node::id) == graph.nodes.end(); });
        std::erase_if(pending, [&](const auto& value) { return std::ranges::find(graph.nodes, value.node_id, &node::Node::id) == graph.nodes.end(); });
        if (connecting && std::ranges::find(graph.nodes, connecting, &node::Node::id) == graph.nodes.end()) connecting = 0;
        if (!io.WantTextInput && ImGui::IsKeyPressed(ImGuiKey_Escape)) {
            connecting  = 0;
            drawer_open = false;
        }
        if (selection.empty() && selected_link >= graph.links.size()) drawer_open = false;
        ImGui::SetNextWindowPos({split + 3 * dpi, 0});
        ImGui::SetNextWindowSize({workspace_width - 3 * dpi, height});
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 0});
        ImGui::Begin("Node Graph", nullptr, flags | ImGuiWindowFlags_NoBringToFrontOnFocus);
        auto* draw = ImGui::GetWindowDrawList();
        draw->AddLine({split + 3 * dpi, 0}, {split + 3 * dpi, height}, IM_COL32(48, 55, 66, 255));
        ImGui::SetCursorPos({18 * dpi, 21 * dpi});
        ImGui::TextUnformatted("Nodes");
        ImGui::SameLine(0, 12 * dpi);
        ImGui::TextDisabled("%zu", graph.nodes.size());
        ImGui::SetCursorPos({workspace_width - 108 * dpi, 15 * dpi});
        ImGui::PushStyleColor(ImGuiCol_Button, {0, 0, 0, 0});
        bool frame_all = ImGui::Button("Fit", {42 * dpi, 28 * dpi}) || frame_requested;
        ImGui::SameLine(0, 7 * dpi);
        bool add_requested = ImGui::Button("+", {28 * dpi, 28 * dpi});
        ImGui::PopStyleColor();
        ImGui::SetCursorPos({0, 54 * dpi});
        ImVec2 origin = ImGui::GetCursorScreenPos(), available = ImGui::GetContentRegionAvail();
        if (!execution_error.empty() || !error.empty()) {
            ImGui::SetCursorPos({16 * dpi, 58 * dpi});
            ImGui::PushTextWrapPos(workspace_width - 16 * dpi);
            ImGui::TextColored({.91f, .59f, .52f, 1}, "%s", execution_error.empty() ? error.c_str() : execution_error.c_str());
            ImGui::PopTextWrapPos();
            origin    = ImGui::GetCursorScreenPos();
            origin.x  = split + 3 * dpi;
            available = {workspace_width - 3 * dpi, height - origin.y};
        }
        bool graph_focused = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
        frame_all |= !io.WantTextInput && graph_focused && ImGui::IsKeyPressed(ImGuiKey_F);
        if (frame_all && !graph.nodes.empty()) {
            ImVec2 minimum{std::numeric_limits<float>::max(), std::numeric_limits<float>::max()}, maximum{-minimum.x, -minimum.y};
            for (const auto& item : graph.nodes) {
                float rows = static_cast<float>(std::max(node::definition(item.kind).inputs.size() + std::ranges::count_if(item.parameters, [](const auto& value) { return value.exposed; }), item.outputs.size()));
                minimum.x  = std::min(minimum.x, item.position[0]);
                minimum.y  = std::min(minimum.y, item.position[1]);
                maximum.x  = std::max(maximum.x, item.position[0] + 190);
                maximum.y  = std::max(maximum.y, item.position[1] + 34 + std::max(1.f, rows) * 24);
            }
            zoom            = std::clamp(std::min((available.x - 44 * dpi) / ((maximum.x - minimum.x) * dpi), (available.y - 48 * dpi) / ((maximum.y - minimum.y) * dpi)), .12f, 1.1f);
            pan             = {(available.x - (maximum.x + minimum.x) * dpi * zoom) * .5f, (available.y - (maximum.y + minimum.y) * dpi * zoom) * .5f};
            frame_requested = false;
        }
        ImGui::InvisibleButton("canvas", available, ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonMiddle | ImGuiButtonFlags_MouseButtonRight);
        bool hovered = ImGui::IsItemHovered();
        draw->PushClipRect(origin, {origin.x + available.x, origin.y + available.y}, true);
        if (hovered && ImGui::IsMouseDragging(ImGuiMouseButton_Middle)) {
            pan.x += io.MouseDelta.x;
            pan.y += io.MouseDelta.y;
        }
        if (hovered && io.MouseWheel != 0) {
            float previous = zoom;
            zoom           = std::clamp(zoom * std::exp(io.MouseWheel * .12f), .12f, 1.6f);
            pan.x          = io.MousePos.x - origin.x - (io.MousePos.x - origin.x - pan.x) * zoom / previous;
            pan.y          = io.MousePos.y - origin.y - (io.MousePos.y - origin.y - pan.y) * zoom / previous;
        }
        float grid = 30 * dpi * std::max(.6f, zoom);
        for (float x = std::fmod(pan.x, grid); x < available.x; x += grid)
            for (float y = std::fmod(pan.y, grid); y < available.y; y += grid) draw->AddRectFilled({origin.x + x, origin.y + y}, {origin.x + x + dpi, origin.y + y + dpi}, IM_COL32(66, 74, 74, 110));
        auto screen       = [&](const node::Node& item) { return ImVec2{origin.x + pan.x + item.position[0] * dpi * zoom, origin.y + pan.y + item.position[1] * dpi * zoom}; };
        auto pin_position = [&](const node::Node& item, node::Port port, const std::string& key, bool output, std::size_t output_index = 0) {
            auto p = screen(item);
            if (zoom < .55f) return ImVec2{p.x + (output ? 190 : 0) * dpi * zoom, p.y + 26 * dpi * zoom};
            if (output) return ImVec2{p.x + 190 * dpi * zoom, p.y + (43 + output_index * 24) * dpi * zoom};
            const auto& inputs = node::definition(item.kind).inputs;
            std::size_t row    = 0;
            if (key.empty()) row = static_cast<std::size_t>(std::ranges::find(inputs, port, &node::PortDefinition::port) - inputs.begin());
            else {
                row = inputs.size();
                for (const auto& parameter : item.parameters) {
                    if (parameter.key == key) break;
                    if (parameter.exposed) ++row;
                }
            }
            return ImVec2{p.x, p.y + (43 + row * 24) * dpi * zoom};
        };
        bool hit = false;
        for (std::size_t i = 0; i < graph.links.size(); ++i) {
            const auto& link   = graph.links[i];
            const auto& source = graph.nodes[node::node_index(graph, link.source)];
            const auto& target = graph.nodes[node::node_index(graph, link.target)];
            auto a = pin_position(source, link.port, {}, true, link.output), b = pin_position(target, link.port, link.parameter, false);
            float reach = std::max(50 * dpi * zoom, std::abs(b.x - a.x) * .45f);
            auto color  = selected_link == i ? IM_COL32(183, 208, 239, 255) : (std::ranges::find(selection, source.id) != selection.end() || std::ranges::find(selection, target.id) != selection.end()) ? node_color(source.outputs[link.output].payload) : IM_COL32(83, 95, 111, 170);
            draw->AddBezierCubic(a, {a.x + reach, a.y}, {b.x - reach, b.y}, b, color, selected_link == i ? 2.1f * dpi : 1.25f * dpi);
            if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                ImVec2 previous = a;
                for (int sample = 1; sample <= 24; ++sample) {
                    float t = sample / 24.f, s = 1 - t;
                    ImVec2 p{s * s * s * a.x + 3 * s * s * t * (a.x + reach) + 3 * s * t * t * (b.x - reach) + t * t * t * b.x, s * s * s * a.y + 3 * s * s * t * a.y + 3 * s * t * t * b.y + t * t * t * b.y};
                    float dx = p.x - previous.x, dy = p.y - previous.y;
                    float q  = std::clamp(((io.MousePos.x - previous.x) * dx + (io.MousePos.y - previous.y) * dy) / (dx * dx + dy * dy + .001f), 0.f, 1.f);
                    float ex = io.MousePos.x - previous.x - q * dx, ey = io.MousePos.y - previous.y - q * dy;
                    if (ex * ex + ey * ey < 36 * dpi * dpi) {
                        selected_link = i;
                        selection.clear();
                        drawer_open  = true;
                        inspected_id = 0;
                        hit          = true;
                    }
                    previous = p;
                }
            }
        }
        std::optional<node::Link> connection;
        for (auto& item : graph.nodes) {
            auto p                 = screen(item);
            const auto& definition = node::definition(item.kind);
            auto payload           = item.kind == node::Kind::render ? node::Payload::render : definition.outputs.front().payload;
            bool active            = item.enabled;
            if (payload == node::Payload::shape || payload == node::Payload::force) active &= std::get<bool>(node::parameter(item, payload == node::Payload::shape ? "shape_active" : "force_active").value);
            auto exposed     = std::ranges::count_if(item.parameters, [](const auto& value) { return value.exposed; });
            float node_width = 190 * dpi * zoom, node_height = (zoom < .55f ? 52.f : 34.f + std::max(1.f, static_cast<float>(std::max(definition.inputs.size() + exposed, item.outputs.size()))) * 24.f) * dpi * zoom;
            if (p.x + node_width < origin.x || p.y + node_height < origin.y || p.x > origin.x + available.x || p.y > origin.y + available.y) continue;
            bool selected  = std::ranges::find(selection, item.id) != selection.end();
            bool over_node = hovered && io.MousePos.x >= p.x && io.MousePos.x <= p.x + node_width && io.MousePos.y >= p.y && io.MousePos.y <= p.y + node_height;
            auto color     = node_color(payload);
            float rounding = 5 * dpi * zoom;
            draw->AddRectFilled(p, {p.x + node_width, p.y + node_height}, !active ? IM_COL32(29, 32, 32, 255) : selected ? IM_COL32(31, 34, 34, 255) : over_node ? IM_COL32(33, 36, 36, 255) : IM_COL32(25, 28, 28, 255), rounding);
            draw->AddRect(p, {p.x + node_width, p.y + node_height}, selected ? IM_COL32(42, 138, 206, 255) : over_node ? IM_COL32(66, 72, 72, 255) : IM_COL32(25, 28, 28, 255), rounding, 0, selected ? 1.5f * dpi : dpi);
            if (zoom >= .4f) {
                ImVec4 clip{p.x + 29 * dpi * zoom, p.y, p.x + node_width - 24 * dpi * zoom, p.y + 32 * dpi * zoom};
                draw->AddText(ImGui::GetFont(), 12.5f * dpi * zoom, {p.x + 29 * dpi * zoom, p.y + 9 * dpi * zoom}, active ? IM_COL32(208, 211, 211, 255) : IM_COL32(105, 111, 111, 255), item.name.c_str(), nullptr, 0, &clip);
                ImVec2 icon{p.x + 15 * dpi * zoom, p.y + 16 * dpi * zoom};
                float r = 7 * dpi * zoom;
                if (payload == node::Payload::simulation && item.kind == node::Kind::simulation) {
                    for (int orbit = 0; orbit < 3; ++orbit) {
                        float rotation = orbit * std::numbers::pi_v<float> / 3;
                        for (int i = 0; i <= 24; ++i) {
                            float t = i * 2 * std::numbers::pi_v<float> / 24;
                            float x = r * std::cos(t), y = .38f * r * std::sin(t);
                            draw->PathLineTo({icon.x + x * std::cos(rotation) - y * std::sin(rotation), icon.y + x * std::sin(rotation) + y * std::cos(rotation)});
                        }
                        draw->PathStroke(IM_COL32(218, 84, 174, 255), ImDrawFlags_Closed, dpi * zoom);
                    }
                } else if (item.kind == node::Kind::force_noise || item.kind == node::Kind::shape_noise) {
                    for (int i = 0; i < 13; ++i) {
                        float angle = i * 2.39996323f, radius = r * std::sqrt(i / 12.f);
                        draw->AddCircleFilled({icon.x + radius * std::cos(angle), icon.y + radius * std::sin(angle)}, dpi * zoom, IM_COL32(104, 188, 229, 255), 6);
                    }
                } else if (payload == node::Payload::emitter) {
                    draw->AddTriangleFilled({icon.x, icon.y - r}, {icon.x - r, icon.y + r * .5f}, {icon.x + r, icon.y + r * .5f}, IM_COL32(87, 224, 179, 255));
                    draw->AddBezierCubic({icon.x - r, icon.y}, {icon.x - r, icon.y + r * 1.3f}, {icon.x + r, icon.y + r * 1.3f}, {icon.x + r, icon.y}, IM_COL32(87, 224, 179, 255), dpi * zoom);
                } else if (item.kind == node::Kind::light) {
                    draw->AddCircleFilled(icon, r * .55f, color, 12);
                    for (int i = 0; i < 8; ++i) {
                        float angle = i * std::numbers::pi_v<float> / 4;
                        draw->AddLine({icon.x + std::cos(angle) * r * .78f, icon.y + std::sin(angle) * r * .78f}, {icon.x + std::cos(angle) * r * 1.2f, icon.y + std::sin(angle) * r * 1.2f}, color, dpi * zoom);
                    }
                } else if (item.kind == node::Kind::camera) {
                    draw->AddRectFilled({icon.x - r, icon.y - r * .55f}, {icon.x + r * .5f, icon.y + r * .55f}, color, dpi * zoom);
                    draw->AddTriangleFilled({icon.x + r * .4f, icon.y}, {icon.x + r * 1.2f, icon.y - r * .6f}, {icon.x + r * 1.2f, icon.y + r * .6f}, color);
                    draw->AddCircleFilled({icon.x - r * .65f, icon.y - r * .95f}, r * .4f, color, 10);
                    draw->AddCircleFilled({icon.x + r * .15f, icon.y - r * .95f}, r * .4f, color, 10);
                } else if (item.kind == node::Kind::shading) {
                    draw->AddCircleFilled(icon, r, color, 20);
                    draw->AddCircleFilled({icon.x - r * .28f, icon.y - r * .25f}, r * .6f, IM_COL32(242, 219, 151, 255), 16);
                } else if (item.kind == node::Kind::scene) {
                    draw->AddTriangle({icon.x, icon.y - r}, {icon.x - r, icon.y + r * .7f}, {icon.x + r, icon.y + r * .7f}, color, dpi * zoom);
                    draw->AddCircleFilled({icon.x, icon.y - r}, r * .24f, IM_COL32(244, 128, 116, 255), 8);
                    draw->AddCircleFilled({icon.x - r, icon.y + r * .7f}, r * .24f, IM_COL32(132, 204, 213, 255), 8);
                    draw->AddCircleFilled({icon.x + r, icon.y + r * .7f}, r * .24f, IM_COL32(201, 198, 223, 255), 8);
                } else if (item.kind == node::Kind::render) {
                    draw->AddRect({icon.x - r, icon.y - r * .65f}, {icon.x + r, icon.y + r * .8f}, color, 0, 0, dpi * zoom);
                    for (int i = 0; i < 4; ++i) draw->AddLine({icon.x - r + i * r * .5f, icon.y - r * .65f}, {icon.x - r + i * r * .5f + r * .4f, icon.y - r * 1.1f}, color, dpi * zoom);
                } else if (item.kind == node::Kind::collider) {
                    draw->AddRectFilled({icon.x - r, icon.y - r * .6f}, {icon.x, icon.y + r * .4f}, color, dpi * zoom);
                    draw->AddCircle({icon.x + r * .35f, icon.y - r * .3f}, r * .62f, color, 12, dpi * zoom);
                    draw->AddLine({icon.x - r * .4f, icon.y - r * 1.1f}, {icon.x + r * .2f, icon.y - r * 1.5f}, color, dpi * zoom);
                } else if (item.kind == node::Kind::shape_burst) {
                    for (int i = 0; i < 3; ++i) {
                        ImVec2 star{icon.x + (i - 1) * r * .7f, icon.y + (i % 2 ? -.6f : .4f) * r};
                        draw->AddLine({star.x - r * .42f, star.y}, {star.x + r * .42f, star.y}, color, dpi * zoom);
                        draw->AddLine({star.x, star.y - r * .42f}, {star.x, star.y + r * .42f}, color, dpi * zoom);
                    }
                } else if (item.kind == node::Kind::shape_transform || item.kind == node::Kind::force_point || item.kind == node::Kind::force_line) {
                    draw->AddLine({icon.x, icon.y + r}, {icon.x, icon.y - r}, color, 2 * dpi * zoom);
                    draw->AddTriangleFilled({icon.x, icon.y - r * 1.2f}, {icon.x - r * .45f, icon.y - r * .4f}, {icon.x + r * .45f, icon.y - r * .4f}, color);
                    if (item.kind != node::Kind::force_line) draw->AddEllipse({icon.x, icon.y + r * .7f}, {r, r * .35f}, color, 0, 16, dpi * zoom);
                } else if (item.kind == node::Kind::force_toroidal || item.kind == node::Kind::force_vorticles || item.kind == node::Kind::force_vector_field) {
                    draw->AddEllipse(icon, {r, r * .5f}, color, -.3f, 20, dpi * zoom);
                    draw->AddEllipse(icon, {r * .5f, r}, color, -.3f, 20, dpi * zoom);
                    draw->AddCircleFilled(icon, r * .25f, color, 8);
                } else if (item.kind == node::Kind::output) {
                    draw->PathLineTo({icon.x, icon.y + r});
                    draw->PathBezierCubicCurveTo({icon.x - r * 1.8f, icon.y}, {icon.x - r * .5f, icon.y - r}, {icon.x - r * .3f, icon.y - r});
                    draw->PathBezierCubicCurveTo({icon.x - r * .2f, icon.y}, {icon.x + r * .8f, icon.y - r * 1.4f}, {icon.x + r * .8f, icon.y - r * .1f});
                    draw->PathBezierCubicCurveTo({icon.x + r * 1.4f, icon.y + r * .5f}, {icon.x + r * .5f, icon.y + r}, {icon.x, icon.y + r});
                    draw->PathFillConcave(IM_COL32(238, 130, 94, 255));
                } else {
                    draw->AddCircle(icon, r, color, 16, dpi * zoom);
                    draw->AddLine({icon.x - r, icon.y}, {icon.x + r, icon.y}, color, dpi * zoom);
                    draw->AddEllipse(icon, {r * .4f, r}, color, 0, 16, dpi * zoom);
                }
                ImVec2 power{p.x + node_width - 13 * dpi * zoom, p.y + 15 * dpi * zoom};
                if (item.kind != node::Kind::render && item.kind != node::Kind::scene) {
                    draw->PathArcTo(power, 5 * dpi * zoom, -.3f * std::numbers::pi_v<float>, 1.3f * std::numbers::pi_v<float>, 16);
                    draw->PathStroke(IM_COL32(100, 112, 112, 255), 0, dpi * zoom);
                    draw->AddLine({power.x, power.y - 7 * dpi * zoom}, {power.x, power.y - 1 * dpi * zoom}, IM_COL32(100, 112, 112, 255), dpi * zoom);
                }
            }

            bool pin_hit = false;
            auto near    = [&](ImVec2 point) {
                float dx = point.x - io.MousePos.x, dy = point.y - io.MousePos.y;
                return dx * dx + dy * dy < 81 * dpi * dpi;
            };
            if (zoom >= .55f) {
                for (std::size_t output_index = 0; output_index < item.outputs.size(); ++output_index) {
                    auto output = pin_position(item, {}, {}, true, output_index);
                    draw->AddCircleFilled(output, 3 * dpi * zoom, IM_COL32(119, 124, 124, 255), 10);
                    auto label     = item.outputs[output_index].name.data();
                    auto text_size = ImGui::CalcTextSize(label);
                    draw->AddText(ImGui::GetFont(), 11.5f * dpi * zoom, {output.x - 10 * dpi * zoom - text_size.x * zoom, output.y - 6 * dpi * zoom}, IM_COL32(135, 142, 142, 255), label);
                    if (hovered && near(output) && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                        connecting        = item.id;
                        connecting_output = output_index;
                        hit = pin_hit = true;
                    }
                }
                auto input_pin = [&](node::Port port, const std::string& key, const char* label, node::Payload type) {
                    auto point      = pin_position(item, port, key, false);
                    bool compatible = !connecting || graph.nodes[node::node_index(graph, connecting)].outputs[connecting_output].payload == type;
                    draw->AddCircleFilled(point, 3 * dpi * zoom, compatible ? IM_COL32(119, 124, 124, 255) : IM_COL32(66, 72, 72, 255), 10);

                    if (zoom >= .62f) {
                        ImVec4 clip{point.x + 10 * dpi * zoom, point.y - 7 * dpi, p.x + node_width * .63f, point.y + 9 * dpi};
                        draw->AddText(ImGui::GetFont(), 11.5f * dpi * zoom, {point.x + 11 * dpi * zoom, point.y - 6 * dpi * zoom}, IM_COL32(135, 142, 142, 255), label, nullptr, 0, &clip);
                    }
                    if (hovered && near(point)) {
                        pin_hit = true;
                        if (zoom < .62f) ImGui::SetTooltip("%s", label);
                        if (ImGui::IsMouseReleased(ImGuiMouseButton_Left) && connecting) connection = node::Link{connecting, item.id, port, key, connecting_output};
                    }
                };
                for (const auto& input : definition.inputs) input_pin(input.port, {}, input.name.data(), input.payload);
                for (const auto& value : item.parameters)
                    if (value.exposed) input_pin({}, value.key, value.key.c_str(), node::Payload::signal);
            }
            if (over_node && item.kind != node::Kind::render && item.kind != node::Kind::scene && io.MousePos.x > p.x + node_width - 25 * dpi * zoom && io.MousePos.y < p.y + 30 * dpi * zoom && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                remember(graph);
                if (payload == node::Payload::shape || payload == node::Payload::force) node::parameter(item, payload == node::Payload::shape ? "shape_active" : "force_active").value = !active;
                else item.enabled = !item.enabled;
                node::touch(graph, node::parameter_change(item.kind, {}));
                pin_hit = hit = true;
            }
            if (over_node && !pin_hit && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                if (!selected) {
                    if (!io.KeyShift) selection.clear();
                    selection.push_back(item.id);
                }
                if (inspected_id != item.id) {
                    inspected_id = item.id;
                    details_tab  = 0;
                    parameter_search.fill(0);
                    asset_input.fill(0);
                    selected_curve.clear();
                    selected_curve_key = -1;
                }
                drawer_open    = true;
                selected_link  = std::numeric_limits<std::size_t>::max();
                drag_candidate = item.id;
                hit            = true;
            }
            if (over_node && ImGui::CalcTextSize(item.name.c_str()).x > node_width - 15 * dpi && !pin_hit && !ImGui::IsAnyMouseDown()) ImGui::SetTooltip("%s", item.name.c_str());
        }
        if (connecting) {
            const auto& item = graph.nodes[node::node_index(graph, connecting)];
            auto p           = pin_position(item, {}, {}, true, connecting_output);
            draw->AddBezierCubic(p, {p.x + 80 * dpi, p.y}, {io.MousePos.x - 80 * dpi, io.MousePos.y}, io.MousePos, IM_COL32(216, 191, 152, 255), 2 * dpi);
        }
        if (connection) {
            try {
                auto before = graph;
                node::connect(graph, std::move(*connection));
                remember(before);
                error.clear();
            } catch (const std::exception& e) {
                error = e.what();
            }
        }
        if (ImGui::IsMouseReleased(ImGuiMouseButton_Left)) {
            connecting     = 0;
            dragging       = false;
            drag_candidate = 0;
        }
        if (drag_candidate && !connecting && !selection.empty() && ImGui::IsMouseDragging(ImGuiMouseButton_Left)) {
            if (!dragging) {
                remember(graph);
                dragging = true;
            }
            for (auto id : selection) {
                auto& item = graph.nodes[node::node_index(graph, id)];
                item.position[0] += io.MouseDelta.x / (dpi * zoom);
                item.position[1] += io.MouseDelta.y / (dpi * zoom);
            }
        }
        if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left) && !hit && !io.KeyShift) {
            selection.clear();
            selected_link = std::numeric_limits<std::size_t>::max();
            drawer_open   = false;
            inspected_id  = 0;
        }
        if (add_requested || (hovered && (ImGui::IsMouseReleased(ImGuiMouseButton_Right) || (!io.WantTextInput && ImGui::IsKeyPressed(ImGuiKey_Tab))))) {
            auto position     = add_requested ? ImVec2{origin.x + available.x * .4f, origin.y + available.y * .3f} : io.MousePos;
            creation_position = {(position.x - origin.x - pan.x) / (dpi * zoom), (position.y - origin.y - pan.y) / (dpi * zoom)};
            node_search.fill(0);
            ImGui::OpenPopup("Add Node");
        }
        draw->PopClipRect();
        if (ImGui::BeginPopup("Add Node")) {
            if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
            ImGui::InputTextWithHint("##search", "Search nodes", node_search.data(), node_search.size());
            ImGui::Separator();
            std::string search(node_search.data());
            std::ranges::transform(search, search.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
            std::string_view category;
            for (const auto& definition : node::definitions()) {
                std::string name(definition.name);
                std::ranges::transform(name, name.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
                if (!search.empty() && name.find(search) == std::string::npos) continue;
                if (category != definition.category) {
                    category = definition.category;
                    ImGui::TextDisabled("%s", category.data());
                }
                if (ImGui::MenuItem(definition.name.data())) {
                    remember(graph);
                    auto& item    = node::add(graph, definition.kind);
                    item.position = {creation_position.x, creation_position.y};
                    selection     = {item.id};
                    inspected_id  = item.id;
                    drawer_open   = true;
                    details_tab   = 0;
                    parameter_search.fill(0);
                    selected_link = std::numeric_limits<std::size_t>::max();
                }
            }
            ImGui::EndPopup();
        }
        if (!io.WantTextInput && graph_focused && ImGui::IsKeyPressed(ImGuiKey_Delete)) {
            if (!selection.empty()) {
                remember(graph);
                node::erase(graph, selection);
                selection.clear();
            } else if (selected_link < graph.links.size()) {
                remember(graph);
                node::disconnect(graph, selected_link);
                selected_link = std::numeric_limits<std::size_t>::max();
            }
        }
        ImGui::End();
        ImGui::PopStyleVar();
    }
    ImU32 node_color(node::Payload type) {
        if (type == node::Payload::shape) return IM_COL32(142, 183, 179, 255);
        if (type == node::Payload::signal) return IM_COL32(185, 166, 205, 255);
        if (type == node::Payload::force) return IM_COL32(126, 183, 218, 255);
        if (type == node::Payload::emitter) return IM_COL32(87, 224, 179, 255);
        if (type == node::Payload::collider) return IM_COL32(219, 91, 96, 255);
        if (type == node::Payload::simulation) return IM_COL32(218, 84, 174, 255);
        if (type == node::Payload::light || type == node::Payload::shading) return IM_COL32(196, 170, 103, 255);
        if (type == node::Payload::camera) return IM_COL32(110, 207, 220, 255);
        if (type == node::Payload::render) return IM_COL32(171, 156, 229, 255);
        return IM_COL32(158, 181, 160, 255);
    }
}
