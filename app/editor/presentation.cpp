/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <Windows.h>
module editor.presentation;
import std;
import vulkan;
import render.device;
import editor.window;

namespace editor {
    Presentation::Presentation(render::Device& gpu, const Window& window)
        : gpu(gpu) {
        surface        = vk::raii::SurfaceKHR(gpu.instance, vk::Win32SurfaceCreateInfoKHR{.hinstance = GetModuleHandleW(nullptr), .hwnd = window.handle});
        auto allocated = gpu.device.allocateCommandBuffers({.commandPool = *gpu.commands, .level = vk::CommandBufferLevel::ePrimary, .commandBufferCount = 2});
        for (unsigned int i = 0; i < 2; ++i) {
            frames[i].commands = std::move(allocated[i]);
            frames[i].fence    = vk::raii::Fence(gpu.device, {.flags = vk::FenceCreateFlagBits::eSignaled});
            frames[i].acquired = vk::raii::Semaphore(gpu.device, vk::SemaphoreCreateInfo{});
        }
        resize(window.width, window.height);
    }
    Presentation::~Presentation() { wait(); }
    void Presentation::wait_for_frame(unsigned int index) {
        auto& frame = frames[index];
        if (frame.in_flight) {
            static_cast<void>(gpu.device.waitForFences(*frame.fence, true, std::numeric_limits<std::uint64_t>::max()));
            frame.in_flight = false;
        }
    }
    void Presentation::resize(unsigned int width, unsigned int height) {
        wait();
        auto capabilities = gpu.physical.getSurfaceCapabilitiesKHR(*surface);
        extent = vk::Extent2D{std::clamp(width, capabilities.minImageExtent.width, capabilities.maxImageExtent.width), std::clamp(height, capabilities.minImageExtent.height, capabilities.maxImageExtent.height)};
        auto old  = std::move(swapchain);
        swapchain = vk::raii::SwapchainKHR(gpu.device, {.surface = *surface, .minImageCount = 3, .imageFormat = vk::Format::eB8G8R8A8Unorm, .imageColorSpace = vk::ColorSpaceKHR::eSrgbNonlinear, .imageExtent = extent, .imageArrayLayers = 1, .imageUsage = vk::ImageUsageFlagBits::eTransferDst, .imageSharingMode = vk::SharingMode::eExclusive, .preTransform = capabilities.currentTransform, .compositeAlpha = vk::CompositeAlphaFlagBitsKHR::eOpaque, .presentMode = vk::PresentModeKHR::eFifo, .clipped = true, .oldSwapchain = *old});
        images.clear();
        for (auto image : swapchain.getImages()) {
            auto& target    = images.emplace_back();
            target.image    = image;
            target.finished = vk::raii::Semaphore(gpu.device, vk::SemaphoreCreateInfo{});
            target.done     = vk::raii::Fence(gpu.device, vk::FenceCreateInfo{});
        }
        resize_requested = false;
    }
    void Presentation::present(unsigned int index, vk::Image source) {
        auto& frame = frames[index];
        std::uint32_t image_index;
        try {
            auto acquired = swapchain.acquireNextImage(std::numeric_limits<std::uint64_t>::max(), *frame.acquired, nullptr);
            image_index   = acquired.value;
            if (acquired.result == vk::Result::eSuboptimalKHR) resize_requested = true;
        } catch (const vk::OutOfDateKHRError&) {
            resize_requested = true;
            return;
        }
        auto& target = images[image_index];
        if (target.pending) {
            static_cast<void>(gpu.device.waitForFences(*target.done, true, std::numeric_limits<std::uint64_t>::max()));
            target.pending = false;
        }
        auto& command = frame.commands;
        command.reset();
        command.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        vk::ImageMemoryBarrier2 writable{.dstStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eTransferDstOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &writable});
        if (source) {
            vk::ImageCopy region{.srcSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 1}, .dstSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 1}, .extent = {extent.width, extent.height, 1}};
            command.copyImage(source, vk::ImageLayout::eTransferSrcOptimal, target.image, vk::ImageLayout::eTransferDstOptimal, region);
        } else {
            constexpr float background = 18.f / 255.f;
            command.clearColorImage(target.image, vk::ImageLayout::eTransferDstOptimal, vk::ClearColorValue(std::array{background, background, background, 1.f}), writable.subresourceRange);
        }
        vk::ImageMemoryBarrier2 present_barrier{.srcStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .srcAccessMask = vk::AccessFlagBits2::eTransferWrite, .dstStageMask = vk::PipelineStageFlagBits2::eNone, .oldLayout = vk::ImageLayout::eTransferDstOptimal, .newLayout = vk::ImageLayout::ePresentSrcKHR, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &present_barrier});
        command.end();
        vk::SemaphoreSubmitInfo acquired_info{.semaphore = *frame.acquired, .stageMask = vk::PipelineStageFlagBits2::eAllTransfer};
        vk::SemaphoreSubmitInfo finished_info{.semaphore = *target.finished, .stageMask = vk::PipelineStageFlagBits2::eAllCommands};
        vk::CommandBufferSubmitInfo buffer{.commandBuffer = *command};
        gpu.device.resetFences(*frame.fence);
        gpu.queue.submit2(vk::SubmitInfo2{.waitSemaphoreInfoCount = 1, .pWaitSemaphoreInfos = &acquired_info, .commandBufferInfoCount = 1, .pCommandBufferInfos = &buffer, .signalSemaphoreInfoCount = 1, .pSignalSemaphoreInfos = &finished_info}, *frame.fence);
        frame.in_flight        = true;
        vk::Semaphore finished = *target.finished;
        vk::SwapchainKHR chain = *swapchain;
        vk::Fence done         = *target.done;
        gpu.device.resetFences(done);
        vk::SwapchainPresentFenceInfoKHR present_fence{.swapchainCount = 1, .pFences = &done};
        try {
            auto result    = gpu.queue.presentKHR({.pNext = &present_fence, .waitSemaphoreCount = 1, .pWaitSemaphores = &finished, .swapchainCount = 1, .pSwapchains = &chain, .pImageIndices = &image_index});
            target.pending = true;
            resize_requested |= result == vk::Result::eSuboptimalKHR;
        } catch (const vk::OutOfDateKHRError&) {
            target.pending   = true;
            resize_requested = true;
        }
    }

    void Presentation::wait() {
        for (unsigned int i = 0; i < frames.size(); ++i) wait_for_frame(i);
        for (auto& image : images) {
            if (image.pending) static_cast<void>(gpu.device.waitForFences(*image.done, true, std::numeric_limits<std::uint64_t>::max()));
            image.pending = false;
        }
    }
}
