/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

export module editor.workspace;
import std;
import headless.session;
import editor.document;
import editor.presentation;
import editor.ui;
import editor.window;

export namespace editor {
    struct Workspace {
        Workspace();
        Workspace(const Workspace&)            = delete;
        Workspace& operator=(const Workspace&) = delete;
        ~Workspace();
        void run(const std::filesystem::path& scene);

    private:
        Window window;
        Document project;
        std::optional<headless::Session> session;
        std::optional<Presentation> viewport;
        std::optional<Ui> ui;
        std::string graph_error;
        bool rebuild_pending{};
        float lens{.325f};
    };
}
