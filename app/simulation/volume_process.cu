/*
 * Last Review: 2026-11-29
 * Last Update: 2026-11-28
 */

#include "volume_process.cuh"
#include <cuda/algorithm>
#include <cuda/launch>
#include <grid_device.cuh>
#include <math.cuh>
#include <scene_device.cuh>
namespace runtime::volume_kernels {
    using pyro::operator+;
    using pyro::operator-;
    using pyro::operator*;
    using pyro::operator/;
    struct OutputParameters {
        pyro::Field<pyro::Format::half4> input, output;
        const pyro::DistanceOp* masks;
        int mask_count;
        scene::VolumeOutput::Filter filter;
        float gain, cutoff, maximum, border_width, mask_feather, upscale;
    };

    __global__ void process(OutputParameters params) {
        const int3 index = make_int3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z);
        const int3 size = params.output.size;
        if (index.x >= size.x || index.y >= size.y || index.z >= size.z) return;
        const float3 center = pyro::to_float3(index) + .5f;
        const float3 uv = center / pyro::to_float3(size);
        float4 scalar = pyro::sample_linear(params.input, uv);

        // ============================================================================
        // Filter Output Density in the Source Grid
        // ============================================================================
        if (params.filter != scene::VolumeOutput::Filter::none) {
            const float3 delta = pyro::to_float3(1.f) / pyro::to_float3(params.input.size);
            const float3 offsets[]{make_float3(delta.x, 0, 0), make_float3(0, delta.y, 0), make_float3(0, 0, delta.z)};
            float sum = 2.f * scalar.x, peak = scalar.x;
            for (const auto& offset : offsets) {
                const float lo = pyro::sample_linear(params.input, uv - offset).x;
                const float hi = pyro::sample_linear(params.input, uv + offset).x;
                sum += lo + hi;
                peak = fmaxf(peak, fmaxf(lo, hi));
            }
            if (params.filter == scene::VolumeOutput::Filter::smooth) scalar.x = sum * .125f;
            else if (params.filter == scene::VolumeOutput::Filter::sharpen) scalar.x = 2.f * scalar.x - sum * .125f;
            else scalar.x = peak;
        }
        scalar.x = scalar.x < params.cutoff ? 0.f : fminf(params.maximum, fmaxf(0.f, scalar.x * params.gain));

        // ============================================================================
        // Intersect the Domain Feather and the Geometry Union
        // ============================================================================
        const float3 point = center / params.upscale;
        float coverage = 1.f;
        if (params.border_width > 0.f) {
            const float3 edge = pyro::min(center, pyro::to_float3(size) - center) / params.upscale;
            coverage = __saturatef(fminf(edge.x, fminf(edge.y, edge.z)) / params.border_width);
        }
        if (params.mask_count) {
            float distance = 1e30f;
            for (int i = 0; i < params.mask_count; ++i) {
                float3 speed{};
                distance = fminf(distance, pyro::evaluate_shape_distance(nullptr, 0.f, false, point, params.masks[i], speed));
            }
            coverage *= params.mask_feather > 0.f ? __saturatef(.5f - distance / params.mask_feather) : float(distance <= 0.f);
        }
        pyro::store(params.output, index, scalar * coverage);
    }
}

namespace runtime {
    VolumeProcess::VolumeProcess(pyro::Solver& solver)
        : mask_storage(solver.stream, solver.pool.as_ref()) {}

    // ============================================================================
    // Dispatch Base and Upscaled Output
    // Write output into the alternate scalar fields so display processing stays separate from solver state.
    // Fast upscaling reads base scalars again for the high-resolution output.
    // ============================================================================
    void VolumeProcess::process(pyro::Solver& solver) {
        if (!dirty) return;
        auto& grid   = solver.grid;
        auto& stream = solver.stream;
        if (masks.size() > mask_storage.size()) mask_storage = ::cuda::make_buffer<pyro::DistanceOp>(stream, solver.pool.as_ref(), masks.size(), ::cuda::no_init);
        if (!masks.empty()) ::cuda::copy_bytes(stream, ::cuda::std::span(masks.data(), masks.size()), ::cuda::std::span(mask_storage.data(), masks.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});

        auto dispatch = [&](auto input, auto output, float upscale) {
            const volume_kernels::OutputParameters params{input, output, mask_storage.data(), static_cast<int>(masks.size()), filter, gain, cutoff, maximum, border_width, mask_feather, upscale};
            const auto size = output.size;
            const auto launch = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
            ::cuda::launch(stream, launch, volume_kernels::process, params);
        };
        dispatch(grid.state.scalars, grid.next.scalars, 1.f);
        if (grid.upscale > 1) dispatch(solver.config.fast_upscaler ? grid.state.scalars : grid.upscaled_scalars[0], grid.upscaled_scalars[1], static_cast<float>(grid.upscale));
        ++version;
        dirty = false;
    }
}
