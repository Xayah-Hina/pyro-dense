# Collision

Builds collider occupancy and moving-solid boundary velocities for pressure projection. Scalar extrapolation prepares the previous step's boundary values for advection.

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
| [collision.cu:227](../../solver/collision.cu#L227) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:631](../../solver/collision.cu#L631) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_16_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:234](../../solver/collision.cu#L234) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:632](../../solver/collision.cu#L632) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:172](../../solver/collision.cu#L172) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:213](../../solver/collision.cu#L213) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:639](../../solver/collision.cu#L639) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:212](../../solver/collision.cu#L212) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:633](../../solver/collision.cu#L633) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_collide`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:177](../../solver/collision.cu#L177) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:634](../../solver/collision.cu#L634) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:93](../../solver/collision.cu#L93) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:635](../../solver/collision.cu#L635) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:206](../../solver/collision.cu#L206) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:636](../../solver/collision.cu#L636) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:151](../../solver/collision.cu#L151) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:637](../../solver/collision.cu#L637) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `bbox_collision_mask`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:204](../../solver/collision.cu#L204) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [collision.cu:638](../../solver/collision.cu#L638) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [collision.cu:450](../../solver/collision.cu#L450) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:647](../../solver/collision.cu#L647) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:534](../../solver/collision.cu#L534) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:648](../../solver/collision.cu#L648) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision0_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:452](../../solver/collision.cu#L452) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:649](../../solver/collision.cu#L649) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:358](../../solver/collision.cu#L358) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:424](../../solver/collision.cu#L424) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:655](../../solver/collision.cu#L655) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collider_count`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:423](../../solver/collision.cu#L423) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:650](../../solver/collision.cu#L650) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_collide`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:364](../../solver/collision.cu#L364) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:402](../../solver/collision.cu#L402) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:651](../../solver/collision.cu#L651) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:280](../../solver/collision.cu#L280) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:652](../../solver/collision.cu#L652) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reciprocal_timestep`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:534](../../solver/collision.cu#L534) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:653](../../solver/collision.cu#L653) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:337](../../solver/collision.cu#L337) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:654](../../solver/collision.cu#L654) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [collision.cu:551](../../solver/collision.cu#L551) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:670](../../solver/collision.cu#L670) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:549](../../solver/collision.cu#L549) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:671](../../solver/collision.cu#L671) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:553](../../solver/collision.cu#L553) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:672](../../solver/collision.cu#L672) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `offset`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:546](../../solver/collision.cu#L546) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:673](../../solver/collision.cu#L673) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `face_mask`

Preserves fluid-corner bits away from the selected closed face.

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:549](../../solver/collision.cu#L549) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:674](../../solver/collision.cu#L674) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dir_id`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:547](../../solver/collision.cu#L547) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:677](../../solver/collision.cu#L677) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `is_top_level`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:553](../../solver/collision.cu#L553) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:678](../../solver/collision.cu#L678) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `should_set`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:548](../../solver/collision.cu#L548) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:679](../../solver/collision.cu#L679) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [collision.cu:563](../../solver/collision.cu#L563) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `collision_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:569](../../solver/collision.cu#L569) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wg_collision_mask_8_input`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:564](../../solver/collision.cu#L564) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `voxel_output`

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:566](../../solver/collision.cu#L566) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `upscale`

Maps scalar-grid indices to base-grid obstacle masks.

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:564](../../solver/collision.cu#L564) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `fudge`

Interpolates between dividing by 27 samples and by the number of fully fluid samples.

| Source | Usage | Access |
| --- | --- | --- |
| [collision.cu:590](../../solver/collision.cu#L590) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `workgroup_collision_signed_distance_distance_op()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:179](../../solver/collision.cu#L179) | [`workgroup_collision_get_collider_mask()`](../../solver/collision.cu#L165) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `workgroup_collision_get_collider_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:215](../../solver/collision.cu#L215) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `workgroup_collision_min_dist_to_colliders()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:229](../../solver/collision.cu#L229) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `workgroup_collision()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:640](../../solver/collision.cu#L640) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `prepare_collision_signed_distance_distance_op()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:367](../../solver/collision.cu#L367) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_get_collider_mask_closest()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:428](../../solver/collision.cu#L428) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_get_collider_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:430](../../solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:434](../../solver/collision.cu#L434) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `prepare_collision_process_collision_voxel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:464](../../solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prepare_collision_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:482](../../solver/collision.cu#L482) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prepare_collision_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:656](../../solver/collision.cu#L656) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `collision_boundaries()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:683](../../solver/collision.cu#L683) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `extrapolate()`

| Source | Usage | Calls |
| --- | --- | --- |
| [collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `Collision::extrapolate_scalars()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Collision::prepare()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:80](../../solver/solver.cu#L80) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
