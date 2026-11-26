# Scene Device

Evaluates particle-backed shapes, ordered shape stacks, force fields, and moving collider queries on the GPU.

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `distance_capped_cone_segment()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:29](../../pyro/solver/scene_device.cuh#L29) | [`trace_cone_distance()`](../../pyro/solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `trace_cone_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:94](../../pyro/solver/scene_device.cuh#L94) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `trace_capsule_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:95](../../pyro/solver/scene_device.cuh#L95) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_particle_impacts()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:99](../../pyro/solver/collision.cu#L99) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:286](../../pyro/solver/collision.cu#L286) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:75](../../pyro/solver/output.cu#L75) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:128](../../pyro/solver/scene_device.cuh#L128) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_particles_with_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:93](../../pyro/solver/collision.cu#L93) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:280](../../pyro/solver/collision.cu#L280) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:69](../../pyro/solver/output.cu#L69) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:122](../../pyro/solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_particle_capsules_with_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:96](../../pyro/solver/collision.cu#L96) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:283](../../pyro/solver/collision.cu#L283) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:72](../../pyro/solver/output.cu#L72) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:125](../../pyro/solver/scene_device.cuh#L125) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `evaluate_shape_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:279](../../pyro/solver/forces.cu#L279) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:198](../../pyro/solver/scene_device.cuh#L198) | [`distance_force_mask()`](../../pyro/solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:442](../../pyro/solver/scene_device.cuh#L442) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_force_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:945](../../pyro/solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1112](../../pyro/solver/particles.cu#L1112) | [`particle_mask()`](../../pyro/solver/particles.cu#L1109) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:295](../../pyro/solver/scene_device.cuh#L295) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:480](../../pyro/solver/scene_device.cuh#L480) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `force_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:258](../../pyro/solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:276](../../pyro/solver/scene_device.cuh#L276) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_coordinates()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:254](../../pyro/solver/scene_device.cuh#L254) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:272](../../pyro/solver/scene_device.cuh#L272) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_fade()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:266](../../pyro/solver/scene_device.cuh#L266) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:284](../../pyro/solver/scene_device.cuh#L284) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_fade_derivative()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:285](../../pyro/solver/scene_device.cuh#L285) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_noise_gradient()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:349](../../pyro/solver/scene_device.cuh#L349) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `curl_simplex()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:334](../../pyro/solver/scene_device.cuh#L334) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `evaluate_force()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:428](../../pyro/solver/scene_device.cuh#L428) | [`sum_forces()`](../../pyro/solver/scene_device.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sum_forces()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:490](../../pyro/solver/forces.cu#L490) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1183](../../pyro/solver/particles.cu#L1183) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `collider_closest()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1199](../../pyro/solver/particles.cu#L1199) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:107](../../pyro/solver/scene.cu#L107) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `collider_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1205](../../pyro/solver/particles.cu#L1205) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:110](../../pyro/solver/scene.cu#L110) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `collider_gradient()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1206](../../pyro/solver/particles.cu#L1206) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:111](../../pyro/solver/scene.cu#L111) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
