#include "scene.cuh"
#include <cuda/algorithm>
#include <cuda/std/span>
namespace pyro {
    Scene::Scene(::cuda::device_memory_pool& memory_pool, ::cuda::stream_ref execution_stream)
        : emission_storage(execution_stream, memory_pool.as_ref()),
          collision_storage(execution_stream, memory_pool.as_ref()),
          mask_storage(execution_stream, memory_pool.as_ref()),
          force_storage(execution_stream, memory_pool.as_ref()),
          particle_storage(execution_stream, memory_pool.as_ref()),
          pool(memory_pool),
          stream(execution_stream) {
        curves                       = create_field<Format::float1>(curve_storage, make_int3(256, 64, 1), false, true);
        static constexpr auto values = [] {
            std::array<float, 256 * 64> result{};
            for (int curve = 0; curve < 12; ++curve)
                for (int sample = 0; sample < 256; ++sample) result[curve * 256 + sample] = static_cast<float>(sample / 255.0);
            return result;
        }();
        cudaMemcpy3DParms copy{};
        copy.srcPtr   = make_cudaPitchedPtr(const_cast<float*>(values.data()), 256 * sizeof(float), 256, 1);
        copy.dstArray = curve_storage.array;
        copy.extent   = make_cudaExtent(256, 1, 64);
        copy.kind     = cudaMemcpyHostToDevice;
        cudaMemcpy3DAsync(&copy, stream.get());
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
        upload(particles, particle_storage);
    }
}
