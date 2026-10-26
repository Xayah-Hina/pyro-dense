module;
#include <Windows.h>
#include <imgui.h>
#include <imgui_impl_vulkan.h>
#include <imgui_impl_win32.h>
module editor.ui;
import std;
import vulkan;
import editor.renderer;

namespace editor {
    Ui::Ui(Renderer& renderer, void* window, float scale)
        : dpi(scale) {
        context        = ImGui::CreateContext();
        auto& io       = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.LogFilename = nullptr;
        io.ConfigFlags |= ImGuiConfigFlags_NoMouseCursorChange;
        body                   = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/segoeui.ttf", 14.f);
        title                  = io.Fonts->AddFontFromFileTTF("C:/Windows/Fonts/seguisb.ttf", 20.f);
        auto& style            = ImGui::GetStyle();
        style.WindowBorderSize = 0;
        style.FontSizeBase     = 14;
        style.FontScaleDpi     = dpi;
        style.ScaleAllSizes(dpi);
        ImGui_ImplWin32_Init(window);
        ImGui::GetPlatformIO().Platform_CreateVkSurface = [](ImGuiViewport* viewport, ImU64 vk_instance, const void* vk_allocator, ImU64* out_surface) -> int {
            VkWin32SurfaceCreateInfoKHR surface_info{
                .sType = VK_STRUCTURE_TYPE_WIN32_SURFACE_CREATE_INFO_KHR,
                .hinstance = GetModuleHandleW(nullptr),
                .hwnd = static_cast<HWND>(viewport->PlatformHandleRaw),
            };
            return static_cast<int>(vkCreateWin32SurfaceKHR(reinterpret_cast<VkInstance>(vk_instance), &surface_info, static_cast<const VkAllocationCallbacks*>(vk_allocator), reinterpret_cast<VkSurfaceKHR*>(out_surface)));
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
        info.ImageCount                                   = static_cast<unsigned int>(renderer.images.size());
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

    void Ui::draw(float scale, bool paused, double simulation_ms, double render_ms, double fps) {
        if (dpi != scale) {
            ImGui::GetStyle().ScaleAllSizes(scale / dpi);
            dpi                            = scale;
            ImGui::GetStyle().FontScaleDpi = dpi;
        }
        ImGui_ImplVulkan_NewFrame();
        ImGui_ImplWin32_NewFrame();
        ImGui::NewFrame();
        auto* canvas = ImGui::GetForegroundDrawList();
        float margin = 30 * dpi;
        static constexpr char title_text[] = "PYRO";
        for (int letter = 0; letter < 4; ++letter) canvas->AddText(title, 19 * dpi, {margin + letter * 17 * dpi, 25 * dpi}, IM_COL32(221, 226, 233, 255), title_text + letter, title_text + letter + 1);
        canvas->AddRectFilled({margin, 57 * dpi}, {margin + 18 * dpi, 59 * dpi}, IM_COL32(224, 156, 91, 230), dpi);
        canvas->AddText(body, 11 * dpi, {margin + 27 * dpi, 51 * dpi}, IM_COL32(134, 145, 159, 255), "DEFAULT FLAME");
        float status_font_size = 12 * dpi;
        canvas->AddCircleFilled({margin + 3 * dpi, 83 * dpi}, 3 * dpi, paused ? IM_COL32(224, 171, 103, 255) : IM_COL32(111, 172, 151, 255));
        canvas->AddText(body, status_font_size, {margin + 14 * dpi, 76 * dpi}, IM_COL32(110, 121, 134, 255), paused ? "PAUSED" : "LIVE");
        canvas->AddLine({margin + 70 * dpi, 78 * dpi}, {margin + 70 * dpi, 88 * dpi}, IM_COL32(67, 77, 90, 180));
        auto simulation = !paused && simulation_ms >= 0 ? std::format("{:.2f}", simulation_ms) : "--";
        auto rendering  = !paused && render_ms >= 0 ? std::format("{:.2f}", render_ms) : "--";
        auto timings    = std::format("SIM {} ms   /   RENDER {} ms   /   ", simulation, rendering);
        canvas->AddText(body, status_font_size, {margin + 85 * dpi, 76 * dpi}, IM_COL32(110, 121, 134, 255), timings.c_str());
        constexpr std::array colors{IM_COL32(211, 111, 120, 255), IM_COL32(213, 140, 101, 255), IM_COL32(216, 189, 120, 255), IM_COL32(131, 201, 161, 255)};
        int fps_band    = fps > 58 ? 3 : fps >= 30 ? 2 : fps >= 1 ? 1 : 0;
        auto frame_rate = paused || fps < 0 ? std::string("-- FPS") : std::format("{:.1f} FPS", fps);
        float fps_x     = margin + 85 * dpi + body->CalcTextSizeA(status_font_size, std::numeric_limits<float>::max(), 0, timings.c_str()).x;
        canvas->AddText(body, status_font_size, {fps_x, 76 * dpi}, paused || fps < 0 ? IM_COL32(110, 121, 134, 255) : colors[fps_band], frame_rate.c_str());
        ImGui::Render();
    }
}
