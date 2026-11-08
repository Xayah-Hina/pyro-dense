# Shape

Provides signed distances, shape blending and modifiers, quaternion transforms, and noise used by scene queries.

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `hash_in4_d_out1_d()`

| Source | Usage | Calls |
| --- | --- | --- |
| [shape.cuh:20](../../pyro/solver/shape.cuh#L20) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |

### `noise_in4_d_out1_d()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:155](../../pyro/solver/collision.cu#L155) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:341](../../pyro/solver/collision.cu#L341) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:424](../../pyro/solver/forces.cu#L424) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:126](../../pyro/solver/output.cu#L126) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:191](../../pyro/solver/output.cu#L191) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1000](../../pyro/solver/particles.cu#L1000) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:179](../../pyro/solver/scene_device.cuh#L179) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:420](../../pyro/solver/scene_device.cuh#L420) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `qconj()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:63](../../pyro/solver/collision.cu#L63) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:250](../../pyro/solver/collision.cu#L250) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:408](../../pyro/solver/collision.cu#L408) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:328](../../pyro/solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:39](../../pyro/solver/output.cu#L39) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:83](../../pyro/solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:316](../../pyro/solver/scene_device.cuh#L316) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [shape.cuh:121](../../pyro/solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `qrot()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:63](../../pyro/solver/collision.cu#L63) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:250](../../pyro/solver/collision.cu#L250) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:408](../../pyro/solver/collision.cu#L408) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:328](../../pyro/solver/forces.cu#L328) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:39](../../pyro/solver/output.cu#L39) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:464](../../pyro/solver/particles.cu#L464) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×29 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:54](../../pyro/solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:71](../../pyro/solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:83](../../pyro/solver/scene_device.cuh#L83) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:316](../../pyro/solver/scene_device.cuh#L316) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [shape.cuh:121](../../pyro/solver/shape.cuh#L121) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |

### `signed_distance_box()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:69](../../pyro/solver/collision.cu#L69) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:256](../../pyro/solver/collision.cu#L256) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:604](../../pyro/solver/forces.cu#L604) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:45](../../pyro/solver/output.cu#L45) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:98](../../pyro/solver/scene_device.cuh#L98) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_capped_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:83](../../pyro/solver/collision.cu#L83) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:270](../../pyro/solver/collision.cu#L270) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:59](../../pyro/solver/output.cu#L59) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:112](../../pyro/solver/scene_device.cuh#L112) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_capsule()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:73](../../pyro/solver/collision.cu#L73) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:260](../../pyro/solver/collision.cu#L260) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:49](../../pyro/solver/output.cu#L49) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:195](../../pyro/solver/particles.cu#L195) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:35](../../pyro/solver/scene_device.cuh#L35) | [`trace_capsule_distance()`](../../pyro/solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:102](../../pyro/solver/scene_device.cuh#L102) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_cutsphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:89](../../pyro/solver/collision.cu#L89) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:276](../../pyro/solver/collision.cu#L276) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:65](../../pyro/solver/output.cu#L65) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:118](../../pyro/solver/scene_device.cuh#L118) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_cylinder()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:77](../../pyro/solver/collision.cu#L77) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:264](../../pyro/solver/collision.cu#L264) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:605](../../pyro/solver/forces.cu#L605) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:53](../../pyro/solver/output.cu#L53) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:106](../../pyro/solver/scene_device.cuh#L106) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| [shape.cuh:132](../../pyro/solver/shape.cuh#L132) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [shape.cuh:201](../../pyro/solver/shape.cuh#L201) | [`signed_distance_tube()`](../../pyro/solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `signed_distance_distance_op_blend()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:190](../../pyro/solver/collision.cu#L190) | [`workgroup_collision_get_collider_mask()`](../../pyro/solver/collision.cu#L165) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:384](../../pyro/solver/collision.cu#L384) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:296](../../pyro/solver/forces.cu#L296) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:159](../../pyro/solver/output.cu#L159) | [`mask_get_masks_mask_noramp()`](../../pyro/solver/output.cu#L136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:209](../../pyro/solver/scene_device.cuh#L209) | [`distance_force_mask()`](../../pyro/solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:458](../../pyro/solver/scene_device.cuh#L458) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_sphere()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:67](../../pyro/solver/collision.cu#L67) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:254](../../pyro/solver/collision.cu#L254) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:603](../../pyro/solver/forces.cu#L603) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:43](../../pyro/solver/output.cu#L43) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:27](../../pyro/solver/scene_device.cuh#L27) | [`trace_cone_distance()`](../../pyro/solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:33](../../pyro/solver/scene_device.cuh#L33) | [`trace_capsule_distance()`](../../pyro/solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:89](../../pyro/solver/scene_device.cuh#L89) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [shape.cuh:122](../../pyro/solver/shape.cuh#L122) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `signed_distance_rounded_cone()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:85](../../pyro/solver/collision.cu#L85) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:272](../../pyro/solver/collision.cu#L272) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:61](../../pyro/solver/output.cu#L61) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:114](../../pyro/solver/scene_device.cuh#L114) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [shape.cuh:166](../../pyro/solver/shape.cuh#L166) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_distance_op_modifier()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:185](../../pyro/solver/collision.cu#L185) | [`workgroup_collision_get_collider_mask()`](../../pyro/solver/collision.cu#L165) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:376](../../pyro/solver/collision.cu#L376) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:288](../../pyro/solver/forces.cu#L288) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:154](../../pyro/solver/output.cu#L154) | [`mask_get_masks_mask_noramp()`](../../pyro/solver/output.cu#L136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:204](../../pyro/solver/scene_device.cuh#L204) | [`distance_force_mask()`](../../pyro/solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:449](../../pyro/solver/scene_device.cuh#L449) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_ellipsoid()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:87](../../pyro/solver/collision.cu#L87) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:274](../../pyro/solver/collision.cu#L274) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:63](../../pyro/solver/output.cu#L63) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:116](../../pyro/solver/scene_device.cuh#L116) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_spiral()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:91](../../pyro/solver/collision.cu#L91) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:278](../../pyro/solver/collision.cu#L278) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:67](../../pyro/solver/output.cu#L67) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:120](../../pyro/solver/scene_device.cuh#L120) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_torus()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:75](../../pyro/solver/collision.cu#L75) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:262](../../pyro/solver/collision.cu#L262) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:51](../../pyro/solver/output.cu#L51) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:104](../../pyro/solver/scene_device.cuh#L104) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `signed_distance_tube()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:81](../../pyro/solver/collision.cu#L81) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:268](../../pyro/solver/collision.cu#L268) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:57](../../pyro/solver/output.cu#L57) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:110](../../pyro/solver/scene_device.cuh#L110) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `tell_me_which_input_wins()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:385](../../pyro/solver/collision.cu#L385) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:297](../../pyro/solver/forces.cu#L297) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
