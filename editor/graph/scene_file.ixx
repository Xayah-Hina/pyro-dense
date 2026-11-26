/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

module;
#include "graph.hpp"
export module editor.scene_file;
import std;

export namespace node {
    struct SceneFile {
        static void save(const Graph& graph, const std::filesystem::path& path);
        static Graph load(const std::filesystem::path& path);
    };
}
