/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-07
 */

#ifndef PYRO_VORTICLES_CUH
#define PYRO_VORTICLES_CUH
#include "grid.cuh"
#include <cstdint>
namespace pyro {
    struct Vorticle {
        float3 position;
        float size;
        float3 rotation_axis;
        float rotation_velocity;
        float lifetime;
        float current_lifetime;
        float advection_intensity;
        float push_velocity;
    };
    static_assert(sizeof(Vorticle) == 48);
    struct VorticleConfig {
        int count{50};
        int seed{};
        float min_size{10};
        float max_size{15};
        float ramp{1};
        float min_velocity{1};
        float max_velocity{2};
        float min_push_velocity{};
        float max_push_velocity{};
        float min_life{1};
        float max_life{2};
        float advection{.5f};
        float damping{.5f};

        // ============================================================================
        // Spawn Shape and Orientation
        // ============================================================================
        int spawn_position_type{};
        float param0{};
        float param1{};
        float param2{};
        float param3{};
        float3 position{};
        float4 rotation{0, 0, 0, 1};
        bool surface{};
        int spawn_rotation_type{};
        int spawn_rotation_axis{};
        float3 orientation_const{0, 0, 1};
        bool invert_rotation_axis{};
        bool randomize_rotation_axis{};
        float3 randomize_position{};
        float randomize_orientation{};
        int size_spreading{};
    };
    struct Vorticles {
        std::uint64_t id{};
        bool enabled{true};
        VorticleConfig config;
        ::cuda::buffer<Vorticle, ::cuda::mr::device_accessible> values;
        Vorticles(std::uint64_t id, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool);
        void reset(::cuda::stream_ref stream);
        void update(Field<Format::half4> velocity, int frame, float timestep, ::cuda::stream_ref stream);
        void inject(Field<Format::half4> velocity, ::cuda::stream_ref stream);
    };
}
#endif
