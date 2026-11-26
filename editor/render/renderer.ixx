/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "shared_volume.cuh"
#include <graph.cuh>
export module render.renderer;
import std;
import vulkan;
namespace render {
    inline constexpr bool default_renderer_presentation = false;
    inline constexpr float default_parameter_upscale    = 1.f;
}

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
    struct Camera {
        std::array<double, 4> eye;
        std::array<float, 4> forward;
        std::array<float, 4> right;
        std::array<float, 4> up;
        static Camera from_scene(const node::Appearance& pose, const node::Domain& domain, const std::array<float, 4>& viewport, float& distance);

    private:
        Camera(const std::array<double, 4>& eye, const std::array<float, 4>& forward, const std::array<float, 4>& right, const std::array<float, 4>& up);
    };
    struct Volume {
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
    struct Renderer {
        vk::raii::Context context;
        vk::raii::Instance instance{nullptr};
        vk::raii::PhysicalDevice physical{nullptr};
        vk::raii::Device device{nullptr};
        std::uint32_t queue_family{};
        vk::raii::Queue queue{nullptr};
        vk::raii::CommandPool commands{nullptr};
        vk::raii::Sampler sampler{nullptr};
        vk::raii::Sampler border_sampler{nullptr};
        vk::raii::Semaphore ready{nullptr};
        vk::raii::Semaphore consumed{nullptr};
        std::array<ComputePass, static_cast<std::size_t>(Stage::count)> passes;
        Texture hdr;
        Texture background;
        std::array<Texture, 2> post;
        std::array<Texture, 2> depth;
        std::array<std::array<Texture, 2>, 6> bloom;
        std::array<std::array<Texture, 2>, 4> mips;
        Texture lighting;
        Texture lighting_scratch;
        Texture empty_particle_light;
        Texture occupancy;
        Texture scattering_density;
        Texture gradients;
        Texture palette;
        Texture opaque;
        vk::Extent3D volume_size;
        float voxel_size;
        float upscale;
        vk::raii::DescriptorSetLayout composite_descriptors{nullptr};
        vk::raii::PipelineLayout composite_layout{nullptr};
        vk::raii::Pipeline composite_pipeline{nullptr};
        std::array<Volume, 2> volumes;
        std::array<Frame, 2> frames;
        vk::Extent2D extent;
        vk::Extent3D lighting_size;
        unsigned int lighting_stride;
        bool sky_palette_ready{};
        bool shared_particle_light{};
        std::array<float, 3> minimum{};
        std::uint64_t render_serial{};
        std::uint64_t completed_frames{};
        double total_gpu_ms{};
        float timestamp_period{};
        std::uint64_t timestamp_mask{};
        std::array<std::uint64_t, 2> last_use{};
        Renderer(unsigned int width, unsigned int height, const std::array<unsigned char, 16>& device_uuid, const node::Domain& scene, bool particle_input, bool presentation = default_renderer_presentation);
        Renderer(const Renderer&)            = delete;
        Renderer& operator=(const Renderer&) = delete;
        void set_domain(const node::Domain& scene, bool particle_input);
        SharedVolume export_volume() const;
        void collect();
        void wait();
        void resize(unsigned int width, unsigned int height);
        void dispatch(Frame& frame, Stage stage, std::initializer_list<ImageBinding> images, std::span<const std::byte> parameters, vk::Extent3D groups);
        unsigned int draw(const Camera& camera, unsigned int volume_slot, std::uint64_t publication, const node::Appearance& appearance);

    private:
        static void prepare_parameters(auto& p, const node::Appearance& appearance, const node::ShadingSettings& material, const Camera& camera, const std::array<float, 3>& minimum, vk::Extent3D dimensions, vk::Extent2D resolution, float voxel_size, float upscale = default_parameter_upscale);
    };
}
