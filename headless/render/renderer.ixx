/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module;
#include "playback/domain.hpp"
#include "scene.hpp"
#include "shared_volume.hpp"
export module render.renderer;
import std;
import vulkan;
export import render.targets;

export namespace render {
    struct Renderer {
        Appearance appearance;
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
        Renderer(unsigned int width, unsigned int height, const std::array<unsigned char, 16>& device_uuid, const headless::Domain& scene, Appearance appearance, bool presentation = false);
        Renderer(const Renderer&)            = delete;
        Renderer& operator=(const Renderer&) = delete;
        void set_domain(const headless::Domain& scene);
        SharedVolume export_volume() const;
        void collect();
        void wait();
        void resize(unsigned int width, unsigned int height);
        unsigned int next_frame_index() const { return static_cast<unsigned int>(render_serial % frames.size()); }
        unsigned int draw_frame(const FrameView& scene, const headless::Domain& domain, unsigned int volume_slot, std::uint64_t publication, const std::array<float, 4>& viewport, float& distance);

    private:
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

        struct Camera {
            std::array<double, 4> eye;
            std::array<float, 4> forward;
            std::array<float, 4> right;
            std::array<float, 4> up;
            Camera(const Appearance& pose, const headless::Domain& domain, const std::array<float, 4>& viewport, float& distance);
        };

        static vk::raii::ShaderModule load_shader(const vk::raii::Device& device, const std::filesystem::path& source);
        void dispatch(Frame& frame, Stage stage, std::initializer_list<ImageBinding> images, std::span<const std::byte> parameters, vk::Extent3D groups);
        void prepare_parameters(auto& p, const Camera& camera, int frame_number, vk::Extent3D dimensions, float grid_upscale = 1.f) const;
    };
}
