/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "parameters.cuh"
module render.renderer;
import std;
import vulkan;
namespace render {
    Texture::Texture(const vk::raii::Device& device, const vk::raii::PhysicalDevice& physical, vk::Extent3D extent, vk::Format format, vk::ImageUsageFlags usage, vk::ImageType image_type, bool shared, unsigned int layers) {
        vk::ExternalMemoryImageCreateInfo external{.handleTypes = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32};
        image              = vk::raii::Image(device, {.pNext = shared ? &external : nullptr, .imageType = image_type, .format = format, .extent = extent, .mipLevels = 1, .arrayLayers = layers, .samples = vk::SampleCountFlagBits::e1, .tiling = vk::ImageTiling::eOptimal, .usage = usage, .sharingMode = vk::SharingMode::eExclusive, .initialLayout = vk::ImageLayout::eUndefined});
        auto requirements  = image.getMemoryRequirements();
        auto properties    = physical.getMemoryProperties();
        std::uint32_t type = 0;
        while (!(requirements.memoryTypeBits & (1u << type)) || !(properties.memoryTypes[type].propertyFlags & vk::MemoryPropertyFlagBits::eDeviceLocal)) ++type;
        vk::MemoryDedicatedAllocateInfo dedicated{.image = *image};
        vk::ExportMemoryAllocateInfo export_info{.pNext = &dedicated, .handleTypes = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32};
        memory = vk::raii::DeviceMemory(device, {.pNext = shared ? &export_info : nullptr, .allocationSize = requirements.size, .memoryTypeIndex = type});
        image.bindMemory(*memory, 0);
        view = vk::raii::ImageView(device, {.image = *image, .viewType = image_type == vk::ImageType::e1D ? vk::ImageViewType::e1DArray : image_type == vk::ImageType::e2D ? vk::ImageViewType::e2D : vk::ImageViewType::e3D, .format = format, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = layers}});
    }
    Upload::Upload(const vk::raii::Device& device, const vk::raii::PhysicalDevice& physical, vk::DeviceSize bytes) {
        buffer             = vk::raii::Buffer(device, {.size = bytes, .usage = vk::BufferUsageFlagBits::eUniformBuffer | vk::BufferUsageFlagBits::eStorageBuffer | vk::BufferUsageFlagBits::eTransferSrc, .sharingMode = vk::SharingMode::eExclusive});
        auto requirements  = buffer.getMemoryRequirements();
        auto properties    = physical.getMemoryProperties();
        std::uint32_t type = 0;
        const auto flags   = vk::MemoryPropertyFlagBits::eHostVisible | vk::MemoryPropertyFlagBits::eHostCoherent;
        while (!(requirements.memoryTypeBits & (1u << type)) || (properties.memoryTypes[type].propertyFlags & flags) != flags) ++type;
        memory = vk::raii::DeviceMemory(device, {.allocationSize = requirements.size, .memoryTypeIndex = type});
        buffer.bindMemory(*memory, 0);
        mapped = memory.mapMemory(0, bytes);
    }
    ComputePass::ComputePass(const vk::raii::Device& device, const std::filesystem::path& source, std::initializer_list<vk::DescriptorSetLayoutBinding> entries)
        : bindings(entries) {
        descriptors                 = vk::raii::DescriptorSetLayout(device, {.flags = vk::DescriptorSetLayoutCreateFlagBits::ePushDescriptor, .bindingCount = static_cast<std::uint32_t>(bindings.size()), .pBindings = bindings.data()});
        vk::DescriptorSetLayout set = *descriptors;
        layout                      = vk::raii::PipelineLayout(device, {.setLayoutCount = 1, .pSetLayouts = &set});
        std::ifstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(source, std::ios::binary | std::ios::ate);
        std::vector<std::uint32_t> code(static_cast<std::size_t>(file.tellg()) / 4);
        file.seekg(0);
        file.read(reinterpret_cast<char*>(code.data()), code.size() * 4);
        vk::raii::ShaderModule shader(device, {.codeSize = code.size() * 4, .pCode = code.data()});
        pipeline = vk::raii::Pipeline(device, nullptr, vk::ComputePipelineCreateInfo{.stage = {.stage = vk::ShaderStageFlagBits::eCompute, .module = *shader, .pName = "main"}, .layout = *layout});
    }
    Camera Camera::from_scene(const node::Appearance& pose, const node::Domain& domain, const std::array<float, 4>& viewport, float& distance) {
        float aspect = viewport[2] / viewport[3];
        float cp = std::cos(pose.pitch), sp = std::sin(pose.pitch), sy = std::sin(pose.yaw), cy = std::cos(pose.yaw);
        distance = pose.distance;
        if (pose.auto_frame) {
            auto size = domain.size;
            float h   = static_cast<float>(domain.voxel_size);
            float hx = .5f * size[0] * h, hy = .5f * size[1] * h, hz = .5f * size[2] * h;
            float half_width  = std::abs(cy) * hx + std::abs(sy) * hy;
            float half_height = std::abs(sp * sy) * hx + std::abs(sp * cy) * hy + std::abs(cp) * hz;
            float half_depth  = std::abs(cp * sy) * hx + std::abs(cp * cy) * hy + std::abs(sp) * hz;
            distance          = half_depth + 1.05f * std::max(half_height / pose.lens, half_width / (pose.lens * aspect));
        }
        std::array<double, 4> eye{pose.target[0] + distance * cp * sy, pose.target[1] - distance * cp * cy, pose.target[2] + distance * sp, viewport[0]};
        std::array<float, 4> forward{-cp * sy, cp * cy, -sp, viewport[1]};
        std::array<float, 4> right{cy * pose.lens * aspect, sy * pose.lens * aspect, 0, viewport[2]};
        std::array<float, 4> up{-sp * sy * pose.lens, sp * cy * pose.lens, cp * pose.lens, viewport[3]};
        return Camera{eye, forward, right, up};
    }
    Camera::Camera(const std::array<double, 4>& eye, const std::array<float, 4>& forward, const std::array<float, 4>& right, const std::array<float, 4>& up)
        : eye(eye), forward(forward), right(right), up(up) {}
    Renderer::Renderer(unsigned int width, unsigned int height, const std::array<unsigned char, 16>& device_uuid, const node::Domain& scene, bool particle_input, bool presentation) {
        vk::ApplicationInfo application{.pApplicationName = "Pyro", .applicationVersion = 1, .pEngineName = "Pyro", .engineVersion = 1, .apiVersion = vk::ApiVersion14};
        std::array instance_extensions{"VK_KHR_surface", "VK_KHR_win32_surface", "VK_KHR_get_surface_capabilities2", "VK_KHR_surface_maintenance1"};
        instance      = vk::raii::Instance(context, {.pApplicationInfo = &application, .enabledExtensionCount = presentation ? static_cast<std::uint32_t>(instance_extensions.size()) : 0u, .ppEnabledExtensionNames = instance_extensions.data()});
        auto devices  = instance.enumeratePhysicalDevices();
        auto selected = std::ranges::find_if(devices, [&](const auto& candidate) {
            auto properties = candidate.template getProperties2<vk::PhysicalDeviceProperties2, vk::PhysicalDeviceIDProperties>();
            return std::ranges::equal(properties.template get<vk::PhysicalDeviceIDProperties>().deviceUUID, device_uuid);
        });
        if (selected == devices.end()) throw std::runtime_error("CUDA device has no matching Vulkan physical device");
        physical      = std::move(*selected);
        auto families = physical.getQueueFamilyProperties();
        while (!(families[queue_family].queueFlags & vk::QueueFlagBits::eGraphics)) ++queue_family;
        timestamp_period = physical.getProperties().limits.timestampPeriod;
        timestamp_mask   = std::numeric_limits<std::uint64_t>::max() >> (64 - families[queue_family].timestampValidBits);
        float priority   = 1;
        vk::DeviceQueueCreateInfo queue_info{.queueFamilyIndex = queue_family, .queueCount = 1, .pQueuePriorities = &priority};
        vk::PhysicalDeviceSwapchainMaintenance1FeaturesKHR swapchain_features{.swapchainMaintenance1 = true};
        vk::PhysicalDeviceMaintenance8FeaturesKHR maintenance_features{.pNext = presentation ? &swapchain_features : nullptr, .maintenance8 = true};
        vk::PhysicalDeviceVulkan14Features features14{.pNext = &maintenance_features, .pushDescriptor = true};
        vk::PhysicalDeviceVulkan13Features features13{.pNext = &features14, .robustImageAccess = true, .synchronization2 = true, .dynamicRendering = true};
        vk::PhysicalDeviceVulkan12Features features12{.pNext = &features13, .timelineSemaphore = true};
        vk::PhysicalDeviceVulkan11Features features11{.pNext = &features12, .shaderDrawParameters = true};
        std::vector<const char*> extensions{"VK_KHR_external_memory_win32", "VK_KHR_external_semaphore_win32", "VK_KHR_maintenance8"};
        if (presentation) {
            extensions.push_back("VK_KHR_swapchain");
            extensions.push_back("VK_KHR_swapchain_maintenance1");
        }
        vk::PhysicalDeviceFeatures features{.shaderStorageImageExtendedFormats = true, .shaderStorageImageReadWithoutFormat = true, .shaderStorageImageWriteWithoutFormat = true};
        device                  = vk::raii::Device(physical, {.pNext = &features11, .queueCreateInfoCount = 1, .pQueueCreateInfos = &queue_info, .enabledExtensionCount = static_cast<std::uint32_t>(extensions.size()), .ppEnabledExtensionNames = extensions.data(), .pEnabledFeatures = &features});
        queue                   = vk::raii::Queue(device, queue_family, 0);
        commands                = vk::raii::CommandPool(device, {.flags = vk::CommandPoolCreateFlagBits::eResetCommandBuffer, .queueFamilyIndex = queue_family});
        sampler                 = vk::raii::Sampler(device, {.magFilter = vk::Filter::eLinear, .minFilter = vk::Filter::eLinear, .mipmapMode = vk::SamplerMipmapMode::eNearest, .addressModeU = vk::SamplerAddressMode::eClampToEdge, .addressModeV = vk::SamplerAddressMode::eClampToEdge, .addressModeW = vk::SamplerAddressMode::eClampToEdge, .maxLod = 0});
        border_sampler          = vk::raii::Sampler(device, {.magFilter = vk::Filter::eLinear, .minFilter = vk::Filter::eLinear, .mipmapMode = vk::SamplerMipmapMode::eNearest, .addressModeU = vk::SamplerAddressMode::eClampToBorder, .addressModeV = vk::SamplerAddressMode::eClampToBorder, .addressModeW = vk::SamplerAddressMode::eClampToBorder, .maxLod = 0, .borderColor = vk::BorderColor::eFloatTransparentBlack});
        const auto compute      = vk::ShaderStageFlagBits::eCompute;
        const auto sampled      = vk::DescriptorType::eSampledImage;
        const auto storage      = vk::DescriptorType::eStorageImage;
        const auto sampler_type = vk::DescriptorType::eSampler;
        const auto uniform      = vk::DescriptorType::eUniformBuffer;
        const auto buffer       = vk::DescriptorType::eStorageBuffer;
        const std::filesystem::path shaders(PYRO_RENDER_SHADER_DIR);
        passes[static_cast<std::size_t>(Stage::mip_reduce)]           = ComputePass(device, shaders / "mip_reduce.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::mip_mix)]              = ComputePass(device, shaders / "mip_mix.spv",
            {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 18, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 31, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 34, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 64, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 65, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 66, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::occupancy)]            = ComputePass(device, shaders / "occupancy.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::lighting)]             = ComputePass(device, shaders / "lighting.spv",
            {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 4, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 6, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 7, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute},
                {.binding = 34, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 35, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 36, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::scatter_x)]            = ComputePass(device, shaders / "scatter_x.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::scatter_y)]            = ComputePass(device, shaders / "scatter_y.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::scatter_z)]            = ComputePass(device, shaders / "scatter_z.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::scatter_merge)]        = ComputePass(device, shaders / "scatter_merge.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 34, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 35, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::volume_depth)]         = ComputePass(device, shaders / "volume_depth.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::shape_depth)]          = ComputePass(device, shaders / "shape_depth.spv", {{.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 31, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 64, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 65, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 66, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 67, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::sky)]                  = ComputePass(device, shaders / "sky.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 17, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::ground)]               = ComputePass(device, shaders / "ground.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 4, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 34, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::shapes)]               = ComputePass(device, shaders / "shapes.spv",
            {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 12, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 31, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 64, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute},
                {.binding = 65, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 66, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 67, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::volume)]               = ComputePass(device, shaders / "volume.spv",
            {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 5, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 6, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 7, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 8, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute},
                {.binding = 35, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 37, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 39, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::tonemap)]              = ComputePass(device, shaders / "tonemap.spv",
            {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 4, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 5, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 6, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 34, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute},
                {.binding = 35, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 36, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 37, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 38, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::fxaa)]                 = ComputePass(device, shaders / "fxaa.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 2, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::color)]                = ComputePass(device, shaders / "color.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::bloom_downsample)]     = ComputePass(device, shaders / "bloom-downsample.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::bloom_horizontal)]     = ComputePass(device, shaders / "bloom-horizontal.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::bloom_vertical)]       = ComputePass(device, shaders / "bloom-vertical.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::volume_colored)]       = ComputePass(device, shaders / "volume_colored.spv",
            {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 3, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 5, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 6, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 8, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 33, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 35, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute},
                {.binding = 37, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::volume_unlit)]         = ComputePass(device, shaders / "volume_unlit.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 7, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 8, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}, {.binding = 39, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::volume_unlit_colored)] = ComputePass(device, shaders / "volume_unlit_colored.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 8, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 32, .descriptorType = sampler_type, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::shape_inject)]         = ComputePass(device, shaders / "shape_inject.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 1, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 31, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}, {.binding = 64, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 65, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}, {.binding = 66, .descriptorType = buffer, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::shadow_x)]             = ComputePass(device, shaders / "shadow-x.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::shadow_y)]             = ComputePass(device, shaders / "shadow-y.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
        passes[static_cast<std::size_t>(Stage::shadow_z)]             = ComputePass(device, shaders / "shadow-z.spv", {{.binding = 0, .descriptorType = sampled, .descriptorCount = 1, .stageFlags = compute}, {.binding = 16, .descriptorType = storage, .descriptorCount = 1, .stageFlags = compute}, {.binding = 30, .descriptorType = uniform, .descriptorCount = 1, .stageFlags = compute}});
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
            auto& frame      = frames[i];
            frame.timestamps = vk::raii::QueryPool(device, {.queryType = vk::QueryType::eTimestamp, .queryCount = 4});
            frame.commands   = std::move(allocated[i]);
            frame.fence      = vk::raii::Fence(device, {.flags = vk::FenceCreateFlagBits::eSignaled});
            frame.upload     = Upload(device, physical, frame.upload_bytes);
        }
        set_domain(scene, particle_input);
        resize(width, height);
    }
    void Renderer::set_domain(const node::Domain& scene, bool particle_input) {
        wait();
        shared_particle_light = particle_input;
        volume_size   = {scene.size[0] * scene.upscale, scene.size[1] * scene.upscale, scene.size[2] * scene.upscale};
        voxel_size    = static_cast<float>(scene.voxel_size);
        upscale       = static_cast<float>(scene.upscale);
        minimum       = {static_cast<float>(scene.minimum[0]), static_cast<float>(scene.minimum[1]), static_cast<float>(scene.minimum[2])};
        render_serial = 0;
        lighting_stride = 1;
        sky_palette_ready = false;
        last_use      = {};
        vk::ExportSemaphoreCreateInfo external{.handleTypes = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32};
        vk::SemaphoreTypeCreateInfo timeline{.pNext = &external, .semaphoreType = vk::SemaphoreType::eTimeline};
        ready            = vk::raii::Semaphore(device, {.pNext = &timeline});
        consumed         = vk::raii::Semaphore(device, {.pNext = &timeline});
        const auto usage = vk::ImageUsageFlagBits::eSampled | vk::ImageUsageFlagBits::eStorage | vk::ImageUsageFlagBits::eTransferDst | vk::ImageUsageFlagBits::eTransferSrc;
        for (auto& volume : volumes) volume.density = Texture(device, physical, volume_size, vk::Format::eR16G16B16A16Sfloat, usage, vk::ImageType::e3D, true);
        lighting_size = {scene.size[0], scene.size[1], scene.size[2]};
        for (auto& volume : volumes) volume.base_density = scene.upscale > 1 ? Texture(device, physical, lighting_size, vk::Format::eR16G16B16A16Sfloat, usage, vk::ImageType::e3D, true) : Texture{};
        for (auto& volume : volumes) volume.particle_light = particle_input ? Texture(device, physical, lighting_size, vk::Format::eR32Uint, usage, vk::ImageType::e3D, true) : Texture{};
        empty_particle_light = particle_input ? Texture{} : Texture(device, physical, {1, 1, 1}, vk::Format::eR32Uint, usage, vk::ImageType::e3D);
        lighting_scratch = Texture(device, physical, lighting_size, vk::Format::eR16G16B16A16Sfloat, usage, vk::ImageType::e3D);
        lighting         = Texture(device, physical, lighting_size, vk::Format::eR16G16B16A16Sfloat, usage, vk::ImageType::e3D);
        for (unsigned int level = 0; level < 4; ++level) {
            vk::Extent3D size{std::max(1u, lighting_size.width >> (level + 1)), std::max(1u, lighting_size.height >> (level + 1)), std::max(1u, lighting_size.depth >> (level + 1))};
            for (auto& target : mips[level]) target = Texture(device, physical, size, vk::Format::eR16G16B16A16Sfloat, usage, vk::ImageType::e3D);
        }
        occupancy          = Texture(device, physical, {std::max(1u, volume_size.width / 2), std::max(1u, volume_size.height / 2), std::max(1u, volume_size.depth / 2)}, vk::Format::eR8Unorm, usage, vk::ImageType::e3D);
        gradients          = Texture(device, physical, {256, 1, 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e1D, false, 64);
        palette            = Texture(device, physical, {16, 16, 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e2D);
        scattering_density = Texture(device, physical, {8, 8, 8}, vk::Format::eR16Sfloat, usage, vk::ImageType::e3D);
        opaque             = Texture(device, physical, {1, 1, 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e2D);
        auto& setup        = frames[0].commands;
        setup.reset();
        setup.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        for (const auto& volume : volumes) {
            for (const auto* image : std::array{&volume.density, &volume.base_density, &volume.particle_light}) {
                if (!*image->image) continue;
                vk::ImageMemoryBarrier2 barrier{.dstStageMask = vk::PipelineStageFlagBits2::eNone, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = queue_family, .dstQueueFamilyIndex = vk::QueueFamilyExternal, .image = *image->image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
                setup.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &barrier});
            }
        }
        std::vector<const Texture*> initialized{&lighting_scratch, &lighting, &occupancy, &gradients, &palette, &scattering_density, &opaque};
        if (!particle_input) initialized.push_back(&empty_particle_light);
        for (const auto& level : mips)
            for (const auto& image : level) initialized.push_back(&image);
        for (const auto* image : initialized) {
            const auto layers = image == &gradients ? 64u : 1u;
            vk::ImageSubresourceRange range{.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = layers};
            vk::ImageMemoryBarrier2 barrier{.dstStageMask = vk::PipelineStageFlagBits2::eClear, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *image->image, .subresourceRange = range};
            setup.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &barrier});
            setup.clearColorImage(*image->image, vk::ImageLayout::eGeneral, vk::ClearColorValue{}, range);
        }
        setup.end();
        vk::CommandBufferSubmitInfo command{.commandBuffer = *setup};
        queue.submit2(vk::SubmitInfo2{.commandBufferInfoCount = 1, .pCommandBufferInfos = &command}, nullptr);
        queue.waitIdle();
    }
    SharedVolume Renderer::export_volume() const {
        std::array<std::array<void*, 3>, 2> memory{};
        std::array<std::array<std::uint64_t, 3>, 2> allocation_bytes{};
        for (unsigned int i = 0; i < volumes.size(); ++i) {
            const auto& volume = volumes[i];
            std::array images{&volume.density, &volume.base_density, &volume.particle_light};
            for (std::size_t level = 0; level < images.size(); ++level) {
                const auto& image = *images[level];
                if (!*image.image) continue;
                memory[i][level]           = device.getMemoryWin32HandleKHR({.memory = *image.memory, .handleType = vk::ExternalMemoryHandleTypeFlagBits::eOpaqueWin32});
                allocation_bytes[i][level] = image.image.getMemoryRequirements().size;
            }
        }
        auto ready_handle    = device.getSemaphoreWin32HandleKHR({.semaphore = *ready, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
        auto consumed_handle = device.getSemaphoreWin32HandleKHR({.semaphore = *consumed, .handleType = vk::ExternalSemaphoreHandleTypeFlagBits::eOpaqueWin32});
        return SharedVolume{memory, allocation_bytes, ready_handle, consumed_handle};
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
            if (frame.in_flight) static_cast<void>(device.waitForFences(*frame.fence, true, std::numeric_limits<std::uint64_t>::max()));
        }
        collect();
    }
    void Renderer::resize(unsigned int width, unsigned int height) {
        wait();
        extent           = {width, height};
        const auto usage = vk::ImageUsageFlagBits::eSampled | vk::ImageUsageFlagBits::eStorage | vk::ImageUsageFlagBits::eTransferDst | vk::ImageUsageFlagBits::eTransferSrc;
        hdr              = Texture(device, physical, {width, height, 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e2D);
        background       = Texture(device, physical, {width, height, 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e2D);
        for (auto& image : post) image = Texture(device, physical, {width, height, 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e2D);
        for (auto& image : depth) image = Texture(device, physical, {std::max(1u, width / 4), std::max(1u, height / 4), 1}, vk::Format::eR32G32Sfloat, usage, vk::ImageType::e2D);
        for (unsigned int level = 0; level < 6; ++level)
            for (auto& image : bloom[level]) image = Texture(device, physical, {std::max(1u, width >> (level + 1)), std::max(1u, height >> (level + 1)), 1}, vk::Format::eR32G32B32A32Sfloat, usage, vk::ImageType::e2D);
        for (auto& frame : frames) frame.color = Texture(device, physical, {width, height, 1}, vk::Format::eB8G8R8A8Unorm, vk::ImageUsageFlagBits::eColorAttachment | vk::ImageUsageFlagBits::eTransferSrc, vk::ImageType::e2D);
        auto& setup = frames[0].commands;
        setup.reset();
        setup.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        std::vector<const Texture*> initialized{&hdr, &background, &post[0], &post[1], &depth[0], &depth[1]};
        for (const auto& level : bloom)
            for (const auto& image : level) initialized.push_back(&image);
        for (const auto* image : initialized) {
            vk::ImageSubresourceRange range{.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1};
            vk::ImageMemoryBarrier2 barrier{.dstStageMask = vk::PipelineStageFlagBits2::eClear, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *image->image, .subresourceRange = range};
            setup.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &barrier});
            vk::ClearColorValue clear{};
            if (image == &background) clear.float32[3] = 1e9f;
            setup.clearColorImage(*image->image, vk::ImageLayout::eGeneral, clear, range);
        }
        setup.end();
        vk::CommandBufferSubmitInfo command{.commandBuffer = *setup};
        queue.submit2(vk::SubmitInfo2{.commandBufferInfoCount = 1, .pCommandBufferInfos = &command}, nullptr);
        queue.waitIdle();
    }
    void Renderer::dispatch(Frame& frame, Stage stage, std::initializer_list<ImageBinding> images, std::span<const std::byte> parameters, vk::Extent3D groups) {
        const auto& pass = passes[static_cast<std::size_t>(stage)];
        std::array<vk::DescriptorImageInfo, 64> image_infos{};
        std::array<vk::DescriptorBufferInfo, 8> buffer_infos{};
        std::array<vk::WriteDescriptorSet, 64> writes{};
        std::size_t count = 0, image_count = 0, buffer_count = 0;
        if (!parameters.empty()) {
            frame.cursor = (frame.cursor + 255) & ~vk::DeviceSize(255);
            std::memcpy(static_cast<std::byte*>(frame.upload.mapped) + frame.cursor, parameters.data(), parameters.size());
        }
        for (const auto& binding : pass.bindings) {
            auto& write = writes[count++];
            write       = {.dstBinding = binding.binding, .descriptorCount = 1, .descriptorType = binding.descriptorType};
            if (binding.binding == 31) {
                write.pBufferInfo = &frame.scene_parameters;
            } else if (binding.descriptorType == vk::DescriptorType::eUniformBuffer) {
                auto& info        = buffer_infos[buffer_count++];
                info              = {.buffer = *frame.upload.buffer, .offset = frame.cursor, .range = parameters.size()};
                write.pBufferInfo = &info;
            } else if (binding.descriptorType == vk::DescriptorType::eStorageBuffer) {
                write.pBufferInfo = &frame.scene_buffers[binding.binding - 64];
            } else {
                const auto index = binding.descriptorType == vk::DescriptorType::eSampler ? binding.binding - 32 : binding.binding;
                auto image       = std::ranges::find(images, index, &ImageBinding::binding);
                auto& info       = image_infos[image_count++];
                info             = {.sampler = image->border ? *border_sampler : *sampler, .imageView = *image->texture->view, .imageLayout = vk::ImageLayout::eGeneral};
                write.pImageInfo = &info;
            }
        }
        frame.cursor += parameters.size();
        vk::MemoryBarrier2 barrier{.srcStageMask = vk::PipelineStageFlagBits2::eAllCommands, .srcAccessMask = vk::AccessFlagBits2::eMemoryWrite, .dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderRead | vk::AccessFlagBits2::eShaderWrite};
        frame.commands.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &barrier});
        frame.commands.bindPipeline(vk::PipelineBindPoint::eCompute, *pass.pipeline);
        frame.commands.pushDescriptorSet(vk::PipelineBindPoint::eCompute, *pass.layout, 0, std::span(writes.data(), count));
        frame.commands.dispatch(groups.width, groups.height, groups.depth);
    }
    unsigned int Renderer::draw(const Camera& camera, unsigned int volume_slot, std::uint64_t publication, const node::Appearance& appearance) {
        auto index  = static_cast<unsigned int>(render_serial % frames.size());
        auto& frame = frames[index];
        if (frame.in_flight) {
            static_cast<void>(device.waitForFences(*frame.fence, true, std::numeric_limits<std::uint64_t>::max()));
            collect();
        }
        auto upload_bytes = appearance.emission_shapes.size() + appearance.collision_shapes.size() + appearance.particles.size() + appearance.forces.size() + 512 * 1024;
        if (upload_bytes > frame.upload_bytes) {
            frame.upload_bytes = std::bit_ceil(upload_bytes);
            frame.upload       = Upload(device, physical, frame.upload_bytes);
        }
        frame.cursor  = 0;
        auto& command = frame.commands;
        command.reset();
        command.begin({.flags = vk::CommandBufferUsageFlagBits::eOneTimeSubmit});
        command.resetQueryPool(*frame.timestamps, 0, 4);
        auto& volume             = volumes[volume_slot];
        const auto& base_density = upscale > 1 ? volume.base_density : volume.density;
        vk::ImageMemoryBarrier2 acquired{.dstStageMask = vk::PipelineStageFlagBits2::eComputeShader, .dstAccessMask = vk::AccessFlagBits2::eShaderRead, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = vk::QueueFamilyExternal, .dstQueueFamilyIndex = queue_family, .image = *volume.density.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &acquired});
        if (upscale > 1) {
            acquired.image = *volume.base_density.image;
            command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &acquired});
        }
        if (shared_particle_light) {
            acquired.image = *volume.particle_light.image;
            command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &acquired});
        }
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eAllCommands, *frame.timestamps, 0);
        std::memset(frame.upload.mapped, 0, 256);
        frame.cursor = 256;
        std::array<std::span<const std::byte>, 4> scene_data{appearance.emission_shapes, appearance.collision_shapes, appearance.particles, appearance.forces};
        for (std::size_t i = 0; i < scene_data.size(); ++i) {
            frame.cursor           = (frame.cursor + 255) & ~vk::DeviceSize(255);
            frame.scene_buffers[i] = {.buffer = *frame.upload.buffer, .offset = scene_data[i].empty() ? 0 : frame.cursor, .range = std::max(std::size_t(64), scene_data[i].size())};
            std::memcpy(static_cast<std::byte*>(frame.upload.mapped) + frame.cursor, scene_data[i].data(), scene_data[i].size());
            frame.cursor += scene_data[i].size();
        }
        frame.cursor = (frame.cursor + 255) & ~vk::DeviceSize(255);
        struct GeometryParameters {
            std::array<std::byte, 1408> emitters;
            std::array<std::byte, 384> colliders;
            int emitter_count;
            int collider_count;
            float time;
            int force_count;
        };
        static_assert(sizeof(GeometryParameters) == 1808);
        GeometryParameters geometry{appearance.emitters, appearance.colliders, appearance.emitter_count, appearance.collider_count, appearance.time, static_cast<int>(appearance.forces.size() / 144)};
        std::memcpy(static_cast<std::byte*>(frame.upload.mapped) + frame.cursor, &geometry, sizeof(geometry));
        frame.scene_parameters = {.buffer = *frame.upload.buffer, .offset = frame.cursor, .range = sizeof(geometry)};
        frame.cursor += sizeof(geometry);
        frame.cursor = (frame.cursor + 255) & ~vk::DeviceSize(255);
        std::memset(static_cast<std::byte*>(frame.upload.mapped) + frame.cursor, 0, 256 * 64 * 16);
        std::memcpy(static_cast<std::byte*>(frame.upload.mapped) + frame.cursor, appearance.gradients.data(), sizeof(appearance.gradients));
        for (int row = 0; row < 2; ++row) {
            std::array<float, 4> sum{};
            for (int x = 0; x < 256; ++x) {
                for (int c = 0; c < 4; ++c) sum[c] += appearance.gradients[row * 256 + x][c];
                std::memcpy(static_cast<std::byte*>(frame.upload.mapped) + frame.cursor + ((row + 32) * 256 + x) * 16, sum.data(), 16);
            }
        }
        vk::MemoryBarrier2 writable{.srcStageMask = vk::PipelineStageFlagBits2::eAllCommands, .srcAccessMask = vk::AccessFlagBits2::eMemoryWrite | vk::AccessFlagBits2::eMemoryRead, .dstStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite};
        command.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &writable});
        vk::BufferImageCopy gradient_copy{.bufferOffset = frame.cursor, .imageSubresource = {.aspectMask = vk::ImageAspectFlagBits::eColor, .layerCount = 64}, .imageExtent = {256, 1, 1}};
        command.copyBufferToImage(*frame.upload.buffer, *gradients.image, vk::ImageLayout::eGeneral, gradient_copy);
        frame.cursor += 256 * 64 * 16;
        auto material          = appearance.shading;
        unsigned int stride = appearance.half_resolution_lighting ? 2 : 1;
        if (lighting_stride != stride) {
            command.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &writable});
            vk::ImageSubresourceRange range{.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1};
            command.clearColorImage(*lighting.image, vk::ImageLayout::eGeneral, vk::ClearColorValue{}, range);
            command.clearColorImage(*lighting_scratch.image, vk::ImageLayout::eGeneral, vk::ClearColorValue{}, range);
            lighting_stride = stride;
        }
        unsigned int light_group = 8 * lighting_stride;
        auto light_groups = vk::Extent3D{(lighting_size.width + light_group - 1) / light_group, (lighting_size.height + light_group - 1) / light_group, (lighting_size.depth + light_group - 1) / light_group};
        auto mip_groups        = [&](unsigned int level) { return vk::Extent3D{(std::max(1u, lighting_size.width >> (level + 1)) + 7) / 8, (std::max(1u, lighting_size.height >> (level + 1)) + 7) / 8, (std::max(1u, lighting_size.depth >> (level + 1)) + 7) / 8}; };
        auto image_groups      = vk::Extent3D{(extent.width + 15) / 16, (extent.height + 15) / 16, 1};
        auto half_image_groups = vk::Extent3D{((extent.width + 1) / 2 + 15) / 16, (extent.height + 15) / 16, 1};
        if (!appearance.checkerboard) half_image_groups = image_groups;
        MipMixParameters mixed;
        prepare_parameters(mixed, appearance, material, camera, minimum, lighting_size, extent, voxel_size);
        dispatch(frame, Stage::mip_mix, {{0, &base_density, true}, {1, &lighting}, {2, &gradients}, {16, &mips[0][0]}, {18, &scattering_density}}, std::as_bytes(std::span{&mixed, 1}), mip_groups(0));
        dispatch(frame, Stage::occupancy, {{0, &volume.density, true}, {16, &occupancy}}, {}, {(std::max(1u, volume_size.width / 2) + 7) / 8, (std::max(1u, volume_size.height / 2) + 7) / 8, (std::max(1u, volume_size.depth / 2) + 7) / 8});
        for (unsigned int level = 1; level < 4; ++level) dispatch(frame, Stage::mip_reduce, {{0, &mips[level - 1][0], true}, {16, &mips[level][0]}}, {}, mip_groups(level));
        SkyParameters sky;
        prepare_parameters(sky, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        if (appearance.sun) {
            sky.has_sun         = true;
            sky.light_azimuth   = static_cast<float>(appearance.sun->azimuth);
            sky.light_elevation = static_cast<float>(appearance.sun->elevation);
            if (appearance.sun->direction_definition) {
                const auto& sun = *appearance.sun;
                double x = sun.position[0] - sun.target[0], y = sun.position[1] - sun.target[1], z = sun.position[2] - sun.target[2];
                sky.light_azimuth   = static_cast<float>(std::atan2(x, y) * 180.0 / std::numbers::pi);
                sky.light_elevation = static_cast<float>(std::atan2(z, std::sqrt(x * x + y * y)) * 180.0 / std::numbers::pi);
            }
        }
        bool atmosphere = appearance.has_skybox && sky.background_style == 2;
        sky.initialize_palette = atmosphere && !sky_palette_ready;
        sky_palette_ready = atmosphere;
        if (appearance.has_skybox) dispatch(frame, Stage::sky, {{0, &palette}, {16, &hdr}, {17, &palette}}, std::as_bytes(std::span{&sky, 1}), half_image_groups);
        else {
            vk::MemoryBarrier2 clearable{.srcStageMask = vk::PipelineStageFlagBits2::eAllCommands, .srcAccessMask = vk::AccessFlagBits2::eMemoryRead | vk::AccessFlagBits2::eMemoryWrite, .dstStageMask = vk::PipelineStageFlagBits2::eClear, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite};
            command.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &clearable});
            command.clearColorImage(*hdr.image, vk::ImageLayout::eGeneral, vk::ClearColorValue{}, vk::ImageSubresourceRange{.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1});
        }
        LightingParameters light;
        prepare_parameters(light, appearance, material, camera, minimum, lighting_size, extent, voxel_size);
        std::vector<LightingParameters> lights;
        for (const auto& authored : appearance.lights) {
            auto current                = light;
            current.light_mode          = authored.mode;
            current.light_bulb_size     = static_cast<float>(authored.bulb_size) / voxel_size;
            current.light_inherit_sun   = atmosphere ? static_cast<float>(authored.inherit_sky * .01) : 0.f;
            current.ambient_inherit_sky = current.light_inherit_sun;
            current.ambient_shadowing   = static_cast<float>(authored.shadowing * .01);
            float azimuth               = (static_cast<float>(authored.azimuth) * std::numbers::pi_v<float>) / 180.f;
            float elevation             = (static_cast<float>(authored.elevation) * std::numbers::pi_v<float>) / 180.f;
            current.dir                 = {std::sin(azimuth) * std::cos(elevation), std::cos(azimuth) * std::cos(elevation), std::sin(elevation)};
            for (int c = 0; c < 3; ++c) {
                current.light_position[c]          = (static_cast<float>(authored.position[c]) - minimum[c]) / voxel_size;
                current.light_color[c]             = static_cast<float>(authored.color[c]) * static_cast<float>(authored.intensity);
                current.ambient_color[c]           = current.light_color[c];
                current.ambient_occlusion_color[c] = current.ambient_color[c] * static_cast<float>(authored.occlusion_color[c]);
            }
            if (authored.direction_definition) {
                float length = 0;
                for (int c = 0; c < 3; ++c) {
                    current.dir[c] = static_cast<float>(authored.position[c] - authored.target[c]);
                    length += current.dir[c] * current.dir[c];
                }
                for (auto& value : current.dir) value /= std::sqrt(length);
            }
            current.opening_angle     = std::cos(((static_cast<float>(authored.opening_angle) * std::numbers::pi_v<float>) / 180.f) * .5f);
            current.opening_angle_pen = std::cos(((std::max(0.f, static_cast<float>(authored.opening_angle) - static_cast<float>(authored.penumbra)) * std::numbers::pi_v<float>) / 180.f) * .5f);
            current.light_cone_ramp   = static_cast<float>(authored.cone_ramp);
            lights.push_back(current);
        }
        if (lights.empty()) {
            light.light_mode = 4;
            lights.push_back(light);
        }
        for (std::size_t i = 0; i < lights.size(); ++i) {
            lights[i].initial_pass = i == 0;
            dispatch(frame, Stage::lighting, {{0, &base_density, true}, {1, &mips[0][0], true}, {2, &mips[1][0], true}, {3, &mips[2][0], true}, {4, &mips[3][0], true}, {6, &lighting}, {7, &palette}, {16, &lighting}}, std::as_bytes(std::span{&lights[i], 1}), light_groups);
        }
        if (material.advanced_shadowing_scattering > 0) {
            vk::MemoryBarrier2 clearable{.srcStageMask = vk::PipelineStageFlagBits2::eAllCommands, .srcAccessMask = vk::AccessFlagBits2::eMemoryRead | vk::AccessFlagBits2::eMemoryWrite, .dstStageMask = vk::PipelineStageFlagBits2::eClear, .dstAccessMask = vk::AccessFlagBits2::eTransferWrite};
            command.pipelineBarrier2({.memoryBarrierCount = 1, .pMemoryBarriers = &clearable});
            command.clearColorImage(*lighting_scratch.image, vk::ImageLayout::eGeneral, vk::ClearColorValue{}, vk::ImageSubresourceRange{.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1});
            float shadow_radius = static_cast<float>(material.advanced_shadowing_scattering) / (voxel_size * static_cast<float>(lighting_stride));
            dispatch(frame, Stage::shadow_x, {{0, &lighting}, {16, &lighting_scratch}}, std::as_bytes(std::span{&shadow_radius, 1}), light_groups);
            dispatch(frame, Stage::shadow_y, {{0, &lighting_scratch}, {16, &lighting}}, std::as_bytes(std::span{&shadow_radius, 1}), light_groups);
            dispatch(frame, Stage::shadow_z, {{0, &lighting}, {16, &lighting_scratch}}, std::as_bytes(std::span{&shadow_radius, 1}), light_groups);
            std::swap(lighting, lighting_scratch);
        }
        mixed.convert_mode = 2;
        dispatch(frame, Stage::mip_mix, {{0, &base_density, true}, {1, &lighting}, {2, &gradients}, {16, &mips[0][0]}, {18, &scattering_density}}, std::as_bytes(std::span{&mixed, 1}), mip_groups(0));
        ShapeInjectParameters injected;
        prepare_parameters(injected, appearance, material, camera, minimum, lighting_size, extent, voxel_size);
        injected.shapes_emissive_intensity = 1;
        injected.particles_contribution = appearance.has_shading && appearance.has_particle_light ? static_cast<float>(material.particles_scattering_contribution * .01) : 0.f;
        dispatch(frame, Stage::shape_inject, {{0, &mips[0][0], true}, {1, shared_particle_light ? &volume.particle_light : &empty_particle_light}, {16, &mips[0][0]}}, std::as_bytes(std::span{&injected, 1}), mip_groups(0));
        for (unsigned int level = 1; level < 4; ++level) dispatch(frame, Stage::mip_reduce, {{0, &mips[level - 1][0], true}, {16, &mips[level][0]}}, {}, mip_groups(level));
        for (unsigned int level = 0; level < 4; ++level) {
            ScatterParameters scatter;
            scatter.radius               = static_cast<float>(material.scattering_radius);
            scatter.distance_attenuation = 1.0f - static_cast<float>(material.advanced_scattering_attenuation);
            for (int c = 0; c < 3; ++c) scatter.occlusion[c] = (1.f - static_cast<float>(material.advanced_scattering_tinting[c])) * static_cast<float>(material.scattering_occlusion);
            dispatch(frame, Stage::scatter_x, {{0, &mips[level][0], true}, {16, &mips[level][1]}}, std::as_bytes(std::span{&scatter, 1}), mip_groups(level));
            dispatch(frame, Stage::scatter_y, {{0, &mips[level][1], true}, {16, &mips[level][0]}}, std::as_bytes(std::span{&scatter, 1}), mip_groups(level));
            dispatch(frame, Stage::scatter_z, {{0, &mips[level][0], true}, {2, &scattering_density}, {16, &mips[level][1]}}, std::as_bytes(std::span{&scatter, 1}), mip_groups(level));
        }
        dispatch(frame, Stage::scatter_merge, {{0, &mips[0][1], true}, {1, &mips[1][1], true}, {2, &mips[2][1], true}, {3, &mips[3][1], true}, {16, &mips[0][0]}}, {}, mip_groups(0));
        VolumeDepthParameters accelerator;
        prepare_parameters(accelerator, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        accelerator.image_size = {static_cast<float>(std::max(1u, extent.width / 4)), static_cast<float>(std::max(1u, extent.height / 4))};
        vk::Extent3D depth_groups{(std::max(1u, extent.width / 4) + 15) / 16, (std::max(1u, extent.height / 4) + 15) / 16, 1};
        dispatch(frame, Stage::volume_depth, {{0, &occupancy, true}, {16, &depth[0]}}, std::as_bytes(std::span{&accelerator, 1}), depth_groups);
        ShapeDepthParameters shapes_depth;
        prepare_parameters(shapes_depth, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        shapes_depth.image_size = accelerator.image_size;
        dispatch(frame, Stage::shape_depth, {{16, &depth[1]}}, std::as_bytes(std::span{&shapes_depth, 1}), depth_groups);
        if (appearance.ground.ground_style) {
            GroundParameters ground;
            prepare_parameters(ground, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
            ground.light_mode = 99;
            dispatch(frame, Stage::ground, {{0, &volume.density, true}, {1, &mips[0][0], true}, {2, &mips[1][0], true}, {3, &hdr}, {4, &palette}, {16, &hdr}}, std::as_bytes(std::span{&ground, 1}), half_image_groups);
            for (const auto& current : lights) {
                ground.light_mode          = current.light_mode;
                ground.light_dir           = current.dir;
                ground.light_color         = current.light_color;
                ground.light_position      = current.light_position;
                ground.ambient_color       = current.ambient_color;
                ground.ambient_inherit_sky = current.ambient_inherit_sky;
                ground.light_inherit_sun   = current.light_inherit_sun;
                ground.opening_angle       = current.opening_angle;
                ground.opening_angle_pen   = current.opening_angle_pen;
                ground.light_cone_ramp     = current.light_cone_ramp;
                ground.light_bulb_size     = current.light_bulb_size;
                dispatch(frame, Stage::ground, {{0, &volume.density, true}, {1, &mips[0][0], true}, {2, &mips[1][0], true}, {3, &hdr}, {4, &palette}, {16, &hdr}}, std::as_bytes(std::span{&ground, 1}), half_image_groups);
            }
        }
        ShapesParameters shapes;
        prepare_parameters(shapes, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        dispatch(frame, Stage::shapes, {{0, &lighting}, {1, &mips[0][0], true}, {2, &depth[1]}, {3, &hdr}, {12, &opaque}, {16, &background}}, std::as_bytes(std::span{&shapes, 1}), half_image_groups);
        auto render_volume = [&](auto& view, Stage stage) {
            prepare_parameters(view, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
            view.pixel_offset = {0, 0};
            dispatch(frame, stage, {{0, &volume.density, true}, {1, &lighting}, {2, &volume.density}, {3, &mips[0][0], true}, {4, &mips[1][0], true}, {5, &occupancy, true}, {6, &depth[0]}, {7, &gradients}, {8, &background}, {9, &opaque}, {10, &opaque}, {11, &opaque}, {12, &opaque}, {16, &hdr}}, std::as_bytes(std::span{&view, 1}), half_image_groups);
        };
        if (!appearance.has_shading) {
            if (appearance.colored_smoke) {
                VolumeUnlitColoredParameters view;
                render_volume(view, Stage::volume_unlit_colored);
            } else {
                VolumeUnlitParameters view;
                render_volume(view, Stage::volume_unlit);
            }
        } else {
            if (appearance.colored_smoke) {
                VolumeColoredParameters view;
                render_volume(view, Stage::volume_colored);
            } else {
                VolumeParameters view;
                render_volume(view, Stage::volume);
            }
        }
        struct BloomParameters {
            int frame_count;
            int frame_oddness;
            int level;
        };
        BloomParameters bloom_settings{appearance.frame, appearance.frame & 1, 0};
        for (unsigned int level = 0; level < 6; ++level) {
            bloom_settings.level = level;
            auto groups          = vk::Extent3D{(std::max(1u, extent.width >> (level + 1)) + 15) / 16, (std::max(1u, extent.height >> (level + 1)) + 15) / 16, 1};
            dispatch(frame, Stage::bloom_downsample, {{0, level ? &bloom[level - 1][0] : &hdr}, {16, &bloom[level][0]}}, std::as_bytes(std::span{&bloom_settings, 1}), groups);
            dispatch(frame, Stage::bloom_horizontal, {{0, &bloom[level][0]}, {16, &bloom[level][1]}}, std::as_bytes(std::span{&bloom_settings, 1}), groups);
            dispatch(frame, Stage::bloom_vertical, {{0, &bloom[level][1]}, {16, &bloom[level][0]}}, std::as_bytes(std::span{&bloom_settings, 1}), groups);
        }
        TonemapParameters tone;
        prepare_parameters(tone, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        dispatch(frame, Stage::tonemap, {{0, &hdr}, {1, &bloom[0][0]}, {2, &bloom[1][0]}, {3, &bloom[2][0]}, {4, &bloom[3][0]}, {5, &bloom[4][0]}, {6, &bloom[5][0]}, {16, &post[0]}}, std::as_bytes(std::span{&tone, 1}), image_groups);
        FxaaParameters fxaa;
        prepare_parameters(fxaa, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        dispatch(frame, Stage::fxaa, {{0, &post[0]}, {1, &background}, {2, &opaque}, {16, &post[1]}}, std::as_bytes(std::span{&fxaa, 1}), image_groups);
        ColorParameters color;
        prepare_parameters(color, appearance, material, camera, minimum, volume_size, extent, voxel_size, upscale);
        dispatch(frame, Stage::color, {{0, &post[1]}, {16, &post[0]}}, std::as_bytes(std::span{&color, 1}), image_groups);
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eAllCommands, *frame.timestamps, 1);
        vk::ImageMemoryBarrier2 released{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .srcAccessMask = vk::AccessFlagBits2::eShaderRead, .dstStageMask = vk::PipelineStageFlagBits2::eNone, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = queue_family, .dstQueueFamilyIndex = vk::QueueFamilyExternal, .image = *volume.density.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &released});
        if (upscale > 1) {
            released.image = *volume.base_density.image;
            command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &released});
        }
        if (shared_particle_light) {
            released.image = *volume.particle_light.image;
            command.pipelineBarrier2({.dependencyFlags = vk::DependencyFlagBits::eQueueFamilyOwnershipTransferUseAllStagesKHR, .imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &released});
        }
        vk::ImageMemoryBarrier2 readable{.srcStageMask = vk::PipelineStageFlagBits2::eComputeShader, .srcAccessMask = vk::AccessFlagBits2::eShaderWrite, .dstStageMask = vk::PipelineStageFlagBits2::eFragmentShader, .dstAccessMask = vk::AccessFlagBits2::eShaderRead, .oldLayout = vk::ImageLayout::eGeneral, .newLayout = vk::ImageLayout::eGeneral, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *post[0].image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &readable});
        vk::ImageMemoryBarrier2 output{.dstStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .dstAccessMask = vk::AccessFlagBits2::eColorAttachmentWrite, .oldLayout = vk::ImageLayout::eUndefined, .newLayout = vk::ImageLayout::eColorAttachmentOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *frame.color.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &output});
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eAllGraphics, *frame.timestamps, 2);
        vk::DescriptorImageInfo input{.imageView = *post[0].view, .imageLayout = vk::ImageLayout::eGeneral};
        vk::DescriptorImageInfo sampling{.sampler = *sampler};
        std::array writes{vk::WriteDescriptorSet{.dstBinding = 0, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampledImage, .pImageInfo = &input}, vk::WriteDescriptorSet{.dstBinding = 1, .descriptorCount = 1, .descriptorType = vk::DescriptorType::eSampler, .pImageInfo = &sampling}};
        vk::RenderingAttachmentInfo attachment{.imageView = *frame.color.view, .imageLayout = vk::ImageLayout::eColorAttachmentOptimal, .loadOp = vk::AttachmentLoadOp::eDontCare, .storeOp = vk::AttachmentStoreOp::eStore};
        command.beginRendering({.renderArea = {.extent = extent}, .layerCount = 1, .colorAttachmentCount = 1, .pColorAttachments = &attachment});
        command.bindPipeline(vk::PipelineBindPoint::eGraphics, *composite_pipeline);
        command.pushDescriptorSet(vk::PipelineBindPoint::eGraphics, *composite_layout, 0, writes);
        command.setViewport(0, vk::Viewport{.width = static_cast<float>(extent.width), .height = static_cast<float>(extent.height), .maxDepth = 1});
        command.setScissor(0, vk::Rect2D{.extent = extent});
        command.draw(3, 1, 0, 0);
        command.endRendering();
        vk::ImageMemoryBarrier2 exported{.srcStageMask = vk::PipelineStageFlagBits2::eColorAttachmentOutput, .srcAccessMask = vk::AccessFlagBits2::eColorAttachmentWrite, .dstStageMask = vk::PipelineStageFlagBits2::eAllTransfer, .dstAccessMask = vk::AccessFlagBits2::eTransferRead, .oldLayout = vk::ImageLayout::eColorAttachmentOptimal, .newLayout = vk::ImageLayout::eTransferSrcOptimal, .srcQueueFamilyIndex = vk::QueueFamilyIgnored, .dstQueueFamilyIndex = vk::QueueFamilyIgnored, .image = *frame.color.image, .subresourceRange = {.aspectMask = vk::ImageAspectFlagBits::eColor, .levelCount = 1, .layerCount = 1}};
        command.pipelineBarrier2({.imageMemoryBarrierCount = 1, .pImageMemoryBarriers = &exported});
        command.writeTimestamp2(vk::PipelineStageFlagBits2::eAllCommands, *frame.timestamps, 3);
        command.end();
        ++render_serial;
        last_use[volume_slot] = render_serial;
        vk::SemaphoreSubmitInfo ready_info{.semaphore = *ready, .value = publication, .stageMask = vk::PipelineStageFlagBits2::eComputeShader};
        vk::SemaphoreSubmitInfo consumed_info{.semaphore = *consumed, .value = render_serial, .stageMask = vk::PipelineStageFlagBits2::eComputeShader};
        vk::CommandBufferSubmitInfo buffer{.commandBuffer = *command};
        device.resetFences(*frame.fence);
        queue.submit2(vk::SubmitInfo2{.waitSemaphoreInfoCount = 1, .pWaitSemaphoreInfos = &ready_info, .commandBufferInfoCount = 1, .pCommandBufferInfos = &buffer, .signalSemaphoreInfoCount = 1, .pSignalSemaphoreInfos = &consumed_info}, *frame.fence);
        frame.in_flight = true;
        return index;
    }

    void Renderer::prepare_parameters(auto& p, const node::Appearance& appearance, const node::ShadingSettings& material, const Camera& camera, const std::array<float, 3>& minimum, vk::Extent3D dimensions, vk::Extent2D resolution, float voxel_size, float upscale) {
        std::array<float, 3> size{static_cast<float>(dimensions.width), static_cast<float>(dimensions.height), static_cast<float>(dimensions.depth)};
        std::array<float, 2> image_size{static_cast<float>(resolution.width), static_cast<float>(resolution.height)};
        std::array<float, 3> position{}, forward{}, right{}, up{}, viewpos{}, extinction{}, fuel_color{}, ao_em{}, ao_dl{}, sky_color{}, sky_secondary{}, atmosphere{}, ground_primary{}, ground_secondary{};
        std::array<float, 4> thin_color{}, dense_color{}, flame_color{};
        float sx          = resolution.width / camera.right[3];
        float sy          = resolution.height / camera.up[3];
        float ox          = static_cast<float>((resolution.width - 2.f * camera.eye[3] - camera.right[3]) / camera.right[3]);
        float oy          = (2.f * camera.forward[3] + camera.up[3] - resolution.height) / camera.up[3];
        const auto& smoke = material.smoke_coloring_source == 0 ? material.color_single_smoke : material.color_dense_smoke;
        for (int c = 0; c < 3; ++c) {
            position[c]         = static_cast<float>((camera.eye[c] - static_cast<double>(minimum[c])) / static_cast<double>(voxel_size) - static_cast<double>(size[c]) * .5 / upscale);
            viewpos[c]          = position[c] + size[c] * .5f / upscale;
            forward[c]          = camera.forward[c] + ox * camera.right[c] + oy * camera.up[c];
            right[c]            = sx * camera.right[c];
            up[c]               = sy * camera.up[c];
            extinction[c]       = 1.f - static_cast<float>(material.advanced_extinction_color[c]);
            fuel_color[c]       = static_cast<float>(material.color_fuel[c]);
            thin_color[c]       = std::pow(static_cast<float>(material.color_thin_smoke[c]), 2.2f);
            dense_color[c]      = std::pow(static_cast<float>(smoke[c]), 2.2f);
            ao_em[c]            = material.advanced_ao_active ? static_cast<float>((1.0 - material.advanced_ao_extinction[c]) * material.advanced_ao_intensity * material.advanced_ao_intensity_em * .0001) : 0.f;
            ao_dl[c]            = material.advanced_ao_active ? static_cast<float>((1.0 - material.advanced_ao_extinction[c]) * material.advanced_ao_intensity * material.advanced_ao_intensity_dl * .0001) : 0.f;
            sky_color[c]        = static_cast<float>(appearance.sky.background_color[c]);
            sky_secondary[c]    = static_cast<float>(appearance.sky.background_secondary_color[c]);
            atmosphere[c]       = static_cast<float>(appearance.sky.background_atm_color[c]);
            ground_primary[c]   = static_cast<float>(appearance.ground.ground_primary[c]);
            ground_secondary[c] = static_cast<float>(appearance.ground.ground_secondary[c]);
        }
        thin_color[3]  = static_cast<float>(material.color_thin_smoke[3]);
        dense_color[3] = static_cast<float>(smoke[3]);
        for (int c = 0; c < 4; ++c) flame_color[c] = static_cast<float>(material.flames_ramp_color[c]);
        if constexpr (requires { p.cam_f; }) p.cam_f = forward;
        if constexpr (requires { p.cam_r; }) p.cam_r = right;
        if constexpr (requires { p.cam_u; }) p.cam_u = up;
        if constexpr (requires { p.cam_pos; }) p.cam_pos = position;
        if constexpr (requires { p.viewdir; }) p.viewdir = forward;
        if constexpr (requires { p.viewpos; }) p.viewpos = viewpos;
        if constexpr (requires { p.time_in_seconds; }) p.time_in_seconds = appearance.time;
        if constexpr (requires { p.simulation_mode; }) p.simulation_mode = appearance.colored_smoke ? 1 : 0;
        if constexpr (requires { p.lighting_quality_multiplier; }) p.lighting_quality_multiplier = appearance.half_resolution_lighting ? 2 : 1;
        if constexpr (requires { p.quality_multiplier; }) p.quality_multiplier = appearance.half_resolution_lighting ? 2 : 1;
        if constexpr (requires { p.upscale; }) p.upscale = upscale;
        if constexpr (requires { p.inverse_upscale; }) p.inverse_upscale = 1.f / upscale;
        if constexpr (requires { p.volume_size; }) p.volume_size = size;
        if constexpr (requires { p.voxel_size; }) p.voxel_size = std::array<int, 3>{static_cast<int>(size[0]), static_cast<int>(size[1]), static_cast<int>(size[2])};
        if constexpr (requires { p.frame_count; }) p.frame_count = appearance.frame;
        if constexpr (requires { p.frame_oddness; }) p.frame_oddness = appearance.frame & 1;
        if constexpr (requires { p.checkerboard_rendering; }) p.checkerboard_rendering = appearance.checkerboard;
        if constexpr (requires { p.enable_fxaa; }) p.enable_fxaa = appearance.fxaa;
        if constexpr (requires { p.enable_fxaa_export; }) p.enable_fxaa_export = appearance.fxaa;
        if constexpr (requires { p.force_fxaa_always; }) p.force_fxaa_always = false;
        if constexpr (requires { p.camera_pixel_offset; }) p.camera_pixel_offset = std::array<float, 2>{.5f, .5f};
        if constexpr (requires { p.image_size; }) p.image_size = image_size;
        if constexpr (requires { p.render_volume; }) p.render_volume = true;
        if constexpr (requires { p.enable_rendering; }) p.enable_rendering = true;
        if constexpr (requires { p.scaling; }) p.scaling = 1.f / upscale;
        if constexpr (requires { p.orthographic_width; }) p.orthographic_width = appearance.orthographic_width;
        if constexpr (requires { p.use_orthographic; }) p.use_orthographic = appearance.orthographic;
        if constexpr (requires { p.color_thin_smoke; }) p.color_thin_smoke = thin_color;
        if constexpr (requires { p.color_dense_smoke; }) p.color_dense_smoke = dense_color;
        if constexpr (requires { p.color_fuel; }) p.color_fuel = fuel_color;
        if constexpr (requires { p.smoke_coloring_source; }) p.smoke_coloring_source = material.smoke_coloring_source;
        if constexpr (requires { p.smoke_remap_offset; }) p.smoke_remap_offset = static_cast<float>(-material.smoke_remap_range[0] / (material.smoke_remap_range[1] - material.smoke_remap_range[0]));
        if constexpr (requires { p.smoke_remap_scale; }) p.smoke_remap_scale = static_cast<float>(1.0 / (material.smoke_remap_range[1] - material.smoke_remap_range[0]));
        if constexpr (requires { p.smoke_remap_offset_temp; }) p.smoke_remap_offset_temp = static_cast<float>(-material.smoke_remap_range_temp[0] / (material.smoke_remap_range_temp[1] - material.smoke_remap_range_temp[0]));
        if constexpr (requires { p.smoke_remap_scale_temp; }) p.smoke_remap_scale_temp = static_cast<float>(1.0 / (material.smoke_remap_range_temp[1] - material.smoke_remap_range_temp[0]));
        if constexpr (requires { p.smoke_remap_ramp; }) p.smoke_remap_ramp = static_cast<float>(material.smoke_remap_ramp);
        if constexpr (requires { p.smoke_remap_by_temp; }) p.smoke_remap_by_temp = material.smoke_remap_by_temp;
        if constexpr (requires { p.element_smoke_level; }) p.element_smoke_level = material.element_smoke_level ? 1.f : 0.f;
        if constexpr (requires { p.element_fuel_level; }) p.element_fuel_level = material.element_fuel_level ? 1.f : 0.f;
        if constexpr (requires { p.element_flames_level; }) p.element_flames_level = material.element_flames_level ? 1.f : 0.f;
        if constexpr (requires { p.flames_coloring_source; }) p.flames_coloring_source = material.flames_coloring_source;
        if constexpr (requires { p.flames_ramp_color; }) p.flames_ramp_color = flame_color;
        if constexpr (requires { p.flames_remap_offset; }) p.flames_remap_offset = static_cast<float>(-material.flames_remap_range[0] / (material.flames_remap_range[1] - material.flames_remap_range[0]));
        if constexpr (requires { p.flames_remap_scale; }) p.flames_remap_scale = static_cast<float>(1.0 / (material.flames_remap_range[1] - material.flames_remap_range[0]));
        if constexpr (requires { p.flames_remap_clamp; }) p.flames_remap_clamp = material.flames_remap_clamp;
        if constexpr (requires { p.flames_remap_ramp; }) p.flames_remap_ramp = static_cast<float>(material.flames_remap_ramp);
        if constexpr (requires { p.flames_masking_by_flames; }) p.flames_masking_by_flames = static_cast<float>(material.flames_masking_by_flames * .01);
        if constexpr (requires { p.flames_masking_by_density; }) p.flames_masking_by_density = static_cast<float>(material.flames_masking_by_density * .01);
        if constexpr (requires { p.blackbody_scale; }) p.blackbody_scale = static_cast<float>(material.blackbody_scale * .01);
        if constexpr (requires { p.translucency_min; }) p.translucency_min = material.flames_translucency_active ? static_cast<float>(material.flames_translucency_level) : 10000.f;
        if constexpr (requires { p.translucency_scale; }) p.translucency_scale = static_cast<float>(1.0 / material.flames_translucency_width);
        if constexpr (requires { p.flames_alpha; }) p.flames_alpha = static_cast<float>(material.flames_alpha * .01);
        if constexpr (requires { p.gradient_flags; }) p.gradient_flags = appearance.gradient_flags;
        if constexpr (requires { p.flames_contribution_scattering; }) p.flames_contribution_scattering = material.flames_scattering_contribution ? static_cast<float>(material.flames_scattering_contribution_intensity * .01) : 0.f;
        if constexpr (requires { p.direct_contribution_scattering; }) p.direct_contribution_scattering = static_cast<float>(material.direct_scattering_contribution * .01);
        if constexpr (requires { p.emitter; }) p.emitter = appearance.emitters;
        if constexpr (requires { p.collider; }) p.collider = appearance.colliders;
        if constexpr (requires { p.emitter_count; }) p.emitter_count = appearance.emitter_count;
        if constexpr (requires { p.collider_count; }) p.collider_count = appearance.collider_count;
        if constexpr (requires { p.convert_mode; }) p.convert_mode = 1;
        if constexpr (requires { p.render_emissive; }) p.render_emissive = 1.f;
        if constexpr (requires { p.render_scattering; }) p.render_scattering = 1.f;
        if constexpr (requires { p.mix_geometry; }) p.mix_geometry = true;
        if constexpr (requires { p.show_shapes; }) p.show_shapes = appearance.show_shapes;
        if constexpr (requires { p.sdf_alpha; }) p.sdf_alpha = 1.f;
        if constexpr (requires { p.composite_background; }) p.composite_background = 1.f;
        if constexpr (requires { p.show_volumetric; }) p.show_volumetric = 1.f;
        if constexpr (requires { p.volumetric_mask_rgb; }) p.volumetric_mask_rgb = 1.f;
        if constexpr (requires { p.scattering_intensity; }) p.scattering_intensity = std::pow(10.f, static_cast<float>(material.advanced_scattering_intensity * .01)) - 1.f;
        if constexpr (requires { p.scattering_intensity_shapes; }) p.scattering_intensity_shapes = std::pow(10.f, static_cast<float>(material.advanced_scattering_intensity_shapes * .01)) - 1.f;
        if constexpr (requires { p.scattering_intensity_ground; }) p.scattering_intensity_ground = std::pow(10.f, static_cast<float>(material.advanced_scattering_intensity_ground * .01)) - 1.f;
        if constexpr (requires { p.ao_active; }) p.ao_active = material.advanced_ao_active;
        if constexpr (requires { p.ao_radius; }) p.ao_radius = static_cast<float>(material.advanced_ao_radius);
        if constexpr (requires { p.ao_intensity_em; }) p.ao_intensity_em = ao_em;
        if constexpr (requires { p.ao_intensity_dl; }) p.ao_intensity_dl = ao_dl;
        if constexpr (requires { p.ao_max_attenuation_em; }) p.ao_max_attenuation_em = static_cast<float>(material.advanced_ao_max_attenuation_em * .01);
        if constexpr (requires { p.ao_max_attenuation_dl; }) p.ao_max_attenuation_dl = static_cast<float>(material.advanced_ao_max_attenuation_dl * .01);
        if constexpr (requires { p.force_complete_lighting; }) p.force_complete_lighting = appearance.has_particle_input;
        if constexpr (requires { p.max_shadow_density; }) p.max_shadow_density = static_cast<float>(material.advanced_max_shadow_density) + .001f;
        if constexpr (requires { p.spread; }) p.spread = static_cast<float>(material.advanced_shadowing_scattering);
        if constexpr (requires { p.extinction_color; }) p.extinction_color = extinction;
        if constexpr (requires { p.shadowing_intensity; }) p.shadowing_intensity = static_cast<float>(material.advanced_shadowing_intensity) * .01f;
        if constexpr (requires { p.shapes_shadowing_intensity; }) p.shapes_shadowing_intensity = static_cast<float>(material.advanced_shapes_shadowing_intensity) * .01f;
        if constexpr (requires { p.mopf_attenuation; }) p.mopf_attenuation = static_cast<float>(material.advanced_mopf_attenuation) * .01f;
        if constexpr (requires { p.mopf_contribution; }) p.mopf_contribution = static_cast<float>(material.advanced_mopf_contribution) * .01f;
        if constexpr (requires { p.mopf_phase_attenuation; }) p.mopf_phase_attenuation = static_cast<float>(material.advanced_mopf_phase_attenuation) * .01f;
        if constexpr (requires { p.mopf_octaves; }) p.mopf_octaves = static_cast<int>(material.advanced_mopf_octaves);
        if constexpr (requires { p.mopf_phase_excentricity; }) p.mopf_phase_excentricity = static_cast<float>(material.advanced_mopf_phase_excentricity) * .00995f;
        if constexpr (requires { p.powder_intensity; }) p.powder_intensity = static_cast<float>(material.advanced_powder_intensity) * .01f;
        if constexpr (requires { p.masking_active; }) p.masking_active = material.masking_active;
        if constexpr (requires { p.masking_reference; }) p.masking_reference = static_cast<float>(material.masking_reference);
        if constexpr (requires { p.masking_width; }) p.masking_width = static_cast<float>(material.masking_width);
        if constexpr (requires { p.masking_ramp; }) p.masking_ramp = static_cast<float>(material.masking_ramp);
        if constexpr (requires { p.masking_intensity; }) p.masking_intensity = static_cast<float>(material.masking_intensity * .01);
        if constexpr (requires { p.derivative_normal_low; }) p.derivative_normal_low = 1.f;
        if constexpr (requires { p.derivative_normal_med; }) p.derivative_normal_med = 1.f / 3.f;
        if constexpr (requires { p.derivative_normal_high; }) p.derivative_normal_high = 1.f / 6.f;
        if constexpr (requires { p.raymarch_sharpening; }) p.raymarch_sharpening = material.raymarch_sharpening;
        if constexpr (requires { p.raymarch_sharpening_intensity_s; }) p.raymarch_sharpening_intensity_s = static_cast<float>(material.raymarch_sharpening_intensity_s * .01);
        if constexpr (requires { p.raymarch_sharpening_intensity_f; }) p.raymarch_sharpening_intensity_f = static_cast<float>(material.raymarch_sharpening_intensity_f * .01);
        if constexpr (requires { p.raymarch_sharpening_intensity_t; }) p.raymarch_sharpening_intensity_t = static_cast<float>(material.raymarch_sharpening_intensity_t * .01);
        if constexpr (requires { p.raymarch_tricubic; }) p.raymarch_tricubic = appearance.tricubic;
        if constexpr (requires { p.raymarch_tricubic_smoke; }) p.raymarch_tricubic_smoke = appearance.tricubic;
        if constexpr (requires { p.raymarch_tricubic_shadows; }) p.raymarch_tricubic_shadows = appearance.tricubic;
        if constexpr (requires { p.raymarch_tricubic_ambient; }) p.raymarch_tricubic_ambient = appearance.tricubic;
        if constexpr (requires { p.raymarch_tricubic_intensity; }) p.raymarch_tricubic_intensity = 1.f;
        if constexpr (requires { p.raymarch_hqgradients; }) p.raymarch_hqgradients = appearance.hq_gradients;
        if constexpr (requires { p.raymarch_accelerator; }) p.raymarch_accelerator = true;
        if constexpr (requires { p.raymarch_accelerator_mip; }) p.raymarch_accelerator_mip = true;
        if constexpr (requires { p.use_accelerator; }) p.use_accelerator = true;
        if constexpr (requires { p.raymarch_step_len; }) p.raymarch_step_len = appearance.step_length;
        if constexpr (requires { p.raymarch_dithering; }) p.raymarch_dithering = appearance.dithering;
        if constexpr (requires { p.raymarch_dithering_intensity; }) p.raymarch_dithering_intensity = appearance.dithering_intensity;
        if constexpr (requires { p.max_step_count; }) p.max_step_count = static_cast<int>((size[0] + size[1] + size[2]) * 100.f);
        if constexpr (requires { p.translucency_limit; }) p.translucency_limit = static_cast<float>(appearance.scene.translucency_limit);
        if constexpr (requires { p.translucency_sharpen; }) p.translucency_sharpen = static_cast<float>(appearance.scene.translucency_sharpen);
        if constexpr (requires { p.background_style; }) p.background_style = appearance.sky.background_style;
        if constexpr (requires { p.background_color; }) p.background_color = sky_color;
        if constexpr (requires { p.background_secondary_color; }) p.background_secondary_color = sky_secondary;
        if constexpr (requires { p.background_atm_color; }) p.background_atm_color = atmosphere;
        if constexpr (requires { p.background_atm_rayleigh; }) p.background_atm_rayleigh = static_cast<float>(appearance.sky.background_atm_rayleigh) * .01f;
        if constexpr (requires { p.background_atm_mie; }) p.background_atm_mie = static_cast<float>(appearance.sky.background_atm_mie) * .01f;
        if constexpr (requires { p.background_intensity; }) p.background_intensity = static_cast<float>(appearance.sky.background_intensity) * .01f;
        if constexpr (requires { p.background_shade_min; }) p.background_shade_min = static_cast<float>(appearance.sky.background_shade_min) * .01f;
        if constexpr (requires { p.background_shade_max; }) p.background_shade_max = static_cast<float>(appearance.sky.background_shade_max) * .01f;
        if constexpr (requires { p.ground_style; }) p.ground_style = appearance.ground.ground_style;
        if constexpr (requires { p.ground_distance; }) p.ground_distance = static_cast<float>(appearance.ground.ground_distance) / voxel_size;
        if constexpr (requires { p.ground_lit_radius; }) p.ground_lit_radius = static_cast<float>(appearance.ground.ground_lit_radius) / voxel_size;
        if constexpr (requires { p.ground_shadow; }) p.ground_shadow = static_cast<float>(appearance.ground.ground_shadow * .01);
        if constexpr (requires { p.ground_scale; }) p.ground_scale = static_cast<float>(appearance.ground.ground_scale) * voxel_size;
        if constexpr (requires { p.ground_primary; }) p.ground_primary = ground_primary;
        if constexpr (requires { p.ground_secondary; }) p.ground_secondary = ground_secondary;
        if constexpr (requires { p.ground_axis_thickness; }) p.ground_axis_thickness = .5f;
        if constexpr (requires { p.ground_minor_thickness; }) p.ground_minor_thickness = .5f;
        if constexpr (requires { p.ground_major_thickness; }) p.ground_major_thickness = .5f;
        if constexpr (requires { p.ground_grid_smoothing; }) p.ground_grid_smoothing = .75f;
        if constexpr (requires { p.ground_axis_x; }) p.ground_axis_x = std::array<float, 3>{.494f, .176f, .227f};
        if constexpr (requires { p.ground_axis_y; }) p.ground_axis_y = std::array<float, 3>{.055f, .330f, .004f};
        if constexpr (requires { p.ground_grid_color; }) p.ground_grid_color = std::array<float, 3>{.102f, .110f, .114f};
        if constexpr (requires { p.ground_major_grid; }) p.ground_major_grid = std::array<float, 3>{.251f, .251f, .251f};
        if constexpr (requires { p.ground_minor_grid; }) p.ground_minor_grid = std::array<float, 3>{.157f, .157f, .157f};
        if constexpr (requires { p.hdr_tonemapping_mode; }) p.hdr_tonemapping_mode = appearance.scene.hdr_tonemapping_mode;
        if constexpr (requires { p.exposure; }) p.exposure = static_cast<float>(appearance.scene.exposure);
        if constexpr (requires { p.real_gamma; }) p.real_gamma = static_cast<float>(appearance.scene.real_gamma);
        if constexpr (requires { p.color_vibrance; }) p.color_vibrance = static_cast<float>(appearance.scene.color_vibrance);
        if constexpr (requires { p.brightness; }) p.brightness = static_cast<float>(appearance.scene.brightness);
        if constexpr (requires { p.contrast; }) p.contrast = static_cast<float>(appearance.scene.contrast);
        if constexpr (requires { p.saturation; }) p.saturation = static_cast<float>(appearance.scene.saturation);
        if constexpr (requires { p.bloom_intensity; }) p.bloom_intensity = static_cast<float>(appearance.scene.bloom_intensity);
        if constexpr (requires { p.bloom_radius; }) p.bloom_radius = static_cast<float>(appearance.scene.bloom_radius);
        if constexpr (requires { p.reset_alpha; }) p.reset_alpha = true;
        if constexpr (requires { p.vignette_width; }) p.vignette_width = static_cast<int>(appearance.scene.vignette_width);
        if constexpr (requires { p.vignette_offset; }) p.vignette_offset = static_cast<int>(appearance.scene.vignette_offset);
        if constexpr (requires { p.vignette_intensity; }) p.vignette_intensity = static_cast<float>(appearance.scene.vignette_intensity * .01);
        if constexpr (requires { p.vignette_roundness; }) p.vignette_roundness = static_cast<float>(appearance.scene.vignette_roundness * .01);
        if constexpr (requires { p.smoke_r_ramp; }) p.smoke_r_ramp = static_cast<float>(material.smoke_r_ramp);
        if constexpr (requires { p.flames_r_ramp; }) p.flames_r_ramp = static_cast<float>(material.flames_r_ramp);
        if constexpr (requires { p.smoke_g_ramp; }) p.smoke_g_ramp = static_cast<float>(material.smoke_g_ramp);
        if constexpr (requires { p.flames_g_ramp; }) p.flames_g_ramp = static_cast<float>(material.flames_g_ramp);
        if constexpr (requires { p.smoke_b_ramp; }) p.smoke_b_ramp = static_cast<float>(material.smoke_b_ramp);
        if constexpr (requires { p.flames_b_ramp; }) p.flames_b_ramp = static_cast<float>(material.flames_b_ramp);
        if constexpr (requires { p.smoke_density_scale; }) p.smoke_density_scale = static_cast<float>(material.smoke_density_scale * .01);
        if constexpr (requires { p.flames_density_scale; }) p.flames_density_scale = static_cast<float>(material.flames_density_scale * .01);
        if constexpr (requires { p.fuel_density_scale; }) p.fuel_density_scale = static_cast<float>(material.fuel_density_scale * .01);
        if constexpr (requires { p.smoke_density_min; }) p.smoke_density_min = static_cast<float>(material.smoke_density_min * .01);
        if constexpr (requires { p.flames_density_min; }) p.flames_density_min = static_cast<float>(material.flames_density_min * .01);
        if constexpr (requires { p.fuel_density_min; }) p.fuel_density_min = static_cast<float>(material.fuel_density_min * .01);
        if constexpr (requires { p.smoke_density_clamp; }) p.smoke_density_clamp = static_cast<float>(material.smoke_density_clamp * .01);
        if constexpr (requires { p.masking_low_freq; }) p.masking_low_freq = static_cast<float>(material.masking_low_freq) * .01f;
        if constexpr (requires { p.masking_med_freq; }) p.masking_med_freq = static_cast<float>(material.masking_med_freq) * .01f;
        if constexpr (requires { p.masking_hi_freq; }) p.masking_hi_freq = static_cast<float>(material.masking_hi_freq) * .01f;
        if constexpr (requires { p.masking_normalization; }) p.masking_normalization = 1.f / (static_cast<float>(material.masking_low_freq + material.masking_med_freq + material.masking_hi_freq) * .01f + .001f);
    }
}
