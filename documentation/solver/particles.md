# Particles

Schedules particle births, advances particle and trail state, compacts the pool, and injects particle contributions into the grid.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `SimulationParticle`

Persistent GPU particle state. Several attributes share packed half pairs or flag bytes.

```cpp
struct alignas(16) SimulationParticle {
    float3 position;
    unsigned int size_timeoffset;
    unsigned int velocity_xy;
    unsigned int velocityz_fuel;
    float current_lifetime;
    float lifetime;
    unsigned int color_xy;
    unsigned int color_zw;
    unsigned int padding_color[2];
    unsigned int packed_bounciness_sliding;
    unsigned int smoke_flames;
    unsigned int temperature_velocityscale;
    unsigned int occlusion_displaysize;
    float3 previous_position;
    unsigned int mass_physics;
    unsigned int id;
    unsigned int padding0;
    unsigned int padding1;
    unsigned int padding2;
};
```

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:701](../../solver/particles.cu#L701) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:877](../../solver/particles.cu#L877) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×16 |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size_timeoffset`

Low half holds size. High half holds the birth-time offset used on the first step.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:703](../../solver/particles.cu#L703) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:874](../../solver/particles.cu#L874) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:712](../../solver/particles.cu#L712) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:889](../../solver/particles.cu#L889) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocityz_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:710](../../solver/particles.cu#L710) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:889](../../solver/particles.cu#L889) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1350](../../solver/particles.cu#L1350) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `current_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:808](../../solver/particles.cu#L808) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:890](../../solver/particles.cu#L890) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1340](../../solver/particles.cu#L1340) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:807](../../solver/particles.cu#L807) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:879](../../solver/particles.cu#L879) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×10 |
| [particles.cu:1215](../../solver/particles.cu#L1215) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1282](../../solver/particles.cu#L1282) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1312](../../solver/particles.cu#L1312) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1430](../../solver/particles.cu#L1430) | [`initialize_particles_kernel()`](../../solver/particles.cu#L1427) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:796](../../solver/particles.cu#L796) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1283](../../solver/particles.cu#L1283) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1353](../../solver/particles.cu#L1353) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1431](../../solver/particles.cu#L1431) | [`initialize_particles_kernel()`](../../solver/particles.cu#L1427) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_zw`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:797](../../solver/particles.cu#L797) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1353](../../solver/particles.cu#L1353) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `padding_color`

Two reserved 32-bit words preserve the offsets in the 96-byte particle record. Particle lighting reads `color_xy` and `color_zw`. [Particle light scatter](../../headless/render/interop.cu#L41)

### `packed_bounciness_sliding`

Low byte holds the emitter index. Bits 13–15 hold flags. The upper two bytes hold bounciness and sliding.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:806](../../solver/particles.cu#L806) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:880](../../solver/particles.cu#L880) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×18 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1311](../../solver/particles.cu#L1311) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_flames`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:707](../../solver/particles.cu#L707) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1349](../../solver/particles.cu#L1349) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `temperature_velocityscale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:709](../../solver/particles.cu#L709) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1342](../../solver/particles.cu#L1342) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `occlusion_displaysize`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:814](../../solver/particles.cu#L814) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:988](../../solver/particles.cu#L988) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1336](../../solver/particles.cu#L1336) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:702](../../solver/particles.cu#L702) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:877](../../solver/particles.cu#L877) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `mass_physics`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:706](../../solver/particles.cu#L706) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:886](../../solver/particles.cu#L886) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `id`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:817](../../solver/particles.cu#L817) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `padding0`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `padding1`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `padding2`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

## `ParticleEmitter`

GPU emitter settings used by existing particles during dynamics and volume injection.

```cpp
struct alignas(16) ParticleEmitter {
    float part_bounce_randomization;
    float part_tightness;
    float part_gravity_intensity;
    float part_velocity_damping;
    float part_colliders_repulsion_distance;
    float part_colliders_repulsion_intensity;
    int flags;
    int part_bound_type;
    int part_ground_type;
    int curve_fade_id;
    int size_curve;
    int start_shape;
    int num_shapes;
    int seed;
    float part_unfreeze_min_simulation_force;
    float part_unfreeze_min_particles_force;
};
```

### `part_bounce_randomization`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:215](../../headless/runtime/particle_sources.cu#L215) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:962](../../solver/particles.cu#L962) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:216](../../headless/runtime/particle_sources.cu#L216) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:913](../../solver/particles.cu#L913) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_gravity_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:217](../../headless/runtime/particle_sources.cu#L217) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:900](../../solver/particles.cu#L900) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_velocity_damping`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:218](../../headless/runtime/particle_sources.cu#L218) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:898](../../solver/particles.cu#L898) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_distance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:219](../../headless/runtime/particle_sources.cu#L219) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:931](../../solver/particles.cu#L931) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:220](../../headless/runtime/particle_sources.cu#L220) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:969](../../solver/particles.cu#L969) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:221](../../headless/runtime/particle_sources.cu#L221) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:954](../../solver/particles.cu#L954) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_bound_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:222](../../headless/runtime/particle_sources.cu#L222) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1072](../../solver/particles.cu#L1072) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_ground_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:223](../../headless/runtime/particle_sources.cu#L223) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1039](../../solver/particles.cu#L1039) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `curve_fade_id`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:251](../../headless/runtime/particle_sources.cu#L251) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1341](../../solver/particles.cu#L1341) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `size_curve`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:249](../../headless/runtime/particle_sources.cu#L249) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:987](../../solver/particles.cu#L987) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shape`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:234](../../headless/runtime/particle_sources.cu#L234) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1118](../../solver/particles.cu#L1118) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:235](../../headless/runtime/particle_sources.cu#L235) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1118](../../solver/particles.cu#L1118) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:224](../../headless/runtime/particle_sources.cu#L224) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:883](../../solver/particles.cu#L883) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_simulation_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:225](../../headless/runtime/particle_sources.cu#L225) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1032](../../solver/particles.cu#L1032) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_particles_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:226](../../headless/runtime/particle_sources.cu#L226) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:915](../../solver/particles.cu#L915) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `ParticleSpawnConfig`

Controls one emitter's birth range, transform history, spawn geometry, initial attributes, and filters.

```cpp
struct ParticleSpawnConfig {
    int part_trail_group{1};
    int num_shapes{};
    int start_shapes{};
    float3 min_bounds{};
    float3 max_bounds{};
    int pool_size{};
    int emission_count{};
    int new_particles_infinite{};
    int new_particles_emission_start{};
    int new_particles_emission_end{};
    float3 spawn_position{};
    float4 spawn_rotation{};
    float3 spawn_previous_position{};
    float4 spawn_previous_rotation{};
    float3 spawn_penultimate_position{};
    float4 spawn_penultimate_rotation{};
    float particles_size{};
    float particles_mass{};
    float particles_physics{};
    float particles_lifetime{};
    float4 particles_initial_color{};
    float particles_alpha{};
    int particles_initial_color_type{};
    int particles_initial_temperature_type{};
    float particles_max_speed{};
    float particles_lifetime_rnd{};
    float particles_time_rnd{};
    float particles_size_rnd{};
    float particles_mass_rnd{};
    float particles_physics_rnd{};
    int emitter_index{};
    int gradient_row{-1};
    int emitter_seed{};
    float time_in_seconds{};
    float particles_inv_cycle_duration{};
    float particles_inv_noise_frequency{};
    float particles_noise_speed{};
    float reference_velocity{};

    // ============================================================================
    // Emission Patterns and Shapes
    // ============================================================================
    int emission_type{};
    int emission_style{};
    int emission_cond{};
    int entangled_count{};
    int clumped_count{};
    float clumped_size{};
    float particles_fading_probability{};
    float3 emission_box_size{};
    float emission_box_bevel{};
    float3 emission_ellipsoid_size{};
    float emission_sphere_radius{};
    float emission_cylinder_height{};
    float emission_cylinder_radius{};
    float emission_tube_thickness{};
    float emission_spiral_radius{};
    float emission_spiral_revolutions{};
    float emission_spiral_height{};
    float emission_spiral_pinching{};
    float emission_torus_minor_radius{};
    float emission_torus_major_radius{};
    bool emission_surface{};
    float emission_jitter{};
    bool inject_components{};
    bool emit_frozen{};

    // ============================================================================
    // Initial Velocity and Collision Response
    // ============================================================================
    int part_initial_velocity_type{};
    float3 part_cone_direction{};
    bool part_cone_inherited{};
    float3 pos_force_offset{};
    float3 part_min_speed{};
    float3 part_max_speed{};
    bool part_extreme_speed{};
    float part_cone_spread{};
    float part_cone_filled{};
    float part_cone_rounding{};
    float part_emit_min{};
    float part_emit_max{};
    float part_speed_scale{};
    float particles_velocity_transfer{};
    float particles_force_rnd_coherent{};
    float particles_bounciness_min{};
    float particles_bounciness_max{};
    float particles_friction_min{};
    float particles_friction_max{};
    float particles_occlusion{};

    // ============================================================================
    // Volume Injection Channels
    // ============================================================================
    float part_inject_smoke{};
    float part_inject_flames{};
    float part_inject_temperature_min{};
    float part_inject_temperature_max{};
    int part_inject_temperature_ramp{};
    float part_inject_fuel{};
    float part_inject_velocity{};
    float units_scale{};
};
```

### `part_trail_group`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:330](../../solver/particles.cu#L330) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1625](../../solver/particles.cu#L1625) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1624) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1553](../../solver/particles.cu#L1553) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:233](../../headless/runtime/particle_sources.cu#L233) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:675](../../solver/particles.cu#L675) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:232](../../headless/runtime/particle_sources.cu#L232) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:675](../../solver/particles.cu#L675) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:673](../../solver/particles.cu#L673) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1560](../../solver/particles.cu#L1560) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:673](../../solver/particles.cu#L673) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1561](../../solver/particles.cu#L1561) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:336](../../solver/particles.cu#L336) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1554](../../solver/particles.cu#L1554) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emission_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:343](../../solver/particles.cu#L343) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1555](../../solver/particles.cu#L1555) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_infinite`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:349](../../solver/particles.cu#L349) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1556](../../solver/particles.cu#L1556) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_start`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:331](../../solver/particles.cu#L331) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1557](../../solver/particles.cu#L1557) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_end`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:332](../../solver/particles.cu#L332) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1625](../../solver/particles.cu#L1625) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1624) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1558](../../solver/particles.cu#L1558) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `spawn_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:76](../../headless/runtime/particle_sources.cu#L76) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:346](../../solver/particles.cu#L346) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:77](../../headless/runtime/particle_sources.cu#L77) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:347](../../solver/particles.cu#L347) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `spawn_previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:239](../../headless/runtime/particle_sources.cu#L239) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:344](../../solver/particles.cu#L344) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_previous_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:240](../../headless/runtime/particle_sources.cu#L240) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:345](../../solver/particles.cu#L345) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_penultimate_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:239](../../headless/runtime/particle_sources.cu#L239) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:344](../../solver/particles.cu#L344) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_penultimate_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:240](../../headless/runtime/particle_sources.cu#L240) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:345](../../solver/particles.cu#L345) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:188](../../headless/runtime/particle_sources.cu#L188) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:703](../../solver/particles.cu#L703) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_mass`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:189](../../headless/runtime/particle_sources.cu#L189) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:704](../../solver/particles.cu#L704) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_physics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:190](../../headless/runtime/particle_sources.cu#L190) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:705](../../solver/particles.cu#L705) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:191](../../headless/runtime/particle_sources.cu#L191) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:807](../../solver/particles.cu#L807) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:192](../../headless/runtime/particle_sources.cu#L192) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:711](../../solver/particles.cu#L711) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_alpha`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:193](../../headless/runtime/particle_sources.cu#L193) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:796](../../solver/particles.cu#L796) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:194](../../headless/runtime/particle_sources.cu#L194) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:761](../../solver/particles.cu#L761) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_temperature_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:195](../../headless/runtime/particle_sources.cu#L195) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:722](../../solver/particles.cu#L722) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:201](../../headless/runtime/particle_sources.cu#L201) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:749](../../solver/particles.cu#L749) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:191](../../headless/runtime/particle_sources.cu#L191) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:807](../../solver/particles.cu#L807) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_time_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:200](../../headless/runtime/particle_sources.cu#L200) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:696](../../solver/particles.cu#L696) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_size_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:188](../../headless/runtime/particle_sources.cu#L188) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:703](../../solver/particles.cu#L703) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_mass_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:189](../../headless/runtime/particle_sources.cu#L189) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:704](../../solver/particles.cu#L704) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_physics_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:190](../../headless/runtime/particle_sources.cu#L190) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:705](../../solver/particles.cu#L705) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `gradient_row`

Layer assigned to this expanded emission source when a gradient is connected to `particles_initial_color`. Headless packs connected gradients into consecutive texture layers. In the gradient-based birth-color path, a row of `-1` selects the configured initial color.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:284](../../headless/runtime/particle_sources.cu#L284) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:794](../../solver/particles.cu#L794) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emitter_index`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:805](../../solver/particles.cu#L805) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1559](../../solver/particles.cu#L1559) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:213](../../headless/runtime/particle_sources.cu#L213) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:349](../../solver/particles.cu#L349) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:349](../../solver/particles.cu#L349) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1562](../../solver/particles.cu#L1562) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_inv_cycle_duration`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:202](../../headless/runtime/particle_sources.cu#L202) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:736](../../solver/particles.cu#L736) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_inv_noise_frequency`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:203](../../headless/runtime/particle_sources.cu#L203) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:729](../../solver/particles.cu#L729) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:204](../../headless/runtime/particle_sources.cu#L204) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:730](../../solver/particles.cu#L730) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `reference_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:149](../../headless/runtime/particle_sources.cu#L149) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:668](../../solver/particles.cu#L668) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:89](../../headless/runtime/particle_sources.cu#L89) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:443](../../solver/particles.cu#L443) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_style`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:147](../../headless/runtime/particle_sources.cu#L147) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:370](../../solver/particles.cu#L370) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cond`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:148](../../headless/runtime/particle_sources.cu#L148) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:666](../../solver/particles.cu#L666) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `entangled_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:150](../../headless/runtime/particle_sources.cu#L150) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:315](../../solver/particles.cu#L315) | [`sample_entangled()`](../../solver/particles.cu#L313) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:377](../../solver/particles.cu#L377) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `clumped_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:151](../../headless/runtime/particle_sources.cu#L151) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:381](../../solver/particles.cu#L381) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `clumped_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:152](../../headless/runtime/particle_sources.cu#L152) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:108](../../solver/particles.cu#L108) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:434](../../solver/particles.cu#L434) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_fading_probability`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:205](../../headless/runtime/particle_sources.cu#L205) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:805](../../solver/particles.cu#L805) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_box_size`

Capsule sources store the axial segment length in X and the radius in Y. Rejection sampling uses a Z-aligned box with half-extents (radius, radius, half-length + radius). [Capsule sampling](../../solver/particles.cu#L191)

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:95](../../headless/runtime/particle_sources.cu#L95) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| [particles.cu:122](../../solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:132](../../solver/particles.cu#L132) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:155](../../solver/particles.cu#L155) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:172](../../solver/particles.cu#L172) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:185](../../solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:193](../../solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L191) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [particles.cu:199](../../solver/particles.cu#L199) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L197) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:207](../../solver/particles.cu#L207) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L205) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:214](../../solver/particles.cu#L214) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L212) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:466](../../solver/particles.cu#L466) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_box_bevel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:102](../../headless/runtime/particle_sources.cu#L102) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:122](../../solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:186](../../solver/particles.cu#L186) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_ellipsoid_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:131](../../headless/runtime/particle_sources.cu#L131) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:495](../../solver/particles.cu#L495) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:91](../../headless/runtime/particle_sources.cu#L91) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:480](../../solver/particles.cu#L480) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:114](../../headless/runtime/particle_sources.cu#L114) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:528](../../solver/particles.cu#L528) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:111](../../headless/runtime/particle_sources.cu#L111) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:527](../../solver/particles.cu#L527) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `emission_tube_thickness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:124](../../headless/runtime/particle_sources.cu#L124) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:544](../../solver/particles.cu#L544) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_spiral_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:136](../../headless/runtime/particle_sources.cu#L136) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:564](../../solver/particles.cu#L564) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_revolutions`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:137](../../headless/runtime/particle_sources.cu#L137) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:563](../../solver/particles.cu#L563) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:138](../../headless/runtime/particle_sources.cu#L138) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:565](../../solver/particles.cu#L565) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_pinching`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:139](../../headless/runtime/particle_sources.cu#L139) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:564](../../solver/particles.cu#L564) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_torus_minor_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:107](../../headless/runtime/particle_sources.cu#L107) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:580](../../solver/particles.cu#L580) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_torus_major_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:108](../../headless/runtime/particle_sources.cu#L108) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:581](../../solver/particles.cu#L581) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:153](../../headless/runtime/particle_sources.cu#L153) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:438](../../solver/particles.cu#L438) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |

### `emission_jitter`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:154](../../headless/runtime/particle_sources.cu#L154) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:605](../../solver/particles.cu#L605) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject_components`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:252](../../headless/runtime/particle_sources.cu#L252) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:174](../../headless/runtime/particle_sources.cu#L174) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:805](../../solver/particles.cu#L805) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_frozen`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:155](../../headless/runtime/particle_sources.cu#L155) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:805](../../solver/particles.cu#L805) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_initial_velocity_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:156](../../headless/runtime/particle_sources.cu#L156) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:606](../../solver/particles.cu#L606) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_direction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:157](../../headless/runtime/particle_sources.cu#L157) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:632](../../solver/particles.cu#L632) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_inherited`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:158](../../headless/runtime/particle_sources.cu#L158) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:632](../../solver/particles.cu#L632) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pos_force_offset`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:159](../../headless/runtime/particle_sources.cu#L159) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:651](../../solver/particles.cu#L651) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_min_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:160](../../headless/runtime/particle_sources.cu#L160) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:611](../../solver/particles.cu#L611) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:161](../../headless/runtime/particle_sources.cu#L161) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:611](../../solver/particles.cu#L611) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_extreme_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:162](../../headless/runtime/particle_sources.cu#L162) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:610](../../solver/particles.cu#L610) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_spread`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:163](../../headless/runtime/particle_sources.cu#L163) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:623](../../solver/particles.cu#L623) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_filled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:164](../../headless/runtime/particle_sources.cu#L164) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:625](../../solver/particles.cu#L625) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_cone_rounding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:165](../../headless/runtime/particle_sources.cu#L165) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:624](../../solver/particles.cu#L624) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_emit_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:167](../../headless/runtime/particle_sources.cu#L167) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:631](../../solver/particles.cu#L631) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_emit_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:168](../../headless/runtime/particle_sources.cu#L168) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:631](../../solver/particles.cu#L631) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_speed_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:169](../../headless/runtime/particle_sources.cu#L169) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:612](../../solver/particles.cu#L612) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:175](../../headless/runtime/particle_sources.cu#L175) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:689](../../solver/particles.cu#L689) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_force_rnd_coherent`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:176](../../headless/runtime/particle_sources.cu#L176) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:609](../../solver/particles.cu#L609) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_bounciness_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:207](../../headless/runtime/particle_sources.cu#L207) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:809](../../solver/particles.cu#L809) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_bounciness_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:208](../../headless/runtime/particle_sources.cu#L208) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:809](../../solver/particles.cu#L809) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:210](../../headless/runtime/particle_sources.cu#L210) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:811](../../solver/particles.cu#L811) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:211](../../headless/runtime/particle_sources.cu#L211) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:811](../../solver/particles.cu#L811) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_occlusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:212](../../headless/runtime/particle_sources.cu#L212) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:814](../../solver/particles.cu#L814) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:170](../../headless/runtime/particle_sources.cu#L170) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:707](../../solver/particles.cu#L707) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_flames`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:171](../../headless/runtime/particle_sources.cu#L171) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:708](../../solver/particles.cu#L708) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:197](../../headless/runtime/particle_sources.cu#L197) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:756](../../solver/particles.cu#L756) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:199](../../headless/runtime/particle_sources.cu#L199) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:756](../../solver/particles.cu#L756) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:250](../../headless/runtime/particle_sources.cu#L250) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:755](../../solver/particles.cu#L755) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:172](../../headless/runtime/particle_sources.cu#L172) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:710](../../solver/particles.cu#L710) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:173](../../headless/runtime/particle_sources.cu#L173) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:709](../../solver/particles.cu#L709) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `units_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:601](../../solver/particles.cu#L601) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1563](../../solver/particles.cu#L1563) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleSpawnParameters`

Binds the output particle pool, ID counter, and inputs used for one emitter's spawn dispatch.

```cpp
struct ParticleSpawnParameters {
    ParticleSpawnConfig config;
    SimulationParticle* particles{};
    unsigned int* counter{};
    SceneQueries queries;
    Field<Format::half4> velocity;
    Field<Format::float1> curves;
    cudaTextureObject_t gradients{};
};
```

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:108](../../solver/particles.cu#L108) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:122](../../solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:132](../../solver/particles.cu#L132) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:155](../../solver/particles.cu#L155) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:172](../../solver/particles.cu#L172) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:185](../../solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:193](../../solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L191) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [particles.cu:199](../../solver/particles.cu#L199) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L197) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:207](../../solver/particles.cu#L207) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L205) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:214](../../solver/particles.cu#L214) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L212) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:315](../../solver/particles.cu#L315) | [`sample_entangled()`](../../solver/particles.cu#L313) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:330](../../solver/particles.cu#L330) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×165 |
| [particles.cu:1625](../../solver/particles.cu#L1625) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1624) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1552](../../solver/particles.cu#L1552) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:348](../../solver/particles.cu#L348) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1564](../../solver/particles.cu#L1564) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counter`

Device counter incremented atomically to assign particle IDs.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:816](../../solver/particles.cu#L816) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1565](../../solver/particles.cu#L1565) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:675](../../solver/particles.cu#L675) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1566](../../solver/particles.cu#L1566) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:672](../../solver/particles.cu#L672) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1568](../../solver/particles.cu#L1568) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:755](../../solver/particles.cu#L755) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1569](../../solver/particles.cu#L1569) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:794](../../solver/particles.cu#L794) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1570](../../solver/particles.cu#L1570) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleDynamicsConfig`

Supplies domain bounds, timestep, unit conversion, and trail controls for a particle update.

```cpp
struct ParticleDynamicsConfig {
    float part_trail_inertia{};
    float part_trail_inverted_ramp{};
    int part_trail_group{1};
    int part_trail_folding{1};
    float part_trail_sphere_radius{};
    float part_trail_sphere_stretch{};
    float3 min_bounds{};
    float3 max_bounds{};
    float part_simulation_connected{};
    int forces_count{};
    float delta_time{};
    float units_scale{};
    float time_in_seconds{};
    int part_trail_type{};
};
```

### `part_trail_inertia`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:256](../../headless/runtime/scene_inputs.cu#L256) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1162](../../solver/particles.cu#L1162) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_inverted_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:257](../../headless/runtime/scene_inputs.cu#L257) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1161](../../solver/particles.cu#L1161) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_group`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:253](../../headless/runtime/scene_inputs.cu#L253) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:865](../../solver/particles.cu#L865) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [particles.cu:1629](../../solver/particles.cu#L1629) | [`Particles::update_particles()`](../../solver/particles.cu#L1628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1496](../../solver/particles.cu#L1496) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_folding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:254](../../headless/runtime/scene_inputs.cu#L254) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1150](../../solver/particles.cu#L1150) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:258](../../headless/runtime/scene_inputs.cu#L258) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:998](../../solver/particles.cu#L998) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_sphere_stretch`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:259](../../headless/runtime/scene_inputs.cu#L259) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1002](../../solver/particles.cu#L1002) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:902](../../solver/particles.cu#L902) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| [particles.cu:1604](../../solver/particles.cu#L1604) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:902](../../solver/particles.cu#L902) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1605](../../solver/particles.cu#L1605) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_simulation_connected`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:260](../../headless/runtime/scene_inputs.cu#L260) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1030](../../solver/particles.cu#L1030) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:911](../../solver/particles.cu#L911) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1609](../../solver/particles.cu#L1609) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `delta_time`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:874](../../solver/particles.cu#L874) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1606](../../solver/particles.cu#L1606) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `units_scale`

Conversion factor set to `voxel_size * 100` by the host.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:912](../../solver/particles.cu#L912) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1607](../../solver/particles.cu#L1607) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:883](../../solver/particles.cu#L883) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1608](../../solver/particles.cu#L1608) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_trail_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:255](../../headless/runtime/scene_inputs.cu#L255) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:990](../../solver/particles.cu#L990) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## `ParticleDynamicsParameters`

Binds the pool, emitters, scene queries, collision inputs, curves, and fluid velocity.

```cpp
struct ParticleDynamicsParameters {
    ParticleDynamicsConfig config;
    SimulationParticle* particles{};
    const ParticleEmitter* emitters{};
    const DistanceOp* particle_shapes{};
    const DistanceOp* collision_shapes{};
    Collider colliders[8]{};
    int collider_count{};
    unsigned int count{};
    SceneQueries queries;
    Field<Format::half4> velocity;
    Field<Format::float1> curves;
};
```

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:865](../../solver/particles.cu#L865) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×45 |
| [particles.cu:1629](../../solver/particles.cu#L1629) | [`Particles::update_particles()`](../../solver/particles.cu#L1628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1603](../../solver/particles.cu#L1603) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:873](../../solver/particles.cu#L873) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| [particles.cu:1610](../../solver/particles.cu#L1610) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:882](../../solver/particles.cu#L882) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1611](../../solver/particles.cu#L1611) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particle_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:839](../../solver/particles.cu#L839) | [`particle_mask()`](../../solver/particles.cu#L837) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1612](../../solver/particles.cu#L1612) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1613](../../solver/particles.cu#L1613) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:923](../../solver/particles.cu#L923) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1614](../../solver/particles.cu#L1614) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:922](../../solver/particles.cu#L922) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1615](../../solver/particles.cu#L1615) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:866](../../solver/particles.cu#L866) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1629](../../solver/particles.cu#L1629) | [`Particles::update_particles()`](../../solver/particles.cu#L1628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1616](../../solver/particles.cu#L1616) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:838](../../solver/particles.cu#L838) | [`particle_mask()`](../../solver/particles.cu#L837) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:911](../../solver/particles.cu#L911) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1617](../../solver/particles.cu#L1617) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:903](../../solver/particles.cu#L903) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1619](../../solver/particles.cu#L1619) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:987](../../solver/particles.cu#L987) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1620](../../solver/particles.cu#L1620) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleCompactionParameters`

Describes the active pool window and scratch used to compact contiguous trail groups.

```cpp
struct ParticleCompactionParameters {
    SimulationParticle* particles;
    unsigned int* indices;
    unsigned int* counters;
    unsigned int capacity;
    unsigned int start;
    unsigned int pool_size;
    unsigned int group_size;
};
```

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1215](../../solver/particles.cu#L1215) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1267](../../solver/particles.cu#L1267) | [`stage_particles_kernel()`](../../solver/particles.cu#L1259) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1282](../../solver/particles.cu#L1282) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1254](../../solver/particles.cu#L1254) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1267](../../solver/particles.cu#L1267) | [`stage_particles_kernel()`](../../solver/particles.cu#L1259) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1242](../../solver/particles.cu#L1242) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1266](../../solver/particles.cu#L1266) | [`stage_particles_kernel()`](../../solver/particles.cu#L1259) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1278](../../solver/particles.cu#L1278) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1637](../../solver/particles.cu#L1637) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1215](../../solver/particles.cu#L1215) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1265](../../solver/particles.cu#L1265) | [`stage_particles_kernel()`](../../solver/particles.cu#L1259) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1271](../../solver/particles.cu#L1271) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1638](../../solver/particles.cu#L1638) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `start`

First slot in the active pool window.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1214](../../solver/particles.cu#L1214) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1281](../../solver/particles.cu#L1281) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1267](../../solver/particles.cu#L1267) | [`stage_particles_kernel()`](../../solver/particles.cu#L1259) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1290](../../solver/particles.cu#L1290) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `group_size`

Number of contiguous slots per leader, including its trail.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1214](../../solver/particles.cu#L1214) | [`select_particles_kernel()`](../../solver/particles.cu#L1198) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1266](../../solver/particles.cu#L1266) | [`stage_particles_kernel()`](../../solver/particles.cu#L1259) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1278](../../solver/particles.cu#L1278) | [`commit_particles_kernel()`](../../solver/particles.cu#L1269) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1638](../../solver/particles.cu#L1638) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `ParticleInjectionParameters`

Binds the particle and emitter arrays, scalar fade curves, and two packed words per base voxel.

```cpp
struct ParticleInjectionParameters {
    const SimulationParticle* particles;
    const ParticleEmitter* emitters;
    unsigned int* accumulation;
    unsigned int count;
    float3 minimum;
    float3 maximum;
    int3 size;
    bool colored_smoke;
    Field<Format::float1> curves;
};
```

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1310](../../solver/particles.cu#L1310) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1319](../../solver/particles.cu#L1319) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

Two words per base cell for the velocity and scalar payloads.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1322](../../solver/particles.cu#L1322) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1649](../../solver/particles.cu#L1649) | [`Particles::inject_particles()`](../../solver/particles.cu#L1644) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1309](../../solver/particles.cu#L1309) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1650](../../solver/particles.cu#L1650) | [`Particles::inject_particles()`](../../solver/particles.cu#L1644) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1649](../../solver/particles.cu#L1649) | [`Particles::inject_particles()`](../../solver/particles.cu#L1644) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colored_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1654](../../solver/particles.cu#L1654) | [`Particles::inject_particles()`](../../solver/particles.cu#L1644) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1341](../../solver/particles.cu#L1341) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleSource`

Host emitter state with separate spawn and dynamics settings.

```cpp
struct ParticleSource {
    ParticleSpawnConfig spawn;
    ParticleEmitter physics;
    float rate;
    float burst_size;
    bool active;
    bool burst;
    explicit ParticleSource(const ParticleSpawnConfig& spawn, const ParticleEmitter& physics, float rate, float burst_size, bool active, bool burst)
        : spawn(spawn),
          physics(physics),
          rate(rate),
          burst_size(burst_size),
          active(active),
          burst(burst) {}
};
```

### `spawn`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1552](../../solver/particles.cu#L1552) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:241](../../solver/particles.cuh#L241) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:284](../../headless/runtime/particle_sources.cu#L284) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `physics`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1479](../../solver/particles.cu#L1479) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:242](../../solver/particles.cuh#L242) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `rate`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1514](../../solver/particles.cu#L1514) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:243](../../solver/particles.cuh#L243) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1517](../../solver/particles.cu#L1517) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:244](../../solver/particles.cuh#L244) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `active`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1514](../../solver/particles.cu#L1514) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:245](../../solver/particles.cuh#L245) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1517](../../solver/particles.cu#L1517) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cuh:246](../../solver/particles.cuh#L246) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleSourceState`

Tracks fractional births and the previous burst signal.

```cpp
struct ParticleSourceState {
    double fraction{};
    bool burst{};
};
```

### `fraction`

Unspent fractional births carried forward to the next step.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1514](../../solver/particles.cu#L1514) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst`

Previous burst signal used to detect the next rising edge.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1517](../../solver/particles.cu#L1517) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `Particles`

Owns GPU particle data, scratch buffers, gradients, and CPU scheduling state.

```cpp
struct Particles {
    std::vector<ParticleSource> sources;
    std::vector<ParticleSourceState> source_states;
    ParticleDynamicsConfig dynamics;
    bool enabled{};
    bool inject{};
    float3 minimum{};
    float3 maximum{};
    std::vector<DistanceOp> shapes;
    Field<Format::float4> gradients;

    // ============================================================================
    // Particle Pool and Device Buffers
    // ============================================================================
    unsigned int capacity{};
    unsigned int window_size{65536};
    unsigned int window_count{};
    unsigned int next_window{};
    unsigned int previous_group{1};
    unsigned int spawn_cursor{};
    unsigned int total_born{};
    ::cuda::buffer<SimulationParticle, ::cuda::mr::device_accessible> storage;
    ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> indices;
    ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> counters;
    ::cuda::buffer<ParticleEmitter, ::cuda::mr::device_accessible> emitters;
    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> shape_storage;
    ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> accumulation;
    Particles(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream);
    void reset();
    void upload_gradients(int2 size, ::cuda::std::span<const float4> values);
    void inject_volume(Grid& grid, const Scene& scene, bool colored_smoke, bool fast_upscaler);
    void advance(Grid& grid, const Scene& scene, float fps, float voxel_size, float time);

private:
    ::cuda::device_memory_pool& pool;
    ::cuda::stream_ref stream;
    FieldStorage gradient_storage;

    static void spawn_particles(const ParticleSpawnParameters& params, ::cuda::stream_ref stream);
    static void update_particles(const ParticleDynamicsParameters& params, ::cuda::stream_ref stream);
    static void compact_particles(const ParticleCompactionParameters& params, ::cuda::stream_ref stream);
    static void inject_particles(const ParticleInjectionParameters& params, Grid& grid, bool fast_upscaler, ::cuda::stream_ref stream);
};
```

### `sources`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:34](../../headless/runtime/particle_sources.cu#L34) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1478](../../solver/particles.cu#L1478) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1508](../../solver/particles.cu#L1508) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:248](../../headless/runtime/particle_sources.cu#L248) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:284](../../headless/runtime/particle_sources.cu#L284) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:248](../../headless/runtime/scene_inputs.cu#L248) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `source_states`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1445](../../solver/particles.cu#L1445) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1509](../../solver/particles.cu#L1509) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dynamics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:253](../../headless/runtime/scene_inputs.cu#L253) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1496](../../solver/particles.cu#L1496) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `enabled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:248](../../headless/runtime/scene_inputs.cu#L248) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:66](../../headless/runtime/runtime.cu#L66) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1476](../../solver/particles.cu#L1476) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1489](../../solver/particles.cu#L1489) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:36](../../headless/runtime/particle_sources.cu#L36) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1482](../../solver/particles.cu#L1482) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:252](../../headless/runtime/particle_sources.cu#L252) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:261](../../headless/runtime/scene_inputs.cu#L261) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1560](../../solver/particles.cu#L1560) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:262](../../headless/runtime/scene_inputs.cu#L262) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1561](../../solver/particles.cu#L1561) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:35](../../headless/runtime/particle_sources.cu#L35) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1542](../../solver/particles.cu#L1542) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:231](../../headless/runtime/particle_sources.cu#L231) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1458](../../solver/particles.cu#L1458) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1452) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1570](../../solver/particles.cu#L1570) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1450](../../solver/particles.cu#L1450) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1482](../../solver/particles.cu#L1482) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1502](../../solver/particles.cu#L1502) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1447](../../solver/particles.cu#L1447) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1502](../../solver/particles.cu#L1502) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1446](../../solver/particles.cu#L1446) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1502](../../solver/particles.cu#L1502) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `next_window`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1446](../../solver/particles.cu#L1446) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1502](../../solver/particles.cu#L1502) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `previous_group`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1448](../../solver/particles.cu#L1448) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1506](../../solver/particles.cu#L1506) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `spawn_cursor`

Pool position from which the next birth intervals are allocated.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1447](../../solver/particles.cu#L1447) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1506](../../solver/particles.cu#L1506) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `total_born`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1446](../../solver/particles.cu#L1446) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1523](../../solver/particles.cu#L1523) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1434](../../solver/particles.cu#L1434) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1450](../../solver/particles.cu#L1450) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1531](../../solver/particles.cu#L1531) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1435](../../solver/particles.cu#L1435) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1535](../../solver/particles.cu#L1535) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1436](../../solver/particles.cu#L1436) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1449](../../solver/particles.cu#L1449) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1504](../../solver/particles.cu#L1504) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1437](../../solver/particles.cu#L1437) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1480](../../solver/particles.cu#L1480) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1611](../../solver/particles.cu#L1611) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shape_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1438](../../solver/particles.cu#L1438) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1542](../../solver/particles.cu#L1542) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1439](../../solver/particles.cu#L1439) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1484](../../solver/particles.cu#L1484) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1440](../../solver/particles.cu#L1440) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1480](../../solver/particles.cu#L1480) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1528](../../solver/particles.cu#L1528) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1441](../../solver/particles.cu#L1441) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1449](../../solver/particles.cu#L1449) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1459](../../solver/particles.cu#L1459) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1452) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1480](../../solver/particles.cu#L1480) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1504](../../solver/particles.cu#L1504) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `gradient_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1460](../../solver/particles.cu#L1460) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1452) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static sites grouped by caller. BIND marks the switch arm that supplies a shape sampler and surface projector as template arguments. The shared spawn routine invokes the selected functions.

### `particle_mod()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:343](../../solver/particles.cu#L343) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_normalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:107](../../solver/particles.cu#L107) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:238](../../solver/particles.cu#L238) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L226) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:254](../../solver/particles.cu#L254) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L242) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:270](../../solver/particles.cu#L270) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L258) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:286](../../solver/particles.cu#L286) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:302](../../solver/particles.cu#L302) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L290) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:434](../../solver/particles.cu#L434) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [particles.cu:943](../../solver/particles.cu#L943) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `particle_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:92](../../solver/particles.cu#L92) | [`continuous_hash()`](../../solver/particles.cu#L84) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [particles.cu:106](../../solver/particles.cu#L106) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [particles.cu:316](../../solver/particles.cu#L316) | [`sample_entangled()`](../../solver/particles.cu#L313) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:353](../../solver/particles.cu#L353) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `particle_noise_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:48](../../solver/particles.cu#L48) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `particle_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:374](../../solver/particles.cu#L374) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `catmull_rom_spline()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:96](../../solver/particles.cu#L96) | [`continuous_hash()`](../../solver/particles.cu#L84) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:419](../../solver/particles.cu#L419) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `continuous_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:377](../../solver/particles.cu#L377) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `clump_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:381](../../solver/particles.cu#L381) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:188](../../solver/particles.cu#L188) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:229](../../solver/particles.cu#L229) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L226) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_capsule_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:245](../../solver/particles.cu#L245) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L242) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:202](../../solver/particles.cu#L202) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:261](../../solver/particles.cu#L261) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L258) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:209](../../solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:277](../../solver/particles.cu#L277) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:217](../../solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L212) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:293](../../solver/particles.cu#L293) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L290) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `get_spawned_pos_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:589](../../solver/particles.cu#L589) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:590](../../solver/particles.cu#L590) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:591](../../solver/particles.cu#L591) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:592](../../solver/particles.cu#L592) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:593](../../solver/particles.cu#L593) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:589](../../solver/particles.cu#L589) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:590](../../solver/particles.cu#L590) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:591](../../solver/particles.cu#L591) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:592](../../solver/particles.cu#L592) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:593](../../solver/particles.cu#L593) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `sample_entangled()`

For each of four Catmull–Rom control points, the helper tests seeded random coordinates with the selected shape sampler. Entangled seeds use `entangled_count`. Clumped centers and offsets use `clumped_count`. [Spawn styles](../../solver/particles.cu#L399)

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:417](../../solver/particles.cu#L417) | [`spawn_particles_kernel()`](../../solver/particles.cu#L329) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1626](../../solver/particles.cu#L1626) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1624) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::spawn_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1571](../../solver/particles.cu#L1571) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_hash_uint()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:883](../../solver/particles.cu#L883) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_bounce_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:961](../../solver/particles.cu#L961) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1118](../../solver/particles.cu#L1118) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `fib_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1008](../../solver/particles.cu#L1008) | [`update_particles_kernel()`](../../solver/particles.cu#L864) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `update_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1630](../../solver/particles.cu#L1630) | [`Particles::update_particles()`](../../solver/particles.cu#L1628) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::update_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1621](../../solver/particles.cu#L1621) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `select_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1638](../../solver/particles.cu#L1638) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `count_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1639](../../solver/particles.cu#L1639) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `stage_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1641](../../solver/particles.cu#L1641) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `commit_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1642](../../solver/particles.cu#L1642) | [`Particles::compact_particles()`](../../solver/particles.cu#L1632) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::compact_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1589](../../solver/particles.cu#L1589) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `pack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1342](../../solver/particles.cu#L1342) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1307) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `unpack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1380](../../solver/particles.cu#L1380) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1367) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `scatter_particle_injection_kernel()`

Each sample along a particle segment is discarded if any normalized coordinate falls outside [0, 1]. The two domain faces map to cell indices 0 and size − 1 on each axis. [Voxel coordinates](../../solver/particles.cu#L1326)

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1655](../../solver/particles.cu#L1655) | [`Particles::inject_particles()`](../../solver/particles.cu#L1644) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `apply_particle_injection_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1656](../../solver/particles.cu#L1656) | [`Particles::inject_particles()`](../../solver/particles.cu#L1644) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `Particles::inject_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1475) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `initialize_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1450](../../solver/particles.cu#L1450) | [`Particles::reset()`](../../solver/particles.cu#L1444) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [particles.cu:1532](../../solver/particles.cu#L1532) | [`Particles::advance()`](../../solver/particles.cu#L1488) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::Particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:1442](../../solver/particles.cu#L1442) | [`Particles::Particles()`](../../solver/particles.cu#L1433) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::upload_gradients()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:296](../../headless/runtime/particle_sources.cu#L296) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::inject_volume()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::advance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:90](../../solver/solver.cu#L90) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
