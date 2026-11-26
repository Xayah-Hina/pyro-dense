/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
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
    enum struct Stage { mip_reduce, mip_mix, occupancy, lighting, scatter_x, scatter_y, scatter_z, scatter_merge, volume_depth, shape_depth, sky, ground, shapes, volume, tonemap, fxaa, color, bloom_downsample, bloom_horizontal, bloom_vertical, volume_colored, volume_unlit, volume_unlit_colored, shape_inject, shadow_x, shadow_y, shadow_z, count };
    struct ComputePass {
        std::vector<vk::DescriptorSetLayoutBinding> bindings;
        vk::raii::DescriptorSetLayout descriptors{nullptr};
        vk::raii::PipelineLayout layout{nullptr};
        vk::raii::Pipeline pipeline{nullptr};
        ComputePass() = default;
        ComputePass(const vk::raii::Device& device, const std::filesystem::path& source, std::initializer_list<vk::DescriptorSetLayoutBinding> bindings);
    };
    struct ImageBinding {
        unsigned int binding;
        const Texture* texture;
        bool border{};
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
    };
}
