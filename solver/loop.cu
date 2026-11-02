#include "loop.cuh"
#include "grid_device.cuh"
#include <cuda/launch>
namespace pyro {
    Loop::Loop(int3 size, ::cuda::stream_ref stream) {
        interval.velocity = create_field<Format::half4>(storage[0], size);
        interval.scalars = create_field<Format::half4>(storage[1], size, true);
        synchronized.velocity = create_field<Format::half4>(storage[2], size);
        synchronized.scalars = create_field<Format::half4>(storage[3], size, true);
        for (auto field : {interval.velocity, interval.scalars, synchronized.velocity, synchronized.scalars}) clear_field(field, make_float4(0, 0, 0, 0), stream);
    }
    template <bool swap>
    __global__ void copy_or_swap(Fields input, Fields output) {
        int3 index = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 8 + threadIdx.z);
        if (index.x >= input.velocity.size.x || index.y >= input.velocity.size.y || index.z >= input.velocity.size.z) return;
        auto velocity = surf3Dread<ushort4>(input.velocity.surface, index.x * sizeof(ushort4), index.y, index.z);
        auto scalars = surf3Dread<ushort4>(input.scalars.surface, index.x * sizeof(ushort4), index.y, index.z);
        if constexpr (swap) {
            auto other_velocity = surf3Dread<ushort4>(output.velocity.surface, index.x * sizeof(ushort4), index.y, index.z);
            auto other_scalars = surf3Dread<ushort4>(output.scalars.surface, index.x * sizeof(ushort4), index.y, index.z);
            surf3Dwrite(other_velocity, input.velocity.surface, index.x * sizeof(ushort4), index.y, index.z);
            surf3Dwrite(other_scalars, input.scalars.surface, index.x * sizeof(ushort4), index.y, index.z);
        }
        surf3Dwrite(velocity, output.velocity.surface, index.x * sizeof(ushort4), index.y, index.z);
        surf3Dwrite(scalars, output.scalars.surface, index.x * sizeof(ushort4), index.y, index.z);
    }
    void copy_loop_fields(Fields input, Fields output, ::cuda::stream_ref stream) {
        auto size = input.velocity.size;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_or_swap<false>, input, output);
    }
    void swap_loop_fields(Fields first, Fields second, ::cuda::stream_ref stream) {
        auto size = first.velocity.size;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), copy_or_swap<true>, first, second);
    }
    __global__ void blend_values(Fields first, Fields second, Fields output, float weight) {
        int3 index = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 8 + threadIdx.z);
        if (index.x >= first.velocity.size.x || index.y >= first.velocity.size.y || index.z >= first.velocity.size.z) return;
        store(output.velocity, index, mix(load(first.velocity, index), load(second.velocity, index), weight));
        store(output.scalars, index, mix(load(first.scalars, index), load(second.scalars, index), weight));
    }
    void blend_loop_fields(Fields first, Fields second, Fields output, float weight, ::cuda::stream_ref stream) {
        auto size = first.velocity.size;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), blend_values, first, second, output, weight);
    }
}
