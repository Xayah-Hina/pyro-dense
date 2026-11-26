/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include <wincodec.h>
export module render.image_output;
import std;
import vulkan;
import render.renderer;

export namespace render {
    struct ImageWriter {
        Renderer& renderer;
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Buffer buffer{nullptr};
        vk::raii::CommandBuffer commands{nullptr};
        vk::raii::Fence fence{nullptr};
        IWICImagingFactory2* factory{};
        void* pixels{};
        double readback_ms{};
        double encode_ms{};
        explicit ImageWriter(Renderer& renderer);
        ImageWriter(const ImageWriter&)            = delete;
        ImageWriter& operator=(const ImageWriter&) = delete;
        ~ImageWriter();
        void write(unsigned int frame_index, const std::filesystem::path& path, bool linear = false);

    private:
        static void check_wic(HRESULT result);
    };
}
