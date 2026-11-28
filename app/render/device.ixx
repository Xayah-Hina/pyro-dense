/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

export module render.device;
import std;
import vulkan;

export namespace render {
    struct Texture {
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Image image{nullptr};
        vk::raii::ImageView view{nullptr};
    };
    struct UploadBuffer {
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Buffer buffer{nullptr};
        void* mapped{};
    };

    struct Device {
        vk::raii::Context context;
        vk::raii::Instance instance{nullptr};
        vk::raii::PhysicalDevice physical{nullptr};
        vk::raii::Device device{nullptr};
        std::uint32_t queue_family{};
        vk::raii::Queue queue{nullptr};
        vk::raii::CommandPool commands{nullptr};
        float timestamp_period{};
        std::uint64_t timestamp_mask{};

        Device(bool presentation, std::optional<int> cuda_device);
        Device(const Device&)            = delete;
        Device& operator=(const Device&) = delete;
        Texture create_texture(vk::Extent3D extent, vk::Format format, vk::ImageUsageFlags usage, vk::ImageType image_type, bool shared = false, unsigned int layers = 1) const;
        UploadBuffer create_upload_buffer(vk::DeviceSize bytes) const;
    };
}
