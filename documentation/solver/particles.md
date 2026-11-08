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
| [particles.cu:971](../../pyro/solver/particles.cu#L971) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1153](../../pyro/solver/particles.cu#L1153) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×16 |
| [particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size_timeoffset`

Low half holds size. High half holds the birth-time offset used on the first step.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:973](../../pyro/solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1150](../../pyro/solver/particles.cu#L1150) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:982](../../pyro/solver/particles.cu#L982) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1165](../../pyro/solver/particles.cu#L1165) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocityz_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:980](../../pyro/solver/particles.cu#L980) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1165](../../pyro/solver/particles.cu#L1165) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1642](../../pyro/solver/particles.cu#L1642) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `current_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1078](../../pyro/solver/particles.cu#L1078) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1166](../../pyro/solver/particles.cu#L1166) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1632](../../pyro/solver/particles.cu#L1632) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1077](../../pyro/solver/particles.cu#L1077) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1155](../../pyro/solver/particles.cu#L1155) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×10 |
| [particles.cu:1495](../../pyro/solver/particles.cu#L1495) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1562](../../pyro/solver/particles.cu#L1562) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1604](../../pyro/solver/particles.cu#L1604) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1740](../../pyro/solver/particles.cu#L1740) | [`initialize_particles_kernel()`](../../pyro/solver/particles.cu#L1737) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1066](../../pyro/solver/particles.cu#L1066) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1563](../../pyro/solver/particles.cu#L1563) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1645](../../pyro/solver/particles.cu#L1645) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1741](../../pyro/solver/particles.cu#L1741) | [`initialize_particles_kernel()`](../../pyro/solver/particles.cu#L1737) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `color_zw`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1067](../../pyro/solver/particles.cu#L1067) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1645](../../pyro/solver/particles.cu#L1645) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `display_color_xy`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1085](../../pyro/solver/particles.cu#L1085) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `display_color_zw`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1086](../../pyro/solver/particles.cu#L1086) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `packed_bounciness_sliding`

Low byte holds the emitter index. Bits 13–15 hold flags. The upper two bytes hold bounciness and sliding.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1076](../../pyro/solver/particles.cu#L1076) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:1156](../../pyro/solver/particles.cu#L1156) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×18 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1603](../../pyro/solver/particles.cu#L1603) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_flames`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:977](../../pyro/solver/particles.cu#L977) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1641](../../pyro/solver/particles.cu#L1641) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `temperature_velocityscale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:979](../../pyro/solver/particles.cu#L979) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1634](../../pyro/solver/particles.cu#L1634) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `occlusion_displaysize`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1084](../../pyro/solver/particles.cu#L1084) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1264](../../pyro/solver/particles.cu#L1264) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1628](../../pyro/solver/particles.cu#L1628) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:972](../../pyro/solver/particles.cu#L972) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1153](../../pyro/solver/particles.cu#L1153) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `mass_physics`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:976](../../pyro/solver/particles.cu#L976) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1162](../../pyro/solver/particles.cu#L1162) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `id`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1089](../../pyro/solver/particles.cu#L1089) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
    float fading_rate;
    float velocity_scale;
    float alpha_att;
    float particles_occlusion;
    float roundness;
    int blur_type;
    float velocity_limit;
    float sharpness;
    float fixed_size;
    int particles_color_filter_type;
    float part_smoke_fading_rate;
    float particles_filter_min;
    float particles_filter_max;
    float part_flames_fading_rate;
    float part_temperature_fading_rate;
    float part_fuel_fading_rate;
    float part_velocity_fading_rate;
    float part_bounce_randomization;
    float part_tightness;
    float4 particles_modulation_color;
    float part_display_scale;
    float part_gravity_intensity;
    float part_velocity_damping;
    float color_att;
    float part_colliders_repulsion_distance;
    float part_colliders_repulsion_intensity;
    int part_blend_type;
    int flags;
    int part_bound_type;
    int part_ground_type;
    float particles_color_boost;
    int curve_fade_id;
    int size_curve;
    int start_shape;
    int num_shapes;
    int seed;
    float part_unfreeze_min_simulation_force;
    float part_unfreeze_min_particles_force;
    float dummy2;
    float dummy3;
};
```

### `fading_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:410](../../pyro/node/schema.cu#L410) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:411](../../pyro/node/schema.cu#L411) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `alpha_att`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:412](../../pyro/node/schema.cu#L412) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_occlusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:413](../../pyro/node/schema.cu#L413) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `roundness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:414](../../pyro/node/schema.cu#L414) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `blur_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:416](../../pyro/node/schema.cu#L416) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_limit`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:417](../../pyro/node/schema.cu#L417) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `sharpness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:418](../../pyro/node/schema.cu#L418) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `fixed_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:419](../../pyro/node/schema.cu#L419) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_color_filter_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:420](../../pyro/node/schema.cu#L420) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_smoke_fading_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:421](../../pyro/node/schema.cu#L421) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_filter_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:446](../../pyro/node/schema.cu#L446) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_filter_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:447](../../pyro/node/schema.cu#L447) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_flames_fading_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:422](../../pyro/node/schema.cu#L422) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_temperature_fading_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:423](../../pyro/node/schema.cu#L423) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_fuel_fading_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:424](../../pyro/node/schema.cu#L424) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_velocity_fading_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:425](../../pyro/node/schema.cu#L425) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_bounce_randomization`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:426](../../pyro/node/schema.cu#L426) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1238](../../pyro/solver/particles.cu#L1238) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:427](../../pyro/node/schema.cu#L427) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1189](../../pyro/solver/particles.cu#L1189) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_modulation_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:428](../../pyro/node/schema.cu#L428) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_display_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:429](../../pyro/node/schema.cu#L429) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_gravity_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:430](../../pyro/node/schema.cu#L430) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1176](../../pyro/solver/particles.cu#L1176) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_velocity_damping`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:431](../../pyro/node/schema.cu#L431) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1174](../../pyro/solver/particles.cu#L1174) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `color_att`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:432](../../pyro/node/schema.cu#L432) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_colliders_repulsion_distance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:433](../../pyro/node/schema.cu#L433) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1207](../../pyro/solver/particles.cu#L1207) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_colliders_repulsion_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:434](../../pyro/node/schema.cu#L434) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1245](../../pyro/solver/particles.cu#L1245) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_blend_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:435](../../pyro/node/schema.cu#L435) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:436](../../pyro/node/schema.cu#L436) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1230](../../pyro/solver/particles.cu#L1230) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `part_bound_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:437](../../pyro/node/schema.cu#L437) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1348](../../pyro/solver/particles.cu#L1348) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_ground_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:438](../../pyro/node/schema.cu#L438) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1315](../../pyro/solver/particles.cu#L1315) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_color_boost`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:439](../../pyro/node/schema.cu#L439) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curve_fade_id`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:541](../../pyro/node/runtime.cu#L541) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1633](../../pyro/solver/particles.cu#L1633) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `size_curve`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:539](../../pyro/node/runtime.cu#L539) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1263](../../pyro/solver/particles.cu#L1263) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shape`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:513](../../pyro/node/runtime.cu#L513) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1394](../../pyro/solver/particles.cu#L1394) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:514](../../pyro/node/runtime.cu#L514) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1394](../../pyro/solver/particles.cu#L1394) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:440](../../pyro/node/schema.cu#L440) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1159](../../pyro/solver/particles.cu#L1159) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_simulation_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:441](../../pyro/node/schema.cu#L441) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1308](../../pyro/solver/particles.cu#L1308) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_unfreeze_min_particles_force`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:442](../../pyro/node/schema.cu#L442) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1191](../../pyro/solver/particles.cu#L1191) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `dummy2`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `dummy3`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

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
| [particles.cu:378](../../pyro/solver/particles.cu#L378) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1094](../../pyro/solver/particles.cu#L1094) | [`Particles::spawn_particles()`](../../pyro/solver/particles.cu#L1093) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1863](../../pyro/solver/particles.cu#L1863) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:512](../../pyro/node/runtime.cu#L512) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:945](../../pyro/solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:511](../../pyro/node/runtime.cu#L511) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:945](../../pyro/solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:943](../../pyro/solver/particles.cu#L943) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1870](../../pyro/solver/particles.cu#L1870) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:943](../../pyro/solver/particles.cu#L943) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1871](../../pyro/solver/particles.cu#L1871) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:384](../../pyro/solver/particles.cu#L384) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1864](../../pyro/solver/particles.cu#L1864) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emission_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:391](../../pyro/solver/particles.cu#L391) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1865](../../pyro/solver/particles.cu#L1865) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_infinite`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:397](../../pyro/solver/particles.cu#L397) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1866](../../pyro/solver/particles.cu#L1866) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_start`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:379](../../pyro/solver/particles.cu#L379) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1867](../../pyro/solver/particles.cu#L1867) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `new_particles_emission_end`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:380](../../pyro/solver/particles.cu#L380) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1094](../../pyro/solver/particles.cu#L1094) | [`Particles::spawn_particles()`](../../pyro/solver/particles.cu#L1093) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1868](../../pyro/solver/particles.cu#L1868) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `spawn_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:272](../../pyro/node/schema.cu#L272) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:394](../../pyro/solver/particles.cu#L394) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:271](../../pyro/node/schema.cu#L271) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [particles.cu:395](../../pyro/solver/particles.cu#L395) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `spawn_previous_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:519](../../pyro/node/runtime.cu#L519) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:392](../../pyro/solver/particles.cu#L392) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_previous_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:520](../../pyro/node/runtime.cu#L520) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:393](../../pyro/solver/particles.cu#L393) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_penultimate_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:519](../../pyro/node/runtime.cu#L519) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:392](../../pyro/solver/particles.cu#L392) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_penultimate_rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:520](../../pyro/node/runtime.cu#L520) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:393](../../pyro/solver/particles.cu#L393) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:383](../../pyro/node/schema.cu#L383) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:973](../../pyro/solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_mass`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:384](../../pyro/node/schema.cu#L384) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:974](../../pyro/solver/particles.cu#L974) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_physics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:385](../../pyro/node/schema.cu#L385) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:975](../../pyro/solver/particles.cu#L975) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:386](../../pyro/node/schema.cu#L386) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1077](../../pyro/solver/particles.cu#L1077) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:387](../../pyro/node/schema.cu#L387) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:981](../../pyro/solver/particles.cu#L981) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_alpha`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:388](../../pyro/node/schema.cu#L388) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1066](../../pyro/solver/particles.cu#L1066) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_color_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:389](../../pyro/node/schema.cu#L389) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1031](../../pyro/solver/particles.cu#L1031) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_initial_temperature_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:390](../../pyro/node/schema.cu#L390) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:992](../../pyro/solver/particles.cu#L992) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:396](../../pyro/node/schema.cu#L396) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1019](../../pyro/solver/particles.cu#L1019) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_lifetime_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:386](../../pyro/node/schema.cu#L386) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1077](../../pyro/solver/particles.cu#L1077) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_time_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:395](../../pyro/node/schema.cu#L395) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:966](../../pyro/solver/particles.cu#L966) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_size_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:383](../../pyro/node/schema.cu#L383) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:973](../../pyro/solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_mass_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:384](../../pyro/node/schema.cu#L384) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:974](../../pyro/solver/particles.cu#L974) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_physics_rnd`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:385](../../pyro/node/schema.cu#L385) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:975](../../pyro/solver/particles.cu#L975) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emitter_index`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1064](../../pyro/solver/particles.cu#L1064) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1869](../../pyro/solver/particles.cu#L1869) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:408](../../pyro/node/schema.cu#L408) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:397](../../pyro/solver/particles.cu#L397) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:397](../../pyro/solver/particles.cu#L397) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1872](../../pyro/solver/particles.cu#L1872) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles_inv_cycle_duration`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:397](../../pyro/node/schema.cu#L397) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1006](../../pyro/solver/particles.cu#L1006) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `particles_inv_noise_frequency`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:398](../../pyro/node/schema.cu#L398) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:999](../../pyro/solver/particles.cu#L999) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `particles_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:399](../../pyro/node/schema.cu#L399) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1000](../../pyro/solver/particles.cu#L1000) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `reference_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:344](../../pyro/node/schema.cu#L344) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:938](../../pyro/solver/particles.cu#L938) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:282](../../pyro/node/schema.cu#L282) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:441](../../pyro/solver/particles.cu#L441) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_style`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:342](../../pyro/node/schema.cu#L342) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:418](../../pyro/solver/particles.cu#L418) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `emission_cond`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:343](../../pyro/node/schema.cu#L343) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:936](../../pyro/solver/particles.cu#L936) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `entangled_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:345](../../pyro/node/schema.cu#L345) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:319](../../pyro/solver/particles.cu#L319) | [`get_spawned_pos_rounded_box_entangled()`](../../pyro/solver/particles.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:330](../../pyro/solver/particles.cu#L330) | [`get_spawned_pos_capsule_entangled()`](../../pyro/solver/particles.cu#L328) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:341](../../pyro/solver/particles.cu#L341) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../pyro/solver/particles.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:352](../../pyro/solver/particles.cu#L352) | [`get_spawned_pos_cone_entangled()`](../../pyro/solver/particles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:363](../../pyro/solver/particles.cu#L363) | [`get_spawned_pos_cone_rounded_entangled()`](../../pyro/solver/particles.cu#L361) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:425](../../pyro/solver/particles.cu#L425) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `clumped_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:346](../../pyro/node/schema.cu#L346) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:429](../../pyro/solver/particles.cu#L429) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `clumped_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:347](../../pyro/node/schema.cu#L347) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:108](../../pyro/solver/particles.cu#L108) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:636](../../pyro/solver/particles.cu#L636) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `particles_fading_probability`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:400](../../pyro/node/schema.cu#L400) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1075](../../pyro/solver/particles.cu#L1075) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_box_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:288](../../pyro/node/schema.cu#L288) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| [particles.cu:122](../../pyro/solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:132](../../pyro/solver/particles.cu#L132) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:145](../../pyro/solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:155](../../pyro/solver/particles.cu#L155) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:172](../../pyro/solver/particles.cu#L172) | [`signed_distance_cone_rounded()`](../../pyro/solver/particles.cu#L166) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:185](../../pyro/solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:194](../../pyro/solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:201](../../pyro/solver/particles.cu#L201) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:210](../../pyro/solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:218](../../pyro/solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:464](../../pyro/solver/particles.cu#L464) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_box_bevel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:295](../../pyro/node/schema.cu#L295) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:122](../../pyro/solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:186](../../pyro/solver/particles.cu#L186) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_ellipsoid_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:324](../../pyro/node/schema.cu#L324) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:493](../../pyro/solver/particles.cu#L493) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:284](../../pyro/node/schema.cu#L284) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:478](../../pyro/solver/particles.cu#L478) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:307](../../pyro/node/schema.cu#L307) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:526](../../pyro/solver/particles.cu#L526) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_cylinder_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:304](../../pyro/node/schema.cu#L304) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:525](../../pyro/solver/particles.cu#L525) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `emission_tube_thickness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:317](../../pyro/node/schema.cu#L317) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:542](../../pyro/solver/particles.cu#L542) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_spiral_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:329](../../pyro/node/schema.cu#L329) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:562](../../pyro/solver/particles.cu#L562) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_revolutions`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:330](../../pyro/node/schema.cu#L330) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:561](../../pyro/solver/particles.cu#L561) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_height`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:331](../../pyro/node/schema.cu#L331) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:563](../../pyro/solver/particles.cu#L563) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_spiral_pinching`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:332](../../pyro/node/schema.cu#L332) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:562](../../pyro/solver/particles.cu#L562) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_torus_minor_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:300](../../pyro/node/schema.cu#L300) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:578](../../pyro/solver/particles.cu#L578) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_torus_major_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:301](../../pyro/node/schema.cu#L301) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:579](../../pyro/solver/particles.cu#L579) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `emission_surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:348](../../pyro/node/schema.cu#L348) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:458](../../pyro/solver/particles.cu#L458) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 |

### `emission_jitter`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:349](../../pyro/node/schema.cu#L349) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:875](../../pyro/solver/particles.cu#L875) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject_components`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:542](../../pyro/node/runtime.cu#L542) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:369](../../pyro/node/schema.cu#L369) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1075](../../pyro/solver/particles.cu#L1075) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_frozen`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:350](../../pyro/node/schema.cu#L350) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1075](../../pyro/solver/particles.cu#L1075) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_initial_velocity_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:351](../../pyro/node/schema.cu#L351) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:876](../../pyro/solver/particles.cu#L876) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_direction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:352](../../pyro/node/schema.cu#L352) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:902](../../pyro/solver/particles.cu#L902) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_inherited`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:353](../../pyro/node/schema.cu#L353) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:902](../../pyro/solver/particles.cu#L902) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pos_force_offset`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:354](../../pyro/node/schema.cu#L354) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:921](../../pyro/solver/particles.cu#L921) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_min_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:355](../../pyro/node/schema.cu#L355) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:881](../../pyro/solver/particles.cu#L881) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_max_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:356](../../pyro/node/schema.cu#L356) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:881](../../pyro/solver/particles.cu#L881) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_extreme_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:357](../../pyro/node/schema.cu#L357) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:880](../../pyro/solver/particles.cu#L880) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_spread`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:358](../../pyro/node/schema.cu#L358) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:893](../../pyro/solver/particles.cu#L893) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_cone_filled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:359](../../pyro/node/schema.cu#L359) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:895](../../pyro/solver/particles.cu#L895) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_cone_rounding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:360](../../pyro/node/schema.cu#L360) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:894](../../pyro/solver/particles.cu#L894) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_emit_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:362](../../pyro/node/schema.cu#L362) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:901](../../pyro/solver/particles.cu#L901) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `part_emit_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:363](../../pyro/node/schema.cu#L363) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:901](../../pyro/solver/particles.cu#L901) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_speed_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:364](../../pyro/node/schema.cu#L364) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:882](../../pyro/solver/particles.cu#L882) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:370](../../pyro/node/schema.cu#L370) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:959](../../pyro/solver/particles.cu#L959) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_force_rnd_coherent`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:371](../../pyro/node/schema.cu#L371) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:879](../../pyro/solver/particles.cu#L879) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `particles_bounciness_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:402](../../pyro/node/schema.cu#L402) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1079](../../pyro/solver/particles.cu#L1079) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_bounciness_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:403](../../pyro/node/schema.cu#L403) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1079](../../pyro/solver/particles.cu#L1079) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:405](../../pyro/node/schema.cu#L405) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1081](../../pyro/solver/particles.cu#L1081) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_friction_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:406](../../pyro/node/schema.cu#L406) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1081](../../pyro/solver/particles.cu#L1081) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles_occlusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:407](../../pyro/node/schema.cu#L407) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1084](../../pyro/solver/particles.cu#L1084) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:365](../../pyro/node/schema.cu#L365) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:977](../../pyro/solver/particles.cu#L977) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_flames`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:366](../../pyro/node/schema.cu#L366) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:978](../../pyro/solver/particles.cu#L978) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:392](../../pyro/node/schema.cu#L392) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1026](../../pyro/solver/particles.cu#L1026) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:393](../../pyro/node/schema.cu#L393) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1026](../../pyro/solver/particles.cu#L1026) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_temperature_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:540](../../pyro/node/runtime.cu#L540) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1025](../../pyro/solver/particles.cu#L1025) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_fuel`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:367](../../pyro/node/schema.cu#L367) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:980](../../pyro/solver/particles.cu#L980) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_inject_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:368](../../pyro/node/schema.cu#L368) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:979](../../pyro/solver/particles.cu#L979) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `units_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:871](../../pyro/solver/particles.cu#L871) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1873](../../pyro/solver/particles.cu#L1873) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [particles.cu:108](../../pyro/solver/particles.cu#L108) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:122](../../pyro/solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:132](../../pyro/solver/particles.cu#L132) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:145](../../pyro/solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:155](../../pyro/solver/particles.cu#L155) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:172](../../pyro/solver/particles.cu#L172) | [`signed_distance_cone_rounded()`](../../pyro/solver/particles.cu#L166) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:185](../../pyro/solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:194](../../pyro/solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:201](../../pyro/solver/particles.cu#L201) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:210](../../pyro/solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:218](../../pyro/solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:319](../../pyro/solver/particles.cu#L319) | [`get_spawned_pos_rounded_box_entangled()`](../../pyro/solver/particles.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:330](../../pyro/solver/particles.cu#L330) | [`get_spawned_pos_capsule_entangled()`](../../pyro/solver/particles.cu#L328) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:341](../../pyro/solver/particles.cu#L341) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../pyro/solver/particles.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:352](../../pyro/solver/particles.cu#L352) | [`get_spawned_pos_cone_entangled()`](../../pyro/solver/particles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:363](../../pyro/solver/particles.cu#L363) | [`get_spawned_pos_cone_rounded_entangled()`](../../pyro/solver/particles.cu#L361) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:378](../../pyro/solver/particles.cu#L378) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×193 |
| [particles.cu:1094](../../pyro/solver/particles.cu#L1094) | [`Particles::spawn_particles()`](../../pyro/solver/particles.cu#L1093) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1862](../../pyro/solver/particles.cu#L1862) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:396](../../pyro/solver/particles.cu#L396) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1874](../../pyro/solver/particles.cu#L1874) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counter`

Device counter incremented atomically to assign particle IDs.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1088](../../pyro/solver/particles.cu#L1088) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1875](../../pyro/solver/particles.cu#L1875) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:945](../../pyro/solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1876](../../pyro/solver/particles.cu#L1876) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:942](../../pyro/solver/particles.cu#L942) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1878](../../pyro/solver/particles.cu#L1878) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1025](../../pyro/solver/particles.cu#L1025) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1879](../../pyro/solver/particles.cu#L1879) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1064](../../pyro/solver/particles.cu#L1064) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1880](../../pyro/solver/particles.cu#L1880) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `gradient_flags`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1064](../../pyro/solver/particles.cu#L1064) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1881](../../pyro/solver/particles.cu#L1881) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:583](../../pyro/node/runtime.cu#L583) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1438](../../pyro/solver/particles.cu#L1438) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_inverted_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:584](../../pyro/node/runtime.cu#L584) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1437](../../pyro/solver/particles.cu#L1437) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_group`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:580](../../pyro/node/runtime.cu#L580) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1141](../../pyro/solver/particles.cu#L1141) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [particles.cu:1470](../../pyro/solver/particles.cu#L1470) | [`Particles::update_particles()`](../../pyro/solver/particles.cu#L1469) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1806](../../pyro/solver/particles.cu#L1806) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_folding`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:581](../../pyro/node/runtime.cu#L581) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1426](../../pyro/solver/particles.cu#L1426) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `part_trail_sphere_radius`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:585](../../pyro/node/runtime.cu#L585) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1274](../../pyro/solver/particles.cu#L1274) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `part_trail_sphere_stretch`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:586](../../pyro/node/runtime.cu#L586) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1278](../../pyro/solver/particles.cu#L1278) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1178](../../pyro/solver/particles.cu#L1178) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| [particles.cu:1915](../../pyro/solver/particles.cu#L1915) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `max_bounds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1178](../../pyro/solver/particles.cu#L1178) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1916](../../pyro/solver/particles.cu#L1916) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_simulation_connected`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:587](../../pyro/node/runtime.cu#L587) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1306](../../pyro/solver/particles.cu#L1306) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1187](../../pyro/solver/particles.cu#L1187) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1920](../../pyro/solver/particles.cu#L1920) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `delta_time`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1150](../../pyro/solver/particles.cu#L1150) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1917](../../pyro/solver/particles.cu#L1917) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `units_scale`

Conversion factor set to `voxel_size * 100` by the host.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1188](../../pyro/solver/particles.cu#L1188) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1918](../../pyro/solver/particles.cu#L1918) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1159](../../pyro/solver/particles.cu#L1159) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1919](../../pyro/solver/particles.cu#L1919) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part_trail_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:582](../../pyro/node/runtime.cu#L582) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1266](../../pyro/solver/particles.cu#L1266) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| [particles.cu:1141](../../pyro/solver/particles.cu#L1141) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×45 |
| [particles.cu:1470](../../pyro/solver/particles.cu#L1470) | [`Particles::update_particles()`](../../pyro/solver/particles.cu#L1469) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1914](../../pyro/solver/particles.cu#L1914) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1149](../../pyro/solver/particles.cu#L1149) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| [particles.cu:1921](../../pyro/solver/particles.cu#L1921) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1158](../../pyro/solver/particles.cu#L1158) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1922](../../pyro/solver/particles.cu#L1922) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `particle_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1115](../../pyro/solver/particles.cu#L1115) | [`particle_mask()`](../../pyro/solver/particles.cu#L1113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1923](../../pyro/solver/particles.cu#L1923) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1924](../../pyro/solver/particles.cu#L1924) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1199](../../pyro/solver/particles.cu#L1199) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1925](../../pyro/solver/particles.cu#L1925) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1198](../../pyro/solver/particles.cu#L1198) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1926](../../pyro/solver/particles.cu#L1926) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1142](../../pyro/solver/particles.cu#L1142) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1470](../../pyro/solver/particles.cu#L1470) | [`Particles::update_particles()`](../../pyro/solver/particles.cu#L1469) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1927](../../pyro/solver/particles.cu#L1927) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1114](../../pyro/solver/particles.cu#L1114) | [`particle_mask()`](../../pyro/solver/particles.cu#L1113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1187](../../pyro/solver/particles.cu#L1187) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1928](../../pyro/solver/particles.cu#L1928) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1179](../../pyro/solver/particles.cu#L1179) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1930](../../pyro/solver/particles.cu#L1930) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1263](../../pyro/solver/particles.cu#L1263) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1931](../../pyro/solver/particles.cu#L1931) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleCompactionParameters`

Describes the active pool window and scratch used to compact contiguous trail groups.

```cpp
struct ParticleCompactionParameters {
    SimulationParticle* particles{};
    unsigned int* indices{};
    unsigned int* counters{};
    unsigned int capacity{};
    unsigned int start{};
    unsigned int pool_size{};
    unsigned int group_size{1};
};
```

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1495](../../pyro/solver/particles.cu#L1495) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1547](../../pyro/solver/particles.cu#L1547) | [`stage_particles_kernel()`](../../pyro/solver/particles.cu#L1539) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1562](../../pyro/solver/particles.cu#L1562) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1534](../../pyro/solver/particles.cu#L1534) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1547](../../pyro/solver/particles.cu#L1547) | [`stage_particles_kernel()`](../../pyro/solver/particles.cu#L1539) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1522](../../pyro/solver/particles.cu#L1522) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1546](../../pyro/solver/particles.cu#L1546) | [`stage_particles_kernel()`](../../pyro/solver/particles.cu#L1539) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1558](../../pyro/solver/particles.cu#L1558) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1577](../../pyro/solver/particles.cu#L1577) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1495](../../pyro/solver/particles.cu#L1495) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1545](../../pyro/solver/particles.cu#L1545) | [`stage_particles_kernel()`](../../pyro/solver/particles.cu#L1539) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1551](../../pyro/solver/particles.cu#L1551) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1578](../../pyro/solver/particles.cu#L1578) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `start`

First slot in the active pool window.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1494](../../pyro/solver/particles.cu#L1494) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1561](../../pyro/solver/particles.cu#L1561) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `pool_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1547](../../pyro/solver/particles.cu#L1547) | [`stage_particles_kernel()`](../../pyro/solver/particles.cu#L1539) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1570](../../pyro/solver/particles.cu#L1570) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `group_size`

Number of contiguous slots per leader, including its trail.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1494](../../pyro/solver/particles.cu#L1494) | [`select_particles_kernel()`](../../pyro/solver/particles.cu#L1478) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1546](../../pyro/solver/particles.cu#L1546) | [`stage_particles_kernel()`](../../pyro/solver/particles.cu#L1539) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1558](../../pyro/solver/particles.cu#L1558) | [`commit_particles_kernel()`](../../pyro/solver/particles.cu#L1549) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1578](../../pyro/solver/particles.cu#L1578) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `ParticleInjectionParameters`

Binds the particle and emitter arrays, scalar fade curves, and two packed words per base voxel.

```cpp
struct ParticleInjectionParameters {
    const SimulationParticle* particles{};
    const ParticleEmitter* emitters{};
    unsigned int* accumulation{};
    unsigned int count{};
    float3 minimum{};
    float3 maximum{};
    int3 size{};
    bool colored_smoke{};
    Field<Format::float1> curves;
};
```

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1602](../../pyro/solver/particles.cu#L1602) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1611](../../pyro/solver/particles.cu#L1611) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

Two words per base cell for the velocity and scalar payloads.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1614](../../pyro/solver/particles.cu#L1614) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1719](../../pyro/solver/particles.cu#L1719) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1714) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1601](../../pyro/solver/particles.cu#L1601) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1720](../../pyro/solver/particles.cu#L1720) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1714) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1719](../../pyro/solver/particles.cu#L1719) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1714) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colored_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1724](../../pyro/solver/particles.cu#L1724) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1714) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1633](../../pyro/solver/particles.cu#L1633) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ParticleSource`

Host emitter state with separate spawn and dynamics settings.

```cpp
struct ParticleSource {
    ParticleSpawnConfig spawn;
    ParticleEmitter physics{};
    float rate{};
    float burst_size{};
    bool active{};
    bool burst{};
};
```

### `spawn`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:511](../../pyro/node/runtime.cu#L511) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:268](../../pyro/node/schema.cu#L268) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1862](../../pyro/solver/particles.cu#L1862) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `physics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:513](../../pyro/node/runtime.cu#L513) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:409](../../pyro/node/schema.cu#L409) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1789](../../pyro/solver/particles.cu#L1789) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:264](../../pyro/node/schema.cu#L264) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1824](../../pyro/solver/particles.cu#L1824) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `burst_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:265](../../pyro/node/schema.cu#L265) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1827](../../pyro/solver/particles.cu#L1827) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:266](../../pyro/node/schema.cu#L266) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1824](../../pyro/solver/particles.cu#L1824) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `burst`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:267](../../pyro/node/schema.cu#L267) | [`SceneCompiler::compile_particle_source()`](../../pyro/node/schema.cu#L249) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1827](../../pyro/solver/particles.cu#L1827) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| [particles.cu:1824](../../pyro/solver/particles.cu#L1824) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `burst`

Previous burst signal used to detect the next rising edge.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1827](../../pyro/solver/particles.cu#L1827) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `Particles`

Owns GPU particle data, scratch buffers, gradients, and CPU scheduling state.

```cpp
struct Particles {
private:
    static void spawn_particles(const ParticleSpawnParameters& params, ::cuda::stream_ref stream);
    static void update_particles(const ParticleDynamicsParameters& params, ::cuda::stream_ref stream);
    static void compact_particles(const ParticleCompactionParameters& params, ::cuda::stream_ref stream);
    static void inject_particles(const ParticleInjectionParameters& params, Grid& grid, bool fast_upscaler, ::cuda::stream_ref stream);

public:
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
};
```

### `sources`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:495](../../pyro/node/runtime.cu#L495) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1788](../../pyro/solver/particles.cu#L1788) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1818](../../pyro/solver/particles.cu#L1818) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |

### `source_states`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1755](../../pyro/solver/particles.cu#L1755) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1819](../../pyro/solver/particles.cu#L1819) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dynamics`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:580](../../pyro/node/runtime.cu#L580) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [particles.cu:1806](../../pyro/solver/particles.cu#L1806) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `enabled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:575](../../pyro/node/runtime.cu#L575) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:718](../../pyro/node/runtime.cu#L718) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L705) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1786](../../pyro/solver/particles.cu#L1786) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1799](../../pyro/solver/particles.cu#L1799) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `inject`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:497](../../pyro/node/runtime.cu#L497) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1792](../../pyro/solver/particles.cu#L1792) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `minimum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:588](../../pyro/node/runtime.cu#L588) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1870](../../pyro/solver/particles.cu#L1870) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `maximum`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:589](../../pyro/node/runtime.cu#L589) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1871](../../pyro/solver/particles.cu#L1871) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:496](../../pyro/node/runtime.cu#L496) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1852](../../pyro/solver/particles.cu#L1852) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `gradients`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1768](../../pyro/solver/particles.cu#L1768) | [`Particles::upload_gradients()`](../../pyro/solver/particles.cu#L1762) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1880](../../pyro/solver/particles.cu#L1880) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `gradient_flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:652](../../pyro/node/runtime.cu#L652) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [particles.cu:1881](../../pyro/solver/particles.cu#L1881) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `capacity`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1760](../../pyro/solver/particles.cu#L1760) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1792](../../pyro/solver/particles.cu#L1792) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1812](../../pyro/solver/particles.cu#L1812) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_size`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1757](../../pyro/solver/particles.cu#L1757) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1812](../../pyro/solver/particles.cu#L1812) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `window_count`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1756](../../pyro/solver/particles.cu#L1756) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1812](../../pyro/solver/particles.cu#L1812) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `next_window`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1756](../../pyro/solver/particles.cu#L1756) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1812](../../pyro/solver/particles.cu#L1812) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `previous_group`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1758](../../pyro/solver/particles.cu#L1758) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1816](../../pyro/solver/particles.cu#L1816) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `spawn_cursor`

Pool position from which the next birth intervals are allocated.

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1757](../../pyro/solver/particles.cu#L1757) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1816](../../pyro/solver/particles.cu#L1816) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `total_born`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1756](../../pyro/solver/particles.cu#L1756) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1833](../../pyro/solver/particles.cu#L1833) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1744](../../pyro/solver/particles.cu#L1744) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1760](../../pyro/solver/particles.cu#L1760) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [particles.cu:1841](../../pyro/solver/particles.cu#L1841) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `indices`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1745](../../pyro/solver/particles.cu#L1745) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1845](../../pyro/solver/particles.cu#L1845) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `counters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1746](../../pyro/solver/particles.cu#L1746) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1759](../../pyro/solver/particles.cu#L1759) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1814](../../pyro/solver/particles.cu#L1814) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1747](../../pyro/solver/particles.cu#L1747) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1790](../../pyro/solver/particles.cu#L1790) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1922](../../pyro/solver/particles.cu#L1922) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shape_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1748](../../pyro/solver/particles.cu#L1748) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1852](../../pyro/solver/particles.cu#L1852) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulation`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1749](../../pyro/solver/particles.cu#L1749) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1794](../../pyro/solver/particles.cu#L1794) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1750](../../pyro/solver/particles.cu#L1750) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1790](../../pyro/solver/particles.cu#L1790) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1838](../../pyro/solver/particles.cu#L1838) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1751](../../pyro/solver/particles.cu#L1751) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [particles.cu:1759](../../pyro/solver/particles.cu#L1759) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [particles.cu:1769](../../pyro/solver/particles.cu#L1769) | [`Particles::upload_gradients()`](../../pyro/solver/particles.cu#L1762) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [particles.cu:1790](../../pyro/solver/particles.cu#L1790) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [particles.cu:1814](../../pyro/solver/particles.cu#L1814) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `gradient_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [particles.cu:1770](../../pyro/solver/particles.cu#L1770) | [`Particles::upload_gradients()`](../../pyro/solver/particles.cu#L1762) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `particle_mod()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:391](../../pyro/solver/particles.cu#L391) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_normalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:107](../../pyro/solver/particles.cu#L107) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:243](../../pyro/solver/particles.cu#L243) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:259](../../pyro/solver/particles.cu#L259) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:275](../../pyro/solver/particles.cu#L275) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:291](../../pyro/solver/particles.cu#L291) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:307](../../pyro/solver/particles.cu#L307) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:476](../../pyro/solver/particles.cu#L476) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×13 |
| [particles.cu:1219](../../pyro/solver/particles.cu#L1219) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `particle_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:92](../../pyro/solver/particles.cu#L92) | [`continuous_hash()`](../../pyro/solver/particles.cu#L84) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [particles.cu:106](../../pyro/solver/particles.cu#L106) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [particles.cu:320](../../pyro/solver/particles.cu#L320) | [`get_spawned_pos_rounded_box_entangled()`](../../pyro/solver/particles.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:331](../../pyro/solver/particles.cu#L331) | [`get_spawned_pos_capsule_entangled()`](../../pyro/solver/particles.cu#L328) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:342](../../pyro/solver/particles.cu#L342) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../pyro/solver/particles.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:353](../../pyro/solver/particles.cu#L353) | [`get_spawned_pos_cone_entangled()`](../../pyro/solver/particles.cu#L350) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:364](../../pyro/solver/particles.cu#L364) | [`get_spawned_pos_cone_rounded_entangled()`](../../pyro/solver/particles.cu#L361) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:401](../../pyro/solver/particles.cu#L401) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |

### `particle_noise_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:48](../../pyro/solver/particles.cu#L48) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `particle_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:422](../../pyro/solver/particles.cu#L422) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `catmull_rom_spline()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:96](../../pyro/solver/particles.cu#L96) | [`continuous_hash()`](../../pyro/solver/particles.cu#L84) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:620](../../pyro/solver/particles.cu#L620) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `continuous_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:425](../../pyro/solver/particles.cu#L425) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `clump_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:429](../../pyro/solver/particles.cu#L429) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:188](../../pyro/solver/particles.cu#L188) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:234](../../pyro/solver/particles.cu#L234) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_capsule_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:250](../../pyro/solver/particles.cu#L250) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:204](../../pyro/solver/particles.cu#L204) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:266](../../pyro/solver/particles.cu#L266) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:212](../../pyro/solver/particles.cu#L212) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:282](../../pyro/solver/particles.cu#L282) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `signed_distance_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:221](../../pyro/solver/particles.cu#L221) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:298](../../pyro/solver/particles.cu#L298) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `get_spawned_pos_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:322](../../pyro/solver/particles.cu#L322) | [`get_spawned_pos_rounded_box_entangled()`](../../pyro/solver/particles.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:603](../../pyro/solver/particles.cu#L603) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:333](../../pyro/solver/particles.cu#L333) | [`get_spawned_pos_capsule_entangled()`](../../pyro/solver/particles.cu#L328) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:657](../../pyro/solver/particles.cu#L657) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:344](../../pyro/solver/particles.cu#L344) | [`get_spawned_pos_rounded_cylinder_entangled()`](../../pyro/solver/particles.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:711](../../pyro/solver/particles.cu#L711) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:355](../../pyro/solver/particles.cu#L355) | [`get_spawned_pos_cone_entangled()`](../../pyro/solver/particles.cu#L350) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:765](../../pyro/solver/particles.cu#L765) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `get_spawned_pos_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:366](../../pyro/solver/particles.cu#L366) | [`get_spawned_pos_cone_rounded_entangled()`](../../pyro/solver/particles.cu#L361) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:819](../../pyro/solver/particles.cu#L819) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `spawn_on_surface_rounded_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:641](../../pyro/solver/particles.cu#L641) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:695](../../pyro/solver/particles.cu#L695) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_rounded_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:749](../../pyro/solver/particles.cu#L749) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:803](../../pyro/solver/particles.cu#L803) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `spawn_on_surface_cone_rounded()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:857](../../pyro/solver/particles.cu#L857) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `get_spawned_pos_rounded_box_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:615](../../pyro/solver/particles.cu#L615) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_capsule_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:669](../../pyro/solver/particles.cu#L669) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_rounded_cylinder_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:723](../../pyro/solver/particles.cu#L723) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_cone_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:777](../../pyro/solver/particles.cu#L777) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `get_spawned_pos_cone_rounded_entangled()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:831](../../pyro/solver/particles.cu#L831) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `spawn_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1095](../../pyro/solver/particles.cu#L1095) | [`Particles::spawn_particles()`](../../pyro/solver/particles.cu#L1093) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::spawn_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1882](../../pyro/solver/particles.cu#L1882) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_hash_uint()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1159](../../pyro/solver/particles.cu#L1159) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `particle_bounce_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1237](../../pyro/solver/particles.cu#L1237) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `particle_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1394](../../pyro/solver/particles.cu#L1394) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `fib_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1284](../../pyro/solver/particles.cu#L1284) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `update_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1471](../../pyro/solver/particles.cu#L1471) | [`Particles::update_particles()`](../../pyro/solver/particles.cu#L1469) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::update_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1932](../../pyro/solver/particles.cu#L1932) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `select_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1578](../../pyro/solver/particles.cu#L1578) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `count_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1579](../../pyro/solver/particles.cu#L1579) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `stage_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1581](../../pyro/solver/particles.cu#L1581) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `commit_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1582](../../pyro/solver/particles.cu#L1582) | [`Particles::compact_particles()`](../../pyro/solver/particles.cu#L1572) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::compact_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1900](../../pyro/solver/particles.cu#L1900) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `pack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1634](../../pyro/solver/particles.cu#L1634) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `unpack_particle_injection()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1672](../../pyro/solver/particles.cu#L1672) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `scatter_particle_injection_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1725](../../pyro/solver/particles.cu#L1725) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1714) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `apply_particle_injection_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1726](../../pyro/solver/particles.cu#L1726) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1714) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `Particles::inject_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1795](../../pyro/solver/particles.cu#L1795) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1785) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `initialize_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [particles.cu:1760](../../pyro/solver/particles.cu#L1760) | [`Particles::reset()`](../../pyro/solver/particles.cu#L1754) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [particles.cu:1842](../../pyro/solver/particles.cu#L1842) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1798) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Particles::Particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:16](../../pyro/solver/solver.cu#L16) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:26](../../pyro/solver/solver.cu#L26) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [particles.cu:1752](../../pyro/solver/particles.cu#L1752) | [`Particles::Particles()`](../../pyro/solver/particles.cu#L1743) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::upload_gradients()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:662](../../pyro/node/runtime.cu#L662) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::inject_volume()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:58](../../pyro/solver/solver.cu#L58) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Particles::advance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:89](../../pyro/solver/solver.cu#L89) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
