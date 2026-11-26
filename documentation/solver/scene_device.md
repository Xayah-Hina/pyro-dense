# Scene Device

Evaluates particle-backed shapes, ordered shape stacks, force fields, and moving collider queries on the GPU.

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `distance_capped_cone_segment()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:29](../../solver/scene_device.cuh#L29) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `trace_cone_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:94](../../solver/scene_device.cuh#L94) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `trace_capsule_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:95](../../solver/scene_device.cuh#L95) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_particle_impacts()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:99](../../solver/collision.cu#L99) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:286](../../solver/collision.cu#L286) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:84](../../headless/runtime/volume_process.cu#L84) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:128](../../solver/scene_device.cuh#L128) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_particles_with_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:93](../../solver/collision.cu#L93) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:280](../../solver/collision.cu#L280) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:78](../../headless/runtime/volume_process.cu#L78) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:122](../../solver/scene_device.cuh#L122) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_particle_capsules_with_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:96](../../solver/collision.cu#L96) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:283](../../solver/collision.cu#L283) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:81](../../headless/runtime/volume_process.cu#L81) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:125](../../solver/scene_device.cuh#L125) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `evaluate_shape_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:279](../../solver/forces.cu#L279) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:198](../../solver/scene_device.cuh#L198) | [`distance_force_mask()`](../../solver/scene_device.cuh#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:442](../../solver/scene_device.cuh#L442) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `distance_force_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:945](../../solver/particles.cu#L945) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1112](../../solver/particles.cu#L1112) | [`particle_mask()`](../../solver/particles.cu#L1109) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:295](../../solver/scene_device.cuh#L295) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `force_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:258](../../solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:276](../../solver/scene_device.cuh#L276) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_coordinates()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:254](../../solver/scene_device.cuh#L254) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:272](../../solver/scene_device.cuh#L272) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_fade()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:266](../../solver/scene_device.cuh#L266) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [scene_device.cuh:284](../../solver/scene_device.cuh#L284) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_fade_derivative()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:285](../../solver/scene_device.cuh#L285) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `simplex_noise_gradient()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:349](../../solver/scene_device.cuh#L349) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `curl_simplex()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:334](../../solver/scene_device.cuh#L334) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `evaluate_force()`

| Source | Usage | Calls |
| --- | --- | --- |
| [scene_device.cuh:428](../../solver/scene_device.cuh#L428) | [`sum_forces()`](../../solver/scene_device.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sum_forces()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:490](../../solver/forces.cu#L490) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1183](../../solver/particles.cu#L1183) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `collider_closest()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1199](../../solver/particles.cu#L1199) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:92](../../solver/scene.cu#L92) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `collider_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1205](../../solver/particles.cu#L1205) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:95](../../solver/scene.cu#L95) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `collider_gradient()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1206](../../solver/particles.cu#L1206) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:96](../../solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
