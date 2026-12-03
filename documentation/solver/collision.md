# Collision

Collision data is built at two points in the [solver step](solver.md). Before advection, `extrapolate_scalars` uses the previous group flags and finest pressure obstacle mask. After forces, `prepare` rebuilds those flags and writes the obstacle and moving-wall data for the current pressure projection.

| Stage | Calculation and destination |
| --- | --- |
| Scalar extrapolation | Copy scalar values through for an inactive group or a cell with mask 255. Otherwise sum the 3 × 3 × 3 scalar neighborhood using only samples mapped to fully fluid base cells. Divide by `mix(27, max(count, 0.001), collider_removal_amplifier)`. Write base and any allocated upscaled scalar fields to their alternates. |
| Coarse culling | At each group center `8 * group + 4`, test closed domain planes and volume-enabled colliders. A distance at most 8 sets the group flag and its bit in the parent tile. The bit index is `x + 2*y + 4*z` for the group's local 0/1 coordinates. |
| Fine collision | Evaluate corners of active groups. A collider distance below 0.5 contributes contact and motion. The eight corners produce the finest-level fluid mask. Inactive groups write 255. Both volume distance passes disable swept-sphere tracing. |
| Domain faces | Reset coarse obstacle levels to all-fluid, then clear the fluid-corner bits for each closed face on every level. On the finest level the same boundary pass zeros the face velocity. |

[Extrapolation](../../solver/collision.cu#L333) · [Group flags](../../solver/collision.cu#L107) · [Corner contact](../../solver/collision.cu#L187) · [Boundary dispatch](../../solver/collision.cu#L434)

## `Collision`

Host entry points for scalar extrapolation and pressure-obstacle preparation. [Declaration](../../solver/collision.cuh#L13)

```cpp
struct Collision {
    static void extrapolate_scalars(Grid& grid, Field<Format::byte_uint> obstacles, float collider_removal_amplifier, ::cuda::stream_ref stream);
    static void prepare(Grid& grid, std::span<PressureLevel> levels, const Scene& scene, float reciprocal_timestep, unsigned int boundary_mask, float time, ::cuda::stream_ref stream);
};
```

## `WorkgroupCollisionParameters`

Inputs and two output masks for the coarse collider culling pass. [Declaration](../../solver/collision.cu#L11)

```cpp
struct WorkgroupCollisionParameters {
    Field<Format::word_uint> wg_collision_mask_8_output{};
    Field<Format::word_uint> wg_collision_mask_16_output{};
    Collider collider[8]{};
    int collider_count{};
    const DistanceOp* ops_collide{};
    const Particle* part{};
    int3 size{};
    float time_in_seconds{};
    unsigned int bbox_collision_mask{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`wg_collision_mask_8_output`](../../solver/collision.cu#L12) | [`workgroup_collision()`](../../solver/collision.cu#L114) · [`Collision::prepare()`](../../solver/collision.cu#L403) |
| [`wg_collision_mask_16_output`](../../solver/collision.cu#L13) | [`workgroup_collision()`](../../solver/collision.cu#L121) · [`Collision::prepare()`](../../solver/collision.cu#L404) |
| [`collider`](../../solver/collision.cu#L14) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L59) · [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L100) · [`Collision::prepare()`](../../solver/collision.cu#L411) |
| [`collider_count`](../../solver/collision.cu#L15) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L99) · [`Collision::prepare()`](../../solver/collision.cu#L405) |
| [`ops_collide`](../../solver/collision.cu#L16) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L64) · [`Collision::prepare()`](../../solver/collision.cu#L406) |
| [`part`](../../solver/collision.cu#L17) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L66) · [`Collision::prepare()`](../../solver/collision.cu#L407) |
| [`size`](../../solver/collision.cu#L18) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L93) · [`Collision::prepare()`](../../solver/collision.cu#L408) |
| [`time_in_seconds`](../../solver/collision.cu#L19) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L66) · [`Collision::prepare()`](../../solver/collision.cu#L409) |
| [`bbox_collision_mask`](../../solver/collision.cu#L20) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L91) · [`Collision::prepare()`](../../solver/collision.cu#L410) |

## `PrepareCollisionParameters`

Inputs for fine collider sampling and the outputs consumed by the pressure solve. [Declaration](../../solver/collision.cu#L22)

```cpp
struct PrepareCollisionParameters {
    Field<Format::word_uint> wg_collision_mask_input{};
    Field<Format::half4> velocity_output{};
    Field<Format::byte_uint> collision0_output{};
    Collider collider[8]{};
    int collider_count{};
    const DistanceOp* ops_collide{};
    const Particle* part{};
    float reciprocal_timestep{};
    float time_in_seconds{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`wg_collision_mask_input`](../../solver/collision.cu#L23) | [`prepare_collision_kernel()`](../../solver/collision.cu#L222) · [`Collision::prepare()`](../../solver/collision.cu#L419) |
| [`velocity_output`](../../solver/collision.cu#L24) | [`prepare_collision_kernel()`](../../solver/collision.cu#L306) · [`Collision::prepare()`](../../solver/collision.cu#L420) |
| [`collision0_output`](../../solver/collision.cu#L25) | [`prepare_collision_kernel()`](../../solver/collision.cu#L224) · [`Collision::prepare()`](../../solver/collision.cu#L421) |
| [`collider`](../../solver/collision.cu#L26) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L132) · [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L196) · [`Collision::prepare()`](../../solver/collision.cu#L427) |
| [`collider_count`](../../solver/collision.cu#L27) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L195) · [`Collision::prepare()`](../../solver/collision.cu#L422) |
| [`ops_collide`](../../solver/collision.cu#L28) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L138) · [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L176) · [`Collision::prepare()`](../../solver/collision.cu#L423) |
| [`part`](../../solver/collision.cu#L29) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L141) · [`Collision::prepare()`](../../solver/collision.cu#L424) |
| [`reciprocal_timestep`](../../solver/collision.cu#L30) | [`prepare_collision_kernel()`](../../solver/collision.cu#L306) · [`Collision::prepare()`](../../solver/collision.cu#L425) |
| [`time_in_seconds`](../../solver/collision.cu#L31) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L141) · [`Collision::prepare()`](../../solver/collision.cu#L426) |

## `CollisionBoundariesParameters`

Selects one domain face and the occupancy bits to update on a pressure level. [Declaration](../../solver/collision.cu#L33)

```cpp
struct CollisionBoundariesParameters {
    Field<Format::byte_uint> collision_input;
    Field<Format::byte_uint> collision_output;
    Field<Format::half4> velocity_output;
    int offset;
    unsigned int face_mask;
    unsigned int dir_id;
    bool is_top_level;
    bool should_set;
};
```

| Member | Selected use sites |
| --- | --- |
| [`collision_input`](../../solver/collision.cu#L34) | [`collision_boundaries()`](../../solver/collision.cu#L323) |
| [`collision_output`](../../solver/collision.cu#L35) | [`collision_boundaries()`](../../solver/collision.cu#L321) |
| [`velocity_output`](../../solver/collision.cu#L36) | [`collision_boundaries()`](../../solver/collision.cu#L325) |
| [`offset`](../../solver/collision.cu#L37) | [`collision_boundaries()`](../../solver/collision.cu#L318) |
| [`face_mask`](../../solver/collision.cu#L38) — Preserves fluid-corner bits away from the selected closed face. | [`collision_boundaries()`](../../solver/collision.cu#L321) |
| [`dir_id`](../../solver/collision.cu#L39) | [`collision_boundaries()`](../../solver/collision.cu#L319) |
| [`is_top_level`](../../solver/collision.cu#L40) | [`collision_boundaries()`](../../solver/collision.cu#L325) |
| [`should_set`](../../solver/collision.cu#L41) | [`collision_boundaries()`](../../solver/collision.cu#L320) |

## `ExtrapolateParameters`

Binds scalar input/output and base-grid collision masks for extrapolation. [Declaration](../../solver/collision.cu#L43)

```cpp
struct ExtrapolateParameters {
    Field<Format::half4> voxel_input;
    Field<Format::byte_uint> collision_input;
    Field<Format::word_uint> wg_collision_mask_8_input;
    Field<Format::half4> voxel_output;
    int upscale;
    float fudge;
};
```

| Member | Selected use sites |
| --- | --- |
| [`voxel_input`](../../solver/collision.cu#L44) | [`extrapolate()`](../../solver/collision.cu#L335) |
| [`collision_input`](../../solver/collision.cu#L45) | [`extrapolate()`](../../solver/collision.cu#L341) |
| [`wg_collision_mask_8_input`](../../solver/collision.cu#L46) | [`extrapolate()`](../../solver/collision.cu#L336) |
| [`voxel_output`](../../solver/collision.cu#L47) | [`extrapolate()`](../../solver/collision.cu#L338) |
| [`upscale`](../../solver/collision.cu#L48) — Maps scalar-grid indices to base-grid obstacle masks. | [`extrapolate()`](../../solver/collision.cu#L336) |
| [`fudge`](../../solver/collision.cu#L49) — Interpolates between dividing by 27 samples and by the number of fully fluid samples. | [`extrapolate()`](../../solver/collision.cu#L362) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `workgroup_collision_get_collider_mask()`

[collision.cu:52](../../solver/collision.cu#L52)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | [solver/collision.cu:102](../../solver/collision.cu#L102) | Call | 1 |

### `workgroup_collision_min_dist_to_colliders()`

[collision.cu:85](../../solver/collision.cu#L85)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:116](../../solver/collision.cu#L116) | Call | 1 |

### `workgroup_collision()`

[collision.cu:107](../../solver/collision.cu#L107)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Collision::prepare()`](../../solver/collision.cu#L395) | [solver/collision.cu:412](../../solver/collision.cu#L412) | Launch | 1 |

### `prepare_collision_get_collider_mask_closest()`

[collision.cu:125](../../solver/collision.cu#L125)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L187) | [solver/collision.cu:200](../../solver/collision.cu#L200) | Call | 1 |

### `prepare_collision_get_collider_velocity()`

[collision.cu:170](../../solver/collision.cu#L170)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L187) | [solver/collision.cu:202](../../solver/collision.cu#L202) | Call | 1 |

### `prepare_collision_process_collision_voxel()`

[collision.cu:187](../../solver/collision.cu#L187)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:236](../../solver/collision.cu#L236) | Call | 8 |

### `prepare_collision_decode()`

[collision.cu:208](../../solver/collision.cu#L208)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:254](../../solver/collision.cu#L254) | Call | 8 |

### `prepare_collision_kernel()`

[collision.cu:217](../../solver/collision.cu#L217)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Collision::prepare()`](../../solver/collision.cu#L395) | [solver/collision.cu:428](../../solver/collision.cu#L428) | Launch | 1 |

### `collision_boundaries()`

[collision.cu:316](../../solver/collision.cu#L316)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Collision::prepare()`](../../solver/collision.cu#L395) | [solver/collision.cu:455](../../solver/collision.cu#L455) | Launch | 1 |

### `extrapolate()`

[collision.cu:333](../../solver/collision.cu#L333)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L365) | [solver/collision.cu:371](../../solver/collision.cu#L371) | Launch | 2 |

### `Collision::extrapolate_scalars()`

[collision.cu:365](../../solver/collision.cu#L365)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:48](../../solver/solver.cu#L48) | Call | 1 |

### `Collision::prepare()`

[collision.cu:395](../../solver/collision.cu#L395)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:78](../../solver/solver.cu#L78) | Call | 1 |
