/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

export module editor.presentation;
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
    struct Presentation {
        render::Renderer& renderer;
        vk::raii::SurfaceKHR surface{nullptr};
        vk::raii::SwapchainKHR swapchain{nullptr};
        std::vector<SwapImage> images;
        bool resize_requested{};
        Presentation(render::Renderer& renderer, void* window, unsigned int width, unsigned int height);
        Presentation(const Presentation&)            = delete;
        Presentation& operator=(const Presentation&) = delete;
        ~Presentation();
        void wait_for_frame(unsigned int index);
        void wait();
        void resize(unsigned int width, unsigned int height);
        void present(std::optional<unsigned int> frame_index);

    private:
        std::array<PresentFrame, 2> frames;
    };
}
