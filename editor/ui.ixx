module;
#include <imgui.h>
export module editor.ui;
import editor.renderer;
export namespace editor {
    struct Ui {
        ImGuiContext* context{};
        ImFont* body{};
        ImFont* title{};
        float dpi{1};
        Ui(Renderer& renderer, void* window, float scale);
        Ui(const Ui&)            = delete;
        Ui& operator=(const Ui&) = delete;
        ~Ui();
        void draw(float scale, bool paused, double simulation_ms, double render_ms, double fps);
    };
}
