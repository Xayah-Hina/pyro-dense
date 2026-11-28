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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:424](../../solver/forces.cu#L424) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:96](../../app/simulation/volume_process.cu#L96) | [`OutputParameters::modulation_noise()`](../../app/simulation/volume_process.cu#L80) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:731](../../solver/particles.cu#L731) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:179](../../solver/scene_device.cuh#L179) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:420](../../solver/scene_device.cuh#L420) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `qconj()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:181](../../solver/collision.cu#L181) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:328](../../solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:83](../../solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [shape.cuh:121](../../solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `qrot()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:181](../../solver/collision.cu#L181) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:328](../../solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:440](../../solver/particles.cu#L440) | [`spawn_particles_kernel()`](../../solver/particles.cu#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:71](../../solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:83](../../solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [shape.cuh:121](../../solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |

### `signed_distance_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:603](../../solver/forces.cu#L603) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:98](../../solver/scene_device.cuh#L98) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_capped_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:112](../../solver/scene_device.cuh#L112) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:195](../../solver/particles.cu#L195) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:35](../../solver/scene_device.cuh#L35) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:102](../../solver/scene_device.cuh#L102) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_cutsphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:118](../../solver/scene_device.cuh#L118) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:604](../../solver/forces.cu#L604) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:106](../../solver/scene_device.cuh#L106) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| [shape.cuh:132](../../solver/shape.cuh#L132) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [shape.cuh:201](../../solver/shape.cuh#L201) | [`signed_distance_tube()`](../../solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_distance_op_blend()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:77](../../solver/collision.cu#L77) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:158](../../solver/collision.cu#L158) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:297](../../solver/forces.cu#L297) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:66](../../app/simulation/volume_process.cu#L66) | [`OutputParameters::mask_distance()`](../../app/simulation/volume_process.cu#L43) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:209](../../solver/scene_device.cuh#L209) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:458](../../solver/scene_device.cuh#L458) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:602](../../solver/forces.cu#L602) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:27](../../solver/scene_device.cuh#L27) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:33](../../solver/scene_device.cuh#L33) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:89](../../solver/scene_device.cuh#L89) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [shape.cuh:122](../../solver/shape.cuh#L122) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `signed_distance_rounded_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:114](../../solver/scene_device.cuh#L114) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [shape.cuh:166](../../solver/shape.cuh#L166) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_distance_op_modifier()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:72](../../solver/collision.cu#L72) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:150](../../solver/collision.cu#L150) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:289](../../solver/forces.cu#L289) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:61](../../app/simulation/volume_process.cu#L61) | [`OutputParameters::mask_distance()`](../../app/simulation/volume_process.cu#L43) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:204](../../solver/scene_device.cuh#L204) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:449](../../solver/scene_device.cuh#L449) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_ellipsoid()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:116](../../solver/scene_device.cuh#L116) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_spiral()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:120](../../solver/scene_device.cuh#L120) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_torus()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:104](../../solver/scene_device.cuh#L104) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_tube()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:110](../../solver/scene_device.cuh#L110) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `tell_me_which_input_wins()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:159](../../solver/collision.cu#L159) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:298](../../solver/forces.cu#L298) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
