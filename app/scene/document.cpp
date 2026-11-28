/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

module;
#include "scene.hpp"
#include <pxr/usd/usd/stage.h>
#include <pxr/usd/usdGeom/points.h>
#include <pxr/usd/usdGeom/metrics.h>
#include <pxr/usd/ar/packageUtils.h>
#include <pxr/usd/ar/resolver.h>
#include <pxr/usd/ar/resolverContextBinder.h>
#include <pxr/usd/sdf/layerUtils.h>
#include <pxr/usd/usdUtils/dependencies.h>
#include <Windows.h>
#include <pxr/usd/sdf/changeBlock.h>
#include <pxr/usd/sdf/payload.h>
#include <pxr/usd/sdf/reference.h>
#include <pxr/usd/sdf/variableExpression.h>
module scene.document;
import std;

namespace scene {
    static std::string usd_path(const std::filesystem::path& path) {
        auto bytes = path.generic_u8string();
        return {bytes.begin(), bytes.end()};
    }

    Document Document::open(const std::filesystem::path& path) {
        auto identifier = usd_path(std::filesystem::absolute(path));
        auto stage      = pxr::UsdStage::Open(identifier);
        if (!stage) throw std::runtime_error("Cannot open USD stage: " + identifier);
        return {std::move(stage)};
    }

    void Document::save() const {
        auto root = stage->GetRootLayer();
        if (!root->Save()) throw std::runtime_error("Cannot save USD layer: " + root->GetIdentifier());
    }

    void Document::save_as(const std::filesystem::path& path) {
        const auto destination = std::filesystem::absolute(path).lexically_normal();
        const auto identifier  = usd_path(destination);
        const auto root        = stage->GetRootLayer();
        const auto from_usd    = [](const std::string& name) { return std::filesystem::path(std::u8string(name.begin(), name.end())); };
        const bool destination_exists = std::filesystem::exists(destination);
        const auto target = std::filesystem::weakly_canonical(destination);
        auto matches_target = [&](const std::filesystem::path& candidate) {
            if (candidate.empty()) return false;
            if (destination_exists) return std::filesystem::exists(candidate) && std::filesystem::equivalent(candidate, destination);
            const auto normalized = std::filesystem::weakly_canonical(candidate);
            return CompareStringOrdinal(normalized.c_str(), -1, target.c_str(), -1, TRUE) == CSTR_EQUAL;
        };
        const auto source = from_usd(root->GetRealPath());
        if (matches_target(source)) {
            save();
            return;
        }

        // ============================================================================
        // Protect Composed Layers and Authored Dependencies Before Export
        // ============================================================================
        pxr::ArResolverContextBinder context(stage->GetPathResolverContext());
        auto protect = [&](const std::string& asset) {
            if (matches_target(from_usd(pxr::ArSplitPackageRelativePathOuter(asset).first))) throw std::runtime_error("Destination is a dependency of this stage: " + identifier);
        };
        for (const auto& layer : stage->GetUsedLayers()) protect(layer->GetRealPath());
        auto inspect = [&](const pxr::SdfLayerHandle& owner, const pxr::UsdUtilsDependencyInfo& entry) {
            auto inspect_path = [&](const std::string& authored) {
                if (authored.empty()) return;
                const auto anchored = pxr::SdfComputeAssetPathRelativeToLayer(owner, authored);
                const auto outer = pxr::ArSplitPackageRelativePathOuter(pxr::SdfLayer::SplitIdentifier(anchored).first).first;
                auto resolved = pxr::ArGetResolver().Resolve(outer);
                if (!resolved.empty()) protect(resolved.GetPathString());
                else if (matches_target(from_usd(owner->GetRealPath()).parent_path() / from_usd(outer))) throw std::runtime_error("Destination is an unresolved dependency of this stage: " + identifier);
            };
            inspect_path(entry.GetAssetPath());
            for (const auto& asset : entry.GetDependencies()) inspect_path(asset);
            return entry;
        };
        if (!pxr::UsdUtilsComputeAllDependencies(pxr::SdfAssetPath(root->GetIdentifier()), nullptr, nullptr, nullptr, inspect)) throw std::runtime_error("Cannot enumerate dependencies of " + root->GetIdentifier());

        // ============================================================================
        // Export the Root Layer and Refresh Cached Destination Layers
        // ============================================================================
        std::vector<pxr::SdfLayerRefPtr> cached;
        for (const auto& layer : pxr::SdfLayer::GetLoadedLayers()) {
            if (!matches_target(from_usd(layer->GetRealPath()))) continue;
            if (layer->IsDirty()) throw std::runtime_error("Destination layer has unsaved edits: " + identifier);
            cached.emplace_back(layer);
        }
        pxr::SdfLayerRefPtr output = root;
        if (!root->IsAnonymous() && source.parent_path() != destination.parent_path()) output = relocate_layer(destination.parent_path());
        if (!output->Export(identifier)) throw std::runtime_error("Cannot write USD layer: " + identifier);
        for (const auto& layer : cached) {
            if (!layer->Reload(true)) throw std::runtime_error("Cannot reload saved layer: " + identifier);
        }
        *this = open(destination);
    }

    void Document::write_points(const std::filesystem::path& path, std::span<const ParticlePoint> particles) {
        pxr::VtVec3fArray points(particles.size()), velocities(particles.size());
        pxr::VtFloatArray widths(particles.size());
        pxr::VtInt64Array ids(particles.size());
        for (std::size_t i = 0; i < particles.size(); ++i) {
            const auto& particle = particles[i];
            points[i] = pxr::GfVec3f(particle.position.data());
            velocities[i] = pxr::GfVec3f(particle.velocity.data());
            widths[i] = particle.width;
            ids[i] = particle.id;
        }

        // ============================================================================
        // Publish the World-Space Points Snapshot
        // ============================================================================
        auto snapshot = pxr::UsdStage::CreateInMemory();
        auto cloud = pxr::UsdGeomPoints::Define(snapshot, pxr::SdfPath("/Particles"));
        snapshot->SetDefaultPrim(cloud.GetPrim());
        pxr::UsdGeomSetStageUpAxis(snapshot, pxr::UsdGeomTokens->z);
        pxr::UsdGeomSetStageMetersPerUnit(snapshot, 1.0);
        cloud.CreatePointsAttr().Set(points);
        cloud.CreateVelocitiesAttr().Set(velocities);
        cloud.CreateIdsAttr().Set(ids);
        cloud.CreateWidthsAttr().Set(widths);
        cloud.SetWidthsInterpolation(pxr::UsdGeomTokens->vertex);
        pxr::VtVec3fArray extent;
        if (!particles.empty() && cloud.ComputeExtent(points, widths, &extent)) cloud.CreateExtentAttr().Set(extent);
        if (!snapshot->GetRootLayer()->Export(usd_path(path))) throw std::runtime_error("Cannot export particle snapshot: " + usd_path(path));
    }

    pxr::SdfLayerRefPtr Document::relocate_layer(const std::filesystem::path& destination_directory) const {
        const auto source = stage->GetRootLayer();
        auto output = pxr::SdfLayer::CreateAnonymous("copy.usda");
        output->TransferContent(source);
        auto from_utf8 = [](const std::string& s) { return std::filesystem::path(std::u8string(s.begin(), s.end())); };
        const auto directory = from_utf8(source->GetRealPath()).parent_path();
        auto rebase          = [&](const std::string& authored) -> std::string {
            if (authored.empty()) return authored;
            if (pxr::SdfVariableExpression::IsExpression(authored)) {
                // ============================================================================
                // Preserve Asset Expressions Without Baking Their Current Value
                // ============================================================================
                if (authored.size() > 3 && (authored[1] == '"' || authored[1] == '\'')) {
                    auto literal = authored.substr(2, authored.find_first_of("$`\\\"'", 2) - 2);
                    if (from_utf8(literal).is_absolute() || literal.contains("://")) return authored;
                    if (literal.contains('/')) {
                        auto prefix            = directory.lexically_relative(destination_directory);
                        auto base              = usd_path(prefix.empty() ? directory : prefix);
                        std::string expression = authored.substr(0, 2);
                        for (const char ch : base) {
                            if (ch == '`' || ch == '$' || ch == '\\' || ch == authored[1]) expression += '\\';
                            expression += ch;
                        }
                        return expression + "/" + authored.substr(2);
                    }
                }
                throw std::runtime_error("Cannot relocate a dynamic asset expression with an unspecified anchor: " + authored);
            }
            std::string asset;
            pxr::SdfLayer::FileFormatArguments arguments;
            pxr::SdfLayer::SplitIdentifier(authored, &asset, &arguments);
            auto [outer, inner] = pxr::ArSplitPackageRelativePathOuter(asset);
            if (outer.find(':') < outer.find_first_of("/\\") || from_utf8(outer).is_absolute()) return authored;
            auto anchor = from_utf8(pxr::SdfComputeAssetPathRelativeToLayer(source, outer));
            if (anchor.is_relative()) {
                auto resolved = pxr::ArGetResolver().Resolve(outer);
                anchor = resolved.empty() ? directory / from_utf8(outer) : from_utf8(resolved.GetPathString());
            }
            auto relative = anchor.lexically_normal().lexically_relative(destination_directory);
            auto result   = usd_path(relative.empty() ? anchor : relative);
            if (!relative.empty() && *relative.begin() != "..") result = "./" + result;
            if (!inner.empty()) result = pxr::ArJoinPackageRelativePath(result, inner);
            return pxr::SdfLayer::CreateIdentifier(result, arguments);
        };

        // ============================================================================
        // Relocate Sublayers With Their Original Time Offsets
        // ============================================================================
        pxr::SdfChangeBlock change;
        std::vector<std::string> sublayers;
        for (const auto& path : source->GetSubLayerPaths()) sublayers.push_back(rebase(path));
        if (sublayers != source->GetSubLayerPaths()) {
            output->SetSubLayerPaths(sublayers);
            const auto offsets = source->GetSubLayerOffsets();
            for (size_t i = 0; i < offsets.size(); ++i) output->SetSubLayerOffset(offsets[i], static_cast<int>(i));
        }

        // ============================================================================
        // Rewrite Authored Asset Fields Across Specs, Variants and Time Samples
        // ============================================================================
        auto rewrite = [&](this const auto& self, pxr::VtValue& field, bool clip_dictionary) -> void {
            if (field.IsHolding<pxr::SdfAssetPath>()) {
                field = pxr::SdfAssetPath(rebase(field.UncheckedGet<pxr::SdfAssetPath>().GetAuthoredPath()));
            } else if (field.IsHolding<pxr::VtArray<pxr::SdfAssetPath>>()) {
                field.UncheckedMutate<pxr::VtArray<pxr::SdfAssetPath>>([&](auto& array) {
                    for (auto& path : array) path = pxr::SdfAssetPath(rebase(path.GetAuthoredPath()));
                });
            } else if (field.IsHolding<pxr::VtDictionary>()) {
                field.UncheckedMutate<pxr::VtDictionary>([&](auto& dict) {
                    for (auto& [key, value] : dict) {
                        if (clip_dictionary && key == "templateAssetPath" && value.template IsHolding<std::string>()) value = rebase(value.template UncheckedGet<std::string>());
                        else self(value, clip_dictionary);
                    }
                });
            } else if (field.IsHolding<pxr::SdfTimeSampleMap>()) {
                field.UncheckedMutate<pxr::SdfTimeSampleMap>([&](auto& samples) {
                    for (auto& [time, value] : samples) self(value, false);
                });
            } else {
                auto rewrite_arcs = [&](auto& ops) {
                    ops.ModifyOperations([&](auto arc) -> std::optional<decltype(arc)> {
                        arc.SetAssetPath(rebase(arc.GetAssetPath()));
                        if constexpr (requires { arc.GetCustomData(); }) {
                            pxr::VtValue data(arc.GetCustomData());
                            self(data, false);
                            arc.SetCustomData(data.UncheckedGet<pxr::VtDictionary>());
                        }
                        return arc;
                    });
                };
                if (field.IsHolding<pxr::SdfReferenceListOp>()) field.UncheckedMutate<pxr::SdfReferenceListOp>(rewrite_arcs);
                else if (field.IsHolding<pxr::SdfPayloadListOp>()) field.UncheckedMutate<pxr::SdfPayloadListOp>(rewrite_arcs);
            }
        };
        source->Traverse(pxr::SdfPath::AbsoluteRootPath(), [&](const pxr::SdfPath& path) {
            for (const auto& key : source->ListFields(path)) {
                if (key == pxr::SdfFieldKeys->TimeSamples) {
                    const auto type = source->GetFieldAs<pxr::TfToken>(path, pxr::SdfFieldKeys->TypeName);
                    if (type != pxr::SdfValueTypeNames->Asset.GetAsToken() && type != pxr::SdfValueTypeNames->AssetArray.GetAsToken()) continue;
                }
                const auto& type = source->GetFieldTypeid(path, key);
                if (type != typeid(pxr::SdfAssetPath) && type != typeid(pxr::VtArray<pxr::SdfAssetPath>) && type != typeid(pxr::VtDictionary) && type != typeid(pxr::SdfTimeSampleMap) && type != typeid(pxr::SdfReferenceListOp) && type != typeid(pxr::SdfPayloadListOp)) continue;
                auto previous = source->GetField(path, key);
                auto next     = previous;
                rewrite(next, key == pxr::TfToken("clips"));
                if (next != previous) output->SetField(path, key, next);
            }
        });
        return output;
    }
}
