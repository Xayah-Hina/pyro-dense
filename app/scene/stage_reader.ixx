/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include "scene.hpp"
#include <pxr/usd/usdGeom/xformCache.h>
export module scene.stage_reader;
import std;
import scene.document;

export namespace scene {
    struct StageReader {
        explicit StageReader(const Document& document);
        void set_time(double seconds);
        bool simulation_animated{};
        std::optional<Scene> read_simulation();
        const RenderSettings& read_render_settings();

    private:
        mutable bool varying{};
        bool render_animated{};
        std::optional<RenderSettings> render_settings;
        pxr::UsdTimeCode render_time;
        pxr::UsdPrim domain_prim;
        std::vector<pxr::UsdPrim> simulation_objects, lights;
        std::map<pxr::SdfPath, std::shared_ptr<MeshTopology>> meshes;
        pxr::UsdStageRefPtr stage;
        pxr::UsdTimeCode time;
        pxr::GfMatrix4d basis;
        pxr::UsdGeomXformCache transforms;

        pxr::GfMatrix4d world_transform(const pxr::UsdPrim& prim);
        std::vector<pxr::UsdPrim> targets(const pxr::UsdPrim& prim, const char* name) const;
        template <typename T> T value(const pxr::UsdAttribute& attribute) const;
        template <typename T> T static_value(const pxr::UsdAttribute& attribute) const;
        template <typename T> T setting(const pxr::UsdPrim& prim, const char* name, T initial) const;
        EmissionChannel read_channel(const pxr::UsdPrim& prim, const char* name) const;
        Shape read_shape(const pxr::UsdPrim& prim);
    };
}
