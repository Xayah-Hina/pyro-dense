# Scene

Owns host scene descriptors, uploaded query data, layered curves, and shape-particle feedback.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `Particle`

GPU descriptor for a shape particle and its motion.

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

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:289](../../headless/playback/shape_particles.cu#L289) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:51](../../solver/scene_device.cuh#L51) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:64](../../solver/scene_device.cuh#L64) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:289](../../headless/playback/shape_particles.cu#L289) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:52](../../solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:69](../../solver/scene_device.cuh#L69) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:94](../../solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:289](../../headless/playback/shape_particles.cu#L289) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:66](../../solver/scene_device.cuh#L66) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:104](../../solver/scene.cu#L104) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `current_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:289](../../headless/playback/shape_particles.cu#L289) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `rotational_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:287](../../headless/playback/shape_particles.cu#L287) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:71](../../solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `impact_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:289](../../headless/playback/shape_particles.cu#L289) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:42](../../solver/scene_device.cuh#L42) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `impact_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:289](../../headless/playback/shape_particles.cu#L289) | [`ShapeParticlesState::append()`](../../headless/playback/shape_particles.cu#L283) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:41](../../solver/scene_device.cuh#L41) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## `DistanceOp`

One instruction in a shape stack. Its type selects a primitive, modifier, or blend. The scene runtime emits children before their parent operation. At the root and inside a shape transform, each child that contributes geometry after the first adds a union. For primitive shapes, the scene runtime applies the parent pose before resolving the previous pose and marking motion.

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
    int unused2[2];
    int particles_info;
    int is_moving;
};
```

### `rot`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:290](../../headless/playback/playback.cu#L290) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:116](../../headless/playback/burst.cu#L116) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:135](../../headless/playback/shape_inputs.cu#L135) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:181](../../solver/collision.cu#L181) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:328](../../solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:83](../../solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:121](../../solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:289](../../headless/playback/playback.cu#L289) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:117](../../headless/playback/burst.cu#L117) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:83](../../headless/playback/shape_inputs.cu#L83) | [`ShapeInputs::append()`](../../headless/playback/shape_inputs.cu#L48) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:134](../../headless/playback/shape_inputs.cu#L134) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:179](../../solver/collision.cu#L179) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:326](../../solver/forces.cu#L326) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:81](../../solver/scene_device.cuh#L81) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:119](../../solver/shape.cuh#L119) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:291](../../headless/playback/playback.cu#L291) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:115](../../headless/playback/burst.cu#L115) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:138](../../headless/playback/shape_inputs.cu#L138) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:180](../../solver/collision.cu#L180) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:327](../../solver/forces.cu#L327) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:82](../../solver/scene_device.cuh#L82) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:120](../../solver/shape.cuh#L120) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `previous_rot`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:290](../../headless/playback/playback.cu#L290) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:116](../../headless/playback/burst.cu#L116) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:137](../../headless/playback/shape_inputs.cu#L137) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:182](../../solver/collision.cu#L182) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:329](../../solver/forces.cu#L329) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:289](../../headless/playback/playback.cu#L289) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:117](../../headless/playback/burst.cu#L117) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:84](../../headless/playback/shape_inputs.cu#L84) | [`ShapeInputs::append()`](../../headless/playback/shape_inputs.cu#L48) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:136](../../headless/playback/shape_inputs.cu#L136) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:184](../../solver/collision.cu#L184) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:331](../../solver/forces.cu#L331) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:91](../../solver/scene_device.cuh#L91) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:291](../../headless/playback/playback.cu#L291) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:118](../../headless/playback/burst.cu#L118) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:138](../../headless/playback/shape_inputs.cu#L138) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:183](../../solver/collision.cu#L183) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:330](../../solver/forces.cu#L330) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `type`

Selects a primitive below 99, a unary modifier below 199, or a binary blend below 299.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:119](../../headless/playback/burst.cu#L119) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:76](../../headless/playback/shape_inputs.cu#L76) | [`ShapeInputs::append()`](../../headless/playback/shape_inputs.cu#L48) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:120](../../headless/playback/shape_inputs.cu#L120) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:65](../../solver/collision.cu#L65) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:139](../../solver/collision.cu#L139) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:278](../../solver/forces.cu#L278) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:56](../../headless/volume_process.cu#L56) | [`OutputParameters::mask_distance()`](../../headless/volume_process.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:80](../../solver/scene_device.cuh#L80) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:197](../../solver/scene_device.cuh#L197) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:440](../../solver/scene_device.cuh#L440) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:63](../../solver/shape.cuh#L63) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:107](../../solver/shape.cuh#L107) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:209](../../solver/shape.cuh#L209) | [`tell_me_which_input_wins()`](../../solver/shape.cuh#L207) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |

### `params`

For a sphere, slot 0 holds its radius and slot 1 holds the trace-mode bits. Grid conversion preserves those bits. For a capsule, slot 0 is the axial segment length and slot 1 is the radius. [World-to-grid conversion](../../headless/playback/shape_inputs.cu#L89) · [Sphere and capsule evaluation](../../solver/scene_device.cuh#L87)

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:294](../../headless/playback/playback.cu#L294) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/burst.cu:123](../../headless/playback/burst.cu#L123) | [`BurstState::append()`](../../headless/playback/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:90](../../headless/playback/shape_inputs.cu#L90) | [`ShapeInputs::append()`](../../headless/playback/shape_inputs.cu#L48) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:146](../../headless/playback/shape_inputs.cu#L146) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×45 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:79](../../solver/scene_device.cuh#L79) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:68](../../solver/shape.cuh#L68) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:108](../../solver/shape.cuh#L108) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×31 |

### `unused2`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `particles_info`

Packs the start index in the high 16 bits and the particle count in the low 16 bits. The connected output selects spheres (13), stretched capsules (14), or impacts (17). Both outputs can be wired independently. Empty particle sets emit no instruction. [Shape compilation](../../headless/playback/shape_inputs.cu#L128)

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:149](../../headless/playback/shape_inputs.cu#L149) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:122](../../solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `is_moving`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:288](../../headless/playback/playback.cu#L288) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:299](../../headless/playback/shape_inputs.cu#L299) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:177](../../solver/collision.cu#L177) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:470](../../solver/scene_device.cuh#L470) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Force`

Packed force descriptor with shape range, transform, and type-dependent parameters.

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

### `rot`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:416](../../headless/playback/playback.cu#L416) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:364](../../headless/playback/playback.cu#L364) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:414](../../headless/playback/playback.cu#L414) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:367](../../headless/playback/playback.cu#L367) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:314](../../solver/scene_device.cuh#L314) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:369](../../headless/playback/playback.cu#L369) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:315](../../solver/scene_device.cuh#L315) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:363](../../headless/playback/playback.cu#L363) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:311](../../solver/scene_device.cuh#L311) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:373](../../headless/playback/playback.cu#L373) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:317](../../solver/scene_device.cuh#L317) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `chaos_params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:401](../../headless/playback/playback.cu#L401) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:415](../../solver/scene_device.cuh#L415) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `weighting_params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:407](../../headless/playback/playback.cu#L407) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:301](../../solver/scene_device.cuh#L301) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:486](../../headless/session.cpp#L486) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:420](../../headless/playback/playback.cu#L420) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:295](../../solver/scene_device.cuh#L295) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:486](../../headless/session.cpp#L486) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:421](../../headless/playback/playback.cu#L421) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:294](../../solver/scene_device.cuh#L294) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `curl_noise`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:379](../../headless/playback/playback.cu#L379) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:327](../../solver/scene_device.cuh#L327) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Emitter`

Volume emitter descriptor including shape and force ranges, channel strengths, and velocity transfer.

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

### `emit_pulse_cycle`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:107](../../headless/graph/definitions/sources.cpp#L107) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:87](../../headless/graph/definitions/physics_bindings.hpp#L87) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:315](../../solver/forces.cu#L315) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:187](../../headless/playback/playback.cu#L187) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:88](../../headless/graph/definitions/physics_bindings.hpp#L88) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:460](../../solver/forces.cu#L460) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:187](../../headless/playback/playback.cu#L187) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:89](../../headless/graph/definitions/physics_bindings.hpp#L89) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:460](../../solver/forces.cu#L460) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:187](../../headless/playback/playback.cu#L187) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:90](../../headless/graph/definitions/physics_bindings.hpp#L90) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:460](../../solver/forces.cu#L460) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:108](../../headless/graph/definitions/sources.cpp#L108) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:189](../../headless/playback/playback.cu#L189) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:91](../../headless/graph/definitions/physics_bindings.hpp#L91) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:463](../../solver/forces.cu#L463) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:109](../../headless/graph/definitions/sources.cpp#L109) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:189](../../headless/playback/playback.cu#L189) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:92](../../headless/graph/definitions/physics_bindings.hpp#L92) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:463](../../solver/forces.cu#L463) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:110](../../headless/graph/definitions/sources.cpp#L110) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:189](../../headless/playback/playback.cu#L189) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:93](../../headless/graph/definitions/physics_bindings.hpp#L93) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:463](../../solver/forces.cu#L463) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:188](../../headless/playback/playback.cu#L188) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:94](../../headless/graph/definitions/physics_bindings.hpp#L94) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:461](../../solver/forces.cu#L461) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:111](../../headless/graph/definitions/sources.cpp#L111) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:188](../../headless/playback/playback.cu#L188) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:95](../../headless/graph/definitions/physics_bindings.hpp#L95) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:461](../../solver/forces.cu#L461) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:188](../../headless/playback/playback.cu#L188) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:96](../../headless/graph/definitions/physics_bindings.hpp#L96) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:461](../../solver/forces.cu#L461) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_primary_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:97](../../headless/graph/definitions/physics_bindings.hpp#L97) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:481](../../solver/forces.cu#L481) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `fuel_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:190](../../headless/playback/playback.cu#L190) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:98](../../headless/graph/definitions/physics_bindings.hpp#L98) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:462](../../solver/forces.cu#L462) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:112](../../headless/graph/definitions/sources.cpp#L112) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:99](../../headless/graph/definitions/physics_bindings.hpp#L99) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:315](../../solver/forces.cu#L315) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:190](../../headless/playback/playback.cu#L190) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:100](../../headless/graph/definitions/physics_bindings.hpp#L100) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:462](../../solver/forces.cu#L462) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_pulse_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:113](../../headless/graph/definitions/sources.cpp#L113) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:101](../../headless/graph/definitions/physics_bindings.hpp#L101) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:315](../../solver/forces.cu#L315) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:190](../../headless/playback/playback.cu#L190) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:102](../../headless/graph/definitions/physics_bindings.hpp#L102) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:462](../../solver/forces.cu#L462) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:103](../../headless/graph/definitions/physics_bindings.hpp#L103) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:471](../../solver/forces.cu#L471) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:104](../../headless/graph/definitions/physics_bindings.hpp#L104) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:455](../../solver/forces.cu#L455) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:477](../../headless/session.cpp#L477) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:199](../../headless/playback/playback.cu#L199) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:276](../../solver/forces.cu#L276) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:478](../../headless/session.cpp#L478) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:200](../../headless/playback/playback.cu#L200) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:276](../../solver/forces.cu#L276) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:205](../../headless/playback/playback.cu#L205) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:490](../../solver/forces.cu#L490) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:208](../../headless/playback/playback.cu#L208) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:490](../../solver/forces.cu#L490) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:105](../../headless/graph/definitions/physics_bindings.hpp#L105) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:466](../../solver/forces.cu#L466) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:106](../../headless/graph/definitions/physics_bindings.hpp#L106) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:465](../../solver/forces.cu#L465) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `divergence_rnd_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:107](../../headless/graph/definitions/physics_bindings.hpp#L107) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:467](../../solver/forces.cu#L467) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:108](../../headless/graph/definitions/physics_bindings.hpp#L108) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L86) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:467](../../solver/forces.cu#L467) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_smoothness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/sources.cpp:114](../../headless/graph/definitions/sources.cpp#L114) | [`SourceNodes::populate()`](../../headless/graph/definitions/sources.cpp#L104) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:313](../../solver/forces.cu#L313) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Collider`

Collider descriptor including its shape range, active flags, and velocity transfer controls.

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

### `velocity_transfer_volume`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:219](../../headless/playback/playback.cu#L219) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:203](../../solver/collision.cu#L203) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:96](../../solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_transfer_particle`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:220](../../headless/playback/playback.cu#L220) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:934](../../solver/particles.cu#L934) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:477](../../headless/session.cpp#L477) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:223](../../headless/playback/playback.cu#L223) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:63](../../solver/collision.cu#L63) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:133](../../solver/collision.cu#L133) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:436](../../solver/scene_device.cuh#L436) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:478](../../headless/session.cpp#L478) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:224](../../headless/playback/playback.cu#L224) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:63](../../solver/collision.cu#L63) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:137](../../solver/collision.cu#L137) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:438](../../solver/scene_device.cuh#L438) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `collider_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:216](../../headless/playback/playback.cu#L216) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:931](../../solver/particles.cu#L931) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:95](../../solver/scene.cu#L95) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flags`

Bit 3 enables shape-particle contact feedback, bit 4 enables volume collision, and bit 5 enables simulation-particle collision.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:221](../../headless/playback/playback.cu#L221) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:101](../../solver/collision.cu#L101) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:198](../../solver/collision.cu#L198) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:931](../../solver/particles.cu#L931) | [`update_particles_kernel()`](../../solver/particles.cu#L866) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:98](../../solver/scene.cu#L98) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `SceneQueries`

Non-owning device pointers and time used by scene queries.

```cpp
struct SceneQueries {
    const DistanceOp* shape_ops{};
    const Force* forces{};
    const Particle* particles{};
    float time{};
};
```

### `shape_ops`

Ordered shape instructions for the current query context.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:277](../../solver/forces.cu#L277) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:324](../../solver/forces.cu#L324) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:636](../../solver/forces.cu#L636) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:841](../../solver/particles.cu#L841) | [`particle_mask()`](../../solver/particles.cu#L839) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1546](../../solver/particles.cu#L1546) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:196](../../solver/scene_device.cuh#L196) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:478](../../solver/scene_device.cuh#L478) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `forces`

Descriptors referenced by the current force range.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:637](../../solver/forces.cu#L637) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1547](../../solver/particles.cu#L1547) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:293](../../solver/scene_device.cuh#L293) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

Descriptors backing particle-derived shapes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:638](../../solver/forces.cu#L638) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1548](../../solver/particles.cu#L1548) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:74](../../solver/scene.cu#L74) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:121](../../solver/scene.cu#L121) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:198](../../solver/scene_device.cuh#L198) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:442](../../solver/scene_device.cuh#L442) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:280](../../solver/forces.cu#L280) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `time`

Simulation time supplied to animated scene queries.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:280](../../solver/forces.cu#L280) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:423](../../solver/forces.cu#L423) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:641](../../solver/forces.cu#L641) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1549](../../solver/particles.cu#L1549) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:122](../../solver/scene.cu#L122) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:198](../../solver/scene_device.cuh#L198) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:442](../../solver/scene_device.cuh#L442) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `ShapeParticleFeedback`

Returns sampled fluid or collider velocity together with contact and shape-particle feedback.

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

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:299](../../headless/playback/shape_particles.cu#L299) | [`ShapeParticlesState::apply_feedback()`](../../headless/playback/shape_particles.cu#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `collision`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:296](../../headless/playback/shape_particles.cu#L296) | [`ShapeParticlesState::apply_feedback()`](../../headless/playback/shape_particles.cu#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `normal`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:298](../../headless/playback/shape_particles.cu#L298) | [`ShapeParticlesState::apply_feedback()`](../../headless/playback/shape_particles.cu#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `unused0`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_particles.cu:297](../../headless/playback/shape_particles.cu#L297) | [`ShapeParticlesState::apply_feedback()`](../../headless/playback/shape_particles.cu#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `unused1`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `CurveTable`

Owns a layered CUDA texture of sampled float curves. Particle emitters address their physical curves by row. The scene runtime maintains a separate table for output modulation. [Declaration](../../solver/scene.cuh)

## `Scene`

Owns CPU scene data and the device buffers that mirror it.

```cpp
struct Scene {
    // ============================================================================
    // Host Scene Inputs
    // ============================================================================
    std::array<Emitter, 8> emitters{};
    int emitter_count{};
    std::array<Collider, 8> colliders{};
    int collider_count{};
    std::vector<DistanceOp> emission_shapes;
    std::vector<DistanceOp> collision_shapes;
    std::vector<Force> forces;
    std::vector<Force> particle_forces;
    std::vector<Particle> particles;

    // ============================================================================
    // Device Buffers and Curve Texture
    // ============================================================================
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

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:477](../../headless/session.cpp#L477) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:166](../../headless/playback/playback.cu#L166) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:634](../../solver/forces.cu#L634) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emitter_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:459](../../headless/session.cpp#L459) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:155](../../headless/playback/playback.cu#L155) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:634](../../solver/forces.cu#L634) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:477](../../headless/session.cpp#L477) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:213](../../headless/playback/playback.cu#L213) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:412](../../solver/collision.cu#L412) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1615](../../solver/particles.cu#L1615) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:125](../../solver/scene.cu#L125) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:460](../../headless/session.cpp#L460) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:155](../../headless/playback/playback.cu#L155) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:406](../../solver/collision.cu#L406) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1616](../../solver/particles.cu#L1616) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:126](../../solver/scene.cu#L126) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:304](../../headless/playback/playback.cu#L304) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:174](../../headless/session.cpp#L174) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:419](../../headless/playback/playback.cu#L419) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:77](../../headless/playback/playback.cu#L77) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:55](../../solver/scene.cu#L55) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:305](../../headless/playback/playback.cu#L305) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:174](../../headless/session.cpp#L174) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:78](../../headless/playback/playback.cu#L78) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:56](../../solver/scene.cu#L56) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:486](../../headless/session.cpp#L486) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:423](../../headless/playback/playback.cu#L423) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:84](../../headless/playback/playback.cu#L84) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [scene.cu:57](../../solver/scene.cu#L57) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:426](../../headless/playback/playback.cu#L426) | [`Playback::append_force()`](../../headless/playback/playback.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:85](../../headless/playback/playback.cu#L85) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1610](../../solver/particles.cu#L1610) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:58](../../solver/scene.cu#L58) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:174](../../headless/session.cpp#L174) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:75](../../headless/playback/playback.cu#L75) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:59](../../solver/scene.cu#L59) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `emission_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:304](../../headless/playback/playback.cu#L304) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:636](../../solver/forces.cu#L636) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1546](../../solver/particles.cu#L1546) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:38](../../solver/scene.cu#L38) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:55](../../solver/scene.cu#L55) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:305](../../headless/playback/playback.cu#L305) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:407](../../solver/collision.cu#L407) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1614](../../solver/particles.cu#L1614) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:39](../../solver/scene.cu#L39) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:56](../../solver/scene.cu#L56) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:124](../../solver/scene.cu#L124) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `force_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:637](../../solver/forces.cu#L637) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1547](../../solver/particles.cu#L1547) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:40](../../solver/scene.cu#L40) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:57](../../solver/scene.cu#L57) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_force_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1619](../../solver/particles.cu#L1619) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:41](../../solver/scene.cu#L41) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:58](../../solver/scene.cu#L58) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:408](../../solver/collision.cu#L408) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:638](../../solver/forces.cu#L638) | [`Forces::apply_sources()`](../../solver/forces.cu#L627) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:625](../../headless/volume_process.cu#L625) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1548](../../solver/particles.cu#L1548) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:42](../../solver/scene.cu#L42) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:59](../../solver/scene.cu#L59) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:121](../../solver/scene.cu#L121) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_feedback`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:43](../../solver/scene.cu#L43) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:60](../../solver/scene.cu#L60) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:128](../../solver/scene.cu#L128) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:280](../../headless/playback/particle_sources.cu#L280) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1486](../../solver/particles.cu#L1486) | [`Particles::inject_volume()`](../../solver/particles.cu#L1476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1570](../../solver/particles.cu#L1570) | [`Particles::advance()`](../../solver/particles.cu#L1489) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:44](../../solver/scene.cu#L44) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:52](../../solver/scene.cu#L52) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:60](../../solver/scene.cu#L60) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:45](../../solver/scene.cu#L45) | [`Scene::Scene()`](../../solver/scene.cu#L37) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:52](../../solver/scene.cu#L52) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:60](../../solver/scene.cu#L60) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:14](../../solver/scene.cu#L14) | [`CurveTable::upload()`](../../solver/scene.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:129](../../solver/scene.cu#L129) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

## `ShapeParticleParameters`

Binds velocity, collider descriptors, and output storage for shape-particle feedback.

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

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:74](../../solver/scene.cu#L74) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:121](../../solver/scene.cu#L121) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:82](../../solver/scene.cu#L82) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:123](../../solver/scene.cu#L123) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:124](../../solver/scene.cu#L124) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:90](../../solver/scene.cu#L90) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:125](../../solver/scene.cu#L125) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:89](../../solver/scene.cu#L89) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:126](../../solver/scene.cu#L126) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:73](../../solver/scene.cu#L73) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:127](../../solver/scene.cu#L127) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `feedback`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:111](../../solver/scene.cu#L111) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:128](../../solver/scene.cu#L128) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Scene::Scene()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:15](../../solver/solver.cu#L15) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::upload()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:251](../../headless/playback/playback.cu#L251) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::upload() / upload`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:55](../../solver/scene.cu#L55) | [`Scene::upload()`](../../solver/scene.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `CurveTable::upload()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:280](../../headless/playback/particle_sources.cu#L280) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:612](../../headless/volume_process.cu#L612) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_shape_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:129](../../solver/scene.cu#L129) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L113) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Scene::sample_shape_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:254](../../headless/playback/playback.cu#L254) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
