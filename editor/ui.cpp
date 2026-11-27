/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include <Windows.h>
#include <imgui.h>
#include <imgui_impl_vulkan.h>
#include <imgui_impl_win32.h>
module editor.ui;
import std;
import vulkan;
import render.renderer;
import editor.presentation;
import editor.node_canvas;
import editor.inspector;
namespace editor {
    Ui::Ui(render::Renderer& renderer, Presentation& viewport, void* window, float scale)
        : dpi(scale) {
        context  = ImGui::CreateContext();
        auto& io = ImGui::GetIO();
        io.ConfigFlags |= ImGuiConfigFlags_NavEnableKeyboard;
        io.IniFilename         = nullptr;
        io.LogFilename         = nullptr;
        body                   = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/SegUIVar.ttf", 14.f);
        title                  = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/seguisb.ttf", 14.f);
        brand                  = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/segoeuib.ttf", 24.f);
        auto& style            = ImGui::GetStyle();
        style.WindowBorderSize = style.ChildBorderSize = 0;
        style.FrameBorderSize = style.PopupBorderSize = 1;
        style.WindowRounding = style.ChildRounding = 0;
        style.PopupRounding                        = 3;
        style.FrameRounding = style.GrabRounding         = 3;
        style.ScrollbarRounding                          = 6;
        style.ScrollbarSize                              = 14;
        style.ScrollbarPadding                           = 4;
        style.WindowPadding                              = {16, 12};
        style.FramePadding                               = {8, 6};
        style.ItemSpacing                                = {10, 7};
        style.ItemInnerSpacing                           = {6, 4};
        style.CellPadding                                = {0, 5};
        style.FontSizeBase                               = 14;
        style.FontScaleDpi                               = dpi;
        style.Colors[ImGuiCol_Text]                      = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_TextDisabled]              = {.69f, .69f, .69f, 1};
        style.Colors[ImGuiCol_WindowBg]                  = {0, 0, 0, 1};
        style.Colors[ImGuiCol_ChildBg]                   = {.035f, .035f, .035f, 1};
        style.Colors[ImGuiCol_PopupBg]                   = {.035f, .035f, .035f, 1};
        style.Colors[ImGuiCol_Border]                    = {.275f, .275f, .275f, 1};
        style.Colors[ImGuiCol_BorderShadow]              = {0, 0, 0, 0};
        style.Colors[ImGuiCol_FrameBg]                   = {.078f, .078f, .078f, 1};
        style.Colors[ImGuiCol_FrameBgHovered]            = {.13f, .13f, .13f, 1};
        style.Colors[ImGuiCol_FrameBgActive]             = {.20f, .20f, .20f, 1};
        style.Colors[ImGuiCol_TitleBg]                   = {0, 0, 0, 1};
        style.Colors[ImGuiCol_TitleBgActive]             = {.035f, .035f, .035f, 1};
        style.Colors[ImGuiCol_TitleBgCollapsed]          = {0, 0, 0, 1};
        style.Colors[ImGuiCol_MenuBarBg]                 = {.035f, .035f, .035f, 1};
        style.Colors[ImGuiCol_ScrollbarBg]               = {0, 0, 0, 0};
        style.Colors[ImGuiCol_ScrollbarGrab]             = {1, 1, 1, .22f};
        style.Colors[ImGuiCol_ScrollbarGrabHovered]      = {1, 1, 1, .52f};
        style.Colors[ImGuiCol_ScrollbarGrabActive]       = {1, 1, 1, .85f};
        style.Colors[ImGuiCol_CheckMark]                 = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_CheckboxSelectedBg]        = {.20f, .20f, .20f, 1};
        style.Colors[ImGuiCol_SliderGrab]                = {.69f, .69f, .69f, 1};
        style.Colors[ImGuiCol_SliderGrabActive]          = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_Button]                    = {.078f, .078f, .078f, 1};
        style.Colors[ImGuiCol_ButtonHovered]             = {.18f, .18f, .18f, 1};
        style.Colors[ImGuiCol_ButtonActive]              = {.275f, .275f, .275f, 1};
        style.Colors[ImGuiCol_Header]                    = {.18f, .18f, .18f, 1};
        style.Colors[ImGuiCol_HeaderHovered]             = {.24f, .24f, .24f, 1};
        style.Colors[ImGuiCol_HeaderActive]              = {.30f, .30f, .30f, 1};
        style.Colors[ImGuiCol_Separator]                 = {.275f, .275f, .275f, 1};
        style.Colors[ImGuiCol_SeparatorHovered]          = {.50f, .50f, .50f, 1};
        style.Colors[ImGuiCol_SeparatorActive]           = {.69f, .69f, .69f, 1};
        style.Colors[ImGuiCol_ResizeGrip]                = {.69f, .69f, .69f, .2f};
        style.Colors[ImGuiCol_ResizeGripHovered]         = {.69f, .69f, .69f, .7f};
        style.Colors[ImGuiCol_ResizeGripActive]          = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_InputTextCursor]           = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_TabHovered]                = {.18f, .18f, .18f, 1};
        style.Colors[ImGuiCol_Tab]                       = {.035f, .035f, .035f, 1};
        style.Colors[ImGuiCol_TabSelected]               = {.13f, .13f, .13f, 1};
        style.Colors[ImGuiCol_TabSelectedOverline]       = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_TabDimmed]                 = {.035f, .035f, .035f, 1};
        style.Colors[ImGuiCol_TabDimmedSelected]         = {.078f, .078f, .078f, 1};
        style.Colors[ImGuiCol_TabDimmedSelectedOverline] = {.50f, .50f, .50f, 1};
        style.Colors[ImGuiCol_DockingPreview]            = {.96f, .96f, .96f, .25f};
        style.Colors[ImGuiCol_DockingEmptyBg]            = {0, 0, 0, 1};
        style.Colors[ImGuiCol_PlotLines]                 = {.69f, .69f, .69f, 1};
        style.Colors[ImGuiCol_PlotLinesHovered]          = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_PlotHistogram]             = {.69f, .69f, .69f, 1};
        style.Colors[ImGuiCol_PlotHistogramHovered]      = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_TableHeaderBg]             = {.078f, .078f, .078f, 1};
        style.Colors[ImGuiCol_TableBorderStrong]         = {.275f, .275f, .275f, 1};
        style.Colors[ImGuiCol_TableBorderLight]          = {.16f, .16f, .16f, 1};
        style.Colors[ImGuiCol_TableRowBg]                = {0, 0, 0, 0};
        style.Colors[ImGuiCol_TableRowBgAlt]             = {1, 1, 1, .025f};
        style.Colors[ImGuiCol_TextLink]                  = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_TextSelectedBg]            = {1, 1, 1, .24f};
        style.Colors[ImGuiCol_TreeLines]                 = {.275f, .275f, .275f, 1};
        style.Colors[ImGuiCol_DragDropTarget]            = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_DragDropTargetBg]          = {1, 1, 1, .08f};
        style.Colors[ImGuiCol_UnsavedMarker]             = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_NavCursor]                 = {.96f, .96f, .96f, 1};
        style.Colors[ImGuiCol_NavWindowingHighlight]     = {1, 1, 1, .7f};
        style.Colors[ImGuiCol_NavWindowingDimBg]         = {0, 0, 0, .65f};
        style.Colors[ImGuiCol_ModalWindowDimBg]          = {0, 0, 0, .65f};
        style.ScaleAllSizes(dpi);
        layout.update(static_cast<float>(renderer.extent.width), static_cast<float>(renderer.extent.height), dpi);
        ImGui_ImplWin32_Init(window);
        ImGui::GetPlatformIO().Platform_CreateVkSurface = [](ImGuiViewport* platform_window, ImU64 instance_handle, const void* allocator, ImU64* output_surface) -> int {
            VkWin32SurfaceCreateInfoKHR surface_info{.sType = VK_STRUCTURE_TYPE_WIN32_SURFACE_CREATE_INFO_KHR, .hinstance = GetModuleHandleW(nullptr), .hwnd = static_cast<HWND>(platform_window->PlatformHandleRaw)};
            VkSurfaceKHR surface{};
            auto result     = vkCreateWin32SurfaceKHR(std::bit_cast<VkInstance>(instance_handle), &surface_info, static_cast<const VkAllocationCallbacks*>(allocator), &surface);
            *output_surface = std::bit_cast<ImU64>(surface);
            return static_cast<int>(result);
        };
        VkFormat color = VK_FORMAT_B8G8R8A8_UNORM;
        ImGui_ImplVulkan_InitInfo info{};
        info.ApiVersion                                   = VK_API_VERSION_1_4;
        info.Instance                                     = static_cast<VkInstance>(*renderer.instance);
        info.PhysicalDevice                               = static_cast<VkPhysicalDevice>(*renderer.physical);
        info.Device                                       = static_cast<VkDevice>(*renderer.device);
        info.QueueFamily                                  = renderer.queue_family;
        info.Queue                                        = static_cast<VkQueue>(*renderer.queue);
        info.DescriptorPoolSize                           = 32;
        info.MinImageCount                                = 2;
        info.ImageCount                                   = static_cast<unsigned int>(viewport.images.size());
        info.PipelineInfoMain.MSAASamples                 = VK_SAMPLE_COUNT_1_BIT;
        info.UseDynamicRendering                          = true;
        info.PipelineInfoMain.PipelineRenderingCreateInfo = {VK_STRUCTURE_TYPE_PIPELINE_RENDERING_CREATE_INFO, nullptr, 0, 1, &color, VK_FORMAT_UNDEFINED, VK_FORMAT_UNDEFINED};
        ImGui_ImplVulkan_Init(&info);
    }
    Ui::~Ui() {
        ImGui_ImplVulkan_Shutdown();
        ImGui_ImplWin32_Shutdown();
        ImGui::DestroyContext(context);
    }
    void Ui::draw(Document& project, const node::Evaluation* evaluated, float scale, bool paused, const ViewportStatistics& statistics, double timeline_time, const std::string& error, std::string_view project_name) {
        if (dpi != scale) {
            ImGui::GetStyle().ScaleAllSizes(scale / dpi);
            dpi                            = scale;
            ImGui::GetStyle().FontScaleDpi = dpi;
        }
        ImGui_ImplVulkan_NewFrame();
        ImGui_ImplWin32_NewFrame();
        ImGui::NewFrame();
        auto& io = ImGui::GetIO();
        if (!io.WantTextInput) {
            for (auto [key, forward] : std::array{std::pair{ImGuiKey_Z, false}, std::pair{ImGuiKey_Y, true}})
                if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | key)) {
                    std::vector<std::uint64_t> previous_nodes;
                    for (const auto& item : project.graph.nodes) previous_nodes.push_back(item.id);
                    if (project.restore(forward)) {
                        std::vector<std::uint64_t> restored_nodes;
                        for (const auto& item : project.graph.nodes)
                            if (std::ranges::find(previous_nodes, item.id) == previous_nodes.end()) restored_nodes.push_back(item.id);
                        if (!restored_nodes.empty()) {
                            nodes.selection        = std::move(restored_nodes);
                            nodes.reveal_requested = true;
                        }
                        inspector.inspected_id = 0;
                    }
                }
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_Enter)) project.apply_pending();
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_N)) new_requested = true;
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_O)) open_requested = true;
            if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiMod_Shift | ImGuiKey_S)) save_as_requested = true;
            else if (ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_S)) save_requested = true;
            if (ImGui::IsKeyPressed(ImGuiKey_R)) reset_requested = true;
            if (ImGui::IsKeyPressed(ImGuiKey_Z) && !io.KeyCtrl && paused) step_requested = true;
            if (ImGui::IsKeyPressed(ImGuiKey_F3, false)) performance_details = !performance_details;
        }
        layout.update(io.DisplaySize.x, io.DisplaySize.y, dpi);
        constexpr auto flags = ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoScrollWithMouse | ImGuiWindowFlags_NoBackground | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoFocusOnAppearing;
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 0});
        ImGui::PushStyleVar(ImGuiStyleVar_WindowMinSize, {0, 0});
        for (int axis = 0; axis < 2; ++axis) {
            auto rectangle = axis == 0 ? layout.vertical_split : layout.horizontal_split;
            ImGui::SetNextWindowPos({rectangle.x, rectangle.y});
            ImGui::SetNextWindowSize({rectangle.width, rectangle.height});
            ImGui::Begin(axis == 0 ? "Workspace divider" : "Inspector divider", nullptr, flags);
            ImGui::InvisibleButton("Resize", {rectangle.width, rectangle.height});
            bool hovered = ImGui::IsItemHovered(), active = ImGui::IsItemActive();
            if (hovered || active) ImGui::SetMouseCursor(axis == 0 ? ImGuiMouseCursor_ResizeEW : ImGuiMouseCursor_ResizeNS);
            auto& fraction = axis == 0 ? layout.workspace_fraction : layout.graph_fraction;
            if (hovered && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) fraction = axis == 0 ? Layout{}.workspace_fraction : Layout{}.graph_fraction;
            if (active) fraction = std::clamp(fraction + (axis == 0 ? -io.MouseDelta.x / io.DisplaySize.x : io.MouseDelta.y / io.DisplaySize.y), axis == 0 ? .28f : .30f, axis == 0 ? .56f : .75f);
            layout.update(io.DisplaySize.x, io.DisplaySize.y, dpi);
            rectangle    = axis == 0 ? layout.vertical_split : layout.horizontal_split;
            auto* canvas = ImGui::GetWindowDrawList();
            ImVec2 minimum{rectangle.x, rectangle.y}, maximum{rectangle.x + rectangle.width, rectangle.y + rectangle.height};
            canvas->PushClipRect(minimum, maximum, false);
            ImVec2 center{rectangle.x + rectangle.width * .5f, rectangle.y + rectangle.height * .5f};
            float line_width    = active ? std::round(3 * dpi) : hovered ? std::round(2 * dpi) : 1;
            float half_width    = line_width * .5f;
            ImVec2 line_minimum = axis == 0 ? ImVec2{center.x - half_width, minimum.y} : ImVec2{minimum.x, center.y - half_width};
            ImVec2 line_maximum = axis == 0 ? ImVec2{center.x + half_width, maximum.y} : ImVec2{maximum.x, center.y + half_width};
            canvas->AddRectFilled(line_minimum, line_maximum, ImGui::GetColorU32(ImGuiCol_Text, active ? 1.f : hovered ? .75f : .10f));
            canvas->PopClipRect();
            ImGui::End();
        }
        ImGui::PopStyleVar(2);
        if (!document_error.empty()) {
            bool visible = true;
            if (ImGui::Begin("Scene File Error", &visible, ImGuiWindowFlags_AlwaysAutoResize)) ImGui::TextUnformatted(document_error.c_str());
            ImGui::End();
            if (!visible) document_error.clear();
        }
        nodes.draw(project, layout.nodes, dpi, title, error);
        inspector.draw(project, nodes, evaluated, layout.details, dpi, title, timeline_time);
        auto* canvas     = ImGui::GetBackgroundDrawList();
        auto caption     = std::format("/  {}{}", project_name, project.modified ? " *" : "");
        const auto& view = layout.viewport;
        canvas->PushClipRect({view.x + 20 * dpi, view.y}, {view.x + view.width - 20 * dpi, view.y + view.height}, true);
        float brand_size = 24 * dpi, caption_size = 16 * dpi;
        ImVec2 brand_position{view.x + 20 * dpi, view.y + (Layout::drag_height * dpi - brand_size) * .5f};
        float brand_width = brand->CalcTextSizeA(brand_size, std::numeric_limits<float>::max(), 0, "PYRO").x;
        ImVec2 caption_position{brand_position.x + brand_width + 14 * dpi, view.y + (Layout::drag_height * dpi - caption_size) * .5f};
        canvas->AddText(brand, brand_size, {brand_position.x + dpi, brand_position.y + dpi}, IM_COL32(0, 0, 0, 230), "PYRO");
        canvas->AddText(brand, brand_size, brand_position, ImGui::GetColorU32(ImGuiCol_Text), "PYRO");
        canvas->AddText(body, caption_size, {caption_position.x + dpi, caption_position.y + dpi}, IM_COL32(0, 0, 0, 230), caption.c_str());
        canvas->AddText(body, caption_size, caption_position, ImGui::GetColorU32(ImGuiCol_TextDisabled), caption.c_str());
        constexpr ImU32 muted = IM_COL32(146, 146, 146, 255), light = IM_COL32(202, 202, 202, 255), white = IM_COL32(238, 238, 238, 255);
        constexpr ImU32 green = IM_COL32(133, 211, 164, 255), amber = IM_COL32(233, 183, 105, 255), red = IM_COL32(239, 124, 124, 255), blue = IM_COL32(124, 190, 225, 255);
        float panel_x = view.x + 20 * dpi, panel_y = view.y + (Layout::drag_height + 12) * dpi;
        float panel_width  = std::min(360 * dpi, view.width - 40 * dpi);
        float stage_height = 26 * dpi;
        float panel_height = 200 * dpi;
        if (performance_details) panel_height += 86 * dpi + stage_height * static_cast<float>(statistics.stage_ms.size());
        canvas->AddRectFilled({panel_x, panel_y}, {panel_x + panel_width, panel_y + panel_height}, IM_COL32(8, 8, 8, 250), 5 * dpi);
        float left = panel_x + 14 * dpi, right = panel_x + panel_width - 14 * dpi, y = panel_y + 14 * dpi;
        auto text = [&](ImFont* font, float size, ImVec2 position, ImU32 color, std::string_view value) { canvas->AddText(font, size * dpi, position, color, value.data(), value.data() + value.size()); };
        auto row  = [&](std::string_view label, std::string_view value) {
            text(body, 14, {left, y}, muted, label);
            float width = body->CalcTextSizeA(14 * dpi, std::numeric_limits<float>::max(), 0, value.data(), value.data() + value.size()).x;
            text(body, 14, {right - width, y}, light, value);
            y += 20 * dpi;
        };
        auto rate        = statistics.viewport_idle ? "VIEW IDLE" : statistics.fps >= 0 ? std::format("{:.1f} FPS", statistics.fps) : "-- FPS";
        ImU32 rate_color = statistics.viewport_idle || statistics.fps < 0 ? muted : statistics.fps >= 59 ? green : statistics.fps >= 45 ? amber : red;
        canvas->AddCircleFilled({left + 3 * dpi, y + 8 * dpi}, 2.5f * dpi, paused ? amber : green, 12);
        text(title, 15, {left + 14 * dpi, y}, paused ? amber : green, paused ? "PAUSED" : "LIVE");
        float rate_width = title->CalcTextSizeA(16 * dpi, std::numeric_limits<float>::max(), 0, rate.c_str()).x;
        text(title, 16, {right - rate_width, y}, rate_color, rate);
        y += 32 * dpi;
        double budget = statistics.domain.timestep * 1000;
        const std::array<std::pair<std::string_view, double>, 2> metrics{{{"Step GPU", performance_details ? statistics.stage_step_ms : statistics.simulation_ms}, {statistics.viewport_idle ? "Last render GPU" : "Render GPU", statistics.render_ms}}};
        float column_width = (right - left - 20 * dpi) * .5f;
        for (std::size_t i = 0; i < metrics.size(); ++i) {
            const auto& [label, milliseconds] = metrics[i];
            float x                           = left + static_cast<float>(i) * (column_width + 20 * dpi);
            text(body, 13, {x, y}, muted, label);
            auto value  = milliseconds >= 0 ? std::format("{:.2f} ms", milliseconds) : "--";
            ImU32 color = milliseconds < 0 ? muted : milliseconds > 2 * budget ? red : milliseconds > budget ? amber : blue;
            text(title, 20, {x, y + 18 * dpi}, color, value);
        }
        y += 60 * dpi;
        row("Frame / Time", std::format("{} / {:.2f} s", statistics.frame, statistics.time));
        const auto& domain = statistics.domain;
        double voxels      = static_cast<double>(domain.size[0]) * domain.size[1] * domain.size[2];
        row("Grid", std::format("{} x {} x {}  /  {:.1f} M", domain.size[0], domain.size[1], domain.size[2], voxels * 1e-6));
        row("Voxel / dt / Upscale", std::format("{:.3g} / {:.2f} ms / {}x", domain.voxel_size, domain.timestep * 1000, domain.upscale));
        row("CPU / Step", statistics.cpu_ms >= 0 ? std::format("{:.2f} ms", statistics.cpu_ms) : "--");
        if (performance_details) {
            y += 12 * dpi;
            canvas->AddLine({left, y}, {right, y}, IM_COL32(255, 255, 255, 32));
            y += 12 * dpi;
            text(title, 13, {left, y}, white, "Solver stages");
            constexpr std::string_view columns = "Time / Share";
            float columns_width                = body->CalcTextSizeA(12 * dpi, std::numeric_limits<float>::max(), 0, columns.data(), columns.data() + columns.size()).x;
            text(body, 12, {right - columns_width, y}, muted, columns);
            y += 24 * dpi;
            double core_ms = 0;
            for (double value : statistics.stage_ms) core_ms += value;
            constexpr std::array<std::string_view, 6> labels{"Advection", "Sources & Diffusion", "Vorticity", "Collision Preparation", "Pressure Projection", "Particles"};
            constexpr std::size_t pressure_projection_stage = 4;
            constexpr std::array<ImU32, 6> colors{IM_COL32(125, 181, 235, 255), IM_COL32(224, 169, 112, 255), IM_COL32(180, 153, 222, 255), IM_COL32(133, 181, 192, 255), IM_COL32(113, 197, 167, 255), IM_COL32(208, 177, 208, 255)};
            for (std::size_t stage = 0; stage < labels.size(); ++stage) {
                double fraction = core_ms > 0 ? statistics.stage_ms[stage] / core_ms : 0;
                text(body, 14, {left, y}, light, labels[stage]);
                auto value        = statistics.stage_frame ? std::format("{:.2f} ms", statistics.stage_ms[stage]) : "--";
                auto share        = statistics.stage_frame ? std::format("{:.0f}%", 100 * fraction) : "--";
                float width       = body->CalcTextSizeA(14 * dpi, std::numeric_limits<float>::max(), 0, value.c_str()).x;
                float share_width = body->CalcTextSizeA(13 * dpi, std::numeric_limits<float>::max(), 0, share.c_str()).x;
                text(body, 14, {right - 48 * dpi - width, y}, light, value);
                text(body, 13, {right - share_width, y}, muted, share);
                if (fraction > 0) canvas->AddRectFilled({left, y + 19 * dpi}, {left + std::min(160 * dpi, (right - left) * .5f) * static_cast<float>(fraction), y + 21 * dpi}, colors[stage]);
                y += stage_height;
                if (stage == pressure_projection_stage) row("Residual RMS / Max", statistics.stage_frame ? std::format("{:.2e} / {:.2e}", statistics.pressure_residual[0], statistics.pressure_residual[1]) : "--");
            }
            y += 6 * dpi;
            auto sample = statistics.stage_frame ? std::format("{} #{} / {:.1f} s ago", paused ? "Last SIM sample" : "SIM sample", statistics.stage_frame, statistics.stage_age) : "Waiting for a simulation step";
            text(body, 12, {left, y}, muted, sample);
        }
        canvas->PopClipRect();
        ImGui::Render();
    }
}
