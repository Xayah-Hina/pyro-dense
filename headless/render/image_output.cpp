/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include <Windows.h>
#include <wincodec.h>
#include <wrl/client.h>
module render.image_output;
import std;
import vulkan;
import render.renderer;
namespace render {
    ImageWriter::ImageWriter(Renderer& core)
        : renderer(core) {
        auto bytes         = static_cast<vk::DeviceSize>(renderer.extent.width) * renderer.extent.height * 16;
        buffer             = vk::raii::Buffer(renderer.device, {.size = bytes, .usage = vk::BufferUsageFlagBits::eTransferDst, .sharingMode = vk::SharingMode::eExclusive});
        auto requirements  = buffer.getMemoryRequirements();
        auto properties    = renderer.physical.getMemoryProperties();
        auto flags         = vk::MemoryPropertyFlagBits::eHostVisible | vk::MemoryPropertyFlagBits::eHostCoherent | vk::MemoryPropertyFlagBits::eHostCached;
        std::uint32_t type = 0;
        while (!(requirements.memoryTypeBits & (1u << type)) || (properties.memoryTypes[type].propertyFlags & flags) != flags) ++type;
        memory = vk::raii::DeviceMemory(renderer.device, {.allocationSize = requirements.size, .memoryTypeIndex = type});
        buffer.bindMemory(*memory, 0);
        pixels         = memory.mapMemory(0, bytes);
        auto allocated = renderer.device.allocateCommandBuffers({.commandPool = *renderer.commands, .level = vk::CommandBufferLevel::ePrimary, .commandBufferCount = 1});
        commands       = std::move(allocated[0]);
        fence          = vk::raii::Fence(renderer.device, vk::FenceCreateInfo{});
        check_wic(CoCreateInstance(CLSID_WICImagingFactory2, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&factory)));
    }
    ImageWriter::~ImageWriter() {
        renderer.wait();
        if (pixels) memory.unmapMemory();
        if (factory) factory->Release();
    }
    void ImageWriter::write(unsigned int frame_index, const std::filesystem::path& path, bool linear) {
        auto begin  = std::chrono::steady_clock::now();
        auto extent = renderer.extent;
        commands.reset();
        commands.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        vk::BufferImageCopy region{.imageSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 1}, .imageExtent = {extent.width, extent.height, 1}};
        if (linear) {
            vk::ImageMemoryBarrier2 readable{.srcStageMask = vk::PipelineStageFlagBits2::eAllCommands, .srcAccessMask = vk::AccessFlagBits2::eMemoryWrite, .dstStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .dstAccessMask = vk::AccessFlagBits2::eTransferRead, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eTransferSrcOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *renderer.hdr.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
            commands.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &readable});
            commands.copyImageToBuffer(*renderer.hdr.image, vk::ImageLayout::eTransferSrcOptimal, *buffer, region);
            vk::ImageMemoryBarrier2 writable{.srcStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .srcAccessMask = vk::AccessFlagBits2::eTransferRead, .dstStageMask = vk::PipelineStageFlagBits2::eAllCommands, .dstAccessMask = vk::AccessFlagBits2::eMemoryRead | vk::AccessFlagBits2::eMemoryWrite, .oldLayout = vk::ImageLayout::eTransferSrcOptimal, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *renderer.hdr.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
            commands.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &writable});
        } else commands.copyImageToBuffer(*renderer.frames[frame_index].color.image, vk::ImageLayout::eTransferSrcOptimal, *buffer, region);
        vk::BufferMemoryBarrier2 readable{.srcStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .srcAccessMask = vk::AccessFlagBits2::eTransferWrite, .dstStageMask = vk::PipelineStageFlagBits2::eHost, .dstAccessMask = vk::AccessFlagBits2::eHostRead, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .buffer = *buffer, .size = vk::WholeSize};
        commands.pipelineBarrier2({.bufferMemoryBarrierCount = 1, .pBufferMemoryBarriers = &readable});
        commands.end();
        vk::CommandBufferSubmitInfo command{.commandBuffer = *commands};
        renderer.device.resetFences(*fence);
        renderer.queue.submit2(vk::SubmitInfo2{.commandBufferInfoCount = 1, .pCommandBufferInfos = &command}, *fence);
        static_cast<void>(renderer.device.waitForFences(*fence, true, std::numeric_limits<std::uint64_t>::max()));
        auto copied = std::chrono::steady_clock::now();
        readback_ms = std::chrono::duration<double, std::milli>(copied - begin).count();
        if (linear) {
            std::ofstream file;
            file.exceptions(std::ios::badbit | std::ios::failbit);
            file.open(path, std::ios::binary);
            file.write(static_cast<const char*>(pixels), static_cast<std::streamsize>(extent.width) * extent.height * 16);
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
        auto format = GUID_WICPixelFormat32bppBGRA;
        check_wic(frame->SetPixelFormat(&format));
        if (format != GUID_WICPixelFormat32bppBGRA) throw std::runtime_error("PNG encoder did not accept BGRA8");
        check_wic(frame->WritePixels(extent.height, extent.width * 4, extent.width * extent.height * 4, static_cast<BYTE*>(pixels)));
        check_wic(frame->Commit());
        check_wic(encoder->Commit());
        encode_ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - copied).count();
    }
    void ImageWriter::check_wic(HRESULT result) {
        if (FAILED(result)) throw std::runtime_error(std::format("WIC error 0x{:08X}", static_cast<unsigned long>(result)));
    }
}
