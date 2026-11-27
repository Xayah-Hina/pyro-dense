# Collision

Builds collider occupancy and moving-solid boundary velocities for pressure projection. Scalar extrapolation prepares the previous step's boundary values for advection. Both coarse culling and fine boundary sampling call the shared distance evaluator with sphere tracing disabled. The fine pass also consumes the closest shape and its velocity contribution. [Coarse sampling](../../solver/collision.cu#L66) · [Fine sampling](../../solver/collision.cu#L141)

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `WorkgroupCollisionParameters`

Inputs and two output masks for the coarse collider culling pass.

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

### `wg_collision_mask_8_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:114](../../solver/collision.cu#L114) | [`workgroup_collision()`](../../solver/collision.cu#L107) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:404](../../solver/collision.cu#L404) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_16_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:121](../../solver/collision.cu#L121) | [`workgroup_collision()`](../../solver/collision.cu#L107) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:405](../../solver/collision.cu#L405) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:59](../../solver/collision.cu#L59) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:100](../../solver/collision.cu#L100) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:412](../../solver/collision.cu#L412) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:99](../../solver/collision.cu#L99) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:406](../../solver/collision.cu#L406) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_collide`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:64](../../solver/collision.cu#L64) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:407](../../solver/collision.cu#L407) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:66](../../solver/collision.cu#L66) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:408](../../solver/collision.cu#L408) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:93](../../solver/collision.cu#L93) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:409](../../solver/collision.cu#L409) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:66](../../solver/collision.cu#L66) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:410](../../solver/collision.cu#L410) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `bbox_collision_mask`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:91](../../solver/collision.cu#L91) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [collision.cu:411](../../solver/collision.cu#L411) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `PrepareCollisionParameters`

Inputs for fine collider sampling and the outputs consumed by the pressure solve.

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

### `wg_collision_mask_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:223](../../solver/collision.cu#L223) | [`prepare_collision_kernel()`](../../solver/collision.cu#L218) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:420](../../solver/collision.cu#L420) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:307](../../solver/collision.cu#L307) | [`prepare_collision_kernel()`](../../solver/collision.cu#L218) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:421](../../solver/collision.cu#L421) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision0_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:225](../../solver/collision.cu#L225) | [`prepare_collision_kernel()`](../../solver/collision.cu#L218) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:422](../../solver/collision.cu#L422) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:132](../../solver/collision.cu#L132) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:197](../../solver/collision.cu#L197) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:428](../../solver/collision.cu#L428) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:196](../../solver/collision.cu#L196) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:423](../../solver/collision.cu#L423) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_collide`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:138](../../solver/collision.cu#L138) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:176](../../solver/collision.cu#L176) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:424](../../solver/collision.cu#L424) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:141](../../solver/collision.cu#L141) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:425](../../solver/collision.cu#L425) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reciprocal_timestep`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:307](../../solver/collision.cu#L307) | [`prepare_collision_kernel()`](../../solver/collision.cu#L218) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:426](../../solver/collision.cu#L426) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:141](../../solver/collision.cu#L141) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:427](../../solver/collision.cu#L427) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `CollisionBoundariesParameters`

Selects one domain face and the occupancy bits to update on a pressure level.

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

### `collision_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:324](../../solver/collision.cu#L324) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:443](../../solver/collision.cu#L443) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:322](../../solver/collision.cu#L322) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:444](../../solver/collision.cu#L444) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:326](../../solver/collision.cu#L326) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:445](../../solver/collision.cu#L445) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `offset`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:319](../../solver/collision.cu#L319) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:446](../../solver/collision.cu#L446) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `face_mask`

Preserves fluid-corner bits away from the selected closed face.

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:322](../../solver/collision.cu#L322) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:447](../../solver/collision.cu#L447) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dir_id`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:320](../../solver/collision.cu#L320) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:450](../../solver/collision.cu#L450) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `is_top_level`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:326](../../solver/collision.cu#L326) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:451](../../solver/collision.cu#L451) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `should_set`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:321](../../solver/collision.cu#L321) | [`collision_boundaries()`](../../solver/collision.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:452](../../solver/collision.cu#L452) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `ExtrapolateParameters`

Binds scalar input/output and base-grid collision masks for extrapolation.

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

### `voxel_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:336](../../solver/collision.cu#L336) | [`extrapolate()`](../../solver/collision.cu#L334) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:374](../../solver/collision.cu#L374) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `collision_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:342](../../solver/collision.cu#L342) | [`extrapolate()`](../../solver/collision.cu#L334) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:375](../../solver/collision.cu#L375) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wg_collision_mask_8_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:337](../../solver/collision.cu#L337) | [`extrapolate()`](../../solver/collision.cu#L334) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:376](../../solver/collision.cu#L376) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `voxel_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:339](../../solver/collision.cu#L339) | [`extrapolate()`](../../solver/collision.cu#L334) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:377](../../solver/collision.cu#L377) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `upscale`

Maps scalar-grid indices to base-grid obstacle masks.

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:337](../../solver/collision.cu#L337) | [`extrapolate()`](../../solver/collision.cu#L334) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:378](../../solver/collision.cu#L378) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `fudge`

Interpolates between dividing by 27 samples and by the number of fully fluid samples.

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:363](../../solver/collision.cu#L363) | [`extrapolate()`](../../solver/collision.cu#L334) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:379](../../solver/collision.cu#L379) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `workgroup_collision_get_collider_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:102](../../solver/collision.cu#L102) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `workgroup_collision_min_dist_to_colliders()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:116](../../solver/collision.cu#L116) | [`workgroup_collision()`](../../solver/collision.cu#L107) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `workgroup_collision()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:413](../../solver/collision.cu#L413) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `prepare_collision_get_collider_mask_closest()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:201](../../solver/collision.cu#L201) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_get_collider_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:203](../../solver/collision.cu#L203) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:207](../../solver/collision.cu#L207) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L188) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_process_collision_voxel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:237](../../solver/collision.cu#L237) | [`prepare_collision_kernel()`](../../solver/collision.cu#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prepare_collision_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:255](../../solver/collision.cu#L255) | [`prepare_collision_kernel()`](../../solver/collision.cu#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prepare_collision_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:429](../../solver/collision.cu#L429) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `collision_boundaries()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:456](../../solver/collision.cu#L456) | [`Collision::prepare()`](../../solver/collision.cu#L396) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `extrapolate()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:372](../../solver/collision.cu#L372) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L366) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `Collision::extrapolate_scalars()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Collision::prepare()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:80](../../solver/solver.cu#L80) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
