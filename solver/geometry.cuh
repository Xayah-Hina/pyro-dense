#ifndef PYRO_GEOMETRY_CUH
#define PYRO_GEOMETRY_CUH
#include "grid.cuh"
#include <cuda/std/array>
#include <cuda/std/span>
namespace pyro {
    struct alignas(16) MeshVertex {
        float4 position;
        float4 normal;
        float4 color;
        float4 bone_weights;
        uint4 bone_indices;
    };
    struct alignas(16) TransformedVertex {
        float4 position;
        float4 velocity;
        float4 mask;
        float4 color;
    };
    struct MeshTransform {
        ::cuda::std::array<float4, 4> current;
        ::cuda::std::array<float4, 4> previous;
        ::cuda::std::array<float4, 4> normal;
        ::cuda::std::array<float4, 4> color_weights;
        ::cuda::std::array<float4, 4> references;
        float4 color_mask;
        float4 mesh_mask;
        float voxel_scale;
        unsigned int current_offset{};
        unsigned int previous_offset{};
        bool skinned{};
    };
    struct Geometry {
        ::cuda::buffer<MeshVertex, ::cuda::mr::device_accessible> vertices;
        ::cuda::buffer<TransformedVertex, ::cuda::mr::device_accessible> transformed;
        ::cuda::buffer<::cuda::std::array<float4, 4>, ::cuda::mr::device_accessible> current_bones;
        ::cuda::buffer<::cuda::std::array<float4, 4>, ::cuda::mr::device_accessible> previous_bones;
        ::cuda::buffer<float4, ::cuda::mr::device_accessible> bone_masks;
        int3 size;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> seed_storage;
        ::cuda::buffer<unsigned short, ::cuda::mr::device_accessible> candidate_storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> triangle_storage;
        ::cuda::buffer<uint4, ::cuda::mr::device_accessible> mask_storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> bounds_storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> collision_storage;
        Field<Format::half4> velocity_distance;
        Field<Format::unorm4> mask;
        FieldStorage distance_storage;
        FieldStorage surface_mask_storage;
        FieldStorage expanded_mask_storage;

        Geometry(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream, ::cuda::std::span<const MeshVertex> source, int3 size, unsigned int bone_count = 0, bool deforming = false);
        void interpolate(unsigned int offset, unsigned int count, float weight, ::cuda::stream_ref stream);
        void transform(const MeshTransform& config, unsigned int offset, unsigned int count, ::cuda::stream_ref stream);
        void voxelize(float3 offset, float voxel_scale, float thickness, ::cuda::stream_ref stream);
    };
    void merge_geometry_collision(Field<Format::unorm1> target, ::cuda::std::span<const Geometry* const> geometries, ::cuda::stream_ref stream);
    static_assert(sizeof(MeshVertex) == 80);
    static_assert(sizeof(TransformedVertex) == 64);
}
#endif
