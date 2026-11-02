#include "grid.cuh"
#include "grid_device.cuh"
#include <cuda/algorithm>
#include <cuda/launch>
#include <stdexcept>
#include <utility>
namespace pyro {
    FieldStorage::FieldStorage(int3 size, Format format, bool border, bool layered) {
        cudaChannelFormatDesc channel{};
        if (format == Format::half4) channel = cudaCreateChannelDesc(16, 16, 16, 16, cudaChannelFormatKindFloat);
        else if (format == Format::half1) channel = cudaCreateChannelDesc(16, 0, 0, 0, cudaChannelFormatKindFloat);
        else if (format == Format::float1) channel = cudaCreateChannelDesc<float>();
        else if (format == Format::float4) channel = cudaCreateChannelDesc<float4>();
        else if (format == Format::unorm4) channel = cudaCreateChannelDesc<uchar4>();
        else channel = cudaCreateChannelDesc<unsigned char>();
        auto extent = layered ? make_cudaExtent(size.x, 0, size.y) : make_cudaExtent(size.x, size.y, size.z);
        if (auto error = cudaMalloc3DArray(&array, &channel, extent, cudaArraySurfaceLoadStore | (layered ? cudaArrayLayered : 0)); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        cudaResourceDesc resource{};
        resource.resType         = cudaResourceTypeArray;
        resource.res.array.array = array;
        cudaCreateSurfaceObject(&surface, &resource);
        cudaTextureDesc sampling{};
        for (auto& mode : sampling.addressMode) mode = cudaAddressModeBorder;
        sampling.filterMode = cudaFilterModePoint;
        sampling.readMode   = format == Format::unorm1 || format == Format::unorm4 ? cudaReadModeNormalizedFloat : cudaReadModeElementType;
        cudaCreateTextureObject(&point, &resource, &sampling, nullptr);
        if (format != Format::byte_uint) {
            for (auto& mode : sampling.addressMode) mode = border ? cudaAddressModeBorder : cudaAddressModeClamp;
            sampling.filterMode       = cudaFilterModeLinear;
            sampling.normalizedCoords = 1;
            cudaCreateTextureObject(&linear, &resource, &sampling, nullptr);
        }
    }
    FieldStorage::FieldStorage(FieldStorage&& other) noexcept
        : array(std::exchange(other.array, nullptr)),
          point(std::exchange(other.point, 0)),
          linear(std::exchange(other.linear, 0)),
          surface(std::exchange(other.surface, 0)) {}

    FieldStorage& FieldStorage::operator=(FieldStorage&& other) noexcept {
        std::swap(array, other.array);
        std::swap(point, other.point);
        std::swap(linear, other.linear);
        std::swap(surface, other.surface);
        return *this;
    }

    FieldStorage::~FieldStorage() noexcept {
        if (point) cudaDestroyTextureObject(point);
        if (linear) cudaDestroyTextureObject(linear);
        if (surface) cudaDestroySurfaceObject(surface);
        if (array) cudaFreeArray(array);
    }

    template <Format format, typename Value>
    __global__ void clear_values(Field<format> field, Value value) {
        int3 index = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        if (index.x >= field.size.x || index.y >= field.size.y || index.z >= field.size.z) return;
        if constexpr (format == Format::byte_uint || format == Format::word_uint) store(field, index, make_uint4(static_cast<unsigned int>(value.x), 0, 0, 0));
        else store(field, index, value);
    }
    template <Format format>
    void clear_field(Field<format> field, float4 value, ::cuda::stream_ref stream) {
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((field.size.x + 7) / 8, (field.size.y + 7) / 8, (field.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), clear_values<format, float4>, field, value);
    }

    template <Format format>
        requires (format == Format::byte_uint || format == Format::word_uint)
    void clear_field(Field<format> field, uint4 value, ::cuda::stream_ref stream) {
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((field.size.x + 7) / 8, (field.size.y + 7) / 8, (field.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), clear_values<format, uint4>, field, value);
    }
    template void clear_field(Field<Format::byte_uint>, uint4, ::cuda::stream_ref);
    template void clear_field(Field<Format::word_uint>, uint4, ::cuda::stream_ref);
    template void clear_field(Field<Format::half4>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::half1>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::byte_uint>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::word_uint>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::float1>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::float4>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::unorm1>, float4, ::cuda::stream_ref);
    template void clear_field(Field<Format::unorm4>, float4, ::cuda::stream_ref);

    Grid::Grid(int3 dimensions, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, int scale)
        : size(dimensions),
          upscale(scale),
          group_storage(::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), static_cast<std::size_t>((size.x + 7) / 8) * ((size.y + 7) / 8) * ((size.z + 7) / 8), ::cuda::no_init)),
          tile_storage(::cuda::make_buffer<unsigned int>(stream, pool.as_ref(), static_cast<std::size_t>((size.x + 15) / 16) * ((size.y + 15) / 16) * ((size.z + 15) / 16), ::cuda::no_init)) {
        state.velocity = create_field<Format::half4>(storage[0], size);
        state.scalars  = create_field<Format::half4>(storage[2], size, true);
        next.velocity  = create_field<Format::half4>(storage[1], size);
        next.scalars   = create_field<Format::half4>(storage[3], size, true);

        if (upscale > 1) {
            upscaled_scalars[0] = create_field<Format::half4>(storage[8], size * upscale, true);
            upscaled_scalars[1] = create_field<Format::half4>(storage[9], size * upscale, true);
        }
        extra_divergence = create_field<Format::half1>(storage[4], size);

        velocity_coarse  = create_field<Format::half4>(storage[5], (size + 3) / 4, true);
        vorticity_coarse = create_field<Format::half4>(storage[6], (size + 3) / 4, true);

        voxelization_groups = create_field<Format::unorm1>(storage[7], (size + 7) / 8, true);
        collision_groups    = {group_storage.data(), (size + 7) / 8};
        collision_tiles     = {tile_storage.data(), (size + 15) / 16};
    }
    void initialize_grid(Grid& grid, ::cuda::stream_ref stream) {
        for (auto field : {grid.state.velocity, grid.next.velocity, grid.state.scalars, grid.next.scalars, grid.velocity_coarse, grid.vorticity_coarse}) clear_field(field, make_float4(0, 0, 0, 0), stream);
        if (grid.upscale > 1)
            for (auto field : grid.upscaled_scalars) clear_field(field, make_float4(0, 0, 0, 0), stream);
        clear_field(grid.extra_divergence, make_float4(0, 0, 0, 0), stream);
        clear_field(grid.voxelization_groups, make_float4(0, 0, 0, 0), stream);
        clear_field(grid.collision_groups, make_float4(0, 0, 0, 0), stream);
        clear_field(grid.collision_tiles, make_float4(0, 0, 0, 0), stream);
    }
}
