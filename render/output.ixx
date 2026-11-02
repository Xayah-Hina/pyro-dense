module;
#include <wincodec.h>
export module render.output;
import std;
import vulkan;
import render.renderer;
export namespace render {
    struct PngWriter {
        Renderer& renderer;
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Buffer buffer{nullptr};
        vk::raii::CommandBuffer commands{nullptr};
        vk::raii::Fence fence{nullptr};
        IWICImagingFactory2* factory{};
        void* pixels{};
        double readback_ms{};
        double encode_ms{};

        explicit PngWriter(Renderer& renderer);
        PngWriter(const PngWriter&) = delete;
        PngWriter& operator=(const PngWriter&) = delete;
        ~PngWriter();
        void write(unsigned int frame_index, const std::filesystem::path& path);
    };
}
