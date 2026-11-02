export module editor.viewport;
import std;
import vulkan;
import render.renderer;
export namespace editor {
    struct SwapImage {
        vk::Image image;
        vk::raii::ImageView view{nullptr};
        vk::raii::Semaphore finished{nullptr};
        vk::raii::Fence done{nullptr};
        bool pending{};
    };
    struct PresentFrame {
        vk::raii::CommandBuffer commands{nullptr};
        vk::raii::Fence fence{nullptr};
        vk::raii::Semaphore acquired{nullptr};
        bool in_flight{};
    };
    struct Viewport {
        render::Renderer& renderer;
        vk::raii::SurfaceKHR surface{nullptr};
        vk::raii::SwapchainKHR swapchain{nullptr};
        std::vector<SwapImage> images;
        std::array<PresentFrame, 2> frames;
        bool resize_requested{};

        Viewport(render::Renderer& renderer, void* window, unsigned int width, unsigned int height);
        Viewport(const Viewport&) = delete;
        Viewport& operator=(const Viewport&) = delete;
        ~Viewport();
        void wait();
        void resize(unsigned int width, unsigned int height);
        void present(unsigned int frame_index);
    };
}
