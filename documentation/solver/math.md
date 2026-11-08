# Math

Implements solver vector arithmetic, swizzles, packing, interpolation, matrix operations, and numerical helpers. Overloads are grouped by name in the call tables.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `Matrix3`

A column-major 3 by 3 matrix.

```cpp
struct Matrix3 {
    float3 columns[3];
    Matrix3() = default;
    __host__ __device__ constexpr Matrix3(float a0, float a1, float a2, float a3, float a4, float a5, float a6, float a7, float a8)
        : columns{float3{a0, a1, a2}, float3{a3, a4, a5}, float3{a6, a7, a8}} {}
    __host__ __device__ float3& operator[](int i) { return columns[i]; }
    __host__ __device__ const float3& operator[](int i) const { return columns[i]; }
};
```

### `columns`

| Source | Usage | Access |
| --- | --- | --- |
| [math.cuh:463](../../pyro/solver/math.cuh#L463) | [`Matrix3::Matrix3()`](../../pyro/solver/math.cuh#L462) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [math.cuh:464](../../pyro/solver/math.cuh#L464) | [`Matrix3::operator[]()`](../../pyro/solver/math.cuh#L464) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [math.cuh:465](../../pyro/solver/math.cuh#L465) | [`Matrix3::operator[]()`](../../pyro/solver/math.cuh#L465) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Matrix4x3`

Stores four `float3` columns for affine transforms.

```cpp
struct Matrix4x3 {
    float3 columns[4];
    Matrix4x3() = default;
    __host__ __device__ Matrix4x3(float3 c0, float3 c1, float3 c2, float3 c3)
        : columns{c0, c1, c2, c3} {}
    __host__ __device__ float3& operator[](int i) { return columns[i]; }
    __host__ __device__ const float3& operator[](int i) const { return columns[i]; }
};
```

### `columns`

| Source | Usage | Access |
| --- | --- | --- |
| [math.cuh:472](../../pyro/solver/math.cuh#L472) | [`Matrix4x3::Matrix4x3()`](../../pyro/solver/math.cuh#L471) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [math.cuh:473](../../pyro/solver/math.cuh#L473) | [`Matrix4x3::operator[]()`](../../pyro/solver/math.cuh#L473) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [math.cuh:474](../../pyro/solver/math.cuh#L474) | [`Matrix4x3::operator[]()`](../../pyro/solver/math.cuh#L474) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Matrix3x4`

Stores three `float4` columns.

```cpp
struct Matrix3x4 {
    float4 columns[3];
    Matrix3x4() = default;
    __host__ __device__ Matrix3x4(float4 c0, float4 c1, float4 c2)
        : columns{c0, c1, c2} {}
    __host__ __device__ float4& operator[](int i) { return columns[i]; }
    __host__ __device__ const float4& operator[](int i) const { return columns[i]; }
};
```

### `columns`

| Source | Usage | Access |
| --- | --- | --- |
| [math.cuh:481](../../pyro/solver/math.cuh#L481) | [`Matrix3x4::Matrix3x4()`](../../pyro/solver/math.cuh#L480) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [math.cuh:482](../../pyro/solver/math.cuh#L482) | [`Matrix3x4::operator[]()`](../../pyro/solver/math.cuh#L482) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [math.cuh:483](../../pyro/solver/math.cuh#L483) | [`Matrix3x4::operator[]()`](../../pyro/solver/math.cuh#L483) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `to_float2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:490](../../pyro/solver/advection.cu#L490) | [`advect_resample_smoke_flames_cubic_shared()`](../../pyro/solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:75](../../pyro/solver/collision.cu#L75) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:262](../../pyro/solver/collision.cu#L262) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:414](../../pyro/solver/collision.cu#L414) | [`prepare_collision_encode()`](../../pyro/solver/collision.cu#L414) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:40](../../pyro/solver/diffusion.cu#L40) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:89](../../pyro/solver/forces.cu#L89) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:449](../../pyro/solver/forces.cu#L449) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:51](../../pyro/solver/output.cu#L51) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:211](../../pyro/solver/particles.cu#L211) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:220](../../pyro/solver/particles.cu#L220) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:521](../../pyro/solver/particles.cu#L521) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:128](../../pyro/solver/pressure.cu#L128) | [`divergence_fetch_and_encode()`](../../pyro/solver/pressure.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:133](../../pyro/solver/pressure.cu#L133) | [`divergence_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:104](../../pyro/solver/scene_device.cuh#L104) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:401](../../pyro/solver/scene_device.cuh#L401) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:53](../../pyro/solver/shape.cuh#L53) | [`signed_distance_cutsphere()`](../../pyro/solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:58](../../pyro/solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../pyro/solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:96](../../pyro/solver/shape.cuh#L96) | [`signed_distance_rounded_cone()`](../../pyro/solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:132](../../pyro/solver/shape.cuh#L132) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:194](../../pyro/solver/shape.cuh#L194) | [`signed_distance_torus()`](../../pyro/solver/shape.cuh#L193) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:37](../../pyro/solver/math.cuh#L37) | [`operator-()`](../../pyro/solver/math.cuh#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:38](../../pyro/solver/math.cuh#L38) | [`operator-()`](../../pyro/solver/math.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:40](../../pyro/solver/math.cuh#L40) | [`operator*()`](../../pyro/solver/math.cuh#L40) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:41](../../pyro/solver/math.cuh#L41) | [`operator*()`](../../pyro/solver/math.cuh#L41) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:43](../../pyro/solver/math.cuh#L43) | [`operator/()`](../../pyro/solver/math.cuh#L43) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:117](../../pyro/solver/math.cuh#L117) | [`operator-()`](../../pyro/solver/math.cuh#L117) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:118](../../pyro/solver/math.cuh#L118) | [`operator-()`](../../pyro/solver/math.cuh#L118) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:119](../../pyro/solver/math.cuh#L119) | [`operator-()`](../../pyro/solver/math.cuh#L119) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:120](../../pyro/solver/math.cuh#L120) | [`operator-()`](../../pyro/solver/math.cuh#L120) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:121](../../pyro/solver/math.cuh#L121) | [`operator*()`](../../pyro/solver/math.cuh#L121) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:122](../../pyro/solver/math.cuh#L122) | [`operator*()`](../../pyro/solver/math.cuh#L122) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:123](../../pyro/solver/math.cuh#L123) | [`operator*()`](../../pyro/solver/math.cuh#L123) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:124](../../pyro/solver/math.cuh#L124) | [`operator*()`](../../pyro/solver/math.cuh#L124) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:198](../../pyro/solver/math.cuh#L198) | [`max()`](../../pyro/solver/math.cuh#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:313](../../pyro/solver/math.cuh#L313) | [`swizzle()`](../../pyro/solver/math.cuh#L312) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_float3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:69](../../pyro/solver/advection.cu#L69) | [`cubic_weights()`](../../pyro/solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:365](../../pyro/solver/advection.cu#L365) | [`advect_unpack_ab3()`](../../pyro/solver/advection.cu#L357) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:755](../../pyro/solver/advection.cu#L755) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:854](../../pyro/solver/advection.cu#L854) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:58](../../pyro/solver/collision.cu#L58) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:229](../../pyro/solver/collision.cu#L229) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:245](../../pyro/solver/collision.cu#L245) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:357](../../pyro/solver/collision.cu#L357) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:403](../../pyro/solver/collision.cu#L403) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:422](../../pyro/solver/collision.cu#L422) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:464](../../pyro/solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:37](../../pyro/solver/forces.cu#L37) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:59](../../pyro/solver/forces.cu#L59) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:88](../../pyro/solver/forces.cu#L88) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:147](../../pyro/solver/forces.cu#L147) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×20 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:270](../../pyro/solver/forces.cu#L270) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:324](../../pyro/solver/forces.cu#L324) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:407](../../pyro/solver/forces.cu#L407) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:35](../../pyro/solver/grid_device.cuh#L35) | [`sample_offset()`](../../pyro/solver/grid_device.cuh#L34) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:34](../../pyro/solver/output.cu#L34) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:175](../../pyro/solver/output.cu#L175) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:267](../../pyro/solver/output.cu#L267) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:69](../../pyro/solver/particles.cu#L69) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:107](../../pyro/solver/particles.cu#L107) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:122](../../pyro/solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:184](../../pyro/solver/particles.cu#L184) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:193](../../pyro/solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:200](../../pyro/solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:209](../../pyro/solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:217](../../pyro/solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:398](../../pyro/solver/particles.cu#L398) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×23 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1165](../../pyro/solver/particles.cu#L1165) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1619](../../pyro/solver/particles.cu#L1619) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1673](../../pyro/solver/particles.cu#L1673) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:127](../../pyro/solver/pressure.cu#L127) | [`divergence_fetch_and_encode()`](../../pyro/solver/pressure.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:131](../../pyro/solver/pressure.cu#L131) | [`divergence_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:137](../../pyro/solver/pressure.cu#L137) | [`divergence_decode()`](../../pyro/solver/pressure.cu#L135) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:296](../../pyro/solver/pressure.cu#L296) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:96](../../pyro/solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:29](../../pyro/solver/scene_device.cuh#L29) | [`trace_cone_distance()`](../../pyro/solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:35](../../pyro/solver/scene_device.cuh#L35) | [`trace_capsule_distance()`](../../pyro/solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:49](../../pyro/solver/scene_device.cuh#L49) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:62](../../pyro/solver/scene_device.cuh#L62) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:78](../../pyro/solver/scene_device.cuh#L78) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:230](../../pyro/solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:259](../../pyro/solver/scene_device.cuh#L259) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:277](../../pyro/solver/scene_device.cuh#L277) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:309](../../pyro/solver/scene_device.cuh#L309) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:437](../../pyro/solver/scene_device.cuh#L437) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:470](../../pyro/solver/scene_device.cuh#L470) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:19](../../pyro/solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:25](../../pyro/solver/shape.cuh#L25) | [`qconj()`](../../pyro/solver/shape.cuh#L25) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:105](../../pyro/solver/shape.cuh#L105) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:61](../../pyro/solver/vorticles.cu#L61) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:295](../../pyro/solver/vorticles.cu#L295) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| [math.cuh:46](../../pyro/solver/math.cuh#L46) | [`operator+()`](../../pyro/solver/math.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:47](../../pyro/solver/math.cuh#L47) | [`operator+()`](../../pyro/solver/math.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:53](../../pyro/solver/math.cuh#L53) | [`operator-()`](../../pyro/solver/math.cuh#L53) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:54](../../pyro/solver/math.cuh#L54) | [`operator-()`](../../pyro/solver/math.cuh#L54) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:60](../../pyro/solver/math.cuh#L60) | [`operator*()`](../../pyro/solver/math.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:61](../../pyro/solver/math.cuh#L61) | [`operator*()`](../../pyro/solver/math.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:67](../../pyro/solver/math.cuh#L67) | [`operator/()`](../../pyro/solver/math.cuh#L67) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:68](../../pyro/solver/math.cuh#L68) | [`operator/()`](../../pyro/solver/math.cuh#L68) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:139](../../pyro/solver/math.cuh#L139) | [`operator+()`](../../pyro/solver/math.cuh#L139) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:140](../../pyro/solver/math.cuh#L140) | [`operator-()`](../../pyro/solver/math.cuh#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:141](../../pyro/solver/math.cuh#L141) | [`operator-()`](../../pyro/solver/math.cuh#L141) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:142](../../pyro/solver/math.cuh#L142) | [`operator-()`](../../pyro/solver/math.cuh#L142) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:143](../../pyro/solver/math.cuh#L143) | [`operator-()`](../../pyro/solver/math.cuh#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:144](../../pyro/solver/math.cuh#L144) | [`operator*()`](../../pyro/solver/math.cuh#L144) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:145](../../pyro/solver/math.cuh#L145) | [`operator*()`](../../pyro/solver/math.cuh#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:146](../../pyro/solver/math.cuh#L146) | [`operator*()`](../../pyro/solver/math.cuh#L146) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:147](../../pyro/solver/math.cuh#L147) | [`operator*()`](../../pyro/solver/math.cuh#L147) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:210](../../pyro/solver/math.cuh#L210) | [`max()`](../../pyro/solver/math.cuh#L210) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:317](../../pyro/solver/math.cuh#L317) | [`swizzle()`](../../pyro/solver/math.cuh#L316) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_float4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:336](../../pyro/solver/advection.cu#L336) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:375](../../pyro/solver/advection.cu#L375) | [`advect_unpack_ab()`](../../pyro/solver/advection.cu#L367) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:726](../../pyro/solver/advection.cu#L726) | [`advect_resample_voxel_cubic_shared()`](../../pyro/solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:757](../../pyro/solver/advection.cu#L757) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:920](../../pyro/solver/advection.cu#L920) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:155](../../pyro/solver/collision.cu#L155) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:341](../../pyro/solver/collision.cu#L341) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:434](../../pyro/solver/collision.cu#L434) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:438](../../pyro/solver/collision.cu#L438) | [`prepare_collision_decode()`](../../pyro/solver/collision.cu#L436) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:534](../../pyro/solver/collision.cu#L534) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:553](../../pyro/solver/collision.cu#L553) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:581](../../pyro/solver/collision.cu#L581) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:66](../../pyro/solver/diffusion.cu#L66) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:47](../../pyro/solver/forces.cu#L47) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:75](../../pyro/solver/forces.cu#L75) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:93](../../pyro/solver/forces.cu#L93) | [`vorticity_confinement_decode()`](../../pyro/solver/forces.cu#L91) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:230](../../pyro/solver/forces.cu#L230) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:424](../../pyro/solver/forces.cu#L424) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:126](../../pyro/solver/output.cu#L126) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:191](../../pyro/solver/output.cu#L191) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:302](../../pyro/solver/output.cu#L302) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:48](../../pyro/solver/particles.cu#L48) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1000](../../pyro/solver/particles.cu#L1000) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1597](../../pyro/solver/particles.cu#L1597) | [`unpack_particle_injection()`](../../pyro/solver/particles.cu#L1597) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1634](../../pyro/solver/particles.cu#L1634) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:51](../../pyro/solver/pressure.cu#L51) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:141](../../pyro/solver/pressure.cu#L141) | [`divergence_decode4()`](../../pyro/solver/pressure.cu#L139) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:341](../../pyro/solver/pressure.cu#L341) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:179](../../pyro/solver/scene_device.cuh#L179) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:296](../../pyro/solver/scene_device.cuh#L296) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:427](../../pyro/solver/scene_device.cuh#L427) | [`sum_forces()`](../../pyro/solver/scene_device.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:25](../../pyro/solver/shape.cuh#L25) | [`qconj()`](../../pyro/solver/shape.cuh#L25) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:292](../../pyro/solver/vorticles.cu#L292) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:80](../../pyro/solver/math.cuh#L80) | [`operator+()`](../../pyro/solver/math.cuh#L80) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:86](../../pyro/solver/math.cuh#L86) | [`operator-()`](../../pyro/solver/math.cuh#L86) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:87](../../pyro/solver/math.cuh#L87) | [`operator-()`](../../pyro/solver/math.cuh#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:89](../../pyro/solver/math.cuh#L89) | [`operator*()`](../../pyro/solver/math.cuh#L89) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:90](../../pyro/solver/math.cuh#L90) | [`operator*()`](../../pyro/solver/math.cuh#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:100](../../pyro/solver/math.cuh#L100) | [`operator/()`](../../pyro/solver/math.cuh#L100) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:224](../../pyro/solver/math.cuh#L224) | [`clamp()`](../../pyro/solver/math.cuh#L224) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:321](../../pyro/solver/math.cuh#L321) | [`swizzle()`](../../pyro/solver/math.cuh#L320) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_int2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:545](../../pyro/solver/collision.cu#L545) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:111](../../pyro/solver/math.cuh#L111) | [`operator-()`](../../pyro/solver/math.cuh#L111) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:112](../../pyro/solver/math.cuh#L112) | [`operator-()`](../../pyro/solver/math.cuh#L112) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:114](../../pyro/solver/math.cuh#L114) | [`operator*()`](../../pyro/solver/math.cuh#L114) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:115](../../pyro/solver/math.cuh#L115) | [`operator*()`](../../pyro/solver/math.cuh#L115) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:370](../../pyro/solver/math.cuh#L370) | [`swizzle()`](../../pyro/solver/math.cuh#L369) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_int3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:97](../../pyro/solver/advection.cu#L97) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:223](../../pyro/solver/advection.cu#L223) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:801](../../pyro/solver/advection.cu#L801) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:226](../../pyro/solver/collision.cu#L226) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:448](../../pyro/solver/collision.cu#L448) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:546](../../pyro/solver/collision.cu#L546) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:562](../../pyro/solver/collision.cu#L562) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:36](../../pyro/solver/forces.cu#L36) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:56](../../pyro/solver/forces.cu#L56) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:87](../../pyro/solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:102](../../pyro/solver/forces.cu#L102) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:405](../../pyro/solver/forces.cu#L405) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:18](../../pyro/solver/grid_device.cuh#L18) | [`load_clamped()`](../../pyro/solver/grid_device.cuh#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:48](../../pyro/solver/grid_device.cuh#L48) | [`store()`](../../pyro/solver/grid_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:269](../../pyro/solver/output.cu#L269) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:150](../../pyro/solver/pressure.cu#L150) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:243](../../pyro/solver/pressure.cu#L243) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:361](../../pyro/solver/pressure.cu#L361) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:486](../../pyro/solver/pressure.cu#L486) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:647](../../pyro/solver/pressure.cu#L647) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:710](../../pyro/solver/pressure.cu#L710) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:743](../../pyro/solver/pressure.cu#L743) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:780](../../pyro/solver/pressure.cu#L780) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:785](../../pyro/solver/pressure.cu#L785) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:791](../../pyro/solver/pressure.cu#L791) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1025](../../pyro/solver/pressure.cu#L1025) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1036](../../pyro/solver/pressure.cu#L1036) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1255](../../pyro/solver/pressure.cu#L1255) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1263](../../pyro/solver/pressure.cu#L1263) | [`vertex_correction_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1261) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1269](../../pyro/solver/pressure.cu#L1269) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1315](../../pyro/solver/pressure.cu#L1315) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:258](../../pyro/solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:276](../../pyro/solver/scene_device.cuh#L276) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:240](../../pyro/solver/vorticles.cu#L240) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:126](../../pyro/solver/math.cuh#L126) | [`operator+()`](../../pyro/solver/math.cuh#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:127](../../pyro/solver/math.cuh#L127) | [`operator+()`](../../pyro/solver/math.cuh#L127) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:129](../../pyro/solver/math.cuh#L129) | [`operator-()`](../../pyro/solver/math.cuh#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:130](../../pyro/solver/math.cuh#L130) | [`operator-()`](../../pyro/solver/math.cuh#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:132](../../pyro/solver/math.cuh#L132) | [`operator*()`](../../pyro/solver/math.cuh#L132) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:133](../../pyro/solver/math.cuh#L133) | [`operator*()`](../../pyro/solver/math.cuh#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:135](../../pyro/solver/math.cuh#L135) | [`operator/()`](../../pyro/solver/math.cuh#L135) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:137](../../pyro/solver/math.cuh#L137) | [`operator%()`](../../pyro/solver/math.cuh#L137) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:374](../../pyro/solver/math.cuh#L374) | [`swizzle()`](../../pyro/solver/math.cuh#L373) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_uint2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:545](../../pyro/solver/collision.cu#L545) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:149](../../pyro/solver/math.cuh#L149) | [`operator-()`](../../pyro/solver/math.cuh#L149) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:150](../../pyro/solver/math.cuh#L150) | [`operator-()`](../../pyro/solver/math.cuh#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:152](../../pyro/solver/math.cuh#L152) | [`operator*()`](../../pyro/solver/math.cuh#L152) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:153](../../pyro/solver/math.cuh#L153) | [`operator*()`](../../pyro/solver/math.cuh#L153) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:427](../../pyro/solver/math.cuh#L427) | [`swizzle()`](../../pyro/solver/math.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_uint3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:549](../../pyro/solver/collision.cu#L549) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:531](../../pyro/solver/pressure.cu#L531) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:800](../../pyro/solver/pressure.cu#L800) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1039](../../pyro/solver/pressure.cu#L1039) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1293](../../pyro/solver/pressure.cu#L1293) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×54 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1629](../../pyro/solver/pressure.cu#L1629) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1645](../../pyro/solver/pressure.cu#L1645) | [`Pressure::project() / bounds`](../../pyro/solver/pressure.cu#L1643) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:227](../../pyro/solver/scene_device.cuh#L227) | [`force_hash()`](../../pyro/solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:156](../../pyro/solver/math.cuh#L156) | [`operator+()`](../../pyro/solver/math.cuh#L156) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:158](../../pyro/solver/math.cuh#L158) | [`operator-()`](../../pyro/solver/math.cuh#L158) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:159](../../pyro/solver/math.cuh#L159) | [`operator-()`](../../pyro/solver/math.cuh#L159) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:161](../../pyro/solver/math.cuh#L161) | [`operator*()`](../../pyro/solver/math.cuh#L161) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:162](../../pyro/solver/math.cuh#L162) | [`operator*()`](../../pyro/solver/math.cuh#L162) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:164](../../pyro/solver/math.cuh#L164) | [`operator/()`](../../pyro/solver/math.cuh#L164) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:167](../../pyro/solver/math.cuh#L167) | [`operator>>()`](../../pyro/solver/math.cuh#L167) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:431](../../pyro/solver/math.cuh#L431) | [`swizzle()`](../../pyro/solver/math.cuh#L430) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_uint4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:452](../../pyro/solver/collision.cu#L452) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:549](../../pyro/solver/collision.cu#L549) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:258](../../pyro/solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:276](../../pyro/solver/scene_device.cuh#L276) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:17](../../pyro/solver/shape.cuh#L17) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:171](../../pyro/solver/math.cuh#L171) | [`operator+()`](../../pyro/solver/math.cuh#L171) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:173](../../pyro/solver/math.cuh#L173) | [`operator-()`](../../pyro/solver/math.cuh#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:174](../../pyro/solver/math.cuh#L174) | [`operator-()`](../../pyro/solver/math.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:176](../../pyro/solver/math.cuh#L176) | [`operator*()`](../../pyro/solver/math.cuh#L176) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:177](../../pyro/solver/math.cuh#L177) | [`operator*()`](../../pyro/solver/math.cuh#L177) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:435](../../pyro/solver/math.cuh#L435) | [`swizzle()`](../../pyro/solver/math.cuh#L434) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator+`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:109](../../pyro/solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:234](../../pyro/solver/advection.cu#L234) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:741](../../pyro/solver/advection.cu#L741) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:820](../../pyro/solver/advection.cu#L820) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:229](../../pyro/solver/collision.cu#L229) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:430](../../pyro/solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:464](../../pyro/solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:585](../../pyro/solver/collision.cu#L585) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:37](../../pyro/solver/forces.cu#L37) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:105](../../pyro/solver/forces.cu#L105) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×49 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:255](../../pyro/solver/forces.cu#L255) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:413](../../pyro/solver/forces.cu#L413) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid.cu:121](../../pyro/solver/grid.cu#L121) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:279](../../pyro/solver/output.cu#L279) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:49](../../pyro/solver/particles.cu#L49) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:79](../../pyro/solver/particles.cu#L79) | [`catmull_rom_spline()`](../../pyro/solver/particles.cu#L71) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:109](../../pyro/solver/particles.cu#L109) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:162](../../pyro/solver/particles.cu#L162) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:220](../../pyro/solver/particles.cu#L220) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:237](../../pyro/solver/particles.cu#L237) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:253](../../pyro/solver/particles.cu#L253) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:269](../../pyro/solver/particles.cu#L269) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:285](../../pyro/solver/particles.cu#L285) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:301](../../pyro/solver/particles.cu#L301) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:422](../../pyro/solver/particles.cu#L422) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×30 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1187](../../pyro/solver/particles.cu#L1187) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1675](../../pyro/solver/particles.cu#L1675) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:28](../../pyro/solver/pressure.cu#L28) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:153](../../pyro/solver/pressure.cu#L153) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×41 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:246](../../pyro/solver/pressure.cu#L246) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×33 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:364](../../pyro/solver/pressure.cu#L364) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×78 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:489](../../pyro/solver/pressure.cu#L489) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:595](../../pyro/solver/pressure.cu#L595) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×32 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:658](../../pyro/solver/pressure.cu#L658) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×31 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:715](../../pyro/solver/pressure.cu#L715) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×20 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:753](../../pyro/solver/pressure.cu#L753) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:802](../../pyro/solver/pressure.cu#L802) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×96 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1040](../../pyro/solver/pressure.cu#L1040) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×118 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1283](../../pyro/solver/pressure.cu#L1283) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×176 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1574](../../pyro/solver/pressure.cu#L1574) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:95](../../pyro/solver/scene.cu#L95) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:54](../../pyro/solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:71](../../pyro/solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:219](../../pyro/solver/scene_device.cuh#L219) | [`force_hash()`](../../pyro/solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:230](../../pyro/solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:242](../../pyro/solver/scene_device.cuh#L242) | [`simplex_fade()`](../../pyro/solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:248](../../pyro/solver/scene_device.cuh#L248) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:258](../../pyro/solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:276](../../pyro/solver/scene_device.cuh#L276) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:360](../../pyro/solver/scene_device.cuh#L360) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:472](../../pyro/solver/scene_device.cuh#L472) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:480](../../pyro/solver/scene_device.cuh#L480) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:20](../../pyro/solver/shape.cuh#L20) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:203](../../pyro/solver/shape.cuh#L203) | [`signed_distance_tube()`](../../pyro/solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:103](../../pyro/solver/vorticles.cu#L103) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:295](../../pyro/solver/vorticles.cu#L295) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| [math.cuh:46](../../pyro/solver/math.cuh#L46) | [`operator+()`](../../pyro/solver/math.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:47](../../pyro/solver/math.cuh#L47) | [`operator+()`](../../pyro/solver/math.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:49](../../pyro/solver/math.cuh#L49) | [`operator+=()`](../../pyro/solver/math.cuh#L48) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:80](../../pyro/solver/math.cuh#L80) | [`operator+()`](../../pyro/solver/math.cuh#L80) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:82](../../pyro/solver/math.cuh#L82) | [`operator+=()`](../../pyro/solver/math.cuh#L81) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:126](../../pyro/solver/math.cuh#L126) | [`operator+()`](../../pyro/solver/math.cuh#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:127](../../pyro/solver/math.cuh#L127) | [`operator+()`](../../pyro/solver/math.cuh#L127) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:139](../../pyro/solver/math.cuh#L139) | [`operator+()`](../../pyro/solver/math.cuh#L139) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:156](../../pyro/solver/math.cuh#L156) | [`operator+()`](../../pyro/solver/math.cuh#L156) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:171](../../pyro/solver/math.cuh#L171) | [`operator+()`](../../pyro/solver/math.cuh#L171) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:204](../../pyro/solver/math.cuh#L204) | [`mix()`](../../pyro/solver/math.cuh#L204) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:205](../../pyro/solver/math.cuh#L205) | [`mix()`](../../pyro/solver/math.cuh#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:217](../../pyro/solver/math.cuh#L217) | [`mix()`](../../pyro/solver/math.cuh#L217) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:218](../../pyro/solver/math.cuh#L218) | [`mix()`](../../pyro/solver/math.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:229](../../pyro/solver/math.cuh#L229) | [`mix()`](../../pyro/solver/math.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:230](../../pyro/solver/math.cuh#L230) | [`mix()`](../../pyro/solver/math.cuh#L230) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator-`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:43](../../pyro/solver/advection.cu#L43) | [`cubic_weights()`](../../pyro/solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:97](../../pyro/solver/advection.cu#L97) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:223](../../pyro/solver/advection.cu#L223) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:741](../../pyro/solver/advection.cu#L741) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:754](../../pyro/solver/advection.cu#L754) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:851](../../pyro/solver/advection.cu#L851) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:71](../../pyro/solver/collision.cu#L71) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:258](../../pyro/solver/collision.cu#L258) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:412](../../pyro/solver/collision.cu#L412) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:58](../../pyro/solver/forces.cu#L58) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:87](../../pyro/solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:226](../../pyro/solver/forces.cu#L226) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:332](../../pyro/solver/forces.cu#L332) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:425](../../pyro/solver/forces.cu#L425) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:47](../../pyro/solver/output.cu#L47) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:216](../../pyro/solver/output.cu#L216) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:307](../../pyro/solver/output.cu#L307) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:47](../../pyro/solver/particles.cu#L47) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:107](../../pyro/solver/particles.cu#L107) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:122](../../pyro/solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:135](../../pyro/solver/particles.cu#L135) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:145](../../pyro/solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:162](../../pyro/solver/particles.cu#L162) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:180](../../pyro/solver/particles.cu#L180) | [`signed_distance_cone_rounded()`](../../pyro/solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:184](../../pyro/solver/particles.cu#L184) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:193](../../pyro/solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:200](../../pyro/solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:209](../../pyro/solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:217](../../pyro/solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:238](../../pyro/solver/particles.cu#L238) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:254](../../pyro/solver/particles.cu#L254) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:270](../../pyro/solver/particles.cu#L270) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:286](../../pyro/solver/particles.cu#L286) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:302](../../pyro/solver/particles.cu#L302) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:457](../../pyro/solver/particles.cu#L457) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1178](../../pyro/solver/particles.cu#L1178) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:28](../../pyro/solver/pressure.cu#L28) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:340](../../pyro/solver/pressure.cu#L340) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:786](../../pyro/solver/pressure.cu#L786) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1026](../../pyro/solver/pressure.cu#L1026) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1270](../../pyro/solver/pressure.cu#L1270) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1645](../../pyro/solver/pressure.cu#L1645) | [`Pressure::project() / bounds`](../../pyro/solver/pressure.cu#L1643) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:118](../../pyro/solver/scene.cu#L118) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:13](../../pyro/solver/scene_device.cuh#L13) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:27](../../pyro/solver/scene_device.cuh#L27) | [`trace_cone_distance()`](../../pyro/solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:33](../../pyro/solver/scene_device.cuh#L33) | [`trace_capsule_distance()`](../../pyro/solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:43](../../pyro/solver/scene_device.cuh#L43) | [`distance_particle_impacts()`](../../pyro/solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:52](../../pyro/solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:65](../../pyro/solver/scene_device.cuh#L65) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:91](../../pyro/solver/scene_device.cuh#L91) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:231](../../pyro/solver/scene_device.cuh#L231) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:242](../../pyro/solver/scene_device.cuh#L242) | [`simplex_fade()`](../../pyro/solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:248](../../pyro/solver/scene_device.cuh#L248) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:257](../../pyro/solver/scene_device.cuh#L257) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:275](../../pyro/solver/scene_device.cuh#L275) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:364](../../pyro/solver/scene_device.cuh#L364) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:480](../../pyro/solver/scene_device.cuh#L480) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:19](../../pyro/solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:25](../../pyro/solver/shape.cuh#L25) | [`qconj()`](../../pyro/solver/shape.cuh#L25) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:33](../../pyro/solver/shape.cuh#L33) | [`signed_distance_box()`](../../pyro/solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:40](../../pyro/solver/shape.cuh#L40) | [`signed_distance_capped_cone()`](../../pyro/solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:47](../../pyro/solver/shape.cuh#L47) | [`signed_distance_capsule()`](../../pyro/solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:55](../../pyro/solver/shape.cuh#L55) | [`signed_distance_cutsphere()`](../../pyro/solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:58](../../pyro/solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../pyro/solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:101](../../pyro/solver/shape.cuh#L101) | [`signed_distance_rounded_cone()`](../../pyro/solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:166](../../pyro/solver/shape.cuh#L166) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:75](../../pyro/solver/vorticles.cu#L75) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:295](../../pyro/solver/vorticles.cu#L295) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:37](../../pyro/solver/math.cuh#L37) | [`operator-()`](../../pyro/solver/math.cuh#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:38](../../pyro/solver/math.cuh#L38) | [`operator-()`](../../pyro/solver/math.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:53](../../pyro/solver/math.cuh#L53) | [`operator-()`](../../pyro/solver/math.cuh#L53) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:54](../../pyro/solver/math.cuh#L54) | [`operator-()`](../../pyro/solver/math.cuh#L54) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:56](../../pyro/solver/math.cuh#L56) | [`operator-=()`](../../pyro/solver/math.cuh#L55) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:86](../../pyro/solver/math.cuh#L86) | [`operator-()`](../../pyro/solver/math.cuh#L86) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:87](../../pyro/solver/math.cuh#L87) | [`operator-()`](../../pyro/solver/math.cuh#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:111](../../pyro/solver/math.cuh#L111) | [`operator-()`](../../pyro/solver/math.cuh#L111) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:112](../../pyro/solver/math.cuh#L112) | [`operator-()`](../../pyro/solver/math.cuh#L112) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:117](../../pyro/solver/math.cuh#L117) | [`operator-()`](../../pyro/solver/math.cuh#L117) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:118](../../pyro/solver/math.cuh#L118) | [`operator-()`](../../pyro/solver/math.cuh#L118) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:119](../../pyro/solver/math.cuh#L119) | [`operator-()`](../../pyro/solver/math.cuh#L119) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:120](../../pyro/solver/math.cuh#L120) | [`operator-()`](../../pyro/solver/math.cuh#L120) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:129](../../pyro/solver/math.cuh#L129) | [`operator-()`](../../pyro/solver/math.cuh#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:130](../../pyro/solver/math.cuh#L130) | [`operator-()`](../../pyro/solver/math.cuh#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:140](../../pyro/solver/math.cuh#L140) | [`operator-()`](../../pyro/solver/math.cuh#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:141](../../pyro/solver/math.cuh#L141) | [`operator-()`](../../pyro/solver/math.cuh#L141) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:142](../../pyro/solver/math.cuh#L142) | [`operator-()`](../../pyro/solver/math.cuh#L142) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:143](../../pyro/solver/math.cuh#L143) | [`operator-()`](../../pyro/solver/math.cuh#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:149](../../pyro/solver/math.cuh#L149) | [`operator-()`](../../pyro/solver/math.cuh#L149) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:150](../../pyro/solver/math.cuh#L150) | [`operator-()`](../../pyro/solver/math.cuh#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:158](../../pyro/solver/math.cuh#L158) | [`operator-()`](../../pyro/solver/math.cuh#L158) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:159](../../pyro/solver/math.cuh#L159) | [`operator-()`](../../pyro/solver/math.cuh#L159) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:173](../../pyro/solver/math.cuh#L173) | [`operator-()`](../../pyro/solver/math.cuh#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:174](../../pyro/solver/math.cuh#L174) | [`operator-()`](../../pyro/solver/math.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:204](../../pyro/solver/math.cuh#L204) | [`mix()`](../../pyro/solver/math.cuh#L204) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:205](../../pyro/solver/math.cuh#L205) | [`mix()`](../../pyro/solver/math.cuh#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:217](../../pyro/solver/math.cuh#L217) | [`mix()`](../../pyro/solver/math.cuh#L217) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:218](../../pyro/solver/math.cuh#L218) | [`mix()`](../../pyro/solver/math.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:229](../../pyro/solver/math.cuh#L229) | [`mix()`](../../pyro/solver/math.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:230](../../pyro/solver/math.cuh#L230) | [`mix()`](../../pyro/solver/math.cuh#L230) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator*`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:43](../../pyro/solver/advection.cu#L43) | [`cubic_weights()`](../../pyro/solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:96](../../pyro/solver/advection.cu#L96) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:222](../../pyro/solver/advection.cu#L222) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:741](../../pyro/solver/advection.cu#L741) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:754](../../pyro/solver/advection.cu#L754) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:820](../../pyro/solver/advection.cu#L820) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×24 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:69](../../pyro/solver/collision.cu#L69) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:229](../../pyro/solver/collision.cu#L229) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:256](../../pyro/solver/collision.cu#L256) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:430](../../pyro/solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:464](../../pyro/solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:588](../../pyro/solver/collision.cu#L588) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:50](../../pyro/solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:37](../../pyro/solver/forces.cu#L37) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:105](../../pyro/solver/forces.cu#L105) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×28 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:257](../../pyro/solver/forces.cu#L257) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:423](../../pyro/solver/forces.cu#L423) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid.cu:111](../../pyro/solver/grid.cu#L111) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:45](../../pyro/solver/output.cu#L45) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:218](../../pyro/solver/output.cu#L218) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:303](../../pyro/solver/output.cu#L303) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×57 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:15](../../pyro/solver/particles.cu#L15) | [`particle_normalize()`](../../pyro/solver/particles.cu#L15) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:29](../../pyro/solver/particles.cu#L29) | [`particle_hash()`](../../pyro/solver/particles.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:37](../../pyro/solver/particles.cu#L37) | [`particle_noise_hash()`](../../pyro/solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:47](../../pyro/solver/particles.cu#L47) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:78](../../pyro/solver/particles.cu#L78) | [`catmull_rom_spline()`](../../pyro/solver/particles.cu#L71) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:109](../../pyro/solver/particles.cu#L109) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:137](../../pyro/solver/particles.cu#L137) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:162](../../pyro/solver/particles.cu#L162) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:184](../../pyro/solver/particles.cu#L184) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:193](../../pyro/solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:200](../../pyro/solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:209](../../pyro/solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:217](../../pyro/solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:232](../../pyro/solver/particles.cu#L232) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:248](../../pyro/solver/particles.cu#L248) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:264](../../pyro/solver/particles.cu#L264) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:280](../../pyro/solver/particles.cu#L280) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:296](../../pyro/solver/particles.cu#L296) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:407](../../pyro/solver/particles.cu#L407) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×39 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1138](../../pyro/solver/particles.cu#L1138) | [`fib_sphere()`](../../pyro/solver/particles.cu#L1118) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1180](../../pyro/solver/particles.cu#L1180) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×29 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1597](../../pyro/solver/particles.cu#L1597) | [`unpack_particle_injection()`](../../pyro/solver/particles.cu#L1597) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1619](../../pyro/solver/particles.cu#L1619) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1673](../../pyro/solver/particles.cu#L1673) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:49](../../pyro/solver/pressure.cu#L49) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:153](../../pyro/solver/pressure.cu#L153) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:246](../../pyro/solver/pressure.cu#L246) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:364](../../pyro/solver/pressure.cu#L364) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:489](../../pyro/solver/pressure.cu#L489) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:595](../../pyro/solver/pressure.cu#L595) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:658](../../pyro/solver/pressure.cu#L658) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:715](../../pyro/solver/pressure.cu#L715) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:753](../../pyro/solver/pressure.cu#L753) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:802](../../pyro/solver/pressure.cu#L802) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×50 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1040](../../pyro/solver/pressure.cu#L1040) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×48 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1283](../../pyro/solver/pressure.cu#L1283) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×46 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:110](../../pyro/solver/scene.cu#L110) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:66](../../pyro/solver/scene_device.cuh#L66) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:98](../../pyro/solver/scene_device.cuh#L98) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:219](../../pyro/solver/scene_device.cuh#L219) | [`force_hash()`](../../pyro/solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:241](../../pyro/solver/scene_device.cuh#L241) | [`simplex_fade()`](../../pyro/solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:247](../../pyro/solver/scene_device.cuh#L247) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:258](../../pyro/solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:276](../../pyro/solver/scene_device.cuh#L276) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:334](../../pyro/solver/scene_device.cuh#L334) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×22 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:472](../../pyro/solver/scene_device.cuh#L472) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:481](../../pyro/solver/scene_device.cuh#L481) | [`collider_gradient()`](../../pyro/solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:19](../../pyro/solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:49](../../pyro/solver/shape.cuh#L49) | [`signed_distance_capsule()`](../../pyro/solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:124](../../pyro/solver/shape.cuh#L124) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:175](../../pyro/solver/shape.cuh#L175) | [`signed_distance_ellipsoid()`](../../pyro/solver/shape.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:22](../../pyro/solver/vorticles.cu#L22) | [`vorticle_normalize()`](../../pyro/solver/vorticles.cu#L22) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:65](../../pyro/solver/vorticles.cu#L65) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:295](../../pyro/solver/vorticles.cu#L295) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:40](../../pyro/solver/math.cuh#L40) | [`operator*()`](../../pyro/solver/math.cuh#L40) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:41](../../pyro/solver/math.cuh#L41) | [`operator*()`](../../pyro/solver/math.cuh#L41) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:60](../../pyro/solver/math.cuh#L60) | [`operator*()`](../../pyro/solver/math.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:61](../../pyro/solver/math.cuh#L61) | [`operator*()`](../../pyro/solver/math.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:63](../../pyro/solver/math.cuh#L63) | [`operator*=()`](../../pyro/solver/math.cuh#L62) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:89](../../pyro/solver/math.cuh#L89) | [`operator*()`](../../pyro/solver/math.cuh#L89) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:90](../../pyro/solver/math.cuh#L90) | [`operator*()`](../../pyro/solver/math.cuh#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:92](../../pyro/solver/math.cuh#L92) | [`operator*=()`](../../pyro/solver/math.cuh#L91) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:96](../../pyro/solver/math.cuh#L96) | [`operator*=()`](../../pyro/solver/math.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:114](../../pyro/solver/math.cuh#L114) | [`operator*()`](../../pyro/solver/math.cuh#L114) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:115](../../pyro/solver/math.cuh#L115) | [`operator*()`](../../pyro/solver/math.cuh#L115) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:121](../../pyro/solver/math.cuh#L121) | [`operator*()`](../../pyro/solver/math.cuh#L121) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:122](../../pyro/solver/math.cuh#L122) | [`operator*()`](../../pyro/solver/math.cuh#L122) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:123](../../pyro/solver/math.cuh#L123) | [`operator*()`](../../pyro/solver/math.cuh#L123) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:124](../../pyro/solver/math.cuh#L124) | [`operator*()`](../../pyro/solver/math.cuh#L124) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:132](../../pyro/solver/math.cuh#L132) | [`operator*()`](../../pyro/solver/math.cuh#L132) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:133](../../pyro/solver/math.cuh#L133) | [`operator*()`](../../pyro/solver/math.cuh#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:144](../../pyro/solver/math.cuh#L144) | [`operator*()`](../../pyro/solver/math.cuh#L144) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:145](../../pyro/solver/math.cuh#L145) | [`operator*()`](../../pyro/solver/math.cuh#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:146](../../pyro/solver/math.cuh#L146) | [`operator*()`](../../pyro/solver/math.cuh#L146) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:147](../../pyro/solver/math.cuh#L147) | [`operator*()`](../../pyro/solver/math.cuh#L147) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:152](../../pyro/solver/math.cuh#L152) | [`operator*()`](../../pyro/solver/math.cuh#L152) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:153](../../pyro/solver/math.cuh#L153) | [`operator*()`](../../pyro/solver/math.cuh#L153) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:161](../../pyro/solver/math.cuh#L161) | [`operator*()`](../../pyro/solver/math.cuh#L161) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:162](../../pyro/solver/math.cuh#L162) | [`operator*()`](../../pyro/solver/math.cuh#L162) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:176](../../pyro/solver/math.cuh#L176) | [`operator*()`](../../pyro/solver/math.cuh#L176) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:177](../../pyro/solver/math.cuh#L177) | [`operator*()`](../../pyro/solver/math.cuh#L177) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:179](../../pyro/solver/math.cuh#L179) | [`operator*=()`](../../pyro/solver/math.cuh#L178) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:204](../../pyro/solver/math.cuh#L204) | [`mix()`](../../pyro/solver/math.cuh#L204) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:205](../../pyro/solver/math.cuh#L205) | [`mix()`](../../pyro/solver/math.cuh#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:217](../../pyro/solver/math.cuh#L217) | [`mix()`](../../pyro/solver/math.cuh#L217) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:218](../../pyro/solver/math.cuh#L218) | [`mix()`](../../pyro/solver/math.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:229](../../pyro/solver/math.cuh#L229) | [`mix()`](../../pyro/solver/math.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:230](../../pyro/solver/math.cuh#L230) | [`mix()`](../../pyro/solver/math.cuh#L230) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator/`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:852](../../pyro/solver/advection.cu#L852) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:106](../../pyro/solver/collision.cu#L106) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:234](../../pyro/solver/collision.cu#L234) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:293](../../pyro/solver/collision.cu#L293) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:534](../../pyro/solver/collision.cu#L534) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:564](../../pyro/solver/collision.cu#L564) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:47](../../pyro/solver/forces.cu#L47) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:147](../../pyro/solver/forces.cu#L147) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:255](../../pyro/solver/forces.cu#L255) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:409](../../pyro/solver/forces.cu#L409) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid.cu:121](../../pyro/solver/grid.cu#L121) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:82](../../pyro/solver/output.cu#L82) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:213](../../pyro/solver/output.cu#L213) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:279](../../pyro/solver/output.cu#L279) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:943](../../pyro/solver/particles.cu#L943) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1178](../../pyro/solver/particles.cu#L1178) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1616](../../pyro/solver/particles.cu#L1616) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:292](../../pyro/solver/pressure.cu#L292) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:531](../../pyro/solver/pressure.cu#L531) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1574](../../pyro/solver/pressure.cu#L1574) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1629](../../pyro/solver/pressure.cu#L1629) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1645](../../pyro/solver/pressure.cu#L1645) | [`Pressure::project() / bounds`](../../pyro/solver/pressure.cu#L1643) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:96](../../pyro/solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:135](../../pyro/solver/scene_device.cuh#L135) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:253](../../pyro/solver/scene_device.cuh#L253) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:271](../../pyro/solver/scene_device.cuh#L271) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:374](../../pyro/solver/scene_device.cuh#L374) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:471](../../pyro/solver/scene_device.cuh#L471) | [`collider_velocity()`](../../pyro/solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:124](../../pyro/solver/shape.cuh#L124) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:19](../../pyro/solver/vorticles.cu#L19) | [`vorticle_hash()`](../../pyro/solver/vorticles.cu#L10) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:196](../../pyro/solver/vorticles.cu#L196) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:335](../../pyro/solver/vorticles.cu#L335) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:43](../../pyro/solver/math.cuh#L43) | [`operator/()`](../../pyro/solver/math.cuh#L43) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:67](../../pyro/solver/math.cuh#L67) | [`operator/()`](../../pyro/solver/math.cuh#L67) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:68](../../pyro/solver/math.cuh#L68) | [`operator/()`](../../pyro/solver/math.cuh#L68) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:70](../../pyro/solver/math.cuh#L70) | [`operator/=()`](../../pyro/solver/math.cuh#L69) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:74](../../pyro/solver/math.cuh#L74) | [`operator/=()`](../../pyro/solver/math.cuh#L73) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:100](../../pyro/solver/math.cuh#L100) | [`operator/()`](../../pyro/solver/math.cuh#L100) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:102](../../pyro/solver/math.cuh#L102) | [`operator/=()`](../../pyro/solver/math.cuh#L101) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:135](../../pyro/solver/math.cuh#L135) | [`operator/()`](../../pyro/solver/math.cuh#L135) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:164](../../pyro/solver/math.cuh#L164) | [`operator/()`](../../pyro/solver/math.cuh#L164) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:251](../../pyro/solver/math.cuh#L251) | [`unpack_unorm()`](../../pyro/solver/math.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator+=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:369](../../pyro/solver/collision.cu#L369) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:411](../../pyro/solver/collision.cu#L411) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:430](../../pyro/solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../pyro/solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:495](../../pyro/solver/collision.cu#L495) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:588](../../pyro/solver/collision.cu#L588) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:66](../../pyro/solver/diffusion.cu#L66) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:39](../../pyro/solver/forces.cu#L39) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:280](../../pyro/solver/forces.cu#L280) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:331](../../pyro/solver/forces.cu#L331) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:456](../../pyro/solver/forces.cu#L456) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:198](../../pyro/solver/output.cu#L198) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:310](../../pyro/solver/output.cu#L310) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×34 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:637](../../pyro/solver/particles.cu#L637) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1190](../../pyro/solver/particles.cu#L1190) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1691](../../pyro/solver/particles.cu#L1691) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:55](../../pyro/solver/scene_device.cuh#L55) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:72](../../pyro/solver/scene_device.cuh#L72) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:352](../../pyro/solver/scene_device.cuh#L352) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:428](../../pyro/solver/scene_device.cuh#L428) | [`sum_forces()`](../../pyro/solver/scene_device.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:444](../../pyro/solver/scene_device.cuh#L444) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:335](../../pyro/solver/vorticles.cu#L335) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator-=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:61](../../pyro/solver/collision.cu#L61) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:248](../../pyro/solver/collision.cu#L248) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:406](../../pyro/solver/collision.cu#L406) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:326](../../pyro/solver/forces.cu#L326) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:37](../../pyro/solver/output.cu#L37) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:244](../../pyro/solver/particles.cu#L244) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:260](../../pyro/solver/particles.cu#L260) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:276](../../pyro/solver/particles.cu#L276) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:292](../../pyro/solver/particles.cu#L292) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:308](../../pyro/solver/particles.cu#L308) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:406](../../pyro/solver/particles.cu#L406) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1442](../../pyro/solver/particles.cu#L1442) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:81](../../pyro/solver/scene_device.cuh#L81) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:314](../../pyro/solver/scene_device.cuh#L314) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:119](../../pyro/solver/shape.cuh#L119) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `operator*=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:94](../../pyro/solver/collision.cu#L94) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:281](../../pyro/solver/collision.cu#L281) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:410](../../pyro/solver/collision.cu#L410) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:189](../../pyro/solver/forces.cu#L189) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:330](../../pyro/solver/forces.cu#L330) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:455](../../pyro/solver/forces.cu#L455) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:70](../../pyro/solver/output.cu#L70) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:278](../../pyro/solver/output.cu#L278) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:123](../../pyro/solver/scene_device.cuh#L123) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:413](../../pyro/solver/scene_device.cuh#L413) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:12](../../pyro/solver/shape.cuh#L12) | [`hash_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:111](../../pyro/solver/vorticles.cu#L111) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `operator/=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:62](../../pyro/solver/collision.cu#L62) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:249](../../pyro/solver/collision.cu#L249) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:407](../../pyro/solver/collision.cu#L407) | [`prepare_collision_get_collider_velocity()`](../../pyro/solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:533](../../pyro/solver/collision.cu#L533) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:590](../../pyro/solver/collision.cu#L590) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:327](../../pyro/solver/forces.cu#L327) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:38](../../pyro/solver/output.cu#L38) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:354](../../pyro/solver/output.cu#L354) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:82](../../pyro/solver/scene_device.cuh#L82) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:315](../../pyro/solver/scene_device.cuh#L315) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:120](../../pyro/solver/shape.cuh#L120) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:203](../../pyro/solver/vorticles.cu#L203) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `xy()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:913](../../pyro/solver/advection.cu#L913) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:37](../../pyro/solver/shape.cuh#L37) | [`signed_distance_capped_cone()`](../../pyro/solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:187](../../pyro/solver/shape.cuh#L187) | [`signed_distance_spiral()`](../../pyro/solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `xw()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:773](../../pyro/solver/advection.cu#L773) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:948](../../pyro/solver/advection.cu#L948) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `xyz()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:109](../../pyro/solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:819](../../pyro/solver/advection.cu#L819) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×13 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:242](../../pyro/solver/vorticles.cu#L242) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:293](../../pyro/solver/vorticles.cu#L293) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `yz()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:778](../../pyro/solver/advection.cu#L778) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:947](../../pyro/solver/advection.cu#L947) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `zxyw()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:954](../../pyro/solver/advection.cu#L954) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator%`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:231](../../pyro/solver/collision.cu#L231) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:532](../../pyro/solver/pressure.cu#L532) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:137](../../pyro/solver/math.cuh#L137) | [`operator%()`](../../pyro/solver/math.cuh#L137) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator&`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:259](../../pyro/solver/scene_device.cuh#L259) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:277](../../pyro/solver/scene_device.cuh#L277) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `operator>>`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:227](../../pyro/solver/scene_device.cuh#L227) | [`force_hash()`](../../pyro/solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:167](../../pyro/solver/math.cuh#L167) | [`operator>>()`](../../pyro/solver/math.cuh#L167) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `min()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:210](../../pyro/solver/advection.cu#L210) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:607](../../pyro/solver/advection.cu#L607) | [`advect_resample_velocity_cubic_shared()`](../../pyro/solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:742](../../pyro/solver/advection.cu#L742) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:205](../../pyro/solver/collision.cu#L205) | [`workgroup_collision_min_dist_to_colliders()`](../../pyro/solver/collision.cu#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:188](../../pyro/solver/forces.cu#L188) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:387](../../pyro/solver/forces.cu#L387) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:459](../../pyro/solver/forces.cu#L459) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:558](../../pyro/solver/output.cu#L558) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:124](../../pyro/solver/particles.cu#L124) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:146](../../pyro/solver/particles.cu#L146) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:161](../../pyro/solver/particles.cu#L161) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1174](../../pyro/solver/particles.cu#L1174) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:28](../../pyro/solver/pressure.cu#L28) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:470](../../pyro/solver/pressure.cu#L470) | [`prolongate_fetch_and_encode()`](../../pyro/solver/pressure.cu#L462) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:24](../../pyro/solver/scene_device.cuh#L24) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:30](../../pyro/solver/scene_device.cuh#L30) | [`trace_cone_distance()`](../../pyro/solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:36](../../pyro/solver/scene_device.cuh#L36) | [`trace_capsule_distance()`](../../pyro/solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:43](../../pyro/solver/scene_device.cuh#L43) | [`distance_particle_impacts()`](../../pyro/solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:56](../../pyro/solver/scene_device.cuh#L56) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:73](../../pyro/solver/scene_device.cuh#L73) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:236](../../pyro/solver/scene_device.cuh#L236) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:34](../../pyro/solver/shape.cuh#L34) | [`signed_distance_box()`](../../pyro/solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:39](../../pyro/solver/shape.cuh#L39) | [`signed_distance_capped_cone()`](../../pyro/solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:59](../../pyro/solver/shape.cuh#L59) | [`signed_distance_cylinder()`](../../pyro/solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:64](../../pyro/solver/shape.cuh#L64) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:122](../../pyro/solver/shape.cuh#L122) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:189](../../pyro/solver/shape.cuh#L189) | [`signed_distance_spiral()`](../../pyro/solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:326](../../pyro/solver/vorticles.cu#L326) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:187](../../pyro/solver/math.cuh#L187) | [`clamp()`](../../pyro/solver/math.cuh#L187) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:196](../../pyro/solver/math.cuh#L196) | [`min()`](../../pyro/solver/math.cuh#L196) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:199](../../pyro/solver/math.cuh#L199) | [`clamp()`](../../pyro/solver/math.cuh#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:208](../../pyro/solver/math.cuh#L208) | [`min()`](../../pyro/solver/math.cuh#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:211](../../pyro/solver/math.cuh#L211) | [`clamp()`](../../pyro/solver/math.cuh#L211) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:221](../../pyro/solver/math.cuh#L221) | [`min()`](../../pyro/solver/math.cuh#L221) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:223](../../pyro/solver/math.cuh#L223) | [`clamp()`](../../pyro/solver/math.cuh#L223) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:233](../../pyro/solver/math.cuh#L233) | [`min()`](../../pyro/solver/math.cuh#L233) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:235](../../pyro/solver/math.cuh#L235) | [`clamp()`](../../pyro/solver/math.cuh#L235) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `max()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:209](../../pyro/solver/advection.cu#L209) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:335](../../pyro/solver/advection.cu#L335) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:489](../../pyro/solver/advection.cu#L489) | [`advect_resample_smoke_flames_cubic_shared()`](../../pyro/solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:606](../../pyro/solver/advection.cu#L606) | [`advect_resample_velocity_cubic_shared()`](../../pyro/solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:725](../../pyro/solver/advection.cu#L725) | [`advect_resample_voxel_cubic_shared()`](../../pyro/solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:742](../../pyro/solver/advection.cu#L742) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:91](../../pyro/solver/collision.cu#L91) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:278](../../pyro/solver/collision.cu#L278) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:590](../../pyro/solver/collision.cu#L590) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:345](../../pyro/solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:518](../../pyro/solver/forces.cu#L518) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:67](../../pyro/solver/output.cu#L67) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:311](../../pyro/solver/output.cu#L311) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×43 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:124](../../pyro/solver/particles.cu#L124) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:146](../../pyro/solver/particles.cu#L146) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:185](../../pyro/solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:201](../../pyro/solver/particles.cu#L201) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:210](../../pyro/solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../pyro/solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:218](../../pyro/solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../pyro/solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1150](../../pyro/solver/particles.cu#L1150) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1597](../../pyro/solver/particles.cu#L1597) | [`unpack_particle_injection()`](../../pyro/solver/particles.cu#L1597) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1646](../../pyro/solver/particles.cu#L1646) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1692](../../pyro/solver/particles.cu#L1692) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:28](../../pyro/solver/pressure.cu#L28) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:469](../../pyro/solver/pressure.cu#L469) | [`prolongate_fetch_and_encode()`](../../pyro/solver/pressure.cu#L462) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:563](../../pyro/solver/pressure.cu#L563) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:581](../../pyro/solver/pressure.cu#L581) | [`corner_sor_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L572) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:840](../../pyro/solver/pressure.cu#L840) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:17](../../pyro/solver/scene_device.cuh#L17) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:30](../../pyro/solver/scene_device.cuh#L30) | [`trace_cone_distance()`](../../pyro/solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:36](../../pyro/solver/scene_device.cuh#L36) | [`trace_capsule_distance()`](../../pyro/solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:120](../../pyro/solver/scene_device.cuh#L120) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:236](../../pyro/solver/scene_device.cuh#L236) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:308](../../pyro/solver/scene_device.cuh#L308) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:34](../../pyro/solver/shape.cuh#L34) | [`signed_distance_box()`](../../pyro/solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:54](../../pyro/solver/shape.cuh#L54) | [`signed_distance_cutsphere()`](../../pyro/solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:59](../../pyro/solver/shape.cuh#L59) | [`signed_distance_cylinder()`](../../pyro/solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:69](../../pyro/solver/shape.cuh#L69) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:144](../../pyro/solver/shape.cuh#L144) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:205](../../pyro/solver/shape.cuh#L205) | [`signed_distance_tube()`](../../pyro/solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:241](../../pyro/solver/vorticles.cu#L241) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:187](../../pyro/solver/math.cuh#L187) | [`clamp()`](../../pyro/solver/math.cuh#L187) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:197](../../pyro/solver/math.cuh#L197) | [`max()`](../../pyro/solver/math.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:198](../../pyro/solver/math.cuh#L198) | [`max()`](../../pyro/solver/math.cuh#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:199](../../pyro/solver/math.cuh#L199) | [`clamp()`](../../pyro/solver/math.cuh#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:209](../../pyro/solver/math.cuh#L209) | [`max()`](../../pyro/solver/math.cuh#L209) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:210](../../pyro/solver/math.cuh#L210) | [`max()`](../../pyro/solver/math.cuh#L210) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:211](../../pyro/solver/math.cuh#L211) | [`clamp()`](../../pyro/solver/math.cuh#L211) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:222](../../pyro/solver/math.cuh#L222) | [`max()`](../../pyro/solver/math.cuh#L222) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:223](../../pyro/solver/math.cuh#L223) | [`clamp()`](../../pyro/solver/math.cuh#L223) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:234](../../pyro/solver/math.cuh#L234) | [`max()`](../../pyro/solver/math.cuh#L234) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:235](../../pyro/solver/math.cuh#L235) | [`clamp()`](../../pyro/solver/math.cuh#L235) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:261](../../pyro/solver/math.cuh#L261) | [`max()`](../../pyro/solver/math.cuh#L261) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `clamp()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:211](../../pyro/solver/advection.cu#L211) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:336](../../pyro/solver/advection.cu#L336) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:490](../../pyro/solver/advection.cu#L490) | [`advect_resample_smoke_flames_cubic_shared()`](../../pyro/solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:608](../../pyro/solver/advection.cu#L608) | [`advect_resample_velocity_cubic_shared()`](../../pyro/solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:726](../../pyro/solver/advection.cu#L726) | [`advect_resample_voxel_cubic_shared()`](../../pyro/solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:87](../../pyro/solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:360](../../pyro/solver/forces.cu#L360) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:520](../../pyro/solver/forces.cu#L520) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:168](../../pyro/solver/output.cu#L168) | [`mask_linearstep()`](../../pyro/solver/output.cu#L168) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:192](../../pyro/solver/output.cu#L192) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:432](../../pyro/solver/output.cu#L432) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:136](../../pyro/solver/particles.cu#L136) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:162](../../pyro/solver/particles.cu#L162) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:186](../../pyro/solver/particles.cu#L186) | [`get_spawned_pos_rounded_box()`](../../pyro/solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:202](../../pyro/solver/particles.cu#L202) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:977](../../pyro/solver/particles.cu#L977) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1262](../../pyro/solver/particles.cu#L1262) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1594](../../pyro/solver/particles.cu#L1594) | [`pack_particle_injection()`](../../pyro/solver/particles.cu#L1589) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1613](../../pyro/solver/particles.cu#L1613) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:20](../../pyro/solver/scene_device.cuh#L20) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:53](../../pyro/solver/scene_device.cuh#L53) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:67](../../pyro/solver/scene_device.cuh#L67) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:241](../../pyro/solver/scene_device.cuh#L241) | [`simplex_fade()`](../../pyro/solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:247](../../pyro/solver/scene_device.cuh#L247) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:411](../../pyro/solver/scene_device.cuh#L411) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:48](../../pyro/solver/shape.cuh#L48) | [`signed_distance_capsule()`](../../pyro/solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:325](../../pyro/solver/vorticles.cu#L325) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:192](../../pyro/solver/math.cuh#L192) | [`smoothstep()`](../../pyro/solver/math.cuh#L191) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:224](../../pyro/solver/math.cuh#L224) | [`clamp()`](../../pyro/solver/math.cuh#L224) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `fract()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:98](../../pyro/solver/advection.cu#L98) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:224](../../pyro/solver/advection.cu#L224) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:891](../../pyro/solver/advection.cu#L891) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:255](../../pyro/solver/forces.cu#L255) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:314](../../pyro/solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:37](../../pyro/solver/particles.cu#L37) | [`particle_noise_hash()`](../../pyro/solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:46](../../pyro/solver/particles.cu#L46) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:873](../../pyro/solver/particles.cu#L873) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1152](../../pyro/solver/particles.cu#L1152) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:333](../../pyro/solver/scene_device.cuh#L333) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:18](../../pyro/solver/shape.cuh#L18) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:183](../../pyro/solver/shape.cuh#L183) | [`signed_distance_spiral()`](../../pyro/solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:213](../../pyro/solver/math.cuh#L213) | [`fract()`](../../pyro/solver/math.cuh#L213) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:226](../../pyro/solver/math.cuh#L226) | [`fract()`](../../pyro/solver/math.cuh#L226) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `mix()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:590](../../pyro/solver/collision.cu#L590) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:260](../../pyro/solver/forces.cu#L260) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:347](../../pyro/solver/forces.cu#L347) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:478](../../pyro/solver/forces.cu#L478) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:252](../../pyro/solver/output.cu#L252) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:313](../../pyro/solver/output.cu#L313) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:108](../../pyro/solver/particles.cu#L108) | [`clump_hash()`](../../pyro/solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:392](../../pyro/solver/particles.cu#L392) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1447](../../pyro/solver/particles.cu#L1447) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1616](../../pyro/solver/particles.cu#L1616) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1697](../../pyro/solver/particles.cu#L1697) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:646](../../pyro/solver/pressure.cu#L646) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:709](../../pyro/solver/pressure.cu#L709) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:742](../../pyro/solver/pressure.cu#L742) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:779](../../pyro/solver/pressure.cu#L779) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1408](../../pyro/solver/pressure.cu#L1408) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:336](../../pyro/solver/scene_device.cuh#L336) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:20](../../pyro/solver/shape.cuh#L20) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:90](../../pyro/solver/shape.cuh#L90) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:70](../../pyro/solver/vorticles.cu#L70) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `step()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:314](../../pyro/solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:369](../../pyro/solver/forces.cu#L369) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:233](../../pyro/solver/scene_device.cuh#L233) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:198](../../pyro/solver/shape.cuh#L198) | [`signed_distance_tube()`](../../pyro/solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `smoothstep()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:743](../../pyro/solver/advection.cu#L743) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:313](../../pyro/solver/forces.cu#L313) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:544](../../pyro/solver/forces.cu#L544) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:88](../../pyro/solver/shape.cuh#L88) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `abs()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:741](../../pyro/solver/advection.cu#L741) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:64](../../pyro/solver/diffusion.cu#L64) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:503](../../pyro/solver/forces.cu#L503) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:123](../../pyro/solver/particles.cu#L123) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:145](../../pyro/solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:161](../../pyro/solver/particles.cu#L161) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:391](../../pyro/solver/particles.cu#L391) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1244](../../pyro/solver/particles.cu#L1244) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1617](../../pyro/solver/particles.cu#L1617) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:18](../../pyro/solver/scene_device.cuh#L18) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:388](../../pyro/solver/scene_device.cuh#L388) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:33](../../pyro/solver/shape.cuh#L33) | [`signed_distance_box()`](../../pyro/solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:58](../../pyro/solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../pyro/solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:69](../../pyro/solver/shape.cuh#L69) | [`signed_distance_distance_op_blend()`](../../pyro/solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:111](../../pyro/solver/shape.cuh#L111) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:80](../../pyro/solver/vorticles.cu#L80) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:325](../../pyro/solver/vorticles.cu#L325) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:201](../../pyro/solver/math.cuh#L201) | [`abs()`](../../pyro/solver/math.cuh#L201) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:214](../../pyro/solver/math.cuh#L214) | [`abs()`](../../pyro/solver/math.cuh#L214) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `floor()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:97](../../pyro/solver/advection.cu#L97) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:223](../../pyro/solver/advection.cu#L223) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:870](../../pyro/solver/advection.cu#L870) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:256](../../pyro/solver/forces.cu#L256) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:215](../../pyro/solver/output.cu#L215) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:46](../../pyro/solver/particles.cu#L46) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:567](../../pyro/solver/pressure.cu#L567) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1013](../../pyro/solver/pressure.cu#L1013) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1256](../../pyro/solver/pressure.cu#L1256) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:230](../../pyro/solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:258](../../pyro/solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:276](../../pyro/solver/scene_device.cuh#L276) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:332](../../pyro/solver/scene_device.cuh#L332) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:17](../../pyro/solver/shape.cuh#L17) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `dot()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:36](../../pyro/solver/particles.cu#L36) | [`particle_noise_hash()`](../../pyro/solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:136](../../pyro/solver/particles.cu#L136) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:162](../../pyro/solver/particles.cu#L162) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:178](../../pyro/solver/particles.cu#L178) | [`signed_distance_cone_rounded()`](../../pyro/solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:922](../../pyro/solver/particles.cu#L922) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1222](../../pyro/solver/particles.cu#L1222) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:13](../../pyro/solver/scene_device.cuh#L13) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:67](../../pyro/solver/scene_device.cuh#L67) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:230](../../pyro/solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:240](../../pyro/solver/scene_device.cuh#L240) | [`simplex_fade()`](../../pyro/solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:246](../../pyro/solver/scene_device.cuh#L246) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:262](../../pyro/solver/scene_device.cuh#L262) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:280](../../pyro/solver/scene_device.cuh#L280) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:381](../../pyro/solver/scene_device.cuh#L381) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:37](../../pyro/solver/shape.cuh#L37) | [`signed_distance_capped_cone()`](../../pyro/solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:48](../../pyro/solver/shape.cuh#L48) | [`signed_distance_capsule()`](../../pyro/solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:99](../../pyro/solver/shape.cuh#L99) | [`signed_distance_rounded_cone()`](../../pyro/solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:176](../../pyro/solver/shape.cuh#L176) | [`signed_distance_ellipsoid()`](../../pyro/solver/shape.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:187](../../pyro/solver/shape.cuh#L187) | [`signed_distance_spiral()`](../../pyro/solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:21](../../pyro/solver/vorticles.cu#L21) | [`vorticle_length()`](../../pyro/solver/vorticles.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:22](../../pyro/solver/vorticles.cu#L22) | [`vorticle_normalize()`](../../pyro/solver/vorticles.cu#L22) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:203](../../pyro/solver/math.cuh#L203) | [`length()`](../../pyro/solver/math.cuh#L203) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:216](../../pyro/solver/math.cuh#L216) | [`length()`](../../pyro/solver/math.cuh#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:467](../../pyro/solver/math.cuh#L467) | [`operator*()`](../../pyro/solver/math.cuh#L467) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:476](../../pyro/solver/math.cuh#L476) | [`operator*()`](../../pyro/solver/math.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:485](../../pyro/solver/math.cuh#L485) | [`operator*()`](../../pyro/solver/math.cuh#L485) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `length()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:742](../../pyro/solver/advection.cu#L742) | [`advect_boundary_damping()`](../../pyro/solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:106](../../pyro/solver/collision.cu#L106) | [`workgroup_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:293](../../pyro/solver/collision.cu#L293) | [`prepare_collision_signed_distance_distance_op()`](../../pyro/solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:89](../../pyro/solver/forces.cu#L89) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:149](../../pyro/solver/forces.cu#L149) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:444](../../pyro/solver/forces.cu#L444) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:82](../../pyro/solver/output.cu#L82) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:468](../../pyro/solver/output.cu#L468) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:124](../../pyro/solver/particles.cu#L124) | [`signed_distance_rounded_box()`](../../pyro/solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:138](../../pyro/solver/particles.cu#L138) | [`signed_distance_capsule_particles()`](../../pyro/solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:145](../../pyro/solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:158](../../pyro/solver/particles.cu#L158) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:175](../../pyro/solver/particles.cu#L175) | [`signed_distance_cone_rounded()`](../../pyro/solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:903](../../pyro/solver/particles.cu#L903) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1183](../../pyro/solver/particles.cu#L1183) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1612](../../pyro/solver/particles.cu#L1612) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:118](../../pyro/solver/scene.cu#L118) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:43](../../pyro/solver/scene_device.cuh#L43) | [`distance_particle_impacts()`](../../pyro/solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:52](../../pyro/solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../pyro/solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:69](../../pyro/solver/scene_device.cuh#L69) | [`distance_particle_capsules_with_velocity()`](../../pyro/solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:135](../../pyro/solver/scene_device.cuh#L135) | [`evaluate_shape_distance()`](../../pyro/solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:373](../../pyro/solver/scene_device.cuh#L373) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:34](../../pyro/solver/shape.cuh#L34) | [`signed_distance_box()`](../../pyro/solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:49](../../pyro/solver/shape.cuh#L49) | [`signed_distance_capsule()`](../../pyro/solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:53](../../pyro/solver/shape.cuh#L53) | [`signed_distance_cutsphere()`](../../pyro/solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:58](../../pyro/solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../pyro/solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:94](../../pyro/solver/shape.cuh#L94) | [`signed_distance_sphere()`](../../pyro/solver/shape.cuh#L94) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:96](../../pyro/solver/shape.cuh#L96) | [`signed_distance_rounded_cone()`](../../pyro/solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:124](../../pyro/solver/shape.cuh#L124) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:194](../../pyro/solver/shape.cuh#L194) | [`signed_distance_torus()`](../../pyro/solver/shape.cuh#L193) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `greater_equal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:946](../../pyro/solver/advection.cu#L946) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:228](../../pyro/solver/collision.cu#L228) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:35](../../pyro/solver/pressure.cu#L35) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:647](../../pyro/solver/pressure.cu#L647) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:710](../../pyro/solver/pressure.cu#L710) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:743](../../pyro/solver/pressure.cu#L743) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:780](../../pyro/solver/pressure.cu#L780) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:786](../../pyro/solver/pressure.cu#L786) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1026](../../pyro/solver/pressure.cu#L1026) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1254](../../pyro/solver/pressure.cu#L1254) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1262](../../pyro/solver/pressure.cu#L1262) | [`vertex_correction_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1261) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1270](../../pyro/solver/pressure.cu#L1270) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1554](../../pyro/solver/pressure.cu#L1554) | [`copy_pressure()`](../../pyro/solver/pressure.cu#L1552) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1559](../../pyro/solver/pressure.cu#L1559) | [`accumulate_pressure()`](../../pyro/solver/pressure.cu#L1557) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `any()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:946](../../pyro/solver/advection.cu#L946) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:228](../../pyro/solver/collision.cu#L228) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:74](../../pyro/solver/forces.cu#L74) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:914](../../pyro/solver/particles.cu#L914) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:35](../../pyro/solver/pressure.cu#L35) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:218](../../pyro/solver/pressure.cu#L218) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:452](../../pyro/solver/pressure.cu#L452) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:524](../../pyro/solver/pressure.cu#L524) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:647](../../pyro/solver/pressure.cu#L647) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:710](../../pyro/solver/pressure.cu#L710) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:743](../../pyro/solver/pressure.cu#L743) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:780](../../pyro/solver/pressure.cu#L780) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:786](../../pyro/solver/pressure.cu#L786) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1026](../../pyro/solver/pressure.cu#L1026) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1151](../../pyro/solver/pressure.cu#L1151) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1254](../../pyro/solver/pressure.cu#L1254) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1262](../../pyro/solver/pressure.cu#L1262) | [`vertex_correction_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1261) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1270](../../pyro/solver/pressure.cu#L1270) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1409](../../pyro/solver/pressure.cu#L1409) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1554](../../pyro/solver/pressure.cu#L1554) | [`copy_pressure()`](../../pyro/solver/pressure.cu#L1552) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1559](../../pyro/solver/pressure.cu#L1559) | [`accumulate_pressure()`](../../pyro/solver/pressure.cu#L1557) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `exp()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:50](../../pyro/solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:368](../../pyro/solver/forces.cu#L368) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `equal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:74](../../pyro/solver/forces.cu#L74) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:218](../../pyro/solver/pressure.cu#L218) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:452](../../pyro/solver/pressure.cu#L452) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:524](../../pyro/solver/pressure.cu#L524) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1151](../../pyro/solver/pressure.cu#L1151) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1409](../../pyro/solver/pressure.cu#L1409) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `less_equal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:647](../../pyro/solver/pressure.cu#L647) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:710](../../pyro/solver/pressure.cu#L710) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:743](../../pyro/solver/pressure.cu#L743) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:780](../../pyro/solver/pressure.cu#L780) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `greater()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:226](../../pyro/solver/forces.cu#L226) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `less()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:946](../../pyro/solver/advection.cu#L946) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:226](../../pyro/solver/forces.cu#L226) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `all()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:226](../../pyro/solver/forces.cu#L226) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `cross()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:191](../../pyro/solver/forces.cu#L191) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:904](../../pyro/solver/particles.cu#L904) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:385](../../pyro/solver/scene_device.cuh#L385) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `pack_half()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:913](../../pyro/solver/advection.cu#L913) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:370](../../pyro/solver/collision.cu#L370) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:414](../../pyro/solver/collision.cu#L414) | [`prepare_collision_encode()`](../../pyro/solver/collision.cu#L414) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:40](../../pyro/solver/diffusion.cu#L40) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:89](../../pyro/solver/forces.cu#L89) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:973](../../pyro/solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1152](../../pyro/solver/particles.cu#L1152) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:128](../../pyro/solver/pressure.cu#L128) | [`divergence_fetch_and_encode()`](../../pyro/solver/pressure.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:133](../../pyro/solver/pressure.cu#L133) | [`divergence_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:559](../../pyro/solver/pressure.cu#L559) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1014](../../pyro/solver/pressure.cu#L1014) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1257](../../pyro/solver/pressure.cu#L1257) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:445](../../pyro/solver/scene_device.cuh#L445) | [`collider_closest()`](../../pyro/solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `unpack_half()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:354](../../pyro/solver/advection.cu#L354) | [`advect_unpack_b()`](../../pyro/solver/advection.cu#L348) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:363](../../pyro/solver/advection.cu#L363) | [`advect_unpack_ab3()`](../../pyro/solver/advection.cu#L357) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:373](../../pyro/solver/advection.cu#L373) | [`advect_unpack_ab()`](../../pyro/solver/advection.cu#L367) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:373](../../pyro/solver/collision.cu#L373) | [`prepare_collision_get_collider_mask_closest()`](../../pyro/solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:438](../../pyro/solver/collision.cu#L438) | [`prepare_collision_decode()`](../../pyro/solver/collision.cu#L436) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:66](../../pyro/solver/diffusion.cu#L66) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:93](../../pyro/solver/forces.cu#L93) | [`vorticity_confinement_decode()`](../../pyro/solver/forces.cu#L91) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:973](../../pyro/solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1150](../../pyro/solver/particles.cu#L1150) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1628](../../pyro/solver/particles.cu#L1628) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1599) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:137](../../pyro/solver/pressure.cu#L137) | [`divergence_decode()`](../../pyro/solver/pressure.cu#L135) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:141](../../pyro/solver/pressure.cu#L141) | [`divergence_decode4()`](../../pyro/solver/pressure.cu#L139) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:570](../../pyro/solver/pressure.cu#L570) | [`corner_sor_decode()`](../../pyro/solver/pressure.cu#L570) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1016](../../pyro/solver/pressure.cu#L1016) | [`corner_residual_decode()`](../../pyro/solver/pressure.cu#L1016) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1259](../../pyro/solver/pressure.cu#L1259) | [`vertex_correction_decode()`](../../pyro/solver/pressure.cu#L1259) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:301](../../pyro/solver/scene_device.cuh#L301) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `unpack_unorm()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:567](../../pyro/solver/pressure.cu#L567) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1013](../../pyro/solver/pressure.cu#L1013) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1256](../../pyro/solver/pressure.cu#L1256) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `extract_bits()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:812](../../pyro/solver/pressure.cu#L812) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×70 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1319](../../pyro/solver/pressure.cu#L1319) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `sqrt()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:16](../../pyro/solver/scene_device.cuh#L16) | [`distance_capped_cone_segment()`](../../pyro/solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:390](../../pyro/solver/scene_device.cuh#L390) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:52](../../pyro/solver/shape.cuh#L52) | [`signed_distance_cutsphere()`](../../pyro/solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:98](../../pyro/solver/shape.cuh#L98) | [`signed_distance_rounded_cone()`](../../pyro/solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_int4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:17](../../pyro/solver/shape.cuh#L17) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:378](../../pyro/solver/math.cuh#L378) | [`swizzle()`](../../pyro/solver/math.cuh#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `component()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:208](../../pyro/node/schema.cu#L208) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:33](../../pyro/solver/diffusion.cu#L33) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:80](../../pyro/solver/diffusion.cu#L80) | [`Diffusion::prepare()`](../../pyro/solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:503](../../pyro/solver/forces.cu#L503) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×28 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:232](../../pyro/solver/output.cu#L232) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:479](../../pyro/solver/output.cu#L479) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:58](../../pyro/solver/particles.cu#L58) | [`particle_noise()`](../../pyro/solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:249](../../pyro/solver/scene_device.cuh#L249) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:262](../../pyro/solver/scene_device.cuh#L262) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:280](../../pyro/solver/scene_device.cuh#L280) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [math.cuh:266](../../pyro/solver/math.cuh#L266) | [`swizzle()`](../../pyro/solver/math.cuh#L265) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:270](../../pyro/solver/math.cuh#L270) | [`swizzle()`](../../pyro/solver/math.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:274](../../pyro/solver/math.cuh#L274) | [`swizzle()`](../../pyro/solver/math.cuh#L273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:281](../../pyro/solver/math.cuh#L281) | [`swizzle()`](../../pyro/solver/math.cuh#L280) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:285](../../pyro/solver/math.cuh#L285) | [`swizzle()`](../../pyro/solver/math.cuh#L284) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:289](../../pyro/solver/math.cuh#L289) | [`swizzle()`](../../pyro/solver/math.cuh#L288) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:298](../../pyro/solver/math.cuh#L298) | [`swizzle()`](../../pyro/solver/math.cuh#L297) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:302](../../pyro/solver/math.cuh#L302) | [`swizzle()`](../../pyro/solver/math.cuh#L301) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:306](../../pyro/solver/math.cuh#L306) | [`swizzle()`](../../pyro/solver/math.cuh#L305) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:327](../../pyro/solver/math.cuh#L327) | [`swizzle()`](../../pyro/solver/math.cuh#L326) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:331](../../pyro/solver/math.cuh#L331) | [`swizzle()`](../../pyro/solver/math.cuh#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:335](../../pyro/solver/math.cuh#L335) | [`swizzle()`](../../pyro/solver/math.cuh#L334) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:341](../../pyro/solver/math.cuh#L341) | [`swizzle()`](../../pyro/solver/math.cuh#L340) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:345](../../pyro/solver/math.cuh#L345) | [`swizzle()`](../../pyro/solver/math.cuh#L344) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:349](../../pyro/solver/math.cuh#L349) | [`swizzle()`](../../pyro/solver/math.cuh#L348) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:355](../../pyro/solver/math.cuh#L355) | [`swizzle()`](../../pyro/solver/math.cuh#L354) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:359](../../pyro/solver/math.cuh#L359) | [`swizzle()`](../../pyro/solver/math.cuh#L358) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:363](../../pyro/solver/math.cuh#L363) | [`swizzle()`](../../pyro/solver/math.cuh#L362) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:384](../../pyro/solver/math.cuh#L384) | [`swizzle()`](../../pyro/solver/math.cuh#L383) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:388](../../pyro/solver/math.cuh#L388) | [`swizzle()`](../../pyro/solver/math.cuh#L387) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:392](../../pyro/solver/math.cuh#L392) | [`swizzle()`](../../pyro/solver/math.cuh#L391) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:398](../../pyro/solver/math.cuh#L398) | [`swizzle()`](../../pyro/solver/math.cuh#L397) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:402](../../pyro/solver/math.cuh#L402) | [`swizzle()`](../../pyro/solver/math.cuh#L401) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:406](../../pyro/solver/math.cuh#L406) | [`swizzle()`](../../pyro/solver/math.cuh#L405) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:412](../../pyro/solver/math.cuh#L412) | [`swizzle()`](../../pyro/solver/math.cuh#L411) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:416](../../pyro/solver/math.cuh#L416) | [`swizzle()`](../../pyro/solver/math.cuh#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:420](../../pyro/solver/math.cuh#L420) | [`swizzle()`](../../pyro/solver/math.cuh#L419) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `swizzle()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:414](../../pyro/solver/collision.cu#L414) | [`prepare_collision_encode()`](../../pyro/solver/collision.cu#L414) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:546](../../pyro/solver/collision.cu#L546) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:40](../../pyro/solver/diffusion.cu#L40) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:454](../../pyro/solver/forces.cu#L454) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:446](../../pyro/solver/output.cu#L446) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×13 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:145](../../pyro/solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../pyro/solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:158](../../pyro/solver/particles.cu#L158) | [`signed_distance_cone()`](../../pyro/solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:175](../../pyro/solver/particles.cu#L175) | [`signed_distance_cone_rounded()`](../../pyro/solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:194](../../pyro/solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../pyro/solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:203](../../pyro/solver/particles.cu#L203) | [`get_spawned_pos_rounded_cylinder()`](../../pyro/solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:237](../../pyro/solver/particles.cu#L237) | [`spawn_on_surface_rounded_box()`](../../pyro/solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:253](../../pyro/solver/particles.cu#L253) | [`spawn_on_surface_capsule()`](../../pyro/solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:269](../../pyro/solver/particles.cu#L269) | [`spawn_on_surface_rounded_cylinder()`](../../pyro/solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:285](../../pyro/solver/particles.cu#L285) | [`spawn_on_surface_cone()`](../../pyro/solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:301](../../pyro/solver/particles.cu#L301) | [`spawn_on_surface_cone_rounded()`](../../pyro/solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:521](../../pyro/solver/particles.cu#L521) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1165](../../pyro/solver/particles.cu#L1165) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1697](../../pyro/solver/particles.cu#L1697) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:233](../../pyro/solver/scene_device.cuh#L233) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:259](../../pyro/solver/scene_device.cuh#L259) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:277](../../pyro/solver/scene_device.cuh#L277) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `sin()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:260](../../pyro/solver/forces.cu#L260) | [`inject_noise_continuous_in1_d_out3_d()`](../../pyro/solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:37](../../pyro/solver/particles.cu#L37) | [`particle_noise_hash()`](../../pyro/solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:111](../../pyro/solver/shape.cuh#L111) | [`signed_distance_distance_op_modifier()`](../../pyro/solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `set_swizzle()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:212](../../pyro/solver/forces.cu#L212) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:429](../../pyro/solver/forces.cu#L429) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:550](../../pyro/solver/output.cu#L550) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1675](../../pyro/solver/particles.cu#L1675) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1659) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:19](../../pyro/solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../pyro/solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `log2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:151](../../pyro/solver/forces.cu#L151) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:445](../../pyro/solver/forces.cu#L445) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `mod()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:199](../../pyro/solver/shape.cuh#L199) | [`signed_distance_tube()`](../../pyro/solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `pow()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:608](../../pyro/solver/forces.cu#L608) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:446](../../pyro/solver/output.cu#L446) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:412](../../pyro/solver/scene_device.cuh#L412) | [`evaluate_force()`](../../pyro/solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix3::Matrix3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:51](../../pyro/solver/collision.cu#L51) | [`File scope`](../../pyro/solver/collision.cu#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:238](../../pyro/solver/collision.cu#L238) | [`File scope`](../../pyro/solver/collision.cu#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:27](../../pyro/solver/output.cu#L27) | [`File scope`](../../pyro/solver/output.cu#L27) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:10](../../pyro/solver/scene_device.cuh#L10) | [`File scope`](../../pyro/solver/scene_device.cuh#L10) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix3::operator[]`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:287](../../pyro/solver/scene_device.cuh#L287) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [math.cuh:467](../../pyro/solver/math.cuh#L467) | [`operator*()`](../../pyro/solver/math.cuh#L467) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `Matrix4x3::Matrix4x3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:236](../../pyro/solver/scene_device.cuh#L236) | [`simplex_coordinates()`](../../pyro/solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix4x3::operator[]`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:240](../../pyro/solver/scene_device.cuh#L240) | [`simplex_fade()`](../../pyro/solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:246](../../pyro/solver/scene_device.cuh#L246) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×20 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:257](../../pyro/solver/scene_device.cuh#L257) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:275](../../pyro/solver/scene_device.cuh#L275) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |
| [math.cuh:476](../../pyro/solver/math.cuh#L476) | [`operator*()`](../../pyro/solver/math.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |

### `Matrix3x4::Matrix3x4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:249](../../pyro/solver/scene_device.cuh#L249) | [`simplex_fade_derivative()`](../../pyro/solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix3x4::operator[]`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:262](../../pyro/solver/scene_device.cuh#L262) | [`simplex_noise_gradient()`](../../pyro/solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene_device.cuh:280](../../pyro/solver/scene_device.cuh#L280) | [`curl_simplex()`](../../pyro/solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| [math.cuh:485](../../pyro/solver/math.cuh#L485) | [`operator*()`](../../pyro/solver/math.cuh#L485) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `native_reciprocal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:236](../../pyro/solver/output.cu#L236) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:438](../../pyro/solver/output.cu#L438) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:175](../../pyro/solver/shape.cuh#L175) | [`signed_distance_ellipsoid()`](../../pyro/solver/shape.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:186](../../pyro/solver/shape.cuh#L186) | [`signed_distance_spiral()`](../../pyro/solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:324](../../pyro/solver/vorticles.cu#L324) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:505](../../pyro/solver/math.cuh#L505) | [`native_atan2()`](../../pyro/solver/math.cuh#L491) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `native_atan2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/shape.cuh:183](../../pyro/solver/shape.cuh#L183) | [`signed_distance_spiral()`](../../pyro/solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
