module;
#include <Windows.h>
#include <imgui.h>
#include <imgui_impl_vulkan.h>
module editor.renderer;
import std;
import vulkan;

namespace editor {
    Texture::Texture(const vk::raii::Device& device, const vk::raii::PhysicalDevice& physical, vk::Extent3D extent, vk::Format format, vk::ImageUsageFlags usage, vk::ImageType image_type, bool shared) {
        vk::ExternalMemoryImageCreateInfo external{.handleTypes = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32};
        image              = vk::raii::Image(device, {.pNext = shared ? &external : nullptr, .imageType = image_type, .format = format, .extent = extent, .mipLevels = 1, .arrayLayers = 1, .samples = vk::SampleCountFlagBits::e1, .tiling = vk::ImageTiling::eOptimal, .usage = usage, .sharingMode = vk::SharingMode::eExclusive, .initialLayout = vk::ImageLayout::eUndefined});
        auto requirements  = image.getMemoryRequirements();
        auto properties    = physical.getMemoryProperties();
        std::uint32_t type = 0;
        while (!(requirements.memoryTypeBits & (1u << type)) || !(properties.memoryTypes[type].propertyFlags & vk::MemoryPropertyFlagBits::eDeviceLocal)) ++type;
        vk::MemoryDedicatedAllocateInfo dedicated{.image = *image};
        vk::ExportMemoryAllocateInfo export_info{.pNext = &dedicated, .handleTypes = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32};
        memory = vk::raii::DeviceMemory(device, {.pNext = shared ? &export_info : nullptr, .allocationSize = requirements.size, .memoryTypeIndex = type});
        image.bindMemory(*memory, 0);
        view = vk::raii::ImageView(device, {.image = *image, .viewType = image_type == vk::ImageType::e2D ? vk::ImageViewType::e2D : vk::ImageViewType::e3D, .format = format, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}});
    }

    ComputePass::ComputePass(const vk::raii::Device& device, const std::filesystem::path& source, std::initializer_list<vk::DescriptorSetLayoutBinding> bindings, unsigned int constant_bytes) {
        descriptors                 = vk::raii::DescriptorSetLayout(device, {.flags = vk::DescriptorSetLayoutCreateFlagBits::ePushDescriptor, .bindingCount = static_cast<std::uint32_t>(bindings.size()), .pBindings = bindings.begin()});
        vk::DescriptorSetLayout set = *descriptors;
        vk::PushConstantRange constants{.stageFlags = vk::ShaderStageFlagBits::eCompute, .size = constant_bytes};
        layout = vk::raii::PipelineLayout(device, {.setLayoutCount = 1, .pSetLayouts = &set, .pushConstantRangeCount = constant_bytes ? 1u : 0u, .pPushConstantRanges = constant_bytes ? &constants : nullptr});
        std::ifstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(source, std::ios::binary | std::ios::ate);
        std::vector<std::uint32_t> code(static_cast<std::size_t>(file.tellg()) / 4);
        file.seekg(0);
        file.read(reinterpret_cast<char*>(code.data()), code.size() * 4);
        vk::raii::ShaderModule shader(device, {.codeSize = code.size() * 4, .pCode = code.data()});
        pipeline = vk::raii::Pipeline(device, nullptr, vk::ComputePipelineCreateInfo{.stage = {.stage = vk::ShaderStageFlagBits::eCompute, .module = *shader, .pName = "main"}, .layout = *layout});
    }

    Renderer::Renderer(void* window, unsigned int width, unsigned int height, const std::array<unsigned char, 16>& device_uuid, const SceneConfig& scene) {
        vk::Extent3D volume_size{scene.size[0], scene.size[1], scene.size[2]};
        lighting_size  = {(volume_size.width + 3) / 4, (volume_size.height + 3) / 4, (volume_size.depth + 3) / 4};
        domain.minimum = {scene.domain_min[0], scene.domain_min[1], scene.domain_min[2], scene.voxel_size};
        domain.size    = {volume_size.width * scene.voxel_size, volume_size.height * scene.voxel_size, volume_size.depth * scene.voxel_size, 0};
        vk::ApplicationInfo application{.pApplicationName = "Pyro", .applicationVersion = 1, .pEngineName = "Pyro", .engineVersion = 1, .apiVersion = vk::ApiVersion14};
        std::array instance_extensions{"VK_KHR_surface", "VK_KHR_win32_surface", "VK_KHR_get_surface_capabilities2", "VK_KHR_surface_maintenance1"};
        instance      = vk::raii::Instance(context, {.pApplicationInfo = &application, .enabledExtensionCount = static_cast<std::uint32_t>(instance_extensions.size()), .ppEnabledExtensionNames = instance_extensions.data()});
        surface       = vk::raii::SurfaceKHR(instance, vk::Win32SurfaceCreateInfoKHR{.hinstance = GetModuleHandleW(nullptr), .hwnd = static_cast<HWND>(window)});
        auto devices  = instance.enumeratePhysicalDevices();
        auto selected = std::ranges::find_if(devices, [&](const auto& candidate) {
            auto properties = candidate.template getProperties2<vk::PhysicalDeviceProperties2, vk::PhysicalDeviceIDProperties>();
            return std::ranges::equal(properties.template get<vk::PhysicalDeviceIDProperties>().deviceUUID, device_uuid);
        });
        if (selected == devices.end()) throw std::runtime_error("CUDA device has no matching Vulkan physical device");
        physical      = std::move(*selected);
        auto families = physical.getQueueFamilyProperties();
        while (!(families[queue_family].queueFlags & vk::QueueFlagBits::eGraphics) || !physical.getSurfaceSupportKHR(queue_family, *surface)) ++queue_family;
        timestamp_period = physical.getProperties().limits.timestampPeriod;
        timestamp_mask   = std::numeric_limits<std::uint64_t>::max() >> (64 - families[queue_family].timestampValidBits);
        float priority   = 1;
        vk::DeviceQueueCreateInfo queue_info{.queueFamilyIndex = queue_family, .queueCount = 1, .pQueuePriorities = &priority};
        vk::PhysicalDeviceSwapchainMaintenance1FeaturesKHR swapchain_features{.swapchainMaintenance1 = true};
        vk::PhysicalDeviceMaintenance8FeaturesKHR maintenance_features{.pNext = &swapchain_features, .maintenance8 = true};
        vk::PhysicalDeviceVulkan14Features features14{.pNext = &maintenance_features, .pushDescriptor = true};
        vk::PhysicalDeviceVulkan13Features features13{.pNext = &features14, .synchronization2 = true, .dynamicRendering = true};
        vk::PhysicalDeviceVulkan12Features features12{.pNext = &features13, .timelineSemaphore = true};
        vk::PhysicalDeviceVulkan11Features features11{.pNext = &features12, .shaderDrawParameters = true};
        std::array extensions{"VK_KHR_swapchain", "VK_KHR_external_memory_win32", "VK_KHR_external_semaphore_win32", "VK_KHR_maintenance8", "VK_KHR_swapchain_maintenance1"};
        vk::PhysicalDeviceFeatures features{.shaderStorageImageExtendedFormats = true};
        device   = vk::raii::Device(physical, {.pNext = &features11, .queueCreateInfoCount = 1, .pQueueCreateInfos = &queue_info, .enabledExtensionCount = static_cast<std::uint32_t>(extensions.size()), .ppEnabledExtensionNames = extensions.data(), .pEnabledFeatures = &features});
        queue    = vk::raii::Queue(device, queue_family, 0);
        commands = vk::raii::CommandPool(device, {.flags = vk::CommandPoolCreateFlagBits::eResetCommandBuffer, .queueFamilyIndex = queue_family});
        sampler  = vk::raii::Sampler(device, {.magFilter = vk::Filter::eLinear, .minFilter = vk::Filter::eLinear, .mipmapMode = vk::SamplerMipmapMode::eNearest, .addressModeU = vk::SamplerAddressMode::eClampToEdge, .addressModeV = vk::SamplerAddressMode::eClampToEdge, .addressModeW = vk::SamplerAddressMode::eClampToEdge, .maxLod = 0});
        vk::ExportSemaphoreCreateInfo export_semaphore{.handleTypes = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32};
        vk::SemaphoreTypeCreateInfo timeline{.pNext = &export_semaphore, .semaphoreType = vk::SemaphoreType::eTimeline};
        ready                   = vk::raii::Semaphore(device, {.pNext = &timeline});
        consumed                = vk::raii::Semaphore(device, {.pNext = &timeline});
        const auto compute      = vk::ShaderStageFlagBits::eCompute;
        const auto sampled      = vk::DescriptorType::eSampledImage;
        const auto storage      = vk::DescriptorType::eStorageImage;
        const auto sampler_type = vk::DescriptorType::eSampler;
        const std::filesystem::path shaders(PYRO_EDITOR_SHADER_DIR);
        lighting_pass = ComputePass(device, shaders / "lighting.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}}, sizeof(Domain));
        volume_pass   = ComputePass(device, shaders / "volume.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}}, sizeof(View));
        std::array composite_bindings{vk::DescriptorSetLayoutBinding{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = vk::ShaderStageFlagBits::eFragment}, vk::DescriptorSetLayoutBinding{.binding = 1, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = vk::ShaderStageFlagBits::eFragment}};
        composite_descriptors                 = vk::raii::DescriptorSetLayout(device, {.flags = vk::DescriptorSetLayoutCreateFlagBits::ePushDescriptor, .bindingCount = 2, .pBindings = composite_bindings.data()});
        vk::DescriptorSetLayout composite_set = *composite_descriptors;
        composite_layout                      = vk::raii::PipelineLayout(device, {.setLayoutCount = 1, .pSetLayouts = &composite_set});
        std::array<vk::raii::ShaderModule, 2> shaders_composite{nullptr, nullptr};
        for (unsigned int i = 0; i < 2; ++i) {
            std::ifstream file;
            file.exceptions(std::ios::badbit | std::ios::failbit);
            file.open(shaders / (i ? "composite-fragment.spv" : "composite-vertex.spv"), std::ios::binary | std::ios::ate);
            std::vector<std::uint32_t> code(static_cast<std::size_t>(file.tellg()) / 4);
            file.seekg(0);
            file.read(reinterpret_cast<char*>(code.data()), code.size() * 4);
            shaders_composite[i] = vk::raii::ShaderModule(device, {.codeSize = code.size() * 4, .pCode = code.data()});
        }
        std::array stages{vk::PipelineShaderStageCreateInfo{.stage = vk::ShaderStageFlagBits::eVertex, .module = *shaders_composite[0], .pName = "main"}, vk::PipelineShaderStageCreateInfo{.stage = vk::ShaderStageFlagBits::eFragment, .module = *shaders_composite[1], .pName = "main"}};
        vk::PipelineVertexInputStateCreateInfo vertex_input{};
        vk::PipelineInputAssemblyStateCreateInfo assembly{.topology = vk::PrimitiveTopology::eTriangleList};
        vk::PipelineViewportStateCreateInfo viewport{.viewportCount = 1, .scissorCount = 1};
        vk::PipelineRasterizationStateCreateInfo rasterization{.polygonMode = vk::PolygonMode::eFill, .cullMode = vk::CullModeFlagBits::eNone, .frontFace = vk::FrontFace::eCounterClockwise, .lineWidth = 1};
        vk::PipelineMultisampleStateCreateInfo multisample{.rasterizationSamples = vk::SampleCountFlagBits::e1};
        vk::PipelineColorBlendAttachmentState color{.colorWriteMask = vk::ColorComponentFlagBits::eR | vk::ColorComponentFlagBits::eG | vk::ColorComponentFlagBits::eB | vk::ColorComponentFlagBits::eA};
        vk::PipelineColorBlendStateCreateInfo blend{.attachmentCount = 1, .pAttachments = &color};
        std::array dynamic_states{vk::DynamicState::eViewport, vk::DynamicState::eScissor};
        vk::PipelineDynamicStateCreateInfo dynamic{.dynamicStateCount = 2, .pDynamicStates = dynamic_states.data()};
        vk::Format format = vk::Format::eB8G8R8A8Unorm;
        vk::PipelineRenderingCreateInfo rendering{.colorAttachmentCount = 1, .pColorAttachmentFormats = &format};
        composite_pipeline = vk::raii::Pipeline(device, nullptr, vk::GraphicsPipelineCreateInfo{.pNext = &rendering, .stageCount = 2, .pStages = stages.data(), .pVertexInputState = &vertex_input, .pInputAssemblyState = &assembly, .pViewportState = &viewport, .pRasterizationState = &rasterization, .pMultisampleState = &multisample, .pColorBlendState = &blend, .pDynamicState = &dynamic, .layout = *composite_layout});
        auto allocated     = device.allocateCommandBuffers({.commandPool = *commands, .level = vk::CommandBufferLevel::ePrimary, .commandBufferCount = 2});
        for (unsigned int i = 0; i < 2; ++i) {
            auto& frame         = frames[i];
            frame.timestamps    = vk::raii::QueryPool(device, {.queryType = vk::QueryType::eTimestamp, .queryCount = 4});
            frame.commands      = std::move(allocated[i]);
            frame.fence         = vk::raii::Fence(device, {.flags = vk::FenceCreateFlagBits::eSignaled});
            frame.acquired      = vk::raii::Semaphore(device, vk::SemaphoreCreateInfo{});
            volumes[i].density  = Texture(device, physical, volume_size, vk::Format::eR16G16B16A16Sfloat, vk::ImageUsageFlagBits::eSampled | vk::ImageUsageFlagBits::eStorage, vk::ImageType::e3D, true);
            volumes[i].lighting = Texture(device, physical, lighting_size, vk::Format::eR16G16Sfloat, vk::ImageUsageFlagBits::eSampled | vk::ImageUsageFlagBits::eStorage, vk::ImageType::e3D);
        }
        auto& setup = frames[0].commands;
        setup.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        std::vector<vk::ImageMemoryBarrier2> barriers;
        for (const auto& volume : volumes) {
            barriers.push_back({.srcStageMask = vk::PipelineStageFlagBits2::eNone, .dstStageMask = vk::PipelineStageFlagBits2::eNone, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = queue_family, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_EXTERNAL, .image = *volume.density.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}});
            barriers.push_back({.dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .image = *volume.lighting.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}});
        }
        setup.pipelineBarrier2({.imageMemoryBarrierCount = static_cast<std::uint32_t>(barriers.size()), .pImageMemoryBarriers = barriers.data()});
        setup.end();
        vk::CommandBufferSubmitInfo command{.commandBuffer = *setup};
        queue.submit2(vk::SubmitInfo2{.commandBufferInfoCount = 1, .pCommandBufferInfos = &command}, nullptr);
        queue.waitIdle();
        resize(width, height);
    }

    void Renderer::collect() {
        for (auto& frame : frames) {
            if (!frame.in_flight || frame.fence.getStatus() != vk::Result::eSuccess) continue;
            std::array<std::uint64_t, 4> timestamps;
            static_cast<void>(frame.timestamps.getResults(0, 4, sizeof(timestamps), timestamps.data(), sizeof(std::uint64_t), vk::QueryResultFlagBits::e64));
            auto ticks = ((timestamps[1] - timestamps[0]) & timestamp_mask) + ((timestamps[3] - timestamps[2]) & timestamp_mask);
            total_gpu_ms += static_cast<double>(ticks) * timestamp_period * 1e-6;
            ++completed_frames;
            frame.in_flight = false;
        }
    }

    void Renderer::wait() {
        for (auto& frame : frames) {
            if (frame.in_flight) static_cast<void>(device.waitForFences(*frame.fence, true, UINT64_MAX));
        }
        collect();
        for (auto& image : images) {
            if (image.pending) {
                static_cast<void>(device.waitForFences(*image.done, true, UINT64_MAX));
                image.pending = false;
            }
        }
    }

    void Renderer::resize(unsigned int width, unsigned int height) {
        wait();
        auto capabilities = physical.getSurfaceCapabilitiesKHR(*surface);
        extent            = {std::clamp(width, capabilities.minImageExtent.width, capabilities.maxImageExtent.width), std::clamp(height, capabilities.minImageExtent.height, capabilities.maxImageExtent.height)};
        auto old          = std::move(swapchain);
        swapchain         = vk::raii::SwapchainKHR(device, {.surface = *surface, .minImageCount = 3, .imageFormat = vk::Format::eB8G8R8A8Unorm, .imageColorSpace = vk::ColorSpaceKHR::eSrgbNonlinear, .imageExtent = extent, .imageArrayLayers = 1, .imageUsage = vk::ImageUsageFlagBits::eColorAttachment, .imageSharingMode = vk::SharingMode::eExclusive, .preTransform = capabilities.currentTransform, .compositeAlpha = vk::CompositeAlphaFlagBitsKHR::eOpaque, .presentMode = vk::PresentModeKHR::eFifo, .clipped = true, .oldSwapchain = *old});
        images.clear();
        for (auto image : swapchain.getImages()) {
            auto& target    = images.emplace_back();
            target.image    = image;
            target.view     = vk::raii::ImageView(device, {.image = image, .viewType = vk::ImageViewType::e2D, .format = vk::Format::eB8G8R8A8Unorm, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}});
            target.finished = vk::raii::Semaphore(device, vk::SemaphoreCreateInfo{});
            target.done     = vk::raii::Fence(device, vk::FenceCreateInfo{});
        }
        for (auto& frame : frames) frame.hdr = Texture(device, physical, {extent.width, extent.height, 1}, vk::Format::eR16G16B16A16Sfloat, vk::ImageUsageFlagBits::eSampled | vk::ImageUsageFlagBits::eStorage, vk::ImageType::e2D);
        resize_requested = false;
    }

    void Renderer::draw(const Camera& camera, unsigned int volume_slot, std::uint64_t publication) {
        auto frame_index = static_cast<unsigned int>(render_serial % 2);
        auto& frame      = frames[frame_index];
        if (frame.in_flight) {
            static_cast<void>(device.waitForFences(*frame.fence, true, UINT64_MAX));
            collect();
        }
        std::uint32_t image_index;
        try {
            auto acquired_image = swapchain.acquireNextImage(UINT64_MAX, *frame.acquired, nullptr);
            image_index         = acquired_image.value;
            if (acquired_image.result == vk::Result::eSuboptimalKHR) resize_requested = true;
        } catch (const vk::OutOfDateKHRError&) {
            resize_requested = true;
            return;
        }
        auto& target = images[image_index];
        if (target.pending) {
            static_cast<void>(device.waitForFences(*target.done, true, UINT64_MAX));
            target.pending = false;
        }
        auto& command = frame.commands;
        command.reset();
        command.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        command.resetQueryPool(*frame.timestamps, 0, 4);
        auto& volume = volumes[volume_slot];
        vk::ImageMemoryBarrier2 acquired{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderRead, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_EXTERNAL, .dstQueueFamilyIndex = queue_family, .image = *volume.density.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &acquired});
        vk::ImageMemoryBarrier2 hdr_writable{.dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .image = *frame.hdr.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &hdr_writable});
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eComputeShader, *frame.timestamps, 0);
        vk::DescriptorImageInfo volume_info{.imageView = *volume.density.view, .imageLayout = vk::ImageLayout::eGeneral};
        vk::DescriptorImageInfo sampler_info{.sampler = *sampler};
        vk::DescriptorImageInfo light_info{.imageView = *volume.lighting.view, .imageLayout = vk::ImageLayout::eGeneral};
        vk::DescriptorImageInfo hdr_info{.imageView = *frame.hdr.view, .imageLayout = vk::ImageLayout::eGeneral};
        if (volume.lighting_version != publication) {
            vk::MemoryBarrier2 writable{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .srcAccessMask = vk::AccessFlagBits2::eShaderRead, .dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderWrite};
            command.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &writable});
            std::array writes{vk::WriteDescriptorSet{.dstBinding = 0, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampledImage, .pImageInfo = &volume_info}, vk::WriteDescriptorSet{.dstBinding = 1, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampler, .pImageInfo = &sampler_info}, vk::WriteDescriptorSet{.dstBinding = 2, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eStorageImage, .pImageInfo = &light_info}};
            command.bindPipeline(vk::PipelineBindPoint::eCompute, *lighting_pass.pipeline);
            command.pushDescriptorSet(vk::PipelineBindPoint::eCompute, *lighting_pass.layout, 0, writes);
            command.pushConstants<Domain>(*lighting_pass.layout, vk::ShaderStageFlagBits::eCompute, 0, domain);
            command.dispatch((lighting_size.width + 7) / 8, (lighting_size.height + 7) / 8, (lighting_size.depth + 1) / 2);
            vk::MemoryBarrier2 readable{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .srcAccessMask = vk::AccessFlagBits2::eShaderWrite, .dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderRead};
            command.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &readable});
            volume.lighting_version = publication;
        }
        std::array volume_writes{vk::WriteDescriptorSet{.dstBinding = 0, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampledImage, .pImageInfo = &volume_info}, vk::WriteDescriptorSet{.dstBinding = 1, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampler, .pImageInfo = &sampler_info}, vk::WriteDescriptorSet{.dstBinding = 2, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampledImage, .pImageInfo = &light_info}, vk::WriteDescriptorSet{.dstBinding = 3, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eStorageImage, .pImageInfo = &hdr_info}};
        command.bindPipeline(vk::PipelineBindPoint::eCompute, *volume_pass.pipeline);
        command.pushDescriptorSet(vk::PipelineBindPoint::eCompute, *volume_pass.layout, 0, volume_writes);
        command.pushConstants<View>(*volume_pass.layout, vk::ShaderStageFlagBits::eCompute, 0, View{camera, domain});
        command.dispatch((extent.width + 7) / 8, (extent.height + 7) / 8, 1);
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eComputeShader, *frame.timestamps, 1);
        vk::ImageMemoryBarrier2 released{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .srcAccessMask = vk::AccessFlagBits2::eShaderRead, .dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = queue_family, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_EXTERNAL, .image = *volume.density.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &released});
        std::array composite_barriers{vk::ImageMemoryBarrier2{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .srcAccessMask = vk::AccessFlagBits2::eShaderWrite, .dstStageMask = vk::PipelineStageFlagBits2::eAllGraphics, .dstAccessMask = vk::AccessFlagBits2::eShaderRead, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eShaderReadOnlyOptimal, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .image = *frame.hdr.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}},
            vk::ImageMemoryBarrier2{.srcStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .dstStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .dstAccessMask = vk::AccessFlagBits2::eColorAttachmentWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eColorAttachmentOptimal, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 2, .pImageMemoryBarriers = composite_barriers.data()});
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eAllGraphics, *frame.timestamps, 2);
        hdr_info.imageLayout = vk::ImageLayout::eShaderReadOnlyOptimal;
        std::array composite_writes{vk::WriteDescriptorSet{.dstBinding = 0, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampledImage, .pImageInfo = &hdr_info}, vk::WriteDescriptorSet{.dstBinding = 1, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampler, .pImageInfo = &sampler_info}};
        vk::RenderingAttachmentInfo attachment{.imageView = *target.view, .imageLayout = vk::ImageLayout::eColorAttachmentOptimal, .loadOp = vk::AttachmentLoadOp::eDontCare, .storeOp = vk::AttachmentStoreOp::eStore};
        command.beginRendering({.renderArea = {.extent = extent}, .layerCount = 1, .colorAttachmentCount = 1, .pColorAttachments = &attachment});
        command.bindPipeline(vk::PipelineBindPoint::eGraphics, *composite_pipeline);
        command.pushDescriptorSet(vk::PipelineBindPoint::eGraphics, *composite_layout, 0, composite_writes);
        command.setViewport(0, vk::Viewport{.width = static_cast<float>(extent.width), .height = static_cast<float>(extent.height), .maxDepth = 1});
        command.setScissor(0, vk::Rect2D{.extent = extent});
        command.draw(3, 1, 0, 0);
        ImGui_ImplVulkan_RenderDrawData(ImGui::GetDrawData(), static_cast<VkCommandBuffer>(*command));
        command.endRendering();
        vk::ImageMemoryBarrier2 present_barrier{.srcStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .srcAccessMask = vk::AccessFlagBits2::eColorAttachmentWrite, .dstStageMask = vk::PipelineStageFlagBits2::eNone, .oldLayout = vk::ImageLayout::eColorAttachmentOptimal, .newLayout = vk::ImageLayout::ePresentSrcKHR, .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED, .image = target.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &present_barrier});
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eAllCommands, *frame.timestamps, 3);
        command.end();
        ++render_serial;
        last_use[volume_slot] = render_serial;
        std::array waits{vk::SemaphoreSubmitInfo{.semaphore = *frame.acquired, .stageMask = vk::PipelineStageFlagBits2::eAllGraphics}, vk::SemaphoreSubmitInfo{.semaphore = *ready, .value = publication, .stageMask = vk::PipelineStageFlagBits2::eComputeShader}};
        std::array signals{vk::SemaphoreSubmitInfo{.semaphore = *target.finished, .stageMask = vk::PipelineStageFlagBits2::eAllCommands}, vk::SemaphoreSubmitInfo{.semaphore = *consumed, .value = render_serial, .stageMask = vk::PipelineStageFlagBits2::eComputeShader}};
        vk::CommandBufferSubmitInfo buffer{.commandBuffer = *command};
        device.resetFences(*frame.fence);
        queue.submit2(vk::SubmitInfo2{.waitSemaphoreInfoCount = 2, .pWaitSemaphoreInfos = waits.data(), .commandBufferInfoCount = 1, .pCommandBufferInfos = &buffer, .signalSemaphoreInfoCount = 2, .pSignalSemaphoreInfos = signals.data()}, *frame.fence);
        frame.in_flight         = true;
        vk::Semaphore completed = *target.finished;
        vk::SwapchainKHR chain  = *swapchain;
        vk::Fence done          = *target.done;
        device.resetFences(done);
        vk::SwapchainPresentFenceInfoKHR present_fence{.swapchainCount = 1, .pFences = &done};
        try {
            auto result    = queue.presentKHR({.pNext = &present_fence, .waitSemaphoreCount = 1, .pWaitSemaphores = &completed, .swapchainCount = 1, .pSwapchains = &chain, .pImageIndices = &image_index});
            target.pending = true;
            resize_requested |= result == vk::Result::eSuboptimalKHR;
        } catch (const vk::OutOfDateKHRError&) {
            target.pending   = true;
            resize_requested = true;
        }
    }
}
