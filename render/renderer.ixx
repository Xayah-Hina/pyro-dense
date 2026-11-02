module;
#include <graph.cuh>
export module render.renderer;
import std;
import vulkan;
export namespace render {
    struct Texture {
        vk::raii::DeviceMemory memory{nullptr};
        vk::raii::Image image{nullptr};
        vk::raii::ImageView view{nullptr};
        Texture() = default;
        Texture(const vk::raii::Device& device, const vk::raii::PhysicalDevice& physical, vk::Extent3D extent, vk::Format format, vk::ImageUsageFlags usage, vk::ImageType image_type, bool shared = false);
    };
    struct ComputePass {
        vk::raii::DescriptorSetLayout descriptors{nullptr};
        vk::raii::PipelineLayout layout{nullptr};
        vk::raii::Pipeline pipeline{nullptr};
        ComputePass() = default;
        ComputePass(const vk::raii::Device& device, const std::filesystem::path& source, std::initializer_list<vk::DescriptorSetLayoutBinding> bindings, unsigned int constant_bytes);
    };
    struct Camera {
        std::array<float, 4> eye{};
        std::array<float, 4> forward{};
        std::array<float, 4> right{};
        std::array<float, 4> up{};
    };
    Camera make_camera(const node::Appearance& pose, const node::Domain& domain, const std::array<float, 4>& viewport, float& distance);
    struct Domain {
        std::array<float, 4> minimum{};
        std::array<float, 3> size{};
        std::uint32_t colored_smoke{};
    };
    struct Lighting {
        Domain domain;
        std::array<float, 4> sun;
        std::array<float, 4> optics;
    };
    struct View {
        Camera camera;
        Domain domain;
        std::array<float, 4> optics;
        std::array<float, 4> background;
    };
    struct Volume {
        Texture density;
        Texture lighting;
        std::uint64_t lighting_version{};
    };
    struct Frame {
        vk::raii::QueryPool timestamps{nullptr};
        vk::raii::CommandBuffer commands{nullptr};
        vk::raii::Fence fence{nullptr};
        Texture hdr;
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
        vk::raii::Semaphore ready{nullptr};
        vk::raii::Semaphore consumed{nullptr};
        ComputePass lighting_pass;
        ComputePass volume_pass;
        vk::raii::DescriptorSetLayout composite_descriptors{nullptr};
        vk::raii::PipelineLayout composite_layout{nullptr};
        vk::raii::Pipeline composite_pipeline{nullptr};
        std::array<Volume, 2> volumes;
        std::array<Frame, 2> frames;
        vk::Extent2D extent;
        vk::Extent3D lighting_size;
        Domain domain;
        std::array<float, 4> light_direction{};
        std::array<float, 4> light_optics{};
        std::uint64_t render_serial{};
        std::uint64_t completed_frames{};
        double total_gpu_ms{};
        float timestamp_period{};
        std::uint64_t timestamp_mask{};
        std::array<std::uint64_t, 2> last_use{};

        Renderer(unsigned int width, unsigned int height, const std::array<unsigned char, 16>& device_uuid, const node::Domain& scene, bool presentation = false);
        Renderer(const Renderer&)            = delete;
        Renderer& operator=(const Renderer&) = delete;
        void set_domain(const node::Domain& scene);
        void collect();
        void wait();
        void resize(unsigned int width, unsigned int height);
        unsigned int draw(const Camera& camera, unsigned int volume_slot, std::uint64_t publication, const node::Appearance& appearance);
    };
}
