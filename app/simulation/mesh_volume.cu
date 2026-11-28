/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#include "mesh_volume.cuh"
#include <algorithm>
#include <cmath>
#include <stdexcept>
#include <cub/device/device_select.cuh>
#include <thrust/iterator/counting_iterator.h>
#include <cuda/algorithm>
#include <cuda/launch>
#include <grid_device.cuh>

namespace runtime {
    using pyro::operator+;
    using pyro::operator-;
    using pyro::operator*;
    using pyro::operator/;

    struct MeshFace {
        int first, count, projection;
        float3 normal, minimum, maximum;

        __device__ bool contains(float3 point, const float3* vertices, int axis) const {
            const int u = (axis + 1) % 3, v = (axis + 2) % 3;
            bool inside = false;
            auto a = vertices[first + count - 1];
            for (int i = 0; i < count; ++i) {
                auto b = vertices[first + i];
                const float av = pyro::component(a, v), bv = pyro::component(b, v), pv = pyro::component(point, v);
                if ((av > pv) != (bv > pv)) {
                    const float au = pyro::component(a, u), bu = pyro::component(b, u);
                    if (pyro::component(point, u) < au + (pv - av) * (bu - au) / (bv - av)) inside = !inside;
                }
                a = b;
            }
            return inside;
        }
    };

    struct MeshNode {
        float3 minimum, maximum;
        int end, face{-1};
    };

    // ============================================================================
    // Sample Signed Distance to the Closed Polygonal Surface
    // Traverse face bounds for both nearest surface distance and ray parity.
    // ============================================================================
    static __global__ void bake_distance(pyro::Field<pyro::Format::float1> field, float3 origin, const MeshNode* nodes, const MeshFace* faces, const float3* vertices) {
        const int3 index = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        if (index.x >= field.size.x || index.y >= field.size.y || index.z >= field.size.z) return;
        const float3 point = origin + pyro::to_float3(index) + .5f;
        float best = INFINITY;
        bool inside = false;
        for (int i = 0; i < nodes[0].end;) {
            const MeshNode node = nodes[i];
            const bool ray = point.x <= node.maximum.x && point.y >= node.minimum.y && point.y <= node.maximum.y && point.z >= node.minimum.z && point.z <= node.maximum.z;
            const auto delta = point - pyro::clamp(point, node.minimum, node.maximum);
            const bool close_enough = pyro::dot(delta, delta) < best;
            if (!ray && !close_enough) {
                i = node.end;
                continue;
            }
            ++i;
            if (node.face < 0) continue;
            const MeshFace face = faces[node.face];
            const float plane = pyro::dot(point - vertices[face.first], face.normal);
            if (ray && face.normal.x != 0.f && -plane / face.normal.x > 0.f && face.contains(point, vertices, 0)) inside = !inside;
            if (!close_enough || plane * plane >= best) continue;
            if (face.contains(point - face.normal * plane, vertices, face.projection)) best = plane * plane;
            else {
                auto a = vertices[face.first + face.count - 1];
                for (int j = 0; j < face.count; ++j) {
                    const auto b = vertices[face.first + j], edge = b - a;
                    const auto d = point - a - edge * __saturatef(pyro::dot(point - a, edge) / pyro::dot(edge, edge));
                    best = fminf(best, pyro::dot(d, d));
                    a = b;
                }
            }
        }
        pyro::store(field, index, make_float4((inside ? -1.f : 1.f) * sqrtf(best), 0, 0, 0));
    }

    struct InteriorCell {
        int3 size;
        cudaTextureObject_t texture;
        __device__ bool operator()(int cell) const {
            const int x = cell % size.x, y = (cell / size.x) % size.y, z = cell / (size.x * size.y);
            if (x + 1 >= size.x || y + 1 >= size.y || z + 1 >= size.z) return false;
            for (int i = 0; i < 8; ++i) {
                const auto uv = make_float3(x + .5f + (i & 1), y + .5f + ((i >> 1) & 1), z + .5f + (i >> 2)) / pyro::to_float3(size);
                if (tex3D<float>(texture, uv.x, uv.y, uv.z) < 0.f) return true;
            }
            return false;
        }
    };

    MeshVolume::MeshVolume(const scene::Mesh& shape, pyro::Solver& solver)
        : mesh(shape), cells(solver.stream, solver.pool.as_ref()) {
        const auto& source = *mesh.topology;
        const float3 scale = make_float3(mesh.scale[0], mesh.scale[1], mesh.scale[2]);
        std::vector<float3> vertices;
        std::vector<MeshFace> faces;
        std::vector<MeshNode> nodes;
        float3 low = pyro::to_float3(INFINITY), high = -low;
        for (const auto index : source.indices) {
            const auto& v = source.points[index];
            const auto p = make_float3(v[0], v[1], v[2]) * scale;
            low = pyro::min(p, low);
            high = pyro::max(p, high);
            vertices.push_back(p);
        }
        const auto extent = high - low;
        spacing = std::min(solver.config.voxel_size, .25f * std::min({extent.x, extent.y, extent.z}));
        for (auto& vertex : vertices) vertex = vertex / spacing;
        origin = low / spacing - 2.f;
        const int3 size = make_int3(std::ceil(extent.x / spacing) + 4, std::ceil(extent.y / spacing) + 4, std::ceil(extent.z / spacing) + 4);

        // ============================================================================
        // Build a Stackless Face Hierarchy in Mesh-Local Space
        // ============================================================================
        int first = 0;
        for (int count : source.face_counts) {
            MeshFace face{.first = first, .count = count, .minimum = pyro::to_float3(INFINITY), .maximum = pyro::to_float3(-INFINITY)};
            for (int i = 0; i < count; ++i) {
                const auto a = vertices[first + i], b = vertices[first + (i + 1) % count];
                face.normal = face.normal + pyro::cross(a - vertices[first], b - vertices[first]);
                face.minimum = pyro::min(face.minimum, a);
                face.maximum = pyro::max(face.maximum, a);
            }
            face.normal = face.normal / std::sqrt(pyro::dot(face.normal, face.normal));
            face.projection = std::abs(face.normal.x) > std::abs(face.normal.y) ? 0 : 1;
            if (std::abs(face.normal.z) > std::abs(pyro::component(face.normal, face.projection))) face.projection = 2;
            faces.push_back(face);
            first += count;
        }
        auto split = [&](auto&& self, int begin, int end) -> void {
            const auto index = nodes.size();
            MeshNode node{.minimum = pyro::to_float3(INFINITY), .maximum = pyro::to_float3(-INFINITY)};
            for (int i = begin; i < end; ++i) {
                node.minimum = pyro::min(node.minimum, faces[i].minimum);
                node.maximum = pyro::max(node.maximum, faces[i].maximum);
            }
            nodes.push_back(node);
            if (end - begin == 1) nodes[index].face = begin;
            else {
                auto span = node.maximum - node.minimum;
                int axis = span.x > span.y ? 0 : 1;
                if (span.z > pyro::component(span, axis)) axis = 2;
                const int mid = (begin + end) / 2;
                std::nth_element(faces.begin() + begin, faces.begin() + mid, faces.begin() + end, [axis](const MeshFace& a, const MeshFace& b) {
                    auto ac = a.minimum + a.maximum, bc = b.minimum + b.maximum;
                    return pyro::component(ac, axis) < pyro::component(bc, axis);
                });
                self(self, begin, mid);
                self(self, mid, end);
            }
            nodes[index].end = static_cast<int>(nodes.size());
        };
        split(split, 0, static_cast<int>(faces.size()));

        // ============================================================================
        // Bake the Distance Texture and Compact Cells for Volume Sampling
        // ============================================================================
        auto upload = [&]<typename T>(const std::vector<T>& host) {
            auto data = ::cuda::make_buffer<T>(solver.stream, solver.pool.as_ref(), host.size(), ::cuda::no_init);
            ::cuda::copy_bytes(solver.stream, ::cuda::std::span(host.data(), host.size()), ::cuda::std::span(data.data(), data.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
            return data;
        };
        auto bounds = upload(nodes);
        auto polygons = upload(faces);
        auto points = upload(vertices);
        distance = pyro::create_field<pyro::Format::float1>(storage, size);
        const auto launch = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>());
        ::cuda::launch(solver.stream, launch, bake_distance, distance, origin, bounds.data(), polygons.data(), points.data());
        const int total = size.x * size.y * size.z;
        cells = ::cuda::make_buffer<int>(solver.stream, solver.pool.as_ref(), total, ::cuda::no_init);
        auto count = ::cuda::make_buffer<int>(solver.stream, solver.pool.as_ref(), 1, ::cuda::no_init);
        const auto texture = distance.linear;
        std::size_t bytes{};
        auto select = [&](void* workspace) {
            const auto error = cub::DeviceSelect::If(workspace, bytes, thrust::make_counting_iterator(0), cells.data(), count.data(), total, InteriorCell{size, texture}, solver.stream.get());
            if (error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        };
        select(nullptr);
        auto scratch = ::cuda::make_buffer<std::byte>(solver.stream, solver.pool.as_ref(), bytes, ::cuda::no_init);
        select(scratch.data());
        cudaMemcpyAsync(&cell_count, count.data(), sizeof(int), cudaMemcpyDeviceToHost, solver.stream.get());
        solver.stream.sync();
        if (!cell_count) throw std::runtime_error("Closed simulation mesh has no resolved interior");
    }
}
