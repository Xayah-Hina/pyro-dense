/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <wincodec.h>
export module headless.image_writer;
import std;
import vulkan;
import render.renderer;

export namespace headless {
    struct ImageWriter {
        double readback_ms{};
        double encode_ms{};

        ImageWriter(render::Device& device, vk::Extent2D image_size);
        ImageWriter(const ImageWriter&)            = delete;
        ImageWriter& operator=(const ImageWriter&) = delete;
        ~ImageWriter();
        void write(const render::RenderedFrame& source, const std::filesystem::path& path, bool linear = false, float pixel_aspect = 1.f);

    private:
        struct ComApartment {
            ComApartment();
            ~ComApartment();
        } apartment;
        render::Device& gpu;
        vk::Extent2D extent;
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Buffer buffer{nullptr};
        vk::raii::CommandBuffer commands{nullptr};
        vk::raii::Fence fence{nullptr};
        IWICImagingFactory2* factory{};
        void* pixels{};

        void write_exr(const std::filesystem::path& path, float pixel_aspect) const;
        static void check_wic(HRESULT result);
    };
}
