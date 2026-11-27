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
    unsigned int emitter_index;
    unsigned int padding1;
    unsigned int padding2;
};
```

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:702](../../solver/particles.cu#L702) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:879](../../solver/particles.cu#L879) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×16 |
| [particles.cu:1321](../../solver/particles.cu#L1321) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size_timeoffset`

Low half holds size. High half holds the birth-time offset used on the first step.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:704](../../solver/particles.cu#L704) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:876](../../solver/particles.cu#L876) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:713](../../solver/particles.cu#L713) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:890](../../solver/particles.cu#L890) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocityz_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:711](../../solver/particles.cu#L711) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:890](../../solver/particles.cu#L890) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1351](../../solver/particles.cu#L1351) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `current_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:810](../../solver/particles.cu#L810) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:891](../../solver/particles.cu#L891) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1341](../../solver/particles.cu#L1341) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:809](../../solver/particles.cu#L809) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:881](../../solver/particles.cu#L881) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×10 |
| [particles.cu:1216](../../solver/particles.cu#L1216) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1283](../../solver/particles.cu#L1283) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1313](../../solver/particles.cu#L1313) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1431](../../solver/particles.cu#L1431) | [`initialize_particles_kernel()`](../../solver/particles.cu#L1428) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:797](../../solver/particles.cu#L797) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1284](../../solver/particles.cu#L1284) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1354](../../solver/particles.cu#L1354) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1432](../../solver/particles.cu#L1432) | [`initialize_particles_kernel()`](../../solver/particles.cu#L1428) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_zw`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:798](../../solver/particles.cu#L798) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1354](../../solver/particles.cu#L1354) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `padding_color`

Two reserved 32-bit words preserve the offsets in the 96-byte particle record. Particle lighting reads `color_xy` and `color_zw`. [Particle light scatter](../../headless/render/interop.cu#L39)

### `packed_bounciness_sliding`

Bits 13–15 hold the fade, injection, and freeze flags. The upper two bytes hold bounciness and sliding.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:808](../../solver/particles.cu#L808) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:882](../../solver/particles.cu#L882) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×17 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1312](../../solver/particles.cu#L1312) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_flames`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:708](../../solver/particles.cu#L708) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1350](../../solver/particles.cu#L1350) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `temperature_velocityscale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:710](../../solver/particles.cu#L710) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1343](../../solver/particles.cu#L1343) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `occlusion_displaysize`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:816](../../solver/particles.cu#L816) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:989](../../solver/particles.cu#L989) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1337](../../solver/particles.cu#L1337) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:703](../../solver/particles.cu#L703) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:879](../../solver/particles.cu#L879) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:1321](../../solver/particles.cu#L1321) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `mass_physics`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:707](../../solver/particles.cu#L707) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:887](../../solver/particles.cu#L887) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `id`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:819](../../solver/particles.cu#L819) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_index`

Stable 32-bit source slot assigned at birth and carried through compaction. Dynamics, volume injection, and light scattering share this index.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:806](../../solver/particles.cu#L806) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:883](../../solver/particles.cu#L883) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:23](../../headless/render/interop.cu#L23) | [`scatter_particle_light_kernel()`](../../headless/render/interop.cu#L19) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:214](../../headless/playback/particle_sources.cu#L214) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:963](../../solver/particles.cu#L963) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:215](../../headless/playback/particle_sources.cu#L215) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:914](../../solver/particles.cu#L914) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_gravity_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:216](../../headless/playback/particle_sources.cu#L216) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:901](../../solver/particles.cu#L901) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_velocity_damping`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:217](../../headless/playback/particle_sources.cu#L217) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:899](../../solver/particles.cu#L899) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_distance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:218](../../headless/playback/particle_sources.cu#L218) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:932](../../solver/particles.cu#L932) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:219](../../headless/playback/particle_sources.cu#L219) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:970](../../solver/particles.cu#L970) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:220](../../headless/playback/particle_sources.cu#L220) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:955](../../solver/particles.cu#L955) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_bound_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:221](../../headless/playback/particle_sources.cu#L221) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1073](../../solver/particles.cu#L1073) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_ground_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:222](../../headless/playback/particle_sources.cu#L222) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1040](../../solver/particles.cu#L1040) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `curve_fade_id`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:252](../../headless/playback/particle_sources.cu#L252) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1342](../../solver/particles.cu#L1342) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `size_curve`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:250](../../headless/playback/particle_sources.cu#L250) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:988](../../solver/particles.cu#L988) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shape`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:232](../../headless/playback/particle_sources.cu#L232) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1119](../../solver/particles.cu#L1119) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:35](../../headless/playback/particle_sources.cu#L35) | [`ParticleSources::prepare()`](../../headless/playback/particle_sources.cu#L12) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:233](../../headless/playback/particle_sources.cu#L233) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1119](../../solver/particles.cu#L1119) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:223](../../headless/playback/particle_sources.cu#L223) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:884](../../solver/particles.cu#L884) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_simulation_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:224](../../headless/playback/particle_sources.cu#L224) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1033](../../solver/particles.cu#L1033) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_particles_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:225](../../headless/playback/particle_sources.cu#L225) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:916](../../solver/particles.cu#L916) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| [particles.cu:331](../../solver/particles.cu#L331) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1626](../../solver/particles.cu#L1626) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1625) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1554](../../solver/particles.cu#L1554) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:231](../../headless/playback/particle_sources.cu#L231) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:676](../../solver/particles.cu#L676) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:230](../../headless/playback/particle_sources.cu#L230) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:676](../../solver/particles.cu#L676) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:674](../../solver/particles.cu#L674) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1561](../../solver/particles.cu#L1561) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:674](../../solver/particles.cu#L674) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1562](../../solver/particles.cu#L1562) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:337](../../solver/particles.cu#L337) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1555](../../solver/particles.cu#L1555) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emission_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:344](../../solver/particles.cu#L344) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1556](../../solver/particles.cu#L1556) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_infinite`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:350](../../solver/particles.cu#L350) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1557](../../solver/particles.cu#L1557) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_start`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:332](../../solver/particles.cu#L332) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1558](../../solver/particles.cu#L1558) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_end`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:333](../../solver/particles.cu#L333) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1626](../../solver/particles.cu#L1626) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1625) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1559](../../solver/particles.cu#L1559) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `spawn_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:317](../../headless/playback/particle_sources.cu#L317) | [`ParticleSources::commit_transforms()`](../../headless/playback/particle_sources.cu#L308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:75](../../headless/playback/particle_sources.cu#L75) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:347](../../solver/particles.cu#L347) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:318](../../headless/playback/particle_sources.cu#L318) | [`ParticleSources::commit_transforms()`](../../headless/playback/particle_sources.cu#L308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:76](../../headless/playback/particle_sources.cu#L76) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:348](../../solver/particles.cu#L348) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `spawn_previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:315](../../headless/playback/particle_sources.cu#L315) | [`ParticleSources::commit_transforms()`](../../headless/playback/particle_sources.cu#L308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:237](../../headless/playback/particle_sources.cu#L237) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:345](../../solver/particles.cu#L345) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_previous_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:316](../../headless/playback/particle_sources.cu#L316) | [`ParticleSources::commit_transforms()`](../../headless/playback/particle_sources.cu#L308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:238](../../headless/playback/particle_sources.cu#L238) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:346](../../solver/particles.cu#L346) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_penultimate_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:315](../../headless/playback/particle_sources.cu#L315) | [`ParticleSources::commit_transforms()`](../../headless/playback/particle_sources.cu#L308) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:237](../../headless/playback/particle_sources.cu#L237) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:345](../../solver/particles.cu#L345) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_penultimate_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:316](../../headless/playback/particle_sources.cu#L316) | [`ParticleSources::commit_transforms()`](../../headless/playback/particle_sources.cu#L308) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:238](../../headless/playback/particle_sources.cu#L238) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:346](../../solver/particles.cu#L346) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:187](../../headless/playback/particle_sources.cu#L187) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:704](../../solver/particles.cu#L704) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_mass`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:188](../../headless/playback/particle_sources.cu#L188) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:705](../../solver/particles.cu#L705) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_physics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:189](../../headless/playback/particle_sources.cu#L189) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:706](../../solver/particles.cu#L706) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:190](../../headless/playback/particle_sources.cu#L190) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:809](../../solver/particles.cu#L809) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:191](../../headless/playback/particle_sources.cu#L191) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:712](../../solver/particles.cu#L712) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_alpha`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:192](../../headless/playback/particle_sources.cu#L192) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:797](../../solver/particles.cu#L797) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:193](../../headless/playback/particle_sources.cu#L193) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:762](../../solver/particles.cu#L762) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_temperature_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:194](../../headless/playback/particle_sources.cu#L194) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:723](../../solver/particles.cu#L723) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:200](../../headless/playback/particle_sources.cu#L200) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:750](../../solver/particles.cu#L750) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:190](../../headless/playback/particle_sources.cu#L190) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:809](../../solver/particles.cu#L809) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_time_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:199](../../headless/playback/particle_sources.cu#L199) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:697](../../solver/particles.cu#L697) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_size_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:187](../../headless/playback/particle_sources.cu#L187) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:704](../../solver/particles.cu#L704) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_mass_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:188](../../headless/playback/particle_sources.cu#L188) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:705](../../solver/particles.cu#L705) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_physics_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:189](../../headless/playback/particle_sources.cu#L189) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:706](../../solver/particles.cu#L706) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `gradient_row`

Layer assigned to this expanded emission source when a gradient is connected to `particles_initial_color`. Headless packs connected gradients into consecutive texture layers. In the gradient-based birth-color path, a row of `-1` selects the configured initial color.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:291](../../headless/playback/particle_sources.cu#L291) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:795](../../solver/particles.cu#L795) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emitter_index`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:806](../../solver/particles.cu#L806) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1560](../../solver/particles.cu#L1560) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:212](../../headless/playback/particle_sources.cu#L212) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:350](../../solver/particles.cu#L350) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:350](../../solver/particles.cu#L350) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1563](../../solver/particles.cu#L1563) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_inv_cycle_duration`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:201](../../headless/playback/particle_sources.cu#L201) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:737](../../solver/particles.cu#L737) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_inv_noise_frequency`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:202](../../headless/playback/particle_sources.cu#L202) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:730](../../solver/particles.cu#L730) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:203](../../headless/playback/particle_sources.cu#L203) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:731](../../solver/particles.cu#L731) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `reference_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:148](../../headless/playback/particle_sources.cu#L148) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:669](../../solver/particles.cu#L669) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:88](../../headless/playback/particle_sources.cu#L88) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:444](../../solver/particles.cu#L444) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_style`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:146](../../headless/playback/particle_sources.cu#L146) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:371](../../solver/particles.cu#L371) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cond`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:147](../../headless/playback/particle_sources.cu#L147) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:667](../../solver/particles.cu#L667) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `entangled_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:149](../../headless/playback/particle_sources.cu#L149) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:316](../../solver/particles.cu#L316) | [`sample_entangled()`](../../solver/particles.cu#L314) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:378](../../solver/particles.cu#L378) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `clumped_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:150](../../headless/playback/particle_sources.cu#L150) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:382](../../solver/particles.cu#L382) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `clumped_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:151](../../headless/playback/particle_sources.cu#L151) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:109](../../solver/particles.cu#L109) | [`clump_hash()`](../../solver/particles.cu#L99) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:435](../../solver/particles.cu#L435) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_fading_probability`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:204](../../headless/playback/particle_sources.cu#L204) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:807](../../solver/particles.cu#L807) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_box_size`

Capsule sources store the axial segment length in X and the radius in Y. Rejection sampling uses a Z-aligned box with half-extents (radius, radius, half-length + radius). [Capsule sampling](../../solver/particles.cu#L192)

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:94](../../headless/playback/particle_sources.cu#L94) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| [particles.cu:123](../../solver/particles.cu#L123) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L117) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:133](../../solver/particles.cu#L133) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:146](../../solver/particles.cu#L146) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L141) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:156](../../solver/particles.cu#L156) | [`signed_distance_cone()`](../../solver/particles.cu#L149) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:173](../../solver/particles.cu#L173) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L167) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:186](../../solver/particles.cu#L186) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L184) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:194](../../solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [particles.cu:200](../../solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:208](../../solver/particles.cu#L208) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:215](../../solver/particles.cu#L215) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L213) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:467](../../solver/particles.cu#L467) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_box_bevel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:101](../../headless/playback/particle_sources.cu#L101) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:123](../../solver/particles.cu#L123) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L117) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:187](../../solver/particles.cu#L187) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L184) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_ellipsoid_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:130](../../headless/playback/particle_sources.cu#L130) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:496](../../solver/particles.cu#L496) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:90](../../headless/playback/particle_sources.cu#L90) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:481](../../solver/particles.cu#L481) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:113](../../headless/playback/particle_sources.cu#L113) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:529](../../solver/particles.cu#L529) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:110](../../headless/playback/particle_sources.cu#L110) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:528](../../solver/particles.cu#L528) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `emission_tube_thickness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:123](../../headless/playback/particle_sources.cu#L123) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:545](../../solver/particles.cu#L545) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_spiral_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:135](../../headless/playback/particle_sources.cu#L135) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:565](../../solver/particles.cu#L565) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_revolutions`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:136](../../headless/playback/particle_sources.cu#L136) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:564](../../solver/particles.cu#L564) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:137](../../headless/playback/particle_sources.cu#L137) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:566](../../solver/particles.cu#L566) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_pinching`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:138](../../headless/playback/particle_sources.cu#L138) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:565](../../solver/particles.cu#L565) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_torus_minor_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:106](../../headless/playback/particle_sources.cu#L106) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:581](../../solver/particles.cu#L581) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_torus_major_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:107](../../headless/playback/particle_sources.cu#L107) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:582](../../solver/particles.cu#L582) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:152](../../headless/playback/particle_sources.cu#L152) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:439](../../solver/particles.cu#L439) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |

### `emission_jitter`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:153](../../headless/playback/particle_sources.cu#L153) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:606](../../solver/particles.cu#L606) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject_components`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:229](../../headless/playback/playback.cu#L229) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:173](../../headless/playback/particle_sources.cu#L173) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:807](../../solver/particles.cu#L807) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_frozen`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:154](../../headless/playback/particle_sources.cu#L154) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:807](../../solver/particles.cu#L807) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_initial_velocity_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:155](../../headless/playback/particle_sources.cu#L155) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:607](../../solver/particles.cu#L607) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_direction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:156](../../headless/playback/particle_sources.cu#L156) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:633](../../solver/particles.cu#L633) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_inherited`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:157](../../headless/playback/particle_sources.cu#L157) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:633](../../solver/particles.cu#L633) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pos_force_offset`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:158](../../headless/playback/particle_sources.cu#L158) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:652](../../solver/particles.cu#L652) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_min_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:159](../../headless/playback/particle_sources.cu#L159) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:612](../../solver/particles.cu#L612) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:160](../../headless/playback/particle_sources.cu#L160) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:612](../../solver/particles.cu#L612) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_extreme_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:161](../../headless/playback/particle_sources.cu#L161) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:611](../../solver/particles.cu#L611) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_spread`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:162](../../headless/playback/particle_sources.cu#L162) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:624](../../solver/particles.cu#L624) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_filled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:163](../../headless/playback/particle_sources.cu#L163) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:626](../../solver/particles.cu#L626) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_cone_rounding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:164](../../headless/playback/particle_sources.cu#L164) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:625](../../solver/particles.cu#L625) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_emit_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:166](../../headless/playback/particle_sources.cu#L166) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:632](../../solver/particles.cu#L632) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_emit_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:167](../../headless/playback/particle_sources.cu#L167) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:632](../../solver/particles.cu#L632) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_speed_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:168](../../headless/playback/particle_sources.cu#L168) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:613](../../solver/particles.cu#L613) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:174](../../headless/playback/particle_sources.cu#L174) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:690](../../solver/particles.cu#L690) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_force_rnd_coherent`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:175](../../headless/playback/particle_sources.cu#L175) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:610](../../solver/particles.cu#L610) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_bounciness_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:206](../../headless/playback/particle_sources.cu#L206) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:811](../../solver/particles.cu#L811) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_bounciness_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:207](../../headless/playback/particle_sources.cu#L207) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:811](../../solver/particles.cu#L811) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:209](../../headless/playback/particle_sources.cu#L209) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:813](../../solver/particles.cu#L813) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:210](../../headless/playback/particle_sources.cu#L210) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:813](../../solver/particles.cu#L813) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_occlusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:211](../../headless/playback/particle_sources.cu#L211) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:816](../../solver/particles.cu#L816) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:169](../../headless/playback/particle_sources.cu#L169) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:708](../../solver/particles.cu#L708) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_flames`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:170](../../headless/playback/particle_sources.cu#L170) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:709](../../solver/particles.cu#L709) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:196](../../headless/playback/particle_sources.cu#L196) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:757](../../solver/particles.cu#L757) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:198](../../headless/playback/particle_sources.cu#L198) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:757](../../solver/particles.cu#L757) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:251](../../headless/playback/particle_sources.cu#L251) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:756](../../solver/particles.cu#L756) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:171](../../headless/playback/particle_sources.cu#L171) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:711](../../solver/particles.cu#L711) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:172](../../headless/playback/particle_sources.cu#L172) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:710](../../solver/particles.cu#L710) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `units_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:602](../../solver/particles.cu#L602) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1564](../../solver/particles.cu#L1564) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [particles.cu:109](../../solver/particles.cu#L109) | [`clump_hash()`](../../solver/particles.cu#L99) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:123](../../solver/particles.cu#L123) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L117) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:133](../../solver/particles.cu#L133) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:146](../../solver/particles.cu#L146) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L141) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:156](../../solver/particles.cu#L156) | [`signed_distance_cone()`](../../solver/particles.cu#L149) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:173](../../solver/particles.cu#L173) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L167) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:186](../../solver/particles.cu#L186) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L184) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:194](../../solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [particles.cu:200](../../solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:208](../../solver/particles.cu#L208) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:215](../../solver/particles.cu#L215) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L213) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:316](../../solver/particles.cu#L316) | [`sample_entangled()`](../../solver/particles.cu#L314) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:331](../../solver/particles.cu#L331) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×165 |
| [particles.cu:1626](../../solver/particles.cu#L1626) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1625) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1553](../../solver/particles.cu#L1553) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:349](../../solver/particles.cu#L349) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1565](../../solver/particles.cu#L1565) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counter`

Device counter incremented atomically to assign particle IDs.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:818](../../solver/particles.cu#L818) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1566](../../solver/particles.cu#L1566) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:676](../../solver/particles.cu#L676) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1567](../../solver/particles.cu#L1567) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:673](../../solver/particles.cu#L673) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1569](../../solver/particles.cu#L1569) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:756](../../solver/particles.cu#L756) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1570](../../solver/particles.cu#L1570) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:795](../../solver/particles.cu#L795) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1571](../../solver/particles.cu#L1571) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:237](../../headless/playback/playback.cu#L237) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1163](../../solver/particles.cu#L1163) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_inverted_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:238](../../headless/playback/playback.cu#L238) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1162](../../solver/particles.cu#L1162) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_group`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:234](../../headless/playback/playback.cu#L234) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:867](../../solver/particles.cu#L867) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [particles.cu:1630](../../solver/particles.cu#L1630) | [`Particles::update_particles()`](../../solver/particles.cu#L1629) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1497](../../solver/particles.cu#L1497) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_folding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:235](../../headless/playback/playback.cu#L235) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1151](../../solver/particles.cu#L1151) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:239](../../headless/playback/playback.cu#L239) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:999](../../solver/particles.cu#L999) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_sphere_stretch`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:240](../../headless/playback/playback.cu#L240) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1003](../../solver/particles.cu#L1003) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:903](../../solver/particles.cu#L903) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| [particles.cu:1605](../../solver/particles.cu#L1605) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:903](../../solver/particles.cu#L903) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1606](../../solver/particles.cu#L1606) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_simulation_connected`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:241](../../headless/playback/playback.cu#L241) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1031](../../solver/particles.cu#L1031) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:912](../../solver/particles.cu#L912) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1610](../../solver/particles.cu#L1610) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `delta_time`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:876](../../solver/particles.cu#L876) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1607](../../solver/particles.cu#L1607) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `units_scale`

Conversion factor set to `voxel_size * 100` by the host.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:913](../../solver/particles.cu#L913) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1608](../../solver/particles.cu#L1608) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:884](../../solver/particles.cu#L884) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1609](../../solver/particles.cu#L1609) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_trail_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:236](../../headless/playback/playback.cu#L236) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:991](../../solver/particles.cu#L991) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| [particles.cu:867](../../solver/particles.cu#L867) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×45 |
| [particles.cu:1630](../../solver/particles.cu#L1630) | [`Particles::update_particles()`](../../solver/particles.cu#L1629) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1604](../../solver/particles.cu#L1604) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:875](../../solver/particles.cu#L875) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| [particles.cu:1611](../../solver/particles.cu#L1611) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:883](../../solver/particles.cu#L883) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1612](../../solver/particles.cu#L1612) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particle_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:841](../../solver/particles.cu#L841) | [`particle_mask()`](../../solver/particles.cu#L839) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1613](../../solver/particles.cu#L1613) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1614](../../solver/particles.cu#L1614) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:924](../../solver/particles.cu#L924) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1615](../../solver/particles.cu#L1615) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:923](../../solver/particles.cu#L923) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1616](../../solver/particles.cu#L1616) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:868](../../solver/particles.cu#L868) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1630](../../solver/particles.cu#L1630) | [`Particles::update_particles()`](../../solver/particles.cu#L1629) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1617](../../solver/particles.cu#L1617) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:840](../../solver/particles.cu#L840) | [`particle_mask()`](../../solver/particles.cu#L839) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:912](../../solver/particles.cu#L912) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1618](../../solver/particles.cu#L1618) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:904](../../solver/particles.cu#L904) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1620](../../solver/particles.cu#L1620) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:988](../../solver/particles.cu#L988) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1621](../../solver/particles.cu#L1621) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [particles.cu:1216](../../solver/particles.cu#L1216) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1268](../../solver/particles.cu#L1268) | [`stage_particles_kernel()`](../../solver/particles.cu#L1260) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1283](../../solver/particles.cu#L1283) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1255](../../solver/particles.cu#L1255) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1268](../../solver/particles.cu#L1268) | [`stage_particles_kernel()`](../../solver/particles.cu#L1260) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1243](../../solver/particles.cu#L1243) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1267](../../solver/particles.cu#L1267) | [`stage_particles_kernel()`](../../solver/particles.cu#L1260) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1279](../../solver/particles.cu#L1279) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1638](../../solver/particles.cu#L1638) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1216](../../solver/particles.cu#L1216) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1266](../../solver/particles.cu#L1266) | [`stage_particles_kernel()`](../../solver/particles.cu#L1260) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1272](../../solver/particles.cu#L1272) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1639](../../solver/particles.cu#L1639) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `start`

First slot in the active pool window.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1215](../../solver/particles.cu#L1215) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1282](../../solver/particles.cu#L1282) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1268](../../solver/particles.cu#L1268) | [`stage_particles_kernel()`](../../solver/particles.cu#L1260) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1291](../../solver/particles.cu#L1291) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `group_size`

Number of contiguous slots per leader, including its trail.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1215](../../solver/particles.cu#L1215) | [`select_particles_kernel()`](../../solver/particles.cu#L1199) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1267](../../solver/particles.cu#L1267) | [`stage_particles_kernel()`](../../solver/particles.cu#L1260) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1279](../../solver/particles.cu#L1279) | [`commit_particles_kernel()`](../../solver/particles.cu#L1270) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1639](../../solver/particles.cu#L1639) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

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
| [particles.cu:1311](../../solver/particles.cu#L1311) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1320](../../solver/particles.cu#L1320) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

Two words per base cell for the velocity and scalar payloads.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1323](../../solver/particles.cu#L1323) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1650](../../solver/particles.cu#L1650) | [`Particles::inject_particles()`](../../solver/particles.cu#L1645) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1310](../../solver/particles.cu#L1310) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1651](../../solver/particles.cu#L1651) | [`Particles::inject_particles()`](../../solver/particles.cu#L1645) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1321](../../solver/particles.cu#L1321) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1321](../../solver/particles.cu#L1321) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1321](../../solver/particles.cu#L1321) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1650](../../solver/particles.cu#L1650) | [`Particles::inject_particles()`](../../solver/particles.cu#L1645) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colored_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1655](../../solver/particles.cu#L1655) | [`Particles::inject_particles()`](../../solver/particles.cu#L1645) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1342](../../solver/particles.cu#L1342) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [particles.cu:1553](../../solver/particles.cu#L1553) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:241](../../solver/particles.cuh#L241) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:291](../../headless/playback/particle_sources.cu#L291) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `physics`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1480](../../solver/particles.cu#L1480) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:242](../../solver/particles.cuh#L242) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `rate`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1515](../../solver/particles.cu#L1515) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:243](../../solver/particles.cuh#L243) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1518](../../solver/particles.cu#L1518) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:244](../../solver/particles.cuh#L244) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:33](../../headless/playback/particle_sources.cu#L33) | [`ParticleSources::prepare()`](../../headless/playback/particle_sources.cu#L12) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1515](../../solver/particles.cu#L1515) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cuh:245](../../solver/particles.cuh#L245) | [`ParticleSource::ParticleSource()`](../../solver/particles.cuh#L240) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:34](../../headless/playback/particle_sources.cu#L34) | [`ParticleSources::prepare()`](../../headless/playback/particle_sources.cu#L12) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1518](../../solver/particles.cu#L1518) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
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
| [particles.cu:1515](../../solver/particles.cu#L1515) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst`

Previous burst signal used to detect the next rising edge.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1518](../../solver/particles.cu#L1518) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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

Headless assigns each emitter and source shape a persistent slot for the lifetime of playback. Removing a source stops new births. Existing particles keep their dynamics descriptor and lifetime curves.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:32](../../headless/playback/particle_sources.cu#L32) | [`ParticleSources::prepare()`](../../headless/playback/particle_sources.cu#L12) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1479](../../solver/particles.cu#L1479) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1509](../../solver/particles.cu#L1509) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:256](../../headless/playback/particle_sources.cu#L256) | [`ParticleSources::append()`](../../headless/playback/particle_sources.cu#L39) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:291](../../headless/playback/particle_sources.cu#L291) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:228](../../headless/playback/playback.cu#L228) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `source_states`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1446](../../solver/particles.cu#L1446) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1510](../../solver/particles.cu#L1510) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dynamics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:234](../../headless/playback/playback.cu#L234) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1497](../../solver/particles.cu#L1497) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `enabled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:228](../../headless/playback/playback.cu#L228) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:98](../../headless/session.cpp#L98) | [`Session::advance()`](../../headless/session.cpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1477](../../solver/particles.cu#L1477) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1490](../../solver/particles.cu#L1490) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:229](../../headless/playback/playback.cu#L229) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1483](../../solver/particles.cu#L1483) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:242](../../headless/playback/playback.cu#L242) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1561](../../solver/particles.cu#L1561) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:243](../../headless/playback/playback.cu#L243) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1562](../../solver/particles.cu#L1562) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:37](../../headless/playback/particle_sources.cu#L37) | [`ParticleSources::prepare()`](../../headless/playback/particle_sources.cu#L12) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1543](../../solver/particles.cu#L1543) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:160](../../headless/playback/playback.cu#L160) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1459](../../solver/particles.cu#L1459) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1453) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1571](../../solver/particles.cu#L1571) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:138](../../headless/render/interop.cu#L138) | [`Interop::publish()`](../../headless/render/interop.cu#L118) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1451](../../solver/particles.cu#L1451) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1483](../../solver/particles.cu#L1483) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1503](../../solver/particles.cu#L1503) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1448](../../solver/particles.cu#L1448) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1503](../../solver/particles.cu#L1503) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1447](../../solver/particles.cu#L1447) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1503](../../solver/particles.cu#L1503) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `next_window`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1447](../../solver/particles.cu#L1447) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1503](../../solver/particles.cu#L1503) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `previous_group`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1449](../../solver/particles.cu#L1449) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1507](../../solver/particles.cu#L1507) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `spawn_cursor`

Pool position from which the next birth intervals are allocated.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1448](../../solver/particles.cu#L1448) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1507](../../solver/particles.cu#L1507) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `total_born`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1447](../../solver/particles.cu#L1447) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1524](../../solver/particles.cu#L1524) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1435](../../solver/particles.cu#L1435) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1451](../../solver/particles.cu#L1451) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1532](../../solver/particles.cu#L1532) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1436](../../solver/particles.cu#L1436) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1536](../../solver/particles.cu#L1536) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1437](../../solver/particles.cu#L1437) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1450](../../solver/particles.cu#L1450) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1505](../../solver/particles.cu#L1505) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1438](../../solver/particles.cu#L1438) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1481](../../solver/particles.cu#L1481) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1612](../../solver/particles.cu#L1612) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shape_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1439](../../solver/particles.cu#L1439) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1543](../../solver/particles.cu#L1543) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1440](../../solver/particles.cu#L1440) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1485](../../solver/particles.cu#L1485) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1441](../../solver/particles.cu#L1441) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1481](../../solver/particles.cu#L1481) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1529](../../solver/particles.cu#L1529) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1442](../../solver/particles.cu#L1442) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1450](../../solver/particles.cu#L1450) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1460](../../solver/particles.cu#L1460) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1453) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1481](../../solver/particles.cu#L1481) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1505](../../solver/particles.cu#L1505) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `gradient_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1461](../../solver/particles.cu#L1461) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1453) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static sites grouped by caller. BIND marks the switch arm that supplies a shape sampler and surface projector as template arguments. The shared spawn routine invokes the selected functions.

### `particle_mod()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:344](../../solver/particles.cu#L344) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_normalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:108](../../solver/particles.cu#L108) | [`clump_hash()`](../../solver/particles.cu#L99) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:239](../../solver/particles.cu#L239) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L227) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:255](../../solver/particles.cu#L255) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L243) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:271](../../solver/particles.cu#L271) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L259) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:287](../../solver/particles.cu#L287) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L275) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:303](../../solver/particles.cu#L303) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L291) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:435](../../solver/particles.cu#L435) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [particles.cu:944](../../solver/particles.cu#L944) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `particle_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:93](../../solver/particles.cu#L93) | [`continuous_hash()`](../../solver/particles.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [particles.cu:107](../../solver/particles.cu#L107) | [`clump_hash()`](../../solver/particles.cu#L99) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [particles.cu:317](../../solver/particles.cu#L317) | [`sample_entangled()`](../../solver/particles.cu#L314) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:354](../../solver/particles.cu#L354) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `particle_noise_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:49](../../solver/particles.cu#L49) | [`particle_noise()`](../../solver/particles.cu#L40) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `particle_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:375](../../solver/particles.cu#L375) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `catmull_rom_spline()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:97](../../solver/particles.cu#L97) | [`continuous_hash()`](../../solver/particles.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:420](../../solver/particles.cu#L420) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `continuous_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:378](../../solver/particles.cu#L378) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `clump_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:382](../../solver/particles.cu#L382) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:189](../../solver/particles.cu#L189) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L184) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:230](../../solver/particles.cu#L230) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L227) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_capsule_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:246](../../solver/particles.cu#L246) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L243) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:203](../../solver/particles.cu#L203) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:262](../../solver/particles.cu#L262) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L259) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:210](../../solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L206) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:278](../../solver/particles.cu#L278) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L275) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:218](../../solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L213) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:294](../../solver/particles.cu#L294) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L291) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `get_spawned_pos_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:590](../../solver/particles.cu#L590) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:591](../../solver/particles.cu#L591) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:592](../../solver/particles.cu#L592) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:593](../../solver/particles.cu#L593) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `get_spawned_pos_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:594](../../solver/particles.cu#L594) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:590](../../solver/particles.cu#L590) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:591](../../solver/particles.cu#L591) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:592](../../solver/particles.cu#L592) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:593](../../solver/particles.cu#L593) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `spawn_on_surface_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:594](../../solver/particles.cu#L594) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>BIND</strong></span> ×1 |

### `sample_entangled()`

For each of four Catmull–Rom control points, the helper tests seeded random coordinates with the selected shape sampler. Entangled seeds use `entangled_count`. Clumped centers and offsets use `clumped_count`. [Spawn styles](../../solver/particles.cu#L400)

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:418](../../solver/particles.cu#L418) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1627](../../solver/particles.cu#L1627) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1625) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::spawn_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1572](../../solver/particles.cu#L1572) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_hash_uint()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:884](../../solver/particles.cu#L884) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_bounce_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:962](../../solver/particles.cu#L962) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1119](../../solver/particles.cu#L1119) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `fib_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1009](../../solver/particles.cu#L1009) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `update_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1631](../../solver/particles.cu#L1631) | [`Particles::update_particles()`](../../solver/particles.cu#L1629) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::update_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1622](../../solver/particles.cu#L1622) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `select_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1639](../../solver/particles.cu#L1639) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `count_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1640](../../solver/particles.cu#L1640) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `stage_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1642](../../solver/particles.cu#L1642) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `commit_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1643](../../solver/particles.cu#L1643) | [`Particles::compact_particles()`](../../solver/particles.cu#L1633) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::compact_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1590](../../solver/particles.cu#L1590) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `pack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1343](../../solver/particles.cu#L1343) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1308) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `unpack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1381](../../solver/particles.cu#L1381) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1368) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `scatter_particle_injection_kernel()`

Each sample along a particle segment is discarded if any normalized coordinate falls outside [0, 1]. The two domain faces map to cell indices 0 and size − 1 on each axis. [Voxel coordinates](../../solver/particles.cu#L1327)

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1656](../../solver/particles.cu#L1656) | [`Particles::inject_particles()`](../../solver/particles.cu#L1645) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `apply_particle_injection_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1657](../../solver/particles.cu#L1657) | [`Particles::inject_particles()`](../../solver/particles.cu#L1645) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `Particles::inject_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `initialize_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1451](../../solver/particles.cu#L1451) | [`Particles::reset()`](../../solver/particles.cu#L1445) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [particles.cu:1533](../../solver/particles.cu#L1533) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::Particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:1443](../../solver/particles.cu#L1443) | [`Particles::Particles()`](../../solver/particles.cu#L1434) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::upload_gradients()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:303](../../headless/playback/particle_sources.cu#L303) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::inject_volume()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::advance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:90](../../solver/solver.cu#L90) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
