#include "scene_device.cuh"
#include "shape_particles.cuh"
#include <algorithm>
#include <cuda/algorithm>
#include <cuda/launch>
namespace pyro {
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
        ShapeParticleFeedback result{particle.position, 0, {}, 0, {}, 0};
        float3 point    = particle.position + .5f;
        result.velocity = to_float3(sample_linear(params.velocity, point / to_float3(params.velocity.size)));
        for (int id = 0; id < params.collider_count; ++id) {
            const auto& collider = params.colliders[id];
            int closest          = -1;
            float3 speed         = to_float3(0.f);
            float mask           = 1;
            float distance       = collider_closest<8>(params, point, id, closest, speed, mask);
            float width          = 1.5f + particle.size;
            if (distance < width && collider.collider_active > 0 && mask > .1f) {
                float3 velocity = (collider_velocity(params, point, id, closest) + speed) * collider.velocity_transfer_volume;
                float3 gradient = collider_gradient<8>(params, point, id, mask) * mask;
                if (collider.flags & 8u) {
                    result.position  = particle.position - (particle.velocity / (length(particle.velocity) + .0001f)) * (width - distance);
                    result.collision = 1;
                    result.normal    = gradient;
                    result.velocity  = velocity;
                }
            }
        }
        params.feedback[index] = result;
    }
    void sample_shape_particles(Scene& scene, Field<Format::half4> velocity, ::cuda::std::span<ShapeParticleFeedback> feedback, float time, ::cuda::stream_ref stream) {
        if (feedback.empty()) return;
        ShapeParticleParameters params{};
        params.queries.animation_sdf_velocity0 = scene.animation_velocity[0];
        params.queries.animation_sdf_velocity1 = scene.animation_velocity[1];
        params.queries.animation_sdf_velocity2 = scene.animation_velocity[2];
        params.queries.animation_sdf_velocity3 = scene.animation_velocity[3];
        params.queries.animation_mask0         = scene.animation_mask[0];
        params.queries.animation_mask1         = scene.animation_mask[1];
        params.queries.animation_mask2         = scene.animation_mask[2];
        params.queries.animation_mask3         = scene.animation_mask[3];
        params.queries.particles               = scene.particle_storage.data();
        params.queries.time                    = time;
        params.velocity                        = velocity;
        params.collision_shapes                = scene.collision_storage.data();
        std::copy(scene.colliders.begin(), scene.colliders.end(), params.colliders);
        params.collider_count = scene.collider_count;
        params.count          = static_cast<int>(feedback.size());
        params.feedback       = scene.particle_feedback.data();
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((params.count + 255) / 256)), ::cuda::block_dims<256>()), sample_shape_particles_kernel, params);
        ::cuda::copy_bytes(stream, ::cuda::std::span(scene.particle_feedback.data(), feedback.size()), feedback);
        stream.sync();
    }
}
