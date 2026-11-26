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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:51](../../pyro/solver/scene_device.cuh#L51) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:64](../../pyro/solver/scene_device.cuh#L64) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:52](../../pyro/solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:69](../../pyro/solver/scene_device.cuh#L69) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:108](../../pyro/solver/scene.cu#L108) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:54](../../pyro/solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:66](../../pyro/solver/scene_device.cuh#L66) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:118](../../pyro/solver/scene.cu#L118) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `current_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `rotational_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:54](../../pyro/solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:71](../../pyro/solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `impact_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:42](../../pyro/solver/scene_device.cuh#L42) | [`distance_particle_impacts()`](../../pyro/solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `impact_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/shape_particles.cu:258](../../pyro/node/shape_particles.cu#L258) | [`ShapeParticlesState::append()`](../../pyro/node/shape_particles.cu#L252) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:41](../../pyro/solver/scene_device.cuh#L41) | [`distance_particle_impacts()`](../../pyro/solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## `DistanceOp`

One instruction in a shape stack. Its type selects a primitive, modifier, or blend.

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:121](../../pyro/node/burst.cu#L121) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:392](../../pyro/node/runtime.cu#L392) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:153](../../pyro/node/runtime.cu#L153) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:23](../../pyro/node/schema.cu#L23) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:156](../../pyro/node/schema.cu#L156) | [`SceneCompiler::compile_noise_shape()`](../../pyro/node/schema.cu#L152) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:169](../../pyro/node/schema.cu#L169) | [`SceneCompiler::compile_shape_operator()`](../../pyro/node/schema.cu#L164) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:63](../../pyro/solver/collision.cu#L63) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:250](../../pyro/solver/collision.cu#L250) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:408](../../pyro/solver/collision.cu#L408) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:328](../../pyro/solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:39](../../pyro/solver/output.cu#L39) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:83](../../pyro/solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:121](../../pyro/solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:122](../../pyro/node/burst.cu#L122) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:391](../../pyro/node/runtime.cu#L391) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:154](../../pyro/node/runtime.cu#L154) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:20](../../pyro/node/schema.cu#L20) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:83](../../pyro/node/schema.cu#L83) | [`SceneCompiler::convert_shape_to_grid()`](../../pyro/node/schema.cu#L81) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:61](../../pyro/solver/collision.cu#L61) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:248](../../pyro/solver/collision.cu#L248) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:406](../../pyro/solver/collision.cu#L406) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:326](../../pyro/solver/forces.cu#L326) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:37](../../pyro/solver/output.cu#L37) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:81](../../pyro/solver/scene_device.cuh#L81) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:119](../../pyro/solver/shape.cuh#L119) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:123](../../pyro/node/burst.cu#L123) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:395](../../pyro/node/runtime.cu#L395) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:155](../../pyro/node/runtime.cu#L155) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:24](../../pyro/node/schema.cu#L24) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:157](../../pyro/node/schema.cu#L157) | [`SceneCompiler::compile_noise_shape()`](../../pyro/node/schema.cu#L152) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:170](../../pyro/node/schema.cu#L170) | [`SceneCompiler::compile_shape_operator()`](../../pyro/node/schema.cu#L164) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:62](../../pyro/solver/collision.cu#L62) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:249](../../pyro/solver/collision.cu#L249) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:407](../../pyro/solver/collision.cu#L407) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:327](../../pyro/solver/forces.cu#L327) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:38](../../pyro/solver/output.cu#L38) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:82](../../pyro/solver/scene_device.cuh#L82) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:120](../../pyro/solver/shape.cuh#L120) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `previous_rot`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:124](../../pyro/node/burst.cu#L124) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:394](../../pyro/node/runtime.cu#L394) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:153](../../pyro/node/runtime.cu#L153) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:77](../../pyro/node/schema.cu#L77) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:156](../../pyro/node/schema.cu#L156) | [`SceneCompiler::compile_noise_shape()`](../../pyro/node/schema.cu#L152) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:169](../../pyro/node/schema.cu#L169) | [`SceneCompiler::compile_shape_operator()`](../../pyro/node/schema.cu#L164) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:409](../../pyro/solver/collision.cu#L409) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:329](../../pyro/solver/forces.cu#L329) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:472](../../pyro/solver/scene_device.cuh#L472) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:125](../../pyro/node/burst.cu#L125) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:393](../../pyro/node/runtime.cu#L393) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:154](../../pyro/node/runtime.cu#L154) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:78](../../pyro/node/schema.cu#L78) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:84](../../pyro/node/schema.cu#L84) | [`SceneCompiler::convert_shape_to_grid()`](../../pyro/node/schema.cu#L81) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:411](../../pyro/solver/collision.cu#L411) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:331](../../pyro/solver/forces.cu#L331) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:91](../../pyro/solver/scene_device.cuh#L91) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:472](../../pyro/solver/scene_device.cuh#L472) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:126](../../pyro/node/burst.cu#L126) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:395](../../pyro/node/runtime.cu#L395) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:155](../../pyro/node/runtime.cu#L155) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:79](../../pyro/node/schema.cu#L79) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:157](../../pyro/node/schema.cu#L157) | [`SceneCompiler::compile_noise_shape()`](../../pyro/node/schema.cu#L152) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:170](../../pyro/node/schema.cu#L170) | [`SceneCompiler::compile_shape_operator()`](../../pyro/node/schema.cu#L164) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:410](../../pyro/solver/collision.cu#L410) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:330](../../pyro/solver/forces.cu#L330) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:472](../../pyro/solver/scene_device.cuh#L472) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `type`

Selects a primitive below 99, a unary modifier below 199, or a binary blend below 299.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:127](../../pyro/node/burst.cu#L127) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:378](../../pyro/node/runtime.cu#L378) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:18](../../pyro/node/schema.cu#L18) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:82](../../pyro/node/schema.cu#L82) | [`SceneCompiler::convert_shape_to_grid()`](../../pyro/node/schema.cu#L81) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:155](../../pyro/node/schema.cu#L155) | [`SceneCompiler::compile_noise_shape()`](../../pyro/node/schema.cu#L152) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:172](../../pyro/node/schema.cu#L172) | [`SceneCompiler::compile_shape_operator()`](../../pyro/node/schema.cu#L164) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:60](../../pyro/solver/collision.cu#L60) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:178](../../pyro/solver/collision.cu#L178) | [`workgroup_collision_get_collider_mask()`](../../pyro/solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:247](../../pyro/solver/collision.cu#L247) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:365](../../pyro/solver/collision.cu#L365) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:277](../../pyro/solver/forces.cu#L277) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:36](../../pyro/solver/output.cu#L36) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:147](../../pyro/solver/output.cu#L147) | [`mask_get_masks_mask_noramp()`](../../pyro/solver/output.cu#L136) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:80](../../pyro/solver/scene_device.cuh#L80) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:197](../../pyro/solver/scene_device.cuh#L197) | [`distance_force_mask()`](../../pyro/solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:440](../../pyro/solver/scene_device.cuh#L440) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:63](../../pyro/solver/shape.cuh#L63) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:107](../../pyro/solver/shape.cuh#L107) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:209](../../pyro/solver/shape.cuh#L209) | [`tell_me_which_input_wins()`](../../pyro/solver/shape.cuh#L207) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |

### `params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/burst.cu:128](../../pyro/node/burst.cu#L128) | [`BurstState::append()`](../../pyro/node/burst.cu#L16) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:404](../../pyro/node/runtime.cu#L404) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:26](../../pyro/node/schema.cu#L26) | [`SceneCompiler::compile_primitive()`](../../pyro/node/schema.cu#L14) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×28 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:90](../../pyro/node/schema.cu#L90) | [`SceneCompiler::convert_shape_to_grid()`](../../pyro/node/schema.cu#L81) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:160](../../pyro/node/schema.cu#L160) | [`SceneCompiler::compile_noise_shape()`](../../pyro/node/schema.cu#L152) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:173](../../pyro/node/schema.cu#L173) | [`SceneCompiler::compile_shape_operator()`](../../pyro/node/schema.cu#L164) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:59](../../pyro/solver/collision.cu#L59) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:246](../../pyro/solver/collision.cu#L246) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:35](../../pyro/solver/output.cu#L35) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:79](../../pyro/solver/scene_device.cuh#L79) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:68](../../pyro/solver/shape.cuh#L68) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:108](../../pyro/solver/shape.cuh#L108) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×31 |

### `unused2`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `particles_info`

Packs the start index in the high 16 bits and the particle count in the low 16 bits.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:407](../../pyro/node/runtime.cu#L407) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:93](../../pyro/solver/collision.cu#L93) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:280](../../pyro/solver/collision.cu#L280) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:69](../../pyro/solver/output.cu#L69) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:122](../../pyro/solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `is_moving`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:463](../../pyro/node/runtime.cu#L463) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:156](../../pyro/node/runtime.cu#L156) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:403](../../pyro/solver/collision.cu#L403) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:470](../../pyro/solver/scene_device.cuh#L470) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
    int should_display;
};
```

### `rot`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:539](../../pyro/node/runtime.cu#L539) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:98](../../pyro/node/schema.cu#L98) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:316](../../pyro/solver/scene_device.cuh#L316) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:537](../../pyro/node/runtime.cu#L537) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:105](../../pyro/node/schema.cu#L105) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:314](../../pyro/solver/scene_device.cuh#L314) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:107](../../pyro/node/schema.cu#L107) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:315](../../pyro/solver/scene_device.cuh#L315) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:97](../../pyro/node/schema.cu#L97) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:311](../../pyro/solver/scene_device.cuh#L311) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:111](../../pyro/node/schema.cu#L111) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:317](../../pyro/solver/scene_device.cuh#L317) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `chaos_params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:139](../../pyro/node/schema.cu#L139) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:415](../../pyro/solver/scene_device.cuh#L415) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `weighting_params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:145](../../pyro/node/schema.cu#L145) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:301](../../pyro/solver/scene_device.cuh#L301) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:543](../../pyro/node/runtime.cu#L543) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:295](../../pyro/solver/scene_device.cuh#L295) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:544](../../pyro/node/runtime.cu#L544) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:294](../../pyro/solver/scene_device.cuh#L294) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `curl_noise`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:117](../../pyro/node/schema.cu#L117) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:327](../../pyro/solver/scene_device.cuh#L327) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `should_display`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:150](../../pyro/node/schema.cu#L150) | [`SceneCompiler::compile_force()`](../../pyro/node/schema.cu#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
    alignas(16) float3 emitter_albedo;
    alignas(16) float3 emitter_emissive;
    unsigned int flags;
    float emission_smoothness;
};
```

### `emit_pulse_cycle`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:911](../../pyro/node/graph.cu#L911) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:263](../../pyro/node/runtime.cu#L263) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:124](../../pyro/node/schema.cuh#L124) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:314](../../pyro/solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:266](../../pyro/node/runtime.cu#L266) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:125](../../pyro/node/schema.cuh#L125) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:460](../../pyro/solver/forces.cu#L460) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:266](../../pyro/node/runtime.cu#L266) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:126](../../pyro/node/schema.cuh#L126) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:460](../../pyro/solver/forces.cu#L460) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:266](../../pyro/node/runtime.cu#L266) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:127](../../pyro/node/schema.cuh#L127) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:460](../../pyro/solver/forces.cu#L460) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:913](../../pyro/node/graph.cu#L913) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:268](../../pyro/node/runtime.cu#L268) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:128](../../pyro/node/schema.cuh#L128) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:463](../../pyro/solver/forces.cu#L463) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:913](../../pyro/node/graph.cu#L913) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:268](../../pyro/node/runtime.cu#L268) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:129](../../pyro/node/schema.cuh#L129) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:463](../../pyro/solver/forces.cu#L463) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:914](../../pyro/node/graph.cu#L914) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:268](../../pyro/node/runtime.cu#L268) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:130](../../pyro/node/schema.cuh#L130) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:463](../../pyro/solver/forces.cu#L463) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:267](../../pyro/node/runtime.cu#L267) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:131](../../pyro/node/schema.cuh#L131) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:461](../../pyro/solver/forces.cu#L461) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:912](../../pyro/node/graph.cu#L912) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:267](../../pyro/node/runtime.cu#L267) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:132](../../pyro/node/schema.cuh#L132) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:461](../../pyro/solver/forces.cu#L461) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:267](../../pyro/node/runtime.cu#L267) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:133](../../pyro/node/schema.cuh#L133) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:461](../../pyro/solver/forces.cu#L461) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_primary_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:134](../../pyro/node/schema.cuh#L134) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:481](../../pyro/solver/forces.cu#L481) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `fuel_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:269](../../pyro/node/runtime.cu#L269) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:135](../../pyro/node/schema.cuh#L135) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:462](../../pyro/solver/forces.cu#L462) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:910](../../pyro/node/graph.cu#L910) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:136](../../pyro/node/schema.cuh#L136) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:314](../../pyro/solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:269](../../pyro/node/runtime.cu#L269) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:137](../../pyro/node/schema.cuh#L137) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:462](../../pyro/solver/forces.cu#L462) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_pulse_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:910](../../pyro/node/graph.cu#L910) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:264](../../pyro/node/runtime.cu#L264) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:138](../../pyro/node/schema.cuh#L138) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:314](../../pyro/solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:269](../../pyro/node/runtime.cu#L269) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:139](../../pyro/node/schema.cuh#L139) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:462](../../pyro/solver/forces.cu#L462) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:140](../../pyro/node/schema.cuh#L140) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:471](../../pyro/solver/forces.cu#L471) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:141](../../pyro/node/schema.cuh#L141) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:455](../../pyro/solver/forces.cu#L455) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:685](../../pyro/node/runtime.cu#L685) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:275](../../pyro/solver/forces.cu#L275) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:686](../../pyro/node/runtime.cu#L686) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:275](../../pyro/solver/forces.cu#L275) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:691](../../pyro/node/runtime.cu#L691) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:490](../../pyro/solver/forces.cu#L490) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:694](../../pyro/node/runtime.cu#L694) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:490](../../pyro/solver/forces.cu#L490) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:142](../../pyro/node/schema.cuh#L142) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:466](../../pyro/solver/forces.cu#L466) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:143](../../pyro/node/schema.cuh#L143) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:465](../../pyro/solver/forces.cu#L465) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `divergence_rnd_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:144](../../pyro/node/schema.cuh#L144) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:467](../../pyro/solver/forces.cu#L467) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:145](../../pyro/node/schema.cuh#L145) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:467](../../pyro/solver/forces.cu#L467) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emitter_albedo`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:146](../../pyro/node/schema.cuh#L146) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_emissive`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:147](../../pyro/node/schema.cuh#L147) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `flags`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:915](../../pyro/node/graph.cu#L915) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:148](../../pyro/node/schema.cuh#L148) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emission_smoothness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:916](../../pyro/node/graph.cu#L916) | [`Definition::default_parameters()`](../../pyro/node/graph.cu#L626) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:149](../../pyro/node/schema.cuh#L149) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L123) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:312](../../pyro/solver/forces.cu#L312) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:87](../../editor/render/interop.cu#L87) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:231](../../pyro/node/runtime.cu#L231) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:430](../../pyro/solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:110](../../pyro/solver/scene.cu#L110) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_transfer_particle`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:88](../../editor/render/interop.cu#L88) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:232](../../pyro/node/runtime.cu#L232) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1205](../../pyro/solver/particles.cu#L1205) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:91](../../editor/render/interop.cu#L91) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:702](../../pyro/node/runtime.cu#L702) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:176](../../pyro/solver/collision.cu#L176) | [`workgroup_collision_get_collider_mask()`](../../pyro/solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:359](../../pyro/solver/collision.cu#L359) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:436](../../pyro/solver/scene_device.cuh#L436) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:480](../../pyro/solver/scene_device.cuh#L480) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:703](../../pyro/node/runtime.cu#L703) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:176](../../pyro/solver/collision.cu#L176) | [`workgroup_collision_get_collider_mask()`](../../pyro/solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:363](../../pyro/solver/collision.cu#L363) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:438](../../pyro/solver/scene_device.cuh#L438) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:480](../../pyro/solver/scene_device.cuh#L480) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `collider_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:228](../../pyro/node/runtime.cu#L228) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1202](../../pyro/solver/particles.cu#L1202) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:109](../../pyro/solver/scene.cu#L109) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flags`

Bit 3 enables shape-particle contact feedback, bit 4 enables volume collision, and bit 5 enables simulation-particle collision.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:233](../../pyro/node/runtime.cu#L233) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:214](../../pyro/solver/collision.cu#L214) | [`workgroup_collision_min_dist_to_colliders()`](../../pyro/solver/collision.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:425](../../pyro/solver/collision.cu#L425) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1202](../../pyro/solver/particles.cu#L1202) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:112](../../pyro/solver/scene.cu#L112) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:276](../../pyro/solver/forces.cu#L276) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:323](../../pyro/solver/forces.cu#L323) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:637](../../pyro/solver/forces.cu#L637) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1111](../../pyro/solver/particles.cu#L1111) | [`particle_mask()`](../../pyro/solver/particles.cu#L1109) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1817](../../pyro/solver/particles.cu#L1817) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:196](../../pyro/solver/scene_device.cuh#L196) | [`distance_force_mask()`](../../pyro/solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:478](../../pyro/solver/scene_device.cuh#L478) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `forces`

Descriptors referenced by the current force range.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:638](../../pyro/solver/forces.cu#L638) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1818](../../pyro/solver/particles.cu#L1818) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:293](../../pyro/solver/scene_device.cuh#L293) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

Descriptors backing particle-derived shapes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:639](../../pyro/solver/forces.cu#L639) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1819](../../pyro/solver/particles.cu#L1819) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:122](../../pyro/solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:88](../../pyro/solver/scene.cu#L88) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:135](../../pyro/solver/scene.cu#L135) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time`

Simulation time supplied to animated scene queries.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:314](../../pyro/solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:423](../../pyro/solver/forces.cu#L423) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:642](../../pyro/solver/forces.cu#L642) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1820](../../pyro/solver/particles.cu#L1820) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:175](../../pyro/solver/scene_device.cuh#L175) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:136](../../pyro/solver/scene.cu#L136) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:814](../../pyro/node/runtime.cu#L814) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `collision`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:811](../../pyro/node/runtime.cu#L811) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `normal`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:813](../../pyro/node/runtime.cu#L813) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `unused0`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:812](../../pyro/node/runtime.cu#L812) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `unused1`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:94](../../pyro/solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
    std::vector<DistanceOp> mask_shapes;
    std::vector<Force> forces;
    std::vector<Force> particle_forces;
    std::vector<Particle> particles;

    // ============================================================================
    // Device Buffers and Curve Texture
    // ============================================================================
    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> emission_storage;
    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> collision_storage;
    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> mask_storage;
    ::cuda::buffer<Force, ::cuda::mr::device_accessible> force_storage;
    ::cuda::buffer<Force, ::cuda::mr::device_accessible> particle_force_storage;
    ::cuda::buffer<Particle, ::cuda::mr::device_accessible> particle_storage;
    ::cuda::buffer<ShapeParticleFeedback, ::cuda::mr::device_accessible> particle_feedback;
    Field<Format::float1> curves;
    Scene(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream);
    Scene(const Scene&)            = delete;
    Scene& operator=(const Scene&) = delete;
    void upload();
    void upload_curves(int2 size, ::cuda::std::span<const float> values);
    void sample_shape_particles(Field<Format::half4> velocity, ::cuda::std::span<ShapeParticleFeedback> feedback, float time);

private:
    ::cuda::device_memory_pool& pool;
    ::cuda::stream_ref stream;
    FieldStorage curve_storage;
};
```

### `emitters`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:77](../../editor/render/interop.cu#L77) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:681](../../pyro/node/runtime.cu#L681) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:635](../../pyro/solver/forces.cu#L635) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emitter_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:75](../../editor/render/interop.cu#L75) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:67](../../pyro/node/runtime.cu#L67) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:635](../../pyro/solver/forces.cu#L635) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:85](../../editor/render/interop.cu#L85) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:698](../../pyro/node/runtime.cu#L698) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:621](../../pyro/solver/collision.cu#L621) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1887](../../pyro/solver/particles.cu#L1887) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:139](../../pyro/solver/scene.cu#L139) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:76](../../editor/render/interop.cu#L76) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:67](../../pyro/node/runtime.cu#L67) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:615](../../pyro/solver/collision.cu#L615) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1888](../../pyro/solver/particles.cu#L1888) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:140](../../pyro/solver/scene.cu#L140) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:67](../../editor/render/interop.cu#L67) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:344](../../pyro/node/runtime.cu#L344) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:159](../../pyro/node/runtime.cu#L159) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:45](../../pyro/solver/scene.cu#L45) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:68](../../editor/render/interop.cu#L68) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:345](../../pyro/node/runtime.cu#L345) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:160](../../pyro/node/runtime.cu#L160) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:46](../../pyro/solver/scene.cu#L46) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:728](../../pyro/node/runtime.cu#L728) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:161](../../pyro/node/runtime.cu#L161) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:47](../../pyro/solver/scene.cu#L47) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:70](../../editor/render/interop.cu#L70) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:525](../../pyro/node/runtime.cu#L525) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [scene.cu:48](../../pyro/solver/scene.cu#L48) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:526](../../pyro/node/runtime.cu#L526) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1882](../../pyro/solver/particles.cu#L1882) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:49](../../pyro/solver/scene.cu#L49) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:69](../../editor/render/interop.cu#L69) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:316](../../pyro/node/runtime.cu#L316) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:50](../../pyro/solver/scene.cu#L50) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `emission_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:637](../../pyro/solver/forces.cu#L637) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1817](../../pyro/solver/particles.cu#L1817) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:14](../../pyro/solver/scene.cu#L14) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:45](../../pyro/solver/scene.cu#L45) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:616](../../pyro/solver/collision.cu#L616) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1886](../../pyro/solver/particles.cu#L1886) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:15](../../pyro/solver/scene.cu#L15) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:46](../../pyro/solver/scene.cu#L46) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:138](../../pyro/solver/scene.cu#L138) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:609](../../pyro/solver/output.cu#L609) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:16](../../pyro/solver/scene.cu#L16) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:47](../../pyro/solver/scene.cu#L47) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `force_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:638](../../pyro/solver/forces.cu#L638) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1818](../../pyro/solver/particles.cu#L1818) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:17](../../pyro/solver/scene.cu#L17) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:48](../../pyro/solver/scene.cu#L48) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_force_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1891](../../pyro/solver/particles.cu#L1891) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:18](../../pyro/solver/scene.cu#L18) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:49](../../pyro/solver/scene.cu#L49) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:617](../../pyro/solver/collision.cu#L617) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:639](../../pyro/solver/forces.cu#L639) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:610](../../pyro/solver/output.cu#L610) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1819](../../pyro/solver/particles.cu#L1819) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:19](../../pyro/solver/scene.cu#L19) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:50](../../pyro/solver/scene.cu#L50) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:135](../../pyro/solver/scene.cu#L135) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_feedback`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:20](../../pyro/solver/scene.cu#L20) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:51](../../pyro/solver/scene.cu#L51) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:142](../../pyro/solver/scene.cu#L142) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:608](../../pyro/solver/output.cu#L608) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1757](../../pyro/solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1841](../../pyro/solver/particles.cu#L1841) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:58](../../pyro/solver/scene.cu#L58) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:21](../../pyro/solver/scene.cu#L21) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:42](../../pyro/solver/scene.cu#L42) | [`Scene::upload() / upload`](../../pyro/solver/scene.cu#L41) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:51](../../pyro/solver/scene.cu#L51) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:22](../../pyro/solver/scene.cu#L22) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:42](../../pyro/solver/scene.cu#L42) | [`Scene::upload() / upload`](../../pyro/solver/scene.cu#L41) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:51](../../pyro/solver/scene.cu#L51) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:59](../../pyro/solver/scene.cu#L59) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:143](../../pyro/solver/scene.cu#L143) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `curve_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:58](../../pyro/solver/scene.cu#L58) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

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
| [scene.cu:88](../../pyro/solver/scene.cu#L88) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:135](../../pyro/solver/scene.cu#L135) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:96](../../pyro/solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:137](../../pyro/solver/scene.cu#L137) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:138](../../pyro/solver/scene.cu#L138) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:104](../../pyro/solver/scene.cu#L104) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:139](../../pyro/solver/scene.cu#L139) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:103](../../pyro/solver/scene.cu#L103) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:140](../../pyro/solver/scene.cu#L140) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:87](../../pyro/solver/scene.cu#L87) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:141](../../pyro/solver/scene.cu#L141) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `feedback`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:125](../../pyro/solver/scene.cu#L125) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:142](../../pyro/solver/scene.cu#L142) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Scene::Scene()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:15](../../pyro/solver/solver.cu#L15) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::Scene() / values`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:28](../../pyro/solver/scene.cu#L28) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::upload()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:801](../../pyro/node/runtime.cu#L801) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:162](../../pyro/node/runtime.cu#L162) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::upload() / upload`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:45](../../pyro/solver/scene.cu#L45) | [`Scene::upload()`](../../pyro/solver/scene.cu#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `Scene::upload_curves()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:773](../../pyro/node/runtime.cu#L773) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene.cu:34](../../pyro/solver/scene.cu#L34) | [`Scene::Scene()`](../../pyro/solver/scene.cu#L13) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_shape_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:143](../../pyro/solver/scene.cu#L143) | [`Scene::sample_shape_particles()`](../../pyro/solver/scene.cu#L127) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Scene::sample_shape_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:804](../../pyro/node/runtime.cu#L804) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
