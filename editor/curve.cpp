module;
#include <graph.cuh>
#include <imgui.h>
module editor.curve;
import std;
import editor.nodes;
namespace editor {
    void draw_curve(node::Curve& curve, node::Graph& graph, NodeEditor& state, float dpi, const char* label) {
        ImGui::PushID(curve.name.c_str());
        ImGui::TextUnformatted(label);
        auto origin = ImGui::GetCursorScreenPos();
        ImVec2 size{ImGui::GetContentRegionAvail().x, 148 * dpi};
        ImGui::InvisibleButton("Curve", size, ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonMiddle | ImGuiButtonFlags_MouseButtonRight);
        bool hovered = ImGui::IsItemHovered();
        bool selected = state.selected_curve == curve.name;
        auto view = selected ? state.curve_view : std::array<double, 4>{0, -.1, 1, 1.1};
        auto screen = [&](double x, double y) { return ImVec2{origin.x + static_cast<float>((x - view[0]) / (view[2] - view[0])) * size.x, origin.y + size.y - static_cast<float>((y - view[1]) / (view[3] - view[1])) * size.y}; };
        auto position = [&](ImVec2 point) { return std::array<double, 2>{view[0] + (point.x - origin.x) / size.x * (view[2] - view[0]), view[1] + (origin.y + size.y - point.y) / size.y * (view[3] - view[1])}; };
        auto* draw = ImGui::GetWindowDrawList();
        draw->AddRectFilled(origin, {origin.x + size.x, origin.y + size.y}, IM_COL32(37, 40, 40, 255), 3 * dpi);
        draw->PushClipRect(origin, {origin.x + size.x, origin.y + size.y}, true);
        for (int i = 0; i <= 4; ++i) {
            float x = origin.x + size.x * i / 4.f, y = origin.y + size.y * i / 4.f;
            draw->AddLine({x, origin.y}, {x, origin.y + size.y}, IM_COL32(56, 61, 61, 255));
            draw->AddLine({origin.x, y}, {origin.x + size.x, y}, IM_COL32(56, 61, 61, 255));
        }
        auto previous = screen(view[0], node::sample_curve(curve.keys, view[0]));
        for (int i = 1; i <= 384; ++i) {
            double x = view[0] + (view[2] - view[0]) * i / 384.0;
            auto point = screen(x, node::sample_curve(curve.keys, x));
            draw->AddLine(previous, point, IM_COL32(195, 208, 212, 255), 1.4f * dpi);
            previous = point;
        }
        auto mouse = ImGui::GetIO().MousePos;
        int hit = -1, handle = 0;
        float nearest = 8 * dpi;
        for (std::size_t i = 0; i < curve.keys.size(); ++i) {
            const auto& key = curve.keys[i];
            auto point = screen(key.position, key.value);
            bool active_key = selected && state.selected_curve_key == static_cast<int>(i);
            if (active_key && key.right.interpolation == 0) {
                for (int side : {-1, 1}) {
                    auto offset = side == -1 ? key.left.offset : key.right.offset;
                    auto control = screen(key.position + offset[0], key.value + offset[1]);
                    draw->AddLine(point, control, IM_COL32(100, 119, 127, 255), dpi);
                    draw->AddCircleFilled(control, 3 * dpi, IM_COL32(154, 180, 191, 255));
                    float distance = std::hypot(control.x - mouse.x, control.y - mouse.y);
                    if (distance < nearest) { nearest = distance; hit = static_cast<int>(i); handle = side; }
                }
            }
            draw->AddCircleFilled(point, active_key ? 4.5f * dpi : 3.5f * dpi, active_key ? IM_COL32(97, 185, 229, 255) : IM_COL32(218, 223, 224, 255));
            float distance = std::hypot(point.x - mouse.x, point.y - mouse.y);
            if (distance < nearest) { nearest = distance; hit = static_cast<int>(i); handle = 0; }
        }
        draw->PopClipRect();
        bool changed = false;
        if (hovered && (ImGui::IsMouseClicked(ImGuiMouseButton_Left) || ImGui::IsMouseClicked(ImGuiMouseButton_Right) || ImGui::IsMouseClicked(ImGuiMouseButton_Middle))) {
            state.selected_curve = curve.name;
            state.curve_view = view;
            state.selected_curve_key = hit;
            state.selected_curve_handle = handle;
            state.dragging_curve = hit != -1 && ImGui::IsMouseClicked(ImGuiMouseButton_Left);
            state.editing_curve = false;
            selected = true;
        }
        if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) {
            state.remember(graph);
            if (hit != -1) {
                curve.keys.erase(curve.keys.begin() + hit);
                state.selected_curve_key = -1;
            } else {
                auto p = position(mouse);
                node::CurveKey key{{0, {-.1, 0}}, {0, {.1, 0}}, 2, p[1], p[0]};
                auto at = std::upper_bound(curve.keys.begin(), curve.keys.end(), key.position, [](double x, const auto& point) { return x < point.position; });
                state.selected_curve_key = static_cast<int>(at - curve.keys.begin());
                curve.keys.insert(at, key);
            }
            changed = true;
            state.dragging_curve = false;
        }
        if (selected && state.dragging_curve && ImGui::IsMouseDown(ImGuiMouseButton_Left) && (ImGui::GetIO().MouseDelta.x != 0 || ImGui::GetIO().MouseDelta.y != 0)) {
            if (!state.editing_curve) { state.remember(graph); state.editing_curve = true; }
            auto& key = curve.keys[state.selected_curve_key];
            auto p = position(mouse);
            if (state.selected_curve_handle == 0) {
                if (state.selected_curve_key > 0) p[0] = std::max(p[0], curve.keys[state.selected_curve_key - 1].position + 1e-6);
                if (state.selected_curve_key + 1 < static_cast<int>(curve.keys.size())) p[0] = std::min(p[0], curve.keys[state.selected_curve_key + 1].position - 1e-6);
                key.position = p[0];
                key.value = p[1];
            } else {
                auto& control = state.selected_curve_handle == -1 ? key.left : key.right;
                auto& opposite = state.selected_curve_handle == -1 ? key.right : key.left;
                control.offset = {p[0] - key.position, p[1] - key.value};
                if (state.selected_curve_handle == -1) control.offset[0] = std::min(0.0, control.offset[0]);
                else control.offset[0] = std::max(0.0, control.offset[0]);
                if (key.handle_mode == 2) key.handle_mode = 0;
                if (key.handle_mode == 3) key.handle_mode = 1;
                if (key.handle_mode == 0) opposite.offset = {-control.offset[0], -control.offset[1]};
            }
            changed = true;
        }
        if (!ImGui::IsMouseDown(ImGuiMouseButton_Left)) state.dragging_curve = false;
        if (hovered && ImGui::IsMouseDragging(ImGuiMouseButton_Middle)) {
            double dx = ImGui::GetIO().MouseDelta.x / size.x * (view[2] - view[0]);
            double dy = ImGui::GetIO().MouseDelta.y / size.y * (view[3] - view[1]);
            state.curve_view = {view[0] - dx, view[1] + dy, view[2] - dx, view[3] + dy};
        }
        if (hovered && ImGui::GetIO().MouseWheel != 0) {
            state.selected_curve = curve.name;
            auto anchor = position(mouse);
            double scale = std::exp(-ImGui::GetIO().MouseWheel * .15);
            for (int i = 0; i < 4; ++i) state.curve_view[i] = anchor[i % 2] + (view[i] - anchor[i % 2]) * scale;
        }
        if (ImGui::BeginPopupContextItem("Curve menu")) {
            if (selected && state.selected_curve_key >= 0 && state.selected_curve_key < static_cast<int>(curve.keys.size())) {
                auto& key = curve.keys[state.selected_curve_key];
                if (ImGui::BeginMenu("Interpolation Mode")) {
                    constexpr const char* names[]{"Bezier", "Smooth", "Linear", "Constant"};
                    for (int i = 0; i < 4; ++i)
                        if (ImGui::MenuItem(names[i], nullptr, key.right.interpolation == i)) {
                            state.remember(graph);
                            key.left.interpolation = key.right.interpolation = i;
                            changed = true;
                        }
                    ImGui::EndMenu();
                }
                if (key.right.interpolation == 0 && ImGui::BeginMenu("Bezier Handle")) {
                    constexpr const char* names[]{"Aligned", "Free", "Auto Clamped", "Auto Vectored"};
                    for (int i = 0; i < 4; ++i)
                        if (ImGui::MenuItem(names[i], nullptr, key.handle_mode == i)) {
                            state.remember(graph);
                            if (i == 0 && key.handle_mode != 0)
                                for (int c = 0; c < 2; ++c) {
                                    key.left.offset[c] = (key.left.offset[c] - key.right.offset[c]) * .5;
                                    key.right.offset[c] = -key.left.offset[c];
                                }
                            key.handle_mode = i;
                            changed = true;
                        }
                    ImGui::EndMenu();
                }
                if (ImGui::MenuItem("Reset Handle")) {
                    state.remember(graph);
                    key.handle_mode = 2;
                    key.left.interpolation = key.right.interpolation = 0;
                    changed = true;
                }
                if (ImGui::MenuItem("Delete")) {
                    state.remember(graph);
                    curve.keys.erase(curve.keys.begin() + state.selected_curve_key);
                    state.selected_curve_key = -1;
                    changed = true;
                }
                ImGui::Separator();
            }
            if (ImGui::MenuItem("Flip Horizontally")) {
                state.remember(graph);
                std::reverse(curve.keys.begin(), curve.keys.end());
                for (auto& key : curve.keys) {
                    key.position = 1.0 - key.position;
                    std::swap(key.left, key.right);
                    key.left.offset[0] = -key.left.offset[0];
                    key.right.offset[0] = -key.right.offset[0];
                }
                state.selected_curve_key = -1;
                changed = true;
            }
            if (ImGui::MenuItem("Flip Vertically")) {
                state.remember(graph);
                for (auto& key : curve.keys) {
                    key.value = 1.0 - key.value;
                    key.left.offset[1] = -key.left.offset[1];
                    key.right.offset[1] = -key.right.offset[1];
                }
                changed = true;
            }
            if (ImGui::MenuItem("Reset zoom and pan")) state.curve_view = {0, -.1, 1, 1.1};
            ImGui::EndPopup();
        }
        if (selected && state.selected_curve_key >= 0 && state.selected_curve_key < static_cast<int>(curve.keys.size())) {
            auto& key = curve.keys[state.selected_curve_key];
            double point[]{key.position, key.value};
            ImGui::SetNextItemWidth(-1);
            bool edited = ImGui::DragScalarN("##Point", ImGuiDataType_Double, point, 2, .002f, nullptr, nullptr, "%.4f");
            if (ImGui::IsItemActivated()) state.remember(graph);
            if (edited) {
                if (state.selected_curve_key > 0) point[0] = std::max(point[0], curve.keys[state.selected_curve_key - 1].position + 1e-6);
                if (state.selected_curve_key + 1 < static_cast<int>(curve.keys.size())) point[0] = std::min(point[0], curve.keys[state.selected_curve_key + 1].position - 1e-6);
                key.position = point[0];
                key.value = point[1];
                changed = true;
            }
            if (ImGui::IsItemHovered()) ImGui::SetTooltip("Position / Value");
        }
        if (changed) {
            node::update_curve_handles(curve.keys);
            node::touch(graph, node::Change::simulation);
        }
        ImGui::PopID();
    }
}
