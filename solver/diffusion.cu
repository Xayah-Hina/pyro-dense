/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-28
 */

#include "diffusion.cuh"
#include "grid_device.cuh"
#include <algorithm>
#include <cmath>
#include <cuda/launch>
#include <stdexcept>
namespace pyro {
    struct DiffusionParameters {
        Field<Format::half4> input;
        Field<Format::half4> output;
        int upper_bound;
        DiffusionCoefficients config;
    };
    template <int axis, int radius = 4>
    __global__ void diffuse_kernel(DiffusionParameters params) {
        // ============================================================================
        // Load the Convolution Halo
        // Expand the shared tile to 8 + 2 * radius along the pass axis.
        // Loads begin at index - radius on that axis. Outside samples contribute zero.
        // ============================================================================
        __shared__ uint2 values[axis == 2 ? 8 + 2 * radius : 8][axis == 1 ? 8 + 2 * radius : 8][axis == 0 ? 8 + 2 * radius : 8];
        __shared__ uint2 weights[radius + 1];
        uint3 local         = make_uint3(threadIdx.x, threadIdx.y, threadIdx.z);
        int3 index          = make_int3(blockIdx.x * 8 + threadIdx.x, blockIdx.y * 8 + threadIdx.y, blockIdx.z * 8 + threadIdx.z);
        unsigned int thread = threadIdx.x + 8 * (threadIdx.y + 8 * threadIdx.z);
        for (int i = 0; i <= radius / 4; ++i) {
            int3 input = index;
            component(input, axis) += -radius + 8 * i;
            uint3 tile = local;
            component(tile, axis) += 8 * i;
            if (i * 8 < radius && component(input, axis) < 0) values[tile.z][tile.y][tile.x] = make_uint2(0, 0);
            else if (i * 8 > radius && component(input, axis) >= params.upper_bound) values[tile.z][tile.y][tile.x] = make_uint2(0, 0);
            else {
                float4 value                   = load(params.input, input);
                values[tile.z][tile.y][tile.x] = make_uint2(pack_half(to_float2(value)), pack_half(swizzle<2, 3>(value)));
            }
        }

        // ============================================================================
        // Build Symmetric Gaussian Weights
        // weight[|i|] = exp(-i^2 / (2 * sigma^2)) / total_weight per channel.
        // Weights and tile values are packed as pairs of half-precision channels.
        // ============================================================================
        if (thread < radius + 1) {
            float4 weight   = params.config.reciprocal_total_weight * exp(float(thread * thread) * params.config.negative_reciprocal_half_sigma_squared);
            weights[thread] = make_uint2(pack_half(to_float2(weight)), pack_half(swizzle<2, 3>(weight)));
        }
        __threadfence_block();
        __syncthreads();

        // ============================================================================
        // Convolve One Axis
        // output[index] = sum(weight[|i|] * input[index + i * axis], i = -radius..radius).
        // ============================================================================
        float4 sum = make_float4(0, 0, 0, 0);
        for (int i = -radius; i <= radius; ++i) {
            uint3 tile = local;
            component(tile, axis) += radius + i;
            uint2 weight = weights[abs(i)];
            uint2 value  = values[tile.z][tile.y][tile.x];
            sum += to_float4(unpack_half(weight.x), unpack_half(weight.y)) * to_float4(unpack_half(value.x), unpack_half(value.y));
        }
        store(params.output, index, sum);
    }
    void Diffusion::reset() {
        variance = {};
        color_variance = velocity_variance = 0;
        passes.clear();
    }

    void Diffusion::prepare(const DiffusionConfig& config, float fps, float voxel_size, bool colored_smoke, int upscale) {
        this->passes.clear();

        // ============================================================================
        // Accumulate Diffusion Variance
        // variance += (speed / voxel_size)^2 / fps, capped at 160 voxel^2.
        // Consume a channel's accumulated variance once it reaches 0.0625 voxel^2.
        // ============================================================================
        float4 consumed;
        for (int channel = 0; channel < 4; ++channel) {
            float speed                  = component(config.speed, channel);
            auto& variance               = component(this->variance, channel);
            variance                     = std::min(variance + ((speed * speed / fps) / voxel_size) / voxel_size, 160.f);
            component(consumed, channel) = variance >= .0625f ? variance : 0;
            variance                     = std::max(variance - component(consumed, channel), 0.f);
        }
        float color = config.color_speed, velocity = config.velocity_speed;
        this->color_variance    = std::min(160.f, this->color_variance + ((color * color / fps) / voxel_size) / voxel_size);
        this->velocity_variance = std::min(160.f, this->velocity_variance + ((velocity * velocity / fps) / voxel_size) / voxel_size);
        color                   = this->color_variance >= .0625f ? this->color_variance : 0;
        velocity                = this->velocity_variance >= .0625f ? this->velocity_variance : 0;
        this->color_variance    = std::max(0.f, this->color_variance - color);
        this->velocity_variance = std::max(0.f, this->velocity_variance - velocity);

        // ============================================================================
        // Build Per-Field Convolution Passes
        // Multiply the variance by upscale^2 on the upscaled scalar field.
        // Split each channel into ceil(variance / 120.9780044555664) equal portions.
        // ============================================================================
        float4 low = colored_smoke ? make_float4(consumed.x, color, color, color) : consumed;
        for (int target = 0; target < (upscale > 1 ? 3 : 2); ++target) {
            float4 remaining = target == 0 ? make_float4(velocity, velocity, velocity, velocity) : low;
            if (target == 2)
                for (int channel = 0; channel < 4; ++channel) component(remaining, channel) = static_cast<float>(upscale) * component(remaining, channel) * static_cast<float>(upscale);
            std::array<int, 4> count;
            int passes = 0;
            float4 portion;
            for (int channel = 0; channel < 4; ++channel) {
                count[channel]              = static_cast<int>(std::ceil(component(remaining, channel) / 120.9780044555664f));
                passes                      = std::max(passes, count[channel]);
                component(portion, channel) = component(remaining, channel) / static_cast<float>(std::max(count[channel], 1));
            }

            // ============================================================================
            // Choose the Shared Convolution Radius
            // sigma = sqrt(max(variance, 0.01)) per channel.
            // Round up 4 * max(sigma) to a multiple of 4. The largest supported radius is 40.
            // ============================================================================
            for (int pass = 0; pass < passes; ++pass) {
                float4 denominator;
                float maximum_sigma = 0;
                for (int channel = 0; channel < 4; ++channel) {
                    float variance                  = std::min(component(portion, channel), component(remaining, channel));
                    float sigma                     = std::sqrt(std::max(variance, .01f));
                    component(denominator, channel) = (sigma + sigma) * sigma;
                    maximum_sigma                   = std::max(maximum_sigma, sigma);
                    component(remaining, channel)   = std::max(component(remaining, channel) - variance, 0.f);
                }
                int radius = (static_cast<int>(std::ceil(maximum_sigma * 4.f)) + 3) / 4 * 4;
                if (target == 0 && radius > 40) throw std::runtime_error("Velocity diffusion exceeds EmberGen's supported convolution radius of 40 voxels");
                radius = std::min(radius, 40);
                DiffusionCoefficients coefficients;

                // ============================================================================
                // Normalize the Discrete Gaussian
                // total_weight = sum(exp(-i^2 / (2 * sigma^2)), i = -radius..radius).
                // The velocity path uses a different floating-point summation order.
                // ============================================================================
                for (int channel = 0; channel < 4; ++channel) {
                    float denominator_channel = component(denominator, channel);
                    float total;
                    if (target == 0) {
                        total = std::exp(-static_cast<float>(radius * radius) / denominator_channel);
                        for (int i = -radius; i < radius; i += 2) total = std::exp(-static_cast<float>((i + 2) * (i + 2)) / denominator_channel) + (std::exp(-static_cast<float>((i + 1) * (i + 1)) / denominator_channel) + total);
                    } else {
                        total = 0;
                        for (int i = -radius; i <= radius; ++i) total += std::exp(-static_cast<float>(i * i) / denominator_channel);
                    }
                    component(coefficients.negative_reciprocal_half_sigma_squared, channel) = -1.f / denominator_channel;
                    component(coefficients.reciprocal_total_weight, channel)                = 1.f / total;
                }
                this->passes.push_back({target, radius, coefficients});
            }
        }
    }

    // ============================================================================
    // Three-Axis Diffusion Dispatch
    // X writes current to scratch, Y writes back, and Z writes to scratch.
    // Swap the handles so current refers to the final field.
    // ============================================================================
    void Diffusion::apply(Grid& grid, ::cuda::stream_ref stream) {
        for (const auto& pass : this->passes) {
            auto& current = pass.target == 0 ? grid.next.velocity : pass.target == 1 ? grid.state.scalars : grid.upscaled_scalars[0];
            auto& scratch = pass.target == 0 ? grid.state.velocity : pass.target == 1 ? grid.next.scalars : grid.upscaled_scalars[1];
            auto size     = current.size;
            auto launch   = [&]<int radius>() {
                auto configuration = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
                ::cuda::launch(stream, configuration, diffuse_kernel<0, radius>, DiffusionParameters{current, scratch, size.x, pass.coefficients});
                ::cuda::launch(stream, configuration, diffuse_kernel<1, radius>, DiffusionParameters{scratch, current, size.y, pass.coefficients});
                ::cuda::launch(stream, configuration, diffuse_kernel<2, radius>, DiffusionParameters{current, scratch, size.z, pass.coefficients});
                std::swap(current, scratch);
            };
            switch (pass.radius) {
            case 4: launch.template operator()<4>(); break;
            case 8: launch.template operator()<8>(); break;
            case 12: launch.template operator()<12>(); break;
            case 16: launch.template operator()<16>(); break;
            case 20: launch.template operator()<20>(); break;
            case 24: launch.template operator()<24>(); break;
            case 28: launch.template operator()<28>(); break;
            case 32: launch.template operator()<32>(); break;
            case 36: launch.template operator()<36>(); break;
            case 40: launch.template operator()<40>(); break;
            }
        }
    }
}
