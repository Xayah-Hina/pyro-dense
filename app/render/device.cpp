/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <cuda_runtime_api.h>
module render.device;
import std;
import vulkan;

namespace render {
    Device::Device(bool presentation, std::optional<int> cuda_device) {
        constexpr auto version = vk::makeApiVersion(0, PYRO_VERSION_MAJOR, PYRO_VERSION_MINOR, PYRO_VERSION_PATCH);
        vk::ApplicationInfo application{.pApplicationName = "Pyro", .applicationVersion = version, .pEngineName = "Pyro", .engineVersion = version, .apiVersion = vk::ApiVersion14};
        std::array instance_extensions{"VK_KHR_surface", "VK_KHR_win32_surface", "VK_KHR_get_surface_capabilities2", "VK_KHR_surface_maintenance1"};
        instance      = vk::raii::Instance(context, {.pApplicationInfo = &application, .enabledExtensionCount = presentation ? static_cast<std::uint32_t>(instance_extensions.size()) : 0u, .ppEnabledExtensionNames = instance_extensions.data()});

        // ============================================================================
        // Select the Graphics Queue and Match CUDA for Volume Interop
        // ============================================================================
        auto devices = instance.enumeratePhysicalDevices();
        cudaDeviceProp cuda_properties{};
        if (cuda_device) {
            if (auto error = cudaGetDeviceProperties(&cuda_properties, *cuda_device); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        }
        auto selected = std::ranges::find_if(devices, [&](const auto& candidate) {
            if (!cuda_device) return candidate.getProperties().deviceType == vk::PhysicalDeviceType::eDiscreteGpu;
            auto properties = candidate.template getProperties2<vk::PhysicalDeviceProperties2, vk::PhysicalDeviceIDProperties>();
            const auto& uuid = properties.template get<vk::PhysicalDeviceIDProperties>().deviceUUID;
            return std::memcmp(uuid.data(), cuda_properties.uuid.bytes, uuid.size()) == 0;
        });
        if (selected == devices.end()) throw std::runtime_error("Cannot find the requested Vulkan graphics device");
        physical      = std::move(*selected);
        auto families = physical.getQueueFamilyProperties();
        while (!(families[queue_family].queueFlags & vk::QueueFlagBits::eGraphics)) ++queue_family;
        timestamp_period = physical.getProperties().limits.timestampPeriod;
        timestamp_mask   = std::numeric_limits<std::uint64_t>::max() >> (64 - families[queue_family].timestampValidBits);

        // ============================================================================
        // Create the Device and Command Pool
        // ============================================================================
        float priority = 1;
        vk::DeviceQueueCreateInfo queue_info{.queueFamilyIndex = queue_family, .queueCount = 1, .pQueuePriorities = &priority};
        vk::PhysicalDeviceSwapchainMaintenance1FeaturesKHR swapchain_features{.swapchainMaintenance1 = true};
        vk::PhysicalDeviceMaintenance8FeaturesKHR maintenance_features{.pNext = presentation ? &swapchain_features : nullptr, .maintenance8 = true};
        vk::PhysicalDeviceVulkan14Features features14{.pNext = &maintenance_features, .pushDescriptor = true};
        vk::PhysicalDeviceVulkan13Features features13{.pNext = &features14, .robustImageAccess = true, .synchronization2 = true, .dynamicRendering = true};
        vk::PhysicalDeviceVulkan12Features features12{.pNext = &features13, .timelineSemaphore = true};
        vk::PhysicalDeviceVulkan11Features features11{.pNext = &features12, .shaderDrawParameters = true};
        std::vector<const char*> extensions{"VK_KHR_maintenance8"};
        if (cuda_device) {
            extensions.push_back("VK_KHR_external_memory_win32");
            extensions.push_back("VK_KHR_external_semaphore_win32");
        }
        if (presentation) {
            extensions.push_back("VK_KHR_swapchain");
            extensions.push_back("VK_KHR_swapchain_maintenance1");
        }
        vk::PhysicalDeviceFeatures features{.shaderStorageImageExtendedFormats = true, .shaderStorageImageReadWithoutFormat = true, .shaderStorageImageWriteWithoutFormat = true};
        device   = vk::raii::Device(physical, {.pNext = &features11, .queueCreateInfoCount = 1, .pQueueCreateInfos = &queue_info, .enabledExtensionCount = static_cast<std::uint32_t>(extensions.size()), .ppEnabledExtensionNames = extensions.data(), .pEnabledFeatures = &features});
        queue    = vk::raii::Queue(device, queue_family, 0);
        commands = vk::raii::CommandPool(device, {.flags = vk::CommandPoolCreateFlagBits::eResetCommandBuffer, .queueFamilyIndex = queue_family});
    }

    Texture Device::create_texture(vk::Extent3D extent, vk::Format format, vk::ImageUsageFlags usage, vk::ImageType image_type, bool shared, unsigned int layers) const {
        Texture texture;
        vk::ExternalMemoryImageCreateInfo external{.handleTypes = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32};
        texture.image = vk::raii::Image(device, {.pNext = shared ? &external : nullptr, .imageType = image_type, .format = format, .extent = extent, .mipLevels = 1, .arrayLayers = layers, .samples = vk::SampleCountFlagBits::e1, .tiling = vk::ImageTiling::eOptimal, .usage = usage, .sharingMode = vk::SharingMode::eExclusive, .initialLayout = vk::ImageLayout::eUndefined});
        auto requirements = texture.image.getMemoryRequirements();
        auto properties = physical.getMemoryProperties();
        std::uint32_t type = 0;
        while (!(requirements.memoryTypeBits & (1u << type)) || !(properties.memoryTypes[type].propertyFlags & vk::MemoryPropertyFlagBits::eDeviceLocal)) ++type;
        vk::MemoryDedicatedAllocateInfo dedicated{.image = *texture.image};
        vk::ExportMemoryAllocateInfo export_info{.pNext = &dedicated, .handleTypes = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32};
        texture.memory = vk::raii::DeviceMemory(device, {.pNext = shared ? &export_info : nullptr, .allocationSize = requirements.size, .memoryTypeIndex = type});
        texture.image.bindMemory(*texture.memory, 0);
        texture.view = vk::raii::ImageView(device, {.image = *texture.image, .viewType = image_type == vk::ImageType::e1D ? vk::ImageViewType::e1DArray : image_type == vk::ImageType::e2D ? vk::ImageViewType::e2D : vk::ImageViewType::e3D, .format = format, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = layers}});
        return texture;
    }

    UploadBuffer Device::create_upload_buffer(vk::DeviceSize bytes) const {
        UploadBuffer upload;
        upload.buffer = vk::raii::Buffer(device, {.size = bytes, .usage = vk::BufferUsageFlagBits::eUniformBuffer | vk::BufferUsageFlagBits::eStorageBuffer | vk::BufferUsageFlagBits::eTransferSrc, .sharingMode = vk::SharingMode::eExclusive});
        auto requirements = upload.buffer.getMemoryRequirements();
        auto properties = physical.getMemoryProperties();
        std::uint32_t type = 0;
        const auto flags = vk::MemoryPropertyFlagBits::eHostVisible | vk::MemoryPropertyFlagBits::eHostCoherent;
        while (!(requirements.memoryTypeBits & (1u << type)) || (properties.memoryTypes[type].propertyFlags & flags) != flags) ++type;
        upload.memory = vk::raii::DeviceMemory(device, {.allocationSize = requirements.size, .memoryTypeIndex = type});
        upload.buffer.bindMemory(*upload.memory, 0);
        upload.mapped = upload.memory.mapMemory(0, bytes);
        return upload;
    }
}
