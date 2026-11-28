/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include <scene/scene.hpp>
#include "appearance.hpp"
#include "shared_volume.hpp"
export module render.renderer;
import std;
import vulkan;
export import render.device;

export namespace render {
    struct FrameView {
        std::span<const std::byte> emission_shapes;
        std::span<const std::byte> collision_shapes;
        std::span<const std::byte> particles;
        float time{};
        int frame{};
    };

    // The color image is reused with its frame slot. HDR is shared by successive draws.
    struct RenderedFrame {
        unsigned int index;
        vk::Image color;
        vk::Image hdr;
    };

    struct Renderer {
        Appearance appearance;
        vk::Extent2D extent;
        double total_gpu_ms{};
        std::array<std::uint64_t, 2> last_use{};

        Renderer(Device& gpu, unsigned int width, unsigned int height, const scene::Domain& scene, Appearance appearance);
        Renderer(const Renderer&)            = delete;
        Renderer& operator=(const Renderer&) = delete;
        SharedVolume export_volume() const;
        void collect();
        void wait();
        void resize(unsigned int width, unsigned int height);
        unsigned int next_frame_index() const { return static_cast<unsigned int>(render_serial % frames.size()); }
        RenderedFrame draw_frame(const FrameView& scene, const scene::Domain& domain, unsigned int volume_slot, std::uint64_t publication, const std::array<float, 4>& viewport);

    private:
        struct VolumeTargets {
            Texture density;
            Texture base_density;
            Texture particle_light;
        };
        struct Frame {
            vk::raii::QueryPool timestamps{nullptr};
            vk::raii::CommandBuffer commands{nullptr};
            vk::raii::Fence fence{nullptr};
            UploadBuffer upload;
            std::size_t upload_bytes{4 * 1024 * 1024};
            vk::DeviceSize cursor{};
            std::array<vk::DescriptorBufferInfo, 4> scene_buffers;
            vk::DescriptorBufferInfo scene_parameters;
            Texture color;
            bool in_flight{};
            static constexpr vk::DeviceSize aligned_offset(vk::DeviceSize bytes) { return (bytes + 255) & ~vk::DeviceSize{255}; }
        };

        Device& gpu;
        vk::raii::Sampler sampler{nullptr};
        vk::raii::Sampler border_sampler{nullptr};
        vk::raii::Semaphore ready{nullptr};
        vk::raii::Semaphore consumed{nullptr};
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
        std::optional<decltype(Appearance::gradients)> uploaded_gradients;
        Texture palette;
        Texture opaque;
        vk::Extent3D volume_size;
        float voxel_size;
        float upscale;
        vk::raii::DescriptorSetLayout composite_descriptors{nullptr};
        vk::raii::PipelineLayout composite_layout{nullptr};
        vk::raii::Pipeline composite_pipeline{nullptr};
        std::array<VolumeTargets, 2> volumes;
        std::array<Frame, 2> frames;
        vk::Extent3D lighting_size;
        unsigned int lighting_stride;
        bool sky_palette_ready{};
        bool shared_particle_light{};
        std::array<float, 3> minimum{};
        std::uint64_t render_serial{};

        struct PassParameters;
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
        std::array<ComputePass, static_cast<std::size_t>(Stage::count)> passes;

        void set_domain(const scene::Domain& scene);
        static vk::raii::ShaderModule load_shader(const vk::raii::Device& device, const std::filesystem::path& source);
        void dispatch(Frame& frame, Stage stage, std::initializer_list<ImageBinding> images, std::span<const std::byte> parameters, vk::Extent3D groups);
    };
}
