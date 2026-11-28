/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

export module editor.presentation;
import std;
import vulkan;
import render.device;
import editor.window;

export namespace editor {
    struct Presentation {
        vk::Extent2D extent;
        bool resize_requested{};

        Presentation(render::Device& gpu, const Window& window);
        Presentation(const Presentation&)            = delete;
        Presentation& operator=(const Presentation&) = delete;
        ~Presentation();
        void wait_for_frame(unsigned int index);
        void resize(unsigned int width, unsigned int height);
        void present(unsigned int index, vk::Image source);

    private:
        struct SwapImage {
            vk::Image image;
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

        render::Device& gpu;
        vk::raii::SurfaceKHR surface{nullptr};
        vk::raii::SwapchainKHR swapchain{nullptr};
        std::vector<SwapImage> images;
        std::array<PresentFrame, 2> frames;

        void wait();
    };
}
