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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:286](../../editor/runtime/shape_particles.cu#L286) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:51](../../solver/scene_device.cuh#L51) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:64](../../solver/scene_device.cuh#L64) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:286](../../editor/runtime/shape_particles.cu#L286) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:52](../../solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:69](../../solver/scene_device.cuh#L69) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:93](../../solver/scene.cu#L93) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:286](../../editor/runtime/shape_particles.cu#L286) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:66](../../solver/scene_device.cuh#L66) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:103](../../solver/scene.cu#L103) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `current_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:286](../../editor/runtime/shape_particles.cu#L286) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `rotational_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:284](../../editor/runtime/shape_particles.cu#L284) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:71](../../solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `impact_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:286](../../editor/runtime/shape_particles.cu#L286) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:42](../../solver/scene_device.cuh#L42) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `impact_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_particles.cu:286](../../editor/runtime/shape_particles.cu#L286) | [`ShapeParticlesState::append()`](../../editor/runtime/shape_particles.cu#L280) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:41](../../solver/scene_device.cuh#L41) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:116](../../editor/runtime/burst.cu#L116) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:108](../../editor/runtime/shape_inputs.cu#L108) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:129](../../editor/runtime/runtime.cu#L129) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:154](../../editor/runtime/shape_inputs.cu#L154) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:213](../../editor/runtime/shape_inputs.cu#L213) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:222](../../editor/runtime/shape_inputs.cu#L222) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:63](../../solver/collision.cu#L63) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:250](../../solver/collision.cu#L250) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:408](../../solver/collision.cu#L408) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:328](../../solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:48](../../editor/runtime/volume_process.cu#L48) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:83](../../solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:121](../../solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:117](../../editor/runtime/burst.cu#L117) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:107](../../editor/runtime/shape_inputs.cu#L107) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:130](../../editor/runtime/runtime.cu#L130) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:153](../../editor/runtime/shape_inputs.cu#L153) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:57](../../editor/runtime/shape_inputs.cu#L57) | [`ShapeInputs::append()`](../../editor/runtime/shape_inputs.cu#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:61](../../solver/collision.cu#L61) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:248](../../solver/collision.cu#L248) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:406](../../solver/collision.cu#L406) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:326](../../solver/forces.cu#L326) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:46](../../editor/runtime/volume_process.cu#L46) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:81](../../solver/scene_device.cuh#L81) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:119](../../solver/shape.cuh#L119) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:115](../../editor/runtime/burst.cu#L115) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:111](../../editor/runtime/shape_inputs.cu#L111) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:131](../../editor/runtime/runtime.cu#L131) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:155](../../editor/runtime/shape_inputs.cu#L155) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:214](../../editor/runtime/shape_inputs.cu#L214) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:223](../../editor/runtime/shape_inputs.cu#L223) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:62](../../solver/collision.cu#L62) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:249](../../solver/collision.cu#L249) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:407](../../solver/collision.cu#L407) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:327](../../solver/forces.cu#L327) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:47](../../editor/runtime/volume_process.cu#L47) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:82](../../solver/scene_device.cuh#L82) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:120](../../solver/shape.cuh#L120) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `previous_rot`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:116](../../editor/runtime/burst.cu#L116) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:110](../../editor/runtime/shape_inputs.cu#L110) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:129](../../editor/runtime/runtime.cu#L129) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:208](../../editor/runtime/shape_inputs.cu#L208) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:213](../../editor/runtime/shape_inputs.cu#L213) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:222](../../editor/runtime/shape_inputs.cu#L222) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:409](../../solver/collision.cu#L409) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:329](../../solver/forces.cu#L329) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:117](../../editor/runtime/burst.cu#L117) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:109](../../editor/runtime/shape_inputs.cu#L109) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:130](../../editor/runtime/runtime.cu#L130) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:209](../../editor/runtime/shape_inputs.cu#L209) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:58](../../editor/runtime/shape_inputs.cu#L58) | [`ShapeInputs::append()`](../../editor/runtime/shape_inputs.cu#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:411](../../solver/collision.cu#L411) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:331](../../solver/forces.cu#L331) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:91](../../solver/scene_device.cuh#L91) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `previous_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:118](../../editor/runtime/burst.cu#L118) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:111](../../editor/runtime/shape_inputs.cu#L111) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:131](../../editor/runtime/runtime.cu#L131) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:210](../../editor/runtime/shape_inputs.cu#L210) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:214](../../editor/runtime/shape_inputs.cu#L214) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:223](../../editor/runtime/shape_inputs.cu#L223) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:410](../../solver/collision.cu#L410) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:330](../../solver/forces.cu#L330) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `type`

Selects a primitive below 99, a unary modifier below 199, or a binary blend below 299.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:119](../../editor/runtime/burst.cu#L119) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:96](../../editor/runtime/shape_inputs.cu#L96) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:151](../../editor/runtime/shape_inputs.cu#L151) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:56](../../editor/runtime/shape_inputs.cu#L56) | [`ShapeInputs::append()`](../../editor/runtime/shape_inputs.cu#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:212](../../editor/runtime/shape_inputs.cu#L212) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:225](../../editor/runtime/shape_inputs.cu#L225) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:60](../../solver/collision.cu#L60) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:178](../../solver/collision.cu#L178) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:247](../../solver/collision.cu#L247) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:365](../../solver/collision.cu#L365) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:277](../../solver/forces.cu#L277) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:45](../../editor/runtime/volume_process.cu#L45) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:156](../../editor/runtime/volume_process.cu#L156) | [`OutputParameters::mask_distance()`](../../editor/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:80](../../solver/scene_device.cuh#L80) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×25 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:197](../../solver/scene_device.cuh#L197) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:440](../../solver/scene_device.cuh#L440) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:63](../../solver/shape.cuh#L63) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:107](../../solver/shape.cuh#L107) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:209](../../solver/shape.cuh#L209) | [`tell_me_which_input_wins()`](../../solver/shape.cuh#L207) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |

### `params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/burst.cu:123](../../editor/runtime/burst.cu#L123) | [`BurstState::append()`](../../editor/runtime/burst.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:121](../../editor/runtime/shape_inputs.cu#L121) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:157](../../editor/runtime/shape_inputs.cu#L157) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×28 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:64](../../editor/runtime/shape_inputs.cu#L64) | [`ShapeInputs::append()`](../../editor/runtime/shape_inputs.cu#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:217](../../editor/runtime/shape_inputs.cu#L217) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:227](../../editor/runtime/shape_inputs.cu#L227) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:59](../../solver/collision.cu#L59) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:246](../../solver/collision.cu#L246) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:44](../../editor/runtime/volume_process.cu#L44) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:79](../../solver/scene_device.cuh#L79) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:68](../../solver/shape.cuh#L68) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:108](../../solver/shape.cuh#L108) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>READ</strong></span> ×31 |

### `unused2`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `particles_info`

Packs the start index in the high 16 bits and the particle count in the low 16 bits.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:123](../../editor/runtime/shape_inputs.cu#L123) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:93](../../solver/collision.cu#L93) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:280](../../solver/collision.cu#L280) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:78](../../editor/runtime/volume_process.cu#L78) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:122](../../solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `is_moving`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:268](../../editor/runtime/shape_inputs.cu#L268) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:132](../../editor/runtime/runtime.cu#L132) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:403](../../solver/collision.cu#L403) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:405](../../editor/runtime/scene_inputs.cu#L405) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:353](../../editor/runtime/scene_inputs.cu#L353) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `pos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:403](../../editor/runtime/scene_inputs.cu#L403) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:356](../../editor/runtime/scene_inputs.cu#L356) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:314](../../solver/scene_device.cuh#L314) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:358](../../editor/runtime/scene_inputs.cu#L358) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:315](../../solver/scene_device.cuh#L315) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:352](../../editor/runtime/scene_inputs.cu#L352) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:311](../../solver/scene_device.cuh#L311) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:362](../../editor/runtime/scene_inputs.cu#L362) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:317](../../solver/scene_device.cuh#L317) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `chaos_params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:390](../../editor/runtime/scene_inputs.cu#L390) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:415](../../solver/scene_device.cuh#L415) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `weighting_params`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:396](../../editor/runtime/scene_inputs.cu#L396) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:301](../../solver/scene_device.cuh#L301) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:409](../../editor/runtime/scene_inputs.cu#L409) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:295](../../solver/scene_device.cuh#L295) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:410](../../editor/runtime/scene_inputs.cu#L410) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:294](../../solver/scene_device.cuh#L294) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `curl_noise`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:368](../../editor/runtime/scene_inputs.cu#L368) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:120](../../editor/graph/definitions/sources.cpp#L120) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:175](../../editor/runtime/scene_inputs.cu#L175) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:68](../../editor/graph/definitions/physics_bindings.hpp#L68) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:314](../../solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:193](../../editor/runtime/scene_inputs.cu#L193) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:69](../../editor/graph/definitions/physics_bindings.hpp#L69) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:460](../../solver/forces.cu#L460) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:193](../../editor/runtime/scene_inputs.cu#L193) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:70](../../editor/graph/definitions/physics_bindings.hpp#L70) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:460](../../solver/forces.cu#L460) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_strength`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:193](../../editor/runtime/scene_inputs.cu#L193) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:71](../../editor/graph/definitions/physics_bindings.hpp#L71) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:460](../../solver/forces.cu#L460) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:181](../../editor/graph/definitions/sources.cpp#L181) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:195](../../editor/runtime/scene_inputs.cu#L195) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:72](../../editor/graph/definitions/physics_bindings.hpp#L72) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:463](../../solver/forces.cu#L463) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:180](../../editor/graph/definitions/sources.cpp#L180) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:195](../../editor/runtime/scene_inputs.cu#L195) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:73](../../editor/graph/definitions/physics_bindings.hpp#L73) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:463](../../solver/forces.cu#L463) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:182](../../editor/graph/definitions/sources.cpp#L182) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:195](../../editor/runtime/scene_inputs.cu#L195) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:74](../../editor/graph/definitions/physics_bindings.hpp#L74) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:463](../../solver/forces.cu#L463) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:194](../../editor/runtime/scene_inputs.cu#L194) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:75](../../editor/graph/definitions/physics_bindings.hpp#L75) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:461](../../solver/forces.cu#L461) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:178](../../editor/graph/definitions/sources.cpp#L178) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:194](../../editor/runtime/scene_inputs.cu#L194) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:76](../../editor/graph/definitions/physics_bindings.hpp#L76) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:461](../../solver/forces.cu#L461) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:194](../../editor/runtime/scene_inputs.cu#L194) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:77](../../editor/graph/definitions/physics_bindings.hpp#L77) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:461](../../solver/forces.cu#L461) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_primary_color`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:78](../../editor/graph/definitions/physics_bindings.hpp#L78) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:481](../../solver/forces.cu#L481) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `fuel_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:196](../../editor/runtime/scene_inputs.cu#L196) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:79](../../editor/graph/definitions/physics_bindings.hpp#L79) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:462](../../solver/forces.cu#L462) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:122](../../editor/graph/definitions/sources.cpp#L122) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:80](../../editor/graph/definitions/physics_bindings.hpp#L80) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:314](../../solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:196](../../editor/runtime/scene_inputs.cu#L196) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:81](../../editor/graph/definitions/physics_bindings.hpp#L81) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:462](../../solver/forces.cu#L462) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emit_pulse_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:120](../../editor/graph/definitions/sources.cpp#L120) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:175](../../editor/runtime/scene_inputs.cu#L175) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:82](../../editor/graph/definitions/physics_bindings.hpp#L82) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:314](../../solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:196](../../editor/runtime/scene_inputs.cu#L196) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:83](../../editor/graph/definitions/physics_bindings.hpp#L83) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:462](../../solver/forces.cu#L462) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:84](../../editor/graph/definitions/physics_bindings.hpp#L84) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:471](../../solver/forces.cu#L471) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_transfer`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:85](../../editor/graph/definitions/physics_bindings.hpp#L85) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:455](../../solver/forces.cu#L455) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:205](../../editor/runtime/scene_inputs.cu#L205) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:275](../../solver/forces.cu#L275) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:206](../../editor/runtime/scene_inputs.cu#L206) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:275](../../solver/forces.cu#L275) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:211](../../editor/runtime/scene_inputs.cu#L211) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:490](../../solver/forces.cu#L490) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:214](../../editor/runtime/scene_inputs.cu#L214) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:490](../../solver/forces.cu#L490) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:86](../../editor/graph/definitions/physics_bindings.hpp#L86) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:466](../../solver/forces.cu#L466) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:87](../../editor/graph/definitions/physics_bindings.hpp#L87) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:465](../../solver/forces.cu#L465) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `divergence_rnd_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:88](../../editor/graph/definitions/physics_bindings.hpp#L88) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:467](../../solver/forces.cu#L467) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `divergence_rnd_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:89](../../editor/graph/definitions/physics_bindings.hpp#L89) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L67) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:467](../../solver/forces.cu#L467) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_smoothness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/sources.cpp:188](../../editor/graph/definitions/sources.cpp#L188) | [`SourceNodes::populate()`](../../editor/graph/definitions/sources.cpp#L115) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:312](../../solver/forces.cu#L312) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:225](../../editor/runtime/scene_inputs.cu#L225) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:430](../../solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:95](../../solver/scene.cu#L95) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_transfer_particle`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:226](../../editor/runtime/scene_inputs.cu#L226) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1205](../../solver/particles.cu#L1205) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:443](../../editor/runtime/runtime.cu#L443) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:229](../../editor/runtime/scene_inputs.cu#L229) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:176](../../solver/collision.cu#L176) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:359](../../solver/collision.cu#L359) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:436](../../solver/scene_device.cuh#L436) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:230](../../editor/runtime/scene_inputs.cu#L230) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:176](../../solver/collision.cu#L176) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:363](../../solver/collision.cu#L363) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:438](../../solver/scene_device.cuh#L438) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `collider_active`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:222](../../editor/runtime/scene_inputs.cu#L222) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1202](../../solver/particles.cu#L1202) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:94](../../solver/scene.cu#L94) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flags`

Bit 3 enables shape-particle contact feedback, bit 4 enables volume collision, and bit 5 enables simulation-particle collision.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:227](../../editor/runtime/scene_inputs.cu#L227) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:214](../../solver/collision.cu#L214) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:425](../../solver/collision.cu#L425) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1202](../../solver/particles.cu#L1202) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:97](../../solver/scene.cu#L97) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:276](../../solver/forces.cu#L276) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:323](../../solver/forces.cu#L323) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:637](../../solver/forces.cu#L637) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1111](../../solver/particles.cu#L1111) | [`particle_mask()`](../../solver/particles.cu#L1109) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1817](../../solver/particles.cu#L1817) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:196](../../solver/scene_device.cuh#L196) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:478](../../solver/scene_device.cuh#L478) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `forces`

Descriptors referenced by the current force range.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:638](../../solver/forces.cu#L638) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1818](../../solver/particles.cu#L1818) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:293](../../solver/scene_device.cuh#L293) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

Descriptors backing particle-derived shapes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:639](../../solver/forces.cu#L639) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1819](../../solver/particles.cu#L1819) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:122](../../solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:73](../../solver/scene.cu#L73) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:120](../../solver/scene.cu#L120) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time`

Simulation time supplied to animated scene queries.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:314](../../solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:423](../../solver/forces.cu#L423) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:642](../../solver/forces.cu#L642) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1820](../../solver/particles.cu#L1820) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:175](../../solver/scene_device.cuh#L175) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:121](../../solver/scene.cu#L121) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:281](../../editor/runtime/scene_inputs.cu#L281) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `collision`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:278](../../editor/runtime/scene_inputs.cu#L278) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `normal`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:280](../../editor/runtime/scene_inputs.cu#L280) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `unused0`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:279](../../editor/runtime/scene_inputs.cu#L279) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `unused1`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:79](../../solver/scene.cu#L79) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `CurveTable`

Owns a layered CUDA texture of sampled float curves. Particle emitters address their physical curves by row. The editor maintains a separate table for output modulation. [Declaration](../../solver/scene.cuh)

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:443](../../editor/runtime/runtime.cu#L443) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:172](../../editor/runtime/scene_inputs.cu#L172) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:635](../../solver/forces.cu#L635) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emitter_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:425](../../editor/runtime/runtime.cu#L425) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:162](../../editor/runtime/scene_inputs.cu#L162) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:635](../../solver/forces.cu#L635) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:443](../../editor/runtime/runtime.cu#L443) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:219](../../editor/runtime/scene_inputs.cu#L219) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:639](../../solver/collision.cu#L639) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1887](../../solver/particles.cu#L1887) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:124](../../solver/scene.cu#L124) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:426](../../editor/runtime/runtime.cu#L426) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:162](../../editor/runtime/scene_inputs.cu#L162) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:633](../../solver/collision.cu#L633) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1888](../../solver/particles.cu#L1888) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:125](../../solver/scene.cu#L125) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `emission_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:295](../../editor/render/renderer.cpp#L295) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:135](../../editor/runtime/runtime.cu#L135) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:408](../../editor/runtime/scene_inputs.cu#L408) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:96](../../editor/runtime/scene_inputs.cu#L96) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:54](../../solver/scene.cu#L54) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:295](../../editor/render/renderer.cpp#L295) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:136](../../editor/runtime/runtime.cu#L136) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:97](../../editor/runtime/scene_inputs.cu#L97) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:55](../../solver/scene.cu#L55) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:453](../../editor/runtime/runtime.cu#L453) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:412](../../editor/runtime/scene_inputs.cu#L412) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:103](../../editor/runtime/scene_inputs.cu#L103) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [scene.cu:56](../../solver/scene.cu#L56) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:415](../../editor/runtime/scene_inputs.cu#L415) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L337) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:104](../../editor/runtime/scene_inputs.cu#L104) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1882](../../solver/particles.cu#L1882) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:57](../../solver/scene.cu#L57) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:295](../../editor/render/renderer.cpp#L295) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:68](../../editor/runtime/scene_inputs.cu#L68) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [scene.cu:58](../../solver/scene.cu#L58) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `emission_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:637](../../solver/forces.cu#L637) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1817](../../solver/particles.cu#L1817) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:37](../../solver/scene.cu#L37) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:54](../../solver/scene.cu#L54) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:634](../../solver/collision.cu#L634) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1886](../../solver/particles.cu#L1886) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:38](../../solver/scene.cu#L38) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:55](../../solver/scene.cu#L55) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:123](../../solver/scene.cu#L123) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `force_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:638](../../solver/forces.cu#L638) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1818](../../solver/particles.cu#L1818) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:39](../../solver/scene.cu#L39) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:56](../../solver/scene.cu#L56) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_force_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1891](../../solver/particles.cu#L1891) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:40](../../solver/scene.cu#L40) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:57](../../solver/scene.cu#L57) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_storage`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:635](../../solver/collision.cu#L635) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:639](../../solver/forces.cu#L639) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:743](../../editor/runtime/volume_process.cu#L743) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1819](../../solver/particles.cu#L1819) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:41](../../solver/scene.cu#L41) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:58](../../solver/scene.cu#L58) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:120](../../solver/scene.cu#L120) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particle_feedback`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:42](../../solver/scene.cu#L42) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:59](../../solver/scene.cu#L59) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:127](../../solver/scene.cu#L127) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `curves`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:276](../../editor/runtime/particle_sources.cu#L276) | [`ParticleSources::upload_curves()`](../../editor/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1757](../../solver/particles.cu#L1757) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1841](../../solver/particles.cu#L1841) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:43](../../solver/scene.cu#L43) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:51](../../solver/scene.cu#L51) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:59](../../solver/scene.cu#L59) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:44](../../solver/scene.cu#L44) | [`Scene::Scene()`](../../solver/scene.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [scene.cu:51](../../solver/scene.cu#L51) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:59](../../solver/scene.cu#L59) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:13](../../solver/scene.cu#L13) | [`CurveTable::upload()`](../../solver/scene.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [scene.cu:128](../../solver/scene.cu#L128) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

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
| [scene.cu:73](../../solver/scene.cu#L73) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:120](../../solver/scene.cu#L120) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:81](../../solver/scene.cu#L81) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [scene.cu:122](../../solver/scene.cu#L122) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:123](../../solver/scene.cu#L123) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colliders`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:89](../../solver/scene.cu#L89) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:124](../../solver/scene.cu#L124) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:88](../../solver/scene.cu#L88) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:125](../../solver/scene.cu#L125) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:72](../../solver/scene.cu#L72) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:126](../../solver/scene.cu#L126) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `feedback`

| Source | Usage | Access |
| --- | --- | --- |
| [scene.cu:110](../../solver/scene.cu#L110) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [scene.cu:127](../../solver/scene.cu#L127) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Scene::Scene()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:15](../../solver/solver.cu#L15) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::upload()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:268](../../editor/runtime/scene_inputs.cu#L268) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:138](../../editor/runtime/runtime.cu#L138) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Scene::upload() / upload`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:54](../../solver/scene.cu#L54) | [`Scene::upload()`](../../solver/scene.cu#L45) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `CurveTable::upload()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:276](../../editor/runtime/particle_sources.cu#L276) | [`ParticleSources::upload_curves()`](../../editor/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:731](../../editor/runtime/volume_process.cu#L731) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_shape_particles_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene.cu:128](../../solver/scene.cu#L128) | [`Scene::sample_shape_particles()`](../../solver/scene.cu#L112) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Scene::sample_shape_particles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:271](../../editor/runtime/scene_inputs.cu#L271) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
