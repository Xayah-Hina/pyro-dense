#ifndef PYRO_SCENE_CUH
#define PYRO_SCENE_CUH
#include "grid.cuh"
#include <cuda/memory_pool>
#include <cuda/std/span>
#include <vector>
namespace pyro {
    struct alignas(16) Particle {
        float3 position;
        float size;
        float3 velocity;
        float current_life;
        float4 rotational_speed;
        float3 impact_position;
        float impact_size;
    };
    struct alignas(16) DistanceOp {
        float4 rot;

        float3 pos;
        float scale;

        float4 previous_rot;

        float3 previous_pos;
        float previous_scale;

        int type;
        float params[7];

        int unused2[2];
        int particles_info;
        int is_moving;
    };
    struct alignas(16) Force {
        float4 rot;
        float3 pos;
        float scale;

        int type;
        float params[12];
        float chaos_params[7];
        unsigned int weighting_params[4];
        int start_shapes;
        int num_shapes;
        int curl_noise;
        int should_display;
    };
    struct alignas(16) Emitter {
        float emit_pulse_cycle;
        float temperature_strength;
        float fuel_strength;
        float smoke_strength;
        float fuel_max;
        float smoke_max;
        float temperature_max;
        float fuel_rate;
        float smoke_rate;
        float temperature_rate;
        alignas(16) float3 smoke_primary_color;
        float fuel_tightness;
        float emit_active;
        float smoke_tightness;
        float emit_pulse_active;
        float temperature_tightness;
        float divergence_rate;
        float velocity_transfer;
        int start_shapes;
        int num_shapes;
        int start_forces;
        int num_forces;
        float divergence_rnd_scale;
        float divergence_rnd_intensity;
        int divergence_rnd_seed;
        float divergence_rnd_speed;
        alignas(16) float3 emitter_albedo;
        alignas(16) float3 emitter_emissive;
        unsigned int flags;
        float emission_smoothness;
    };
    struct alignas(16) Collider {
        float3 collider_albedo;
        float velocity_transfer_volume;

        float3 collider_emissive;
        float velocity_transfer_particle;

        int start_shapes;
        int num_shapes;
        float collider_active;
        unsigned int flags;
    };
    static_assert(sizeof(Particle) == 64);
    static_assert(sizeof(DistanceOp) == 112);
    static_assert(sizeof(Force) == 144);
    static_assert(sizeof(Emitter) == 176);
    static_assert(sizeof(Collider) == 48);

    struct SceneQueries {
        Field<Format::float4> vector_field;
        Field<Format::half4> animation_sdf_velocity0;
        Field<Format::half4> animation_sdf_velocity1;
        Field<Format::half4> animation_sdf_velocity2;
        Field<Format::half4> animation_sdf_velocity3;
        Field<Format::unorm4> animation_mask0;
        Field<Format::unorm4> animation_mask1;
        Field<Format::unorm4> animation_mask2;
        Field<Format::unorm4> animation_mask3;
        const DistanceOp* shape_ops{};
        const Force* forces{};
        const Particle* particles{};
        float time{};
    };

    struct alignas(16) ShapeParticleFeedback {
        float3 position;
        float collision;
        float3 normal;
        float unused0;
        float3 velocity;
        float unused1;
    };
    static_assert(sizeof(ShapeParticleFeedback) == 48);
    struct Scene {
        std::array<Emitter, 8> emitters{};
        int emitter_count{};

        std::array<Collider, 8> colliders{};
        int collider_count{};

        std::vector<DistanceOp> emission_shapes;
        std::vector<DistanceOp> collision_shapes;
        std::vector<DistanceOp> mask_shapes;
        std::vector<Force> forces;
        std::vector<Force> particle_forces;
        std::vector<Particle> particles;

        ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> emission_storage;
        ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> collision_storage;
        ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> mask_storage;
        ::cuda::buffer<Force, ::cuda::mr::device_accessible> force_storage;
        ::cuda::buffer<Force, ::cuda::mr::device_accessible> particle_force_storage;
        ::cuda::buffer<Particle, ::cuda::mr::device_accessible> particle_storage;

        ::cuda::buffer<ShapeParticleFeedback, ::cuda::mr::device_accessible> particle_feedback;

        Field<Format::float1> curves;
        Field<Format::float4> vector_field;
        std::array<Field<Format::half4>, 4> animation_velocity{};
        std::array<Field<Format::unorm4>, 4> animation_mask{};

        Scene(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream);
        Scene(const Scene&)            = delete;
        Scene& operator=(const Scene&) = delete;

        void upload();
        void upload_curves(int2 size, ::cuda::std::span<const float> values);
        void upload_vector_field(int3 size, ::cuda::std::span<const float4> values);
        void upload_animation(int slot, int3 size, ::cuda::std::span<const ushort4> sdf_velocity, ::cuda::std::span<const uchar4> mask);

    private:
        ::cuda::device_memory_pool& pool;
        ::cuda::stream_ref stream;

        FieldStorage curve_storage;
        FieldStorage vector_storage;
        std::array<FieldStorage, 4> animation_velocity_storage;
        std::array<FieldStorage, 4> animation_mask_storage;
    };
}
#endif
