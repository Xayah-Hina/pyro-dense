# Shape

Provides signed distances, shape blending and modifiers, quaternion transforms, and noise used by scene queries.

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `hash_in4_d_out1_d()`

| Source | Usage | Calls |
| --- | --- | --- |
| [shape.cuh:20](../../solver/shape.cuh#L20) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |

### `noise_in4_d_out1_d()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:155](../../solver/collision.cu#L155) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:341](../../solver/collision.cu#L341) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:424](../../solver/forces.cu#L424) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:135](../../headless/runtime/volume_process.cu#L135) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:199](../../headless/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1000](../../solver/particles.cu#L1000) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:179](../../solver/scene_device.cuh#L179) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:420](../../solver/scene_device.cuh#L420) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `qconj()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:63](../../solver/collision.cu#L63) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:250](../../solver/collision.cu#L250) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:408](../../solver/collision.cu#L408) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:328](../../solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:48](../../headless/runtime/volume_process.cu#L48) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:83](../../solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [shape.cuh:121](../../solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `qrot()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:63](../../solver/collision.cu#L63) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:250](../../solver/collision.cu#L250) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:408](../../solver/collision.cu#L408) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:328](../../solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:48](../../headless/runtime/volume_process.cu#L48) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:464](../../solver/particles.cu#L464) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×29 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:71](../../solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:83](../../solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [shape.cuh:121](../../solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |

### `signed_distance_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:69](../../solver/collision.cu#L69) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:256](../../solver/collision.cu#L256) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:604](../../solver/forces.cu#L604) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:54](../../headless/runtime/volume_process.cu#L54) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:98](../../solver/scene_device.cuh#L98) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_capped_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:83](../../solver/collision.cu#L83) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:270](../../solver/collision.cu#L270) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:68](../../headless/runtime/volume_process.cu#L68) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:112](../../solver/scene_device.cuh#L112) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:73](../../solver/collision.cu#L73) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:260](../../solver/collision.cu#L260) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:58](../../headless/runtime/volume_process.cu#L58) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:195](../../solver/particles.cu#L195) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:35](../../solver/scene_device.cuh#L35) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:102](../../solver/scene_device.cuh#L102) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_cutsphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:89](../../solver/collision.cu#L89) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:276](../../solver/collision.cu#L276) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:74](../../headless/runtime/volume_process.cu#L74) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:118](../../solver/scene_device.cuh#L118) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:77](../../solver/collision.cu#L77) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:264](../../solver/collision.cu#L264) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:605](../../solver/forces.cu#L605) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:62](../../headless/runtime/volume_process.cu#L62) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:106](../../solver/scene_device.cuh#L106) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| [shape.cuh:132](../../solver/shape.cuh#L132) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [shape.cuh:201](../../solver/shape.cuh#L201) | [`signed_distance_tube()`](../../solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_distance_op_blend()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:190](../../solver/collision.cu#L190) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:384](../../solver/collision.cu#L384) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:296](../../solver/forces.cu#L296) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:168](../../headless/runtime/volume_process.cu#L168) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:209](../../solver/scene_device.cuh#L209) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:458](../../solver/scene_device.cuh#L458) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:67](../../solver/collision.cu#L67) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:254](../../solver/collision.cu#L254) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:603](../../solver/forces.cu#L603) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:52](../../headless/runtime/volume_process.cu#L52) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:27](../../solver/scene_device.cuh#L27) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:33](../../solver/scene_device.cuh#L33) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:89](../../solver/scene_device.cuh#L89) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [shape.cuh:122](../../solver/shape.cuh#L122) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `signed_distance_rounded_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:85](../../solver/collision.cu#L85) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:272](../../solver/collision.cu#L272) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:70](../../headless/runtime/volume_process.cu#L70) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:114](../../solver/scene_device.cuh#L114) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [shape.cuh:166](../../solver/shape.cuh#L166) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_distance_op_modifier()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:185](../../solver/collision.cu#L185) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:376](../../solver/collision.cu#L376) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:288](../../solver/forces.cu#L288) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:163](../../headless/runtime/volume_process.cu#L163) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:204](../../solver/scene_device.cuh#L204) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:449](../../solver/scene_device.cuh#L449) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_ellipsoid()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:87](../../solver/collision.cu#L87) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:274](../../solver/collision.cu#L274) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:72](../../headless/runtime/volume_process.cu#L72) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:116](../../solver/scene_device.cuh#L116) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_spiral()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:91](../../solver/collision.cu#L91) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:278](../../solver/collision.cu#L278) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:76](../../headless/runtime/volume_process.cu#L76) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:120](../../solver/scene_device.cuh#L120) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_torus()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:75](../../solver/collision.cu#L75) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:262](../../solver/collision.cu#L262) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:60](../../headless/runtime/volume_process.cu#L60) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:104](../../solver/scene_device.cuh#L104) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_tube()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:81](../../solver/collision.cu#L81) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:268](../../solver/collision.cu#L268) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:66](../../headless/runtime/volume_process.cu#L66) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:110](../../solver/scene_device.cuh#L110) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `tell_me_which_input_wins()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:385](../../solver/collision.cu#L385) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:297](../../solver/forces.cu#L297) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
