/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph/graph.hpp"
#include <imgui.h>
module editor.curve_editor;
import std;

namespace editor {
    void CurveEditor::draw(node::Curve& curve, Document& project, float dpi, const char* label, bool normalized, node::Change impact, std::string_view identity, double cursor) {
        auto& graph   = project.graph;
        auto curve_id = std::format("{}/{}", this->node_id, identity.empty() ? curve.name : identity);
        std::array<double, 4> default_view{0, -.1, 1, 1.1};
        if (!normalized && !curve.keys.empty()) {
            auto values     = std::ranges::minmax(curve.keys | std::views::transform([](const auto& key) { return key.value; }));
            double padding  = std::max(.1, (values.max - values.min) * .1);
            default_view[0] = std::min(default_view[0], curve.keys.front().position);
            default_view[1] = std::min(default_view[1], values.min - padding);
            default_view[2] = std::max(default_view[2], curve.keys.back().position + .1);
            default_view[3] = std::max(default_view[3], values.max + padding);
        }
        ImGui::PushID(curve_id.c_str());
        if (*label) {
            ImGui::TextUnformatted(label);
            ImGui::SameLine();
            ImGui::TextDisabled("%s", normalized ? "0 - 1" : "Time (s)");
        }

        // ============================================================================
        // Draw the Curve and Locate the Nearest Handle
        // ============================================================================
        auto frame = ImGui::GetCursorScreenPos();
        ImVec2 frame_size{ImGui::GetContentRegionAvail().x, 208 * dpi};
        ImGui::InvisibleButton("Curve", frame_size, ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonMiddle | ImGuiButtonFlags_MouseButtonRight);
        ImVec2 origin{frame.x + 50 * dpi, frame.y + 14 * dpi}, size{frame_size.x - 64 * dpi, frame_size.y - 46 * dpi};
        bool hovered  = ImGui::IsItemHovered();
        bool selected = this->selected_curve == curve_id;
        auto view     = selected ? this->curve_view : default_view;
        auto screen   = [&](double x, double y) { return ImVec2{origin.x + static_cast<float>((x - view[0]) / (view[2] - view[0])) * size.x, origin.y + size.y - static_cast<float>((y - view[1]) / (view[3] - view[1])) * size.y}; };
        auto position = [&](ImVec2 point) { return std::array<double, 2>{view[0] + (point.x - origin.x) / size.x * (view[2] - view[0]), view[1] + (origin.y + size.y - point.y) / size.y * (view[3] - view[1])}; };
        auto* draw    = ImGui::GetWindowDrawList();
        draw->AddRectFilled(frame, {frame.x + frame_size.x, frame.y + frame_size.y}, ImGui::GetColorU32(ImGuiCol_FrameBg), 3 * dpi);
        for (int i = 0; i <= 4; ++i) {
            float x = origin.x + size.x * i / 4.f, y = origin.y + size.y * i / 4.f;
            draw->AddLine({x, origin.y}, {x, origin.y + size.y}, ImGui::GetColorU32(ImGuiCol_Border, .55f));
            draw->AddLine({origin.x, y}, {origin.x + size.x, y}, ImGui::GetColorU32(ImGuiCol_Border, .55f));
            auto vertical   = std::format("{:.3g}", view[3] - (view[3] - view[1]) * i / 4);
            auto horizontal = std::format("{:.3g}", view[0] + (view[2] - view[0]) * i / 4);
            float font_size = 12 * dpi;
            auto text_size  = ImGui::GetFont()->CalcTextSizeA(font_size, std::numeric_limits<float>::max(), 0, vertical.c_str());
            draw->AddText(ImGui::GetFont(), font_size, {origin.x - 7 * dpi - text_size.x, y - text_size.y * .5f}, ImGui::GetColorU32(ImGuiCol_TextDisabled), vertical.c_str());
            text_size = ImGui::GetFont()->CalcTextSizeA(font_size, std::numeric_limits<float>::max(), 0, horizontal.c_str());
            draw->AddText(ImGui::GetFont(), font_size, {std::clamp(x - text_size.x * .5f, origin.x, origin.x + size.x - text_size.x), origin.y + size.y + 6 * dpi}, ImGui::GetColorU32(ImGuiCol_TextDisabled), horizontal.c_str());
        }
        draw->PushClipRect(origin, {origin.x + size.x, origin.y + size.y}, true);
        if (cursor >= view[0] && cursor <= view[2]) {
            auto marker = screen(cursor, 0);
            draw->AddLine({marker.x, origin.y}, {marker.x, origin.y + size.y}, ImGui::GetColorU32(ImGuiCol_TextDisabled, .7f), dpi);
        }
        auto previous = screen(view[0], curve.sample(view[0], curve.repeat));
        for (int i = 1; i <= 384; ++i) {
            double x   = view[0] + (view[2] - view[0]) * i / 384.0;
            auto point = screen(x, curve.sample(x, curve.repeat));
            draw->AddLine(previous, point, ImGui::GetColorU32(ImGuiCol_Text), 1.4f * dpi);
            previous = point;
        }
        auto mouse = ImGui::GetIO().MousePos;
        int hit = -1, handle = 0;
        float nearest = 8 * dpi;
        for (std::size_t i = 0; i < curve.keys.size(); ++i) {
            const auto& key = curve.keys[i];
            auto point      = screen(key.position, key.value);
            bool active_key = selected && this->selected_curve_key == static_cast<int>(i);
            if (active_key && key.right.interpolation == 0) {
                for (int side : {-1, 1}) {
                    auto offset  = side == -1 ? key.left.offset : key.right.offset;
                    auto control = screen(key.position + offset[0], key.value + offset[1]);
                    draw->AddLine(point, control, ImGui::GetColorU32(ImGuiCol_TextDisabled, .7f), dpi);
                    draw->AddCircleFilled(control, 3 * dpi, ImGui::GetColorU32(ImGuiCol_SliderGrab));
                    float distance = std::hypot(control.x - mouse.x, control.y - mouse.y);
                    if (distance < nearest) {
                        nearest = distance;
                        hit     = static_cast<int>(i);
                        handle  = side;
                    }
                }
            }
            draw->AddCircleFilled(point, active_key ? 4.5f * dpi : 3.5f * dpi, ImGui::GetColorU32(active_key ? ImGuiCol_SliderGrabActive : ImGuiCol_TextDisabled));
            float distance = std::hypot(point.x - mouse.x, point.y - mouse.y);
            if (distance < nearest) {
                nearest = distance;
                hit     = static_cast<int>(i);
                handle  = 0;
            }
        }
        draw->PopClipRect();

        // ============================================================================
        // Edit Keys and Navigate the Curve
        // ============================================================================
        bool changed = false;
        if (hovered && (ImGui::IsMouseClicked(ImGuiMouseButton_Left) || ImGui::IsMouseClicked(ImGuiMouseButton_Right) || ImGui::IsMouseClicked(ImGuiMouseButton_Middle))) {
            this->selected_curve        = curve_id;
            this->curve_view            = view;
            this->selected_curve_key    = hit;
            this->selected_curve_handle = handle;
            this->dragging_curve        = hit != -1 && ImGui::IsMouseClicked(ImGuiMouseButton_Left);
            this->editing_curve         = false;
            selected                    = true;
        }
        if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) {
            project.remember(impact);
            if (hit != -1) {
                curve.keys.erase(curve.keys.begin() + hit);
                this->selected_curve_key = -1;
            } else {
                auto p = position(mouse);
                node::CurveKey key{{0, {-.1, 0}}, {0, {.1, 0}}, 2, p[1], p[0]};
                auto at                  = std::upper_bound(curve.keys.begin(), curve.keys.end(), key.position, [](double x, const auto& point) { return x < point.position; });
                this->selected_curve_key = static_cast<int>(at - curve.keys.begin());
                curve.keys.insert(at, key);
            }
            changed              = true;
            this->dragging_curve = false;
        }
        if (selected && this->dragging_curve && ImGui::IsMouseDown(ImGuiMouseButton_Left) && (ImGui::GetIO().MouseDelta.x != 0 || ImGui::GetIO().MouseDelta.y != 0)) {
            if (!this->editing_curve) {
                project.remember(impact);
                this->editing_curve = true;
            }
            auto& key = curve.keys[this->selected_curve_key];
            auto p    = position(mouse);
            if (this->selected_curve_handle == 0) {
                if (this->selected_curve_key > 0) p[0] = std::max(p[0], curve.keys[this->selected_curve_key - 1].position + 1e-6);
                if (this->selected_curve_key + 1 < static_cast<int>(curve.keys.size())) p[0] = std::min(p[0], curve.keys[this->selected_curve_key + 1].position - 1e-6);
                key.position = p[0];
                key.value    = p[1];
            } else {
                auto& control  = this->selected_curve_handle == -1 ? key.left : key.right;
                auto& opposite = this->selected_curve_handle == -1 ? key.right : key.left;
                control.offset = {p[0] - key.position, p[1] - key.value};
                if (this->selected_curve_handle == -1) control.offset[0] = std::min(0.0, control.offset[0]);
                else control.offset[0] = std::max(0.0, control.offset[0]);
                if (key.handle_mode == 2) key.handle_mode = 0;
                if (key.handle_mode == 3) key.handle_mode = 1;
                if (key.handle_mode == 0) opposite.offset = {-control.offset[0], -control.offset[1]};
            }
            changed = true;
        }
        if (!ImGui::IsMouseDown(ImGuiMouseButton_Left)) this->dragging_curve = false;
        if (hovered && ImGui::IsMouseDragging(ImGuiMouseButton_Middle)) {
            double dx        = ImGui::GetIO().MouseDelta.x / size.x * (view[2] - view[0]);
            double dy        = ImGui::GetIO().MouseDelta.y / size.y * (view[3] - view[1]);
            this->curve_view = {view[0] - dx, view[1] + dy, view[2] - dx, view[3] + dy};
        }
        if (hovered && ImGui::GetIO().MouseWheel != 0) {
            this->selected_curve = curve_id;
            auto anchor          = position(mouse);
            double scale         = std::exp(-ImGui::GetIO().MouseWheel * .15);
            for (int i = 0; i < 4; ++i) this->curve_view[i] = anchor[i % 2] + (view[i] - anchor[i % 2]) * scale;
        }
        if (ImGui::BeginPopupContextItem("Curve menu")) {
            if (selected && this->selected_curve_key >= 0 && this->selected_curve_key < static_cast<int>(curve.keys.size())) {
                auto& key = curve.keys[this->selected_curve_key];
                if (ImGui::BeginMenu("Interpolation Mode")) {
                    constexpr const char* names[]{"Bezier", "Smooth", "Linear", "Constant"};
                    for (int i = 0; i < 4; ++i)
                        if (ImGui::MenuItem(names[i], nullptr, key.right.interpolation == i)) {
                            project.remember(impact);
                            key.left.interpolation = key.right.interpolation = i;
                            changed                                          = true;
                        }
                    ImGui::EndMenu();
                }
                if (key.right.interpolation == 0 && ImGui::BeginMenu("Bezier Handle")) {
                    constexpr const char* names[]{"Aligned", "Free", "Auto Clamped", "Auto Vectored"};
                    for (int i = 0; i < 4; ++i)
                        if (ImGui::MenuItem(names[i], nullptr, key.handle_mode == i)) {
                            project.remember(impact);
                            if (i == 0 && key.handle_mode != 0)
                                for (int c = 0; c < 2; ++c) {
                                    key.left.offset[c]  = (key.left.offset[c] - key.right.offset[c]) * .5;
                                    key.right.offset[c] = -key.left.offset[c];
                                }
                            key.handle_mode = i;
                            changed         = true;
                        }
                    ImGui::EndMenu();
                }
                if (ImGui::MenuItem("Reset Handle")) {
                    project.remember(impact);
                    key.handle_mode        = 2;
                    key.left.interpolation = key.right.interpolation = 0;
                    changed                                          = true;
                }
                if (ImGui::MenuItem("Delete")) {
                    project.remember(impact);
                    curve.keys.erase(curve.keys.begin() + this->selected_curve_key);
                    this->selected_curve_key = -1;
                    changed                  = true;
                }
                ImGui::Separator();
            }
            if (ImGui::MenuItem("Reset zoom and pan")) this->curve_view = default_view;
            ImGui::EndPopup();
        }
        if (selected && this->selected_curve_key >= 0 && this->selected_curve_key < static_cast<int>(curve.keys.size())) {
            auto& key = curve.keys[this->selected_curve_key];
            double point[]{key.position, key.value};
            ImGui::SetNextItemWidth(-1);
            bool edited = ImGui::DragScalarN("##Point", ImGuiDataType_Double, point, 2, .002f, nullptr, nullptr, "%.4f");
            if (edited) project.edit(curve_id + "/point", impact);
            if (ImGui::IsItemDeactivated()) project.finish_edit();
            if (edited) {
                if (this->selected_curve_key > 0) point[0] = std::max(point[0], curve.keys[this->selected_curve_key - 1].position + 1e-6);
                if (this->selected_curve_key + 1 < static_cast<int>(curve.keys.size())) point[0] = std::min(point[0], curve.keys[this->selected_curve_key + 1].position - 1e-6);
                key.position = point[0];
                key.value    = point[1];
                changed      = true;
            }
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("Position / Value");
        }
        if (changed) {
            curve.update_handles();
            graph.touch(impact);
        }
        ImGui::PopID();
    }
}
