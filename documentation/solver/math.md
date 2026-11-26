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
| [math.cuh:463](../../solver/math.cuh#L463) | [`Matrix3::Matrix3()`](../../solver/math.cuh#L462) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [math.cuh:464](../../solver/math.cuh#L464) | [`Matrix3::operator[]()`](../../solver/math.cuh#L464) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [math.cuh:465](../../solver/math.cuh#L465) | [`Matrix3::operator[]()`](../../solver/math.cuh#L465) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| [math.cuh:472](../../solver/math.cuh#L472) | [`Matrix4x3::Matrix4x3()`](../../solver/math.cuh#L471) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [math.cuh:473](../../solver/math.cuh#L473) | [`Matrix4x3::operator[]()`](../../solver/math.cuh#L473) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [math.cuh:474](../../solver/math.cuh#L474) | [`Matrix4x3::operator[]()`](../../solver/math.cuh#L474) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| [math.cuh:481](../../solver/math.cuh#L481) | [`Matrix3x4::Matrix3x4()`](../../solver/math.cuh#L480) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [math.cuh:482](../../solver/math.cuh#L482) | [`Matrix3x4::operator[]()`](../../solver/math.cuh#L482) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [math.cuh:483](../../solver/math.cuh#L483) | [`Matrix3x4::operator[]()`](../../solver/math.cuh#L483) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `to_float2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:490](../../solver/advection.cu#L490) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:75](../../solver/collision.cu#L75) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:262](../../solver/collision.cu#L262) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:414](../../solver/collision.cu#L414) | [`prepare_collision_encode()`](../../solver/collision.cu#L414) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:40](../../solver/diffusion.cu#L40) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:89](../../solver/forces.cu#L89) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:449](../../solver/forces.cu#L449) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:60](../../headless/runtime/volume_process.cu#L60) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:211](../../solver/particles.cu#L211) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:220](../../solver/particles.cu#L220) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:521](../../solver/particles.cu#L521) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:131](../../solver/pressure.cu#L131) | [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:136](../../solver/pressure.cu#L136) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:104](../../solver/scene_device.cuh#L104) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:401](../../solver/scene_device.cuh#L401) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:53](../../solver/shape.cuh#L53) | [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:58](../../solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:96](../../solver/shape.cuh#L96) | [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:132](../../solver/shape.cuh#L132) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:194](../../solver/shape.cuh#L194) | [`signed_distance_torus()`](../../solver/shape.cuh#L193) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:37](../../solver/math.cuh#L37) | [`operator-()`](../../solver/math.cuh#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:38](../../solver/math.cuh#L38) | [`operator-()`](../../solver/math.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:40](../../solver/math.cuh#L40) | [`operator*()`](../../solver/math.cuh#L40) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:41](../../solver/math.cuh#L41) | [`operator*()`](../../solver/math.cuh#L41) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:43](../../solver/math.cuh#L43) | [`operator/()`](../../solver/math.cuh#L43) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:117](../../solver/math.cuh#L117) | [`operator-()`](../../solver/math.cuh#L117) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:118](../../solver/math.cuh#L118) | [`operator-()`](../../solver/math.cuh#L118) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:119](../../solver/math.cuh#L119) | [`operator-()`](../../solver/math.cuh#L119) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:120](../../solver/math.cuh#L120) | [`operator-()`](../../solver/math.cuh#L120) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:121](../../solver/math.cuh#L121) | [`operator*()`](../../solver/math.cuh#L121) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:122](../../solver/math.cuh#L122) | [`operator*()`](../../solver/math.cuh#L122) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:123](../../solver/math.cuh#L123) | [`operator*()`](../../solver/math.cuh#L123) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:124](../../solver/math.cuh#L124) | [`operator*()`](../../solver/math.cuh#L124) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:198](../../solver/math.cuh#L198) | [`max()`](../../solver/math.cuh#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:313](../../solver/math.cuh#L313) | [`swizzle()`](../../solver/math.cuh#L312) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_float3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:69](../../solver/advection.cu#L69) | [`cubic_weights()`](../../solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:365](../../solver/advection.cu#L365) | [`advect_unpack_ab3()`](../../solver/advection.cu#L357) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:755](../../solver/advection.cu#L755) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:854](../../solver/advection.cu#L854) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:58](../../solver/collision.cu#L58) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:229](../../solver/collision.cu#L229) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:245](../../solver/collision.cu#L245) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:357](../../solver/collision.cu#L357) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:403](../../solver/collision.cu#L403) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:422](../../solver/collision.cu#L422) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:464](../../solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:37](../../solver/forces.cu#L37) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:59](../../solver/forces.cu#L59) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:88](../../solver/forces.cu#L88) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:147](../../solver/forces.cu#L147) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×20 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:270](../../solver/forces.cu#L270) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:324](../../solver/forces.cu#L324) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:407](../../solver/forces.cu#L407) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:35](../../solver/grid_device.cuh#L35) | [`sample_offset()`](../../solver/grid_device.cuh#L34) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:43](../../headless/runtime/volume_process.cu#L43) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:183](../../headless/runtime/volume_process.cu#L183) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:275](../../headless/runtime/volume_process.cu#L275) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:69](../../solver/particles.cu#L69) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:107](../../solver/particles.cu#L107) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:122](../../solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:184](../../solver/particles.cu#L184) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:193](../../solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:200](../../solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:209](../../solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:217](../../solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:398](../../solver/particles.cu#L398) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×23 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1161](../../solver/particles.cu#L1161) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1599](../../solver/particles.cu#L1599) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1653](../../solver/particles.cu#L1653) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:130](../../solver/pressure.cu#L130) | [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:134](../../solver/pressure.cu#L134) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:140](../../solver/pressure.cu#L140) | [`divergence_decode()`](../../solver/pressure.cu#L138) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:322](../../solver/pressure.cu#L322) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:81](../../solver/scene.cu#L81) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:29](../../solver/scene_device.cuh#L29) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:35](../../solver/scene_device.cuh#L35) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:49](../../solver/scene_device.cuh#L49) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:62](../../solver/scene_device.cuh#L62) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:78](../../solver/scene_device.cuh#L78) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:230](../../solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:259](../../solver/scene_device.cuh#L259) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:277](../../solver/scene_device.cuh#L277) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:309](../../solver/scene_device.cuh#L309) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:437](../../solver/scene_device.cuh#L437) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:470](../../solver/scene_device.cuh#L470) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:19](../../solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:25](../../solver/shape.cuh#L25) | [`qconj()`](../../solver/shape.cuh#L25) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:105](../../solver/shape.cuh#L105) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:61](../../solver/vorticles.cu#L61) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:295](../../solver/vorticles.cu#L295) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| [math.cuh:46](../../solver/math.cuh#L46) | [`operator+()`](../../solver/math.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:47](../../solver/math.cuh#L47) | [`operator+()`](../../solver/math.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:53](../../solver/math.cuh#L53) | [`operator-()`](../../solver/math.cuh#L53) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:54](../../solver/math.cuh#L54) | [`operator-()`](../../solver/math.cuh#L54) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:60](../../solver/math.cuh#L60) | [`operator*()`](../../solver/math.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:61](../../solver/math.cuh#L61) | [`operator*()`](../../solver/math.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:67](../../solver/math.cuh#L67) | [`operator/()`](../../solver/math.cuh#L67) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:68](../../solver/math.cuh#L68) | [`operator/()`](../../solver/math.cuh#L68) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:139](../../solver/math.cuh#L139) | [`operator+()`](../../solver/math.cuh#L139) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:140](../../solver/math.cuh#L140) | [`operator-()`](../../solver/math.cuh#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:141](../../solver/math.cuh#L141) | [`operator-()`](../../solver/math.cuh#L141) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:142](../../solver/math.cuh#L142) | [`operator-()`](../../solver/math.cuh#L142) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:143](../../solver/math.cuh#L143) | [`operator-()`](../../solver/math.cuh#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:144](../../solver/math.cuh#L144) | [`operator*()`](../../solver/math.cuh#L144) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:145](../../solver/math.cuh#L145) | [`operator*()`](../../solver/math.cuh#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:146](../../solver/math.cuh#L146) | [`operator*()`](../../solver/math.cuh#L146) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:147](../../solver/math.cuh#L147) | [`operator*()`](../../solver/math.cuh#L147) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:210](../../solver/math.cuh#L210) | [`max()`](../../solver/math.cuh#L210) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:317](../../solver/math.cuh#L317) | [`swizzle()`](../../solver/math.cuh#L316) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_float4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:336](../../solver/advection.cu#L336) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:375](../../solver/advection.cu#L375) | [`advect_unpack_ab()`](../../solver/advection.cu#L367) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:726](../../solver/advection.cu#L726) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:757](../../solver/advection.cu#L757) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:920](../../solver/advection.cu#L920) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:155](../../solver/collision.cu#L155) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:341](../../solver/collision.cu#L341) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:434](../../solver/collision.cu#L434) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:438](../../solver/collision.cu#L438) | [`prepare_collision_decode()`](../../solver/collision.cu#L436) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:534](../../solver/collision.cu#L534) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:553](../../solver/collision.cu#L553) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:581](../../solver/collision.cu#L581) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:66](../../solver/diffusion.cu#L66) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:47](../../solver/forces.cu#L47) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:75](../../solver/forces.cu#L75) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:93](../../solver/forces.cu#L93) | [`vorticity_confinement_decode()`](../../solver/forces.cu#L91) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:230](../../solver/forces.cu#L230) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:424](../../solver/forces.cu#L424) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:135](../../headless/runtime/volume_process.cu#L135) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:199](../../headless/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:310](../../headless/runtime/volume_process.cu#L310) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:48](../../solver/particles.cu#L48) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1000](../../solver/particles.cu#L1000) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1577](../../solver/particles.cu#L1577) | [`unpack_particle_injection()`](../../solver/particles.cu#L1577) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1614](../../solver/particles.cu#L1614) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:53](../../solver/pressure.cu#L53) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:144](../../solver/pressure.cu#L144) | [`divergence_decode4()`](../../solver/pressure.cu#L142) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:367](../../solver/pressure.cu#L367) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:179](../../solver/scene_device.cuh#L179) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:296](../../solver/scene_device.cuh#L296) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:427](../../solver/scene_device.cuh#L427) | [`sum_forces()`](../../solver/scene_device.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:25](../../solver/shape.cuh#L25) | [`qconj()`](../../solver/shape.cuh#L25) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:292](../../solver/vorticles.cu#L292) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:80](../../solver/math.cuh#L80) | [`operator+()`](../../solver/math.cuh#L80) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:86](../../solver/math.cuh#L86) | [`operator-()`](../../solver/math.cuh#L86) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:87](../../solver/math.cuh#L87) | [`operator-()`](../../solver/math.cuh#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:89](../../solver/math.cuh#L89) | [`operator*()`](../../solver/math.cuh#L89) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:90](../../solver/math.cuh#L90) | [`operator*()`](../../solver/math.cuh#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:100](../../solver/math.cuh#L100) | [`operator/()`](../../solver/math.cuh#L100) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:224](../../solver/math.cuh#L224) | [`clamp()`](../../solver/math.cuh#L224) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:321](../../solver/math.cuh#L321) | [`swizzle()`](../../solver/math.cuh#L320) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_int2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:545](../../solver/collision.cu#L545) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:111](../../solver/math.cuh#L111) | [`operator-()`](../../solver/math.cuh#L111) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:112](../../solver/math.cuh#L112) | [`operator-()`](../../solver/math.cuh#L112) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:114](../../solver/math.cuh#L114) | [`operator*()`](../../solver/math.cuh#L114) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:115](../../solver/math.cuh#L115) | [`operator*()`](../../solver/math.cuh#L115) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:370](../../solver/math.cuh#L370) | [`swizzle()`](../../solver/math.cuh#L369) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_int3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:97](../../solver/advection.cu#L97) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:223](../../solver/advection.cu#L223) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:801](../../solver/advection.cu#L801) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:226](../../solver/collision.cu#L226) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:448](../../solver/collision.cu#L448) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:546](../../solver/collision.cu#L546) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:562](../../solver/collision.cu#L562) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:36](../../solver/forces.cu#L36) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:56](../../solver/forces.cu#L56) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:87](../../solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:102](../../solver/forces.cu#L102) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:405](../../solver/forces.cu#L405) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:18](../../solver/grid_device.cuh#L18) | [`load_clamped()`](../../solver/grid_device.cuh#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:48](../../solver/grid_device.cuh#L48) | [`store()`](../../solver/grid_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:277](../../headless/runtime/volume_process.cu#L277) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:157](../../solver/pressure.cu#L157) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:269](../../solver/pressure.cu#L269) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:387](../../solver/pressure.cu#L387) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:512](../../solver/pressure.cu#L512) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:673](../../solver/pressure.cu#L673) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:736](../../solver/pressure.cu#L736) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:769](../../solver/pressure.cu#L769) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:806](../../solver/pressure.cu#L806) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:811](../../solver/pressure.cu#L811) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:817](../../solver/pressure.cu#L817) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1051](../../solver/pressure.cu#L1051) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1062](../../solver/pressure.cu#L1062) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1281](../../solver/pressure.cu#L1281) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1289](../../solver/pressure.cu#L1289) | [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1287) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1295](../../solver/pressure.cu#L1295) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1341](../../solver/pressure.cu#L1341) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:258](../../solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:276](../../solver/scene_device.cuh#L276) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:240](../../solver/vorticles.cu#L240) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:126](../../solver/math.cuh#L126) | [`operator+()`](../../solver/math.cuh#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:127](../../solver/math.cuh#L127) | [`operator+()`](../../solver/math.cuh#L127) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:129](../../solver/math.cuh#L129) | [`operator-()`](../../solver/math.cuh#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:130](../../solver/math.cuh#L130) | [`operator-()`](../../solver/math.cuh#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:132](../../solver/math.cuh#L132) | [`operator*()`](../../solver/math.cuh#L132) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:133](../../solver/math.cuh#L133) | [`operator*()`](../../solver/math.cuh#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:135](../../solver/math.cuh#L135) | [`operator/()`](../../solver/math.cuh#L135) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:137](../../solver/math.cuh#L137) | [`operator%()`](../../solver/math.cuh#L137) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:374](../../solver/math.cuh#L374) | [`swizzle()`](../../solver/math.cuh#L373) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_uint2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:545](../../solver/collision.cu#L545) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:149](../../solver/math.cuh#L149) | [`operator-()`](../../solver/math.cuh#L149) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:150](../../solver/math.cuh#L150) | [`operator-()`](../../solver/math.cuh#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:152](../../solver/math.cuh#L152) | [`operator*()`](../../solver/math.cuh#L152) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:153](../../solver/math.cuh#L153) | [`operator*()`](../../solver/math.cuh#L153) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:427](../../solver/math.cuh#L427) | [`swizzle()`](../../solver/math.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_uint3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:549](../../solver/collision.cu#L549) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:557](../../solver/pressure.cu#L557) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:826](../../solver/pressure.cu#L826) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1065](../../solver/pressure.cu#L1065) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1319](../../solver/pressure.cu#L1319) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×54 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1655](../../solver/pressure.cu#L1655) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1671](../../solver/pressure.cu#L1671) | [`Pressure::project() / bounds`](../../solver/pressure.cu#L1669) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:227](../../solver/scene_device.cuh#L227) | [`force_hash()`](../../solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:156](../../solver/math.cuh#L156) | [`operator+()`](../../solver/math.cuh#L156) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:158](../../solver/math.cuh#L158) | [`operator-()`](../../solver/math.cuh#L158) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:159](../../solver/math.cuh#L159) | [`operator-()`](../../solver/math.cuh#L159) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:161](../../solver/math.cuh#L161) | [`operator*()`](../../solver/math.cuh#L161) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:162](../../solver/math.cuh#L162) | [`operator*()`](../../solver/math.cuh#L162) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:164](../../solver/math.cuh#L164) | [`operator/()`](../../solver/math.cuh#L164) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:167](../../solver/math.cuh#L167) | [`operator>>()`](../../solver/math.cuh#L167) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:431](../../solver/math.cuh#L431) | [`swizzle()`](../../solver/math.cuh#L430) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_uint4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:452](../../solver/collision.cu#L452) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:549](../../solver/collision.cu#L549) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:258](../../solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:276](../../solver/scene_device.cuh#L276) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:17](../../solver/shape.cuh#L17) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:171](../../solver/math.cuh#L171) | [`operator+()`](../../solver/math.cuh#L171) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:173](../../solver/math.cuh#L173) | [`operator-()`](../../solver/math.cuh#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:174](../../solver/math.cuh#L174) | [`operator-()`](../../solver/math.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:176](../../solver/math.cuh#L176) | [`operator*()`](../../solver/math.cuh#L176) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:177](../../solver/math.cuh#L177) | [`operator*()`](../../solver/math.cuh#L177) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:435](../../solver/math.cuh#L435) | [`swizzle()`](../../solver/math.cuh#L434) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator+`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:109](../../solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:234](../../solver/advection.cu#L234) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:741](../../solver/advection.cu#L741) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:820](../../solver/advection.cu#L820) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:229](../../solver/collision.cu#L229) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:430](../../solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:464](../../solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:585](../../solver/collision.cu#L585) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:37](../../solver/forces.cu#L37) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:105](../../solver/forces.cu#L105) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×49 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:255](../../solver/forces.cu#L255) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:413](../../solver/forces.cu#L413) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid.cu:121](../../solver/grid.cu#L121) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:287](../../headless/runtime/volume_process.cu#L287) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:49](../../solver/particles.cu#L49) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:79](../../solver/particles.cu#L79) | [`catmull_rom_spline()`](../../solver/particles.cu#L71) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:109](../../solver/particles.cu#L109) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:162](../../solver/particles.cu#L162) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:220](../../solver/particles.cu#L220) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:237](../../solver/particles.cu#L237) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:253](../../solver/particles.cu#L253) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:269](../../solver/particles.cu#L269) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:285](../../solver/particles.cu#L285) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:301](../../solver/particles.cu#L301) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:422](../../solver/particles.cu#L422) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×30 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1183](../../solver/particles.cu#L1183) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1655](../../solver/particles.cu#L1655) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:30](../../solver/pressure.cu#L30) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:160](../../solver/pressure.cu#L160) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×41 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:272](../../solver/pressure.cu#L272) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×33 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:390](../../solver/pressure.cu#L390) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×78 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:515](../../solver/pressure.cu#L515) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:621](../../solver/pressure.cu#L621) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×32 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:684](../../solver/pressure.cu#L684) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×31 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:741](../../solver/pressure.cu#L741) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×20 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:779](../../solver/pressure.cu#L779) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×19 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:828](../../solver/pressure.cu#L828) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×96 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1066](../../solver/pressure.cu#L1066) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×118 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1309](../../solver/pressure.cu#L1309) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×176 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1600](../../solver/pressure.cu#L1600) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:80](../../solver/scene.cu#L80) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:71](../../solver/scene_device.cuh#L71) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:219](../../solver/scene_device.cuh#L219) | [`force_hash()`](../../solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:230](../../solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:242](../../solver/scene_device.cuh#L242) | [`simplex_fade()`](../../solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:248](../../solver/scene_device.cuh#L248) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:258](../../solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:276](../../solver/scene_device.cuh#L276) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:360](../../solver/scene_device.cuh#L360) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:20](../../solver/shape.cuh#L20) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:203](../../solver/shape.cuh#L203) | [`signed_distance_tube()`](../../solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:103](../../solver/vorticles.cu#L103) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:295](../../solver/vorticles.cu#L295) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| [math.cuh:46](../../solver/math.cuh#L46) | [`operator+()`](../../solver/math.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:47](../../solver/math.cuh#L47) | [`operator+()`](../../solver/math.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:49](../../solver/math.cuh#L49) | [`operator+=()`](../../solver/math.cuh#L48) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:80](../../solver/math.cuh#L80) | [`operator+()`](../../solver/math.cuh#L80) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:82](../../solver/math.cuh#L82) | [`operator+=()`](../../solver/math.cuh#L81) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:126](../../solver/math.cuh#L126) | [`operator+()`](../../solver/math.cuh#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:127](../../solver/math.cuh#L127) | [`operator+()`](../../solver/math.cuh#L127) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:139](../../solver/math.cuh#L139) | [`operator+()`](../../solver/math.cuh#L139) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:156](../../solver/math.cuh#L156) | [`operator+()`](../../solver/math.cuh#L156) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:171](../../solver/math.cuh#L171) | [`operator+()`](../../solver/math.cuh#L171) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:204](../../solver/math.cuh#L204) | [`mix()`](../../solver/math.cuh#L204) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:205](../../solver/math.cuh#L205) | [`mix()`](../../solver/math.cuh#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:217](../../solver/math.cuh#L217) | [`mix()`](../../solver/math.cuh#L217) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:218](../../solver/math.cuh#L218) | [`mix()`](../../solver/math.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:229](../../solver/math.cuh#L229) | [`mix()`](../../solver/math.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:230](../../solver/math.cuh#L230) | [`mix()`](../../solver/math.cuh#L230) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator-`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:43](../../solver/advection.cu#L43) | [`cubic_weights()`](../../solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:97](../../solver/advection.cu#L97) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:223](../../solver/advection.cu#L223) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:741](../../solver/advection.cu#L741) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:754](../../solver/advection.cu#L754) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:851](../../solver/advection.cu#L851) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:71](../../solver/collision.cu#L71) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:258](../../solver/collision.cu#L258) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:412](../../solver/collision.cu#L412) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:58](../../solver/forces.cu#L58) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:87](../../solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:226](../../solver/forces.cu#L226) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:332](../../solver/forces.cu#L332) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:425](../../solver/forces.cu#L425) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:56](../../headless/runtime/volume_process.cu#L56) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:224](../../headless/runtime/volume_process.cu#L224) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:315](../../headless/runtime/volume_process.cu#L315) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:47](../../solver/particles.cu#L47) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:107](../../solver/particles.cu#L107) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:122](../../solver/particles.cu#L122) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:135](../../solver/particles.cu#L135) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:162](../../solver/particles.cu#L162) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:180](../../solver/particles.cu#L180) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:184](../../solver/particles.cu#L184) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:193](../../solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:200](../../solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:209](../../solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:217](../../solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:238](../../solver/particles.cu#L238) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:254](../../solver/particles.cu#L254) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:270](../../solver/particles.cu#L270) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:286](../../solver/particles.cu#L286) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:302](../../solver/particles.cu#L302) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:457](../../solver/particles.cu#L457) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1174](../../solver/particles.cu#L1174) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:30](../../solver/pressure.cu#L30) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:366](../../solver/pressure.cu#L366) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:812](../../solver/pressure.cu#L812) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1052](../../solver/pressure.cu#L1052) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1296](../../solver/pressure.cu#L1296) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1671](../../solver/pressure.cu#L1671) | [`Pressure::project() / bounds`](../../solver/pressure.cu#L1669) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:103](../../solver/scene.cu#L103) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:13](../../solver/scene_device.cuh#L13) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:27](../../solver/scene_device.cuh#L27) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:33](../../solver/scene_device.cuh#L33) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:43](../../solver/scene_device.cuh#L43) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:52](../../solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:65](../../solver/scene_device.cuh#L65) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:91](../../solver/scene_device.cuh#L91) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:231](../../solver/scene_device.cuh#L231) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:242](../../solver/scene_device.cuh#L242) | [`simplex_fade()`](../../solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:248](../../solver/scene_device.cuh#L248) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:257](../../solver/scene_device.cuh#L257) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:275](../../solver/scene_device.cuh#L275) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:364](../../solver/scene_device.cuh#L364) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:480](../../solver/scene_device.cuh#L480) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:19](../../solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:25](../../solver/shape.cuh#L25) | [`qconj()`](../../solver/shape.cuh#L25) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:33](../../solver/shape.cuh#L33) | [`signed_distance_box()`](../../solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:40](../../solver/shape.cuh#L40) | [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:47](../../solver/shape.cuh#L47) | [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:55](../../solver/shape.cuh#L55) | [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:58](../../solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:101](../../solver/shape.cuh#L101) | [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:166](../../solver/shape.cuh#L166) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:75](../../solver/vorticles.cu#L75) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:295](../../solver/vorticles.cu#L295) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:37](../../solver/math.cuh#L37) | [`operator-()`](../../solver/math.cuh#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:38](../../solver/math.cuh#L38) | [`operator-()`](../../solver/math.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:53](../../solver/math.cuh#L53) | [`operator-()`](../../solver/math.cuh#L53) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:54](../../solver/math.cuh#L54) | [`operator-()`](../../solver/math.cuh#L54) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:56](../../solver/math.cuh#L56) | [`operator-=()`](../../solver/math.cuh#L55) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:86](../../solver/math.cuh#L86) | [`operator-()`](../../solver/math.cuh#L86) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:87](../../solver/math.cuh#L87) | [`operator-()`](../../solver/math.cuh#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:111](../../solver/math.cuh#L111) | [`operator-()`](../../solver/math.cuh#L111) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:112](../../solver/math.cuh#L112) | [`operator-()`](../../solver/math.cuh#L112) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:117](../../solver/math.cuh#L117) | [`operator-()`](../../solver/math.cuh#L117) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:118](../../solver/math.cuh#L118) | [`operator-()`](../../solver/math.cuh#L118) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:119](../../solver/math.cuh#L119) | [`operator-()`](../../solver/math.cuh#L119) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:120](../../solver/math.cuh#L120) | [`operator-()`](../../solver/math.cuh#L120) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:129](../../solver/math.cuh#L129) | [`operator-()`](../../solver/math.cuh#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:130](../../solver/math.cuh#L130) | [`operator-()`](../../solver/math.cuh#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:140](../../solver/math.cuh#L140) | [`operator-()`](../../solver/math.cuh#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:141](../../solver/math.cuh#L141) | [`operator-()`](../../solver/math.cuh#L141) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:142](../../solver/math.cuh#L142) | [`operator-()`](../../solver/math.cuh#L142) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:143](../../solver/math.cuh#L143) | [`operator-()`](../../solver/math.cuh#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:149](../../solver/math.cuh#L149) | [`operator-()`](../../solver/math.cuh#L149) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:150](../../solver/math.cuh#L150) | [`operator-()`](../../solver/math.cuh#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:158](../../solver/math.cuh#L158) | [`operator-()`](../../solver/math.cuh#L158) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:159](../../solver/math.cuh#L159) | [`operator-()`](../../solver/math.cuh#L159) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:173](../../solver/math.cuh#L173) | [`operator-()`](../../solver/math.cuh#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:174](../../solver/math.cuh#L174) | [`operator-()`](../../solver/math.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:204](../../solver/math.cuh#L204) | [`mix()`](../../solver/math.cuh#L204) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:205](../../solver/math.cuh#L205) | [`mix()`](../../solver/math.cuh#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:217](../../solver/math.cuh#L217) | [`mix()`](../../solver/math.cuh#L217) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:218](../../solver/math.cuh#L218) | [`mix()`](../../solver/math.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:229](../../solver/math.cuh#L229) | [`mix()`](../../solver/math.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:230](../../solver/math.cuh#L230) | [`mix()`](../../solver/math.cuh#L230) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator*`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:43](../../solver/advection.cu#L43) | [`cubic_weights()`](../../solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:96](../../solver/advection.cu#L96) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:222](../../solver/advection.cu#L222) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:741](../../solver/advection.cu#L741) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:754](../../solver/advection.cu#L754) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:820](../../solver/advection.cu#L820) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×24 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:69](../../solver/collision.cu#L69) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:229](../../solver/collision.cu#L229) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:256](../../solver/collision.cu#L256) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:430](../../solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:464](../../solver/collision.cu#L464) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:588](../../solver/collision.cu#L588) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:50](../../solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:37](../../solver/forces.cu#L37) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:105](../../solver/forces.cu#L105) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×28 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:257](../../solver/forces.cu#L257) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:423](../../solver/forces.cu#L423) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid.cu:111](../../solver/grid.cu#L111) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:54](../../headless/runtime/volume_process.cu#L54) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:226](../../headless/runtime/volume_process.cu#L226) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:311](../../headless/runtime/volume_process.cu#L311) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×57 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:15](../../solver/particles.cu#L15) | [`particle_normalize()`](../../solver/particles.cu#L15) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:29](../../solver/particles.cu#L29) | [`particle_hash()`](../../solver/particles.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:37](../../solver/particles.cu#L37) | [`particle_noise_hash()`](../../solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:47](../../solver/particles.cu#L47) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:78](../../solver/particles.cu#L78) | [`catmull_rom_spline()`](../../solver/particles.cu#L71) | <span style="color: #2383e2"><strong>CALL</strong></span> ×14 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:109](../../solver/particles.cu#L109) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:137](../../solver/particles.cu#L137) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:162](../../solver/particles.cu#L162) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:184](../../solver/particles.cu#L184) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:193](../../solver/particles.cu#L193) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:200](../../solver/particles.cu#L200) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:209](../../solver/particles.cu#L209) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:217](../../solver/particles.cu#L217) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:232](../../solver/particles.cu#L232) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:248](../../solver/particles.cu#L248) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:264](../../solver/particles.cu#L264) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:280](../../solver/particles.cu#L280) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:296](../../solver/particles.cu#L296) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:407](../../solver/particles.cu#L407) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×39 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1134](../../solver/particles.cu#L1134) | [`fib_sphere()`](../../solver/particles.cu#L1114) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1176](../../solver/particles.cu#L1176) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×29 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1577](../../solver/particles.cu#L1577) | [`unpack_particle_injection()`](../../solver/particles.cu#L1577) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1599](../../solver/particles.cu#L1599) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1653](../../solver/particles.cu#L1653) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:51](../../solver/pressure.cu#L51) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:160](../../solver/pressure.cu#L160) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:272](../../solver/pressure.cu#L272) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:390](../../solver/pressure.cu#L390) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:515](../../solver/pressure.cu#L515) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:621](../../solver/pressure.cu#L621) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:684](../../solver/pressure.cu#L684) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:741](../../solver/pressure.cu#L741) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:779](../../solver/pressure.cu#L779) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:828](../../solver/pressure.cu#L828) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×50 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1066](../../solver/pressure.cu#L1066) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×48 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1309](../../solver/pressure.cu#L1309) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×46 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:95](../../solver/scene.cu#L95) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:66](../../solver/scene_device.cuh#L66) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:98](../../solver/scene_device.cuh#L98) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:219](../../solver/scene_device.cuh#L219) | [`force_hash()`](../../solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:241](../../solver/scene_device.cuh#L241) | [`simplex_fade()`](../../solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:247](../../solver/scene_device.cuh#L247) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:258](../../solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:276](../../solver/scene_device.cuh#L276) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:334](../../solver/scene_device.cuh#L334) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×22 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:472](../../solver/scene_device.cuh#L472) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:481](../../solver/scene_device.cuh#L481) | [`collider_gradient()`](../../solver/scene_device.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:19](../../solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:49](../../solver/shape.cuh#L49) | [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:124](../../solver/shape.cuh#L124) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:175](../../solver/shape.cuh#L175) | [`signed_distance_ellipsoid()`](../../solver/shape.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:22](../../solver/vorticles.cu#L22) | [`vorticle_normalize()`](../../solver/vorticles.cu#L22) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:65](../../solver/vorticles.cu#L65) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:295](../../solver/vorticles.cu#L295) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:40](../../solver/math.cuh#L40) | [`operator*()`](../../solver/math.cuh#L40) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:41](../../solver/math.cuh#L41) | [`operator*()`](../../solver/math.cuh#L41) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:60](../../solver/math.cuh#L60) | [`operator*()`](../../solver/math.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:61](../../solver/math.cuh#L61) | [`operator*()`](../../solver/math.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:63](../../solver/math.cuh#L63) | [`operator*=()`](../../solver/math.cuh#L62) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:89](../../solver/math.cuh#L89) | [`operator*()`](../../solver/math.cuh#L89) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:90](../../solver/math.cuh#L90) | [`operator*()`](../../solver/math.cuh#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:92](../../solver/math.cuh#L92) | [`operator*=()`](../../solver/math.cuh#L91) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:96](../../solver/math.cuh#L96) | [`operator*=()`](../../solver/math.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:114](../../solver/math.cuh#L114) | [`operator*()`](../../solver/math.cuh#L114) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:115](../../solver/math.cuh#L115) | [`operator*()`](../../solver/math.cuh#L115) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:121](../../solver/math.cuh#L121) | [`operator*()`](../../solver/math.cuh#L121) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:122](../../solver/math.cuh#L122) | [`operator*()`](../../solver/math.cuh#L122) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:123](../../solver/math.cuh#L123) | [`operator*()`](../../solver/math.cuh#L123) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:124](../../solver/math.cuh#L124) | [`operator*()`](../../solver/math.cuh#L124) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:132](../../solver/math.cuh#L132) | [`operator*()`](../../solver/math.cuh#L132) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:133](../../solver/math.cuh#L133) | [`operator*()`](../../solver/math.cuh#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:144](../../solver/math.cuh#L144) | [`operator*()`](../../solver/math.cuh#L144) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:145](../../solver/math.cuh#L145) | [`operator*()`](../../solver/math.cuh#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:146](../../solver/math.cuh#L146) | [`operator*()`](../../solver/math.cuh#L146) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:147](../../solver/math.cuh#L147) | [`operator*()`](../../solver/math.cuh#L147) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:152](../../solver/math.cuh#L152) | [`operator*()`](../../solver/math.cuh#L152) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:153](../../solver/math.cuh#L153) | [`operator*()`](../../solver/math.cuh#L153) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:161](../../solver/math.cuh#L161) | [`operator*()`](../../solver/math.cuh#L161) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:162](../../solver/math.cuh#L162) | [`operator*()`](../../solver/math.cuh#L162) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:176](../../solver/math.cuh#L176) | [`operator*()`](../../solver/math.cuh#L176) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:177](../../solver/math.cuh#L177) | [`operator*()`](../../solver/math.cuh#L177) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:179](../../solver/math.cuh#L179) | [`operator*=()`](../../solver/math.cuh#L178) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:204](../../solver/math.cuh#L204) | [`mix()`](../../solver/math.cuh#L204) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:205](../../solver/math.cuh#L205) | [`mix()`](../../solver/math.cuh#L205) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:217](../../solver/math.cuh#L217) | [`mix()`](../../solver/math.cuh#L217) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:218](../../solver/math.cuh#L218) | [`mix()`](../../solver/math.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:229](../../solver/math.cuh#L229) | [`mix()`](../../solver/math.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:230](../../solver/math.cuh#L230) | [`mix()`](../../solver/math.cuh#L230) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator/`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:852](../../solver/advection.cu#L852) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:106](../../solver/collision.cu#L106) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:234](../../solver/collision.cu#L234) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:293](../../solver/collision.cu#L293) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:534](../../solver/collision.cu#L534) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:564](../../solver/collision.cu#L564) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:47](../../solver/forces.cu#L47) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:147](../../solver/forces.cu#L147) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:255](../../solver/forces.cu#L255) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:409](../../solver/forces.cu#L409) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid.cu:121](../../solver/grid.cu#L121) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:91](../../headless/runtime/volume_process.cu#L91) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:221](../../headless/runtime/volume_process.cu#L221) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:287](../../headless/runtime/volume_process.cu#L287) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:943](../../solver/particles.cu#L943) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1174](../../solver/particles.cu#L1174) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1596](../../solver/particles.cu#L1596) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:318](../../solver/pressure.cu#L318) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:557](../../solver/pressure.cu#L557) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1600](../../solver/pressure.cu#L1600) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1655](../../solver/pressure.cu#L1655) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1671](../../solver/pressure.cu#L1671) | [`Pressure::project() / bounds`](../../solver/pressure.cu#L1669) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:81](../../solver/scene.cu#L81) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:135](../../solver/scene_device.cuh#L135) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:253](../../solver/scene_device.cuh#L253) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:271](../../solver/scene_device.cuh#L271) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:374](../../solver/scene_device.cuh#L374) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:471](../../solver/scene_device.cuh#L471) | [`collider_velocity()`](../../solver/scene_device.cuh#L468) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:124](../../solver/shape.cuh#L124) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:19](../../solver/vorticles.cu#L19) | [`vorticle_hash()`](../../solver/vorticles.cu#L10) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:196](../../solver/vorticles.cu#L196) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:335](../../solver/vorticles.cu#L335) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:43](../../solver/math.cuh#L43) | [`operator/()`](../../solver/math.cuh#L43) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:67](../../solver/math.cuh#L67) | [`operator/()`](../../solver/math.cuh#L67) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:68](../../solver/math.cuh#L68) | [`operator/()`](../../solver/math.cuh#L68) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:70](../../solver/math.cuh#L70) | [`operator/=()`](../../solver/math.cuh#L69) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:74](../../solver/math.cuh#L74) | [`operator/=()`](../../solver/math.cuh#L73) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:100](../../solver/math.cuh#L100) | [`operator/()`](../../solver/math.cuh#L100) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:102](../../solver/math.cuh#L102) | [`operator/=()`](../../solver/math.cuh#L101) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:135](../../solver/math.cuh#L135) | [`operator/()`](../../solver/math.cuh#L135) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:164](../../solver/math.cuh#L164) | [`operator/()`](../../solver/math.cuh#L164) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:251](../../solver/math.cuh#L251) | [`unpack_unorm()`](../../solver/math.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator+=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:369](../../solver/collision.cu#L369) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:411](../../solver/collision.cu#L411) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:430](../../solver/collision.cu#L430) | [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:495](../../solver/collision.cu#L495) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:588](../../solver/collision.cu#L588) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:66](../../solver/diffusion.cu#L66) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:39](../../solver/forces.cu#L39) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:280](../../solver/forces.cu#L280) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:331](../../solver/forces.cu#L331) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:456](../../solver/forces.cu#L456) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:206](../../headless/runtime/volume_process.cu#L206) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:318](../../headless/runtime/volume_process.cu#L318) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×34 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:637](../../solver/particles.cu#L637) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1186](../../solver/particles.cu#L1186) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1671](../../solver/particles.cu#L1671) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:55](../../solver/scene_device.cuh#L55) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:72](../../solver/scene_device.cuh#L72) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:352](../../solver/scene_device.cuh#L352) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:428](../../solver/scene_device.cuh#L428) | [`sum_forces()`](../../solver/scene_device.cuh#L426) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:444](../../solver/scene_device.cuh#L444) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:335](../../solver/vorticles.cu#L335) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator-=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:61](../../solver/collision.cu#L61) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:248](../../solver/collision.cu#L248) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:406](../../solver/collision.cu#L406) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:326](../../solver/forces.cu#L326) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:46](../../headless/runtime/volume_process.cu#L46) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:244](../../solver/particles.cu#L244) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:260](../../solver/particles.cu#L260) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:276](../../solver/particles.cu#L276) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:292](../../solver/particles.cu#L292) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:308](../../solver/particles.cu#L308) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:406](../../solver/particles.cu#L406) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1438](../../solver/particles.cu#L1438) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:81](../../solver/scene_device.cuh#L81) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:314](../../solver/scene_device.cuh#L314) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:119](../../solver/shape.cuh#L119) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `operator*=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:94](../../solver/collision.cu#L94) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:281](../../solver/collision.cu#L281) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:410](../../solver/collision.cu#L410) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:189](../../solver/forces.cu#L189) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:330](../../solver/forces.cu#L330) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:455](../../solver/forces.cu#L455) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:79](../../headless/runtime/volume_process.cu#L79) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:286](../../headless/runtime/volume_process.cu#L286) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:123](../../solver/scene_device.cuh#L123) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:413](../../solver/scene_device.cuh#L413) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:12](../../solver/shape.cuh#L12) | [`hash_in4_d_out1_d()`](../../solver/shape.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:111](../../solver/vorticles.cu#L111) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `operator/=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:62](../../solver/collision.cu#L62) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:249](../../solver/collision.cu#L249) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:407](../../solver/collision.cu#L407) | [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L396) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:533](../../solver/collision.cu#L533) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:590](../../solver/collision.cu#L590) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:327](../../solver/forces.cu#L327) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:47](../../headless/runtime/volume_process.cu#L47) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:362](../../headless/runtime/volume_process.cu#L362) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:82](../../solver/scene_device.cuh#L82) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:315](../../solver/scene_device.cuh#L315) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:120](../../solver/shape.cuh#L120) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:203](../../solver/vorticles.cu#L203) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `xy()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:913](../../solver/advection.cu#L913) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:37](../../solver/shape.cuh#L37) | [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:187](../../solver/shape.cuh#L187) | [`signed_distance_spiral()`](../../solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `xw()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:773](../../solver/advection.cu#L773) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:948](../../solver/advection.cu#L948) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `xyz()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:109](../../solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:819](../../solver/advection.cu#L819) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×13 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:242](../../solver/vorticles.cu#L242) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:293](../../solver/vorticles.cu#L293) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `yz()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:778](../../solver/advection.cu#L778) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:947](../../solver/advection.cu#L947) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `zxyw()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:954](../../solver/advection.cu#L954) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator%`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:231](../../solver/collision.cu#L231) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:558](../../solver/pressure.cu#L558) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:137](../../solver/math.cuh#L137) | [`operator%()`](../../solver/math.cuh#L137) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `operator&`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:259](../../solver/scene_device.cuh#L259) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:277](../../solver/scene_device.cuh#L277) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `operator>>`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:227](../../solver/scene_device.cuh#L227) | [`force_hash()`](../../solver/scene_device.cuh#L218) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:167](../../solver/math.cuh#L167) | [`operator>>()`](../../solver/math.cuh#L167) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `min()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:210](../../solver/advection.cu#L210) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:607](../../solver/advection.cu#L607) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:742](../../solver/advection.cu#L742) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:205](../../solver/collision.cu#L205) | [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:188](../../solver/forces.cu#L188) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:387](../../solver/forces.cu#L387) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:459](../../solver/forces.cu#L459) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:566](../../headless/runtime/volume_process.cu#L566) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:124](../../solver/particles.cu#L124) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:146](../../solver/particles.cu#L146) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:161](../../solver/particles.cu#L161) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1170](../../solver/particles.cu#L1170) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:30](../../solver/pressure.cu#L30) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:496](../../solver/pressure.cu#L496) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L488) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:24](../../solver/scene_device.cuh#L24) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:30](../../solver/scene_device.cuh#L30) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:36](../../solver/scene_device.cuh#L36) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:43](../../solver/scene_device.cuh#L43) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:56](../../solver/scene_device.cuh#L56) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:73](../../solver/scene_device.cuh#L73) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:236](../../solver/scene_device.cuh#L236) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:34](../../solver/shape.cuh#L34) | [`signed_distance_box()`](../../solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:39](../../solver/shape.cuh#L39) | [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:59](../../solver/shape.cuh#L59) | [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:64](../../solver/shape.cuh#L64) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:122](../../solver/shape.cuh#L122) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:189](../../solver/shape.cuh#L189) | [`signed_distance_spiral()`](../../solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:326](../../solver/vorticles.cu#L326) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:187](../../solver/math.cuh#L187) | [`clamp()`](../../solver/math.cuh#L187) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:196](../../solver/math.cuh#L196) | [`min()`](../../solver/math.cuh#L196) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:199](../../solver/math.cuh#L199) | [`clamp()`](../../solver/math.cuh#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:208](../../solver/math.cuh#L208) | [`min()`](../../solver/math.cuh#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:211](../../solver/math.cuh#L211) | [`clamp()`](../../solver/math.cuh#L211) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:221](../../solver/math.cuh#L221) | [`min()`](../../solver/math.cuh#L221) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:223](../../solver/math.cuh#L223) | [`clamp()`](../../solver/math.cuh#L223) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:233](../../solver/math.cuh#L233) | [`min()`](../../solver/math.cuh#L233) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:235](../../solver/math.cuh#L235) | [`clamp()`](../../solver/math.cuh#L235) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `max()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:209](../../solver/advection.cu#L209) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:335](../../solver/advection.cu#L335) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:489](../../solver/advection.cu#L489) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:606](../../solver/advection.cu#L606) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:725](../../solver/advection.cu#L725) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:742](../../solver/advection.cu#L742) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:91](../../solver/collision.cu#L91) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:278](../../solver/collision.cu#L278) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:590](../../solver/collision.cu#L590) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:345](../../solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:518](../../solver/forces.cu#L518) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:76](../../headless/runtime/volume_process.cu#L76) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:319](../../headless/runtime/volume_process.cu#L319) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×43 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:124](../../solver/particles.cu#L124) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:146](../../solver/particles.cu#L146) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:185](../../solver/particles.cu#L185) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:201](../../solver/particles.cu#L201) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:210](../../solver/particles.cu#L210) | [`get_spawned_pos_cone()`](../../solver/particles.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:218](../../solver/particles.cu#L218) | [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1146](../../solver/particles.cu#L1146) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1577](../../solver/particles.cu#L1577) | [`unpack_particle_injection()`](../../solver/particles.cu#L1577) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1626](../../solver/particles.cu#L1626) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1672](../../solver/particles.cu#L1672) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:30](../../solver/pressure.cu#L30) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:495](../../solver/pressure.cu#L495) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L488) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:589](../../solver/pressure.cu#L589) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:607](../../solver/pressure.cu#L607) | [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L598) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:866](../../solver/pressure.cu#L866) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:17](../../solver/scene_device.cuh#L17) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:30](../../solver/scene_device.cuh#L30) | [`trace_cone_distance()`](../../solver/scene_device.cuh#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:36](../../solver/scene_device.cuh#L36) | [`trace_capsule_distance()`](../../solver/scene_device.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:120](../../solver/scene_device.cuh#L120) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:236](../../solver/scene_device.cuh#L236) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:308](../../solver/scene_device.cuh#L308) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:34](../../solver/shape.cuh#L34) | [`signed_distance_box()`](../../solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:54](../../solver/shape.cuh#L54) | [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:59](../../solver/shape.cuh#L59) | [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:69](../../solver/shape.cuh#L69) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:144](../../solver/shape.cuh#L144) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:205](../../solver/shape.cuh#L205) | [`signed_distance_tube()`](../../solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:241](../../solver/vorticles.cu#L241) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:187](../../solver/math.cuh#L187) | [`clamp()`](../../solver/math.cuh#L187) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:197](../../solver/math.cuh#L197) | [`max()`](../../solver/math.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:198](../../solver/math.cuh#L198) | [`max()`](../../solver/math.cuh#L198) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:199](../../solver/math.cuh#L199) | [`clamp()`](../../solver/math.cuh#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:209](../../solver/math.cuh#L209) | [`max()`](../../solver/math.cuh#L209) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:210](../../solver/math.cuh#L210) | [`max()`](../../solver/math.cuh#L210) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:211](../../solver/math.cuh#L211) | [`clamp()`](../../solver/math.cuh#L211) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:222](../../solver/math.cuh#L222) | [`max()`](../../solver/math.cuh#L222) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:223](../../solver/math.cuh#L223) | [`clamp()`](../../solver/math.cuh#L223) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:234](../../solver/math.cuh#L234) | [`max()`](../../solver/math.cuh#L234) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:235](../../solver/math.cuh#L235) | [`clamp()`](../../solver/math.cuh#L235) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:261](../../solver/math.cuh#L261) | [`max()`](../../solver/math.cuh#L261) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `clamp()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:211](../../solver/advection.cu#L211) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:336](../../solver/advection.cu#L336) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:490](../../solver/advection.cu#L490) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:608](../../solver/advection.cu#L608) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:726](../../solver/advection.cu#L726) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:87](../../solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:360](../../solver/forces.cu#L360) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:520](../../solver/forces.cu#L520) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:200](../../headless/runtime/volume_process.cu#L200) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:440](../../headless/runtime/volume_process.cu#L440) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:136](../../solver/particles.cu#L136) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:162](../../solver/particles.cu#L162) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:186](../../solver/particles.cu#L186) | [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L183) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:202](../../solver/particles.cu#L202) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:977](../../solver/particles.cu#L977) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1258](../../solver/particles.cu#L1258) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1574](../../solver/particles.cu#L1574) | [`pack_particle_injection()`](../../solver/particles.cu#L1569) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1593](../../solver/particles.cu#L1593) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:20](../../solver/scene_device.cuh#L20) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:53](../../solver/scene_device.cuh#L53) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:67](../../solver/scene_device.cuh#L67) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:241](../../solver/scene_device.cuh#L241) | [`simplex_fade()`](../../solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:247](../../solver/scene_device.cuh#L247) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:411](../../solver/scene_device.cuh#L411) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:48](../../solver/shape.cuh#L48) | [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:325](../../solver/vorticles.cu#L325) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:192](../../solver/math.cuh#L192) | [`smoothstep()`](../../solver/math.cuh#L191) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:224](../../solver/math.cuh#L224) | [`clamp()`](../../solver/math.cuh#L224) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `fract()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:98](../../solver/advection.cu#L98) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:224](../../solver/advection.cu#L224) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:891](../../solver/advection.cu#L891) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:255](../../solver/forces.cu#L255) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:314](../../solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:37](../../solver/particles.cu#L37) | [`particle_noise_hash()`](../../solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:46](../../solver/particles.cu#L46) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:873](../../solver/particles.cu#L873) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1148](../../solver/particles.cu#L1148) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:333](../../solver/scene_device.cuh#L333) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:18](../../solver/shape.cuh#L18) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:183](../../solver/shape.cuh#L183) | [`signed_distance_spiral()`](../../solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:213](../../solver/math.cuh#L213) | [`fract()`](../../solver/math.cuh#L213) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:226](../../solver/math.cuh#L226) | [`fract()`](../../solver/math.cuh#L226) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `mix()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:590](../../solver/collision.cu#L590) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:260](../../solver/forces.cu#L260) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:347](../../solver/forces.cu#L347) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:478](../../solver/forces.cu#L478) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:260](../../headless/runtime/volume_process.cu#L260) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:321](../../headless/runtime/volume_process.cu#L321) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:108](../../solver/particles.cu#L108) | [`clump_hash()`](../../solver/particles.cu#L98) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:392](../../solver/particles.cu#L392) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1443](../../solver/particles.cu#L1443) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1596](../../solver/particles.cu#L1596) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1677](../../solver/particles.cu#L1677) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:672](../../solver/pressure.cu#L672) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:735](../../solver/pressure.cu#L735) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:768](../../solver/pressure.cu#L768) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:805](../../solver/pressure.cu#L805) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1434](../../solver/pressure.cu#L1434) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:336](../../solver/scene_device.cuh#L336) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:20](../../solver/shape.cuh#L20) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:90](../../solver/shape.cuh#L90) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:70](../../solver/vorticles.cu#L70) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `step()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:314](../../solver/forces.cu#L314) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:369](../../solver/forces.cu#L369) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:233](../../solver/scene_device.cuh#L233) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:198](../../solver/shape.cuh#L198) | [`signed_distance_tube()`](../../solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `smoothstep()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:743](../../solver/advection.cu#L743) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:313](../../solver/forces.cu#L313) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:544](../../solver/forces.cu#L544) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:88](../../solver/shape.cuh#L88) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `abs()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:741](../../solver/advection.cu#L741) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:64](../../solver/diffusion.cu#L64) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:503](../../solver/forces.cu#L503) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:123](../../solver/particles.cu#L123) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:161](../../solver/particles.cu#L161) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:391](../../solver/particles.cu#L391) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1240](../../solver/particles.cu#L1240) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1597](../../solver/particles.cu#L1597) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:18](../../solver/scene_device.cuh#L18) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:388](../../solver/scene_device.cuh#L388) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:33](../../solver/shape.cuh#L33) | [`signed_distance_box()`](../../solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:58](../../solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:69](../../solver/shape.cuh#L69) | [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:111](../../solver/shape.cuh#L111) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:80](../../solver/vorticles.cu#L80) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:325](../../solver/vorticles.cu#L325) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:201](../../solver/math.cuh#L201) | [`abs()`](../../solver/math.cuh#L201) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:214](../../solver/math.cuh#L214) | [`abs()`](../../solver/math.cuh#L214) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `floor()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:97](../../solver/advection.cu#L97) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:223](../../solver/advection.cu#L223) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:870](../../solver/advection.cu#L870) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:256](../../solver/forces.cu#L256) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:223](../../headless/runtime/volume_process.cu#L223) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:46](../../solver/particles.cu#L46) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:593](../../solver/pressure.cu#L593) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1039](../../solver/pressure.cu#L1039) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1282](../../solver/pressure.cu#L1282) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:230](../../solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:258](../../solver/scene_device.cuh#L258) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:276](../../solver/scene_device.cuh#L276) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:332](../../solver/scene_device.cuh#L332) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:17](../../solver/shape.cuh#L17) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `dot()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:36](../../solver/particles.cu#L36) | [`particle_noise_hash()`](../../solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:136](../../solver/particles.cu#L136) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:162](../../solver/particles.cu#L162) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:178](../../solver/particles.cu#L178) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:922](../../solver/particles.cu#L922) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1218](../../solver/particles.cu#L1218) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:13](../../solver/scene_device.cuh#L13) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:67](../../solver/scene_device.cuh#L67) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:230](../../solver/scene_device.cuh#L230) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:240](../../solver/scene_device.cuh#L240) | [`simplex_fade()`](../../solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:246](../../solver/scene_device.cuh#L246) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:262](../../solver/scene_device.cuh#L262) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:280](../../solver/scene_device.cuh#L280) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:381](../../solver/scene_device.cuh#L381) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:37](../../solver/shape.cuh#L37) | [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:48](../../solver/shape.cuh#L48) | [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:99](../../solver/shape.cuh#L99) | [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:176](../../solver/shape.cuh#L176) | [`signed_distance_ellipsoid()`](../../solver/shape.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:187](../../solver/shape.cuh#L187) | [`signed_distance_spiral()`](../../solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:21](../../solver/vorticles.cu#L21) | [`vorticle_length()`](../../solver/vorticles.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:22](../../solver/vorticles.cu#L22) | [`vorticle_normalize()`](../../solver/vorticles.cu#L22) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:203](../../solver/math.cuh#L203) | [`length()`](../../solver/math.cuh#L203) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:216](../../solver/math.cuh#L216) | [`length()`](../../solver/math.cuh#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:467](../../solver/math.cuh#L467) | [`operator*()`](../../solver/math.cuh#L467) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:476](../../solver/math.cuh#L476) | [`operator*()`](../../solver/math.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:485](../../solver/math.cuh#L485) | [`operator*()`](../../solver/math.cuh#L485) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `length()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:742](../../solver/advection.cu#L742) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:106](../../solver/collision.cu#L106) | [`workgroup_collision_signed_distance_distance_op()`](../../solver/collision.cu#L52) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:293](../../solver/collision.cu#L293) | [`prepare_collision_signed_distance_distance_op()`](../../solver/collision.cu#L239) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:89](../../solver/forces.cu#L89) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:149](../../solver/forces.cu#L149) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:444](../../solver/forces.cu#L444) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:91](../../headless/runtime/volume_process.cu#L91) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:476](../../headless/runtime/volume_process.cu#L476) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:124](../../solver/particles.cu#L124) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L116) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:138](../../solver/particles.cu#L138) | [`signed_distance_capsule_particles()`](../../solver/particles.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:158](../../solver/particles.cu#L158) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:175](../../solver/particles.cu#L175) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:903](../../solver/particles.cu#L903) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1179](../../solver/particles.cu#L1179) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1592](../../solver/particles.cu#L1592) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:103](../../solver/scene.cu#L103) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:43](../../solver/scene_device.cuh#L43) | [`distance_particle_impacts()`](../../solver/scene_device.cuh#L38) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:52](../../solver/scene_device.cuh#L52) | [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:69](../../solver/scene_device.cuh#L69) | [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L60) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:135](../../solver/scene_device.cuh#L135) | [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:373](../../solver/scene_device.cuh#L373) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:34](../../solver/shape.cuh#L34) | [`signed_distance_box()`](../../solver/shape.cuh#L32) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:49](../../solver/shape.cuh#L49) | [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:53](../../solver/shape.cuh#L53) | [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:58](../../solver/shape.cuh#L58) | [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:94](../../solver/shape.cuh#L94) | [`signed_distance_sphere()`](../../solver/shape.cuh#L94) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:96](../../solver/shape.cuh#L96) | [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:124](../../solver/shape.cuh#L124) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:194](../../solver/shape.cuh#L194) | [`signed_distance_torus()`](../../solver/shape.cuh#L193) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `greater_equal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:946](../../solver/advection.cu#L946) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:228](../../solver/collision.cu#L228) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:37](../../solver/pressure.cu#L37) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:673](../../solver/pressure.cu#L673) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:736](../../solver/pressure.cu#L736) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:769](../../solver/pressure.cu#L769) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:806](../../solver/pressure.cu#L806) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:812](../../solver/pressure.cu#L812) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1052](../../solver/pressure.cu#L1052) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1280](../../solver/pressure.cu#L1280) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1288](../../solver/pressure.cu#L1288) | [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1287) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1296](../../solver/pressure.cu#L1296) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1580](../../solver/pressure.cu#L1580) | [`copy_pressure()`](../../solver/pressure.cu#L1578) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1585](../../solver/pressure.cu#L1585) | [`accumulate_pressure()`](../../solver/pressure.cu#L1583) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:227](../../solver/pressure.cu#L227) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `any()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:946](../../solver/advection.cu#L946) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:228](../../solver/collision.cu#L228) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:74](../../solver/forces.cu#L74) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:914](../../solver/particles.cu#L914) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:37](../../solver/pressure.cu#L37) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:227](../../solver/pressure.cu#L227) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:478](../../solver/pressure.cu#L478) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:550](../../solver/pressure.cu#L550) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:673](../../solver/pressure.cu#L673) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:736](../../solver/pressure.cu#L736) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:769](../../solver/pressure.cu#L769) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:806](../../solver/pressure.cu#L806) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:812](../../solver/pressure.cu#L812) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1052](../../solver/pressure.cu#L1052) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1177](../../solver/pressure.cu#L1177) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1280](../../solver/pressure.cu#L1280) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1288](../../solver/pressure.cu#L1288) | [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1287) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1296](../../solver/pressure.cu#L1296) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1435](../../solver/pressure.cu#L1435) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1580](../../solver/pressure.cu#L1580) | [`copy_pressure()`](../../solver/pressure.cu#L1578) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1585](../../solver/pressure.cu#L1585) | [`accumulate_pressure()`](../../solver/pressure.cu#L1583) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `exp()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:50](../../solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:368](../../solver/forces.cu#L368) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `equal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:74](../../solver/forces.cu#L74) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:227](../../solver/pressure.cu#L227) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:478](../../solver/pressure.cu#L478) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:550](../../solver/pressure.cu#L550) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1177](../../solver/pressure.cu#L1177) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1435](../../solver/pressure.cu#L1435) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `less_equal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:673](../../solver/pressure.cu#L673) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:736](../../solver/pressure.cu#L736) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:769](../../solver/pressure.cu#L769) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:806](../../solver/pressure.cu#L806) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `greater()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:226](../../solver/forces.cu#L226) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `less()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:946](../../solver/advection.cu#L946) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:226](../../solver/forces.cu#L226) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `all()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:226](../../solver/forces.cu#L226) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `cross()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:191](../../solver/forces.cu#L191) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:904](../../solver/particles.cu#L904) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:385](../../solver/scene_device.cuh#L385) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `pack_half()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:913](../../solver/advection.cu#L913) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:370](../../solver/collision.cu#L370) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:414](../../solver/collision.cu#L414) | [`prepare_collision_encode()`](../../solver/collision.cu#L414) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:40](../../solver/diffusion.cu#L40) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:89](../../solver/forces.cu#L89) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:973](../../solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1148](../../solver/particles.cu#L1148) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:131](../../solver/pressure.cu#L131) | [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:136](../../solver/pressure.cu#L136) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:585](../../solver/pressure.cu#L585) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1040](../../solver/pressure.cu#L1040) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1283](../../solver/pressure.cu#L1283) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:445](../../solver/scene_device.cuh#L445) | [`collider_closest()`](../../solver/scene_device.cuh#L432) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `unpack_half()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:354](../../solver/advection.cu#L354) | [`advect_unpack_b()`](../../solver/advection.cu#L348) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:363](../../solver/advection.cu#L363) | [`advect_unpack_ab3()`](../../solver/advection.cu#L357) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:373](../../solver/advection.cu#L373) | [`advect_unpack_ab()`](../../solver/advection.cu#L367) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:373](../../solver/collision.cu#L373) | [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:438](../../solver/collision.cu#L438) | [`prepare_collision_decode()`](../../solver/collision.cu#L436) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:66](../../solver/diffusion.cu#L66) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:93](../../solver/forces.cu#L93) | [`vorticity_confinement_decode()`](../../solver/forces.cu#L91) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:973](../../solver/particles.cu#L973) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1146](../../solver/particles.cu#L1146) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1608](../../solver/particles.cu#L1608) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:140](../../solver/pressure.cu#L140) | [`divergence_decode()`](../../solver/pressure.cu#L138) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:144](../../solver/pressure.cu#L144) | [`divergence_decode4()`](../../solver/pressure.cu#L142) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:596](../../solver/pressure.cu#L596) | [`corner_sor_decode()`](../../solver/pressure.cu#L596) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1042](../../solver/pressure.cu#L1042) | [`corner_residual_decode()`](../../solver/pressure.cu#L1042) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1285](../../solver/pressure.cu#L1285) | [`vertex_correction_decode()`](../../solver/pressure.cu#L1285) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:301](../../solver/scene_device.cuh#L301) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `unpack_unorm()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:593](../../solver/pressure.cu#L593) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1039](../../solver/pressure.cu#L1039) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1282](../../solver/pressure.cu#L1282) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `extract_bits()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:838](../../solver/pressure.cu#L838) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×70 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1345](../../solver/pressure.cu#L1345) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `sqrt()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:16](../../solver/scene_device.cuh#L16) | [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L11) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:390](../../solver/scene_device.cuh#L390) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:52](../../solver/shape.cuh#L52) | [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:98](../../solver/shape.cuh#L98) | [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `to_int4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:17](../../solver/shape.cuh#L17) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:378](../../solver/math.cuh#L378) | [`swizzle()`](../../solver/math.cuh#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `component()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:652](../../headless/runtime/volume_process.cu#L652) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:33](../../solver/diffusion.cu#L33) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:80](../../solver/diffusion.cu#L80) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:503](../../solver/forces.cu#L503) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×28 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:240](../../headless/runtime/volume_process.cu#L240) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:487](../../headless/runtime/volume_process.cu#L487) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:58](../../solver/particles.cu#L58) | [`particle_noise()`](../../solver/particles.cu#L39) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:249](../../solver/scene_device.cuh#L249) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:262](../../solver/scene_device.cuh#L262) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:280](../../solver/scene_device.cuh#L280) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [math.cuh:266](../../solver/math.cuh#L266) | [`swizzle()`](../../solver/math.cuh#L265) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:270](../../solver/math.cuh#L270) | [`swizzle()`](../../solver/math.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:274](../../solver/math.cuh#L274) | [`swizzle()`](../../solver/math.cuh#L273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:281](../../solver/math.cuh#L281) | [`swizzle()`](../../solver/math.cuh#L280) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:285](../../solver/math.cuh#L285) | [`swizzle()`](../../solver/math.cuh#L284) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:289](../../solver/math.cuh#L289) | [`swizzle()`](../../solver/math.cuh#L288) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:298](../../solver/math.cuh#L298) | [`swizzle()`](../../solver/math.cuh#L297) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:302](../../solver/math.cuh#L302) | [`swizzle()`](../../solver/math.cuh#L301) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:306](../../solver/math.cuh#L306) | [`swizzle()`](../../solver/math.cuh#L305) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:327](../../solver/math.cuh#L327) | [`swizzle()`](../../solver/math.cuh#L326) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:331](../../solver/math.cuh#L331) | [`swizzle()`](../../solver/math.cuh#L330) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:335](../../solver/math.cuh#L335) | [`swizzle()`](../../solver/math.cuh#L334) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:341](../../solver/math.cuh#L341) | [`swizzle()`](../../solver/math.cuh#L340) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:345](../../solver/math.cuh#L345) | [`swizzle()`](../../solver/math.cuh#L344) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:349](../../solver/math.cuh#L349) | [`swizzle()`](../../solver/math.cuh#L348) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:355](../../solver/math.cuh#L355) | [`swizzle()`](../../solver/math.cuh#L354) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:359](../../solver/math.cuh#L359) | [`swizzle()`](../../solver/math.cuh#L358) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:363](../../solver/math.cuh#L363) | [`swizzle()`](../../solver/math.cuh#L362) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:384](../../solver/math.cuh#L384) | [`swizzle()`](../../solver/math.cuh#L383) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:388](../../solver/math.cuh#L388) | [`swizzle()`](../../solver/math.cuh#L387) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:392](../../solver/math.cuh#L392) | [`swizzle()`](../../solver/math.cuh#L391) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:398](../../solver/math.cuh#L398) | [`swizzle()`](../../solver/math.cuh#L397) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:402](../../solver/math.cuh#L402) | [`swizzle()`](../../solver/math.cuh#L401) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:406](../../solver/math.cuh#L406) | [`swizzle()`](../../solver/math.cuh#L405) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| [math.cuh:412](../../solver/math.cuh#L412) | [`swizzle()`](../../solver/math.cuh#L411) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [math.cuh:416](../../solver/math.cuh#L416) | [`swizzle()`](../../solver/math.cuh#L415) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| [math.cuh:420](../../solver/math.cuh#L420) | [`swizzle()`](../../solver/math.cuh#L419) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `swizzle()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:414](../../solver/collision.cu#L414) | [`prepare_collision_encode()`](../../solver/collision.cu#L414) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:546](../../solver/collision.cu#L546) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:40](../../solver/diffusion.cu#L40) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:454](../../solver/forces.cu#L454) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:454](../../headless/runtime/volume_process.cu#L454) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×13 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:145](../../solver/particles.cu#L145) | [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L140) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:158](../../solver/particles.cu#L158) | [`signed_distance_cone()`](../../solver/particles.cu#L148) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:175](../../solver/particles.cu#L175) | [`signed_distance_cone_rounded()`](../../solver/particles.cu#L166) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:194](../../solver/particles.cu#L194) | [`get_spawned_pos_capsule()`](../../solver/particles.cu#L192) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:203](../../solver/particles.cu#L203) | [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:237](../../solver/particles.cu#L237) | [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L231) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:253](../../solver/particles.cu#L253) | [`spawn_on_surface_capsule()`](../../solver/particles.cu#L247) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:269](../../solver/particles.cu#L269) | [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:285](../../solver/particles.cu#L285) | [`spawn_on_surface_cone()`](../../solver/particles.cu#L279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:301](../../solver/particles.cu#L301) | [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L295) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:521](../../solver/particles.cu#L521) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1161](../../solver/particles.cu#L1161) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1677](../../solver/particles.cu#L1677) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:233](../../solver/scene_device.cuh#L233) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:259](../../solver/scene_device.cuh#L259) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:277](../../solver/scene_device.cuh#L277) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `sin()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:260](../../solver/forces.cu#L260) | [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L249) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:37](../../solver/particles.cu#L37) | [`particle_noise_hash()`](../../solver/particles.cu#L31) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:111](../../solver/shape.cuh#L111) | [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `set_swizzle()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:212](../../solver/forces.cu#L212) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:429](../../solver/forces.cu#L429) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:558](../../headless/runtime/volume_process.cu#L558) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1655](../../solver/particles.cu#L1655) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:19](../../solver/shape.cuh#L19) | [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `log2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:151](../../solver/forces.cu#L151) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:445](../../solver/forces.cu#L445) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `mod()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:199](../../solver/shape.cuh#L199) | [`signed_distance_tube()`](../../solver/shape.cuh#L197) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `pow()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:608](../../solver/forces.cu#L608) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:454](../../headless/runtime/volume_process.cu#L454) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:412](../../solver/scene_device.cuh#L412) | [`evaluate_force()`](../../solver/scene_device.cuh#L292) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix3::Matrix3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:51](../../solver/collision.cu#L51) | [`File scope`](../../solver/collision.cu#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:238](../../solver/collision.cu#L238) | [`File scope`](../../solver/collision.cu#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:36](../../headless/runtime/volume_process.cu#L36) | [`File scope`](../../headless/runtime/volume_process.cu#L36) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:10](../../solver/scene_device.cuh#L10) | [`File scope`](../../solver/scene_device.cuh#L10) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix3::operator[]`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:287](../../solver/scene_device.cuh#L287) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [math.cuh:467](../../solver/math.cuh#L467) | [`operator*()`](../../solver/math.cuh#L467) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `Matrix4x3::Matrix4x3()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:236](../../solver/scene_device.cuh#L236) | [`simplex_coordinates()`](../../solver/scene_device.cuh#L229) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix4x3::operator[]`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:240](../../solver/scene_device.cuh#L240) | [`simplex_fade()`](../../solver/scene_device.cuh#L238) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:246](../../solver/scene_device.cuh#L246) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×20 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:257](../../solver/scene_device.cuh#L257) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:275](../../solver/scene_device.cuh#L275) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |
| [math.cuh:476](../../solver/math.cuh#L476) | [`operator*()`](../../solver/math.cuh#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×12 |

### `Matrix3x4::Matrix3x4()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:249](../../solver/scene_device.cuh#L249) | [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L244) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Matrix3x4::operator[]`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:262](../../solver/scene_device.cuh#L262) | [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L251) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene_device.cuh:280](../../solver/scene_device.cuh#L280) | [`curl_simplex()`](../../solver/scene_device.cuh#L269) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| [math.cuh:485](../../solver/math.cuh#L485) | [`operator*()`](../../solver/math.cuh#L485) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `native_reciprocal()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:244](../../headless/runtime/volume_process.cu#L244) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:446](../../headless/runtime/volume_process.cu#L446) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:175](../../solver/shape.cuh#L175) | [`signed_distance_ellipsoid()`](../../solver/shape.cuh#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:186](../../solver/shape.cuh#L186) | [`signed_distance_spiral()`](../../solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:324](../../solver/vorticles.cu#L324) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [math.cuh:505](../../solver/math.cuh#L505) | [`native_atan2()`](../../solver/math.cuh#L491) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `native_atan2()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/shape.cuh:183](../../solver/shape.cuh#L183) | [`signed_distance_spiral()`](../../solver/shape.cuh#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
