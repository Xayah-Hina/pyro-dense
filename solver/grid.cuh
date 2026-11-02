#ifndef PYRO_GRID_CUH
#define PYRO_GRID_CUH

#include <array>
#include <cuda/buffer>
#include <cuda/memory_pool>
#include <cuda/stream>
#include <cuda_fp16.h>
#include <cuda_runtime.h>

namespace pyro {

    enum struct Format { half4, half1, byte_uint, word_uint, float1, float4, unorm1, unorm4 };

    template <Format storage_format>
    struct Field {
        static constexpr Format format = storage_format;
        cudaTextureObject_t point{};
        cudaTextureObject_t linear{};
        cudaSurfaceObject_t surface{};
        int3 size{};
    };

    template <>
    struct Field<Format::word_uint> {
        static constexpr Format format = Format::word_uint;
        unsigned int* words{};
        int3 size{};
    };

    struct FieldStorage {
        cudaArray_t array{};
        cudaTextureObject_t point{};
        cudaTextureObject_t linear{};
        cudaSurfaceObject_t surface{};

        FieldStorage() = default;
        FieldStorage(int3 size, Format format, bool border, bool layered = false);
        FieldStorage(const FieldStorage&)            = delete;
        FieldStorage& operator=(const FieldStorage&) = delete;
        FieldStorage(FieldStorage&& other) noexcept;
        FieldStorage& operator=(FieldStorage&& other) noexcept;
        ~FieldStorage() noexcept;
    };

    template <Format format>
    Field<format> create_field(FieldStorage& storage, int3 size, bool border = false, bool layered = false) {
        storage = FieldStorage(size, format, border, layered);
        return {storage.point, storage.linear, storage.surface, size};
    }

    template <Format format>
    void clear_field(Field<format> field, float4 value, ::cuda::stream_ref stream);

    template <Format format>
        requires (format == Format::byte_uint || format == Format::word_uint)
    void clear_field(Field<format> field, uint4 value, ::cuda::stream_ref stream);

    struct Fields {
        Field<Format::half4> velocity;
        Field<Format::half4> scalars;
    };

    struct Grid {
        const int3 size;
        const int upscale;
        std::array<Field<Format::half4>, 2> upscaled_scalars;

        Fields state;
        Fields next;

        Field<Format::half1> extra_divergence;

        Field<Format::half4> velocity_coarse;
        Field<Format::half4> vorticity_coarse;

        Field<Format::unorm1> voxelization_groups;
        Field<Format::word_uint> collision_groups;
        Field<Format::word_uint> collision_tiles;

        Grid(int3 size, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, int upscale = 1);
        Grid(const Grid&)            = delete;
        Grid& operator=(const Grid&) = delete;

    private:
        std::array<FieldStorage, 10> storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> group_storage;
        ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> tile_storage;
    };

    void initialize_grid(Grid& grid, ::cuda::stream_ref stream);

}
#endif
