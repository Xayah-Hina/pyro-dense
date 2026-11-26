/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

export module editor.headless;
import std;
export namespace editor {
    inline constexpr std::string_view default_batch_output_directory = "frames";
    inline constexpr unsigned int default_batch_width                = 1280;
    inline constexpr unsigned int default_batch_height               = 720;
    inline constexpr unsigned int default_batch_start_frame          = 0;
    inline constexpr unsigned int default_batch_end_frame            = 0;
    inline constexpr unsigned int default_batch_frame_step           = 1;
    inline constexpr bool default_batch_linear_output                = false;

    inline constexpr unsigned int default_simulation_steps = 1200;

    struct Headless {
        std::filesystem::path scene;
        std::filesystem::path output{default_batch_output_directory};
        unsigned int width{default_batch_width};
        unsigned int height{default_batch_height};
        unsigned int start_frame{default_batch_start_frame};
        unsigned int end_frame{default_batch_end_frame};
        unsigned int frame_step{default_batch_frame_step};
        std::string camera;
        bool linear_output{default_batch_linear_output};

        void render_frames() const;
        void simulate_fields(unsigned int frames, const std::filesystem::path& field_output) const;
    };
}
