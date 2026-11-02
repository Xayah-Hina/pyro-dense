#include "scene.cuh"
#include <cuda/algorithm>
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
        static constexpr auto values = [] {
            std::array<float, 256 * 64> result{};
            for (int curve = 0; curve < 12; ++curve)
                for (int sample = 0; sample < 256; ++sample) result[curve * 256 + sample] = static_cast<float>(sample / 255.0);
            return result;
        }();
        upload_curves(make_int2(256, 64), values);
    }
    void Scene::upload() {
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
        if (curves.surface != curve_storage.surface || curves.size.x != size.x || curves.size.y != size.y) {
            stream.sync();
            curves = create_field<Format::float1>(curve_storage, make_int3(size.x, size.y, 1), false, true);
        }
        cudaMemcpy3DParms copy{};
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<float*>(values.data()), size.x * sizeof(float), size.x, 1);
        copy.dstArray = curve_storage.array;
        copy.extent   = make_cudaExtent(size.x, 1, size.y);
        copy.kind     = cudaMemcpyHostToDevice;
        cudaMemcpy3DAsync(&copy, stream.get());
        stream.sync();
    }
    void Scene::upload_vector_field(int3 size, ::cuda::std::span<const float4> values) {
        if (vector_field.surface != vector_storage.surface || vector_field.size.x != size.x || vector_field.size.y != size.y || vector_field.size.z != size.z) {
            stream.sync();
            vector_field = create_field<Format::float4>(vector_storage, size);
        }
        cudaMemcpy3DParms copy{};
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<float4*>(values.data()), size.x * sizeof(float4), size.x, size.y);
        copy.dstArray = vector_storage.array;
        copy.extent   = make_cudaExtent(size.x, size.y, size.z);
        copy.kind     = cudaMemcpyHostToDevice;
        cudaMemcpy3DAsync(&copy, stream.get());
        stream.sync();
    }
    void Scene::upload_animation(int slot, int3 size, ::cuda::std::span<const ushort4> sdf_velocity, ::cuda::std::span<const uchar4> mask) {
        if (animation_velocity[slot].surface != animation_velocity_storage[slot].surface || animation_mask[slot].surface != animation_mask_storage[slot].surface || animation_velocity[slot].size.x != size.x || animation_velocity[slot].size.y != size.y || animation_velocity[slot].size.z != size.z) {
            stream.sync();
            animation_velocity[slot] = create_field<Format::half4>(animation_velocity_storage[slot], size);
            animation_mask[slot]     = create_field<Format::unorm4>(animation_mask_storage[slot], size);
        }
        cudaMemcpy3DParms copy{};
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<ushort4*>(sdf_velocity.data()), size.x * sizeof(ushort4), size.x, size.y);
        copy.dstArray = animation_velocity_storage[slot].array;
        copy.extent   = make_cudaExtent(size.x, size.y, size.z);
        copy.kind     = cudaMemcpyHostToDevice;
        cudaMemcpy3DAsync(&copy, stream.get());
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<uchar4*>(mask.data()), size.x * sizeof(uchar4), size.x, size.y);
        copy.dstArray = animation_mask_storage[slot].array;
        cudaMemcpy3DAsync(&copy, stream.get());
        stream.sync();
    }
}
