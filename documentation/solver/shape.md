# Shape

This header contains the device-space signed-distance formulas used by the [scene evaluator](scene_device.md). Primitive functions receive local coordinates and primitive dimensions. For example, the box takes half-extents, a capsule takes two segment endpoints and a radius, and the sphere returns `length(p) − r`. The evaluator converts the descriptor's full box size to half-extents and constructs the capsule along local Z. [Primitive functions](../../solver/shape.cuh#L32) · [Descriptor conversion](../../solver/scene_device.cuh#L99)

| Operation codes | Effect |
| --- | --- |
| 100–103 | Offset the input distance, add a sinusoidal displacement, invert it with an offset, or form a shell. |
| 110–114 | Combine the input with a posed analytic shape. Inside the resulting shape the modifier can also contribute velocity. |
| 200, 201 | Union and smooth union. |
| 202, 203 | Subtraction and smooth subtraction, including the implementation's `3 + params[3]` offset. |
| 204, 205 | Intersection and smooth intersection. |
| 206, 207 | Modulate the first input using the second distance, or interpolate the two inputs using `params[3]`. |

Shape blending computes distance. `tell_me_which_input_wins` provides a separate operand choice for callers that propagate a shape identity or motion. Quaternion helpers rotate vectors and conjugate the stored rotation. The hash and 4D noise functions are also used by scene and source evaluation. [Blend formulas](../../solver/shape.cuh#L61) · [Modifiers](../../solver/shape.cuh#L104) · [Operand selection](../../solver/shape.cuh#L208)

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `hash_in4_d_out1_d()`

[shape.cuh:11](../../solver/shape.cuh#L11)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:20](../../solver/shape.cuh#L20) | Call | 16 |

### `noise_in4_d_out1_d()`

[shape.cuh:16](../../solver/shape.cuh#L16)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:425](../../solver/forces.cu#L425) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:822](../../solver/particles.cu#L822) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:196](../../solver/scene_device.cuh#L196) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:441](../../solver/scene_device.cuh#L441) | Call | 1 |

### `qconj()`

[shape.cuh:25](../../solver/shape.cuh#L25)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | [solver/collision.cu:181](../../solver/collision.cu#L181) | Call | 1 |
| [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | [solver/forces.cu:329](../../solver/forces.cu#L329) | Call | 1 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1008](../../solver/particles.cu#L1008) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:85](../../solver/scene_device.cuh#L85) | Call | 2 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:337](../../solver/scene_device.cuh#L337) | Call | 2 |
| [`collider_velocity()`](../../solver/scene_device.cuh#L488) | [solver/scene_device.cuh:491](../../solver/scene_device.cuh#L491) | Call | 1 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:121](../../solver/shape.cuh#L121) | Call | 5 |

### `qrot()`

[shape.cuh:26](../../solver/shape.cuh#L26)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | [solver/collision.cu:181](../../solver/collision.cu#L181) | Call | 2 |
| [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | [solver/forces.cu:329](../../solver/forces.cu#L329) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:480](../../solver/particles.cu#L480) | Call | 23 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1008](../../solver/particles.cu#L1008) | Call | 2 |
| [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L49) | [solver/scene_device.cuh:56](../../solver/scene_device.cuh#L56) | Call | 1 |
| [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L62) | [solver/scene_device.cuh:73](../../solver/scene_device.cuh#L73) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:85](../../solver/scene_device.cuh#L85) | Call | 7 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:337](../../solver/scene_device.cuh#L337) | Call | 5 |
| [`collider_velocity()`](../../solver/scene_device.cuh#L488) | [solver/scene_device.cuh:491](../../solver/scene_device.cuh#L491) | Call | 2 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:121](../../solver/shape.cuh#L121) | Call | 10 |

### `signed_distance_box()`

[shape.cuh:32](../../solver/shape.cuh#L32)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:607](../../solver/forces.cu#L607) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:100](../../solver/scene_device.cuh#L100) | Call | 2 |

### `signed_distance_capped_cone()`

[shape.cuh:36](../../solver/shape.cuh#L36)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:114](../../solver/scene_device.cuh#L114) | Call | 1 |

### `signed_distance_capsule()`

[shape.cuh:46](../../solver/shape.cuh#L46)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`get_spawned_pos_capsule()`](../../solver/particles.cu#L235) | [solver/particles.cu:238](../../solver/particles.cu#L238) | Call | 1 |
| [`trace_capsule_distance()`](../../solver/scene_device.cuh#L34) | [solver/scene_device.cuh:37](../../solver/scene_device.cuh#L37) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:104](../../solver/scene_device.cuh#L104) | Call | 1 |

### `signed_distance_cutsphere()`

[shape.cuh:51](../../solver/shape.cuh#L51)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:120](../../solver/scene_device.cuh#L120) | Call | 1 |

### `signed_distance_cylinder()`

[shape.cuh:57](../../solver/shape.cuh#L57)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:608](../../solver/forces.cu#L608) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:108](../../solver/scene_device.cuh#L108) | Call | 5 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:132](../../solver/shape.cuh#L132) | Call | 3 |
| [`signed_distance_tube()`](../../solver/shape.cuh#L198) | [solver/shape.cuh:202](../../solver/shape.cuh#L202) | Call | 2 |

### `signed_distance_distance_op_blend()`

[shape.cuh:61](../../solver/shape.cuh#L61)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | [solver/collision.cu:77](../../solver/collision.cu#L77) | Call | 1 |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:158](../../solver/collision.cu#L158) | Call | 1 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:297](../../solver/forces.cu#L297) | Call | 1 |
| [`distance_force_mask()`](../../solver/scene_device.cuh#L207) | [solver/scene_device.cuh:226](../../solver/scene_device.cuh#L226) | Call | 1 |
| [`collider_closest()`](../../solver/scene_device.cuh#L453) | [solver/scene_device.cuh:478](../../solver/scene_device.cuh#L478) | Call | 1 |

### `signed_distance_sphere()`

[shape.cuh:94](../../solver/shape.cuh#L94)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:606](../../solver/forces.cu#L606) | Call | 1 |
| [`trace_cone_distance()`](../../solver/scene_device.cuh#L28) | [solver/scene_device.cuh:29](../../solver/scene_device.cuh#L29) | Call | 2 |
| [`trace_capsule_distance()`](../../solver/scene_device.cuh#L34) | [solver/scene_device.cuh:35](../../solver/scene_device.cuh#L35) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:91](../../solver/scene_device.cuh#L91) | Call | 4 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:122](../../solver/shape.cuh#L122) | Call | 3 |

### `signed_distance_rounded_cone()`

[shape.cuh:95](../../solver/shape.cuh#L95)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:116](../../solver/scene_device.cuh#L116) | Call | 2 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:166](../../solver/shape.cuh#L166) | Call | 1 |

### `signed_distance_distance_op_modifier()`

[shape.cuh:104](../../solver/shape.cuh#L104)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | [solver/collision.cu:72](../../solver/collision.cu#L72) | Call | 1 |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:150](../../solver/collision.cu#L150) | Call | 1 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:289](../../solver/forces.cu#L289) | Call | 1 |
| [`distance_force_mask()`](../../solver/scene_device.cuh#L207) | [solver/scene_device.cuh:221](../../solver/scene_device.cuh#L221) | Call | 1 |
| [`collider_closest()`](../../solver/scene_device.cuh#L453) | [solver/scene_device.cuh:469](../../solver/scene_device.cuh#L469) | Call | 1 |

### `signed_distance_ellipsoid()`

[shape.cuh:174](../../solver/shape.cuh#L174)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:118](../../solver/scene_device.cuh#L118) | Call | 1 |

### `signed_distance_spiral()`

[shape.cuh:183](../../solver/shape.cuh#L183)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:122](../../solver/scene_device.cuh#L122) | Call | 1 |

### `signed_distance_torus()`

[shape.cuh:194](../../solver/shape.cuh#L194)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:106](../../solver/scene_device.cuh#L106) | Call | 1 |

### `signed_distance_tube()`

[shape.cuh:198](../../solver/shape.cuh#L198)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:112](../../solver/scene_device.cuh#L112) | Call | 1 |

### `tell_me_which_input_wins()`

[shape.cuh:208](../../solver/shape.cuh#L208)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:159](../../solver/collision.cu#L159) | Call | 1 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:298](../../solver/forces.cu#L298) | Call | 1 |
