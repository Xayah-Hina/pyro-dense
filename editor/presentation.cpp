/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include <Windows.h>
#include <imgui.h>
#include <imgui_impl_vulkan.h>
module editor.presentation;
import std;
import vulkan;
import render.renderer;
namespace editor {
    Presentation::Presentation(render::Renderer& core, void* window, unsigned int width, unsigned int height)
        : renderer(core) {
        surface        = vk::raii::SurfaceKHR(renderer.instance, vk::Win32SurfaceCreateInfoKHR{.hinstance = GetModuleHandleW(nullptr), .hwnd = static_cast<HWND>(window)});
        auto allocated = renderer.device.allocateCommandBuffers({.commandPool = *renderer.commands, .level = vk::CommandBufferLevel::ePrimary, .commandBufferCount = 2});
        for (unsigned int i = 0; i < 2; ++i) {
            frames[i].commands = std::move(allocated[i]);
            frames[i].fence    = vk::raii::Fence(renderer.device, {.flags = vk::FenceCreateFlagBits::eSignaled});
            frames[i].acquired = vk::raii::Semaphore(renderer.device, vk::SemaphoreCreateInfo{});
        }
        resize(width, height);
    }
    Presentation::~Presentation() { wait(); }
    void Presentation::wait_for_frame(unsigned int index) {
        auto& frame = frames[index];
        if (frame.in_flight) {
            static_cast<void>(renderer.device.waitForFences(*frame.fence, true, std::numeric_limits<std::uint64_t>::max()));
            frame.in_flight = false;
        }
    }
    void Presentation::wait() {
        for (unsigned int i = 0; i < frames.size(); ++i) wait_for_frame(i);
        for (auto& image : images) {
            if (image.pending) static_cast<void>(renderer.device.waitForFences(*image.done, true, std::numeric_limits<std::uint64_t>::max()));
            image.pending = false;
        }
    }
    void Presentation::resize(unsigned int width, unsigned int height) {
        wait();
        auto capabilities = renderer.physical.getSurfaceCapabilitiesKHR(*surface);
        vk::Extent2D extent{std::clamp(width, capabilities.minImageExtent.width, capabilities.maxImageExtent.width), std::clamp(height, capabilities.minImageExtent.height, capabilities.maxImageExtent.height)};
        if (renderer.extent != extent) renderer.resize(extent.width, extent.height);
        else renderer.wait();
        auto old  = std::move(swapchain);
        swapchain = vk::raii::SwapchainKHR(renderer.device, {.surface = *surface, .minImageCount = 3, .imageFormat = vk::Format::eB8G8R8A8Unorm, .imageColorSpace = vk::ColorSpaceKHR::eSrgbNonlinear, .imageExtent = extent, .imageArrayLayers = 1, .imageUsage = vk::ImageUsageFlagBits::eTransferDst | vk::ImageUsageFlagBits::eColorAttachment, .imageSharingMode = vk::SharingMode::eExclusive, .preTransform = capabilities.currentTransform, .compositeAlpha = vk::CompositeAlphaFlagBitsKHR::eOpaque, .presentMode = vk::PresentModeKHR::eFifo, .clipped = true, .oldSwapchain = *old});
        images.clear();
        for (auto image : swapchain.getImages()) {
            auto& target    = images.emplace_back();
            target.image    = image;
            target.view     = vk::raii::ImageView(renderer.device, {.image = image, .viewType = vk::ImageViewType::e2D, .format = vk::Format::eB8G8R8A8Unorm, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}});
            target.finished = vk::raii::Semaphore(renderer.device, vk::SemaphoreCreateInfo{});
            target.done     = vk::raii::Fence(renderer.device, vk::FenceCreateInfo{});
        }
        resize_requested = false;
    }
    void Presentation::present(std::optional<unsigned int> frame_index) {
        auto index = frame_index.value_or(0);
        wait_for_frame(index);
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
            static_cast<void>(renderer.device.waitForFences(*target.done, true, std::numeric_limits<std::uint64_t>::max()));
            target.pending = false;
        }
        auto& command = frame.commands;
        command.reset();
        command.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        vk::ImageMemoryBarrier2 writable{.dstStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eTransferDstOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &writable});
        if (frame_index) {
            vk::ImageCopy region{.srcSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 1}, .dstSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 1}, .extent = {renderer.extent.width, renderer.extent.height, 1}};
            command.copyImage(*renderer.frames[*frame_index].color.image, vk::ImageLayout::eTransferSrcOptimal, target.image, vk::ImageLayout::eTransferDstOptimal, region);
        } else command.clearColorImage(target.image, vk::ImageLayout::eTransferDstOptimal, vk::ClearColorValue{}, writable.subresourceRange);
        vk::ImageMemoryBarrier2 overlay{.srcStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .srcAccessMask = vk::AccessFlagBits2::eTransferWrite, .dstStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .dstAccessMask = vk::AccessFlagBits2::eColorAttachmentRead | vk::AccessFlagBits2::eColorAttachmentWrite, .oldLayout = vk::ImageLayout::eTransferDstOptimal, .newLayout = vk::ImageLayout::eColorAttachmentOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &overlay});
        vk::RenderingAttachmentInfo attachment{.imageView = *target.view, .imageLayout = vk::ImageLayout::eColorAttachmentOptimal, .loadOp = vk::AttachmentLoadOp::eLoad, .storeOp = vk::AttachmentStoreOp::eStore};
        command.beginRendering({.renderArea = {.extent = renderer.extent}, .layerCount = 1, .colorAttachmentCount = 1, .pColorAttachments = &attachment});
        ImGui_ImplVulkan_RenderDrawData(ImGui::GetDrawData(), static_cast<VkCommandBuffer>(*command));
        command.endRendering();
        vk::ImageMemoryBarrier2 present_barrier{.srcStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .srcAccessMask = vk::AccessFlagBits2::eColorAttachmentWrite, .dstStageMask = vk::PipelineStageFlagBits2::eNone, .oldLayout = vk::ImageLayout::eColorAttachmentOptimal, .newLayout = vk::ImageLayout::ePresentSrcKHR, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &present_barrier});
        command.end();
        vk::SemaphoreSubmitInfo acquired_info{.semaphore = *frame.acquired, .stageMask = vk::PipelineStageFlagBits2::eAllTransfer};
        vk::SemaphoreSubmitInfo finished_info{.semaphore = *target.finished, .stageMask = vk::PipelineStageFlagBits2::eAllCommands};
        vk::CommandBufferSubmitInfo buffer{.commandBuffer = *command};
        renderer.device.resetFences(*frame.fence);
        renderer.queue.submit2(vk::SubmitInfo2{.waitSemaphoreInfoCount = 1, .pWaitSemaphoreInfos = &acquired_info, .commandBufferInfoCount = 1, .pCommandBufferInfos = &buffer, .signalSemaphoreInfoCount = 1, .pSignalSemaphoreInfos = &finished_info}, *frame.fence);
        frame.in_flight        = true;
        vk::Semaphore finished = *target.finished;
        vk::SwapchainKHR chain = *swapchain;
        vk::Fence done         = *target.done;
        renderer.device.resetFences(done);
        vk::SwapchainPresentFenceInfoKHR present_fence{.swapchainCount = 1, .pFences = &done};
        try {
            auto result    = renderer.queue.presentKHR({.pNext = &present_fence, .waitSemaphoreCount = 1, .pWaitSemaphores = &finished, .swapchainCount = 1, .pSwapchains = &chain, .pImageIndices = &image_index});
            target.pending = true;
            resize_requested |= result == vk::Result::eSuboptimalKHR;
        } catch (const vk::OutOfDateKHRError&) {
            target.pending   = true;
            resize_requested = true;
        }
    }
}
