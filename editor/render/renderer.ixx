/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "runtime/domain.hpp"
#include "scene.hpp"
#include "shared_volume.cuh"
export module render.renderer;
import std;
import vulkan;
export import render.targets;
namespace render {
    inline constexpr bool default_renderer_presentation = false;
    inline constexpr float default_parameter_upscale    = 1.f;
}

export namespace render {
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
        Renderer(unsigned int width, unsigned int height, const std::array<unsigned char, 16>& device_uuid, const editor::Domain& scene, bool particle_input, bool presentation = default_renderer_presentation);
        Renderer(const Renderer&)            = delete;
        Renderer& operator=(const Renderer&) = delete;
        void set_domain(const editor::Domain& scene, bool particle_input);
        SharedVolume export_volume() const;
        void collect();
        void wait();
        void resize(unsigned int width, unsigned int height);
        void dispatch(Frame& frame, Stage stage, std::initializer_list<ImageBinding> images, std::span<const std::byte> parameters, vk::Extent3D groups);
        unsigned int draw_frame(editor::Runtime& runtime, Interop& interop, const std::array<float, 4>& viewport, float& distance);

    private:
        struct Camera {
            std::array<double, 4> eye;
            std::array<float, 4> forward;
            std::array<float, 4> right;
            std::array<float, 4> up;
            Camera(const Appearance& pose, const editor::Domain& domain, const std::array<float, 4>& viewport, float& distance);
        };

        static void prepare_parameters(auto& p, const FrameView& scene, const ShadingSettings& material, const Camera& camera, const std::array<float, 3>& minimum, vk::Extent3D dimensions, vk::Extent2D resolution, float voxel_size, float upscale = default_parameter_upscale);
    };
}
