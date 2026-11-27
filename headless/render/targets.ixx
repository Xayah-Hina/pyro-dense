/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

export module render.targets;
import std;
import vulkan;

export namespace render {
    struct Texture {
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Image image{nullptr};
        vk::raii::ImageView view{nullptr};
        Texture() = default;
        Texture(const vk::raii::Device& device, const vk::raii::PhysicalDevice& physical, vk::Extent3D extent, vk::Format format, vk::ImageUsageFlags usage, vk::ImageType image_type, bool shared = false, unsigned int layers = 1);
    };
    struct Upload {
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Buffer buffer{nullptr};
        void* mapped{};
        Upload() = default;
        Upload(const vk::raii::Device& device, const vk::raii::PhysicalDevice& physical, vk::DeviceSize bytes);
    };
    struct VolumeTargets {
        Texture density;
        Texture base_density;
        Texture particle_light;
    };
    struct Frame {
        vk::raii::QueryPool timestamps{nullptr};
        vk::raii::CommandBuffer commands{nullptr};
        vk::raii::Fence fence{nullptr};
        Upload upload;
        std::size_t upload_bytes{4 * 1024 * 1024};
        vk::DeviceSize cursor{};
        std::array<vk::DescriptorBufferInfo, 4> scene_buffers;
        vk::DescriptorBufferInfo scene_parameters;
        Texture color;
        bool in_flight{};
        static constexpr vk::DeviceSize aligned_offset(vk::DeviceSize bytes) { return (bytes + 255) & ~vk::DeviceSize{255}; }
    };
}
