#ifndef PYRO_NODE_ASSET_CUH
#define PYRO_NODE_ASSET_CUH
#include "graph.cuh"
#include <filesystem>
#include <geometry.cuh>
namespace node {
    struct GeometryMesh {
        std::string name;
        std::vector<pyro::MeshVertex> vertices;
        bool skinned{};
        bool deforming{};
        std::array<float, 16> rest;
    };
    struct GeometryPose {
        float4 position;
        float4 rotation;
        float4 scale;
    };
    struct GeometryBone {
        std::string name;
        std::array<float, 16> inverse_bind;
        std::array<float, 16> rest;
    };
    struct GeometryTrack {
        std::vector<GeometryPose> transforms;
        std::vector<std::vector<pyro::MeshVertex>> vertices;
    };
    struct GeometryAnimation {
        std::string name;
        float frame_rate{};
        float duration{};
        std::size_t frame_count{};
        std::vector<GeometryTrack> meshes;
        std::vector<std::array<float, 16>> bones;
        std::vector<std::array<float, 16>> skinning;
    };
    struct AnimationSample {
        std::size_t first{};
        std::size_t second{};
        float weight{};
    };
    struct GeometryAsset {
        std::vector<GeometryMesh> meshes;
        std::vector<GeometryBone> bones;
        std::vector<GeometryAnimation> animations;
        explicit GeometryAsset(const std::filesystem::path& path);
    };
    AnimationSample sample_animation(const GeometryAnimation& animation, const Node& item, std::span<const Value> values, double time);
    std::array<float, 16> sample_asset_transform(const GeometryAsset& asset, const Node& item, std::span<const Value> values, std::size_t control, double time);
    void load_vector_field(Graph& graph, std::uint64_t id, const std::filesystem::path& path);
    void load_geometry(Graph& graph, std::uint64_t id, const std::filesystem::path& path);
}
#endif
