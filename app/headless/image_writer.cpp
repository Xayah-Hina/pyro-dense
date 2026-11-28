/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <Windows.h>
#include <objbase.h>
#include <wincodec.h>
#include <wrl/client.h>
module headless.image_writer;
import std;
import vulkan;
import render.renderer;

namespace headless {
    ImageWriter::ImageWriter(render::Device& device, vk::Extent2D image_size)
        : gpu(device), extent(image_size) {
        auto bytes         = static_cast<vk::DeviceSize>(extent.width) * extent.height * 16;
        buffer             = vk::raii::Buffer(gpu.device, {.size = bytes, .usage = vk::BufferUsageFlagBits::eTransferDst, .sharingMode = vk::SharingMode::eExclusive});
        auto requirements  = buffer.getMemoryRequirements();
        auto properties    = gpu.physical.getMemoryProperties();
        auto flags         = vk::MemoryPropertyFlagBits::eHostVisible | vk::MemoryPropertyFlagBits::eHostCoherent | vk::MemoryPropertyFlagBits::eHostCached;
        std::uint32_t type = 0;
        while (!(requirements.memoryTypeBits & (1u << type)) || (properties.memoryTypes[type].propertyFlags & flags) != flags) ++type;
        memory = vk::raii::DeviceMemory(gpu.device, {.allocationSize = requirements.size, .memoryTypeIndex = type});
        buffer.bindMemory(*memory, 0);
        pixels         = memory.mapMemory(0, bytes);
        auto allocated = gpu.device.allocateCommandBuffers({.commandPool = *gpu.commands, .level = vk::CommandBufferLevel::ePrimary, .commandBufferCount = 1});
        commands       = std::move(allocated[0]);
        fence          = vk::raii::Fence(gpu.device, vk::FenceCreateInfo{});
        check_wic(CoCreateInstance(CLSID_WICImagingFactory2, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&factory)));
    }
    ImageWriter::~ImageWriter() {
        if (pixels) memory.unmapMemory();
        if (factory) factory->Release();
    }
    void ImageWriter::write(const render::RenderedFrame& source, const std::filesystem::path& path, bool linear, float pixel_aspect) {
        auto begin  = std::chrono::steady_clock::now();
        commands.reset();
        commands.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        vk::BufferImageCopy region{.imageSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 1}, .imageExtent = {extent.width, extent.height, 1}};
        if (linear) {
            vk::ImageMemoryBarrier2 readable{.srcStageMask = vk::PipelineStageFlagBits2::eAllCommands, .srcAccessMask = vk::AccessFlagBits2::eMemoryWrite, .dstStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .dstAccessMask = vk::AccessFlagBits2::eTransferRead, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eTransferSrcOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = source.hdr, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
            commands.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &readable});
            commands.copyImageToBuffer(source.hdr, vk::ImageLayout::eTransferSrcOptimal, *buffer, region);
            vk::ImageMemoryBarrier2 writable{.srcStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .srcAccessMask = vk::AccessFlagBits2::eTransferRead, .dstStageMask = vk::PipelineStageFlagBits2::eAllCommands, .dstAccessMask = vk::AccessFlagBits2::eMemoryRead | vk::AccessFlagBits2::eMemoryWrite, .oldLayout = vk::ImageLayout::eTransferSrcOptimal, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = source.hdr, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
            commands.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &writable});
        } else commands.copyImageToBuffer(source.color, vk::ImageLayout::eTransferSrcOptimal, *buffer, region);
        vk::BufferMemoryBarrier2 readable{.srcStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .srcAccessMask = vk::AccessFlagBits2::eTransferWrite, .dstStageMask = vk::PipelineStageFlagBits2::eHost, .dstAccessMask = vk::AccessFlagBits2::eHostRead, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .buffer = *buffer, .size = vk::WholeSize};
        commands.pipelineBarrier2({.bufferMemoryBarrierCount = 1, .pBufferMemoryBarriers = &readable});
        commands.end();
        vk::CommandBufferSubmitInfo command{.commandBuffer = *commands};
        gpu.device.resetFences(*fence);
        gpu.queue.submit2(vk::SubmitInfo2{.commandBufferInfoCount = 1, .pCommandBufferInfos = &command}, *fence);
        static_cast<void>(gpu.device.waitForFences(*fence, true, std::numeric_limits<std::uint64_t>::max()));
        auto copied = std::chrono::steady_clock::now();
        readback_ms = std::chrono::duration<double, std::milli>(copied - begin).count();
        if (linear) {
            write_exr(path, pixel_aspect);
            encode_ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - copied).count();
            return;
        }
        Microsoft::WRL::ComPtr<IWICStream> stream;
        Microsoft::WRL::ComPtr<IWICBitmapEncoder> encoder;
        Microsoft::WRL::ComPtr<IWICBitmapFrameEncode> frame;
        check_wic(factory->CreateStream(&stream));
        check_wic(stream->InitializeFromFilename(path.c_str(), GENERIC_WRITE));
        check_wic(factory->CreateEncoder(GUID_ContainerFormatPng, nullptr, &encoder));
        check_wic(encoder->Initialize(stream.Get(), WICBitmapEncoderNoCache));
        check_wic(encoder->CreateNewFrame(&frame, nullptr));
        check_wic(frame->Initialize(nullptr));
        check_wic(frame->SetSize(extent.width, extent.height));
        check_wic(frame->SetResolution(96.0 / pixel_aspect, 96.0));
        auto format = GUID_WICPixelFormat32bppBGRA;
        check_wic(frame->SetPixelFormat(&format));
        if (format != GUID_WICPixelFormat32bppBGRA) throw std::runtime_error("PNG encoder did not accept BGRA8");
        Microsoft::WRL::ComPtr<IWICMetadataQueryWriter> metadata;
        check_wic(frame->GetMetadataQueryWriter(&metadata));
        PROPVARIANT intent{};
        intent.vt = VT_UI1;
        intent.bVal = 0;
        check_wic(metadata->SetMetadataByName(L"/sRGB/RenderingIntent", &intent));
        check_wic(frame->WritePixels(extent.height, extent.width * 4, extent.width * extent.height * 4, static_cast<BYTE*>(pixels)));
        check_wic(frame->Commit());
        check_wic(encoder->Commit());
        encode_ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - copied).count();
    }
    ImageWriter::ComApartment::ComApartment() {
        if (FAILED(CoInitializeEx(nullptr, COINIT_MULTITHREADED))) throw std::runtime_error("Cannot initialize COM");
    }

    ImageWriter::ComApartment::~ComApartment() { CoUninitialize(); }

    void ImageWriter::write_exr(const std::filesystem::path& path, float pixel_aspect) const {
        std::ofstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(path, std::ios::binary);
        auto write = [&](const auto& value) { file.write(reinterpret_cast<const char*>(&value), sizeof(value)); };
        auto attribute = [&](const char* name, const char* type, std::uint32_t size) {
            file.write(name, std::strlen(name) + 1);
            file.write(type, std::strlen(type) + 1);
            write(size);
        };

        // ============================================================================
        // Single-Part Float Scanline Header
        // ============================================================================
        write(20000630u);
        write(2u);
        attribute("channels", "chlist", 4 * 18 + 1);
        for (char name : std::string_view("ABGR")) {
            file.put(name).put('\0');
            write(2u);
            write(0u);
            write(1u);
            write(1u);
        }
        file.put('\0');
        attribute("compression", "compression", 1);
        file.put('\0');
        for (const char* name : {"dataWindow", "displayWindow"}) {
            attribute(name, "box2i", 16);
            write(std::array{0u, 0u, extent.width - 1, extent.height - 1});
        }
        attribute("lineOrder", "lineOrder", 1);
        file.put('\0');
        attribute("pixelAspectRatio", "float", 4);
        write(pixel_aspect);
        attribute("screenWindowCenter", "v2f", 8);
        write(std::array{0.f, 0.f});
        attribute("screenWindowWidth", "float", 4);
        write(1.f);
        file.put('\0');

        // ============================================================================
        // Top-Down Scanlines in Alphabetical Channel Order
        // ============================================================================
        const auto row_bytes = extent.width * 4u * sizeof(float);
        std::uint64_t offset = static_cast<std::streamoff>(file.tellp()) + sizeof(std::uint64_t) * extent.height;
        for (unsigned int y = 0; y < extent.height; ++y) {
            write(offset);
            offset += 8 + row_bytes;
        }
        std::vector<float> scanline(4ull * extent.width);
        std::fill_n(scanline.begin(), extent.width, 1.f);
        for (unsigned int y = 0; y < extent.height; ++y) {
            const auto* row = static_cast<const float*>(pixels) + 4ull * extent.width * (extent.height - 1 - y);
            for (int channel = 0; channel < 3; ++channel)
                for (unsigned int x = 0; x < extent.width; ++x) scanline[(3 - channel) * extent.width + x] = row[4 * x + channel];
            write(y);
            write(static_cast<std::uint32_t>(row_bytes));
            file.write(reinterpret_cast<const char*>(scanline.data()), row_bytes);
        }
    }

    void ImageWriter::check_wic(HRESULT result) {
        if (FAILED(result)) throw std::runtime_error(std::format("WIC error 0x{:08X}", static_cast<unsigned long>(result)));
    }
}
