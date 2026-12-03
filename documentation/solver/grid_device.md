# Grid Device

These device functions turn a [field view](grid.md) into a texture fetch, a surface write or an operation on a linear word buffer. Match the coordinate system to the operation.

| Operation | Coordinates and result |
| --- | --- |
| `load`, `load_clamped` | Sample the point texture at integer indices plus 0.5. The clamped form first restricts each index to `[0, size − 1]`. Single-channel floating reads expand to `(x, 0, 0, 1)`. |
| `sample_linear`, `sample_offset` | Use normalized texture coordinates. An integer texel offset adds `offset / field.size`. The texture's configured address mode determines edge behavior. |
| `sample_curve` | Read a layered FP32 curve using a normalized position and an integer layer. |
| `load_uint` | Read a byte through the point texture or a word from X-major linear memory. An out-of-range word read returns `(0, 0, 0, 1)`. |
| `store` | Write floats to an array surface using a byte offset on X. FP16 stores round toward zero. Integer stores write the low byte or a full word according to the field format. |
| `image_atomic_or` | Atomically OR bits into the word at `x + size.x * (y + size.y * z)`. The collision kernel supplies an in-range tile index. |

[Device implementations](../../solver/grid_device.cuh#L12) · [Texture address and filter modes](../../solver/grid.cu#L37)

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `load()`

[grid_device.cuh:12](../../solver/grid_device.cuh#L12)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:234](../../solver/advection.cu#L234) | Call | 64 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:935](../../solver/advection.cu#L935) | Call | 1 |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:335](../../solver/collision.cu#L335) | Call | 2 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:39](../../solver/diffusion.cu#L39) | Call | 1 |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:60](../../solver/forces.cu#L60) | Call | 8 |
| [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L83) | [solver/forces.cu:89](../../solver/forces.cu#L89) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:149](../../solver/forces.cu#L149) | Call | 2 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:415](../../solver/forces.cu#L415) | Call | 2 |
| [`load_clamped()`](../../solver/grid_device.cuh#L17) | [solver/grid_device.cuh:18](../../solver/grid_device.cuh#L18) | Call | 1 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1442](../../solver/particles.cu#L1442) | Call | 3 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:31](../../solver/pressure.cu#L31) | Call | 1 |
| [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | [solver/pressure.cu:130](../../solver/pressure.cu#L130) | Call | 1 |
| [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | [solver/pressure.cu:134](../../solver/pressure.cu#L134) | Call | 2 |
| [`gradient()`](../../solver/pressure.cu#L258) | [solver/pressure.cu:267](../../solver/pressure.cu#L267) | Call | 16 |
| [`restrict()`](../../solver/pressure.cu#L371) | [solver/pressure.cu:380](../../solver/pressure.cu#L380) | Call | 15 |
| [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L478) | [solver/pressure.cu:492](../../solver/pressure.cu#L492) | Call | 1 |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:556](../../solver/pressure.cu#L556) | Call | 1 |
| [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L567) | [solver/pressure.cu:580](../../solver/pressure.cu#L580) | Call | 1 |
| [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L586) | [solver/pressure.cu:598](../../solver/pressure.cu#L598) | Call | 1 |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:610](../../solver/pressure.cu#L610) | Call | 1 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:673](../../solver/pressure.cu#L673) | Call | 1 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:730](../../solver/pressure.cu#L730) | Call | 1 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:768](../../solver/pressure.cu#L768) | Call | 1 |
| [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1024) | [solver/pressure.cu:1025](../../solver/pressure.cu#L1025) | Call | 1 |
| [`corner_residual_fetch_and_encode2()`](../../solver/pressure.cu#L1031) | [solver/pressure.cu:1032](../../solver/pressure.cu#L1032) | Call | 1 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1089](../../solver/pressure.cu#L1089) | Call | 2 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1263](../../solver/pressure.cu#L1263) | Call | 1 |
| [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1269) | [solver/pressure.cu:1271](../../solver/pressure.cu#L1271) | Call | 1 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1370](../../solver/pressure.cu#L1370) | Call | 2 |
| [`copy_pressure()`](../../solver/pressure.cu#L1555) | [solver/pressure.cu:1558](../../solver/pressure.cu#L1558) | Call | 1 |
| [`accumulate_pressure()`](../../solver/pressure.cu#L1560) | [solver/pressure.cu:1563](../../solver/pressure.cu#L1563) | Call | 2 |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:240](../../solver/vorticles.cu#L240) | Call | 6 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:332](../../solver/vorticles.cu#L332) | Call | 1 |

### `load_clamped()`

[grid_device.cuh:17](../../solver/grid_device.cuh#L17)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:109](../../solver/advection.cu#L109) | Call | 64 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:902](../../solver/advection.cu#L902) | Call | 1 |

### `load_uint()`

[grid_device.cuh:21](../../solver/grid_device.cuh#L21)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:222](../../solver/collision.cu#L222) | Call | 1 |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:323](../../solver/collision.cu#L323) | Call | 1 |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:336](../../solver/collision.cu#L336) | Call | 3 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:231](../../solver/pressure.cu#L231) | Call | 1 |
| [`gradient()`](../../solver/pressure.cu#L258) | [solver/pressure.cu:313](../../solver/pressure.cu#L313) | Call | 2 |
| [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L567) | [solver/pressure.cu:581](../../solver/pressure.cu#L581) | Call | 1 |
| [`has_collisions()`](../../solver/pressure.cu#L797) | [solver/pressure.cu:798](../../solver/pressure.cu#L798) | Call | 1 |
| [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1024) | [solver/pressure.cu:1026](../../solver/pressure.cu#L1026) | Call | 1 |
| [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1261) | [solver/pressure.cu:1264](../../solver/pressure.cu#L1264) | Call | 1 |

### `sample_linear()`

[grid_device.cuh:28](../../solver/grid_device.cuh#L28)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:745](../../solver/advection.cu#L745) | Call | 3 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:811](../../solver/advection.cu#L811) | Call | 13 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:150](../../solver/forces.cu#L150) | Call | 8 |
| [`sample_offset()`](../../solver/grid_device.cuh#L34) | [solver/grid_device.cuh:35](../../solver/grid_device.cuh#L35) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:790](../../solver/particles.cu#L790) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1160](../../solver/particles.cu#L1160) | Call | 1 |
| [`sample_shape_particles_kernel()`](../../solver/scene.cu#L71) | [solver/scene.cu:82](../../solver/scene.cu#L82) | Call | 1 |
| [`process()`](../../app/simulation/volume_process.cu#L25) | [app/simulation/volume_process.cu:31](../../app/simulation/volume_process.cu#L31) | Call | 3 |

### `sample_curve()`

[grid_device.cuh:32](../../solver/grid_device.cuh#L32)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:847](../../solver/particles.cu#L847) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1117](../../solver/particles.cu#L1117) | Call | 1 |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1387](../../solver/particles.cu#L1387) | Call | 1 |

### `sample_offset()`

[grid_device.cuh:34](../../solver/grid_device.cuh#L34)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`velocity_reduction()`](../../solver/forces.cu#L31) | [solver/forces.cu:40](../../solver/forces.cu#L40) | Call | 8 |

### `store()`

[grid_device.cuh:38](../../solver/grid_device.cuh#L38) · [grid_device.cuh:47](../../solver/grid_device.cuh#L47) · [grid_device.cuh:51](../../solver/grid_device.cuh#L51)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:747](../../solver/advection.cu#L747) | Call | 2 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:835](../../solver/advection.cu#L835) | Call | 5 |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:120](../../solver/collision.cu#L120) | Call | 1 |
| [`prepare_collision_kernel()`](../../solver/collision.cu#L217) | [solver/collision.cu:224](../../solver/collision.cu#L224) | Call | 3 |
| [`collision_boundaries()`](../../solver/collision.cu#L316) | [solver/collision.cu:321](../../solver/collision.cu#L321) | Call | 3 |
| [`extrapolate()`](../../solver/collision.cu#L333) | [solver/collision.cu:338](../../solver/collision.cu#L338) | Call | 3 |
| [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | [solver/diffusion.cu:68](../../solver/diffusion.cu#L68) | Call | 1 |
| [`velocity_reduction()`](../../solver/forces.cu#L31) | [solver/forces.cu:48](../../solver/forces.cu#L48) | Call | 1 |
| [`vorticity()`](../../solver/forces.cu#L50) | [solver/forces.cu:76](../../solver/forces.cu#L76) | Call | 1 |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:231](../../solver/forces.cu#L231) | Call | 1 |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:620](../../solver/forces.cu#L620) | Call | 3 |
| [`clear_values()`](../../solver/grid.cu#L68) | [solver/grid.cu:76](../../solver/grid.cu#L76) | Call | 2 |
| [`store()`](../../solver/grid_device.cuh#L47) | [solver/grid_device.cuh:48](../../solver/grid_device.cuh#L48) | Call | 1 |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1444](../../solver/particles.cu#L1444) | Call | 3 |
| [`hourglass_filter()`](../../solver/pressure.cu#L19) | [solver/pressure.cu:53](../../solver/pressure.cu#L53) | Call | 1 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:234](../../solver/pressure.cu#L234) | Call | 2 |
| [`gradient()`](../../solver/pressure.cu#L258) | [solver/pressure.cu:362](../../solver/pressure.cu#L362) | Call | 1 |
| [`restrict()`](../../solver/pressure.cu#L371) | [solver/pressure.cu:469](../../solver/pressure.cu#L469) | Call | 2 |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:557](../../solver/pressure.cu#L557) | Call | 1 |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:667](../../solver/pressure.cu#L667) | Call | 1 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:725](../../solver/pressure.cu#L725) | Call | 1 |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:762](../../solver/pressure.cu#L762) | Call | 1 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:795](../../solver/pressure.cu#L795) | Call | 1 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1160](../../solver/pressure.cu#L1160) | Call | 2 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1413](../../solver/pressure.cu#L1413) | Call | 2 |
| [`copy_pressure()`](../../solver/pressure.cu#L1555) | [solver/pressure.cu:1558](../../solver/pressure.cu#L1558) | Call | 1 |
| [`accumulate_pressure()`](../../solver/pressure.cu#L1560) | [solver/pressure.cu:1563](../../solver/pressure.cu#L1563) | Call | 1 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:334](../../solver/vorticles.cu#L334) | Call | 1 |
| [`bake_distance()`](../../app/simulation/mesh_volume.cu#L52) | [app/simulation/mesh_volume.cu:84](../../app/simulation/mesh_volume.cu#L84) | Call | 1 |
| [`process()`](../../app/simulation/volume_process.cu#L25) | [app/simulation/volume_process.cu:69](../../app/simulation/volume_process.cu#L69) | Call | 1 |

### `image_atomic_or()`

[grid_device.cuh:57](../../solver/grid_device.cuh#L57)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`workgroup_collision()`](../../solver/collision.cu#L107) | [solver/collision.cu:121](../../solver/collision.cu#L121) | Call | 1 |
