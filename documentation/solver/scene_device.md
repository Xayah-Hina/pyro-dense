# Scene Device

Device queries evaluate the [scene descriptors](scene.md) at a point. Primitive distances are evaluated in the current pose, with separate paths for particle-backed shapes. For a mesh (operation 18), the evaluator samples its distance texture at the clamped point, extends the distance beyond the texture box and converts it using the mesh spacing and operation scale. [Primitive dispatch](../../solver/scene_device.cuh#L79) · [Mesh distance](../../solver/scene_device.cuh#L167)

| Query | Result and conventions |
| --- | --- |
| `distance_force_mask` | Evaluates a postfix range in `shape_ops`. A primitive pushes, a modifier replaces the top, and a blend combines the top two entries. The template capacity defaults to two. An empty range returns 1e9. |
| `evaluate_force`, `sum_forces` | Evaluate a descriptor or sum a contiguous range. A shape mask gates the force. Packed half pairs supply smoke, temperature, velocity and constant weights and the threshold ranges. The four-component result carries force and divergence. |
| `collider_closest` | Evaluates a stack of distance/shape-index pairs and accumulates extra motion. Returns the distance and writes the winning shape index for motion queries. |
| `collider_velocity` | Transforms the point back through the previous pose and returns its displacement. A stationary operation returns zero. |
| `collider_gradient` | Uses six offset distance samples. A nonzero centered difference is normalized. On a zero gradient the positive-axis sample values select a coordinate direction. |

The force-mask and closest-collider evaluators enable sphere tracing for operations that request it. The two volume collision evaluators use a separate stack implementation and pass `false` for that option. [Force mask](../../solver/scene_device.cuh#L207) · [Collider queries](../../solver/scene_device.cuh#L453) · [Volume collision](collision.md)

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `distance_capped_cone_segment()`

[scene_device.cuh:13](../../solver/scene_device.cuh#L13)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`trace_cone_distance()`](../../solver/scene_device.cuh#L28) | [solver/scene_device.cuh:31](../../solver/scene_device.cuh#L31) | Call | 1 |

### `trace_cone_distance()`

[scene_device.cuh:28](../../solver/scene_device.cuh#L28)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:96](../../solver/scene_device.cuh#L96) | Call | 1 |

### `trace_capsule_distance()`

[scene_device.cuh:34](../../solver/scene_device.cuh#L34)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:97](../../solver/scene_device.cuh#L97) | Call | 1 |

### `distance_particle_impacts()`

[scene_device.cuh:40](../../solver/scene_device.cuh#L40)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:130](../../solver/scene_device.cuh#L130) | Call | 1 |

### `distance_particles_with_velocity()`

[scene_device.cuh:49](../../solver/scene_device.cuh#L49)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:124](../../solver/scene_device.cuh#L124) | Call | 1 |

### `distance_particle_capsules_with_velocity()`

[scene_device.cuh:62](../../solver/scene_device.cuh#L62)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:127](../../solver/scene_device.cuh#L127) | Call | 1 |

### `evaluate_shape_distance()`

[scene_device.cuh:79](../../solver/scene_device.cuh#L79)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | [solver/collision.cu:66](../../solver/collision.cu#L66) | Call | 1 |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:141](../../solver/collision.cu#L141) | Call | 1 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:280](../../solver/forces.cu#L280) | Call | 1 |
| [`distance_force_mask()`](../../solver/scene_device.cuh#L207) | [solver/scene_device.cuh:215](../../solver/scene_device.cuh#L215) | Call | 1 |
| [`collider_closest()`](../../solver/scene_device.cuh#L453) | [solver/scene_device.cuh:463](../../solver/scene_device.cuh#L463) | Call | 1 |
| [`process()`](../../app/simulation/volume_process.cu#L25) | [app/simulation/volume_process.cu:65](../../app/simulation/volume_process.cu#L65) | Call | 1 |

### `distance_force_mask()`

[scene_device.cuh:207](../../solver/scene_device.cuh#L207)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:767](../../solver/particles.cu#L767) | Call | 2 |
| [`particle_mask()`](../../solver/particles.cu#L929) | [solver/particles.cu:932](../../solver/particles.cu#L932) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:316](../../solver/scene_device.cuh#L316) | Call | 1 |
| [`collider_gradient()`](../../solver/scene_device.cuh#L496) | [solver/scene_device.cuh:501](../../solver/scene_device.cuh#L501) | Call | 1 |

### `force_hash()`

[scene_device.cuh:235](../../solver/scene_device.cuh#L235)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:279](../../solver/scene_device.cuh#L279) | Call | 1 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:297](../../solver/scene_device.cuh#L297) | Call | 1 |

### `simplex_coordinates()`

[scene_device.cuh:246](../../solver/scene_device.cuh#L246)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:275](../../solver/scene_device.cuh#L275) | Call | 1 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:293](../../solver/scene_device.cuh#L293) | Call | 1 |

### `simplex_fade()`

[scene_device.cuh:255](../../solver/scene_device.cuh#L255)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:287](../../solver/scene_device.cuh#L287) | Call | 1 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:305](../../solver/scene_device.cuh#L305) | Call | 1 |

### `simplex_fade_derivative()`

[scene_device.cuh:261](../../solver/scene_device.cuh#L261)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:306](../../solver/scene_device.cuh#L306) | Call | 1 |

### `simplex_noise_gradient()`

[scene_device.cuh:272](../../solver/scene_device.cuh#L272)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:370](../../solver/scene_device.cuh#L370) | Call | 3 |

### `curl_simplex()`

[scene_device.cuh:290](../../solver/scene_device.cuh#L290)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:355](../../solver/scene_device.cuh#L355) | Call | 3 |

### `evaluate_force()`

[scene_device.cuh:313](../../solver/scene_device.cuh#L313)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`sum_forces()`](../../solver/scene_device.cuh#L447) | [solver/scene_device.cuh:449](../../solver/scene_device.cuh#L449) | Call | 1 |

### `sum_forces()`

[scene_device.cuh:447](../../solver/scene_device.cuh#L447)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:494](../../solver/forces.cu#L494) | Call | 2 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1102](../../solver/particles.cu#L1102) | Call | 1 |

### `collider_closest()`

[scene_device.cuh:453](../../solver/scene_device.cuh#L453)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:986](../../solver/particles.cu#L986) | Call | 1 |
| [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | [solver/scene.cu:93](../../solver/scene.cu#L93) | Call | 1 |

### `collider_velocity()`

[scene_device.cuh:488](../../solver/scene_device.cuh#L488)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1044](../../solver/particles.cu#L1044) | Call | 1 |
| [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | [solver/scene.cu:96](../../solver/scene.cu#L96) | Call | 1 |

### `collider_gradient()`

[scene_device.cuh:496](../../solver/scene_device.cuh#L496)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1000](../../solver/particles.cu#L1000) | Call | 2 |
| [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | [solver/scene.cu:97](../../solver/scene.cu#L97) | Call | 1 |

Local functions include [`distance`](../../solver/scene_device.cuh#L501).
