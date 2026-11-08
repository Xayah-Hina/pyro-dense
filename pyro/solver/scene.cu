/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-08
 */

#include "scene.cuh"
#include "scene_device.cuh"
#include <algorithm>
#include <cuda/algorithm>
#include <cuda/launch>
#include <cuda/std/span>
namespace pyro {
    Scene::Scene(::cuda::device_memory_pool& memory_pool, ::cuda::stream_ref execution_stream)
        : emission_storage(execution_stream, memory_pool.as_ref()),
          collision_storage(execution_stream, memory_pool.as_ref()),
          mask_storage(execution_stream, memory_pool.as_ref()),
          force_storage(execution_stream, memory_pool.as_ref()),
          particle_force_storage(execution_stream, memory_pool.as_ref()),
          particle_storage(execution_stream, memory_pool.as_ref()),
          particle_feedback(execution_stream, memory_pool.as_ref()),
          pool(memory_pool),
          stream(execution_stream) {
        // ============================================================================
        // Initialize Default Curves
        // values[curve * 256 + sample] = sample / 255 for the first 12 curves.
        // The remaining layers stay zero.
        // ============================================================================
        static constexpr auto values = [] {
            std::array<float, 256 * 64> result{};
            for (int curve = 0; curve < 12; ++curve)
                for (int sample = 0; sample < 256; ++sample) result[curve * 256 + sample] = static_cast<float>(sample / 255.0);
            return result;
        }();
        upload_curves(make_int2(256, 64), values);
    }
    void Scene::upload() {
        // ============================================================================
        // Upload Scene Descriptors
        // Device buffers grow on demand. Host vector contents are consumed during the copy API call.
        // ============================================================================
        auto upload = [&]<typename T>(const std::vector<T>& host, ::cuda::buffer<T, ::cuda::mr::device_accessible>& device) {
            if (host.size() > device.size()) device = ::cuda::make_buffer<T>(stream, pool.as_ref(), host.size(), ::cuda::no_init);
            if (!host.empty()) ::cuda::copy_bytes(stream, ::cuda::std::span(host.data(), host.size()), ::cuda::std::span(device.data(), host.size()), {.src_access_order = ::cuda::source_access_order::during_api_call});
        };
        upload(emission_shapes, emission_storage);
        upload(collision_shapes, collision_storage);
        upload(mask_shapes, mask_storage);
        upload(forces, force_storage);
        upload(particle_forces, particle_force_storage);
        upload(particles, particle_storage);
        if (particles.size() > particle_feedback.size()) particle_feedback = ::cuda::make_buffer<ShapeParticleFeedback>(stream, pool.as_ref(), particles.size(), ::cuda::no_init);
    }
    void Scene::upload_curves(int2 size, ::cuda::std::span<const float> values) {
        // ============================================================================
        // Resize the Layered Curve Texture
        // Wait for queued texture reads before replacing the underlying array.
        // ============================================================================
        if (curves.surface != curve_storage.surface || curves.size.x != size.x || curves.size.y != size.y) {
            stream.sync();
            curves = create_field<Format::float1>(curve_storage, make_int3(size.x, size.y, 1), false, true);
        }

        // ============================================================================
        // Copy Curve Rows Into Layers
        // Copy size.x samples per row and size.y layers.
        // Wait for the copy before returning the borrowed host span to the caller.
        // ============================================================================
        cudaMemcpy3DParms copy{};
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<float*>(values.data()), size.x * sizeof(float), size.x, 1);
        copy.dstArray = curve_storage.array;
        copy.extent   = make_cudaExtent(size.x, 1, size.y);
        copy.kind     = cudaMemcpyHostToDevice;
        cudaMemcpy3DAsync(&copy, stream.get());
        stream.sync();
    }
    struct ShapeParticleParameters {
        SceneQueries queries;
        Field<Format::half4> velocity;
        const DistanceOp* collision_shapes;
        Collider colliders[8];
        int collider_count;
        int count;
        ShapeParticleFeedback* feedback;
    };
    __global__ void sample_shape_particles_kernel(ShapeParticleParameters params) {
        unsigned int index = blockIdx.x * blockDim.x + threadIdx.x;
        if (index >= params.count) return;
        auto particle = params.queries.particles[index];

        // ============================================================================
        // Sample Velocity at the Particle Center
        // uvw = (particle.position + 0.5) / velocity.size.
        // ============================================================================
        ShapeParticleFeedback result{particle.position, 0, {}, 0, {}, 0};
        float3 point    = particle.position + .5f;
        result.velocity = to_float3(sample_linear(params.velocity, point / to_float3(params.velocity.size)));

        // ============================================================================
        // Collect Collider Feedback
        // Contact begins at distance < 1.5 + particle.size for an active collider.
        // velocity = (collider velocity + shape motion) * velocity_transfer_volume.
        // ============================================================================
        for (int id = 0; id < params.collider_count; ++id) {
            const auto& collider = params.colliders[id];
            int closest          = -1;
            float3 speed         = to_float3(0.f);
            float distance       = collider_closest<8>(params, point, id, closest, speed);
            float width          = 1.5f + particle.size;
            if (distance < width && collider.collider_active > 0) {
                float3 velocity = (collider_velocity(params, point, id, closest) + speed) * collider.velocity_transfer_volume;
                float3 gradient = collider_gradient<8>(params, point, id);
                if (collider.flags & 8u) {
                    // ============================================================================
                    // Apply Contact Correction
                    // Move back along the incoming particle velocity by the overlap depth.
                    // position' = position - velocity / (length(velocity) + 0.0001) * (width - distance).
                    // ============================================================================
                    result.position  = particle.position - (particle.velocity / (length(particle.velocity) + .0001f)) * (width - distance);
                    result.collision = 1;
                    result.normal    = gradient;
                    result.velocity  = velocity;
                }
            }
        }
        params.feedback[index] = result;
    }
    void Scene::sample_shape_particles(Field<Format::half4> velocity, ::cuda::std::span<ShapeParticleFeedback> feedback, float time) {
        if (feedback.empty()) return;

        // ============================================================================
        // Return Feedback to the CPU
        // Sample on the scene stream and wait for the device-to-host copy before returning.
        // ============================================================================
        ShapeParticleParameters params{};
        params.queries.particles = this->particle_storage.data();
        params.queries.time      = time;
        params.velocity          = velocity;
        params.collision_shapes  = this->collision_storage.data();
        std::copy(this->colliders.begin(), this->colliders.end(), params.colliders);
        params.collider_count = this->collider_count;
        params.count          = static_cast<int>(feedback.size());
        params.feedback       = this->particle_feedback.data();
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((params.count + 255) / 256)), ::cuda::block_dims<256>()), sample_shape_particles_kernel, params);
        ::cuda::copy_bytes(stream, ::cuda::std::span(this->particle_feedback.data(), feedback.size()), feedback);
        stream.sync();
    }
}
