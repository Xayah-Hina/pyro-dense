#ifndef PYRO_GRID_DEVICE_CUH
#define PYRO_GRID_DEVICE_CUH
#include "grid.cuh"
#include "math.cuh"
namespace pyro {
    template <Format format>
    __device__ inline float4 load(Field<format> field, int3 index) {
        if constexpr (format == Format::half1 || format == Format::float1 || format == Format::unorm1) return make_float4(tex3D<float>(field.point, index.x + .5f, index.y + .5f, index.z + .5f), 0, 0, 1);
        return tex3D<float4>(field.point, index.x + .5f, index.y + .5f, index.z + .5f);
    }
    template <Format format>
    __device__ inline uint4 load_uint(Field<format> field, int3 index) {
        if constexpr (format == Format::word_uint) {
            if (index.x < 0 || index.y < 0 || index.z < 0 || index.x >= field.size.x || index.y >= field.size.y || index.z >= field.size.z) return make_uint4(0, 0, 0, 1);
            return make_uint4(field.words[index.x + field.size.x * (index.y + field.size.y * index.z)], 0, 0, 1);
        } else return make_uint4(tex3D<unsigned int>(field.point, index.x + .5f, index.y + .5f, index.z + .5f), 0, 0, 1);
    }
    template <Format format>
    __device__ inline float4 sample_linear(Field<format> field, float3 position) {
        if constexpr (format == Format::half1 || format == Format::float1 || format == Format::unorm1) return make_float4(tex3D<float>(field.linear, position.x, position.y, position.z), 0, 0, 1);
        return tex3D<float4>(field.linear, position.x, position.y, position.z);
    }
    __device__ inline float sample_curve(Field<Format::float1> field, float position, int layer) {
        return tex1DLayered<float>(field.linear, position, layer);
    }
    template <Format format>
    __device__ inline float4 sample_offset(Field<format> field, float3 position, int3 offset) {
        return sample_linear(field, position + to_float3(offset) / to_float3(field.size));
    }

    template <Format format>
    __device__ inline void store(Field<format> field, int3 index, float4 value) {
        if constexpr (format == Format::half4) {
            ushort4 bits = make_ushort4(__half_as_ushort(__float2half_rz(value.x)), __half_as_ushort(__float2half_rz(value.y)), __half_as_ushort(__float2half_rz(value.z)), __half_as_ushort(__float2half_rz(value.w)));
            surf3Dwrite(bits, field.surface, index.x * 8, index.y, index.z, cudaBoundaryModeZero);
        } else if constexpr (format == Format::half1) surf3Dwrite(__half_as_ushort(__float2half_rz(value.x)), field.surface, index.x * 2, index.y, index.z, cudaBoundaryModeZero);
        else if constexpr (format == Format::float1) surf3Dwrite(value.x, field.surface, index.x * 4, index.y, index.z, cudaBoundaryModeZero);
        else if constexpr (format == Format::float4) surf3Dwrite(value, field.surface, index.x * 16, index.y, index.z, cudaBoundaryModeZero);
        else if constexpr (format == Format::unorm1) surf3Dwrite(static_cast<unsigned char>(__float2uint_rn(fminf(1.f, fmaxf(0.f, value.x)) * 255.f)), field.surface, index.x, index.y, index.z, cudaBoundaryModeZero);
        else if constexpr (format == Format::unorm4) {
            uchar4 bits = make_uchar4(__float2uint_rn(fminf(1.f, fmaxf(0.f, value.x)) * 255.f), __float2uint_rn(fminf(1.f, fmaxf(0.f, value.y)) * 255.f), __float2uint_rn(fminf(1.f, fmaxf(0.f, value.z)) * 255.f), __float2uint_rn(fminf(1.f, fmaxf(0.f, value.w)) * 255.f));
            surf3Dwrite(bits, field.surface, index.x * 4, index.y, index.z, cudaBoundaryModeZero);
        }
    }
    template <Format format>
    __device__ inline void store(Field<format> field, uint3 index, float4 value) {
        store(field, to_int3(index), value);
    }
    template <Format format>
    __device__ inline void store(Field<format> field, int3 index, uint4 value) {
        if constexpr (format == Format::word_uint) {
            if (index.x < 0 || index.y < 0 || index.z < 0 || index.x >= field.size.x || index.y >= field.size.y || index.z >= field.size.z) return;
            field.words[index.x + field.size.x * (index.y + field.size.y * index.z)] = value.x;
        } else surf3Dwrite(static_cast<unsigned char>(value.x), field.surface, index.x, index.y, index.z, cudaBoundaryModeZero);
    }
    __device__ inline void image_atomic_or(Field<Format::word_uint> field, int3 index, unsigned int value) {
        atomicOr(field.words + index.x + field.size.x * (index.y + field.size.y * index.z), value);
    }

}
#endif
