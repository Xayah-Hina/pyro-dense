/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-26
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
        int count;
        int seed;
        float min_size;
        float max_size;
        float ramp;
        float min_velocity;
        float max_velocity;
        float min_push_velocity;
        float max_push_velocity;
        float min_life;
        float max_life;
        float advection;
        float damping;

        // ============================================================================
        // Spawn Shape and Orientation
        // ============================================================================
        int spawn_position_type;
        float param0{};
        float param1{};
        float param2{};
        float param3{};
        float3 position;
        float4 rotation;
        bool surface;
        int spawn_rotation_type;
        int spawn_rotation_axis;
        float3 orientation_const;
        bool invert_rotation_axis;
        bool randomize_rotation_axis;
        float3 randomize_position;
        float randomize_orientation;
        int size_spreading;
    };
    inline constexpr VorticleConfig default_vorticle_config{
        .count                   = 50,
        .seed                    = 0,
        .min_size                = 10,
        .max_size                = 15,
        .ramp                    = 1,
        .min_velocity            = 1,
        .max_velocity            = 2,
        .min_push_velocity       = 0.f,
        .max_push_velocity       = 0.f,
        .min_life                = 1,
        .max_life                = 2,
        .advection               = .5f,
        .damping                 = .5f,
        .spawn_position_type     = 0,
        .position                = {},
        .rotation                = {0, 0, 0, 1},
        .surface                 = false,
        .spawn_rotation_type     = 0,
        .spawn_rotation_axis     = 0,
        .orientation_const       = {0, 0, 1},
        .invert_rotation_axis    = false,
        .randomize_rotation_axis = false,
        .randomize_position      = {},
        .randomize_orientation   = 0.f,
        .size_spreading          = 0,
    };
    struct Vorticles {
        std::uint64_t id{};
        bool enabled{true};
        VorticleConfig config{default_vorticle_config};
        ::cuda::buffer<Vorticle, ::cuda::mr::device_accessible> values;
        Vorticles(std::uint64_t id, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool);
        void reset(::cuda::stream_ref stream);
        void update(Field<Format::half4> velocity, int frame, float timestep, ::cuda::stream_ref stream);
        void inject(Field<Format::half4> velocity, ::cuda::stream_ref stream);
    };
}
#endif
