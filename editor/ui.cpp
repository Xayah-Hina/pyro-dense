module;
#include <Windows.h>
#include <imgui.h>
#include <imgui_impl_vulkan.h>
#include <imgui_impl_win32.h>
module editor.ui;
import std;
import vulkan;
import render.renderer;
import editor.viewport;
import editor.nodes;
import editor.details;

namespace editor {
    Ui::Ui(render::Renderer& renderer, Viewport& viewport, void* window, float scale)
        : dpi(scale) {
        context        = ImGui::CreateContext();
        auto& io       = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.LogFilename = nullptr;
        body                   = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/SegUIVar.ttf", 14.f);
        title                  = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/seguisb.ttf", 14.f);
        auto& style = ImGui::GetStyle();
        ImGui::StyleColorsDark(&style);
        style.WindowBorderSize = 0;
        style.ChildBorderSize = 0;
        style.PopupBorderSize = 1;
        style.FrameBorderSize = 1;
        style.WindowRounding = 0;
        style.ChildRounding = 0;
        style.PopupRounding = 8;
        style.FrameRounding = 5;
        style.GrabRounding = 4;
        style.ScrollbarRounding = 4;
        style.ScrollbarSize = 7;
        style.WindowPadding = {14, 12};
        style.FramePadding = {8, 5};
        style.ItemSpacing = {10, 7};
        style.ItemInnerSpacing = {6, 4};
        style.CellPadding = {0, 4};
        style.FontSizeBase = 14;
        style.FontScaleDpi = dpi;
        style.Colors[ImGuiCol_Text] = {.86f, .89f, .93f, 1};
        style.Colors[ImGuiCol_TextDisabled] = {.52f, .57f, .64f, 1};
        style.Colors[ImGuiCol_WindowBg] = {.068f, .081f, .101f, 1};
        style.Colors[ImGuiCol_ChildBg] = {0, 0, 0, 0};
        style.Colors[ImGuiCol_PopupBg] = {.12f, .14f, .17f, 1};
        style.Colors[ImGuiCol_Border] = {.20f, .24f, .29f, 1};
        style.Colors[ImGuiCol_FrameBg] = {.077f, .091f, .115f, 1};
        style.Colors[ImGuiCol_FrameBgHovered] = {.13f, .16f, .20f, 1};
        style.Colors[ImGuiCol_FrameBgActive] = {.17f, .21f, .26f, 1};
        style.Colors[ImGuiCol_CheckMark] = {.63f, .75f, .90f, 1};
        style.Colors[ImGuiCol_SliderGrab] = {.42f, .53f, .67f, 1};
        style.Colors[ImGuiCol_SliderGrabActive] = {.63f, .75f, .90f, 1};
        style.Colors[ImGuiCol_Button] = {.15f, .18f, .22f, 1};
        style.Colors[ImGuiCol_ButtonHovered] = {.21f, .26f, .32f, 1};
        style.Colors[ImGuiCol_ButtonActive] = {.26f, .33f, .41f, 1};
        style.Colors[ImGuiCol_Header] = {.17f, .23f, .30f, 1};
        style.Colors[ImGuiCol_HeaderHovered] = {.20f, .27f, .35f, 1};
        style.Colors[ImGuiCol_HeaderActive] = {.25f, .33f, .43f, 1};
        style.Colors[ImGuiCol_Separator] = {.19f, .22f, .27f, 1};
        style.Colors[ImGuiCol_SeparatorHovered] = {.45f, .56f, .71f, 1};
        style.Colors[ImGuiCol_SeparatorActive] = {.63f, .75f, .90f, 1};
        style.Colors[ImGuiCol_ScrollbarBg] = {0, 0, 0, 0};
        style.Colors[ImGuiCol_ScrollbarGrab] = {.27f, .31f, .38f, .8f};
        style.Colors[ImGuiCol_ScrollbarGrabHovered] = {.37f, .43f, .52f, 1};
        style.Colors[ImGuiCol_ScrollbarGrabActive] = {.47f, .55f, .65f, 1};
        style.Colors[ImGuiCol_TextSelectedBg] = {.31f, .43f, .59f, .6f};
        style.ScaleAllSizes(dpi);
        ImGui_ImplWin32_Init(window);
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

    void Ui::draw(node::Graph& graph, float scale, bool paused, double simulation_ms, double render_ms, double fps, double time, const std::string& error, std::string_view project_name) {
        if (dpi != scale) {
            ImGui::GetStyle().ScaleAllSizes(scale / dpi);
            dpi = scale;
            ImGui::GetStyle().FontScaleDpi = dpi;
        }
        ImGui_ImplVulkan_NewFrame();
        ImGui_ImplWin32_NewFrame();
        ImGui::NewFrame();
        nodes.draw(graph, dpi, paused, error);
        draw_details(graph, nodes, dpi, time);
        ImGui::SetNextWindowPos({22 * dpi, 18 * dpi});
        ImGui::SetNextWindowSize({nodes.viewport[2] - 44 * dpi, 35 * dpi});
        ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, {0, 0});
        ImGui::PushStyleVar(ImGuiStyleVar_FrameBorderSize, 0);
        ImGui::Begin("Project", nullptr, ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoBackground | ImGuiWindowFlags_NoScrollbar);
        ImGui::PushStyleColor(ImGuiCol_Button, {0, 0, 0, 0});
        ImGui::PushFont(title, 14);
        if (ImGui::Button("PYRO")) ImGui::OpenPopup("Project menu");
        ImGui::PopFont();
        ImGui::PopStyleColor();
        if (ImGui::BeginPopup("Project menu")) {
            if (ImGui::MenuItem("New", "Ctrl+N")) nodes.new_requested = true;
            if (ImGui::MenuItem("Open...", "Ctrl+O")) nodes.open_requested = true;
            if (ImGui::MenuItem("Save", "Ctrl+S")) nodes.save_requested = true;
            ImGui::Separator();
            if (ImGui::MenuItem("Restart simulation", "R")) nodes.reset_requested = true;
            if (ImGui::MenuItem("Step", "Z", false, paused)) nodes.step_requested = true;
            ImGui::EndPopup();
        }
        ImGui::SameLine(0, 12 * dpi);
        ImGui::TextDisabled("|");
        ImGui::SameLine(0, 12 * dpi);
        ImGui::AlignTextToFramePadding();
        ImGui::TextDisabled("%.*s%s", static_cast<int>(project_name.size()), project_name.data(), nodes.modified ? " *" : "");
        ImGui::End();
        ImGui::PopStyleVar(2);
        auto* canvas = ImGui::GetForegroundDrawList();
        canvas->PushClipRect({0, 0}, {nodes.viewport[2], nodes.viewport[3]}, true);
        float margin = 25 * dpi, status_y = nodes.viewport[3] - 55 * dpi;
        canvas->AddCircleFilled({margin + 2 * dpi, status_y + 7 * dpi}, 2.5f * dpi, paused ? IM_COL32(191, 165, 128, 255) : IM_COL32(133, 179, 155, 255), 10);
        canvas->AddText(body, 11.5f * dpi, {margin + 13 * dpi, status_y}, IM_COL32(173, 185, 201, 255), paused ? "PAUSED" : "LIVE");
        auto clock = std::format("{:.2f} s", time);
        canvas->AddText(body, 11.5f * dpi, {margin + 88 * dpi, status_y}, IM_COL32(173, 185, 201, 255), clock.c_str());
        auto simulation = !paused && simulation_ms >= 0 ? std::format("{:.2f}", simulation_ms) : "--";
        auto rendering = !paused && render_ms >= 0 ? std::format("{:.2f}", render_ms) : "--";
        auto rate = !paused && fps >= 0 ? std::format("{:.1f} FPS", fps) : "-- FPS";
        auto timings = std::format("SIM {} ms    /    RENDER {} ms    /    {}", simulation, rendering, rate);
        canvas->AddText(body, 11.5f * dpi, {margin, nodes.viewport[3] - 31 * dpi}, IM_COL32(132, 146, 165, 255), timings.c_str());
        canvas->PopClipRect();
        ImGui::Render();
    }
}
