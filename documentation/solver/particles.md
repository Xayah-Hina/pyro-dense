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
    unsigned int display_color_xy;
    unsigned int display_color_zw;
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
| [particles.cu:971](../../solver/particles.cu#L971) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1149](../../solver/particles.cu#L1149) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×16 |
| [particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size_timeoffset`

Low half holds size. High half holds the birth-time offset used on the first step.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:973](../../solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1146](../../solver/particles.cu#L1146) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:982](../../solver/particles.cu#L982) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1161](../../solver/particles.cu#L1161) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocityz_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:980](../../solver/particles.cu#L980) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1161](../../solver/particles.cu#L1161) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1622](../../solver/particles.cu#L1622) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `current_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1078](../../solver/particles.cu#L1078) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1162](../../solver/particles.cu#L1162) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1612](../../solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1077](../../solver/particles.cu#L1077) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1151](../../solver/particles.cu#L1151) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×10 |
| [particles.cu:1487](../../solver/particles.cu#L1487) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1554](../../solver/particles.cu#L1554) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1584](../../solver/particles.cu#L1584) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1702](../../solver/particles.cu#L1702) | [`initialize_particles_kernel()`](../../solver/particles.cu#L1699) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1066](../../solver/particles.cu#L1066) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1555](../../solver/particles.cu#L1555) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1625](../../solver/particles.cu#L1625) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1703](../../solver/particles.cu#L1703) | [`initialize_particles_kernel()`](../../solver/particles.cu#L1699) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_zw`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1067](../../solver/particles.cu#L1067) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1625](../../solver/particles.cu#L1625) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `display_color_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1085](../../solver/particles.cu#L1085) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `display_color_zw`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1086](../../solver/particles.cu#L1086) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `packed_bounciness_sliding`

Low byte holds the emitter index. Bits 13–15 hold flags. The upper two bytes hold bounciness and sliding.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1076](../../solver/particles.cu#L1076) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:1152](../../solver/particles.cu#L1152) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×18 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1583](../../solver/particles.cu#L1583) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_flames`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:977](../../solver/particles.cu#L977) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1621](../../solver/particles.cu#L1621) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `temperature_velocityscale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:979](../../solver/particles.cu#L979) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1614](../../solver/particles.cu#L1614) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `occlusion_displaysize`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1084](../../solver/particles.cu#L1084) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1260](../../solver/particles.cu#L1260) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1608](../../solver/particles.cu#L1608) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:972](../../solver/particles.cu#L972) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1149](../../solver/particles.cu#L1149) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `mass_physics`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:976](../../solver/particles.cu#L976) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1158](../../solver/particles.cu#L1158) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `id`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1089](../../solver/particles.cu#L1089) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [particles.cu:1234](../../solver/particles.cu#L1234) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:216](../../headless/runtime/particle_sources.cu#L216) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1185](../../solver/particles.cu#L1185) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_gravity_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:217](../../headless/runtime/particle_sources.cu#L217) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1172](../../solver/particles.cu#L1172) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_velocity_damping`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:218](../../headless/runtime/particle_sources.cu#L218) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1170](../../solver/particles.cu#L1170) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_distance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:219](../../headless/runtime/particle_sources.cu#L219) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1203](../../solver/particles.cu#L1203) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:220](../../headless/runtime/particle_sources.cu#L220) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1241](../../solver/particles.cu#L1241) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:221](../../headless/runtime/particle_sources.cu#L221) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1226](../../solver/particles.cu#L1226) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_bound_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:222](../../headless/runtime/particle_sources.cu#L222) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1344](../../solver/particles.cu#L1344) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_ground_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:223](../../headless/runtime/particle_sources.cu#L223) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1311](../../solver/particles.cu#L1311) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `curve_fade_id`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:251](../../headless/runtime/particle_sources.cu#L251) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1613](../../solver/particles.cu#L1613) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `size_curve`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:249](../../headless/runtime/particle_sources.cu#L249) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1259](../../solver/particles.cu#L1259) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shape`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:234](../../headless/runtime/particle_sources.cu#L234) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1390](../../solver/particles.cu#L1390) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:235](../../headless/runtime/particle_sources.cu#L235) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1390](../../solver/particles.cu#L1390) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:224](../../headless/runtime/particle_sources.cu#L224) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1155](../../solver/particles.cu#L1155) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_simulation_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:225](../../headless/runtime/particle_sources.cu#L225) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1304](../../solver/particles.cu#L1304) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_particles_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:226](../../headless/runtime/particle_sources.cu#L226) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1187](../../solver/particles.cu#L1187) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| [particles.cu:378](../../solver/particles.cu#L378) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1898](../../solver/particles.cu#L1898) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1897) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1825](../../solver/particles.cu#L1825) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:233](../../headless/runtime/particle_sources.cu#L233) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:945](../../solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:232](../../headless/runtime/particle_sources.cu#L232) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:945](../../solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:943](../../solver/particles.cu#L943) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1832](../../solver/particles.cu#L1832) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:943](../../solver/particles.cu#L943) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1833](../../solver/particles.cu#L1833) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:384](../../solver/particles.cu#L384) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1826](../../solver/particles.cu#L1826) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emission_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:391](../../solver/particles.cu#L391) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1827](../../solver/particles.cu#L1827) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_infinite`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:397](../../solver/particles.cu#L397) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1828](../../solver/particles.cu#L1828) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_start`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:379](../../solver/particles.cu#L379) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1829](../../solver/particles.cu#L1829) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_end`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:380](../../solver/particles.cu#L380) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1898](../../solver/particles.cu#L1898) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1897) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1830](../../solver/particles.cu#L1830) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `spawn_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:76](../../headless/runtime/particle_sources.cu#L76) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:394](../../solver/particles.cu#L394) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:77](../../headless/runtime/particle_sources.cu#L77) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:395](../../solver/particles.cu#L395) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `spawn_previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:239](../../headless/runtime/particle_sources.cu#L239) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:392](../../solver/particles.cu#L392) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_previous_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:240](../../headless/runtime/particle_sources.cu#L240) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:393](../../solver/particles.cu#L393) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_penultimate_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:239](../../headless/runtime/particle_sources.cu#L239) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:392](../../solver/particles.cu#L392) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_penultimate_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:240](../../headless/runtime/particle_sources.cu#L240) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:393](../../solver/particles.cu#L393) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:188](../../headless/runtime/particle_sources.cu#L188) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:973](../../solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_mass`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:189](../../headless/runtime/particle_sources.cu#L189) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:974](../../solver/particles.cu#L974) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_physics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:190](../../headless/runtime/particle_sources.cu#L190) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:975](../../solver/particles.cu#L975) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:191](../../headless/runtime/particle_sources.cu#L191) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1077](../../solver/particles.cu#L1077) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:192](../../headless/runtime/particle_sources.cu#L192) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:981](../../solver/particles.cu#L981) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_alpha`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:193](../../headless/runtime/particle_sources.cu#L193) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1066](../../solver/particles.cu#L1066) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:194](../../headless/runtime/particle_sources.cu#L194) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1031](../../solver/particles.cu#L1031) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_temperature_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:195](../../headless/runtime/particle_sources.cu#L195) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:992](../../solver/particles.cu#L992) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:201](../../headless/runtime/particle_sources.cu#L201) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1019](../../solver/particles.cu#L1019) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:191](../../headless/runtime/particle_sources.cu#L191) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1077](../../solver/particles.cu#L1077) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_time_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:200](../../headless/runtime/particle_sources.cu#L200) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:966](../../solver/particles.cu#L966) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_size_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:188](../../headless/runtime/particle_sources.cu#L188) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:973](../../solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_mass_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:189](../../headless/runtime/particle_sources.cu#L189) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:974](../../solver/particles.cu#L974) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_physics_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:190](../../headless/runtime/particle_sources.cu#L190) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:975](../../solver/particles.cu#L975) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emitter_index`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1064](../../solver/particles.cu#L1064) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1831](../../solver/particles.cu#L1831) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:213](../../headless/runtime/particle_sources.cu#L213) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:397](../../solver/particles.cu#L397) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:397](../../solver/particles.cu#L397) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1834](../../solver/particles.cu#L1834) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_inv_cycle_duration`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:202](../../headless/runtime/particle_sources.cu#L202) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1006](../../solver/particles.cu#L1006) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_inv_noise_frequency`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:203](../../headless/runtime/particle_sources.cu#L203) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:999](../../solver/particles.cu#L999) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:204](../../headless/runtime/particle_sources.cu#L204) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1000](../../solver/particles.cu#L1000) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `reference_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:149](../../headless/runtime/particle_sources.cu#L149) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:938](../../solver/particles.cu#L938) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:89](../../headless/runtime/particle_sources.cu#L89) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:441](../../solver/particles.cu#L441) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_style`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:147](../../headless/runtime/particle_sources.cu#L147) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:418](../../solver/particles.cu#L418) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `emission_cond`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:148](../../headless/runtime/particle_sources.cu#L148) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:936](../../solver/particles.cu#L936) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `entangled_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:150](../../headless/runtime/particle_sources.cu#L150) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:319](../../solver/particles.cu#L319) | [`get_spawned_pos_rounded_box_entangled()`](../../solver/particles.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:330](../../solver/particles.cu#L330) | [`get_spawned_pos_capsule_entangled()`](../../solver/particles.cu#L328) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:341](../../solver/particles.cu#L341) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../solver/particles.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:352](../../solver/particles.cu#L352) | [`get_spawned_pos_cone_entangled()`](../../solver/particles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:363](../../solver/particles.cu#L363) | [`get_spawned_pos_cone_rounded_entangled()`](../../solver/particles.cu#L361) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:425](../../solver/particles.cu#L425) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `clumped_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:151](../../headless/runtime/particle_sources.cu#L151) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:429](../../solver/particles.cu#L429) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `clumped_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:152](../../headless/runtime/particle_sources.cu#L152) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:108](../../solver/particles.cu#L108) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:636](../../solver/particles.cu#L636) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `particles_fading_probability`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:205](../../headless/runtime/particle_sources.cu#L205) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1075](../../solver/particles.cu#L1075) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_box_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:95](../../headless/runtime/particle_sources.cu#L95) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| [particles.cu:122](../../solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:132](../../solver/particles.cu#L132) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:155](../../solver/particles.cu#L155) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:172](../../solver/particles.cu#L172) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:185](../../solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:194](../../solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:201](../../solver/particles.cu#L201) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:210](../../solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:218](../../solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:464](../../solver/particles.cu#L464) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| [particles.cu:493](../../solver/particles.cu#L493) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:91](../../headless/runtime/particle_sources.cu#L91) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:478](../../solver/particles.cu#L478) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:114](../../headless/runtime/particle_sources.cu#L114) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:526](../../solver/particles.cu#L526) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:111](../../headless/runtime/particle_sources.cu#L111) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:525](../../solver/particles.cu#L525) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `emission_tube_thickness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:124](../../headless/runtime/particle_sources.cu#L124) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:542](../../solver/particles.cu#L542) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_spiral_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:136](../../headless/runtime/particle_sources.cu#L136) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:562](../../solver/particles.cu#L562) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_revolutions`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:137](../../headless/runtime/particle_sources.cu#L137) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:561](../../solver/particles.cu#L561) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:138](../../headless/runtime/particle_sources.cu#L138) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:563](../../solver/particles.cu#L563) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_pinching`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:139](../../headless/runtime/particle_sources.cu#L139) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:562](../../solver/particles.cu#L562) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_torus_minor_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:107](../../headless/runtime/particle_sources.cu#L107) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:578](../../solver/particles.cu#L578) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_torus_major_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:108](../../headless/runtime/particle_sources.cu#L108) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:579](../../solver/particles.cu#L579) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:153](../../headless/runtime/particle_sources.cu#L153) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:458](../../solver/particles.cu#L458) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 |

### `emission_jitter`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:154](../../headless/runtime/particle_sources.cu#L154) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:875](../../solver/particles.cu#L875) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject_components`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:252](../../headless/runtime/particle_sources.cu#L252) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:174](../../headless/runtime/particle_sources.cu#L174) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1075](../../solver/particles.cu#L1075) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_frozen`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:155](../../headless/runtime/particle_sources.cu#L155) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1075](../../solver/particles.cu#L1075) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_initial_velocity_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:156](../../headless/runtime/particle_sources.cu#L156) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:876](../../solver/particles.cu#L876) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_direction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:157](../../headless/runtime/particle_sources.cu#L157) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:902](../../solver/particles.cu#L902) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_inherited`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:158](../../headless/runtime/particle_sources.cu#L158) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:902](../../solver/particles.cu#L902) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pos_force_offset`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:159](../../headless/runtime/particle_sources.cu#L159) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:921](../../solver/particles.cu#L921) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_min_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:160](../../headless/runtime/particle_sources.cu#L160) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:881](../../solver/particles.cu#L881) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:161](../../headless/runtime/particle_sources.cu#L161) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:881](../../solver/particles.cu#L881) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_extreme_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:162](../../headless/runtime/particle_sources.cu#L162) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:880](../../solver/particles.cu#L880) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_spread`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:163](../../headless/runtime/particle_sources.cu#L163) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:893](../../solver/particles.cu#L893) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_filled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:164](../../headless/runtime/particle_sources.cu#L164) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:895](../../solver/particles.cu#L895) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_cone_rounding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:165](../../headless/runtime/particle_sources.cu#L165) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:894](../../solver/particles.cu#L894) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_emit_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:167](../../headless/runtime/particle_sources.cu#L167) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:901](../../solver/particles.cu#L901) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_emit_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:168](../../headless/runtime/particle_sources.cu#L168) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:901](../../solver/particles.cu#L901) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_speed_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:169](../../headless/runtime/particle_sources.cu#L169) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:882](../../solver/particles.cu#L882) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:175](../../headless/runtime/particle_sources.cu#L175) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:959](../../solver/particles.cu#L959) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_force_rnd_coherent`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:176](../../headless/runtime/particle_sources.cu#L176) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:879](../../solver/particles.cu#L879) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_bounciness_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:207](../../headless/runtime/particle_sources.cu#L207) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1079](../../solver/particles.cu#L1079) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_bounciness_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:208](../../headless/runtime/particle_sources.cu#L208) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1079](../../solver/particles.cu#L1079) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:210](../../headless/runtime/particle_sources.cu#L210) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1081](../../solver/particles.cu#L1081) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:211](../../headless/runtime/particle_sources.cu#L211) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1081](../../solver/particles.cu#L1081) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_occlusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:212](../../headless/runtime/particle_sources.cu#L212) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1084](../../solver/particles.cu#L1084) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:170](../../headless/runtime/particle_sources.cu#L170) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:977](../../solver/particles.cu#L977) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_flames`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:171](../../headless/runtime/particle_sources.cu#L171) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:978](../../solver/particles.cu#L978) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:197](../../headless/runtime/particle_sources.cu#L197) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1026](../../solver/particles.cu#L1026) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:199](../../headless/runtime/particle_sources.cu#L199) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1026](../../solver/particles.cu#L1026) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:250](../../headless/runtime/particle_sources.cu#L250) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1025](../../solver/particles.cu#L1025) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:172](../../headless/runtime/particle_sources.cu#L172) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:980](../../solver/particles.cu#L980) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:173](../../headless/runtime/particle_sources.cu#L173) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:979](../../solver/particles.cu#L979) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `units_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:871](../../solver/particles.cu#L871) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1835](../../solver/particles.cu#L1835) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
    unsigned int gradient_flags{};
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
| [particles.cu:194](../../solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:201](../../solver/particles.cu#L201) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:210](../../solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:218](../../solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:319](../../solver/particles.cu#L319) | [`get_spawned_pos_rounded_box_entangled()`](../../solver/particles.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:330](../../solver/particles.cu#L330) | [`get_spawned_pos_capsule_entangled()`](../../solver/particles.cu#L328) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:341](../../solver/particles.cu#L341) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../solver/particles.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:352](../../solver/particles.cu#L352) | [`get_spawned_pos_cone_entangled()`](../../solver/particles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:363](../../solver/particles.cu#L363) | [`get_spawned_pos_cone_rounded_entangled()`](../../solver/particles.cu#L361) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:378](../../solver/particles.cu#L378) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×193 |
| [particles.cu:1898](../../solver/particles.cu#L1898) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1897) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1824](../../solver/particles.cu#L1824) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:396](../../solver/particles.cu#L396) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1836](../../solver/particles.cu#L1836) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counter`

Device counter incremented atomically to assign particle IDs.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1088](../../solver/particles.cu#L1088) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1837](../../solver/particles.cu#L1837) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:945](../../solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1838](../../solver/particles.cu#L1838) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:942](../../solver/particles.cu#L942) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1840](../../solver/particles.cu#L1840) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1025](../../solver/particles.cu#L1025) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1841](../../solver/particles.cu#L1841) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1064](../../solver/particles.cu#L1064) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1842](../../solver/particles.cu#L1842) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradient_flags`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1064](../../solver/particles.cu#L1064) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1843](../../solver/particles.cu#L1843) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:242](../../headless/runtime/scene_inputs.cu#L242) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1434](../../solver/particles.cu#L1434) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_inverted_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:243](../../headless/runtime/scene_inputs.cu#L243) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1433](../../solver/particles.cu#L1433) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_group`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:239](../../headless/runtime/scene_inputs.cu#L239) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1137](../../solver/particles.cu#L1137) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [particles.cu:1902](../../solver/particles.cu#L1902) | [`Particles::update_particles()`](../../solver/particles.cu#L1901) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1768](../../solver/particles.cu#L1768) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_folding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:240](../../headless/runtime/scene_inputs.cu#L240) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1422](../../solver/particles.cu#L1422) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:244](../../headless/runtime/scene_inputs.cu#L244) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1270](../../solver/particles.cu#L1270) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_sphere_stretch`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:245](../../headless/runtime/scene_inputs.cu#L245) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1274](../../solver/particles.cu#L1274) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1174](../../solver/particles.cu#L1174) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| [particles.cu:1877](../../solver/particles.cu#L1877) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1174](../../solver/particles.cu#L1174) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1878](../../solver/particles.cu#L1878) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_simulation_connected`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:246](../../headless/runtime/scene_inputs.cu#L246) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1302](../../solver/particles.cu#L1302) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1183](../../solver/particles.cu#L1183) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1882](../../solver/particles.cu#L1882) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `delta_time`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1146](../../solver/particles.cu#L1146) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1879](../../solver/particles.cu#L1879) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `units_scale`

Conversion factor set to `voxel_size * 100` by the host.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1184](../../solver/particles.cu#L1184) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1880](../../solver/particles.cu#L1880) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1155](../../solver/particles.cu#L1155) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1881](../../solver/particles.cu#L1881) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_trail_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:241](../../headless/runtime/scene_inputs.cu#L241) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1262](../../solver/particles.cu#L1262) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| [particles.cu:1137](../../solver/particles.cu#L1137) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×45 |
| [particles.cu:1902](../../solver/particles.cu#L1902) | [`Particles::update_particles()`](../../solver/particles.cu#L1901) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1876](../../solver/particles.cu#L1876) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1145](../../solver/particles.cu#L1145) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| [particles.cu:1883](../../solver/particles.cu#L1883) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1154](../../solver/particles.cu#L1154) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1884](../../solver/particles.cu#L1884) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particle_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1111](../../solver/particles.cu#L1111) | [`particle_mask()`](../../solver/particles.cu#L1109) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1885](../../solver/particles.cu#L1885) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1886](../../solver/particles.cu#L1886) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1195](../../solver/particles.cu#L1195) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1887](../../solver/particles.cu#L1887) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1194](../../solver/particles.cu#L1194) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1888](../../solver/particles.cu#L1888) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1138](../../solver/particles.cu#L1138) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1902](../../solver/particles.cu#L1902) | [`Particles::update_particles()`](../../solver/particles.cu#L1901) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1889](../../solver/particles.cu#L1889) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1110](../../solver/particles.cu#L1110) | [`particle_mask()`](../../solver/particles.cu#L1109) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1183](../../solver/particles.cu#L1183) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1890](../../solver/particles.cu#L1890) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1175](../../solver/particles.cu#L1175) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1892](../../solver/particles.cu#L1892) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1259](../../solver/particles.cu#L1259) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1893](../../solver/particles.cu#L1893) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [particles.cu:1487](../../solver/particles.cu#L1487) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1539](../../solver/particles.cu#L1539) | [`stage_particles_kernel()`](../../solver/particles.cu#L1531) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1554](../../solver/particles.cu#L1554) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1526](../../solver/particles.cu#L1526) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1539](../../solver/particles.cu#L1539) | [`stage_particles_kernel()`](../../solver/particles.cu#L1531) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1514](../../solver/particles.cu#L1514) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1538](../../solver/particles.cu#L1538) | [`stage_particles_kernel()`](../../solver/particles.cu#L1531) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1550](../../solver/particles.cu#L1550) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1910](../../solver/particles.cu#L1910) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1487](../../solver/particles.cu#L1487) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1537](../../solver/particles.cu#L1537) | [`stage_particles_kernel()`](../../solver/particles.cu#L1531) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1543](../../solver/particles.cu#L1543) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1911](../../solver/particles.cu#L1911) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `start`

First slot in the active pool window.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1553](../../solver/particles.cu#L1553) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1539](../../solver/particles.cu#L1539) | [`stage_particles_kernel()`](../../solver/particles.cu#L1531) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1562](../../solver/particles.cu#L1562) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `group_size`

Number of contiguous slots per leader, including its trail.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1486](../../solver/particles.cu#L1486) | [`select_particles_kernel()`](../../solver/particles.cu#L1470) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1538](../../solver/particles.cu#L1538) | [`stage_particles_kernel()`](../../solver/particles.cu#L1531) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1550](../../solver/particles.cu#L1550) | [`commit_particles_kernel()`](../../solver/particles.cu#L1541) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1911](../../solver/particles.cu#L1911) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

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
| [particles.cu:1582](../../solver/particles.cu#L1582) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1591](../../solver/particles.cu#L1591) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

Two words per base cell for the velocity and scalar payloads.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1594](../../solver/particles.cu#L1594) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1922](../../solver/particles.cu#L1922) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1581](../../solver/particles.cu#L1581) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1923](../../solver/particles.cu#L1923) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1922](../../solver/particles.cu#L1922) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colored_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1927](../../solver/particles.cu#L1927) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1613](../../solver/particles.cu#L1613) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:232](../../headless/runtime/particle_sources.cu#L232) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:75](../../headless/runtime/particle_sources.cu#L75) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1824](../../solver/particles.cu#L1824) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `physics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:234](../../headless/runtime/particle_sources.cu#L234) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:214](../../headless/runtime/particle_sources.cu#L214) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1751](../../solver/particles.cu#L1751) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:71](../../headless/runtime/particle_sources.cu#L71) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1786](../../solver/particles.cu#L1786) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `burst_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:72](../../headless/runtime/particle_sources.cu#L72) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1789](../../solver/particles.cu#L1789) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:73](../../headless/runtime/particle_sources.cu#L73) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1786](../../solver/particles.cu#L1786) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `burst`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:74](../../headless/runtime/particle_sources.cu#L74) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1789](../../solver/particles.cu#L1789) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| [particles.cu:1786](../../solver/particles.cu#L1786) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst`

Previous burst signal used to detect the next rising edge.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1789](../../solver/particles.cu#L1789) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
    unsigned int gradient_flags{};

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:34](../../headless/runtime/particle_sources.cu#L34) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1750](../../solver/particles.cu#L1750) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1780](../../solver/particles.cu#L1780) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |

### `source_states`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1717](../../solver/particles.cu#L1717) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1781](../../solver/particles.cu#L1781) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dynamics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:239](../../headless/runtime/scene_inputs.cu#L239) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1768](../../solver/particles.cu#L1768) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `enabled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:234](../../headless/runtime/scene_inputs.cu#L234) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:65](../../headless/runtime/runtime.cu#L65) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L64) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1748](../../solver/particles.cu#L1748) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1761](../../solver/particles.cu#L1761) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:36](../../headless/runtime/particle_sources.cu#L36) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1754](../../solver/particles.cu#L1754) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:247](../../headless/runtime/scene_inputs.cu#L247) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1832](../../solver/particles.cu#L1832) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:248](../../headless/runtime/scene_inputs.cu#L248) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1833](../../solver/particles.cu#L1833) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:35](../../headless/runtime/particle_sources.cu#L35) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1814](../../solver/particles.cu#L1814) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1730](../../solver/particles.cu#L1730) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1842](../../solver/particles.cu#L1842) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `gradient_flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:287](../../headless/runtime/particle_sources.cu#L287) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1843](../../solver/particles.cu#L1843) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1722](../../solver/particles.cu#L1722) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1754](../../solver/particles.cu#L1754) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1774](../../solver/particles.cu#L1774) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1719](../../solver/particles.cu#L1719) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1774](../../solver/particles.cu#L1774) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1718](../../solver/particles.cu#L1718) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1774](../../solver/particles.cu#L1774) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `next_window`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1718](../../solver/particles.cu#L1718) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1774](../../solver/particles.cu#L1774) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `previous_group`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1720](../../solver/particles.cu#L1720) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1778](../../solver/particles.cu#L1778) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `spawn_cursor`

Pool position from which the next birth intervals are allocated.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1719](../../solver/particles.cu#L1719) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1778](../../solver/particles.cu#L1778) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `total_born`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1718](../../solver/particles.cu#L1718) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1795](../../solver/particles.cu#L1795) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1706](../../solver/particles.cu#L1706) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1722](../../solver/particles.cu#L1722) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1803](../../solver/particles.cu#L1803) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1707](../../solver/particles.cu#L1707) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1807](../../solver/particles.cu#L1807) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1708](../../solver/particles.cu#L1708) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1721](../../solver/particles.cu#L1721) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1776](../../solver/particles.cu#L1776) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1709](../../solver/particles.cu#L1709) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1752](../../solver/particles.cu#L1752) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1884](../../solver/particles.cu#L1884) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shape_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1710](../../solver/particles.cu#L1710) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1814](../../solver/particles.cu#L1814) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1711](../../solver/particles.cu#L1711) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1756](../../solver/particles.cu#L1756) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1712](../../solver/particles.cu#L1712) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1752](../../solver/particles.cu#L1752) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1800](../../solver/particles.cu#L1800) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1713](../../solver/particles.cu#L1713) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1721](../../solver/particles.cu#L1721) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1731](../../solver/particles.cu#L1731) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1752](../../solver/particles.cu#L1752) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1776](../../solver/particles.cu#L1776) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `gradient_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1732](../../solver/particles.cu#L1732) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `particle_mod()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:391](../../solver/particles.cu#L391) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_normalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:107](../../solver/particles.cu#L107) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:243](../../solver/particles.cu#L243) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:259](../../solver/particles.cu#L259) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:275](../../solver/particles.cu#L275) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:291](../../solver/particles.cu#L291) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:307](../../solver/particles.cu#L307) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:476](../../solver/particles.cu#L476) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×13 |
| [particles.cu:1215](../../solver/particles.cu#L1215) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `particle_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:92](../../solver/particles.cu#L92) | [`continuous_hash()`](../../solver/particles.cu#L84) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [particles.cu:106](../../solver/particles.cu#L106) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [particles.cu:320](../../solver/particles.cu#L320) | [`get_spawned_pos_rounded_box_entangled()`](../../solver/particles.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:331](../../solver/particles.cu#L331) | [`get_spawned_pos_capsule_entangled()`](../../solver/particles.cu#L328) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:342](../../solver/particles.cu#L342) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../solver/particles.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:353](../../solver/particles.cu#L353) | [`get_spawned_pos_cone_entangled()`](../../solver/particles.cu#L350) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:364](../../solver/particles.cu#L364) | [`get_spawned_pos_cone_rounded_entangled()`](../../solver/particles.cu#L361) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:401](../../solver/particles.cu#L401) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |

### `particle_noise_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:48](../../solver/particles.cu#L48) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `particle_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:422](../../solver/particles.cu#L422) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `catmull_rom_spline()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:96](../../solver/particles.cu#L96) | [`continuous_hash()`](../../solver/particles.cu#L84) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:620](../../solver/particles.cu#L620) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `continuous_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:425](../../solver/particles.cu#L425) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `clump_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:429](../../solver/particles.cu#L429) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:188](../../solver/particles.cu#L188) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:234](../../solver/particles.cu#L234) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_capsule_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:250](../../solver/particles.cu#L250) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:204](../../solver/particles.cu#L204) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:266](../../solver/particles.cu#L266) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:212](../../solver/particles.cu#L212) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:282](../../solver/particles.cu#L282) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:221](../../solver/particles.cu#L221) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:298](../../solver/particles.cu#L298) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `get_spawned_pos_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:322](../../solver/particles.cu#L322) | [`get_spawned_pos_rounded_box_entangled()`](../../solver/particles.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:603](../../solver/particles.cu#L603) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:333](../../solver/particles.cu#L333) | [`get_spawned_pos_capsule_entangled()`](../../solver/particles.cu#L328) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:657](../../solver/particles.cu#L657) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:344](../../solver/particles.cu#L344) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../solver/particles.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:711](../../solver/particles.cu#L711) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:355](../../solver/particles.cu#L355) | [`get_spawned_pos_cone_entangled()`](../../solver/particles.cu#L350) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:765](../../solver/particles.cu#L765) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:366](../../solver/particles.cu#L366) | [`get_spawned_pos_cone_rounded_entangled()`](../../solver/particles.cu#L361) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:819](../../solver/particles.cu#L819) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `spawn_on_surface_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:641](../../solver/particles.cu#L641) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:695](../../solver/particles.cu#L695) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:749](../../solver/particles.cu#L749) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:803](../../solver/particles.cu#L803) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:857](../../solver/particles.cu#L857) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `get_spawned_pos_rounded_box_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:615](../../solver/particles.cu#L615) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_capsule_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:669](../../solver/particles.cu#L669) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_rounded_cylinder_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:723](../../solver/particles.cu#L723) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_cone_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:777](../../solver/particles.cu#L777) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_cone_rounded_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:831](../../solver/particles.cu#L831) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `spawn_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1899](../../solver/particles.cu#L1899) | [`Particles::spawn_particles()`](../../solver/particles.cu#L1897) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::spawn_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1844](../../solver/particles.cu#L1844) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_hash_uint()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1155](../../solver/particles.cu#L1155) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_bounce_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1233](../../solver/particles.cu#L1233) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1390](../../solver/particles.cu#L1390) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `fib_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1280](../../solver/particles.cu#L1280) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `update_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1903](../../solver/particles.cu#L1903) | [`Particles::update_particles()`](../../solver/particles.cu#L1901) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::update_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1894](../../solver/particles.cu#L1894) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `select_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1911](../../solver/particles.cu#L1911) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `count_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1912](../../solver/particles.cu#L1912) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `stage_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1914](../../solver/particles.cu#L1914) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `commit_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1915](../../solver/particles.cu#L1915) | [`Particles::compact_particles()`](../../solver/particles.cu#L1905) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::compact_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1862](../../solver/particles.cu#L1862) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `pack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1614](../../solver/particles.cu#L1614) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `unpack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1652](../../solver/particles.cu#L1652) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `scatter_particle_injection_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1928](../../solver/particles.cu#L1928) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `apply_particle_injection_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1929](../../solver/particles.cu#L1929) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `Particles::inject_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `initialize_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1722](../../solver/particles.cu#L1722) | [`Particles::reset()`](../../solver/particles.cu#L1716) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [particles.cu:1804](../../solver/particles.cu#L1804) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::Particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:1714](../../solver/particles.cu#L1714) | [`Particles::Particles()`](../../solver/particles.cu#L1705) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::upload_gradients()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:297](../../headless/runtime/particle_sources.cu#L297) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::inject_volume()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::advance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:90](../../solver/solver.cu#L90) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
