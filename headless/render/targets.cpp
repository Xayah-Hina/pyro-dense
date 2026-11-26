/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module render.targets;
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
}
