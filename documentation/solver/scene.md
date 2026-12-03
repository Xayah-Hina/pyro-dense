# Scene

`Scene` holds the native inputs that volume and particle kernels consume. Shape instructions, forces and shape particles live in host vectors. `upload()` grows their device buffers when needed and copies the active vector contents. Emitters and colliders live in fixed host arrays of eight each. Their counts and descriptors are copied into the parameter blocks of the kernels that need them. [Host and device storage](../../solver/scene.cuh#L110) · [Upload](../../solver/scene.cu#L46) · [Volume binding](../../solver/forces.cu#L638)

## From USD samples to solver inputs

1. The runtime converts positions to grid coordinates with `(world_position − domain.minimum) / voxel_size`. It builds analytic or mesh distance operations plus any emitter noise operations. The previous sample supplies each operation's prior pose. On first binding, current and previous poses coincide. [Shape conversion](../../app/simulation/simulation.cu#L178) · [Pose history](../../app/simulation/simulation.cu#L115)
2. For emitter geometry and force masks, the runtime appends a primitive per selected shape and a union (200) after every shape beyond the first. An emitter noise mask appends a noise primitive and intersection (204 or smooth 205). The current collider binding uses a single shape per collider and enables volume and simulation-particle collision. [Union builder](../../app/simulation/simulation.cu#L241) · [Emitter masks](../../app/simulation/simulation.cu#L358) · [Collider binding](../../app/simulation/simulation.cu#L371)
3. Volume and particle force descriptors use separate device buffers. Particle birth shapes have their own storage in `Particles`. The scalar curve table is a layered FP32 texture. The USD runtime initializes six two-sample rows when constructing a simulation with particle emitters. Particle birth-color gradients use a separate layered FP32×4 texture owned by `Particles`. [Curve initialization](../../app/simulation/simulation.cu#L15) · [Particle gradients](../../solver/particles.cu#L1501)

`sample_shape_particles` is a native feedback query. It samples the supplied fluid velocity, evaluates nearby colliders and returns position, contact state, normal and velocity to a host span. A nonempty query waits for its device-to-host copy before returning. [Feedback kernel and readback](../../solver/scene.cu#L71)

## `Particle`

GPU descriptor for a shape particle and its motion. [Declaration](../../solver/scene.cuh#L13)

```cpp
struct alignas(16) Particle {
    float3 position;
    float size;
    float3 velocity;
    float current_life;
    float4 rotational_speed;
    float3 impact_position;
    float impact_size;
};
```

| Member | Selected use sites |
| --- | --- |
| [`position`](../../solver/scene.cuh#L14) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L80) · [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L53) · [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L66) |
| [`size`](../../solver/scene.cuh#L15) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L94) · [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L54) · [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L71) |
| [`velocity`](../../solver/scene.cuh#L16) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L104) · [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L56) · [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L68) |
| [`current_life`](../../solver/scene.cuh#L17) — Part of the shape-particle record. The sphere, capsule and impact distance routines evaluate geometry from the position, size and motion fields. | — |
| [`rotational_speed`](../../solver/scene.cuh#L18) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L56) · [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L73) |
| [`impact_position`](../../solver/scene.cuh#L19) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L44) |
| [`impact_size`](../../solver/scene.cuh#L20) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L43) |

## `DistanceOp`

A primitive, modifier or binary blend in a postfix shape range. A primitive carries its current and previous pose, type-specific parameters and, for a mesh, a CUDA texture handle. [Declaration](../../solver/scene.cuh#L22)

```cpp
struct alignas(16) DistanceOp {
    float4 rot;
    float3 pos;
    float scale;
    float4 previous_rot;
    float3 previous_pos;
    float previous_scale;
    int type;
    float params[7];
    cudaTextureObject_t mesh_texture;
    int particles_info;
    int is_moving;
};
```

| Member | Selected use sites |
| --- | --- |
| [`rot`](../../solver/scene.cuh#L23) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L181) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L329) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1008) · [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L85) · [`collider_velocity()`](../../solver/scene_device.cuh#L491) · [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L121) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L106) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L186) |
| [`pos`](../../solver/scene.cuh#L24) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L179) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L327) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1008) · [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L83) · [`collider_velocity()`](../../solver/scene_device.cuh#L491) · [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L119) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L105) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L185) |
| [`scale`](../../solver/scene.cuh#L25) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L180) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L328) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1008) · [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L84) · [`collider_velocity()`](../../solver/scene_device.cuh#L491) · [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L120) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L107) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L187) |
| [`previous_rot`](../../solver/scene.cuh#L26) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L182) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L330) · [`collider_velocity()`](../../solver/scene_device.cuh#L492) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L119) |
| [`previous_pos`](../../solver/scene.cuh#L27) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L184) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L332) · [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L93) · [`collider_velocity()`](../../solver/scene_device.cuh#L492) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L118) |
| [`previous_scale`](../../solver/scene.cuh#L28) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L183) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L331) · [`collider_velocity()`](../../solver/scene_device.cuh#L492) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L120) |
| [`type`](../../solver/scene.cuh#L29) — Selects a primitive below 99, a unary modifier below 199, or a binary blend below 299. | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L65) · [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L139) · [`inject_get_emitter_mask()`](../../solver/forces.cu#L278) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1005) · [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L82) · [`distance_force_mask()`](../../solver/scene_device.cuh#L214) · [`collider_closest()`](../../solver/scene_device.cuh#L461) · [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L63) · [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L107) · [`tell_me_which_input_wins()`](../../solver/shape.cuh#L210) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L104) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L192) |
| [`params`](../../solver/scene.cuh#L30) — For a sphere, slot 0 holds the radius and slot 1 encodes trace-mode bits. For a capsule, slot 0 is the axial segment length and slot 1 is the radius. [Descriptor conversion](../../app/simulation/simulation.cu#L189) · [Primitive dispatch](../../solver/scene_device.cuh#L89) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1010) · [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L81) · [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L68) · [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L108) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L109) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L193) |
| [`mesh_texture`](../../solver/scene.cuh#L31) — Normalized linear distance texture used by mesh operation 18. `params[0..2]` encode origin, `[3..5]` reciprocal grid dimensions and `[6]` spacing in base-voxel units. | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L172) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L208) |
| [`particles_info`](../../solver/scene.cuh#L32) — Packs the start index in the high 16 bits and the particle count in the low 16 bits. The operation code selects particle spheres (13), stretched capsules (14), or impacts (17). [Distance evaluation](../../solver/scene_device.cuh) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L124) |
| [`is_moving`](../../solver/scene.cuh#L33) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L177) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L325) · [`collider_velocity()`](../../solver/scene_device.cuh#L490) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L121) |

## `Force`

Packed force descriptor with shape range, transform, and type-dependent parameters. [Declaration](../../solver/scene.cuh#L35)

```cpp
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
};
```

| Member | Selected use sites |
| --- | --- |
| [`rot`](../../solver/scene.cuh#L36) | [`evaluate_force()`](../../solver/scene_device.cuh#L337) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L263) |
| [`pos`](../../solver/scene.cuh#L37) | [`evaluate_force()`](../../solver/scene_device.cuh#L335) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L262) |
| [`scale`](../../solver/scene.cuh#L38) | [`evaluate_force()`](../../solver/scene_device.cuh#L336) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L310) |
| [`type`](../../solver/scene.cuh#L39) | [`evaluate_force()`](../../solver/scene_device.cuh#L332) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L293) |
| [`params`](../../solver/scene.cuh#L40) | [`evaluate_force()`](../../solver/scene_device.cuh#L338) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L294) |
| [`chaos_params`](../../solver/scene.cuh#L41) | [`evaluate_force()`](../../solver/scene_device.cuh#L436) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L299) |
| [`weighting_params`](../../solver/scene.cuh#L42) | [`evaluate_force()`](../../solver/scene_device.cuh#L322) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L288) |
| [`start_shapes`](../../solver/scene.cuh#L43) | [`evaluate_force()`](../../solver/scene_device.cuh#L316) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L283) |
| [`num_shapes`](../../solver/scene.cuh#L44) | [`evaluate_force()`](../../solver/scene_device.cuh#L315) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L283) |
| [`curl_noise`](../../solver/scene.cuh#L45) | [`evaluate_force()`](../../solver/scene_device.cuh#L348) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L309) |

## `Emitter`

Volume emitter descriptor including shape and force ranges, channel strengths, and velocity transfer. [Declaration](../../solver/scene.cuh#L47)

```cpp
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
    unsigned int channel_mask;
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
    float emission_smoothness;
};
```

| Member | Selected use sites |
| --- | --- |
| [`emit_pulse_cycle`](../../solver/scene.cuh#L48) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L315) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L355) |
| [`temperature_strength`](../../solver/scene.cuh#L49) | [`inject()`](../../solver/forces.cu#L462) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L351) |
| [`fuel_strength`](../../solver/scene.cuh#L50) | [`inject()`](../../solver/forces.cu#L462) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L352) |
| [`smoke_strength`](../../solver/scene.cuh#L51) | [`inject()`](../../solver/forces.cu#L462) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L350) |
| [`fuel_max`](../../solver/scene.cuh#L52) | [`inject()`](../../solver/forces.cu#L465) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L352) |
| [`smoke_max`](../../solver/scene.cuh#L53) | [`inject()`](../../solver/forces.cu#L465) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L350) |
| [`temperature_max`](../../solver/scene.cuh#L54) | [`inject()`](../../solver/forces.cu#L465) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L351) |
| [`fuel_rate`](../../solver/scene.cuh#L55) | [`inject()`](../../solver/forces.cu#L463) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L352) |
| [`smoke_rate`](../../solver/scene.cuh#L56) | [`inject()`](../../solver/forces.cu#L463) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L350) |
| [`temperature_rate`](../../solver/scene.cuh#L57) | [`inject()`](../../solver/forces.cu#L463) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L351) |
| [`channel_mask`](../../solver/scene.cuh#L58) | [`inject()`](../../solver/forces.cu#L480) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L342) |
| [`smoke_primary_color`](../../solver/scene.cuh#L59) | [`inject()`](../../solver/forces.cu#L484) |
| [`fuel_tightness`](../../solver/scene.cuh#L60) | [`inject()`](../../solver/forces.cu#L464) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L352) |
| [`emit_active`](../../solver/scene.cuh#L61) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L315) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L354) |
| [`smoke_tightness`](../../solver/scene.cuh#L62) | [`inject()`](../../solver/forces.cu#L464) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L350) |
| [`emit_pulse_active`](../../solver/scene.cuh#L63) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L315) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L356) |
| [`temperature_tightness`](../../solver/scene.cuh#L64) | [`inject()`](../../solver/forces.cu#L464) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L351) |
| [`divergence_rate`](../../solver/scene.cuh#L65) | [`inject()`](../../solver/forces.cu#L473) |
| [`velocity_transfer`](../../solver/scene.cuh#L66) | [`inject()`](../../solver/forces.cu#L457) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L353) |
| [`start_shapes`](../../solver/scene.cuh#L67) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L276) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L358) |
| [`num_shapes`](../../solver/scene.cuh#L68) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L276) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L358) |
| [`start_forces`](../../solver/scene.cuh#L69) | [`inject()`](../../solver/forces.cu#L494) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L367) |
| [`num_forces`](../../solver/scene.cuh#L70) | [`inject()`](../../solver/forces.cu#L494) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L367) |
| [`divergence_rnd_scale`](../../solver/scene.cuh#L71) | [`inject()`](../../solver/forces.cu#L468) |
| [`divergence_rnd_intensity`](../../solver/scene.cuh#L72) | [`inject()`](../../solver/forces.cu#L467) |
| [`divergence_rnd_seed`](../../solver/scene.cuh#L73) | [`inject()`](../../solver/forces.cu#L469) |
| [`divergence_rnd_speed`](../../solver/scene.cuh#L74) | [`inject()`](../../solver/forces.cu#L469) |
| [`emission_smoothness`](../../solver/scene.cuh#L75) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L313) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L357) |

## `Collider`

Collider descriptor including its shape range, active flags, and velocity transfer controls. [Declaration](../../solver/scene.cuh#L77)

```cpp
struct alignas(16) Collider {
    float velocity_transfer_volume;
    float velocity_transfer_particle;
    int start_shapes;
    int num_shapes;
    float collider_active;
    unsigned int flags;
};
```

| Member | Selected use sites |
| --- | --- |
| [`velocity_transfer_volume`](../../solver/scene.cuh#L78) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L202) · [`sample_shape_particles_kernel()`](../../solver/scene.cu#L96) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L385) |
| [`velocity_transfer_particle`](../../solver/scene.cuh#L79) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1045) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L385) |
| [`start_shapes`](../../solver/scene.cuh#L80) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L63) · [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L133) · [`collider_closest()`](../../solver/scene_device.cuh#L457) · [`collider_gradient()`](../../solver/scene_device.cuh#L501) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L387) |
| [`num_shapes`](../../solver/scene.cuh#L81) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L63) · [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L137) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L983) · [`collider_closest()`](../../solver/scene_device.cuh#L459) · [`collider_gradient()`](../../solver/scene_device.cuh#L501) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L388) |
| [`collider_active`](../../solver/scene.cuh#L82) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L983) · [`sample_shape_particles_kernel()`](../../solver/scene.cu#L95) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L384) |
| [`flags`](../../solver/scene.cuh#L83) — Bit 3 enables shape-particle contact feedback, bit 4 enables volume collision, and bit 5 enables simulation-particle collision. | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L101) · [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L197) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L983) · [`sample_shape_particles_kernel()`](../../solver/scene.cu#L98) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L386) |

## `SceneQueries`

Non-owning device pointers and time used by scene queries. [Declaration](../../solver/scene.cuh#L90)

```cpp
struct SceneQueries {
    const DistanceOp* shape_ops{};
    const Force* forces{};
    const Particle* particles{};
    float time{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`shape_ops`](../../solver/scene.cuh#L91) — Ordered shape instructions for the current query context. | [`inject_get_emitter_mask()`](../../solver/forces.cu#L277) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L324) · [`Forces::apply_sources()`](../../solver/forces.cu#L640) · [`particle_mask()`](../../solver/particles.cu#L931) · [`Particles::advance()`](../../solver/particles.cu#L1635) · [`distance_force_mask()`](../../solver/scene_device.cuh#L213) · [`collider_gradient()`](../../solver/scene_device.cuh#L498) |
| [`forces`](../../solver/scene.cuh#L92) — Descriptors referenced by the current force range. | [`Forces::apply_sources()`](../../solver/forces.cu#L641) · [`Particles::advance()`](../../solver/particles.cu#L1636) · [`evaluate_force()`](../../solver/scene_device.cuh#L314) |
| [`particles`](../../solver/scene.cuh#L93) — Descriptors backing particle-derived shapes. | [`inject_get_emitter_mask()`](../../solver/forces.cu#L280) · [`Forces::apply_sources()`](../../solver/forces.cu#L642) · [`Particles::advance()`](../../solver/particles.cu#L1637) · [`sample_shape_particles_kernel()`](../../solver/scene.cu#L74) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L121) · [`distance_force_mask()`](../../solver/scene_device.cuh#L215) |
| [`time`](../../solver/scene.cuh#L94) — Simulation time supplied to animated scene queries. | [`inject_get_emitter_mask()`](../../solver/forces.cu#L280) · [`inject()`](../../solver/forces.cu#L424) · [`Forces::apply_sources()`](../../solver/forces.cu#L645) · [`Particles::advance()`](../../solver/particles.cu#L1638) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L122) · [`distance_force_mask()`](../../solver/scene_device.cuh#L215) |

## `ShapeParticleFeedback`

Host-readable feedback for one scene shape particle. A qualifying contact replaces the sampled fluid velocity with transferred collider motion and supplies a corrected position and a normal. [Declaration](../../solver/scene.cuh#L96)

```cpp
struct alignas(16) ShapeParticleFeedback {
    float3 position;
    float collision;
    float3 normal;
    float unused0;
    float3 velocity;
    float unused1;
};
```

| Member | Selected use sites |
| --- | --- |
| [`position`](../../solver/scene.cuh#L97) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L104) |
| [`collision`](../../solver/scene.cuh#L98) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L105) |
| [`normal`](../../solver/scene.cuh#L99) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L106) |
| [`unused0`](../../solver/scene.cuh#L100) | — |
| [`velocity`](../../solver/scene.cuh#L101) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L82) |
| [`unused1`](../../solver/scene.cuh#L102) | — |

## `CurveTable`

Owns a layered FP32 array and a sampling view. Each row is one curve. Upload resizes when width or layer count changes and waits for the host-to-device copy before returning. [Declaration](../../solver/scene.cuh#L105)

```cpp
struct CurveTable {
    Field<Format::float1> field;
    FieldStorage storage;
    void upload(int2 size, ::cuda::std::span<const float> values, ::cuda::stream_ref stream);
};
```

| Member | Selected use sites |
| --- | --- |
| [`field`](../../solver/scene.cuh#L106) | [`Particles::inject_volume()`](../../solver/particles.cu#L1532) · [`Particles::advance()`](../../solver/particles.cu#L1656) · [`CurveTable::upload()`](../../solver/scene.cu#L19) |
| [`storage`](../../solver/scene.cuh#L107) | [`CurveTable::upload()`](../../solver/scene.cu#L21) |

## `Scene`

Owns CPU scene data and the device buffers that mirror it. [Declaration](../../solver/scene.cuh#L110)

```cpp
struct Scene {
    std::array<Emitter, 8> emitters{};
    int emitter_count{};
    std::array<Collider, 8> colliders{};
    int collider_count{};
    std::vector<DistanceOp> emission_shapes;
    std::vector<DistanceOp> collision_shapes;
    std::vector<Force> forces;
    std::vector<Force> particle_forces;
    std::vector<Particle> particles;

    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> emission_storage;
    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> collision_storage;
    ::cuda::buffer<Force, ::cuda::mr::device_accessible> force_storage;
    ::cuda::buffer<Force, ::cuda::mr::device_accessible> particle_force_storage;
    ::cuda::buffer<Particle, ::cuda::mr::device_accessible> particle_storage;
    ::cuda::buffer<ShapeParticleFeedback, ::cuda::mr::device_accessible> particle_feedback;
    CurveTable curves;
    Scene(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream);
    Scene(const Scene&)            = delete;
    Scene& operator=(const Scene&) = delete;
    void upload();
    void sample_shape_particles(Field<Format::half4> velocity, ::cuda::std::span<ShapeParticleFeedback> feedback, float time);

private:
    ::cuda::device_memory_pool& pool;
    ::cuda::stream_ref stream;
};
```

| Member | Selected use sites |
| --- | --- |
| [`emitters`](../../solver/scene.cuh#L114) | [`Forces::apply_sources()`](../../solver/forces.cu#L638) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L84) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L337) |
| [`emitter_count`](../../solver/scene.cuh#L115) | [`Forces::apply_sources()`](../../solver/forces.cu#L638) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L83) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L337) |
| [`colliders`](../../solver/scene.cuh#L116) | [`Collision::prepare()`](../../solver/collision.cu#L411) · [`Particles::advance()`](../../solver/particles.cu#L1689) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L125) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L85) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L375) |
| [`collider_count`](../../solver/scene.cuh#L117) | [`Collision::prepare()`](../../solver/collision.cu#L405) · [`Particles::advance()`](../../solver/particles.cu#L1690) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L126) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L83) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L375) |
| [`emission_shapes`](../../solver/scene.cuh#L118) | [`Scene::upload()`](../../solver/scene.cu#L55) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L87) · [`Simulation::append_union()`](../../app/simulation/simulation.cu#L242) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L360) |
| [`collision_shapes`](../../solver/scene.cuh#L119) | [`Scene::upload()`](../../solver/scene.cu#L56) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L86) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L387) |
| [`forces`](../../solver/scene.cuh#L120) | [`Scene::upload()`](../../solver/scene.cu#L57) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L88) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L324) |
| [`particle_forces`](../../solver/scene.cuh#L121) | [`Particles::advance()`](../../solver/particles.cu#L1684) · [`Scene::upload()`](../../solver/scene.cu#L58) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L330) |
| [`particles`](../../solver/scene.cuh#L122) | [`Scene::upload()`](../../solver/scene.cu#L59) |
| [`emission_storage`](../../solver/scene.cuh#L127) | [`Forces::apply_sources()`](../../solver/forces.cu#L640) · [`Particles::advance()`](../../solver/particles.cu#L1635) · [`Scene::upload()`](../../solver/scene.cu#L55) |
| [`collision_storage`](../../solver/scene.cuh#L128) | [`Collision::prepare()`](../../solver/collision.cu#L406) · [`Particles::advance()`](../../solver/particles.cu#L1688) · [`Scene::upload()`](../../solver/scene.cu#L56) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L124) |
| [`force_storage`](../../solver/scene.cuh#L129) | [`Forces::apply_sources()`](../../solver/forces.cu#L641) · [`Particles::advance()`](../../solver/particles.cu#L1636) · [`Scene::upload()`](../../solver/scene.cu#L57) |
| [`particle_force_storage`](../../solver/scene.cuh#L130) | [`Particles::advance()`](../../solver/particles.cu#L1693) · [`Scene::upload()`](../../solver/scene.cu#L58) |
| [`particle_storage`](../../solver/scene.cuh#L131) | [`Collision::prepare()`](../../solver/collision.cu#L407) · [`Forces::apply_sources()`](../../solver/forces.cu#L642) · [`Particles::advance()`](../../solver/particles.cu#L1637) · [`Scene::upload()`](../../solver/scene.cu#L59) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L121) |
| [`particle_feedback`](../../solver/scene.cuh#L132) | [`Scene::upload()`](../../solver/scene.cu#L60) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L128) |
| [`curves`](../../solver/scene.cuh#L133) | [`Particles::inject_volume()`](../../solver/particles.cu#L1532) · [`Particles::advance()`](../../solver/particles.cu#L1656) · [`Simulation::Simulation()`](../../app/simulation/simulation.cu#L19) |
| [`pool`](../../solver/scene.cuh#L141) | [`Scene::upload()`](../../solver/scene.cu#L52) |
| [`stream`](../../solver/scene.cuh#L142) | [`Scene::upload()`](../../solver/scene.cu#L52) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L129) |

## `ShapeParticleParameters`

Binds velocity, collider descriptors, and output storage for shape-particle feedback. [Declaration](../../solver/scene.cu#L62)

```cpp
struct ShapeParticleParameters {
    SceneQueries queries;
    Field<Format::half4> velocity;
    const DistanceOp* collision_shapes;
    Collider colliders[8];
    int collider_count;
    int count;
    ShapeParticleFeedback* feedback;
};
```

| Member | Selected use sites |
| --- | --- |
| [`queries`](../../solver/scene.cu#L63) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L74) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L121) |
| [`velocity`](../../solver/scene.cu#L64) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L82) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L123) |
| [`collision_shapes`](../../solver/scene.cu#L65) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L124) |
| [`colliders`](../../solver/scene.cu#L66) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L90) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L125) |
| [`collider_count`](../../solver/scene.cu#L67) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L89) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L126) |
| [`count`](../../solver/scene.cu#L68) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L73) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L127) |
| [`feedback`](../../solver/scene.cu#L69) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L111) · [`Scene::sample_shape_particles()`](../../solver/scene.cu#L128) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `CurveTable::upload()`

[scene.cu:14](../../solver/scene.cu#L14)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Simulation::Simulation()`](../../app/simulation/simulation.cu#L15) | [app/simulation/simulation.cu:19](../../app/simulation/simulation.cu#L19) | Call | 1 |

### `Scene::Scene()`

[scene.cu:37](../../solver/scene.cu#L37)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::Solver()`](../../solver/solver.cu#L9) | [solver/solver.cu:15](../../solver/solver.cu#L15) | Call | 1 |

### `Scene::upload()`

[scene.cu:46](../../solver/scene.cu#L46)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L81) | [app/simulation/simulation.cu:141](../../app/simulation/simulation.cu#L141) | Call | 1 |

Local functions include [`upload`](../../solver/scene.cu#L51).

### `sample_shape_particles_kernel()`

[scene.cu:71](../../solver/scene.cu#L71)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | [solver/scene.cu:129](../../solver/scene.cu#L129) | Launch | 1 |

### `Scene::sample_shape_particles()`

[scene.cu:113](../../solver/scene.cu#L113)

Native query for a host span of shape-particle feedback. An empty span returns immediately.
