/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include "scene.hpp"
#include <pxr/usd/usd/stage.h>
export module scene.document;
import std;

export namespace scene {
    struct Document {
        pxr::UsdStageRefPtr stage;

        static Document open(const std::filesystem::path& path);
        void save() const;
        void save_as(const std::filesystem::path& path);
        static void write_points(const std::filesystem::path& path, std::span<const ParticlePoint> particles);

    private:
        pxr::SdfLayerRefPtr relocate_layer(const std::filesystem::path& destination_directory) const;
    };
}
