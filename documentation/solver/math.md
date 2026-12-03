# Math

The header provides host/device vector conversions, componentwise arithmetic, lane selection, interpolation and matrix products. Device-only routines also handle packed data and selected single-precision approximations. Read the overload's signature when changing the lane count or the scalar type. [Math header](../../solver/math.cuh)

| Operation | Representation or convention |
| --- | --- |
| `swizzle<A, …>` and `set_swizzle<A, …>` | Compile-time lane indices select or replace components. The named helpers include `xyz`, `xw` and `zxyw`. |
| `pack_half` and `unpack_half` | Two FP16 values per word, X in the low 16 bits and Y in the high 16. Packing uses round-to-nearest. Surface stores in the grid module use round-toward-zero. |
| `unpack_unorm` | Unpacks four bytes in low-to-high order and divides by 255. |
| Matrix products | The overloads multiply `Matrix3 * float3`, `Matrix4x3 * float4` and `float4 * Matrix3x4`. Each returns a `float3`. Indexing selects a column. |
| `native_reciprocal`, `native_atan2` | The reciprocal uses the PTX approximate, flush-to-zero FP32 instruction. The angle routine uses a rational approximation and quadrant correction. |

[Packing](../../solver/math.cuh#L248) · [Matrix overloads](../../solver/math.cuh#L452) · [Device approximations](../../solver/math.cuh#L470) · [Surface conversion](grid_device.md)

## `Matrix3`

A column-major 3 by 3 matrix. [Declaration](../../solver/math.cuh#L452)

```cpp
struct Matrix3 {
    float3 columns[3];
    __host__ __device__ float3& operator[](int i) { return columns[i]; }
    __host__ __device__ const float3& operator[](int i) const { return columns[i]; }
};
```

| Member | Selected use sites |
| --- | --- |
| [`columns`](../../solver/math.cuh#L453) | [`Matrix3::operator[]`](../../solver/math.cuh#L454) · [`Matrix3::operator[]`](../../solver/math.cuh#L455) |

## `Matrix4x3`

Stores four `float3` columns for affine transforms. [Declaration](../../solver/math.cuh#L458)

```cpp
struct Matrix4x3 {
    float3 columns[4];
    __host__ __device__ float3& operator[](int i) { return columns[i]; }
    __host__ __device__ const float3& operator[](int i) const { return columns[i]; }
};
```

| Member | Selected use sites |
| --- | --- |
| [`columns`](../../solver/math.cuh#L459) | [`Matrix4x3::operator[]`](../../solver/math.cuh#L460) · [`Matrix4x3::operator[]`](../../solver/math.cuh#L461) |

## `Matrix3x4`

Stores three `float4` columns. [Declaration](../../solver/math.cuh#L464)

```cpp
struct Matrix3x4 {
    float4 columns[3];
    __host__ __device__ float4& operator[](int i) { return columns[i]; }
    __host__ __device__ const float4& operator[](int i) const { return columns[i]; }
};
```

| Member | Selected use sites |
| --- | --- |
| [`columns`](../../solver/math.cuh#L465) | [`Matrix3x4::operator[]`](../../solver/math.cuh#L466) · [`Matrix3x4::operator[]`](../../solver/math.cuh#L467) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `to_float2()`

[math.cuh:11](../../solver/math.cuh#L11) · [math.cuh:12](../../solver/math.cuh#L12) · [math.cuh:13](../../solver/math.cuh#L13) · [math.cuh:14](../../solver/math.cuh#L14)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L367) | [solver/advection.cu:480](../../solver/advection.cu#L480) | Call | 2 |
| [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L187) | [solver/collision.cu:206](../../solver/collision.cu#L206) | Call | 1 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:40](../../solver/diffusion.cu#L40) | Call | 2 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:90](../../solver/forces.cu#L90) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:451](../../solver/forces.cu#L451) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L37) | [solver/math.cuh:37](../../solver/math.cuh#L37) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L38) | [solver/math.cuh:38](../../solver/math.cuh#L38) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L40) | [solver/math.cuh:40](../../solver/math.cuh#L40) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L41) | [solver/math.cuh:41](../../solver/math.cuh#L41) | Call | 1 |
| [`operator/`](../../solver/math.cuh#L43) | [solver/math.cuh:43](../../solver/math.cuh#L43) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L117) | [solver/math.cuh:117](../../solver/math.cuh#L117) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L118) | [solver/math.cuh:118](../../solver/math.cuh#L118) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L119) | [solver/math.cuh:119](../../solver/math.cuh#L119) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L120) | [solver/math.cuh:120](../../solver/math.cuh#L120) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L121) | [solver/math.cuh:121](../../solver/math.cuh#L121) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L122) | [solver/math.cuh:122](../../solver/math.cuh#L122) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L123) | [solver/math.cuh:123](../../solver/math.cuh#L123) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L124) | [solver/math.cuh:124](../../solver/math.cuh#L124) | Call | 1 |
| [`max()`](../../solver/math.cuh#L197) | [solver/math.cuh:197](../../solver/math.cuh#L197) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L308) | [solver/math.cuh:309](../../solver/math.cuh#L309) | Call | 1 |
| [`get_spawned_pos_cone()`](../../solver/particles.cu#L249) | [solver/particles.cu:252](../../solver/particles.cu#L252) | Call | 1 |
| [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L256) | [solver/particles.cu:260](../../solver/particles.cu#L260) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:564](../../solver/particles.cu#L564) | Call | 2 |
| [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | [solver/pressure.cu:131](../../solver/pressure.cu#L131) | Call | 1 |
| [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | [solver/pressure.cu:136](../../solver/pressure.cu#L136) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:106](../../solver/scene_device.cuh#L106) | Call | 6 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:422](../../solver/scene_device.cuh#L422) | Call | 2 |
| [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | [solver/shape.cuh:53](../../solver/shape.cuh#L53) | Call | 1 |
| [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | [solver/shape.cuh:58](../../solver/shape.cuh#L58) | Call | 1 |
| [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | [solver/shape.cuh:96](../../solver/shape.cuh#L96) | Call | 1 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:132](../../solver/shape.cuh#L132) | Call | 2 |
| [`signed_distance_torus()`](../../solver/shape.cuh#L194) | [solver/shape.cuh:195](../../solver/shape.cuh#L195) | Call | 1 |

### `to_float3()`

[math.cuh:15](../../solver/math.cuh#L15) · [math.cuh:16](../../solver/math.cuh#L16) · [math.cuh:17](../../solver/math.cuh#L17) · [math.cuh:18](../../solver/math.cuh#L18) · [math.cuh:19](../../solver/math.cuh#L19)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`cubic_weights()`](../../solver/advection.cu#L33) | [solver/advection.cu:69](../../solver/advection.cu#L69) | Call | 2 |
| [`advect_unpack_ab3()`](../../solver/advection.cu#L347) | [solver/advection.cu:355](../../solver/advection.cu#L355) | Call | 1 |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:745](../../solver/advection.cu#L745) | Call | 2 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:844](../../solver/advection.cu#L844) | Call | 9 |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:116](../../solver/collision.cu#L116) | Call | 1 |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:131](../../solver/collision.cu#L131) | Call | 3 |
| [`prepare_collision_get_collider_velocity()`](../../solver/collision.cu#L170) | [solver/collision.cu:177](../../solver/collision.cu#L177) | Call | 1 |
| [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L187) | [solver/collision.cu:194](../../solver/collision.cu#L194) | Call | 1 |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:236](../../solver/collision.cu#L236) | Call | 17 |
| [`velocity_reduction()`](../../solver/forces.cu#L31) | [solver/forces.cu:38](../../solver/forces.cu#L38) | Call | 10 |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:60](../../solver/forces.cu#L60) | Call | 9 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:89](../../solver/forces.cu#L89) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:148](../../solver/forces.cu#L148) | Call | 20 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:271](../../solver/forces.cu#L271) | Call | 3 |
| [`inject_get_emitter_velocity()`](../../solver/forces.cu#L318) | [solver/forces.cu:325](../../solver/forces.cu#L325) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:408](../../solver/forces.cu#L408) | Call | 18 |
| [`Forces::apply_vorticity()`](../../solver/forces.cu#L663) | [solver/forces.cu:664](../../solver/forces.cu#L664) | Call | 2 |
| [`sample_offset()`](../../solver/grid_device.cuh#L34) | [solver/grid_device.cuh:35](../../solver/grid_device.cuh#L35) | Call | 2 |
| [`operator+`](../../solver/math.cuh#L46) | [solver/math.cuh:46](../../solver/math.cuh#L46) | Call | 1 |
| [`operator+`](../../solver/math.cuh#L47) | [solver/math.cuh:47](../../solver/math.cuh#L47) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L53) | [solver/math.cuh:53](../../solver/math.cuh#L53) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L54) | [solver/math.cuh:54](../../solver/math.cuh#L54) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L60) | [solver/math.cuh:60](../../solver/math.cuh#L60) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L61) | [solver/math.cuh:61](../../solver/math.cuh#L61) | Call | 1 |
| [`operator/`](../../solver/math.cuh#L67) | [solver/math.cuh:67](../../solver/math.cuh#L67) | Call | 1 |
| [`operator/`](../../solver/math.cuh#L68) | [solver/math.cuh:68](../../solver/math.cuh#L68) | Call | 1 |
| [`operator+`](../../solver/math.cuh#L139) | [solver/math.cuh:139](../../solver/math.cuh#L139) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L140) | [solver/math.cuh:140](../../solver/math.cuh#L140) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L141) | [solver/math.cuh:141](../../solver/math.cuh#L141) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L142) | [solver/math.cuh:142](../../solver/math.cuh#L142) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L143) | [solver/math.cuh:143](../../solver/math.cuh#L143) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L144) | [solver/math.cuh:144](../../solver/math.cuh#L144) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L145) | [solver/math.cuh:145](../../solver/math.cuh#L145) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L146) | [solver/math.cuh:146](../../solver/math.cuh#L146) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L147) | [solver/math.cuh:147](../../solver/math.cuh#L147) | Call | 1 |
| [`max()`](../../solver/math.cuh#L209) | [solver/math.cuh:209](../../solver/math.cuh#L209) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L312) | [solver/math.cuh:313](../../solver/math.cuh#L313) | Call | 1 |
| [`particle_noise()`](../../solver/particles.cu#L83) | [solver/particles.cu:113](../../solver/particles.cu#L113) | Call | 1 |
| [`clump_hash()`](../../solver/particles.cu#L142) | [solver/particles.cu:151](../../solver/particles.cu#L151) | Call | 2 |
| [`signed_distance_rounded_box()`](../../solver/particles.cu#L160) | [solver/particles.cu:166](../../solver/particles.cu#L166) | Call | 1 |
| [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L227) | [solver/particles.cu:228](../../solver/particles.cu#L228) | Call | 1 |
| [`get_spawned_pos_capsule()`](../../solver/particles.cu#L235) | [solver/particles.cu:236](../../solver/particles.cu#L236) | Call | 1 |
| [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L241) | [solver/particles.cu:242](../../solver/particles.cu#L242) | Call | 2 |
| [`get_spawned_pos_cone()`](../../solver/particles.cu#L249) | [solver/particles.cu:250](../../solver/particles.cu#L250) | Call | 2 |
| [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L256) | [solver/particles.cu:257](../../solver/particles.cu#L257) | Call | 3 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:391](../../solver/particles.cu#L391) | Call | 23 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:967](../../solver/particles.cu#L967) | Call | 2 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1080](../../solver/particles.cu#L1080) | Call | 10 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1403](../../solver/particles.cu#L1403) | Call | 2 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1441](../../solver/particles.cu#L1441) | Call | 2 |
| [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | [solver/pressure.cu:130](../../solver/pressure.cu#L130) | Call | 1 |
| [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | [solver/pressure.cu:134](../../solver/pressure.cu#L134) | Call | 1 |
| [`divergence_decode()`](../../solver/pressure.cu#L138) | [solver/pressure.cu:140](../../solver/pressure.cu#L140) | Call | 1 |
| [`gradient()`](../../solver/pressure.cu#L258) | [solver/pressure.cu:317](../../solver/pressure.cu#L317) | Call | 1 |
| [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | [solver/scene.cu:82](../../solver/scene.cu#L82) | Call | 3 |
| [`trace_cone_distance()`](../../solver/scene_device.cuh#L28) | [solver/scene_device.cuh:31](../../solver/scene_device.cuh#L31) | Call | 1 |
| [`trace_capsule_distance()`](../../solver/scene_device.cuh#L34) | [solver/scene_device.cuh:37](../../solver/scene_device.cuh#L37) | Call | 1 |
| [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L49) | [solver/scene_device.cuh:51](../../solver/scene_device.cuh#L51) | Call | 1 |
| [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L62) | [solver/scene_device.cuh:64](../../solver/scene_device.cuh#L64) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:80](../../solver/scene_device.cuh#L80) | Call | 6 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:247](../../solver/scene_device.cuh#L247) | Call | 2 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:280](../../solver/scene_device.cuh#L280) | Call | 3 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:298](../../solver/scene_device.cuh#L298) | Call | 3 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:330](../../solver/scene_device.cuh#L330) | Call | 3 |
| [`collider_closest()`](../../solver/scene_device.cuh#L453) | [solver/scene_device.cuh:458](../../solver/scene_device.cuh#L458) | Call | 3 |
| [`collider_velocity()`](../../solver/scene_device.cuh#L488) | [solver/scene_device.cuh:490](../../solver/scene_device.cuh#L490) | Call | 1 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:19](../../solver/shape.cuh#L19) | Call | 3 |
| [`qconj()`](../../solver/shape.cuh#L25) | [solver/shape.cuh:25](../../solver/shape.cuh#L25) | Call | 1 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:105](../../solver/shape.cuh#L105) | Call | 1 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:60](../../solver/vorticles.cu#L60) | Call | 11 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:293](../../solver/vorticles.cu#L293) | Call | 6 |
| [`bake_distance()`](../../app/simulation/mesh_volume.cu#L52) | [app/simulation/mesh_volume.cu:55](../../app/simulation/mesh_volume.cu#L55) | Call | 1 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:108](../../app/simulation/mesh_volume.cu#L108) | Call | 5 |
| [`process()`](../../app/simulation/volume_process.cu#L25) | [app/simulation/volume_process.cu:29](../../app/simulation/volume_process.cu#L29) | Call | 5 |

### `to_float4()`

[math.cuh:20](../../solver/math.cuh#L20) · [math.cuh:21](../../solver/math.cuh#L21) · [math.cuh:22](../../solver/math.cuh#L22)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:336](../../solver/advection.cu#L336) | Call | 2 |
| [`advect_unpack_ab()`](../../solver/advection.cu#L357) | [solver/advection.cu:365](../../solver/advection.cu#L365) | Call | 1 |
| [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L603) | [solver/advection.cu:716](../../solver/advection.cu#L716) | Call | 2 |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:747](../../solver/advection.cu#L747) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:910](../../solver/advection.cu#L910) | Call | 3 |
| [`prepare_collision_decode()`](../../solver/collision.cu#L208) | [solver/collision.cu:210](../../solver/collision.cu#L210) | Call | 1 |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:306](../../solver/collision.cu#L306) | Call | 1 |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:325](../../solver/collision.cu#L325) | Call | 1 |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:353](../../solver/collision.cu#L353) | Call | 1 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:66](../../solver/diffusion.cu#L66) | Call | 2 |
| [`velocity_reduction()`](../../solver/forces.cu#L31) | [solver/forces.cu:48](../../solver/forces.cu#L48) | Call | 1 |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:76](../../solver/forces.cu#L76) | Call | 1 |
| [`vorticity_confinement_decode()`](../../solver/forces.cu#L92) | [solver/forces.cu:94](../../solver/forces.cu#L94) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:231](../../solver/forces.cu#L231) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:425](../../solver/forces.cu#L425) | Call | 7 |
| [`operator+`](../../solver/math.cuh#L80) | [solver/math.cuh:80](../../solver/math.cuh#L80) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L86) | [solver/math.cuh:86](../../solver/math.cuh#L86) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L87) | [solver/math.cuh:87](../../solver/math.cuh#L87) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L89) | [solver/math.cuh:89](../../solver/math.cuh#L89) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L90) | [solver/math.cuh:90](../../solver/math.cuh#L90) | Call | 1 |
| [`operator/`](../../solver/math.cuh#L100) | [solver/math.cuh:100](../../solver/math.cuh#L100) | Call | 1 |
| [`clamp()`](../../solver/math.cuh#L223) | [solver/math.cuh:223](../../solver/math.cuh#L223) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L316) | [solver/math.cuh:317](../../solver/math.cuh#L317) | Call | 1 |
| [`particle_noise()`](../../solver/particles.cu#L83) | [solver/particles.cu:92](../../solver/particles.cu#L92) | Call | 7 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:822](../../solver/particles.cu#L822) | Call | 4 |
| [`unpack_particle_injection()`](../../solver/particles.cu#L1355) | [solver/particles.cu:1355](../../solver/particles.cu#L1355) | Call | 1 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1393](../../solver/particles.cu#L1393) | Call | 2 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:53](../../solver/pressure.cu#L53) | Call | 1 |
| [`divergence_decode4()`](../../solver/pressure.cu#L142) | [solver/pressure.cu:144](../../solver/pressure.cu#L144) | Call | 1 |
| [`gradient()`](../../solver/pressure.cu#L258) | [solver/pressure.cu:362](../../solver/pressure.cu#L362) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:196](../../solver/scene_device.cuh#L196) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:317](../../solver/scene_device.cuh#L317) | Call | 3 |
| [`sum_forces()`](../../solver/scene_device.cuh#L447) | [solver/scene_device.cuh:448](../../solver/scene_device.cuh#L448) | Call | 1 |
| [`qconj()`](../../solver/shape.cuh#L25) | [solver/shape.cuh:25](../../solver/shape.cuh#L25) | Call | 1 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:290](../../solver/vorticles.cu#L290) | Call | 3 |

### `to_int2()`

[math.cuh:23](../../solver/math.cuh#L23) · [math.cuh:24](../../solver/math.cuh#L24)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:317](../../solver/collision.cu#L317) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L111) | [solver/math.cuh:111](../../solver/math.cuh#L111) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L112) | [solver/math.cuh:112](../../solver/math.cuh#L112) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L114) | [solver/math.cuh:114](../../solver/math.cuh#L114) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L115) | [solver/math.cuh:115](../../solver/math.cuh#L115) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L365) | [solver/math.cuh:366](../../solver/math.cuh#L366) | Call | 1 |

### `to_int3()`

[math.cuh:25](../../solver/math.cuh#L25) · [math.cuh:26](../../solver/math.cuh#L26) · [math.cuh:27](../../solver/math.cuh#L27) · [math.cuh:28](../../solver/math.cuh#L28)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:97](../../solver/advection.cu#L97) | Call | 1 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:223](../../solver/advection.cu#L223) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:791](../../solver/advection.cu#L791) | Call | 6 |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:113](../../solver/collision.cu#L113) | Call | 1 |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:220](../../solver/collision.cu#L220) | Call | 3 |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:318](../../solver/collision.cu#L318) | Call | 3 |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:334](../../solver/collision.cu#L334) | Call | 1 |
| [`velocity_reduction()`](../../solver/forces.cu#L31) | [solver/forces.cu:37](../../solver/forces.cu#L37) | Call | 1 |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:57](../../solver/forces.cu#L57) | Call | 2 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:88](../../solver/forces.cu#L88) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:103](../../solver/forces.cu#L103) | Call | 3 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:406](../../solver/forces.cu#L406) | Call | 1 |
| [`load_clamped()`](../../solver/grid_device.cuh#L17) | [solver/grid_device.cuh:18](../../solver/grid_device.cuh#L18) | Call | 1 |
| [`store()`](../../solver/grid_device.cuh#L47) | [solver/grid_device.cuh:48](../../solver/grid_device.cuh#L48) | Call | 1 |
| [`operator+`](../../solver/math.cuh#L126) | [solver/math.cuh:126](../../solver/math.cuh#L126) | Call | 1 |
| [`operator+`](../../solver/math.cuh#L127) | [solver/math.cuh:127](../../solver/math.cuh#L127) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L129) | [solver/math.cuh:129](../../solver/math.cuh#L129) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L130) | [solver/math.cuh:130](../../solver/math.cuh#L130) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L132) | [solver/math.cuh:132](../../solver/math.cuh#L132) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L133) | [solver/math.cuh:133](../../solver/math.cuh#L133) | Call | 1 |
| [`operator/`](../../solver/math.cuh#L135) | [solver/math.cuh:135](../../solver/math.cuh#L135) | Call | 1 |
| [`operator%`](../../solver/math.cuh#L137) | [solver/math.cuh:137](../../solver/math.cuh#L137) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L369) | [solver/math.cuh:370](../../solver/math.cuh#L370) | Call | 1 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:157](../../solver/pressure.cu#L157) | Call | 4 |
| [`gradient()`](../../solver/pressure.cu#L258) | [solver/pressure.cu:264](../../solver/pressure.cu#L264) | Call | 2 |
| [`restrict()`](../../solver/pressure.cu#L371) | [solver/pressure.cu:377](../../solver/pressure.cu#L377) | Call | 3 |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:500](../../solver/pressure.cu#L500) | Call | 3 |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:661](../../solver/pressure.cu#L661) | Call | 1 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:724](../../solver/pressure.cu#L724) | Call | 1 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:757](../../solver/pressure.cu#L757) | Call | 1 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:794](../../solver/pressure.cu#L794) | Call | 1 |
| [`has_collisions()`](../../solver/pressure.cu#L797) | [solver/pressure.cu:798](../../solver/pressure.cu#L798) | Call | 1 |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:804](../../solver/pressure.cu#L804) | Call | 2 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1044](../../solver/pressure.cu#L1044) | Call | 6 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1263](../../solver/pressure.cu#L1263) | Call | 2 |
| [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1269) | [solver/pressure.cu:1271](../../solver/pressure.cu#L1271) | Call | 1 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1318](../../solver/pressure.cu#L1318) | Call | 6 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:279](../../solver/scene_device.cuh#L279) | Call | 1 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:297](../../solver/scene_device.cuh#L297) | Call | 1 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:238](../../solver/vorticles.cu#L238) | Call | 1 |

### `to_uint2()`

[math.cuh:29](../../solver/math.cuh#L29) · [math.cuh:30](../../solver/math.cuh#L30)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:317](../../solver/collision.cu#L317) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L149) | [solver/math.cuh:149](../../solver/math.cuh#L149) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L150) | [solver/math.cuh:150](../../solver/math.cuh#L150) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L152) | [solver/math.cuh:152](../../solver/math.cuh#L152) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L153) | [solver/math.cuh:153](../../solver/math.cuh#L153) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L422) | [solver/math.cuh:423](../../solver/math.cuh#L423) | Call | 1 |

### `to_uint3()`

[math.cuh:31](../../solver/math.cuh#L31) · [math.cuh:32](../../solver/math.cuh#L32) · [math.cuh:33](../../solver/math.cuh#L33)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:321](../../solver/collision.cu#L321) | Call | 2 |
| [`operator+`](../../solver/math.cuh#L156) | [solver/math.cuh:156](../../solver/math.cuh#L156) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L158) | [solver/math.cuh:158](../../solver/math.cuh#L158) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L159) | [solver/math.cuh:159](../../solver/math.cuh#L159) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L161) | [solver/math.cuh:161](../../solver/math.cuh#L161) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L162) | [solver/math.cuh:162](../../solver/math.cuh#L162) | Call | 1 |
| [`operator/`](../../solver/math.cuh#L164) | [solver/math.cuh:164](../../solver/math.cuh#L164) | Call | 1 |
| [`operator>>`](../../solver/math.cuh#L167) | [solver/math.cuh:167](../../solver/math.cuh#L167) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L426) | [solver/math.cuh:427](../../solver/math.cuh#L427) | Call | 1 |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:545](../../solver/pressure.cu#L545) | Call | 2 |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:813](../../solver/pressure.cu#L813) | Call | 1 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1047](../../solver/pressure.cu#L1047) | Call | 1 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1296](../../solver/pressure.cu#L1296) | Call | 54 |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1632](../../solver/pressure.cu#L1632) | Call | 4 |
| [`force_hash()`](../../solver/scene_device.cuh#L235) | [solver/scene_device.cuh:244](../../solver/scene_device.cuh#L244) | Call | 1 |

### `to_uint4()`

[math.cuh:34](../../solver/math.cuh#L34) · [math.cuh:254](../../solver/math.cuh#L254) · [math.cuh:255](../../solver/math.cuh#L255) · [math.cuh:418](../../solver/math.cuh#L418)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:224](../../solver/collision.cu#L224) | Call | 2 |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:321](../../solver/collision.cu#L321) | Call | 2 |
| [`operator+`](../../solver/math.cuh#L170) | [solver/math.cuh:170](../../solver/math.cuh#L170) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L172) | [solver/math.cuh:172](../../solver/math.cuh#L172) | Call | 1 |
| [`operator-`](../../solver/math.cuh#L173) | [solver/math.cuh:173](../../solver/math.cuh#L173) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L175) | [solver/math.cuh:175](../../solver/math.cuh#L175) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L176) | [solver/math.cuh:176](../../solver/math.cuh#L176) | Call | 1 |
| [`swizzle()`](../../solver/math.cuh#L430) | [solver/math.cuh:431](../../solver/math.cuh#L431) | Call | 1 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:279](../../solver/scene_device.cuh#L279) | Call | 1 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:297](../../solver/scene_device.cuh#L297) | Call | 1 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:17](../../solver/shape.cuh#L17) | Call | 1 |

### `operator+`

[math.cuh:35](../../solver/math.cuh#L35) · [math.cuh:45](../../solver/math.cuh#L45) · [math.cuh:46](../../solver/math.cuh#L46) · [math.cuh:47](../../solver/math.cuh#L47) · [math.cuh:79](../../solver/math.cuh#L79) · [math.cuh:80](../../solver/math.cuh#L80) · [math.cuh:125](../../solver/math.cuh#L125) · [math.cuh:126](../../solver/math.cuh#L126) · [math.cuh:127](../../solver/math.cuh#L127) · [math.cuh:139](../../solver/math.cuh#L139) · [math.cuh:155](../../solver/math.cuh#L155) · [math.cuh:156](../../solver/math.cuh#L156) · [math.cuh:169](../../solver/math.cuh#L169) · [math.cuh:170](../../solver/math.cuh#L170)

[Example expression](../../solver/math.cuh#L49)

### `operator-`

[math.cuh:36](../../solver/math.cuh#L36) · [math.cuh:37](../../solver/math.cuh#L37) · [math.cuh:38](../../solver/math.cuh#L38) · [math.cuh:44](../../solver/math.cuh#L44) · [math.cuh:52](../../solver/math.cuh#L52) · [math.cuh:53](../../solver/math.cuh#L53) · [math.cuh:54](../../solver/math.cuh#L54) · [math.cuh:77](../../solver/math.cuh#L77) · [math.cuh:85](../../solver/math.cuh#L85) · [math.cuh:86](../../solver/math.cuh#L86) · [math.cuh:87](../../solver/math.cuh#L87) · [math.cuh:105](../../solver/math.cuh#L105) · [math.cuh:110](../../solver/math.cuh#L110) · [math.cuh:111](../../solver/math.cuh#L111) · [math.cuh:112](../../solver/math.cuh#L112) · [math.cuh:116](../../solver/math.cuh#L116) · [math.cuh:117](../../solver/math.cuh#L117) · [math.cuh:118](../../solver/math.cuh#L118) · [math.cuh:119](../../solver/math.cuh#L119) · [math.cuh:120](../../solver/math.cuh#L120) · [math.cuh:128](../../solver/math.cuh#L128) · [math.cuh:129](../../solver/math.cuh#L129) · [math.cuh:130](../../solver/math.cuh#L130) · [math.cuh:138](../../solver/math.cuh#L138) · [math.cuh:140](../../solver/math.cuh#L140) · [math.cuh:141](../../solver/math.cuh#L141) · [math.cuh:142](../../solver/math.cuh#L142) · [math.cuh:143](../../solver/math.cuh#L143) · [math.cuh:148](../../solver/math.cuh#L148) · [math.cuh:149](../../solver/math.cuh#L149) · [math.cuh:150](../../solver/math.cuh#L150) · [math.cuh:154](../../solver/math.cuh#L154) · [math.cuh:157](../../solver/math.cuh#L157) · [math.cuh:158](../../solver/math.cuh#L158) · [math.cuh:159](../../solver/math.cuh#L159) · [math.cuh:168](../../solver/math.cuh#L168) · [math.cuh:171](../../solver/math.cuh#L171) · [math.cuh:172](../../solver/math.cuh#L172) · [math.cuh:173](../../solver/math.cuh#L173) · [math.cuh:181](../../solver/math.cuh#L181)

[Example expression](../../solver/math.cuh#L56)

### `operator*`

[math.cuh:39](../../solver/math.cuh#L39) · [math.cuh:40](../../solver/math.cuh#L40) · [math.cuh:41](../../solver/math.cuh#L41) · [math.cuh:59](../../solver/math.cuh#L59) · [math.cuh:60](../../solver/math.cuh#L60) · [math.cuh:61](../../solver/math.cuh#L61) · [math.cuh:88](../../solver/math.cuh#L88) · [math.cuh:89](../../solver/math.cuh#L89) · [math.cuh:90](../../solver/math.cuh#L90) · [math.cuh:113](../../solver/math.cuh#L113) · [math.cuh:114](../../solver/math.cuh#L114) · [math.cuh:115](../../solver/math.cuh#L115) · [math.cuh:121](../../solver/math.cuh#L121) · [math.cuh:122](../../solver/math.cuh#L122) · [math.cuh:123](../../solver/math.cuh#L123) · [math.cuh:124](../../solver/math.cuh#L124) · [math.cuh:131](../../solver/math.cuh#L131) · [math.cuh:132](../../solver/math.cuh#L132) · [math.cuh:133](../../solver/math.cuh#L133) · [math.cuh:144](../../solver/math.cuh#L144) · [math.cuh:145](../../solver/math.cuh#L145) · [math.cuh:146](../../solver/math.cuh#L146) · [math.cuh:147](../../solver/math.cuh#L147) · [math.cuh:151](../../solver/math.cuh#L151) · [math.cuh:152](../../solver/math.cuh#L152) · [math.cuh:153](../../solver/math.cuh#L153) · [math.cuh:160](../../solver/math.cuh#L160) · [math.cuh:161](../../solver/math.cuh#L161) · [math.cuh:162](../../solver/math.cuh#L162) · [math.cuh:174](../../solver/math.cuh#L174) · [math.cuh:175](../../solver/math.cuh#L175) · [math.cuh:176](../../solver/math.cuh#L176) · [math.cuh:457](../../solver/math.cuh#L457) · [math.cuh:463](../../solver/math.cuh#L463) · [math.cuh:469](../../solver/math.cuh#L469)

[Example expression](../../solver/math.cuh#L63)

### `operator/`

[math.cuh:42](../../solver/math.cuh#L42) · [math.cuh:43](../../solver/math.cuh#L43) · [math.cuh:66](../../solver/math.cuh#L66) · [math.cuh:67](../../solver/math.cuh#L67) · [math.cuh:68](../../solver/math.cuh#L68) · [math.cuh:99](../../solver/math.cuh#L99) · [math.cuh:100](../../solver/math.cuh#L100) · [math.cuh:134](../../solver/math.cuh#L134) · [math.cuh:135](../../solver/math.cuh#L135) · [math.cuh:163](../../solver/math.cuh#L163) · [math.cuh:164](../../solver/math.cuh#L164)

[Example expression](../../solver/math.cuh#L70)

### `operator+=`

[math.cuh:48](../../solver/math.cuh#L48) · [math.cuh:81](../../solver/math.cuh#L81)

[Example expression](../../solver/scene_device.cuh#L57)

### `operator-=`

[math.cuh:55](../../solver/math.cuh#L55)

[Example expression](../../solver/scene_device.cuh#L83)

### `operator*=`

[math.cuh:62](../../solver/math.cuh#L62) · [math.cuh:91](../../solver/math.cuh#L91) · [math.cuh:95](../../solver/math.cuh#L95) · [math.cuh:177](../../solver/math.cuh#L177)

[Example expression](../../solver/scene_device.cuh#L128)

### `operator/=`

[math.cuh:69](../../solver/math.cuh#L69) · [math.cuh:73](../../solver/math.cuh#L73) · [math.cuh:101](../../solver/math.cuh#L101)

[Example expression](../../solver/scene_device.cuh#L84)

### `xy()`

[math.cuh:78](../../solver/math.cuh#L78)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:903](../../solver/advection.cu#L903) | Call | 1 |
| [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | [solver/shape.cuh:37](../../solver/shape.cuh#L37) | Call | 2 |
| [`signed_distance_spiral()`](../../solver/shape.cuh#L183) | [solver/shape.cuh:188](../../solver/shape.cuh#L188) | Call | 2 |

### `xw()`

[math.cuh:106](../../solver/math.cuh#L106)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:763](../../solver/advection.cu#L763) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:938](../../solver/advection.cu#L938) | Call | 1 |

### `xyz()`

[math.cuh:107](../../solver/math.cuh#L107)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:109](../../solver/advection.cu#L109) | Call | 64 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:811](../../solver/advection.cu#L811) | Call | 10 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:240](../../solver/vorticles.cu#L240) | Call | 6 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:291](../../solver/vorticles.cu#L291) | Call | 4 |

### `yz()`

[math.cuh:108](../../solver/math.cuh#L108)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:768](../../solver/advection.cu#L768) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:937](../../solver/advection.cu#L937) | Call | 2 |

### `zxyw()`

[math.cuh:109](../../solver/math.cuh#L109)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:944](../../solver/advection.cu#L944) | Call | 1 |

### `operator%`

[math.cuh:136](../../solver/math.cuh#L136) · [math.cuh:137](../../solver/math.cuh#L137)

[Example expression](../../solver/collision.cu#L118)

### `operator&`

[math.cuh:165](../../solver/math.cuh#L165)

[Example expression](../../solver/scene_device.cuh#L280)

### `operator>>`

[math.cuh:166](../../solver/math.cuh#L166) · [math.cuh:167](../../solver/math.cuh#L167)

[Vector shift in the noise hash](../../solver/scene_device.cuh#L244)

### `min()`

[math.cuh:182](../../solver/math.cuh#L182) · [math.cuh:184](../../solver/math.cuh#L184) · [math.cuh:195](../../solver/math.cuh#L195) · [math.cuh:207](../../solver/math.cuh#L207) · [math.cuh:220](../../solver/math.cuh#L220) · [math.cuh:232](../../solver/math.cuh#L232)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:210](../../solver/advection.cu#L210) | Call | 7 |
| [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L485) | [solver/advection.cu:597](../../solver/advection.cu#L597) | Call | 7 |
| [`advect_boundary_damping()`](../../solver/advection.cu#L722) | [solver/advection.cu:732](../../solver/advection.cu#L732) | Call | 1 |
| [`workgroup_collision_min_dist_to_colliders()`](../../solver/collision.cu#L85) | [solver/collision.cu:92](../../solver/collision.cu#L92) | Call | 7 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:189](../../solver/forces.cu#L189) | Call | 2 |
| [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L340) | [solver/forces.cu:388](../../solver/forces.cu#L388) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:461](../../solver/forces.cu#L461) | Call | 2 |
| [`clamp()`](../../solver/math.cuh#L186) | [solver/math.cuh:186](../../solver/math.cuh#L186) | Call | 1 |
| [`min()`](../../solver/math.cuh#L195) | [solver/math.cuh:195](../../solver/math.cuh#L195) | Call | 2 |
| [`clamp()`](../../solver/math.cuh#L198) | [solver/math.cuh:198](../../solver/math.cuh#L198) | Call | 1 |
| [`min()`](../../solver/math.cuh#L207) | [solver/math.cuh:207](../../solver/math.cuh#L207) | Call | 3 |
| [`clamp()`](../../solver/math.cuh#L210) | [solver/math.cuh:210](../../solver/math.cuh#L210) | Call | 1 |
| [`min()`](../../solver/math.cuh#L220) | [solver/math.cuh:220](../../solver/math.cuh#L220) | Call | 4 |
| [`clamp()`](../../solver/math.cuh#L222) | [solver/math.cuh:222](../../solver/math.cuh#L222) | Call | 1 |
| [`min()`](../../solver/math.cuh#L232) | [solver/math.cuh:232](../../solver/math.cuh#L232) | Call | 3 |
| [`clamp()`](../../solver/math.cuh#L234) | [solver/math.cuh:234](../../solver/math.cuh#L234) | Call | 1 |
| [`signed_distance_rounded_box()`](../../solver/particles.cu#L160) | [solver/particles.cu:168](../../solver/particles.cu#L168) | Call | 1 |
| [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L184) | [solver/particles.cu:190](../../solver/particles.cu#L190) | Call | 1 |
| [`signed_distance_cone()`](../../solver/particles.cu#L192) | [solver/particles.cu:205](../../solver/particles.cu#L205) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:640](../../solver/particles.cu#L640) | Call | 1 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1017](../../solver/particles.cu#L1017) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1089](../../solver/particles.cu#L1089) | Call | 2 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1378](../../solver/particles.cu#L1378) | Call | 1 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:30](../../solver/pressure.cu#L30) | Call | 1 |
| [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L478) | [solver/pressure.cu:486](../../solver/pressure.cu#L486) | Call | 3 |
| [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L13) | [solver/scene_device.cuh:26](../../solver/scene_device.cuh#L26) | Call | 1 |
| [`trace_cone_distance()`](../../solver/scene_device.cuh#L28) | [solver/scene_device.cuh:32](../../solver/scene_device.cuh#L32) | Call | 1 |
| [`trace_capsule_distance()`](../../solver/scene_device.cuh#L34) | [solver/scene_device.cuh:38](../../solver/scene_device.cuh#L38) | Call | 1 |
| [`distance_particle_impacts()`](../../solver/scene_device.cuh#L40) | [solver/scene_device.cuh:45](../../solver/scene_device.cuh#L45) | Call | 1 |
| [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L49) | [solver/scene_device.cuh:58](../../solver/scene_device.cuh#L58) | Call | 1 |
| [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L62) | [solver/scene_device.cuh:75](../../solver/scene_device.cuh#L75) | Call | 1 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:253](../../solver/scene_device.cuh#L253) | Call | 1 |
| [`signed_distance_box()`](../../solver/shape.cuh#L32) | [solver/shape.cuh:34](../../solver/shape.cuh#L34) | Call | 1 |
| [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | [solver/shape.cuh:39](../../solver/shape.cuh#L39) | Call | 2 |
| [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | [solver/shape.cuh:59](../../solver/shape.cuh#L59) | Call | 1 |
| [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | [solver/shape.cuh:64](../../solver/shape.cuh#L64) | Call | 2 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:122](../../solver/shape.cuh#L122) | Call | 5 |
| [`signed_distance_ellipsoid()`](../../solver/shape.cuh#L174) | [solver/shape.cuh:177](../../solver/shape.cuh#L177) | Call | 2 |
| [`signed_distance_spiral()`](../../solver/shape.cuh#L183) | [solver/shape.cuh:190](../../solver/shape.cuh#L190) | Call | 1 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:324](../../solver/vorticles.cu#L324) | Call | 1 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:112](../../app/simulation/mesh_volume.cu#L112) | Call | 3 |
| [`process()`](../../app/simulation/volume_process.cu#L25) | [app/simulation/volume_process.cu:58](../../app/simulation/volume_process.cu#L58) | Call | 1 |

### `max()`

[math.cuh:183](../../solver/math.cuh#L183) · [math.cuh:185](../../solver/math.cuh#L185) · [math.cuh:196](../../solver/math.cuh#L196) · [math.cuh:197](../../solver/math.cuh#L197) · [math.cuh:208](../../solver/math.cuh#L208) · [math.cuh:209](../../solver/math.cuh#L209) · [math.cuh:221](../../solver/math.cuh#L221) · [math.cuh:233](../../solver/math.cuh#L233) · [math.cuh:257](../../solver/math.cuh#L257)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:209](../../solver/advection.cu#L209) | Call | 7 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:335](../../solver/advection.cu#L335) | Call | 8 |
| [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L367) | [solver/advection.cu:479](../../solver/advection.cu#L479) | Call | 8 |
| [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L485) | [solver/advection.cu:596](../../solver/advection.cu#L596) | Call | 7 |
| [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L603) | [solver/advection.cu:715](../../solver/advection.cu#L715) | Call | 8 |
| [`advect_boundary_damping()`](../../solver/advection.cu#L722) | [solver/advection.cu:732](../../solver/advection.cu#L732) | Call | 3 |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:362](../../solver/collision.cu#L362) | Call | 1 |
| [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L340) | [solver/forces.cu:346](../../solver/forces.cu#L346) | Call | 10 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:481](../../solver/forces.cu#L481) | Call | 5 |
| [`clamp()`](../../solver/math.cuh#L186) | [solver/math.cuh:186](../../solver/math.cuh#L186) | Call | 1 |
| [`max()`](../../solver/math.cuh#L196) | [solver/math.cuh:196](../../solver/math.cuh#L196) | Call | 2 |
| [`max()`](../../solver/math.cuh#L197) | [solver/math.cuh:197](../../solver/math.cuh#L197) | Call | 1 |
| [`clamp()`](../../solver/math.cuh#L198) | [solver/math.cuh:198](../../solver/math.cuh#L198) | Call | 1 |
| [`max()`](../../solver/math.cuh#L208) | [solver/math.cuh:208](../../solver/math.cuh#L208) | Call | 3 |
| [`max()`](../../solver/math.cuh#L209) | [solver/math.cuh:209](../../solver/math.cuh#L209) | Call | 1 |
| [`clamp()`](../../solver/math.cuh#L210) | [solver/math.cuh:210](../../solver/math.cuh#L210) | Call | 1 |
| [`max()`](../../solver/math.cuh#L221) | [solver/math.cuh:221](../../solver/math.cuh#L221) | Call | 4 |
| [`clamp()`](../../solver/math.cuh#L222) | [solver/math.cuh:222](../../solver/math.cuh#L222) | Call | 1 |
| [`max()`](../../solver/math.cuh#L233) | [solver/math.cuh:233](../../solver/math.cuh#L233) | Call | 3 |
| [`clamp()`](../../solver/math.cuh#L234) | [solver/math.cuh:234](../../solver/math.cuh#L234) | Call | 1 |
| [`max()`](../../solver/math.cuh#L257) | [solver/math.cuh:257](../../solver/math.cuh#L257) | Call | 1 |
| [`signed_distance_rounded_box()`](../../solver/particles.cu#L160) | [solver/particles.cu:168](../../solver/particles.cu#L168) | Call | 3 |
| [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L184) | [solver/particles.cu:190](../../solver/particles.cu#L190) | Call | 2 |
| [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L227) | [solver/particles.cu:229](../../solver/particles.cu#L229) | Call | 2 |
| [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L241) | [solver/particles.cu:243](../../solver/particles.cu#L243) | Call | 1 |
| [`get_spawned_pos_cone()`](../../solver/particles.cu#L249) | [solver/particles.cu:251](../../solver/particles.cu#L251) | Call | 1 |
| [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L256) | [solver/particles.cu:258](../../solver/particles.cu#L258) | Call | 2 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1014](../../solver/particles.cu#L1014) | Call | 2 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1066](../../solver/particles.cu#L1066) | Call | 4 |
| [`unpack_particle_injection()`](../../solver/particles.cu#L1355) | [solver/particles.cu:1355](../../solver/particles.cu#L1355) | Call | 1 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1403](../../solver/particles.cu#L1403) | Call | 3 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1460](../../solver/particles.cu#L1460) | Call | 2 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:30](../../solver/pressure.cu#L30) | Call | 1 |
| [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L478) | [solver/pressure.cu:485](../../solver/pressure.cu#L485) | Call | 3 |
| [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L567) | [solver/pressure.cu:577](../../solver/pressure.cu#L577) | Call | 3 |
| [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L586) | [solver/pressure.cu:595](../../solver/pressure.cu#L595) | Call | 3 |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:853](../../solver/pressure.cu#L853) | Call | 4 |
| [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L13) | [solver/scene_device.cuh:19](../../solver/scene_device.cuh#L19) | Call | 1 |
| [`trace_cone_distance()`](../../solver/scene_device.cuh#L28) | [solver/scene_device.cuh:32](../../solver/scene_device.cuh#L32) | Call | 2 |
| [`trace_capsule_distance()`](../../solver/scene_device.cuh#L34) | [solver/scene_device.cuh:38](../../solver/scene_device.cuh#L38) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:122](../../solver/scene_device.cuh#L122) | Call | 4 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:253](../../solver/scene_device.cuh#L253) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:329](../../solver/scene_device.cuh#L329) | Call | 8 |
| [`signed_distance_box()`](../../solver/shape.cuh#L32) | [solver/shape.cuh:34](../../solver/shape.cuh#L34) | Call | 3 |
| [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | [solver/shape.cuh:54](../../solver/shape.cuh#L54) | Call | 1 |
| [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | [solver/shape.cuh:59](../../solver/shape.cuh#L59) | Call | 2 |
| [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | [solver/shape.cuh:69](../../solver/shape.cuh#L69) | Call | 7 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:144](../../solver/shape.cuh#L144) | Call | 2 |
| [`signed_distance_tube()`](../../solver/shape.cuh#L198) | [solver/shape.cuh:206](../../solver/shape.cuh#L206) | Call | 1 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:239](../../solver/vorticles.cu#L239) | Call | 1 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:113](../../app/simulation/mesh_volume.cu#L113) | Call | 3 |

### `clamp()`

[math.cuh:186](../../solver/math.cuh#L186) · [math.cuh:198](../../solver/math.cuh#L198) · [math.cuh:210](../../solver/math.cuh#L210) · [math.cuh:222](../../solver/math.cuh#L222) · [math.cuh:223](../../solver/math.cuh#L223) · [math.cuh:234](../../solver/math.cuh#L234)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:211](../../solver/advection.cu#L211) | Call | 1 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:336](../../solver/advection.cu#L336) | Call | 1 |
| [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L367) | [solver/advection.cu:480](../../solver/advection.cu#L480) | Call | 1 |
| [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L485) | [solver/advection.cu:598](../../solver/advection.cu#L598) | Call | 1 |
| [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L603) | [solver/advection.cu:716](../../solver/advection.cu#L716) | Call | 1 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:88](../../solver/forces.cu#L88) | Call | 1 |
| [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L340) | [solver/forces.cu:361](../../solver/forces.cu#L361) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:523](../../solver/forces.cu#L523) | Call | 2 |
| [`load_clamped()`](../../solver/grid_device.cuh#L17) | [solver/grid_device.cuh:18](../../solver/grid_device.cuh#L18) | Call | 1 |
| [`smoothstep()`](../../solver/math.cuh#L190) | [solver/math.cuh:191](../../solver/math.cuh#L191) | Call | 1 |
| [`clamp()`](../../solver/math.cuh#L223) | [solver/math.cuh:223](../../solver/math.cuh#L223) | Call | 1 |
| [`signed_distance_capsule_particles()`](../../solver/particles.cu#L170) | [solver/particles.cu:180](../../solver/particles.cu#L180) | Call | 1 |
| [`signed_distance_cone()`](../../solver/particles.cu#L192) | [solver/particles.cu:206](../../solver/particles.cu#L206) | Call | 1 |
| [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L227) | [solver/particles.cu:230](../../solver/particles.cu#L230) | Call | 1 |
| [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L241) | [solver/particles.cu:244](../../solver/particles.cu#L244) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:799](../../solver/particles.cu#L799) | Call | 10 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1116](../../solver/particles.cu#L1116) | Call | 3 |
| [`pack_particle_injection()`](../../solver/particles.cu#L1347) | [solver/particles.cu:1352](../../solver/particles.cu#L1352) | Call | 4 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1371](../../solver/particles.cu#L1371) | Call | 6 |
| [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L13) | [solver/scene_device.cuh:22](../../solver/scene_device.cuh#L22) | Call | 1 |
| [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L49) | [solver/scene_device.cuh:55](../../solver/scene_device.cuh#L55) | Call | 1 |
| [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L62) | [solver/scene_device.cuh:69](../../solver/scene_device.cuh#L69) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:170](../../solver/scene_device.cuh#L170) | Call | 1 |
| [`simplex_fade()`](../../solver/scene_device.cuh#L255) | [solver/scene_device.cuh:258](../../solver/scene_device.cuh#L258) | Call | 1 |
| [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L261) | [solver/scene_device.cuh:264](../../solver/scene_device.cuh#L264) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:432](../../solver/scene_device.cuh#L432) | Call | 2 |
| [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | [solver/shape.cuh:48](../../solver/shape.cuh#L48) | Call | 1 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:323](../../solver/vorticles.cu#L323) | Call | 1 |
| [`bake_distance()`](../../app/simulation/mesh_volume.cu#L52) | [app/simulation/mesh_volume.cu:61](../../app/simulation/mesh_volume.cu#L61) | Call | 1 |

### `fract()`

[math.cuh:187](../../solver/math.cuh#L187) · [math.cuh:212](../../solver/math.cuh#L212) · [math.cuh:225](../../solver/math.cuh#L225)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:98](../../solver/advection.cu#L98) | Call | 1 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:224](../../solver/advection.cu#L224) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:881](../../solver/advection.cu#L881) | Call | 1 |
| [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L250) | [solver/forces.cu:256](../../solver/forces.cu#L256) | Call | 3 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:315](../../solver/forces.cu#L315) | Call | 1 |
| [`fract()`](../../solver/math.cuh#L212) | [solver/math.cuh:212](../../solver/math.cuh#L212) | Call | 3 |
| [`fract()`](../../solver/math.cuh#L225) | [solver/math.cuh:225](../../solver/math.cuh#L225) | Call | 4 |
| [`particle_noise_hash()`](../../solver/particles.cu#L75) | [solver/particles.cu:81](../../solver/particles.cu#L81) | Call | 1 |
| [`particle_noise()`](../../solver/particles.cu#L83) | [solver/particles.cu:90](../../solver/particles.cu#L90) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:695](../../solver/particles.cu#L695) | Call | 3 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1068](../../solver/particles.cu#L1068) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:177](../../solver/scene_device.cuh#L177) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:354](../../solver/scene_device.cuh#L354) | Call | 2 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:18](../../solver/shape.cuh#L18) | Call | 1 |
| [`signed_distance_spiral()`](../../solver/shape.cuh#L183) | [solver/shape.cuh:184](../../solver/shape.cuh#L184) | Call | 1 |

### `mix()`

[math.cuh:188](../../solver/math.cuh#L188) · [math.cuh:203](../../solver/math.cuh#L203) · [math.cuh:204](../../solver/math.cuh#L204) · [math.cuh:216](../../solver/math.cuh#L216) · [math.cuh:217](../../solver/math.cuh#L217) · [math.cuh:228](../../solver/math.cuh#L228) · [math.cuh:229](../../solver/math.cuh#L229) · [math.cuh:256](../../solver/math.cuh#L256) · [math.cuh:272](../../solver/math.cuh#L272) · [math.cuh:289](../../solver/math.cuh#L289) · [math.cuh:304](../../solver/math.cuh#L304)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:362](../../solver/collision.cu#L362) | Call | 1 |
| [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L250) | [solver/forces.cu:261](../../solver/forces.cu#L261) | Call | 1 |
| [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L340) | [solver/forces.cu:348](../../solver/forces.cu#L348) | Call | 3 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:481](../../solver/forces.cu#L481) | Call | 3 |
| [`clump_hash()`](../../solver/particles.cu#L142) | [solver/particles.cu:152](../../solver/particles.cu#L152) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:385](../../solver/particles.cu#L385) | Call | 12 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1301](../../solver/particles.cu#L1301) | Call | 1 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1374](../../solver/particles.cu#L1374) | Call | 1 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1465](../../solver/particles.cu#L1465) | Call | 2 |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:660](../../solver/pressure.cu#L660) | Call | 1 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:723](../../solver/pressure.cu#L723) | Call | 1 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:756](../../solver/pressure.cu#L756) | Call | 1 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:793](../../solver/pressure.cu#L793) | Call | 1 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1411](../../solver/pressure.cu#L1411) | Call | 2 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:357](../../solver/scene_device.cuh#L357) | Call | 3 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:20](../../solver/shape.cuh#L20) | Call | 15 |
| [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | [solver/shape.cuh:90](../../solver/shape.cuh#L90) | Call | 1 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:69](../../solver/vorticles.cu#L69) | Call | 7 |

### `step()`

[math.cuh:189](../../solver/math.cuh#L189) · [math.cuh:288](../../solver/math.cuh#L288)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L340) | [solver/forces.cu:370](../../solver/forces.cu#L370) | Call | 3 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:250](../../solver/scene_device.cuh#L250) | Call | 1 |
| [`signed_distance_tube()`](../../solver/shape.cuh#L198) | [solver/shape.cuh:199](../../solver/shape.cuh#L199) | Call | 2 |

### `smoothstep()`

[math.cuh:190](../../solver/math.cuh#L190)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_boundary_damping()`](../../solver/advection.cu#L722) | [solver/advection.cu:733](../../solver/advection.cu#L733) | Call | 1 |
| [`inject_get_emitter_mask()`](../../solver/forces.cu#L263) | [solver/forces.cu:314](../../solver/forces.cu#L314) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:547](../../solver/forces.cu#L547) | Call | 3 |
| [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | [solver/shape.cuh:88](../../solver/shape.cuh#L88) | Call | 1 |
| [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L19) | [app/render/interop.cu:42](../../app/render/interop.cu#L42) | Call | 1 |

### `abs()`

[math.cuh:194](../../solver/math.cuh#L194) · [math.cuh:200](../../solver/math.cuh#L200) · [math.cuh:213](../../solver/math.cuh#L213) · [math.cuh:252](../../solver/math.cuh#L252)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_boundary_damping()`](../../solver/advection.cu#L722) | [solver/advection.cu:731](../../solver/advection.cu#L731) | Call | 1 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:64](../../solver/diffusion.cu#L64) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:507](../../solver/forces.cu#L507) | Call | 4 |
| [`abs()`](../../solver/math.cuh#L200) | [solver/math.cuh:200](../../solver/math.cuh#L200) | Call | 2 |
| [`abs()`](../../solver/math.cuh#L213) | [solver/math.cuh:213](../../solver/math.cuh#L213) | Call | 3 |
| [`signed_distance_rounded_box()`](../../solver/particles.cu#L160) | [solver/particles.cu:167](../../solver/particles.cu#L167) | Call | 1 |
| [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L184) | [solver/particles.cu:189](../../solver/particles.cu#L189) | Call | 1 |
| [`signed_distance_cone()`](../../solver/particles.cu#L192) | [solver/particles.cu:205](../../solver/particles.cu#L205) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:384](../../solver/particles.cu#L384) | Call | 7 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1010](../../solver/particles.cu#L1010) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1158](../../solver/particles.cu#L1158) | Call | 4 |
| [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L13) | [solver/scene_device.cuh:20](../../solver/scene_device.cuh#L20) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:409](../../solver/scene_device.cuh#L409) | Call | 3 |
| [`signed_distance_box()`](../../solver/shape.cuh#L32) | [solver/shape.cuh:33](../../solver/shape.cuh#L33) | Call | 1 |
| [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | [solver/shape.cuh:58](../../solver/shape.cuh#L58) | Call | 1 |
| [`signed_distance_distance_op_blend()`](../../solver/shape.cuh#L61) | [solver/shape.cuh:69](../../solver/shape.cuh#L69) | Call | 3 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:111](../../solver/shape.cuh#L111) | Call | 2 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:79](../../solver/vorticles.cu#L79) | Call | 16 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:323](../../solver/vorticles.cu#L323) | Call | 1 |

### `floor()`

[math.cuh:199](../../solver/math.cuh#L199) · [math.cuh:211](../../solver/math.cuh#L211) · [math.cuh:224](../../solver/math.cuh#L224)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:97](../../solver/advection.cu#L97) | Call | 1 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:223](../../solver/advection.cu#L223) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:860](../../solver/advection.cu#L860) | Call | 2 |
| [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L250) | [solver/forces.cu:257](../../solver/forces.cu#L257) | Call | 1 |
| [`particle_noise()`](../../solver/particles.cu#L83) | [solver/particles.cu:90](../../solver/particles.cu#L90) | Call | 1 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:247](../../solver/scene_device.cuh#L247) | Call | 1 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:279](../../solver/scene_device.cuh#L279) | Call | 1 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:297](../../solver/scene_device.cuh#L297) | Call | 1 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:17](../../solver/shape.cuh#L17) | Call | 1 |

### `dot()`

[math.cuh:201](../../solver/math.cuh#L201) · [math.cuh:214](../../solver/math.cuh#L214) · [math.cuh:227](../../solver/math.cuh#L227)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`length()`](../../solver/math.cuh#L202) | [solver/math.cuh:202](../../solver/math.cuh#L202) | Call | 1 |
| [`length()`](../../solver/math.cuh#L215) | [solver/math.cuh:215](../../solver/math.cuh#L215) | Call | 1 |
| [`operator*`](../../solver/math.cuh#L457) | [solver/math.cuh:457](../../solver/math.cuh#L457) | Call | 3 |
| [`operator*`](../../solver/math.cuh#L463) | [solver/math.cuh:463](../../solver/math.cuh#L463) | Call | 3 |
| [`operator*`](../../solver/math.cuh#L469) | [solver/math.cuh:469](../../solver/math.cuh#L469) | Call | 3 |
| [`particle_noise_hash()`](../../solver/particles.cu#L75) | [solver/particles.cu:80](../../solver/particles.cu#L80) | Call | 3 |
| [`signed_distance_capsule_particles()`](../../solver/particles.cu#L170) | [solver/particles.cu:180](../../solver/particles.cu#L180) | Call | 2 |
| [`signed_distance_cone()`](../../solver/particles.cu#L192) | [solver/particles.cu:206](../../solver/particles.cu#L206) | Call | 4 |
| [`signed_distance_cone_rounded()`](../../solver/particles.cu#L210) | [solver/particles.cu:222](../../solver/particles.cu#L222) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:744](../../solver/particles.cu#L744) | Call | 1 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1019](../../solver/particles.cu#L1019) | Call | 2 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1139](../../solver/particles.cu#L1139) | Call | 2 |
| [`distance_capped_cone_segment()`](../../solver/scene_device.cuh#L13) | [solver/scene_device.cuh:15](../../solver/scene_device.cuh#L15) | Call | 3 |
| [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L62) | [solver/scene_device.cuh:69](../../solver/scene_device.cuh#L69) | Call | 2 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:174](../../solver/scene_device.cuh#L174) | Call | 3 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:247](../../solver/scene_device.cuh#L247) | Call | 2 |
| [`simplex_fade()`](../../solver/scene_device.cuh#L255) | [solver/scene_device.cuh:257](../../solver/scene_device.cuh#L257) | Call | 4 |
| [`simplex_fade_derivative()`](../../solver/scene_device.cuh#L261) | [solver/scene_device.cuh:263](../../solver/scene_device.cuh#L263) | Call | 4 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:283](../../solver/scene_device.cuh#L283) | Call | 6 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:301](../../solver/scene_device.cuh#L301) | Call | 3 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:402](../../solver/scene_device.cuh#L402) | Call | 1 |
| [`signed_distance_capped_cone()`](../../solver/shape.cuh#L36) | [solver/shape.cuh:37](../../solver/shape.cuh#L37) | Call | 5 |
| [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | [solver/shape.cuh:48](../../solver/shape.cuh#L48) | Call | 2 |
| [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | [solver/shape.cuh:99](../../solver/shape.cuh#L99) | Call | 2 |
| [`signed_distance_ellipsoid()`](../../solver/shape.cuh#L174) | [solver/shape.cuh:176](../../solver/shape.cuh#L176) | Call | 2 |
| [`signed_distance_spiral()`](../../solver/shape.cuh#L183) | [solver/shape.cuh:188](../../solver/shape.cuh#L188) | Call | 1 |
| [`vorticle_normalize()`](../../solver/vorticles.cu#L21) | [solver/vorticles.cu:21](../../solver/vorticles.cu#L21) | Call | 1 |
| [`bake_distance()`](../../app/simulation/mesh_volume.cu#L52) | [app/simulation/mesh_volume.cu:62](../../app/simulation/mesh_volume.cu#L62) | Call | 5 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:134](../../app/simulation/mesh_volume.cu#L134) | Call | 1 |

### `length()`

[math.cuh:202](../../solver/math.cuh#L202) · [math.cuh:215](../../solver/math.cuh#L215)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_boundary_damping()`](../../solver/advection.cu#L722) | [solver/advection.cu:732](../../solver/advection.cu#L732) | Call | 1 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:90](../../solver/forces.cu#L90) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:150](../../solver/forces.cu#L150) | Call | 10 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:446](../../solver/forces.cu#L446) | Call | 1 |
| [`signed_distance_rounded_box()`](../../solver/particles.cu#L160) | [solver/particles.cu:168](../../solver/particles.cu#L168) | Call | 1 |
| [`signed_distance_capsule_particles()`](../../solver/particles.cu#L170) | [solver/particles.cu:182](../../solver/particles.cu#L182) | Call | 1 |
| [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L184) | [solver/particles.cu:189](../../solver/particles.cu#L189) | Call | 2 |
| [`signed_distance_cone()`](../../solver/particles.cu#L192) | [solver/particles.cu:202](../../solver/particles.cu#L202) | Call | 1 |
| [`signed_distance_cone_rounded()`](../../solver/particles.cu#L210) | [solver/particles.cu:219](../../solver/particles.cu#L219) | Call | 3 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:725](../../solver/particles.cu#L725) | Call | 2 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:975](../../solver/particles.cu#L975) | Call | 3 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1098](../../solver/particles.cu#L1098) | Call | 6 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1371](../../solver/particles.cu#L1371) | Call | 2 |
| [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | [solver/scene.cu:104](../../solver/scene.cu#L104) | Call | 1 |
| [`distance_particle_impacts()`](../../solver/scene_device.cuh#L40) | [solver/scene_device.cuh:45](../../solver/scene_device.cuh#L45) | Call | 1 |
| [`distance_particles_with_velocity()`](../../solver/scene_device.cuh#L49) | [solver/scene_device.cuh:54](../../solver/scene_device.cuh#L54) | Call | 1 |
| [`distance_particle_capsules_with_velocity()`](../../solver/scene_device.cuh#L62) | [solver/scene_device.cuh:71](../../solver/scene_device.cuh#L71) | Call | 1 |
| [`evaluate_shape_distance()`](../../solver/scene_device.cuh#L79) | [solver/scene_device.cuh:137](../../solver/scene_device.cuh#L137) | Call | 4 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:394](../../solver/scene_device.cuh#L394) | Call | 4 |
| [`signed_distance_box()`](../../solver/shape.cuh#L32) | [solver/shape.cuh:34](../../solver/shape.cuh#L34) | Call | 1 |
| [`signed_distance_capsule()`](../../solver/shape.cuh#L46) | [solver/shape.cuh:49](../../solver/shape.cuh#L49) | Call | 1 |
| [`signed_distance_cutsphere()`](../../solver/shape.cuh#L51) | [solver/shape.cuh:53](../../solver/shape.cuh#L53) | Call | 3 |
| [`signed_distance_cylinder()`](../../solver/shape.cuh#L57) | [solver/shape.cuh:58](../../solver/shape.cuh#L58) | Call | 2 |
| [`signed_distance_sphere()`](../../solver/shape.cuh#L94) | [solver/shape.cuh:94](../../solver/shape.cuh#L94) | Call | 1 |
| [`signed_distance_rounded_cone()`](../../solver/shape.cuh#L95) | [solver/shape.cuh:96](../../solver/shape.cuh#L96) | Call | 3 |
| [`signed_distance_distance_op_modifier()`](../../solver/shape.cuh#L104) | [solver/shape.cuh:124](../../solver/shape.cuh#L124) | Call | 4 |
| [`signed_distance_torus()`](../../solver/shape.cuh#L194) | [solver/shape.cuh:195](../../solver/shape.cuh#L195) | Call | 2 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:97](../../solver/vorticles.cu#L97) | Call | 9 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:293](../../solver/vorticles.cu#L293) | Call | 3 |

### `greater_equal()`

[math.cuh:205](../../solver/math.cuh#L205) · [math.cuh:218](../../solver/math.cuh#L218) · [math.cuh:230](../../solver/math.cuh#L230) · [math.cuh:236](../../solver/math.cuh#L236) · [math.cuh:242](../../solver/math.cuh#L242) · [math.cuh:245](../../solver/math.cuh#L245) · [math.cuh:305](../../solver/math.cuh#L305) · [math.cuh:362](../../solver/math.cuh#L362) · [math.cuh:419](../../solver/math.cuh#L419)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:936](../../solver/advection.cu#L936) | Call | 1 |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:115](../../solver/collision.cu#L115) | Call | 1 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:37](../../solver/pressure.cu#L37) | Call | 1 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:227](../../solver/pressure.cu#L227) | Call | 1 |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:661](../../solver/pressure.cu#L661) | Call | 1 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:724](../../solver/pressure.cu#L724) | Call | 1 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:757](../../solver/pressure.cu#L757) | Call | 1 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:794](../../solver/pressure.cu#L794) | Call | 1 |
| [`has_collisions()`](../../solver/pressure.cu#L797) | [solver/pressure.cu:799](../../solver/pressure.cu#L799) | Call | 1 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1262](../../solver/pressure.cu#L1262) | Call | 1 |
| [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1269) | [solver/pressure.cu:1270](../../solver/pressure.cu#L1270) | Call | 1 |
| [`copy_pressure()`](../../solver/pressure.cu#L1555) | [solver/pressure.cu:1557](../../solver/pressure.cu#L1557) | Call | 1 |
| [`accumulate_pressure()`](../../solver/pressure.cu#L1560) | [solver/pressure.cu:1562](../../solver/pressure.cu#L1562) | Call | 1 |

### `any()`

[math.cuh:206](../../solver/math.cuh#L206) · [math.cuh:219](../../solver/math.cuh#L219) · [math.cuh:231](../../solver/math.cuh#L231) · [math.cuh:240](../../solver/math.cuh#L240) · [math.cuh:243](../../solver/math.cuh#L243) · [math.cuh:246](../../solver/math.cuh#L246)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:936](../../solver/advection.cu#L936) | Call | 2 |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:115](../../solver/collision.cu#L115) | Call | 1 |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:75](../../solver/forces.cu#L75) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:736](../../solver/particles.cu#L736) | Call | 1 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:37](../../solver/pressure.cu#L37) | Call | 1 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:227](../../solver/pressure.cu#L227) | Call | 3 |
| [`restrict()`](../../solver/pressure.cu#L371) | [solver/pressure.cu:468](../../solver/pressure.cu#L468) | Call | 1 |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:538](../../solver/pressure.cu#L538) | Call | 1 |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:661](../../solver/pressure.cu#L661) | Call | 2 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:724](../../solver/pressure.cu#L724) | Call | 2 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:757](../../solver/pressure.cu#L757) | Call | 2 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:794](../../solver/pressure.cu#L794) | Call | 2 |
| [`has_collisions()`](../../solver/pressure.cu#L797) | [solver/pressure.cu:799](../../solver/pressure.cu#L799) | Call | 1 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1159](../../solver/pressure.cu#L1159) | Call | 2 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1262](../../solver/pressure.cu#L1262) | Call | 1 |
| [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1269) | [solver/pressure.cu:1270](../../solver/pressure.cu#L1270) | Call | 1 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1412](../../solver/pressure.cu#L1412) | Call | 2 |
| [`copy_pressure()`](../../solver/pressure.cu#L1555) | [solver/pressure.cu:1557](../../solver/pressure.cu#L1557) | Call | 1 |
| [`accumulate_pressure()`](../../solver/pressure.cu#L1560) | [solver/pressure.cu:1562](../../solver/pressure.cu#L1562) | Call | 1 |

### `exp()`

[math.cuh:226](../../solver/math.cuh#L226)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:50](../../solver/diffusion.cu#L50) | Call | 1 |

### `equal()`

[math.cuh:235](../../solver/math.cuh#L235) · [math.cuh:244](../../solver/math.cuh#L244)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:75](../../solver/forces.cu#L75) | Call | 1 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:227](../../solver/pressure.cu#L227) | Call | 2 |
| [`restrict()`](../../solver/pressure.cu#L371) | [solver/pressure.cu:468](../../solver/pressure.cu#L468) | Call | 1 |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:538](../../solver/pressure.cu#L538) | Call | 1 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1159](../../solver/pressure.cu#L1159) | Call | 2 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1412](../../solver/pressure.cu#L1412) | Call | 2 |

### `less_equal()`

[math.cuh:237](../../solver/math.cuh#L237)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:661](../../solver/pressure.cu#L661) | Call | 1 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:724](../../solver/pressure.cu#L724) | Call | 1 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:757](../../solver/pressure.cu#L757) | Call | 1 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:794](../../solver/pressure.cu#L794) | Call | 1 |

### `greater()`

[math.cuh:238](../../solver/math.cuh#L238)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:227](../../solver/forces.cu#L227) | Call | 1 |

### `less()`

[math.cuh:239](../../solver/math.cuh#L239)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:936](../../solver/advection.cu#L936) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:227](../../solver/forces.cu#L227) | Call | 1 |

### `all()`

[math.cuh:241](../../solver/math.cuh#L241)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:227](../../solver/forces.cu#L227) | Call | 2 |

### `cross()`

[math.cuh:247](../../solver/math.cuh#L247)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:192](../../solver/forces.cu#L192) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:726](../../solver/particles.cu#L726) | Call | 3 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:406](../../solver/scene_device.cuh#L406) | Call | 3 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:130](../../app/simulation/mesh_volume.cu#L130) | Call | 1 |

### `pack_half()`

[math.cuh:248](../../solver/math.cuh#L248)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:903](../../solver/advection.cu#L903) | Call | 4 |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:144](../../solver/collision.cu#L144) | Call | 3 |
| [`prepare_collision_process_collision_voxel()`](../../solver/collision.cu#L187) | [solver/collision.cu:206](../../solver/collision.cu#L206) | Call | 2 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:40](../../solver/diffusion.cu#L40) | Call | 4 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:90](../../solver/forces.cu#L90) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:795](../../solver/particles.cu#L795) | Call | 13 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1068](../../solver/particles.cu#L1068) | Call | 4 |
| [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | [solver/pressure.cu:131](../../solver/pressure.cu#L131) | Call | 2 |
| [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | [solver/pressure.cu:136](../../solver/pressure.cu#L136) | Call | 2 |
| [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L567) | [solver/pressure.cu:573](../../solver/pressure.cu#L573) | Call | 4 |
| [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1024) | [solver/pressure.cu:1027](../../solver/pressure.cu#L1027) | Call | 1 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1265](../../solver/pressure.cu#L1265) | Call | 1 |

### `unpack_half()`

[math.cuh:249](../../solver/math.cuh#L249)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_unpack_ab3()`](../../solver/advection.cu#L347) | [solver/advection.cu:353](../../solver/advection.cu#L353) | Call | 2 |
| [`advect_unpack_ab()`](../../solver/advection.cu#L357) | [solver/advection.cu:363](../../solver/advection.cu#L363) | Call | 2 |
| [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L367) | [solver/advection.cu:378](../../solver/advection.cu#L378) | Call | 64 |
| [`prepare_collision_get_collider_mask_closest()`](../../solver/collision.cu#L125) | [solver/collision.cu:147](../../solver/collision.cu#L147) | Call | 4 |
| [`prepare_collision_decode()`](../../solver/collision.cu#L208) | [solver/collision.cu:210](../../solver/collision.cu#L210) | Call | 2 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:66](../../solver/diffusion.cu#L66) | Call | 4 |
| [`vorticity_confinement_decode()`](../../solver/forces.cu#L92) | [solver/forces.cu:94](../../solver/forces.cu#L94) | Call | 2 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:795](../../solver/particles.cu#L795) | Call | 9 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:969](../../solver/particles.cu#L969) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1066](../../solver/particles.cu#L1066) | Call | 16 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1388](../../solver/particles.cu#L1388) | Call | 8 |
| [`divergence_decode()`](../../solver/pressure.cu#L138) | [solver/pressure.cu:140](../../solver/pressure.cu#L140) | Call | 2 |
| [`divergence_decode4()`](../../solver/pressure.cu#L142) | [solver/pressure.cu:144](../../solver/pressure.cu#L144) | Call | 2 |
| [`corner_sor_decode()`](../../solver/pressure.cu#L584) | [solver/pressure.cu:584](../../solver/pressure.cu#L584) | Call | 1 |
| [`corner_residual_decode()`](../../solver/pressure.cu#L1029) | [solver/pressure.cu:1029](../../solver/pressure.cu#L1029) | Call | 1 |
| [`vertex_correction_decode()`](../../solver/pressure.cu#L1267) | [solver/pressure.cu:1267](../../solver/pressure.cu#L1267) | Call | 1 |
| [`evaluate_force()`](../../solver/scene_device.cuh#L313) | [solver/scene_device.cuh:322](../../solver/scene_device.cuh#L322) | Call | 4 |
| [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L19) | [app/render/interop.cu:39](../../app/render/interop.cu#L39) | Call | 2 |

### `unpack_unorm()`

[math.cuh:250](../../solver/math.cuh#L250)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L567) | [solver/pressure.cu:581](../../solver/pressure.cu#L581) | Call | 1 |
| [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1024) | [solver/pressure.cu:1026](../../solver/pressure.cu#L1026) | Call | 1 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1264](../../solver/pressure.cu#L1264) | Call | 1 |

### `extract_bits()`

[math.cuh:251](../../solver/math.cuh#L251)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:825](../../solver/pressure.cu#L825) | Call | 70 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1322](../../solver/pressure.cu#L1322) | Call | 6 |

### `to_int4()`

[math.cuh:253](../../solver/math.cuh#L253) · [math.cuh:361](../../solver/math.cuh#L361)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`swizzle()`](../../solver/math.cuh#L373) | [solver/math.cuh:374](../../solver/math.cuh#L374) | Call | 1 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:17](../../solver/shape.cuh#L17) | Call | 1 |

### `component()`

[math.cuh:258](../../solver/math.cuh#L258) · [math.cuh:259](../../solver/math.cuh#L259) · [math.cuh:273](../../solver/math.cuh#L273) · [math.cuh:274](../../solver/math.cuh#L274) · [math.cuh:290](../../solver/math.cuh#L290) · [math.cuh:291](../../solver/math.cuh#L291) · [math.cuh:306](../../solver/math.cuh#L306) · [math.cuh:319](../../solver/math.cuh#L319) · [math.cuh:320](../../solver/math.cuh#L320) · [math.cuh:333](../../solver/math.cuh#L333) · [math.cuh:334](../../solver/math.cuh#L334) · [math.cuh:347](../../solver/math.cuh#L347) · [math.cuh:348](../../solver/math.cuh#L348) · [math.cuh:363](../../solver/math.cuh#L363) · [math.cuh:376](../../solver/math.cuh#L376) · [math.cuh:377](../../solver/math.cuh#L377) · [math.cuh:390](../../solver/math.cuh#L390) · [math.cuh:391](../../solver/math.cuh#L391) · [math.cuh:404](../../solver/math.cuh#L404) · [math.cuh:405](../../solver/math.cuh#L405) · [math.cuh:420](../../solver/math.cuh#L420)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:33](../../solver/diffusion.cu#L33) | Call | 5 |
| [`Diffusion::prepare()`](../../solver/diffusion.cu#L76) | [solver/diffusion.cu:86](../../solver/diffusion.cu#L86) | Call | 17 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:507](../../solver/forces.cu#L507) | Call | 16 |
| [`swizzle()`](../../solver/math.cuh#L261) | [solver/math.cuh:262](../../solver/math.cuh#L262) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L265) | [solver/math.cuh:266](../../solver/math.cuh#L266) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L269) | [solver/math.cuh:270](../../solver/math.cuh#L270) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L276) | [solver/math.cuh:277](../../solver/math.cuh#L277) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L280) | [solver/math.cuh:281](../../solver/math.cuh#L281) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L284) | [solver/math.cuh:285](../../solver/math.cuh#L285) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L293) | [solver/math.cuh:294](../../solver/math.cuh#L294) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L297) | [solver/math.cuh:298](../../solver/math.cuh#L298) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L301) | [solver/math.cuh:302](../../solver/math.cuh#L302) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L322) | [solver/math.cuh:323](../../solver/math.cuh#L323) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L326) | [solver/math.cuh:327](../../solver/math.cuh#L327) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L330) | [solver/math.cuh:331](../../solver/math.cuh#L331) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L336) | [solver/math.cuh:337](../../solver/math.cuh#L337) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L340) | [solver/math.cuh:341](../../solver/math.cuh#L341) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L344) | [solver/math.cuh:345](../../solver/math.cuh#L345) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L350) | [solver/math.cuh:351](../../solver/math.cuh#L351) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L354) | [solver/math.cuh:355](../../solver/math.cuh#L355) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L358) | [solver/math.cuh:359](../../solver/math.cuh#L359) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L379) | [solver/math.cuh:380](../../solver/math.cuh#L380) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L383) | [solver/math.cuh:384](../../solver/math.cuh#L384) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L387) | [solver/math.cuh:388](../../solver/math.cuh#L388) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L393) | [solver/math.cuh:394](../../solver/math.cuh#L394) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L397) | [solver/math.cuh:398](../../solver/math.cuh#L398) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L401) | [solver/math.cuh:402](../../solver/math.cuh#L402) | Call | 4 |
| [`swizzle()`](../../solver/math.cuh#L407) | [solver/math.cuh:408](../../solver/math.cuh#L408) | Call | 2 |
| [`swizzle()`](../../solver/math.cuh#L411) | [solver/math.cuh:412](../../solver/math.cuh#L412) | Call | 3 |
| [`swizzle()`](../../solver/math.cuh#L415) | [solver/math.cuh:416](../../solver/math.cuh#L416) | Call | 4 |
| [`set_swizzle()`](../../solver/math.cuh#L434) | [solver/math.cuh:435](../../solver/math.cuh#L435) | Call | 4 |
| [`set_swizzle()`](../../solver/math.cuh#L439) | [solver/math.cuh:440](../../solver/math.cuh#L440) | Call | 6 |
| [`set_swizzle()`](../../solver/math.cuh#L445) | [solver/math.cuh:446](../../solver/math.cuh#L446) | Call | 8 |
| [`particle_noise()`](../../solver/particles.cu#L83) | [solver/particles.cu:102](../../solver/particles.cu#L102) | Call | 8 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:663](../../solver/particles.cu#L663) | Call | 5 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1012](../../solver/particles.cu#L1012) | Call | 4 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:283](../../solver/scene_device.cuh#L283) | Call | 3 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:301](../../solver/scene_device.cuh#L301) | Call | 9 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:136](../../app/simulation/mesh_volume.cu#L136) | Call | 4 |

### `swizzle()`

[math.cuh:261](../../solver/math.cuh#L261) · [math.cuh:265](../../solver/math.cuh#L265) · [math.cuh:269](../../solver/math.cuh#L269) · [math.cuh:276](../../solver/math.cuh#L276) · [math.cuh:280](../../solver/math.cuh#L280) · [math.cuh:284](../../solver/math.cuh#L284) · [math.cuh:293](../../solver/math.cuh#L293) · [math.cuh:297](../../solver/math.cuh#L297) · [math.cuh:301](../../solver/math.cuh#L301) · [math.cuh:308](../../solver/math.cuh#L308) · [math.cuh:312](../../solver/math.cuh#L312) · [math.cuh:316](../../solver/math.cuh#L316) · [math.cuh:322](../../solver/math.cuh#L322) · [math.cuh:326](../../solver/math.cuh#L326) · [math.cuh:330](../../solver/math.cuh#L330) · [math.cuh:336](../../solver/math.cuh#L336) · [math.cuh:340](../../solver/math.cuh#L340) · [math.cuh:344](../../solver/math.cuh#L344) · [math.cuh:350](../../solver/math.cuh#L350) · [math.cuh:354](../../solver/math.cuh#L354) · [math.cuh:358](../../solver/math.cuh#L358) · [math.cuh:365](../../solver/math.cuh#L365) · [math.cuh:369](../../solver/math.cuh#L369) · [math.cuh:373](../../solver/math.cuh#L373) · [math.cuh:379](../../solver/math.cuh#L379) · [math.cuh:383](../../solver/math.cuh#L383) · [math.cuh:387](../../solver/math.cuh#L387) · [math.cuh:393](../../solver/math.cuh#L393) · [math.cuh:397](../../solver/math.cuh#L397) · [math.cuh:401](../../solver/math.cuh#L401) · [math.cuh:407](../../solver/math.cuh#L407) · [math.cuh:411](../../solver/math.cuh#L411) · [math.cuh:415](../../solver/math.cuh#L415) · [math.cuh:422](../../solver/math.cuh#L422) · [math.cuh:426](../../solver/math.cuh#L426) · [math.cuh:430](../../solver/math.cuh#L430)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:318](../../solver/collision.cu#L318) | Call | 2 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:40](../../solver/diffusion.cu#L40) | Call | 2 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:456](../../solver/forces.cu#L456) | Call | 7 |
| [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L184) | [solver/particles.cu:189](../../solver/particles.cu#L189) | Call | 2 |
| [`signed_distance_cone()`](../../solver/particles.cu#L192) | [solver/particles.cu:202](../../solver/particles.cu#L202) | Call | 1 |
| [`signed_distance_cone_rounded()`](../../solver/particles.cu#L210) | [solver/particles.cu:219](../../solver/particles.cu#L219) | Call | 1 |
| [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L241) | [solver/particles.cu:245](../../solver/particles.cu#L245) | Call | 1 |
| [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L270) | [solver/particles.cu:276](../../solver/particles.cu#L276) | Call | 6 |
| [`spawn_on_surface_capsule()`](../../solver/particles.cu#L286) | [solver/particles.cu:292](../../solver/particles.cu#L292) | Call | 4 |
| [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L302) | [solver/particles.cu:308](../../solver/particles.cu#L308) | Call | 6 |
| [`spawn_on_surface_cone()`](../../solver/particles.cu#L318) | [solver/particles.cu:324](../../solver/particles.cu#L324) | Call | 6 |
| [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L334) | [solver/particles.cu:340](../../solver/particles.cu#L340) | Call | 6 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:564](../../solver/particles.cu#L564) | Call | 7 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1080](../../solver/particles.cu#L1080) | Call | 10 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1465](../../solver/particles.cu#L1465) | Call | 4 |
| [`simplex_coordinates()`](../../solver/scene_device.cuh#L246) | [solver/scene_device.cuh:250](../../solver/scene_device.cuh#L250) | Call | 3 |
| [`simplex_noise_gradient()`](../../solver/scene_device.cuh#L272) | [solver/scene_device.cuh:280](../../solver/scene_device.cuh#L280) | Call | 3 |
| [`curl_simplex()`](../../solver/scene_device.cuh#L290) | [solver/scene_device.cuh:298](../../solver/scene_device.cuh#L298) | Call | 3 |

### `sin()`

[math.cuh:287](../../solver/math.cuh#L287)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject_noise_continuous_in1_d_out3_d()`](../../solver/forces.cu#L250) | [solver/forces.cu:261](../../solver/forces.cu#L261) | Call | 2 |
| [`particle_noise_hash()`](../../solver/particles.cu#L75) | [solver/particles.cu:81](../../solver/particles.cu#L81) | Call | 1 |

### `set_swizzle()`

[math.cuh:434](../../solver/math.cuh#L434) · [math.cuh:439](../../solver/math.cuh#L439) · [math.cuh:445](../../solver/math.cuh#L445)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:213](../../solver/forces.cu#L213) | Call | 2 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:430](../../solver/forces.cu#L430) | Call | 4 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1443](../../solver/particles.cu#L1443) | Call | 3 |
| [`noise_in4_d_out1_d()`](../../solver/shape.cuh#L16) | [solver/shape.cuh:19](../../solver/shape.cuh#L19) | Call | 1 |

### `mod()`

[math.cuh:451](../../solver/math.cuh#L451)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:384](../../solver/particles.cu#L384) | Call | 3 |
| [`signed_distance_tube()`](../../solver/shape.cuh#L198) | [solver/shape.cuh:200](../../solver/shape.cuh#L200) | Call | 1 |

### `Matrix3::operator[]`

[math.cuh:454](../../solver/math.cuh#L454) · [math.cuh:455](../../solver/math.cuh#L455)

[Example expression](../../solver/math.cuh#L457)

### `Matrix4x3::operator[]`

[math.cuh:460](../../solver/math.cuh#L460) · [math.cuh:461](../../solver/math.cuh#L461)

[Example expression](../../solver/scene_device.cuh#L257)

### `Matrix3x4::operator[]`

[math.cuh:466](../../solver/math.cuh#L466) · [math.cuh:467](../../solver/math.cuh#L467)

[Example expression](../../solver/scene_device.cuh#L283)

### `native_reciprocal()`

[math.cuh:470](../../solver/math.cuh#L470)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`native_atan2()`](../../solver/math.cuh#L475) | [solver/math.cuh:489](../../solver/math.cuh#L489) | Call | 1 |
| [`signed_distance_ellipsoid()`](../../solver/shape.cuh#L174) | [solver/shape.cuh:175](../../solver/shape.cuh#L175) | Call | 6 |
| [`signed_distance_spiral()`](../../solver/shape.cuh#L183) | [solver/shape.cuh:187](../../solver/shape.cuh#L187) | Call | 1 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:322](../../solver/vorticles.cu#L322) | Call | 1 |

### `native_atan2()`

[math.cuh:475](../../solver/math.cuh#L475)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`signed_distance_spiral()`](../../solver/shape.cuh#L183) | [solver/shape.cuh:184](../../solver/shape.cuh#L184) | Call | 1 |
