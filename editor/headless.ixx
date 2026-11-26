/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

export module editor.headless;
import std;
export namespace editor {
    struct Headless {
        std::filesystem::path scene;
        std::filesystem::path output{"frames"};
        unsigned int width{1280};
        unsigned int height{720};
        unsigned int start_frame{};
        unsigned int end_frame{};
        unsigned int frame_step{1};
        std::string camera;
        bool linear_output{};

        void render_frames() const;
        void simulate_fields(unsigned int frames, const std::filesystem::path& field_output) const;
    };
}
