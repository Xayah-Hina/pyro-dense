/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

export module editor;
import std;
export namespace editor {
    struct BatchOptions {
        std::filesystem::path scene;
        std::filesystem::path output{"frames"};
        unsigned int width{1280};
        unsigned int height{720};
        unsigned int start_frame{};
        unsigned int end_frame{};
        unsigned int frame_step{1};
        std::string camera;
        bool linear_output{};
    };
    struct Application {
        static void run_interactive(const std::filesystem::path& scene);
        static void run_batch(const BatchOptions& options);
    };
}
