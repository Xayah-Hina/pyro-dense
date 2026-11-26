/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
#include <imgui.h>
module editor.node_canvas;
import std;
import editor.document;
namespace editor {
    constexpr std::array<std::string_view, 6> section_names{"Modulation", "Shapes", "Sources & Forces", "Simulation", "Volume Processing", "Rendering"};
    constexpr float node_width = 240, node_header_height = 52, node_row_height = 34, node_first_pin = node_header_height + node_row_height * .5f;
    void NodeEditor::draw(Document& project, const Rectangle& rectangle, float dpi, ImFont* heading_font, const std::string& execution_error) {
        auto& graph          = project.graph;
        auto& io             = ImGui::GetIO();
        constexpr auto flags = ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse;
        std::erase_if(selection, [&](auto id) { return std::ranges::find(graph.nodes, id, &node::Node::id) == graph.nodes.end(); });
        std::erase_if(project.pending, [&](const auto& value) { return std::ranges::find(graph.nodes, value.node_id, &node::Node::id) == graph.nodes.end(); });
        for (auto* gesture : {&connecting, &creation_connection})
            if (*gesture && std::ranges::find(graph.nodes, (*gesture)->source ? (*gesture)->source : (*gesture)->target, &node::Node::id) == graph.nodes.end()) gesture->reset();
        ImGui::SetNextWindowPos({rectangle.x, rectangle.y});
        ImGui::SetNextWindowSize({rectangle.width, rectangle.height});
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 0});
        ImGui::Begin("Node Graph", nullptr, flags | ImGuiWindowFlags_NoBringToFrontOnFocus);
        bool picker_open = ImGui::IsPopupOpen("Add Node");
        if (!picker_open) {
            creation_connection.reset();
            node_choices.clear();
            expanded_kind.reset();
            node_destination = {};
        }
        if (!picker_open && !io.WantTextInput && ImGui::IsKeyPressed(ImGuiKey_Escape)) connecting.reset();
        if (!picker_open && !ImGui::IsMouseDown(ImGuiMouseButton_Left) && !ImGui::IsMouseReleased(ImGuiMouseButton_Left)) connecting.reset();
        auto* draw = ImGui::GetWindowDrawList();
        draw->ChannelsSplit(2);
        draw->ChannelsSetCurrent(1);
        ImGui::SetCursorPos({16 * dpi, 13 * dpi});
        ImGui::PushFont(heading_font, 16);
        ImGui::TextUnformatted("Nodes");
        ImGui::PopFont();
        draw->ChannelsSetCurrent(0);
        bool graph_focused   = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows) && !ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopupId | ImGuiPopupFlags_AnyPopupLevel);
        bool locate_selected = !io.WantTextInput && graph_focused && ImGui::IsKeyPressed(ImGuiKey_F);
        constexpr std::array zoom_levels{.8f, 1.f, 1.2f};
        float zoom = zoom_levels[zoom_level];
        if (view_dpi != 0 && view_dpi != dpi) {
            pan.x *= dpi / view_dpi;
            pan.y *= dpi / view_dpi;
        }
        if (!io.WantTextInput && graph_focused) {
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_C)) project.copy(selection);
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_V)) {
                selection        = project.paste();
                selected_link    = std::numeric_limits<std::size_t>::max();
                reveal_requested = true;
            }
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_D) && !selection.empty()) {
                auto nodes = std::move(project.clipboard_nodes);
                auto links = std::move(project.clipboard_links);
                project.copy(selection);
                selection               = project.paste();
                project.clipboard_nodes = std::move(nodes);
                project.clipboard_links = std::move(links);
                selected_link           = std::numeric_limits<std::size_t>::max();
                reveal_requested        = true;
            }
        }

        // ============================================================================
        // Update Node Layout and Canvas Navigation
        // ============================================================================
        const bool geometry_changed = arrangement.topology_revision != graph.topology_revision || arrangement.nodes.size() != graph.nodes.size() || std::ranges::any_of(graph.nodes, [&](const node::Node& item) { return arrangement.nodes.at(item.id).height != node_height(item); });
        if (geometry_changed) {
            std::uint64_t anchor = selection.empty() ? 0 : selection.front();
            auto previous        = arrangement.nodes.find(anchor);
            std::optional<Rectangle> before;
            if (previous != arrangement.nodes.end()) before = previous->second;
            arrange(graph);
            if (!focus_requested && arrangement.nodes.contains(anchor)) {
                const auto& bounds = arrangement.nodes.at(anchor);
                if (before) {
                    pan.x += (before->x - bounds.x) * dpi * zoom;
                    pan.y += (before->y - bounds.y) * dpi * zoom;
                } else reveal_requested = true;
            }
        }
        auto default_node = std::ranges::find(graph.nodes, node::Kind::simulation, &node::Node::kind);
        if (default_node == graph.nodes.end()) default_node = graph.nodes.begin();
        if (focus_requested && default_node != graph.nodes.end()) {
            selection        = {default_node->id};
            locate_selected  = true;
            reveal_requested = true;
            focus_requested  = false;
        }
        std::uint64_t locate_node = locate_selected ? (selection.empty() ? (default_node == graph.nodes.end() ? 0 : default_node->id) : selection.front()) : 0;
        ImGui::SetCursorPos({0, Layout::drag_height * dpi});
        ImVec2 origin = ImGui::GetCursorScreenPos(), available = ImGui::GetContentRegionAvail();
        bool resized            = view_size.x != available.x || view_size.y != available.y || view_dpi != dpi;
        view_size               = available;
        view_dpi                = dpi;
        bool canvas_pressed     = ImGui::InvisibleButton("canvas", available, ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonMiddle | ImGuiButtonFlags_MouseButtonRight);
        bool hovered            = ImGui::IsItemHovered();
        bool dragging_canvas    = ImGui::IsItemActive() && ImGui::IsMouseDragging(ImGuiMouseButton_Middle);
        const auto& graph_error = execution_error.empty() ? error : execution_error;
        Rectangle error_area{origin.x + 12 * dpi, origin.y + available.y - 66 * dpi, available.x - 24 * dpi, 54 * dpi};
        if (!graph_error.empty() && error_area.contains(io.MousePos.x, io.MousePos.y)) hovered = false;
        draw->PushClipRect(origin, {origin.x + available.x, origin.y + available.y}, true);
        ImVec2 scroll_start = pan;
        bool scrolling      = dragging_canvas;
        if (dragging_canvas) {
            pan.x += io.MouseDelta.x;
            pan.y += io.MouseDelta.y;
            ImGui::SetMouseCursor(ImGuiMouseCursor_Hand);
        }
        if (hovered && !io.WantTextInput) {
            ImGui::SetItemKeyOwner(ImGuiKey_MouseWheelY);
            ImGui::SetItemKeyOwner(ImGuiKey_MouseWheelX);
            if (io.KeyCtrl && io.MouseWheel != 0) {
                zoom_level     = std::clamp(zoom_level + (io.MouseWheel > 0 ? 1 : -1), 0, 2);
                float previous = zoom;
                zoom           = zoom_levels[zoom_level];
                pan.x          = io.MousePos.x - origin.x - (io.MousePos.x - origin.x - pan.x) * zoom / previous;
                pan.y          = io.MousePos.y - origin.y - (io.MousePos.y - origin.y - pan.y) * zoom / previous;
            } else if (!io.KeyCtrl) {
                scrolling |= io.MouseWheelH != 0 || io.MouseWheel != 0;
                pan.x += io.MouseWheelH * 64 * dpi;
                if (io.KeyShift) pan.x += io.MouseWheel * 64 * dpi;
                else pan.y += io.MouseWheel * 64 * dpi;
            }
        }
        if (connecting && !picker_open && hovered && ImGui::IsMouseDragging(ImGuiMouseButton_Left)) {
            scrolling  = true;
            float edge = 32 * dpi, speed = 480 * dpi * std::min(io.DeltaTime, 1.f / 30);
            pan.x += speed * (std::clamp((origin.x + edge - io.MousePos.x) / edge, 0.f, 1.f) - std::clamp((io.MousePos.x - origin.x - available.x + edge) / edge, 0.f, 1.f));
            pan.y += speed * (std::clamp((origin.y + edge - io.MousePos.y) / edge, 0.f, 1.f) - std::clamp((io.MousePos.y - origin.y - available.y + edge) / edge, 0.f, 1.f));
        }
        float scale = dpi * zoom;
        ImVec2 margin{std::min(24 * dpi, std::max(0.f, (available.x - node_width * scale) * .5f)), std::min(24 * dpi, std::max(0.f, (available.y - node_header_height * scale) * .5f))};
        bool reveal_selection = std::exchange(reveal_requested, false);
        auto target_id        = locate_node ? locate_node : (reveal_selection || geometry_changed || resized) && !selection.empty() ? selection.front() : 0;
        if (target_id) {
            const auto& bounds = arrangement.nodes.at(target_id);
            ImVec2 size{bounds.width * scale, std::min(bounds.height * scale, available.y - 2 * margin.y)};
            if (locate_node) pan = {(available.x - size.x) * .5f - bounds.x * scale, (available.y - size.y) * .5f - bounds.y * scale};
            else {
                pan.x = std::clamp(pan.x, margin.x - bounds.x * scale, available.x - margin.x - (bounds.x + bounds.width) * scale);
                if (!reveal_selection && bounds.height * scale > available.y - 2 * margin.y) pan.y = std::clamp(pan.y, margin.y - (bounds.y + bounds.height - node_header_height) * scale, available.y - margin.y - (bounds.y + node_header_height) * scale);
                else pan.y = std::clamp(pan.y, margin.y - bounds.y * scale, available.y - margin.y - bounds.y * scale - size.y);
            }
        }
        if (default_node != graph.nodes.end()) {
            ImVec2 minimum{std::numeric_limits<float>::max(), std::numeric_limits<float>::max()}, maximum{-minimum.x, -minimum.y};
            for (const auto& [id, bounds] : arrangement.nodes) {
                minimum.x = std::min(minimum.x, bounds.x);
                minimum.y = std::min(minimum.y, bounds.y);
                maximum.x = std::max(maximum.x, bounds.x + bounds.width);
                maximum.y = std::max(maximum.y, bounds.y + bounds.height);
            }
            for (const auto& section : arrangement.sections)
                if (section.width) minimum.y = std::min(minimum.y, section.y);
            ImVec2 lower{available.x - margin.x - maximum.x * scale, available.y - margin.y - maximum.y * scale};
            ImVec2 upper{margin.x - minimum.x * scale, margin.y - minimum.y * scale};
            if (lower.x > upper.x) lower.x = upper.x = (available.x - (minimum.x + maximum.x) * scale) * .5f;
            if (lower.y > upper.y) lower.y = upper.y = (available.y - (minimum.y + maximum.y) * scale) * .5f;
            pan            = {std::clamp(pan.x, lower.x, upper.x), std::clamp(pan.y, lower.y, upper.y)};
            ImVec2 nearest = pan;
            float distance = std::numeric_limits<float>::max();
            ImVec2 movement{pan.x - scroll_start.x, pan.y - scroll_start.y}, forward = pan;
            float forward_distance = std::numeric_limits<float>::max();
            for (const auto& [id, bounds] : arrangement.nodes) {
                ImVec2 candidate{std::clamp(pan.x, std::max(lower.x, margin.x - bounds.x * scale), std::min(upper.x, available.x - margin.x - (bounds.x + bounds.width) * scale)), std::clamp(pan.y, std::max(lower.y, margin.y - (bounds.y + bounds.height - node_header_height) * scale), std::min(upper.y, available.y - margin.y - (bounds.y + node_header_height) * scale))};
                float dx = candidate.x - pan.x, dy = candidate.y - pan.y;
                float squared = dx * dx + dy * dy;
                if (squared < distance) {
                    distance = squared;
                    nearest  = candidate;
                }
                if (scrolling && !target_id && (movement.x != 0 || movement.y != 0) && dx * movement.x + dy * movement.y >= 0 && squared < forward_distance) {
                    forward_distance = squared;
                    forward          = candidate;
                }
                if (squared == 0) break;
            }
            pan = distance != 0 && forward_distance != std::numeric_limits<float>::max() ? forward : nearest;
        } else pan = {};
        float grid = 32 * scale;
        for (float x = std::fmod(pan.x, grid); x < available.x; x += grid)
            for (float y = std::fmod(pan.y, grid); y < available.y; y += grid) draw->AddRectFilled({origin.x + x, origin.y + y}, {origin.x + x + dpi, origin.y + y + dpi}, ImGui::GetColorU32(ImGuiCol_Border, .18f));
        auto screen = [&](const node::Node& item) {
            const auto& bounds = arrangement.nodes.at(item.id);
            return ImVec2{origin.x + pan.x + bounds.x * dpi * zoom, origin.y + pan.y + bounds.y * dpi * zoom};
        };
        auto pin_position = [&](const node::Node& item, node::Port port, const std::string& key, bool output, std::size_t output_index = 0) {
            auto p = screen(item);
            if (output) return ImVec2{p.x + node_width * dpi * zoom, p.y + (node_first_pin + output_index * node_row_height) * dpi * zoom};
            return ImVec2{p.x, p.y + input_offset(item, port, key) * dpi * zoom};
        };
        auto can_connect = [&](const node::Link& link) {
            if (link.source == link.target) return false;
            const auto& source = graph.nodes[graph.node_index(link.source)];
            const auto& target = graph.nodes[graph.node_index(link.target)];
            if (!node::Definition::accepts_input(source.kind, link.output, target.kind, link.port, link.parameter)) return false;
            if (!link.parameter.empty() && node::Definition::parameter_change(target.kind, link.parameter) == node::Change::reset) return false;
            if (std::ranges::any_of(graph.links, [&](const auto& edge) { return edge.source == link.source && edge.target == link.target && edge.port == link.port && edge.parameter == link.parameter && edge.output == link.output; })) return false;
            std::vector<std::uint64_t> pending{link.target};
            std::vector<bool> visited(graph.nodes.size());
            while (!pending.empty()) {
                auto id = pending.back();
                pending.pop_back();
                if (id == link.source) return false;
                auto index = graph.node_index(id);
                if (visited[index]) continue;
                visited[index] = true;
                for (const auto& edge : graph.links)
                    if (edge.source == id) pending.push_back(edge.target);
            }
            return true;
        };
        auto draw_node_icon = [](node::Kind kind, ImVec2 icon, float r, ImU32 color) {
            auto* canvas = ImGui::GetWindowDrawList();
            auto payload = kind == node::Kind::render ? node::Payload::render : node::Definition::for_kind(kind).outputs.front().payload;
            float stroke = r * .16f;
            if (kind == node::Kind::simulation) {
                for (int layer = -1; layer <= 1; ++layer) {
                    float y = icon.y + layer * r * .55f;
                    canvas->AddQuad({icon.x, y - r * .4f}, {icon.x + r, y}, {icon.x, y + r * .4f}, {icon.x - r, y}, color, stroke);
                }
            } else if (kind == node::Kind::force_noise || kind == node::Kind::shape_noise) {
                for (int y = -1; y <= 1; ++y)
                    for (int x = -1; x <= 1; ++x) canvas->AddCircleFilled({icon.x + x * r * .7f, icon.y + y * r * .7f}, r * .13f, color, 8);
            } else if (payload == node::Payload::force || payload == node::Payload::emitter) {
                canvas->AddBezierCubic({icon.x - r, icon.y + r * .5f}, {icon.x - r * .3f, icon.y - r}, {icon.x + r * .3f, icon.y + r}, {icon.x + r, icon.y - r * .5f}, color, stroke);
                canvas->AddLine({icon.x + r * .4f, icon.y - r * .6f}, {icon.x + r, icon.y - r * .5f}, color, stroke);
                canvas->AddLine({icon.x + r, icon.y - r * .5f}, {icon.x + r * .8f, icon.y + r * .1f}, color, stroke);
            } else if (payload == node::Payload::light) {
                canvas->AddCircle(icon, r * .5f, color, 16, stroke);
                for (int i = 0; i < 8; ++i) {
                    float a = i * std::numbers::pi_v<float> / 4;
                    canvas->AddLine({icon.x + std::cos(a) * r * .8f, icon.y + std::sin(a) * r * .8f}, {icon.x + std::cos(a) * r * 1.1f, icon.y + std::sin(a) * r * 1.1f}, color, stroke);
                }
            } else if (payload == node::Payload::camera || payload == node::Payload::render) {
                canvas->AddRect({icon.x - r, icon.y - r * .65f}, {icon.x + r, icon.y + r * .65f}, color, r * .2f, stroke);
                canvas->AddCircle(icon, r * .35f, color, 16, stroke);
            } else if (payload == node::Payload::signal || payload == node::Payload::color || payload == node::Payload::gradient) {
                for (int i = 0; i <= 20; ++i) {
                    float t = i / 20.f;
                    canvas->PathLineTo({icon.x + (2 * t - 1) * r, icon.y - std::sin(t * 2 * std::numbers::pi_v<float>) * r * .65f});
                }
                canvas->PathStroke(color, stroke);
            } else if (payload == node::Payload::collider || payload == node::Payload::scene) {
                canvas->AddQuad({icon.x, icon.y - r}, {icon.x + r, icon.y - r * .35f}, {icon.x + r * .7f, icon.y + r * .65f}, {icon.x, icon.y + r}, color, stroke);
                canvas->AddLine({icon.x, icon.y + r}, {icon.x - r * .7f, icon.y + r * .65f}, color, stroke);
                canvas->AddLine({icon.x - r * .7f, icon.y + r * .65f}, {icon.x - r, icon.y - r * .35f}, color, stroke);
                canvas->AddLine({icon.x - r, icon.y - r * .35f}, {icon.x, icon.y - r}, color, stroke);
            } else {
                canvas->AddCircle(icon, r, color, 24, stroke);
                canvas->AddEllipse(icon, {r * .4f, r}, color, 0, 24, stroke);
                canvas->AddLine({icon.x - r, icon.y}, {icon.x + r, icon.y}, color, stroke);
            }
        };

        // ============================================================================
        // Draw Sections, Links, and Node Pins
        // ============================================================================
        for (std::size_t i = 0; i < arrangement.sections.size(); ++i) {
            const auto& section = arrangement.sections[i];
            if (!section.width) continue;
            ImVec2 p{origin.x + pan.x + section.x * dpi * zoom, origin.y + pan.y + section.y * dpi * zoom};
            draw->AddText(heading_font, 16 * dpi, p, ImGui::GetColorU32(ImGuiCol_TextDisabled), section_names[i].data());
            float underline = p.y + std::max(24 * scale, 22 * dpi);
            draw->AddLine({p.x, underline}, {p.x + section.width * scale, underline}, ImGui::GetColorU32(ImGuiCol_Border));
        }
        bool hit          = false;
        bool node_hovered = false;
        bool over_pin     = false;
        for (std::size_t i = 0; i < graph.links.size(); ++i) {
            const auto& link   = graph.links[i];
            const auto& source = graph.nodes[graph.node_index(link.source)];
            const auto& target = graph.nodes[graph.node_index(link.target)];
            auto a = pin_position(source, link.port, {}, true, link.output), b = pin_position(target, link.port, link.parameter, false);
            float reach      = std::max(50 * dpi * zoom, std::abs(b.x - a.x) * .45f);
            bool highlighted = selected_link == i || std::ranges::find(selection, source.id) != selection.end() || std::ranges::find(selection, target.id) != selection.end();
            auto color       = ImGui::GetColorU32(highlighted ? ImGuiCol_Text : ImGuiCol_TextDisabled, highlighted ? .85f : .45f);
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
                        hit = true;
                    }
                    previous = p;
                }
            }
        }
        std::optional<node::Link> connection;
        for (auto& item : graph.nodes) {
            auto p                 = screen(item);
            const auto& definition = node::Definition::for_kind(item.kind);
            auto payload           = item.kind == node::Kind::render ? node::Payload::render : definition.outputs.front().payload;
            bool active            = item.enabled;
            if (payload == node::Payload::shape || payload == node::Payload::force) active &= std::get<bool>(item.parameter(payload == node::Payload::shape ? "shape_active" : "force_active").value);
            float width = node_width * scale, height = arrangement.nodes.at(item.id).height * scale;
            if (p.x + width < origin.x || p.y + height < origin.y || p.x > origin.x + available.x || p.y > origin.y + available.y) continue;
            ImVec2 title{p.x, std::clamp(origin.y + margin.y, p.y, p.y + height - node_header_height * scale)};
            bool selected  = std::ranges::find(selection, item.id) != selection.end();
            bool over_node = hovered && io.MousePos.x >= p.x && io.MousePos.x <= p.x + width && io.MousePos.y >= p.y && io.MousePos.y <= p.y + height;
            node_hovered |= over_node;
            auto background = !active ? IM_COL32(7, 7, 7, 255) : selected ? IM_COL32(23, 23, 23, 255) : over_node ? IM_COL32(19, 19, 19, 255) : IM_COL32(15, 15, 15, 255);
            float rounding  = 8 * scale;
            draw->AddRectFilled(p, {p.x + width, p.y + height}, background, rounding);
            draw->AddRect(p, {p.x + width, p.y + height}, selected ? IM_COL32(218, 218, 218, 255) : over_node ? IM_COL32(91, 91, 91, 255) : IM_COL32(46, 46, 46, 255), rounding, dpi);
            bool pin_hit         = false;
            float port_font_size = std::max(16.f, 16.f * zoom) * dpi;
            auto near            = [&](ImVec2 point, float left, float right) {
                float radius = std::max(14 * dpi, node_row_height * scale * .5f);
                return hovered && io.MousePos.y >= title.y + node_header_height * scale && point.y >= title.y + node_header_height * scale && point.y <= origin.y + available.y && point.x >= origin.x && point.x <= origin.x + available.x && ImGui::IsMouseHoveringRect({left, point.y - radius}, {right, point.y + radius});
            };
            draw->PushClipRect({origin.x, title.y + node_header_height * scale}, {origin.x + available.x, origin.y + available.y}, true);
            for (std::size_t output_index = 0; output_index < definition.outputs.size(); ++output_index) {
                auto output = pin_position(item, {}, {}, true, output_index);
                node::Link candidate{item.id, connecting ? connecting->target : 0, connecting ? connecting->port : node::Port{}, connecting ? connecting->parameter : "", output_index};
                bool anchored   = connecting && connecting->source == item.id && connecting->output == output_index;
                bool compatible = !connecting || anchored || (connecting->target && can_connect(candidate));
                auto label      = definition.outputs[output_index].name.data();
                auto text_size  = heading_font->CalcTextSizeA(port_font_size, std::numeric_limits<float>::max(), 0, label);
                float left      = std::max(p.x + width * .54f, output.x - text_size.x - 14 * dpi);
                bool over       = near(output, left - 6 * dpi, output.x + 14 * dpi);
                auto color      = ImGui::GetColorU32(compatible && (over || anchored) ? ImGuiCol_Text : ImGuiCol_TextDisabled, compatible ? 1.f : .3f);
                draw->AddCircleFilled(output, 4.5f * dpi, color, 16);
                if (anchored || (over && compatible)) draw->AddCircle(output, 8 * dpi, color, 20, dpi);
                ImVec4 clip{p.x + width * .54f, output.y - port_font_size * .5f, output.x - 12 * dpi, output.y + port_font_size * .5f};
                draw->AddText(heading_font, port_font_size, {left, output.y - text_size.y * .5f}, color, label, nullptr, 0, &clip);
                if (over) {
                    over_pin = pin_hit = true;
                    ImGui::SetMouseCursor(compatible || !connecting ? ImGuiMouseCursor_Hand : ImGuiMouseCursor_NotAllowed);
                    if (ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                        connecting    = node::Link{item.id, 0, {}, {}, output_index};
                        selection     = {item.id};
                        selected_link = std::numeric_limits<std::size_t>::max();
                        hit           = true;
                    } else if (ImGui::IsMouseReleased(ImGuiMouseButton_Left) && connecting && connecting->target && compatible) connection = std::move(candidate);
                }
            }
            auto input_pin = [&](node::Port port, const std::string& key, const char* label) {
                auto point = pin_position(item, port, key, false);
                node::Link candidate{connecting ? connecting->source : 0, item.id, port, key, connecting ? connecting->output : 0};
                bool anchored   = connecting && connecting->target == item.id && connecting->port == port && connecting->parameter == key;
                bool compatible = !connecting || anchored || (connecting->source && can_connect(candidate));
                auto row        = static_cast<std::size_t>(std::round((input_offset(item, port, key) - node_first_pin) / node_row_height));
                float right     = row < definition.outputs.size() ? p.x + width * .51f : p.x + width - 16 * dpi;
                auto text_size  = heading_font->CalcTextSizeA(port_font_size, std::numeric_limits<float>::max(), 0, label);
                bool over       = near(point, point.x - 14 * dpi, std::min(right, point.x + text_size.x + 20 * dpi));
                auto color      = ImGui::GetColorU32(compatible && (over || anchored) ? ImGuiCol_Text : ImGuiCol_TextDisabled, compatible ? 1.f : .3f);
                bool linked     = std::ranges::any_of(graph.links, [&](const auto& edge) { return edge.target == item.id && edge.port == port && edge.parameter == key; });
                if (linked) draw->AddCircleFilled(point, 4.5f * dpi, color, 16);
                else draw->AddCircle(point, 4.5f * dpi, color, 16, 1.3f * dpi);
                if (anchored || (over && compatible)) draw->AddCircle(point, 8 * dpi, color, 20, dpi);
                ImVec4 clip{point.x + 12 * dpi, point.y - port_font_size * .5f, right, point.y + port_font_size * .5f};
                draw->AddText(heading_font, port_font_size, {point.x + 14 * dpi, point.y - text_size.y * .5f}, color, label, nullptr, 0, &clip);
                if (over) {
                    over_pin = pin_hit = true;
                    ImGui::SetMouseCursor(compatible || !connecting ? ImGuiMouseCursor_Hand : ImGuiMouseCursor_NotAllowed);
                    if (ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                        connecting    = node::Link{0, item.id, port, key, 0};
                        selection     = {item.id};
                        selected_link = std::numeric_limits<std::size_t>::max();
                        hit           = true;
                    } else if (ImGui::IsMouseReleased(ImGuiMouseButton_Left) && connecting && connecting->source && compatible) connection = std::move(candidate);
                }
            };
            for (const auto& input : definition.inputs) input_pin(input.port, {}, input.name.data());
            for (const auto& value : item.parameters)
                if (value.exposed) {
                    auto layout = node::Definition::parameter_layout(item, value.key);
                    input_pin({}, value.key, layout.label.empty() ? value.key.c_str() : layout.label.data());
                }
            draw->PopClipRect();
            draw->AddRectFilled({title.x + dpi, title.y + dpi}, {title.x + width - dpi, title.y + node_header_height * scale}, background, rounding, ImDrawFlags_RoundCornersTop);
            draw->AddLine({title.x + 16 * scale, title.y + node_header_height * scale}, {title.x + width - 16 * scale, title.y + node_header_height * scale}, IM_COL32(43, 43, 43, 255), dpi);
            float title_font_size = std::max(16.f, 18.f * zoom) * dpi;
            ImVec4 clip{title.x + 44 * scale, title.y, title.x + width - 42 * scale, title.y + node_header_height * scale};
            draw->AddText(heading_font, title_font_size, {title.x + 44 * scale, title.y + (node_header_height * scale - title_font_size) * .5f}, ImGui::GetColorU32(active ? ImGuiCol_Text : ImGuiCol_TextDisabled), item.name.c_str(), nullptr, 0, &clip);
            draw_node_icon(item.kind, {title.x + 23 * scale, title.y + node_header_height * scale * .5f}, 8 * scale, ImGui::GetColorU32(active ? ImGuiCol_Text : ImGuiCol_TextDisabled));
            ImVec2 power{title.x + width - 22 * scale, title.y + node_header_height * scale * .5f};
            if (item.kind != node::Kind::render && item.kind != node::Kind::scene) {
                draw->PathArcTo(power, 5 * dpi * zoom, -.3f * std::numbers::pi_v<float>, 1.3f * std::numbers::pi_v<float>, 16);
                draw->PathStroke(ImGui::GetColorU32(active ? ImGuiCol_Text : ImGuiCol_TextDisabled), dpi * zoom);
                draw->AddLine({power.x, power.y - 7 * dpi * zoom}, {power.x, power.y - 1 * dpi * zoom}, ImGui::GetColorU32(ImGuiCol_TextDisabled), dpi * zoom);
            }
            if (over_node && item.kind != node::Kind::render && item.kind != node::Kind::scene && io.MousePos.x > p.x + width - 36 * dpi && io.MousePos.y >= title.y && io.MousePos.y < title.y + node_header_height * scale && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                bool changes_plan = payload != node::Payload::shape && payload != node::Payload::force;
                project.remember(node::Definition::parameter_change(item.kind, {}), changes_plan);
                if (payload == node::Payload::shape || payload == node::Payload::force) item.parameter(payload == node::Payload::shape ? "shape_active" : "force_active").value = !active;
                else {
                    item.enabled = !item.enabled;
                    ++graph.topology_revision;
                }
                graph.touch(node::Definition::parameter_change(item.kind, {}));
                pin_hit = hit = true;
            }
            if (over_node && !pin_hit && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                if (selected && io.KeyShift) std::erase(selection, item.id);
                else if (!selected) {
                    if (!io.KeyShift) selection.clear();
                    selection.push_back(item.id);
                }
                selected_link = std::numeric_limits<std::size_t>::max();
                hit           = true;
            }
            if (over_node && io.MousePos.y >= title.y && io.MousePos.y < title.y + node_header_height * scale && heading_font->CalcTextSizeA(title_font_size, std::numeric_limits<float>::max(), 0, item.name.c_str()).x > width - 86 * scale && !pin_hit && !ImGui::IsAnyMouseDown()) ImGui::SetTooltip("%s", item.name.c_str());
        }
        bool open_node_picker = false;
        const auto& preview   = connecting ? connecting : creation_connection;
        if (preview) {
            bool output      = preview->source != 0;
            const auto& item = graph.nodes[graph.node_index(output ? preview->source : preview->target)];
            auto p           = pin_position(item, preview->port, preview->parameter, output, preview->output);
            auto end         = connecting ? io.MousePos : creation_position;
            float reach = std::max(48 * dpi, std::abs(end.x - p.x) * .45f), direction = output ? 1.f : -1.f;
            draw->AddBezierCubic(p, {p.x + direction * reach, p.y}, {end.x - direction * reach, end.y}, end, ImGui::GetColorU32(ImGuiCol_Text), 1.8f * dpi);
            if (connecting && ImGui::IsMouseReleased(ImGuiMouseButton_Left) && !connection) {
                if (hovered && !node_hovered && !over_pin) open_node_picker = true;
                else connecting.reset();
            }
        }
        if (connection) {
            try {
                auto changed = graph;
                changed.connect(std::move(*connection));
                project.remember(node::Change::simulation, true);
                graph = std::move(changed);
                error.clear();
            } catch (const std::exception& e) {
                error = e.what();
            }
            connecting.reset();
        }
        if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left) && !hit) {
            box_selecting    = true;
            selection_origin = {(io.MousePos.x - origin.x - pan.x) / scale, (io.MousePos.y - origin.y - pan.y) / scale};
            selection_base   = io.KeyShift ? selection : std::vector<std::uint64_t>{};
            if (!io.KeyShift) selection.clear();
            selected_link = std::numeric_limits<std::size_t>::max();
        }
        if (box_selecting && ImGui::IsMouseDragging(ImGuiMouseButton_Left)) {
            ImVec2 start{origin.x + pan.x + selection_origin.x * scale, origin.y + pan.y + selection_origin.y * scale};
            ImVec2 minimum{std::min(start.x, io.MousePos.x), std::min(start.y, io.MousePos.y)};
            ImVec2 maximum{std::max(start.x, io.MousePos.x), std::max(start.y, io.MousePos.y)};
            selection = selection_base;
            for (const auto& item : graph.nodes) {
                auto p       = screen(item);
                float height = arrangement.nodes.at(item.id).height * scale;
                if (p.x < maximum.x && p.x + node_width * dpi * zoom > minimum.x && p.y < maximum.y && p.y + height > minimum.y && std::ranges::find(selection, item.id) == selection.end()) selection.push_back(item.id);
            }
            draw->AddRectFilled(minimum, maximum, ImGui::GetColorU32(ImGuiCol_TextSelectedBg));
            draw->AddRect(minimum, maximum, ImGui::GetColorU32(ImGuiCol_SliderGrabActive));
        }
        if (ImGui::IsMouseReleased(ImGuiMouseButton_Left)) box_selecting = false;
        if (hovered && ((!node_hovered && canvas_pressed && ImGui::IsMouseReleased(ImGuiMouseButton_Right)) || (graph_focused && !io.WantTextInput && ImGui::IsKeyPressed(ImGuiKey_Tab)))) {
            connecting.reset();
            open_node_picker = true;
        }

        // ============================================================================
        // Build the Node Picker
        // ============================================================================
        if (open_node_picker) {
            creation_position   = io.MousePos;
            creation_connection = std::move(connecting);
            connecting.reset();
            node_choices.clear();
            node_category    = {};
            node_destination = {};
            expanded_kind.reset();
            for (const auto& definition : node::Definition::all()) {
                if (!creation_connection) node_choices.emplace_back(definition.kind, node::Link{});
                else if (creation_connection->source) {
                    auto kind = graph.nodes[graph.node_index(creation_connection->source)].kind;
                    for (const auto& input : definition.inputs)
                        if (node::Definition::accepts_input(kind, creation_connection->output, definition.kind, input.port)) node_choices.emplace_back(definition.kind, node::Link{creation_connection->source, 0, input.port, {}, creation_connection->output});
                    auto payload = node::Definition::for_kind(kind).outputs[creation_connection->output].payload;
                    if (payload == node::Payload::signal || payload == node::Payload::color || payload == node::Payload::gradient)
                        for (const auto& parameter : node::Definition::parameters(definition.kind).defaults)
                            if (parameter.modulatable && node::Definition::parameter_change(definition.kind, parameter.key) != node::Change::reset && node::Definition::accepts_input(kind, creation_connection->output, definition.kind, {}, parameter.key)) node_choices.emplace_back(definition.kind, node::Link{creation_connection->source, 0, {}, parameter.key, creation_connection->output});
                } else {
                    auto kind = graph.nodes[graph.node_index(creation_connection->target)].kind;
                    for (std::size_t output = 0; output < definition.outputs.size(); ++output)
                        if (node::Definition::accepts_input(definition.kind, output, kind, creation_connection->port, creation_connection->parameter)) node_choices.emplace_back(definition.kind, node::Link{0, creation_connection->target, creation_connection->port, creation_connection->parameter, output});
                }
            }
            constexpr std::array<std::string_view, 8> category_order{"Shape", "Emitter", "Force", "Simulation", "Volume", "Modulators", "Color", "Rendering"};
            std::ranges::stable_sort(node_choices, {}, [&](const auto& choice) {
                const auto& definition = node::Definition::for_kind(choice.first);
                return std::pair{std::ranges::find(category_order, definition.category) - category_order.begin(), definition.name};
            });
            box_selecting = false;
            ImGui::OpenPopup("Add Node");
        }
        if (!graph_error.empty()) {
            draw->AddRectFilled({error_area.x, error_area.y}, {error_area.x + error_area.width, error_area.y + error_area.height}, ImGui::GetColorU32(ImGuiCol_PopupBg), 5 * dpi);
            draw->AddText(ImGui::GetFont(), 12 * dpi, {error_area.x + 10 * dpi, error_area.y + 8 * dpi}, IM_COL32(230, 153, 143, 255), graph_error.c_str(), nullptr, error_area.width - 20 * dpi);
            if (error_area.contains(io.MousePos.x, io.MousePos.y)) ImGui::SetTooltip("%s", graph_error.c_str());
        }
        draw->PopClipRect();
        draw->ChannelsMerge();
        ImGui::PushStyleVar(ImGuiStyleVar_PopupRounding, 8 * dpi);
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {12 * dpi, 12 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_ItemSpacing, {8 * dpi, 4 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, {8 * dpi, 6 * dpi});
        ImGui::PushStyleColor(ImGuiCol_PopupBg, {.05f, .05f, .05f, 1});
        ImGui::PushStyleColor(ImGuiCol_Border, {.22f, .22f, .22f, 1});
        ImGui::PushStyleColor(ImGuiCol_Header, {.17f, .17f, .17f, 1});
        ImGui::PushStyleColor(ImGuiCol_HeaderHovered, {.14f, .14f, .14f, 1});
        ImGui::PushStyleColor(ImGuiCol_HeaderActive, {.2f, .2f, .2f, 1});
        ImGui::PushStyleColor(ImGuiCol_ChildBg, {0, 0, 0, 0});
        ImGui::PushFont(nullptr, 16);
        std::optional<std::pair<node::Kind, node::Link>> requested_node;
        if (ImGui::IsPopupOpen("Add Node")) {
            ImVec2 popup_size{std::min(460 * dpi, rectangle.width - 24 * dpi), std::min(440 * dpi, io.DisplaySize.y - Layout::drag_height * dpi - 24 * dpi)};
            ImVec2 popup_position{std::clamp(creation_position.x, rectangle.x + 12 * dpi, rectangle.x + rectangle.width - popup_size.x - 12 * dpi), std::clamp(creation_position.y, Layout::drag_height * dpi + 12 * dpi, io.DisplaySize.y - popup_size.y - 12 * dpi)};
            ImGui::SetNextWindowPos(popup_position);
            ImGui::SetNextWindowSize(popup_size);
        }
        if (ImGui::BeginPopup("Add Node", ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse)) {
            if (geometry_changed && !open_node_picker) {
                creation_connection.reset();
                ImGui::CloseCurrentPopup();
            } else {
                std::vector<std::string_view> categories;
                for (const auto& [kind, link] : node_choices) {
                    auto category = node::Definition::for_kind(kind).category;
                    if (std::ranges::find(categories, category) == categories.end()) categories.push_back(category);
                }
                if (std::ranges::find(categories, node_category) == categories.end()) node_category = categories.empty() ? std::string_view{} : categories.front();
                ImGui::PushFont(heading_font, 16);
                ImGui::AlignTextToFramePadding();
                ImGui::TextUnformatted(creation_connection ? creation_connection->source ? "Add downstream node" : "Add upstream node" : "Add node");
                ImGui::PopFont();
                ImGui::Spacing();
                ImGui::Separator();
                ImGui::Spacing();
                auto directory        = ImGui::GetCursorScreenPos();
                float body_height     = ImGui::GetContentRegionAvail().y;
                float category_width  = 116 * dpi;
                bool category_hovered = ImGui::IsWindowHovered(ImGuiHoveredFlags_ChildWindows | ImGuiHoveredFlags_AllowWhenBlockedByActiveItem) && ImGui::IsMouseHoveringRect(directory, {directory.x + category_width, directory.y + body_height});
                ImGui::PushStyleColor(ImGuiCol_ScrollbarGrab, category_hovered ? ImGui::GetStyleColorVec4(ImGuiCol_ScrollbarGrab) : ImVec4{0, 0, 0, 0});
                ImGui::BeginChild("Categories", {category_width, body_height});
                ImGui::PopStyleColor();
                ImGui::PushFont(nullptr, 15);
                ImGui::PushStyleVar(ImGuiStyleVar_ItemSpacing, {0, dpi});
                ImGui::PushStyleColor(ImGuiCol_Header, {0, 0, 0, 0});
                ImGui::PushStyleColor(ImGuiCol_HeaderHovered, {.10f, .10f, .10f, 1});
                ImGui::PushStyleColor(ImGuiCol_HeaderActive, {.13f, .13f, .13f, 1});
                for (std::size_t i = 0; i < categories.size(); ++i) {
                    auto category = categories[i];
                    bool selected = node_category == category;
                    ImGui::PushID(category.data());
                    if (ImGui::Selectable("##category", selected, ImGuiSelectableFlags_NoAutoClosePopups, {0, 32 * dpi})) node_category = node_destination = category;
                    auto a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
                    float center_y = (a.y + b.y) * .5f;
                    auto* canvas   = ImGui::GetWindowDrawList();
                    canvas->AddLine({a.x + 4 * dpi, i ? a.y - dpi : center_y}, {a.x + 4 * dpi, i + 1 == categories.size() ? center_y : b.y + dpi}, ImGui::GetColorU32(ImGuiCol_Border), dpi);
                    if (selected) canvas->AddCircleFilled({a.x + 4 * dpi, center_y}, 3 * dpi, ImGui::GetColorU32(ImGuiCol_Text), 12);
                    else canvas->AddCircle({a.x + 4 * dpi, center_y}, 2.5f * dpi, ImGui::GetColorU32(ImGuiCol_TextDisabled), 12, dpi);
                    canvas->AddText({a.x + 16 * dpi, center_y - ImGui::GetFontSize() * .5f}, ImGui::GetColorU32(selected || ImGui::IsItemHovered() ? ImGuiCol_Text : ImGuiCol_TextDisabled), category.data());
                    if (selected && node_destination.empty() && (a.y < directory.y || b.y > directory.y + body_height)) ImGui::SetScrollHereY(.5f);
                    if (ImGui::CalcTextSize(category.data()).x > category_width - 28 * dpi) ImGui::SetItemTooltip("%s", category.data());
                    ImGui::PopID();
                }
                ImGui::PopStyleColor(3);
                ImGui::PopStyleVar();
                ImGui::PopFont();
                ImGui::EndChild();
                ImGui::GetWindowDrawList()->AddLine({directory.x + category_width + 8 * dpi, directory.y}, {directory.x + category_width + 8 * dpi, directory.y + body_height}, ImGui::GetColorU32(ImGuiCol_Border), dpi);
                ImGui::SameLine(0, 20 * dpi);
                if (open_node_picker) ImGui::SetNextWindowScroll({0, 0});
                ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 4 * dpi});
                auto choices_position = ImGui::GetCursorScreenPos();
                bool choices_hovered  = ImGui::IsWindowHovered(ImGuiHoveredFlags_ChildWindows | ImGuiHoveredFlags_AllowWhenBlockedByActiveItem) && ImGui::IsMouseHoveringRect(choices_position, {choices_position.x + ImGui::GetContentRegionAvail().x, choices_position.y + body_height});
                ImGui::PushStyleColor(ImGuiCol_ScrollbarGrab, choices_hovered ? ImGui::GetStyleColorVec4(ImGuiCol_ScrollbarGrab) : ImVec4{0, 0, 0, 0});
                ImGui::BeginChild("Node choices", {0, body_height}, ImGuiChildFlags_AlwaysUseWindowPadding);
                ImGui::PopStyleColor();
                bool manual_scroll = ImGui::IsWindowHovered(ImGuiHoveredFlags_AllowWhenBlockedByActiveItem) && (io.MouseWheel != 0 || ImGui::IsMouseDown(ImGuiMouseButton_Left));
                manual_scroll |= ImGui::IsWindowFocused(ImGuiFocusedFlags_ChildWindows) && !io.WantTextInput && (ImGui::IsKeyPressed(ImGuiKey_PageUp) || ImGui::IsKeyPressed(ImGuiKey_PageDown) || ImGui::IsKeyPressed(ImGuiKey_Home) || ImGui::IsKeyPressed(ImGuiKey_End) || ImGui::IsKeyPressed(ImGuiKey_UpArrow) || ImGui::IsKeyPressed(ImGuiKey_DownArrow));
                if (manual_scroll) node_destination = {};
                std::vector<std::pair<std::string_view, float>> anchors;
                bool first_choice = true;
                for (std::size_t begin = 0; begin < node_choices.size();) {
                    auto kind              = node_choices[begin].first;
                    const auto& definition = node::Definition::for_kind(kind);
                    auto end               = begin + 1;
                    while (end < node_choices.size() && node_choices[end].first == kind) ++end;
                    if (anchors.empty() || anchors.back().first != definition.category) {
                        if (!anchors.empty()) {
                            ImGui::Dummy({0, 12 * dpi});
                            ImGui::Separator();
                            ImGui::Spacing();
                        }
                        anchors.emplace_back(definition.category, ImGui::GetCursorPosY() - ImGui::GetStyle().WindowPadding.y);
                        ImGui::PushFont(heading_font, 15);
                        ImGui::TextUnformatted(definition.category.data());
                        ImGui::PopFont();
                        ImGui::Spacing();
                    }
                    ImGui::PushID(static_cast<int>(kind));
                    std::string description;
                    if (creation_connection) {
                        const auto& link = node_choices[begin].second;
                        if (end - begin > 1) description = std::format("{} {}", end - begin, creation_connection->source ? "inputs" : "outputs");
                        else if (!creation_connection->source) description = std::format("From {}", definition.outputs[link.output].name);
                        else if (!link.parameter.empty()) description = "Connect parameter input";
                        else description = std::format("To {}", std::ranges::find(definition.inputs, link.port, &node::PortDefinition::port)->name);
                    }
                    auto p           = ImGui::GetCursorScreenPos();
                    float width      = ImGui::GetContentRegionAvail().x;
                    float row_height = (description.empty() ? 40 : 52) * dpi;
                    bool expandable  = creation_connection && end - begin > 1;
                    bool expanded    = expanded_kind == kind;
                    bool pressed     = ImGui::Selectable("##choice", false, ImGuiSelectableFlags_NoAutoClosePopups, {0, row_height});
                    if (first_choice && ImGui::IsWindowAppearing()) ImGui::SetItemDefaultFocus();
                    first_choice = false;
                    bool over    = ImGui::IsItemHovered();
                    draw_node_icon(kind, {p.x + 15 * dpi, p.y + row_height * .5f}, 8 * dpi, ImGui::GetColorU32(over ? ImGuiCol_Text : ImGuiCol_TextDisabled));
                    auto* canvas = ImGui::GetWindowDrawList();
                    ImVec4 clip{p.x + 34 * dpi, p.y, p.x + width - (expandable ? 22 : 8) * dpi, p.y + row_height};
                    float text_y = description.empty() ? (row_height - 16 * dpi) * .5f : 7 * dpi;
                    canvas->AddText(ImGui::GetFont(), 16 * dpi, {p.x + 34 * dpi, p.y + text_y}, ImGui::GetColorU32(ImGuiCol_Text), definition.name.data(), nullptr, 0, &clip);
                    if (!description.empty()) canvas->AddText(ImGui::GetFont(), 12 * dpi, {p.x + 34 * dpi, p.y + 30 * dpi}, ImGui::GetColorU32(ImGuiCol_TextDisabled), description.c_str(), nullptr, 0, &clip);
                    if (expandable) {
                        ImVec2 center{p.x + width - 10 * dpi, p.y + row_height * .5f};
                        if (expanded) {
                            canvas->PathLineTo({center.x - 3 * dpi, center.y - dpi});
                            canvas->PathLineTo({center.x, center.y + 2 * dpi});
                            canvas->PathLineTo({center.x + 3 * dpi, center.y - dpi});
                        } else {
                            canvas->PathLineTo({center.x - dpi, center.y - 3 * dpi});
                            canvas->PathLineTo({center.x + 2 * dpi, center.y});
                            canvas->PathLineTo({center.x - dpi, center.y + 3 * dpi});
                        }
                        canvas->PathStroke(ImGui::GetColorU32(ImGuiCol_TextDisabled), 1.2f * dpi);
                    }
                    if (over && ImGui::CalcTextSize(definition.name.data()).x > clip.z - clip.x) ImGui::SetTooltip("%s", definition.name.data());
                    if (pressed) {
                        if (expandable) {
                            if (expanded) expanded_kind.reset();
                            else expanded_kind = kind;
                            expanded = !expanded;
                        } else {
                            requested_node = node_choices[begin];
                            ImGui::CloseCurrentPopup();
                        }
                    }
                    if (expandable && expanded && !requested_node) {
                        std::optional<node::Node> prototype;
                        if (creation_connection->source && std::ranges::any_of(std::span(node_choices).subspan(begin, end - begin), [](const auto& entry) { return !entry.second.parameter.empty(); })) prototype = node::Node{.kind = kind, .parameters = node::Definition::parameters(kind).defaults};
                        ImGui::Indent(18 * dpi);
                        ImGui::PushStyleVar(ImGuiStyleVar_SelectableTextAlign, {0, .5f});
                        for (auto index = begin; index < end; ++index) {
                            const auto& link = node_choices[index].second;
                            std::string name;
                            if (!creation_connection->source) name = definition.outputs[link.output].name;
                            else if (link.parameter.empty()) name = std::ranges::find(definition.inputs, link.port, &node::PortDefinition::port)->name;
                            else {
                                auto layout = node::Definition::parameter_layout(*prototype, link.parameter);
                                name        = layout.label.empty() ? link.parameter : std::string(layout.label);
                            }
                            ImGui::PushID(static_cast<int>(index));
                            if (ImGui::Selectable(name.c_str(), false, ImGuiSelectableFlags_NoAutoClosePopups, {0, 32 * dpi})) {
                                requested_node = node_choices[index];
                                ImGui::CloseCurrentPopup();
                            }
                            if (ImGui::CalcTextSize(name.c_str()).x > ImGui::GetContentRegionAvail().x) ImGui::SetItemTooltip("%s", name.c_str());
                            ImGui::PopID();
                            if (requested_node) break;
                        }
                        ImGui::PopStyleVar();
                        ImGui::Unindent(18 * dpi);
                    }
                    ImGui::PopID();
                    if (requested_node) break;
                    begin = end;
                }
                if (node_choices.empty()) ImGui::TextDisabled("No compatible nodes");
                if (!requested_node) {
                    float position = ImGui::GetScrollY(), maximum = ImGui::GetScrollMaxY();
                    if (!node_destination.empty()) {
                        auto anchor    = std::ranges::find(anchors, node_destination, &std::pair<std::string_view, float>::first);
                        float target   = std::floor(std::clamp(anchor->second, 0.f, maximum));
                        float distance = target - position;
                        float step     = std::min(std::abs(distance), std::ceil(std::abs(distance) * (1 - std::exp(-22 * std::min(io.DeltaTime, 1.f / 30)))));
                        ImGui::SetScrollY(position + std::copysign(step, distance));
                    } else if (!anchors.empty()) {
                        auto active = anchors.front().first;
                        for (const auto& [category, offset] : anchors)
                            if (offset <= position + 12 * dpi) active = category;
                        if (maximum > 0 && position >= maximum - .5f) active = anchors.back().first;
                        node_category = active;
                    }
                }
                ImGui::EndChild();
                ImGui::PopStyleVar();
            }
            ImGui::EndPopup();
        }
        ImGui::PopFont();
        ImGui::PopStyleColor(6);
        ImGui::PopStyleVar(4);

        // ============================================================================
        // Apply Node Creation and Deletion
        // ============================================================================
        if (requested_node) {
            try {
                auto changed = graph;
                auto id      = changed.add(requested_node->first).id;
                if (creation_connection) {
                    auto link = std::move(requested_node->second);
                    if (creation_connection->source) link.target = id;
                    else link.source = id;
                    changed.connect(std::move(link));
                }
                project.remember(node::Change::simulation, true);
                graph            = std::move(changed);
                selection        = {id};
                selected_link    = std::numeric_limits<std::size_t>::max();
                reveal_requested = true;
                error.clear();
            } catch (const std::exception& e) {
                error = e.what();
            }
            creation_connection.reset();
        }
        if (!io.WantTextInput && graph_focused && (ImGui::IsKeyPressed(ImGuiKey_Delete) || ImGui::IsKeyPressed(ImGuiKey_Backspace))) {
            if (!selection.empty()) {
                project.remember(node::Change::simulation, true);
                graph.erase(selection);
                selection.clear();
                selected_link = std::numeric_limits<std::size_t>::max();
            } else if (selected_link < graph.links.size()) {
                project.remember(node::Change::simulation, true);
                graph.disconnect(selected_link);
                selected_link = std::numeric_limits<std::size_t>::max();
            }
        }
        ImGui::End();
        ImGui::PopStyleVar();
    }

    float NodeEditor::node_height(const node::Node& item) {
        const auto& definition = node::Definition::for_kind(item.kind);
        auto rows              = std::max(definition.inputs.size() + std::ranges::count_if(item.parameters, [](const auto& value) { return value.exposed; }), definition.outputs.size());
        return node_header_height + node_row_height * std::max(1.f, static_cast<float>(rows)) + 8;
    }
    float NodeEditor::input_offset(const node::Node& item, node::Port port, std::string_view key) {
        const auto& inputs = node::Definition::for_kind(item.kind).inputs;
        std::size_t row    = 0;
        if (key.empty()) row = static_cast<std::size_t>(std::ranges::find(inputs, port, &node::PortDefinition::port) - inputs.begin());
        else {
            row = inputs.size();
            for (const auto& parameter : item.parameters) {
                if (parameter.key == key) break;
                if (parameter.exposed) ++row;
            }
        }
        return node_first_pin + static_cast<float>(row) * node_row_height;
    }
    void NodeEditor::arrange(const node::Graph& graph) {
        auto count = graph.nodes.size();
        std::map<std::uint64_t, std::size_t> indices;
        std::vector<std::vector<std::size_t>> inputs(count), outputs(count);
        std::vector<std::size_t> indegree(count), order;
        std::vector<int> stage(count), layer(count);
        std::vector<float> heights(count);
        std::set<std::pair<std::uint64_t, std::size_t>> ready;
        for (std::size_t i = 0; i < count; ++i) {
            const auto& item = graph.nodes[i];
            indices.emplace(item.id, i);
            const auto& definition = node::Definition::for_kind(item.kind);
            auto payload           = item.kind == node::Kind::render ? node::Payload::render : definition.outputs.front().payload;
            stage[i]               = payload == node::Payload::signal || payload == node::Payload::color || payload == node::Payload::gradient ? 0 : payload == node::Payload::shape ? 1 : payload == node::Payload::emitter || payload == node::Payload::collider || payload == node::Payload::force || payload == node::Payload::particles ? 2 : item.kind == node::Kind::simulation ? 3 : item.kind == node::Kind::output ? 4 : 5;
            heights[i]             = node_height(item);
        }
        for (const auto& link : graph.links) {
            auto source = indices.at(link.source), target = indices.at(link.target);
            inputs[target].push_back(source);
            outputs[source].push_back(target);
            ++indegree[target];
        }
        for (std::size_t i = 0; i < count; ++i)
            if (!indegree[i]) ready.emplace(graph.nodes[i].id, i);
        while (!ready.empty()) {
            auto i = ready.begin()->second;
            ready.erase(ready.begin());
            order.push_back(i);
            for (auto target : outputs[i]) {
                stage[target] = std::max(stage[target], stage[i]);
                if (!--indegree[target]) ready.emplace(graph.nodes[target].id, target);
            }
        }
        std::array<int, 6> columns{}, first{};
        for (auto i : order) {
            for (auto source : inputs[i])
                if (stage[source] == stage[i]) layer[i] = std::max(layer[i], layer[source] + 1);
            columns[stage[i]] = std::max(columns[stage[i]], layer[i] + 1);
        }
        for (int i = 1; i < 6; ++i) first[i] = first[i - 1] + columns[i - 1];
        std::vector<std::vector<std::size_t>> ranks(static_cast<std::size_t>(first.back() + columns.back()));
        for (auto i : order) ranks[static_cast<std::size_t>(first[stage[i]] + layer[i])].push_back(i);
        std::vector<double> y(count), anchor(count), anchor_weight(count), offset(count);
        for (auto& items : ranks) {
            std::ranges::sort(items, [&](auto a, auto b) {
                auto pa = this->arrangement.nodes.find(graph.nodes[a].id), pb = this->arrangement.nodes.find(graph.nodes[b].id);
                bool known_a = pa != this->arrangement.nodes.end(), known_b = pb != this->arrangement.nodes.end();
                if (known_a != known_b) return known_a;
                if (known_a && pa->second.y != pb->second.y) return pa->second.y < pb->second.y;
                return graph.nodes[a].id < graph.nodes[b].id;
            });
            double top = 0;
            for (auto i : items) {
                offset[i] = top;
                top += heights[i] + 32;
                auto previous    = this->arrangement.nodes.find(graph.nodes[i].id);
                bool known       = previous != this->arrangement.nodes.end();
                anchor[i]        = known ? previous->second.y - 80 : offset[i];
                anchor_weight[i] = known ? 4.0 : .25;
                y[i]             = anchor[i];
            }
        }
        std::vector<std::vector<std::pair<std::size_t, double>>> neighbors(count);
        for (const auto& link : graph.links) {
            auto source = indices.at(link.source), target = indices.at(link.target);
            double delta = node_first_pin + static_cast<double>(link.output) * node_row_height - input_offset(graph.nodes[target], link.port, link.parameter);
            neighbors[source].emplace_back(target, -delta);
            neighbors[target].emplace_back(source, delta);
        }
        for (auto& items : neighbors) std::ranges::sort(items, [&](const auto& a, const auto& b) { return std::pair(graph.nodes[a.first].id, a.second) < std::pair(graph.nodes[b.first].id, b.second); });
        struct Block {
            std::size_t begin, end;
            double sum, weight;
        };
        std::vector<Block> blocks;
        for (int pass = 0; pass < 8; ++pass)
            for (std::size_t column = 0; column < ranks.size(); ++column) {
                const auto& items = ranks[pass % 2 ? ranks.size() - 1 - column : column];
                blocks.clear();
                for (std::size_t j = 0; j < items.size(); ++j) {
                    auto i     = items[j];
                    double sum = anchor_weight[i] * anchor[i], weight = anchor_weight[i];
                    for (const auto& [neighbor, delta] : neighbors[i]) {
                        sum += y[neighbor] + delta;
                        weight += 1;
                    }
                    blocks.push_back({j, j + 1, sum - weight * offset[i], weight});
                    while (blocks.size() > 1) {
                        auto& previous   = blocks[blocks.size() - 2];
                        const auto& last = blocks.back();
                        if (previous.sum / previous.weight <= last.sum / last.weight) break;
                        previous.end = last.end;
                        previous.sum += last.sum;
                        previous.weight += last.weight;
                        blocks.pop_back();
                    }
                }
                for (const auto& block : blocks)
                    for (auto j = block.begin; j < block.end; ++j) y[items[j]] = std::max(0.0, block.sum / block.weight) + offset[items[j]];
            }
        this->arrangement.nodes.clear();
        float bottom = 80;
        for (std::size_t i = 0; i < count; ++i) {
            Rectangle bounds{24 + (first[stage[i]] + layer[i]) * (node_width + 100), 80 + static_cast<float>(y[i]), node_width, heights[i]};
            bottom = std::max(bottom, bounds.y + bounds.height);
            this->arrangement.nodes.emplace(graph.nodes[i].id, bounds);
        }
        for (int i = 0; i < 6; ++i) this->arrangement.sections[i] = {24 + first[i] * (node_width + 100), 24, columns[i] ? columns[i] * (node_width + 100) - 100 : 0, bottom - 24};
        this->arrangement.topology_revision = graph.topology_revision;
    }
}
