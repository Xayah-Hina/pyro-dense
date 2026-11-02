#include "geometry.cuh"
#include "grid_device.cuh"
#include <cuda/algorithm>
#include <cuda/launch>
namespace pyro {
    __device__ __forceinline__ float4 transform_vertex(const ::cuda::std::array<float4, 4>& matrix, float4 value) {
        float4 result;
        result.x = __fmaf_rn(value.w, matrix[3].x, __fmaf_rn(value.z, matrix[2].x, __fmaf_rn(value.x, matrix[0].x, __fmul_rn(value.y, matrix[1].x))));
        result.y = __fmaf_rn(value.w, matrix[3].y, __fmaf_rn(value.z, matrix[2].y, __fmaf_rn(value.x, matrix[0].y, __fmul_rn(value.y, matrix[1].y))));
        result.z = __fmaf_rn(value.w, matrix[3].z, __fmaf_rn(value.z, matrix[2].z, __fmaf_rn(value.x, matrix[0].z, __fmul_rn(value.y, matrix[1].z))));
        result.w = __fmaf_rn(value.w, matrix[3].w, __fmaf_rn(value.z, matrix[2].w, __fmaf_rn(value.x, matrix[0].w, __fmul_rn(value.y, matrix[1].w))));
        return result;
    }
    __device__ __forceinline__ float4 transform_skinned_vertex(const ::cuda::std::array<float4, 4>& matrix, float4 value, float weight) {
        auto a = matrix[0], b = matrix[1], c = matrix[2], d = matrix[3];
        a = make_float4(__fmul_rn(a.x, weight), __fmul_rn(a.y, weight), __fmul_rn(a.z, weight), __fmul_rn(a.w, weight));
        b = make_float4(__fmul_rn(b.x, weight), __fmul_rn(b.y, weight), __fmul_rn(b.z, weight), __fmul_rn(b.w, weight));
        c = make_float4(__fmul_rn(c.x, weight), __fmul_rn(c.y, weight), __fmul_rn(c.z, weight), __fmul_rn(c.w, weight));
        return make_float4(__fmaf_rn(weight, d.x, __fmaf_rn(value.z, c.x, __fmaf_rn(value.x, a.x, __fmul_rn(value.y, b.x)))), __fmaf_rn(weight, d.y, __fmaf_rn(value.z, c.y, __fmaf_rn(value.x, a.y, __fmul_rn(value.y, b.y)))), __fmaf_rn(weight, d.z, __fmaf_rn(value.z, c.z, __fmaf_rn(value.x, a.z, __fmul_rn(value.y, b.z)))), __fmaf_rn(weight, d.w, __fmaf_rn(value.z, c.w, __fmaf_rn(value.x, a.w, __fmul_rn(value.y, b.w)))));
    }
    __global__ void interpolate_geometry_kernel(MeshVertex* current, const MeshVertex* next, unsigned int count, float weight) {
        unsigned int index = blockIdx.x * blockDim.x + threadIdx.x;
        if (index >= count) return;
        auto a = current[index].position, b = next[index].position;
        current[index].position = make_float4(__fmaf_rn(weight, __fsub_rn(b.x, a.x), a.x), __fmaf_rn(weight, __fsub_rn(b.y, a.y), a.y), __fmaf_rn(weight, __fsub_rn(b.z, a.z), a.z), __fmaf_rn(weight, __fsub_rn(b.w, a.w), a.w));
    }
    template <bool skinned>
    __global__ void transform_geometry_kernel(const MeshVertex* vertices, TransformedVertex* transformed, const ::cuda::std::array<float4, 4>* current_bones, const ::cuda::std::array<float4, 4>* previous_bones, const float4* bone_masks, MeshTransform config, unsigned int offset, unsigned int count) {
        unsigned int index = blockIdx.x * blockDim.x + threadIdx.x;
        if (index >= count) return;
        auto vertex            = vertices[config.current_offset + index];
        auto current_position  = to_float4(to_float3(vertex.position), 1.f);
        auto previous_position = to_float4(to_float3(vertices[config.previous_offset + index].position), 1.f);
        float4 main_mask       = config.mesh_mask;
        if constexpr (skinned) {
            auto source = current_position, previous_source = previous_position;
            current_position = previous_position = to_float4(0.f);
            for (int bone = 0; bone < 4; ++bone) {
                auto index   = reinterpret_cast<const unsigned int*>(&vertex.bone_indices)[bone];
                float weight = reinterpret_cast<const float*>(&vertex.bone_weights)[bone];
                auto current = transform_skinned_vertex(current_bones[index], source, weight), previous = transform_skinned_vertex(previous_bones[index], previous_source, weight);
                current_position  = make_float4(__fadd_rn(current_position.x, current.x), __fadd_rn(current_position.y, current.y), __fadd_rn(current_position.z, current.z), __fadd_rn(current_position.w, current.w));
                previous_position = make_float4(__fadd_rn(previous_position.x, previous.x), __fadd_rn(previous_position.y, previous.y), __fadd_rn(previous_position.z, previous.z), __fadd_rn(previous_position.w, previous.w));
            }
            auto a = bone_masks[vertex.bone_indices.x], b = bone_masks[vertex.bone_indices.y], c = bone_masks[vertex.bone_indices.z], d = bone_masks[vertex.bone_indices.w];
            auto weights = vertex.bone_weights;
            auto mask    = make_float4(__fmaf_rn(weights.w, d.x, __fmaf_rn(weights.z, c.x, __fmaf_rn(weights.x, a.x, __fmul_rn(weights.y, b.x)))), __fmaf_rn(weights.w, d.y, __fmaf_rn(weights.z, c.y, __fmaf_rn(weights.x, a.y, __fmul_rn(weights.y, b.y)))), __fmaf_rn(weights.w, d.z, __fmaf_rn(weights.z, c.z, __fmaf_rn(weights.x, a.z, __fmul_rn(weights.y, b.z)))), __fmaf_rn(weights.w, d.w, __fmaf_rn(weights.z, c.w, __fmaf_rn(weights.x, a.w, __fmul_rn(weights.y, b.w)))));
            main_mask    = min(main_mask, mask);
        }
        auto current  = transform_vertex(config.current, current_position);
        auto previous = transform_vertex(config.previous, previous_position);
        auto velocity = (to_float3(current) - to_float3(previous)) * config.voxel_scale;
        auto normal   = to_float3(transform_vertex(config.normal, to_float4(to_float3(vertex.normal), 0.f)));
        normal *= rsqrtf(dot(normal, normal));
        float channels[4];
        for (int channel = 0; channel < 4; ++channel) {
            auto reference    = config.references[channel];
            auto color        = vertex.color;
            auto weighted     = make_float4((1.f - step(color.x, reference.x)) * color.x, (1.f - step(color.y, reference.y)) * color.y, (1.f - step(color.z, reference.z)) * color.z, (1.f - step(color.w, reference.w)) * color.w);
            channels[channel] = __saturatef(dot(weighted, config.color_weights[channel]) * 100.f);
        }
        auto mask                   = min(main_mask, make_float4(channels[0], channels[1], channels[2], channels[3]));
        mask                        = mix(main_mask, mask, config.color_mask);
        transformed[offset + index] = {to_float4(to_float3(current), normal.x), to_float4(velocity, normal.y), mask, to_float4(to_float3(vertex.color), normal.z)};
    }
    __device__ __forceinline__ float3 geometry_cross(float3 a, float3 b) {
        return make_float3(__fmaf_rn(a.y, b.z, -__fmul_rn(a.z, b.y)), __fmaf_rn(a.z, b.x, -__fmul_rn(a.x, b.z)), __fmaf_rn(a.x, b.y, -__fmul_rn(a.y, b.x)));
    }
    __global__ void rasterize_geometry_kernel(const TransformedVertex* vertices, unsigned int count, int3 size, float3 offset, float voxel_scale, unsigned int* seeds, unsigned int* triangles, uint4* masks, unsigned int* bounds) {
        unsigned int triangle = blockIdx.x * blockDim.x + threadIdx.x;
        if (triangle >= count / 3) return;
        auto a = vertices[triangle * 3], b = vertices[triangle * 3 + 1], c = vertices[triangle * 3 + 2];
        auto normal = geometry_cross(to_float3(b.position) - to_float3(a.position), to_float3(c.position) - to_float3(a.position));
        normal *= rsqrtf(dot(normal, normal));
        auto dots = abs(normal);
        int axis  = dots.x > dots.y && dots.x > dots.z ? 0 : dots.y > dots.z ? 1 : 2;
        float3 points[3]{(to_float3(a.position) + offset) * voxel_scale, (to_float3(b.position) + offset) * voxel_scale, (to_float3(c.position) + offset) * voxel_scale};
        float2 projected[3];
        longlong2 fixed[3];
        for (int i = 0; i < 3; ++i) {
            projected[i] = axis == 0 ? make_float2(points[i].y, points[i].z) : axis == 1 ? make_float2(points[i].x, points[i].z) : make_float2(points[i].x, points[i].y);
            float width = static_cast<float>(axis == 0 ? size.y : size.x), height = static_cast<float>(axis == 2 ? size.y : size.z);
            float origin = static_cast<float>(axis == 0 ? 2 * size.x : axis == 1 ? size.x : 0);
            float clip_x = __fmaf_rn(2.f, __fmul_rn(projected[i].x, __frcp_rn(width)), -1.f), clip_y = __fmaf_rn(2.f, __fmul_rn(projected[i].y, __frcp_rn(height)), -1.f);
            float window_x = __fmaf_rn(clip_x, width * .5f, origin + width * .5f), window_y = __fmaf_rn(clip_y, height * .5f, height * .5f);
            fixed[i] = make_longlong2(__float2ll_rn(window_x * 256.f) - static_cast<long long>(origin) * 256, __float2ll_rn(window_y * 256.f));
        }
        long long area = (fixed[1].x - fixed[0].x) * (fixed[2].y - fixed[0].y) - (fixed[1].y - fixed[0].y) * (fixed[2].x - fixed[0].x);
        if (area == 0) return;
        long long winding = area > 0 ? 1 : -1;
        int width = axis == 0 ? size.y : size.x, height = axis == 2 ? size.y : size.z;
        int x0  = max(0, static_cast<int>(ceilf(min(static_cast<float>(fixed[0].x), min(static_cast<float>(fixed[1].x), static_cast<float>(fixed[2].x))) / 256.f - .5f)));
        int x1  = min(width - 1, static_cast<int>(floorf(max(static_cast<float>(fixed[0].x), max(static_cast<float>(fixed[1].x), static_cast<float>(fixed[2].x))) / 256.f - .5f)));
        int y0  = max(0, static_cast<int>(ceilf(min(static_cast<float>(fixed[0].y), min(static_cast<float>(fixed[1].y), static_cast<float>(fixed[2].y))) / 256.f - .5f)));
        int y1  = min(height - 1, static_cast<int>(floorf(max(static_cast<float>(fixed[0].y), max(static_cast<float>(fixed[1].y), static_cast<float>(fixed[2].y))) / 256.f - .5f)));
        auto ba = points[1] - points[0], cb = points[2] - points[1], ac = points[0] - points[2];
        float2 screen[3];
        for (int i = 0; i < 3; ++i) screen[i] = make_float2(static_cast<float>(fixed[i].x) / 256.f, static_cast<float>(fixed[i].y) / 256.f);
        int base = area < 0 ? 1 : 0, second = area < 0 ? 0 : 1;
        auto edge1 = screen[second] - screen[base], edge2 = screen[2] - screen[base];
        float inverse_area = __frcp_rn(__fmaf_rn(edge1.x, edge2.y, -__fmul_rn(edge1.y, edge2.x)));
        auto anchor        = make_float2(static_cast<float>(x0 & ~15), static_cast<float>(y0 & ~15));
        auto reference     = screen[base] - anchor;
        float3 dx, dy, intercept;
        for (int component_index = 0; component_index < 3; ++component_index) {
            float first_delta                     = __fsub_rn(component(points[second], component_index), component(points[base], component_index));
            float second_delta                    = __fsub_rn(component(points[2], component_index), component(points[base], component_index));
            component(dx, component_index)        = __fmul_rn(__fmaf_rn(first_delta, edge2.y, -__fmul_rn(second_delta, edge1.y)), inverse_area);
            component(dy, component_index)        = __fmul_rn(__fmaf_rn(edge1.x, second_delta, -__fmul_rn(edge2.x, first_delta)), inverse_area);
            component(intercept, component_index) = __fmaf_rn(-component(dx, component_index), reference.x, __fmaf_rn(-component(dy, component_index), reference.y, component(points[base], component_index)));
        }
        for (int y = y0; y <= y1; ++y)
            for (int x = x0; x <= x1; ++x) {
                bool inside = true;
                for (int edge = 0; edge < 3; ++edge) {
                    auto first = fixed[edge], second = fixed[(edge + 1) % 3];
                    long long dx = second.x - first.x, dy = second.y - first.y;
                    long long value = winding * (dx * (static_cast<long long>(y) * 256 + 128 - first.y) - dy * (static_cast<long long>(x) * 256 + 128 - first.x));
                    bool inclusive  = winding * dy < 0 || (dy == 0 && winding * dx > 0);
                    if (value < 0 || (value == 0 && !inclusive)) inside = false;
                }
                if (!inside) continue;
                auto delta = make_float2(x + .5f, y + .5f) - anchor;
                float3 position;
                for (int component_index = 0; component_index < 3; ++component_index) component(position, component_index) = __fmaf_rz(component(dx, component_index), delta.x, __fmaf_rz(component(dy, component_index), delta.y, component(intercept, component_index)));
                auto local  = make_float2(x + .5f, y + .5f) - screen[base];
                float beta  = (local.x * edge2.y - local.y * edge2.x) * inverse_area;
                float gamma = (edge1.x * local.y - edge1.y * local.x) * inverse_area;
                int3 index  = to_int3(position);
                if (index.x < 0 || index.y < 0 || index.z < 0 || index.x >= size.x || index.y >= size.y || index.z >= size.z) continue;
                auto center = to_float3(index) + .5f;
                auto pa = center - points[0], pb = center - points[1], pc = center - points[2];
                float distance;
                if (dot(geometry_cross(ba, normal), pa) > 0.f || dot(geometry_cross(cb, normal), pb) > 0.f || dot(geometry_cross(ac, normal), pc) > 0.f) {
                    auto da  = ba * __saturatef(dot(ba, pa) / dot(ba, ba)) - pa;
                    auto db  = cb * __saturatef(dot(cb, pb) / dot(cb, cb)) - pb;
                    auto dc  = ac * __saturatef(dot(ac, pc) / dot(ac, ac)) - pc;
                    distance = min(min(dot(da, da), dot(db, db)), dot(dc, dc));
                } else distance = dot(normal, pa) * dot(normal, pa);
                unsigned int encoded = (static_cast<unsigned int>(clamp(static_cast<int>(256.f * (1.f - distance)), 0, 255)) << 24) | triangle;
                unsigned int linear  = index.x + size.x * (index.y + size.y * index.z);
                atomicOr(seeds + linear / 2, 48623u << ((linear & 1u) * 16u));
                atomicMax(triangles + linear, encoded);
                auto mask = (base == 0 ? a.mask : b.mask) + beta * (base == 0 ? b.mask - a.mask : a.mask - b.mask) + gamma * (c.mask - (base == 0 ? a.mask : b.mask));
                float values[]{mask.x, mask.y, mask.z, mask.w};
                for (int channel = 0; channel < 4; ++channel)
                    if (values[channel] > 0.f) atomicMax(reinterpret_cast<unsigned int*>(masks + linear) + channel, static_cast<unsigned int>(255.f * min(1.f, values[channel])));
                unsigned int group = index.x / 8 + (size.x / 8) * (index.y / 8 + (size.y / 8) * (index.z / 8));
                atomicOr(bounds + group / 4, 255u << ((group & 3u) * 8u));
            }
    }
    template <int stride>
    __global__ void jump_flood_geometry_kernel(const unsigned short* source, unsigned short* destination, int3 size) {
        int3 index        = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        unsigned int best = 0, distance = 17 * 17;
        for (int z = -1; z <= 1; ++z)
            for (int y = -1; y <= 1; ++y)
                for (int x = -1; x <= 1; ++x) {
                    int3 neighbor = index + make_int3(x * stride, y * stride, z * stride);
                    if (neighbor.x < 0 || neighbor.y < 0 || neighbor.z < 0 || neighbor.x >= size.x || neighbor.y >= size.y || neighbor.z >= size.z) continue;
                    unsigned int candidate = source[neighbor.x + size.x * (neighbor.y + size.y * neighbor.z)];
                    if (!candidate) continue;
                    int3 delta                 = neighbor - index + make_int3(static_cast<int>(candidate & 31u) - 15, static_cast<int>((candidate >> 5) & 31u) - 15, static_cast<int>((candidate >> 10) & 31u) - 15);
                    unsigned int next_distance = delta.x * delta.x + delta.y * delta.y + delta.z * delta.z;
                    if (next_distance < distance) {
                        distance = next_distance;
                        best     = 32768u | (static_cast<unsigned int>(delta.z + 15) << 10) | (static_cast<unsigned int>(delta.y + 15) << 5) | static_cast<unsigned int>(delta.x + 15);
                    }
                }
        destination[index.x + size.x * (index.y + size.y * index.z)] = static_cast<unsigned short>(best);
    }
    __global__ void resolve_geometry_kernel(const unsigned short* source, const unsigned int* triangles, const uint4* masks, const TransformedVertex* vertices, int3 size, float3 offset, float voxel_scale, float thickness, unsigned int* collision, Field<Format::half4> output, Field<Format::unorm4> surface_mask) {
        int3 index        = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        unsigned int best = 0, distance = 17 * 17;
        for (int z = -1; z <= 1; ++z)
            for (int y = -1; y <= 1; ++y)
                for (int x = -1; x <= 1; ++x) {
                    int3 neighbor = index + make_int3(x, y, z);
                    if (neighbor.x < 0 || neighbor.y < 0 || neighbor.z < 0 || neighbor.x >= size.x || neighbor.y >= size.y || neighbor.z >= size.z) continue;
                    unsigned int candidate = source[neighbor.x + size.x * (neighbor.y + size.y * neighbor.z)];
                    if (!candidate) continue;
                    int3 delta                 = neighbor - index + make_int3(static_cast<int>(candidate & 31u) - 15, static_cast<int>((candidate >> 5) & 31u) - 15, static_cast<int>((candidate >> 10) & 31u) - 15);
                    unsigned int next_distance = delta.x * delta.x + delta.y * delta.y + delta.z * delta.z;
                    if (next_distance < distance) {
                        distance = next_distance;
                        best     = 32768u | (static_cast<unsigned int>(delta.z + 15) << 10) | (static_cast<unsigned int>(delta.y + 15) << 5) | static_cast<unsigned int>(delta.x + 15);
                    }
                }
        float4 result = make_float4(0, 0, 0, 17);
        float4 mask   = to_float4(0.f);
        if (best) {
            int3 nearest          = index + make_int3(static_cast<int>(best & 31u) - 15, static_cast<int>((best >> 5) & 31u) - 15, static_cast<int>((best >> 10) & 31u) - 15);
            unsigned int linear   = nearest.x + size.x * (nearest.y + size.y * nearest.z);
            unsigned int triangle = triangles[linear] & 0xFFFFFFu;
            auto v0 = vertices[triangle * 3], v1 = vertices[triangle * 3 + 1], v2 = vertices[triangle * 3 + 2];
            auto a = to_float3(v0.position), b = to_float3(v1.position), c = to_float3(v2.position);
            auto normal = geometry_cross(b - a, c - a);
            normal *= rsqrtf(dot(normal, normal));
            a       = (a + offset) * voxel_scale;
            b       = (b + offset) * voxel_scale;
            c       = (c + offset) * voxel_scale;
            auto p  = to_float3(index) + .5f;
            auto va = to_float3(v0.velocity), vb = to_float3(v1.velocity), vc = to_float3(v2.velocity);
            float distance2;
            float3 velocity;
            float perpendicular_ab = dot(p - a, geometry_cross(b - a, normal)), perpendicular_bc = dot(p - b, geometry_cross(c - b, normal)), perpendicular_ca = dot(p - c, geometry_cross(a - c, normal));
            if (perpendicular_ab < 0.f && perpendicular_bc < 0.f && perpendicular_ca < 0.f) {
                float plane_distance = dot(p - a, normal);
                auto delta           = make_float3(__fmul_rn(plane_distance, normal.x), __fmul_rn(plane_distance, normal.y), __fmul_rn(plane_distance, normal.z));
                auto projected       = make_float3(__fsub_rn(p.x, delta.x), __fsub_rn(p.y, delta.y), __fsub_rn(p.z, delta.z));
                distance2            = dot(delta, delta);
                float area           = length(geometry_cross(b - a, c - a)) / 2.f;
                float alpha          = (length(geometry_cross(c - b, projected - b)) / 2.f) / area;
                float beta           = (length(geometry_cross(a - c, projected - c)) / 2.f) / area;
                float gamma          = (length(geometry_cross(b - a, projected - a)) / 2.f) / area;
                velocity             = make_float3(__fmaf_rn(gamma, vc.x, __fmaf_rn(alpha, va.x, __fmul_rn(beta, vb.x))), __fmaf_rn(gamma, vc.y, __fmaf_rn(alpha, va.y, __fmul_rn(beta, vb.y))), __fmaf_rn(gamma, vc.z, __fmaf_rn(alpha, va.z, __fmul_rn(beta, vb.z))));
            } else {
                float t_ab = __saturatef(dot(p - a, b - a) / dot(b - a, b - a));
                float t_bc = __saturatef(dot(p - b, c - b) / dot(c - b, c - b));
                float t_ca = __saturatef(dot(p - c, a - c) / dot(a - c, a - c));
                auto p_ab = a + t_ab * (b - a), p_bc = b + t_bc * (c - b), p_ca = c + t_ca * (a - c);
                auto d_ab = p - p_ab, d_bc = p - p_bc, d_ca = p - p_ca;
                float d2_ab = dot(d_ab, d_ab), d2_bc = dot(d_bc, d_bc), d2_ca = dot(d_ca, d_ca);
                float3 first, second;
                float weight;
                if (d2_ab < d2_bc && d2_ab < d2_ca) {
                    distance2 = d2_ab;
                    first     = va;
                    second    = vb;
                    weight    = t_ab;
                } else if (d2_bc < d2_ca) {
                    distance2 = d2_bc;
                    first     = vb;
                    second    = vc;
                    weight    = t_bc;
                } else {
                    distance2 = d2_ca;
                    first     = vc;
                    second    = va;
                    weight    = t_ca;
                }
                velocity = make_float3(__fmaf_rn(weight, __fsub_rn(second.x, first.x), first.x), __fmaf_rn(weight, __fsub_rn(second.y, first.y), first.y), __fmaf_rn(weight, __fsub_rn(second.z, first.z), first.z));
            }
            if (index.x == nearest.x && index.y == nearest.y && index.z == nearest.z) {
                auto value = masks[linear];
                mask       = make_float4(static_cast<float>(value.x), static_cast<float>(value.y), static_cast<float>(value.z), static_cast<float>(value.w)) / 255.f;
            }
            if (distance2 < 17.f * 17.f) result = to_float4(velocity, min(17.f, sqrtf(distance2)));
            float collision_distance = clamp(thickness, .5f, 16.f);
            if (distance2 <= collision_distance * collision_distance) {
                auto cell  = make_int3(index.x / 2, index.y / 2, index.z / 2);
                auto group = make_int3(cell.x / 4, cell.y / 4, cell.z / 4);
                auto shift = make_int3((cell.x & 3) == 0 ? -1 : (cell.x & 3) == 3 ? 1 : 0, (cell.y & 3) == 0 ? -1 : (cell.y & 3) == 3 ? 1 : 0, (cell.z & 3) == 0 ? -1 : (cell.z & 3) == 3 ? 1 : 0);
                for (int z = 0; z <= (shift.z != 0); ++z)
                    for (int y = 0; y <= (shift.y != 0); ++y)
                        for (int x = 0; x <= (shift.x != 0); ++x) {
                            auto target = group + make_int3(x * shift.x, y * shift.y, z * shift.z);
                            if (target.x < 0 || target.y < 0 || target.z < 0 || target.x >= size.x / 8 || target.y >= size.y / 8 || target.z >= size.z / 8) continue;
                            unsigned int group_index = target.x + (size.x / 8) * (target.y + (size.y / 8) * target.z);
                            atomicOr(collision + group_index / 4, 255u << ((group_index & 3u) * 8u));
                        }
            }
        }
        store(output, index, result);
        store(surface_mask, index, mask);
    }
    template <bool first>
    __global__ void expand_geometry_mask_kernel(Field<Format::unorm4> source, Field<Format::unorm4> destination) {
        int3 index  = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        auto result = first ? load(source, index) : to_float4(0.f);
        for (int axis = 0; axis < 3; ++axis)
            for (int direction = -1; direction <= 1; direction += 2) {
                int3 neighbor = index + make_int3(axis == 0 ? direction : 0, axis == 1 ? direction : 0, axis == 2 ? direction : 0);
                if (neighbor.x < 0 || neighbor.y < 0 || neighbor.z < 0 || neighbor.x >= source.size.x || neighbor.y >= source.size.y || neighbor.z >= source.size.z) continue;
                result = max(result, load(source, neighbor));
            }
        store(destination, index, result);
    }
    Geometry::Geometry(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream, ::cuda::std::span<const MeshVertex> source, int3 dimensions, unsigned int bone_count, bool deforming)
        : vertices(::cuda::make_buffer<MeshVertex>(stream, pool.as_ref(), source.size() * (deforming ? 3 : 1), ::cuda::no_init)),
          transformed(::cuda::make_buffer<TransformedVertex>(stream, pool.as_ref(), source.size(), ::cuda::no_init)),
          current_bones(::cuda::make_buffer<::cuda::std::array<float4, 4>>(stream, pool.as_ref(), bone_count, ::cuda::no_init)),
          previous_bones(::cuda::make_buffer<::cuda::std::array<float4, 4>>(stream, pool.as_ref(), bone_count, ::cuda::no_init)),
          bone_masks(::cuda::make_buffer<float4>(stream, pool.as_ref(), bone_count, ::cuda::no_init)),
          size(dimensions),
          seed_storage(::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), static_cast<std::size_t>(size.x) * size.y * size.z / 2, ::cuda::no_init)),
          candidate_storage(::cuda::make_buffer<unsigned short>(stream, pool.as_ref(), static_cast<std::size_t>(size.x) * size.y * size.z, ::cuda::no_init)),
          triangle_storage(::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), static_cast<std::size_t>(size.x) * size.y * size.z, ::cuda::no_init)),
          mask_storage(::cuda::make_buffer<uint4>(stream, pool.as_ref(), static_cast<std::size_t>(size.x) * size.y * size.z, ::cuda::no_init)),
          bounds_storage(::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), static_cast<std::size_t>(size.x / 8) * (size.y / 8) * (size.z / 8) / 4, ::cuda::no_init)),
          collision_storage(::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), static_cast<std::size_t>(size.x / 8) * (size.y / 8) * (size.z / 8) / 4, ::cuda::no_init)) {
        ::cuda::copy_bytes(stream, source, ::cuda::std::span(vertices.data(), source.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
        velocity_distance = create_field<Format::half4>(distance_storage, size);
        mask              = create_field<Format::unorm4>(expanded_mask_storage, size);
        create_field<Format::unorm4>(surface_mask_storage, size);
    }
    void Geometry::interpolate(unsigned int offset, unsigned int count, float weight, ::cuda::stream_ref stream) {
        auto capacity = static_cast<unsigned int>(transformed.size());
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((count + 255u) / 256u)), ::cuda::block_dims<256>()), interpolate_geometry_kernel, vertices.data() + offset, vertices.data() + capacity * 2 + offset % capacity, count, weight);
    }
    void Geometry::transform(const MeshTransform& config, unsigned int offset, unsigned int count, ::cuda::stream_ref stream) {
        auto launch = ::cuda::make_config(::cuda::grid_dims(dim3((count + 255u) / 256u)), ::cuda::block_dims<256>());
        if (config.skinned) ::cuda::launch(stream, launch, transform_geometry_kernel<true>, vertices.data(), transformed.data(), current_bones.data(), previous_bones.data(), bone_masks.data(), config, offset, count);
        else ::cuda::launch(stream, launch, transform_geometry_kernel<false>, vertices.data(), transformed.data(), current_bones.data(), previous_bones.data(), bone_masks.data(), config, offset, count);
    }
    void Geometry::voxelize(float3 offset, float voxel_scale, float thickness, ::cuda::stream_ref stream) {
        ::cuda::fill_bytes(stream, seed_storage, 0);
        ::cuda::fill_bytes(stream, triangle_storage, 0);
        ::cuda::fill_bytes(stream, mask_storage, 0);
        ::cuda::fill_bytes(stream, bounds_storage, 0);
        ::cuda::fill_bytes(stream, collision_storage, 0);
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((static_cast<unsigned int>(transformed.size()) / 3 + 127u) / 128u)), ::cuda::block_dims<128>()), rasterize_geometry_kernel, transformed.data(), static_cast<unsigned int>(transformed.size()), size, offset, voxel_scale, seed_storage.data(), triangle_storage.data(), mask_storage.data(), bounds_storage.data());
        auto launch = ::cuda::make_config(::cuda::grid_dims(dim3(size.x / 8, size.y / 8, size.z / 8)), ::cuda::block_dims<8, 8, 8>());
        auto* seeds = reinterpret_cast<unsigned short*>(seed_storage.data());
        ::cuda::launch(stream, launch, jump_flood_geometry_kernel<8>, seeds, candidate_storage.data(), size);
        ::cuda::launch(stream, launch, jump_flood_geometry_kernel<4>, candidate_storage.data(), seeds, size);
        ::cuda::launch(stream, launch, jump_flood_geometry_kernel<2>, seeds, candidate_storage.data(), size);
        Field<Format::unorm4> surface_mask{surface_mask_storage.point, surface_mask_storage.linear, surface_mask_storage.surface, size};
        Field<Format::unorm4> expanded_mask{expanded_mask_storage.point, expanded_mask_storage.linear, expanded_mask_storage.surface, size};
        ::cuda::launch(stream, launch, resolve_geometry_kernel, candidate_storage.data(), triangle_storage.data(), mask_storage.data(), transformed.data(), size, offset, voxel_scale, thickness, collision_storage.data(), velocity_distance, surface_mask);
        ::cuda::launch(stream, launch, expand_geometry_mask_kernel<true>, surface_mask, expanded_mask);
        ::cuda::launch(stream, launch, expand_geometry_mask_kernel<false>, expanded_mask, surface_mask);
        mask = surface_mask;
    }
    __global__ void merge_geometry_collision_kernel(Field<Format::unorm1> target, ::cuda::std::array<const unsigned int*, 4> sources, unsigned int count) {
        int3 index = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        if (index.x >= target.size.x || index.y >= target.size.y || index.z >= target.size.z) return;
        unsigned int linear = index.x + target.size.x * (index.y + target.size.y * index.z);
        unsigned int value  = 0;
        for (unsigned int source = 0; source < count; ++source) value |= sources[source][linear / 4] >> ((linear & 3u) * 8u);
        store(target, index, make_float4((value & 255u) != 0 ? 1.f : 0.f, 0, 0, 0));
    }
    void merge_geometry_collision(Field<Format::unorm1> target, ::cuda::std::span<const Geometry* const> geometries, ::cuda::stream_ref stream) {
        ::cuda::std::array<const unsigned int*, 4> sources{};
        for (unsigned int i = 0; i < geometries.size(); ++i) sources[i] = geometries[i]->collision_storage.data();
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((target.size.x + 7) / 8, (target.size.y + 7) / 8, (target.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), merge_geometry_collision_kernel, target, sources, static_cast<unsigned int>(geometries.size()));
    }
}
