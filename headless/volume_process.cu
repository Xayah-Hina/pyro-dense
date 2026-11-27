/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-27
 */

#include "volume_process.cuh"
#include <algorithm>
#include <cuda/algorithm>
#include <cuda/launch>
#include <grid_device.cuh>
#include <math.cuh>
#include <ranges>
#include <scene_device.cuh>
namespace headless::volume_kernels {
    using pyro::operator+;
    using pyro::operator-;
    using pyro::operator*;
    using pyro::operator/;
    using pyro::operator+=;
    using pyro::operator*=;
    using pyro::operator/=;

    struct OutputParameters {
        pyro::Field<pyro::Format::half4> x_input{};
        pyro::Field<pyro::Format::half4> velocity_input{};
        pyro::Field<pyro::Format::half4> x_output{};
        pyro::Field<pyro::Format::float1> curves_texture{};
        const pyro::DistanceOp* ops_masks{};
        int mask_count{};
        const pyro::Particle* part{};
        float dt{};
        float time_in_seconds{};
        float upscale{1.f};
        OutputConfig config;

        __device__ __forceinline__ float mask_distance(float3 p) const;
        __device__ __forceinline__ float modulation_noise(int3 index, int i) const;
        __device__ __forceinline__ float4 sample_input_tricubic(float3 uvw, float3 resolution) const;
    };

    // ============================================================================
    // Output Mask Shape Queries
    // The shape stack returns a signed distance in base-grid units.
    // ============================================================================
    __device__ __forceinline__ float OutputParameters::mask_distance(float3 p) const {
        // ============================================================================
        // Reduce the Mask Shape Stack
        // Primitives push a distance. Modifiers update the top entry. Blends reduce the top two entries.
        // ============================================================================
        float3 extra_speed;
        float stack_dist[2];
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;
        for (int i = 0; i < mask_count; ++i) {
            pyro::DistanceOp op = ops_masks[i];
            if (op.type < 99) {
                float dist            = pyro::evaluate_shape_distance(part, time_in_seconds, false, p, op, extra_speed);
                dist                  = __fadd_rn(__fmaf_rn(-1.0f, 1000.0f, dist), 1000.0f);
                stack_dist[stack_len] = dist;
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist           = stack_dist[stack_len - 1];
                float dist_2              = pyro::signed_distance_distance_op_modifier(p, op, orig_dist, extra_speed);
                stack_dist[stack_len - 1] = dist_2;
            } else if (op.type < 299) {
                float orig_dist0          = stack_dist[stack_len - 2];
                float orig_dist1          = stack_dist[stack_len - 1];
                float dist_3              = pyro::signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                stack_dist[stack_len - 2] = dist_3;
                stack_len--;
            }
        }
        if (stack_len == 0) return dist_all;
        dist_all = stack_dist[0];
        return dist_all;
    }

    // ============================================================================
    // Noise Modulation
    // Evaluate each octave through its curve, then multiply the centered octave factors.
    // ============================================================================
    __device__ __forceinline__ float OutputParameters::modulation_noise(int3 index, int i) const {
        float3 coordinates = pyro::to_float3(config.modulation_noise_position[i]) + pyro::to_float3(index) / upscale;
        float time_offset  = (float(pyro::component(config.modulation_noise_seed, i) & 0xFFFF));
        float frequency    = 1.0f;
        float amplitude    = 1.0f;
        int octaves        = pyro::component(config.modulation_noise_octaves, i);
        float phase        = 1.0f;
        float noise        = 1.0f;

        // ============================================================================
        // Compose Noise Octaves
        // noise *= 1 + amplitude * (2 * curve(sample) - 1), starting at 1.
        // Rotate and translate the sample coordinates between octaves. Scale frequency and amplitude independently.
        // ============================================================================
        for (float oi = 0; oi < octaves; oi++) {
            coordinates     = pyro::noise_rotation * coordinates;
            float new_value = pyro::noise_in4_d_out1_d(pyro::to_float4(coordinates * frequency * pyro::component(config.modulation_noise_size, i), (time_offset + time_in_seconds * phase) * pyro::component(config.modulation_noise_speed, i) * frequency), false);
            float curve     = pyro::sample_curve(curves_texture, pyro::clamp(new_value, 0.0f, 1.0f), pyro::component(config.modulation_per_octave_ramp, i));
            new_value       = __fmaf_rn(__fmul_rn(curve, amplitude), 2.f, -amplitude);
            noise           = __fmaf_rn(noise, new_value, noise);
            amplitude *= pyro::component(config.modulation_noise_gain, i);
            frequency *= pyro::component(config.modulation_noise_lacunarity, i);
            phase -= 0.01f;
            coordinates += make_float3(10.0f, -8.0f, 6.0f);
        }
        noise *= 0.5f;
        return noise;
    }

    // ============================================================================
    // Tricubic Upscaling
    // Evaluate a separable cubic B-spline using two trilinear sample positions per axis.
    // ============================================================================
    __device__ __forceinline__ float4 OutputParameters::sample_input_tricubic(float3 uvw, float3 resolution) const {
        // ============================================================================
        // Locate the Spline Stencil
        // grid = uvw * resolution - 0.5. The four texels per axis are floor(grid) + {-1, 0, 1, 2}.
        // ============================================================================
        float3 inverse     = 1.f / resolution;
        float3 grid        = make_float3(__fmaf_rn(uvw.x, resolution.x, -.5f), __fmaf_rn(uvw.y, resolution.y, -.5f), __fmaf_rn(uvw.z, resolution.z, -.5f));
        float3 index       = pyro::floor(grid);
        float3 fraction    = grid - index;
        float3 one         = 1.f - fraction;
        float3 one_squared = one * one;
        float3 squared     = fraction * fraction;

        // ============================================================================
        // Combine Adjacent Spline Weights
        // For t = fraction and u = 1 - t, the weights in increasing texel order are:
        // w0 = u^3 / 6, w1 = 2/3 - t^2 * (2 - t) / 2.
        // w2 = 2/3 - u^2 * (2 - u) / 2, w3 = t^3 / 6.
        // g0 = w0 + w1 and g1 = w2 + w3.
        // h0 = index - 0.5 + w1 / g0 and h1 = index + 1.5 + w3 / g1 in texture space.
        // ============================================================================
        float3 g0, g1, h0, h1;
#pragma unroll
        for (int i = 0; i < 3; ++i) {
            float w1               = __fmaf_rn(-.5f, __fmul_rn(pyro::component(squared, i), 2.f - pyro::component(fraction, i)), 2.f / 3.f);
            float w3               = __fmul_rn(1.f / 6.f, __fmul_rn(pyro::component(squared, i), pyro::component(fraction, i)));
            pyro::component(g0, i) = __fmaf_rn(__fmul_rn(pyro::component(one_squared, i), pyro::component(one, i)), 1.f / 6.f, w1);
            pyro::component(g1, i) = __fadd_rn(__fmaf_rn(-.5f, __fmul_rn(pyro::component(one_squared, i), 2.f - pyro::component(one, i)), w3), 2.f / 3.f);
            pyro::component(h0, i) = __fadd_rn(__fmaf_rn(w1, pyro::native_reciprocal(pyro::component(g0, i)), pyro::component(index, i)), -.5f);
            pyro::component(h1, i) = __fadd_rn(__fmaf_rn(w3, pyro::native_reciprocal(pyro::component(g1, i)), pyro::component(index, i)), 1.5f);
        }

        // ============================================================================
        // Recombine the Eight Trilinear Samples
        // Sample all combinations of h0 and h1, then blend along Y, X, and Z using g0 and g1.
        // ============================================================================
        float4 v000 = pyro::sample_linear(x_input, h0 * inverse);
        float4 v111 = pyro::sample_linear(x_input, h1 * inverse);
        float4 v100 = pyro::sample_linear(x_input, make_float3(h1.x, h0.y, h0.z) * inverse);
        float4 v011 = pyro::sample_linear(x_input, make_float3(h0.x, h1.y, h1.z) * inverse);
        float4 v010 = pyro::sample_linear(x_input, make_float3(h0.x, h1.y, h0.z) * inverse);
        float4 v101 = pyro::sample_linear(x_input, make_float3(h1.x, h0.y, h1.z) * inverse);
        float4 v110 = pyro::sample_linear(x_input, make_float3(h1.x, h1.y, h0.z) * inverse);
        float4 v001 = pyro::sample_linear(x_input, make_float3(h0.x, h0.y, h1.z) * inverse);
        v000        = pyro::mix(v010, v000, g0.y);
        v100        = pyro::mix(v110, v100, g0.y);
        v001        = pyro::mix(v011, v001, g0.y);
        v101        = pyro::mix(v111, v101, g0.y);
        v000        = pyro::mix(v100, v000, g0.x);
        v001        = pyro::mix(v101, v001, g0.x);
        return pyro::mix(v001, v000, g0.z);
    }

    // ============================================================================
    // Volume Output Kernel
    // Read a scalar sample, apply the selected filter and ordered modulation, then write the display field.
    // ============================================================================
    template <bool fast_upscaling>
    __global__ void mask(OutputParameters params) {
        float3 volume_size          = pyro::to_float3(params.x_input.size);
        float3 original_volume_size = volume_size;
        int3 index                  = pyro::to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float3 uvw;
        float4 val;

        // ============================================================================
        // Choose the Scalar Sampling Grid
        // Fast upscaling reconstructs from the base field. The regular path reads the supplied grid directly.
        // ============================================================================
        if constexpr (fast_upscaling) {
            volume_size *= params.upscale;
            uvw = (pyro::to_float3(index) + .5f * params.upscale) / volume_size;
            val = params.sample_input_tricubic(uvw, original_volume_size);
        } else {
            original_volume_size = volume_size / params.upscale;
            uvw                  = (pyro::to_float3(index) + .5f) / volume_size;
            val                  = pyro::load(params.x_input, index);
        }
        float4 pre_processed_val = val;
        switch (params.config.volume_post_process) {
        case 0: break;

        // ============================================================================
        // Motion Blur
        // Sample eight pairs along opposite velocity offsets plus the center.
        // Blend the box, neighbor maximum, and Gaussian responses in that order.
        // ============================================================================
        case 1:
            {
                float gaussian[9]      = {0.08745f, 0.085724f, 0.080748f, 0.073088f, 0.06357f, 0.05313f, 0.042669f, 0.032928f, 0.024418f};
                float count            = 8;
                float weight           = 1.0f / (1 + 2 * count);
                float4 sumval          = val;
                float4 sumval_weighted = make_float4(__fmul_rn(val.x, gaussian[0]), __fmul_rn(val.y, gaussian[0]), __fmul_rn(val.z, gaussian[0]), __fmul_rn(val.w, gaussian[0]));
                float4 maxval          = pyro::to_float4(0.0f);
                float3 velocity        = pyro::to_float3(pyro::sample_linear(params.velocity_input, uvw)) * params.config.motionblur_intensity;
                velocity *= 1.0f / 17.0f;
                for (int i = 1; i < count + 1; i++) {
                    float4 val1     = pyro::sample_linear(params.x_input, uvw + params.dt * velocity * float(i));
                    float4 val2     = pyro::sample_linear(params.x_input, uvw - params.dt * velocity * float(i));
                    float4 pair     = val1 + val2;
                    sumval_weighted = make_float4(__fmaf_rn(pair.x, gaussian[i], sumval_weighted.x), __fmaf_rn(pair.y, gaussian[i], sumval_weighted.y), __fmaf_rn(pair.z, gaussian[i], sumval_weighted.z), __fmaf_rn(pair.w, gaussian[i], sumval_weighted.w));
                    sumval += val1 + val2;
                    maxval = pyro::max(pyro::max(maxval, val1), val2);
                }
                val = pyro::mix(val, sumval * weight, params.config.weight_box);
                val = pyro::mix(val, maxval, params.config.weight_max);
                val = pyro::mix(val, sumval_weighted, params.config.weight_gaussian);
            }
            break;

        // ============================================================================
        // Sharpening
        // Blend toward a normalized blur and clamp to zero. A negative blend weight sharpens.
        // Fast upscaling uses a 27-tap stencil. The regular path uses six off-axis taps and the center.
        // ============================================================================
        case 2:
            if constexpr (fast_upscaling) {
                float3 pixel_size = 2.0f / original_volume_size;
                float4 blurred    = val * 3.0f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, 0, 0)) * 2.25f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, 0, 0)) * 2.25f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, pixel_size.y, 0)) * 2.25f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, -pixel_size.y, 0)) * 2.25f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, 0, pixel_size.z)) * 2.25f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, 0, -pixel_size.z)) * 2.25f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, 0, pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, 0, pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, pixel_size.y, pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, -pixel_size.y, pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, pixel_size.y, 0)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, pixel_size.y, 0)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, -pixel_size.y, 0)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, -pixel_size.y, 0)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, 0, -pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, 0, -pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, pixel_size.y, -pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(0, -pixel_size.y, -pixel_size.z)) * 1.5f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, pixel_size.y, pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, pixel_size.y, pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, -pixel_size.y, pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, -pixel_size.y, pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, pixel_size.y, -pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, pixel_size.y, -pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(pixel_size.x, -pixel_size.y, -pixel_size.z)) * .75f;
                blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-pixel_size.x, -pixel_size.y, -pixel_size.z)) * .75f;
                blurred /= (0.75f * 8 + 1.5f * 12 + 6 * 2.25f + 3.0f);
                val = pyro::max(pyro::to_float4(0.f), pyro::mix(val, blurred, params.config.weight_sharpen));
            } else {
                {
                    float3 pixel_size = 1.0f / original_volume_size;
                    float3 coords     = make_float3(1.41f, 1.168f, 1.168f) * pixel_size;
                    float4 blurred    = val * 3.4641f;
                    blurred += pyro::sample_linear(params.x_input, uvw + make_float3(coords.x, coords.y, coords.z)) * 1.91f;
                    blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-coords.x, -coords.y, -coords.z)) * 1.91f;
                    blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-coords.y, coords.x, coords.z)) * 1.91f;
                    blurred += pyro::sample_linear(params.x_input, uvw + make_float3(coords.y, -coords.x, -coords.z)) * 1.91f;
                    blurred += pyro::sample_linear(params.x_input, uvw + make_float3(coords.z, -coords.y, coords.x)) * 1.91f;
                    blurred += pyro::sample_linear(params.x_input, uvw + make_float3(-coords.z, coords.y, -coords.x)) * 1.91f;
                    blurred /= (3.4641f + 6.0f * 1.91f);
                    val = pyro::max(pyro::to_float4(0.0f), pyro::mix(val, blurred, params.config.weight_sharpen / params.upscale));
                }
            }
            break;

        // ============================================================================
        // Dilation
        // Take a per-channel neighborhood maximum and blend it with the center value.
        // The regular path attenuates farther taps according to softness.
        // ============================================================================
        case 3:
            {
                float4 mval         = val;
                float3 pixel_size_2 = 1.0f / volume_size;
                if constexpr (fast_upscaling) {
                    for (float3 offset : {make_float3(1.0575f, .876f, .876f), make_float3(1.76249993f, 1.46000004f, 1.46000004f)}) {
                        float3 coordinates = offset * pixel_size_2;
                        mval               = pyro::max(mval, params.sample_input_tricubic(uvw + coordinates, original_volume_size));
                        mval               = pyro::max(mval, params.sample_input_tricubic(uvw - coordinates, original_volume_size));
                        mval               = pyro::max(mval, params.sample_input_tricubic(uvw + make_float3(-coordinates.y, coordinates.x, coordinates.z), original_volume_size));
                        mval               = pyro::max(mval, params.sample_input_tricubic(uvw + make_float3(coordinates.y, -coordinates.x, -coordinates.z), original_volume_size));
                        mval               = pyro::max(mval, params.sample_input_tricubic(uvw + make_float3(coordinates.z, -coordinates.y, coordinates.x), original_volume_size));
                        mval               = pyro::max(mval, params.sample_input_tricubic(uvw + make_float3(-coordinates.z, coordinates.y, -coordinates.x), original_volume_size));
                    }
                } else {
                    float weight_diag    = pyro::max(0, pyro::mix(1.0f, .75f, params.config.dilate_softness));
                    float weight_n_neigh = pyro::max(0, pyro::mix(1.0f, .5f, params.config.dilate_softness));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(1, 0, 0)));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, 1, 0)));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, -1, 0)));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, 0, 1)));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(-1, 0, 0)));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, 0, -1)));
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(1, 1, 1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(-1, 1, 1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(1, -1, 1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(-1, -1, 1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(1, 1, -1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(-1, 1, -1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(1, -1, -1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(-1, -1, -1)) * weight_diag);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(2, 0, 0)) * weight_n_neigh);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(-2, 0, 0)) * weight_n_neigh);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, 2, 0)) * weight_n_neigh);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, -2, 0)) * weight_n_neigh);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, 0, 2)) * weight_n_neigh);
                    mval                 = pyro::max(mval, pyro::load(params.x_input, index + make_int3(0, 0, -2)) * weight_n_neigh);
                }
                val = pyro::max(pyro::mix(val, mval, params.config.weight_dilate), pyro::to_float4(0.0f));
            }
            break;
        }

        // ============================================================================
        // Build Border and Shape Masks
        // Multiply six linear face ramps and raise the result to border_mask_ramp.
        // The separate shape mask maps signed distance from +10 to -10 onto [0, 1].
        // ============================================================================
        float4 mask = pyro::to_float4(1.0f);
        {
            const float epsilon_thickness = 0.01f;
            float thickness               = epsilon_thickness;
            float local_mask              = 1.0f;
            thickness                     = params.config.x_minus_width + epsilon_thickness;
            local_mask *= pyro::clamp((uvw.x - params.config.x_minus_border) / thickness, 0.f, 1.f);
            thickness = params.config.y_minus_width + epsilon_thickness;
            local_mask *= pyro::clamp((uvw.y - params.config.y_minus_border) / thickness, 0.f, 1.f);
            thickness = params.config.z_minus_width + epsilon_thickness;
            local_mask *= pyro::clamp((uvw.z - params.config.z_minus_border) / thickness, 0.f, 1.f);
            thickness           = params.config.x_plus_width + epsilon_thickness;
            float inverse_width = pyro::native_reciprocal(thickness);
            local_mask *= pyro::clamp(__fmaf_rn(-uvw.x - params.config.x_plus_border, inverse_width, inverse_width), 0.f, 1.f);
            thickness     = params.config.y_plus_width + epsilon_thickness;
            inverse_width = pyro::native_reciprocal(thickness);
            local_mask *= pyro::clamp(__fmaf_rn(-uvw.y - params.config.y_plus_border, inverse_width, inverse_width), 0.f, 1.f);
            thickness     = params.config.z_plus_width + epsilon_thickness;
            inverse_width = pyro::native_reciprocal(thickness);
            local_mask *= pyro::clamp(__fmaf_rn(-uvw.z - params.config.z_plus_border, inverse_width, inverse_width), 0.f, 1.f);
            mask = pyro::swizzle<0, 0, 0, 0>(pyro::pow(local_mask, params.config.border_mask_ramp));
        }
        float modulation_mask = 1.0f;
        int3 sindex           = pyro::to_int3((pyro::to_float3(index) + pyro::to_float3(0.5f)) / params.upscale);
        if (params.mask_count > 0) {
            float sd_fmask = params.mask_distance(pyro::to_float3(sindex));
            modulation_mask *= pyro::clamp((sd_fmask - 10.0f) / -20.0f, 0.0f, 1.0f);
        }
        mask.y = pyro::mix(1.0f, mask.y, params.config.colored_smoke_mode);

        // ============================================================================
        // Modulate Output Channels
        // Mask and source inputs may read the current value, the value before modulation, or the unfiltered sample.
        // ============================================================================
        float velocity_magnitude  = 0.0f;
        float vorticity_magnitude = 0.0f;
        if (params.config.modulation_count > 0) {
            // ============================================================================
            // Measure Speed and Vorticity
            // Speed is |velocity|. Vorticity is half the norm of the curl built from opposite-neighbor differences.
            // ============================================================================
            float4 full_velocity = pyro::sample_linear(params.velocity_input, uvw);
            velocity_magnitude   = pyro::length(pyro::to_float3(full_velocity));
            float3 dx            = pyro::to_float3(pyro::sample_offset(params.velocity_input, uvw, make_int3(+1, 0, 0))) - pyro::to_float3(pyro::sample_offset(params.velocity_input, uvw, make_int3(-1, 0, 0)));
            float3 dy            = pyro::to_float3(pyro::sample_offset(params.velocity_input, uvw, make_int3(0, +1, 0))) - pyro::to_float3(pyro::sample_offset(params.velocity_input, uvw, make_int3(0, -1, 0)));
            float3 dz            = pyro::to_float3(pyro::sample_offset(params.velocity_input, uvw, make_int3(0, 0, +1))) - pyro::to_float3(pyro::sample_offset(params.velocity_input, uvw, make_int3(0, 0, -1)));
            float3 curl          = make_float3(dy.z - dz.y, dz.x - dx.z, dx.y - dy.x);
            vorticity_magnitude  = 0.5f * pyro::length(curl);
        }
        float4 original_val   = val;
        float next_modulation = 1.0f;
        for (int i_2 = 0; i_2 < params.config.modulation_count; i_2++) {
            float modulation         = 0.0f;
            int source               = pyro::component(params.config.modulation_source_combustion, i_2);
            int mask_2               = pyro::component(params.config.modulation_mask_source, i_2);
            float constant_amplitude = pyro::component(params.config.modulation_constant_amplitude, i_2);
            float masking            = 1.0f;
            float noise              = 1.0f;
            if (mask_2 == 17 || source == 16) noise = params.modulation_noise(index, i_2);
            switch (mask_2) {
            case 0: break;
            case 1: masking = val.x; break;
            case 2: masking = val.y / params.config.max_temperature; break;
            case 3: masking = val.z; break;
            case 4: masking = val.w; break;
            case 5: masking = velocity_magnitude; break;
            case 6: masking = vorticity_magnitude; break;
            case 7: masking = uvw.z; break;
            case 8: masking = original_val.x; break;
            case 9: masking = original_val.y / params.config.max_temperature; break;
            case 10: masking = original_val.z; break;
            case 11: masking = original_val.w; break;
            case 12: masking = pre_processed_val.x; break;
            case 13: masking = pre_processed_val.y / params.config.max_temperature; break;
            case 14: masking = pre_processed_val.z; break;
            case 15: masking = pre_processed_val.w; break;
            case 16: masking = modulation_mask; break;
            case 17: masking = noise; break;
            }

            // ============================================================================
            // Normalize and Remap the Mask
            // Map the configured range onto [0, 1], then evaluate the mask curve.
            // ============================================================================
            masking = pyro::clamp((masking - pyro::component(params.config.modulation_mask_min, i_2)) / (pyro::component(params.config.modulation_mask_max, i_2) - pyro::component(params.config.modulation_mask_min, i_2)), 0.0f, 1.0f);
            masking = mask_2 == 0 ? 1.0f : pyro::sample_curve(params.curves_texture, masking, pyro::component(params.config.modulation_mask_ramp, i_2));
            switch (source) {
            case 0: modulation = val.x; break;
            case 1: modulation = val.y / params.config.max_temperature; break;
            case 2: modulation = val.z; break;
            case 3: modulation = val.w; break;
            case 4: modulation = velocity_magnitude; break;
            case 5: modulation = vorticity_magnitude; break;
            case 6: modulation = uvw.z; break;
            case 7: modulation = original_val.x; break;
            case 8: modulation = original_val.y / params.config.max_temperature; break;
            case 9: modulation = original_val.z; break;
            case 10: modulation = original_val.w; break;
            case 11: modulation = pre_processed_val.x; break;
            case 12: modulation = pre_processed_val.y / params.config.max_temperature; break;
            case 13: modulation = pre_processed_val.z; break;
            case 14: modulation = pre_processed_val.w; break;
            case 15: modulation = modulation_mask; break;
            case 16: modulation = noise; break;
            case 17: modulation = constant_amplitude; break;
            }

            // ============================================================================
            // Remap the Source and Blend Its Target
            // Remap the source through its curve and intensity range, then apply the target operation.
            // val = mix(before_val, modified_val, masking), using the remapped target mask.
            // ============================================================================
            modulation        = pyro::clamp((modulation - pyro::component(params.config.modulation_source_min, i_2)) / (pyro::component(params.config.modulation_source_max, i_2) - pyro::component(params.config.modulation_source_min, i_2)), 0.0f, 1.0f);
            float base_value  = pyro::sample_curve(params.curves_texture, modulation, pyro::component(params.config.modulation_source_ramp, i_2));
            modulation        = next_modulation * base_value;
            modulation        = pyro::component(params.config.modulation_min_intensity, i_2) + (pyro::component(params.config.modulation_max_intensity, i_2) - pyro::component(params.config.modulation_min_intensity, i_2)) * modulation;
            next_modulation   = 1.0f;
            int target        = pyro::component(params.config.modulation_target_combustion, i_2);
            float4 before_val = val;
            switch (target) {
            case 0: val.x = modulation; break;
            case 1: val.y = modulation * params.config.max_temperature; break;
            case 2: val.w = modulation; break;
            case 3: val.z = modulation; break;
            case 4: pyro::set_swizzle<0, 3>(val, pyro::swizzle<0, 0>(modulation)); break;
            case 5: val = pyro::swizzle<0, 0, 0, 0>(modulation); break;
            case 10: val.x += modulation; break;
            case 11: val.y += modulation * params.config.max_temperature; break;
            case 12: val.w += modulation; break;
            case 13: val.z += modulation; break;
            case 14: pyro::set_swizzle<0, 3>(val, pyro::swizzle<0, 3>(val) + (pyro::swizzle<0, 0>(modulation))); break;
            case 15: val += pyro::swizzle<0, 0, 0, 0>(modulation); break;
            case 20: val.x = pyro::min(modulation, val.x); break;
            case 21: val.y = pyro::min(modulation * params.config.max_temperature, val.y); break;
            case 22: val.w = pyro::min(modulation, val.w); break;
            case 23: val.z = pyro::min(modulation, val.z); break;
            case 24: pyro::set_swizzle<0, 3>(val, pyro::min(pyro::swizzle<0, 0>(modulation), pyro::swizzle<0, 3>(val))); break;
            case 25: val = pyro::min(pyro::swizzle<0, 0, 0, 0>(modulation), val); break;
            case 30: val.x = pyro::max(modulation, val.x); break;
            case 31: val.y = pyro::max(modulation * params.config.max_temperature, val.y); break;
            case 32: val.w = pyro::max(modulation, val.w); break;
            case 33: val.z = pyro::max(modulation, val.z); break;
            case 34: pyro::set_swizzle<0, 3>(val, pyro::max(pyro::swizzle<0, 0>(modulation), pyro::swizzle<0, 3>(val))); break;
            case 35: val = pyro::max(pyro::swizzle<0, 0, 0, 0>(modulation), val); break;
            case 40: val.x *= modulation; break;
            case 41: val.y *= modulation; break;
            case 42: val.w *= modulation; break;
            case 43: val.z *= modulation; break;
            case 44: pyro::set_swizzle<0, 3>(val, pyro::swizzle<0, 3>(val) * (modulation)); break;
            case 45: val *= modulation; break;
            }
            masking = pyro::component(params.config.modulation_target_mask_min, i_2) + masking * (pyro::component(params.config.modulation_target_mask_max, i_2) - pyro::component(params.config.modulation_target_mask_min, i_2));
            val     = pyro::mix(before_val, val, masking);
        }

        // ============================================================================
        // Scale Densities and Write Output
        // Apply per-channel scale and minimum, then mask the result or show the mask as smoke.
        // ============================================================================
        val   = pyro::max(pyro::to_float4(0.0f), val);
        val.x = pyro::clamp(val.x * params.config.smoke_density_scale - params.config.smoke_density_min, 0.0f, params.config.smoke_density_clamp);
        val.z = pyro::max(0.0f, val.z * params.config.fuel_density_scale - params.config.fuel_density_min);
        val.w = pyro::max(0.0f, val.w * params.config.flames_density_scale - params.config.flames_density_min);
        val   = pyro::max(pyro::to_float4(0.0f), val * mask);
        pyro::store(params.x_output, index, val);
    }
}

namespace headless {
    VolumeProcess::VolumeProcess(pyro::Solver& solver)
        : mask_storage(solver.stream, solver.pool.as_ref()) {}

    void VolumeProcess::configure(const node::Graph& graph, const node::Plan& plan, const node::Evaluation& values, double voxel_size, bool colored_smoke, bool bake_curves) {
        auto& output = config;
        output       = {};

        // ============================================================================
        // Prepare Volume Curves and Output Settings
        // ============================================================================
        if (bake_curves) {
            for (int row = 0; row < 12; ++row)
                for (int x = 0; x < 256; ++x) samples[row * 256 + x] = static_cast<float>(x / 255.0);
            curves_dirty = true;
        }
        for (auto index : std::views::reverse(plan.order)) {
            const auto& item = graph.nodes[index];
            if (item.kind != node::Kind::output || !item.enabled) continue;
            auto read                  = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
            auto number                = [&](std::string_view key) { return std::get<double>(read(key)); };
            output.volume_post_process = std::get<int>(read("volume_post_process"));
            output.border_mask_ramp    = static_cast<float>(number("border_mask_ramp"));
            constexpr std::string_view borders[]{"x_minus_border", "x_plus_border", "y_minus_border", "y_plus_border", "z_minus_border", "z_plus_border", "x_minus_width", "x_plus_width", "y_minus_width", "y_plus_width", "z_minus_width", "z_plus_width"};
            float* fields[]{&output.x_minus_border, &output.x_plus_border, &output.y_minus_border, &output.y_plus_border, &output.z_minus_border, &output.z_plus_border, &output.x_minus_width, &output.x_plus_width, &output.y_minus_width, &output.y_plus_width, &output.z_minus_width, &output.z_plus_width};
            for (int i = 0; i < 12; ++i) *fields[i] = static_cast<float>(number(borders[i]) * .01);
            output.motionblur_intensity = static_cast<float>(number("motionblur_intensity") * .01);
            output.dilate_softness      = static_cast<float>(number("dilate_softness") * .01);
            output.weight_box = output.weight_max = output.weight_gaussian = {};
            constexpr std::string_view channels[]{"smoke", "temperature", "fuel", "flames"};
            for (int c = 0; c < 4; ++c) {
                std::string channel(colored_smoke && c != 0 ? "colored_smoke" : channels[c]);
                int style = std::get<int>(read(channel + "_mb_style"));
                if (output.volume_post_process == 1 || c == 0) {
                    pyro::component(output.weight_box, c)      = style == 1 ? 1.f : 0.f;
                    pyro::component(output.weight_gaussian, c) = style == 2 ? 1.f : 0.f;
                    pyro::component(output.weight_max, c)      = style == 3 ? 1.f : 0.f;
                }
                if (output.volume_post_process == 2) pyro::component(output.weight_sharpen, c) = -static_cast<float>(number("sharpen_" + channel + "_intensity") * .01);
                if (output.volume_post_process == 3) pyro::component(output.weight_dilate, c) = static_cast<float>(number("dilate_" + channel) * .01);
            }
            for (int slot = 0; slot < 4; ++slot) {
                std::string prefix = "modulations." + std::to_string(slot) + ".";
                if (!std::get<bool>(read(prefix + "active"))) continue;
                int modulation = output.modulation_count++;
                int source     = std::get<int>(read(prefix + "source_combustion"));
                int mask       = std::get<int>(read(prefix + "mask_source"));
                int target     = std::get<int>(read(prefix + "target_combustion")) + std::get<int>(read(prefix + "operator_combustion")) * 10;
                if (colored_smoke && ((mask < 12 && ((0xe1c >> mask) & 1)) || (source < 11 && ((0x70e >> source) & 1)) || static_cast<unsigned int>(target - 1) < 5 || (source < 46 && ((0x3e0f83e0f800ull >> source) & 1)))) target = 1000;
                pyro::component(output.modulation_source_combustion, modulation) = source;
                pyro::component(output.modulation_mask_source, modulation)       = mask;
                pyro::component(output.modulation_target_combustion, modulation) = target;
                constexpr std::string_view ranges[]{"source_range", "target_range", "mask_source_range", "mask_target_range"};
                float4* minima[]{&output.modulation_source_min, &output.modulation_min_intensity, &output.modulation_mask_min, &output.modulation_target_mask_min};
                float4* maxima[]{&output.modulation_source_max, &output.modulation_max_intensity, &output.modulation_mask_max, &output.modulation_target_mask_max};
                for (int i = 0; i < 4; ++i) {
                    auto range                              = std::get<std::array<double, 2>>(read(prefix + std::string(ranges[i])));
                    pyro::component(*minima[i], modulation) = static_cast<float>(range[0] * .01);
                    pyro::component(*maxima[i], modulation) = static_cast<float>(range[1] * .01);
                }
                auto position                                                     = std::get<std::array<double, 3>>(read(prefix + "noise_position"));
                output.modulation_noise_position[modulation]                      = make_float4(static_cast<float>(position[0] / voxel_size), static_cast<float>(position[1] / voxel_size), static_cast<float>(position[2] / voxel_size), 0);
                pyro::component(output.modulation_noise_size, modulation)         = 1.f / static_cast<float>(number(prefix + "noise_size"));
                pyro::component(output.modulation_noise_speed, modulation)        = static_cast<float>(number(prefix + "noise_speed"));
                pyro::component(output.modulation_noise_octaves, modulation)      = static_cast<int>(std::round(number(prefix + "noise_octaves")));
                pyro::component(output.modulation_noise_seed, modulation)         = static_cast<int>(std::round(number(prefix + "noise_seed")));
                pyro::component(output.modulation_noise_lacunarity, modulation)   = static_cast<float>(number(prefix + "noise_lacunarity"));
                pyro::component(output.modulation_noise_gain, modulation)         = static_cast<float>(number(prefix + "noise_gain"));
                pyro::component(output.modulation_constant_amplitude, modulation) = static_cast<float>(number(prefix + "constant_amplitude"));
                pyro::component(output.modulation_per_octave_ramp, modulation)    = slot * 3;
                pyro::component(output.modulation_source_ramp, modulation)        = slot * 3 + 1;
                pyro::component(output.modulation_mask_ramp, modulation)          = slot * 3 + 2;
            }
            if (bake_curves)
                for (std::size_t curve = 0; curve < item.curves.size(); ++curve) {
                    auto row = item.curves[curve].samples();
                    std::copy(row.begin(), row.end(), samples.begin() + curve * 256);
                }
            break;
        }

        // ============================================================================
        // Apply Shading Density TODO: REVIEW
        // ============================================================================
        output.colored_smoke_mode = colored_smoke;
        for (auto index : plan.order)
            if (graph.nodes[index].kind == node::Kind::shading && graph.nodes[index].enabled) {
                const auto& item            = graph.nodes[index];
                auto read                   = [&](std::string_view key) -> const node::Value& { return values.parameters[index][item.parameter_index(key)]; };
                auto number                 = [&](std::string_view key) { return static_cast<float>(std::get<double>(read(key))) * .01f; };
                output.smoke_density_scale  = number("smoke_density_scale");
                output.smoke_density_min    = number("smoke_density_min");
                output.smoke_density_clamp  = number("smoke_density_clamp");
                output.flames_density_scale = number("flames_density_scale");
                output.flames_density_min   = number("flames_density_min");
                output.fuel_density_scale   = std::get<bool>(read("element_fuel_level")) ? number("fuel_density_scale") : 0.f;
                output.fuel_density_min     = number("fuel_density_min");
            }
        revision = graph.volume_revision;
    }

    // ============================================================================
    // Dispatch Base and Upscaled Output
    // Write output into the alternate scalar fields so display processing stays separate from solver state.
    // Fast upscaling reads base scalars again for the high-resolution output.
    // ============================================================================
    void VolumeProcess::process(pyro::Solver& solver) {
        if (!dirty) return;
        auto& grid   = solver.grid;
        auto& stream = solver.stream;
        if (curves_dirty && config.modulation_count) {
            curves.upload(make_int2(256, 12), samples, stream);
            curves_dirty = false;
        }
        if (masks.size() > mask_storage.size()) mask_storage = ::cuda::make_buffer<pyro::DistanceOp>(stream, solver.pool.as_ref(), masks.size(), ::cuda::no_init);
        if (!masks.empty()) ::cuda::copy_bytes(stream, ::cuda::std::span(masks.data(), masks.size()), ::cuda::std::span(mask_storage.data(), masks.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});

        volume_kernels::OutputParameters params;
        params.x_input         = grid.state.scalars;
        params.velocity_input  = grid.state.velocity;
        params.x_output        = grid.next.scalars;
        params.curves_texture  = curves.field;
        params.mask_count      = static_cast<int>(masks.size());
        params.ops_masks       = mask_storage.data();
        params.part            = solver.scene.particle_storage.data();
        params.dt              = 1.f / static_cast<float>(1.0 / solver.config.timestep);
        params.time_in_seconds = static_cast<float>(solver.time);
        params.config          = config;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), volume_kernels::mask<false>, params);
        if (grid.upscale > 1) {
            params.x_input  = grid.upscaled_scalars[0];
            params.x_output = grid.upscaled_scalars[1];
            params.upscale  = static_cast<float>(grid.upscale);
            auto size       = params.x_output.size;
            auto launch     = ::cuda::make_config(::cuda::grid_dims(dim3((size.x + 7) / 8, (size.y + 7) / 8, (size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>());
            if (solver.config.fast_upscaler) {
                params.x_input = grid.state.scalars;
                ::cuda::launch(stream, launch, volume_kernels::mask<true>, params);
            } else ::cuda::launch(stream, launch, volume_kernels::mask<false>, params);
        }
        dirty = false;
    }
}
