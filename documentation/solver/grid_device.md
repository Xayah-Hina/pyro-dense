# Grid Device

Provides typed voxel reads and writes, normalized texture sampling, layered curve sampling, and atomic updates to word fields.

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `load()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:234](../../solver/advection.cu#L234) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:945](../../solver/advection.cu#L945) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:563](../../solver/collision.cu#L563) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:39](../../solver/diffusion.cu#L39) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:59](../../solver/forces.cu#L59) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:88](../../solver/forces.cu#L88) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:148](../../solver/forces.cu#L148) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:414](../../solver/forces.cu#L414) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:292](../../headless/runtime/volume_process.cu#L292) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1654](../../solver/particles.cu#L1654) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:31](../../solver/pressure.cu#L31) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:130](../../solver/pressure.cu#L130) | [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:134](../../solver/pressure.cu#L134) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:259](../../solver/pressure.cu#L259) | [`gradient_fetch_and_encode()`](../../solver/pressure.cu#L258) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:322](../../solver/pressure.cu#L322) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:377](../../solver/pressure.cu#L377) | [`restrict_fetch_and_encode()`](../../solver/pressure.cu#L376) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:502](../../solver/pressure.cu#L502) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L488) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:568](../../solver/pressure.cu#L568) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:592](../../solver/pressure.cu#L592) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:610](../../solver/pressure.cu#L610) | [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L598) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:622](../../solver/pressure.cu#L622) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:685](../../solver/pressure.cu#L685) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:742](../../solver/pressure.cu#L742) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:780](../../solver/pressure.cu#L780) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1038](../../solver/pressure.cu#L1038) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1045](../../solver/pressure.cu#L1045) | [`corner_residual_fetch_and_encode2()`](../../solver/pressure.cu#L1044) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1107](../../solver/pressure.cu#L1107) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1281](../../solver/pressure.cu#L1281) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1289](../../solver/pressure.cu#L1289) | [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1287) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1393](../../solver/pressure.cu#L1393) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1581](../../solver/pressure.cu#L1581) | [`copy_pressure()`](../../solver/pressure.cu#L1578) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1586](../../solver/pressure.cu#L1586) | [`accumulate_pressure()`](../../solver/pressure.cu#L1583) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:242](../../solver/vorticles.cu#L242) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:334](../../solver/vorticles.cu#L334) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid_device.cuh:18](../../solver/grid_device.cuh#L18) | [`load_clamped()`](../../solver/grid_device.cuh#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `load_clamped()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:109](../../solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:912](../../solver/advection.cu#L912) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `load_uint()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:450](../../solver/collision.cu#L450) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:551](../../solver/collision.cu#L551) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:564](../../solver/collision.cu#L564) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:231](../../solver/pressure.cu#L231) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:318](../../solver/pressure.cu#L318) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:593](../../solver/pressure.cu#L593) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:811](../../solver/pressure.cu#L811) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1039](../../solver/pressure.cu#L1039) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1051](../../solver/pressure.cu#L1051) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1282](../../solver/pressure.cu#L1282) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1295](../../solver/pressure.cu#L1295) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_linear()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:346](../../solver/advection.cu#L346) | [`advect_resample_voxel_linear_texture()`](../../solver/advection.cu#L346) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:755](../../solver/advection.cu#L755) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:821](../../solver/advection.cu#L821) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:149](../../solver/forces.cu#L149) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:252](../../headless/runtime/volume_process.cu#L252) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:311](../../headless/runtime/volume_process.cu#L311) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×36 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:968](../../solver/particles.cu#L968) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1302](../../solver/particles.cu#L1302) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:81](../../solver/scene.cu#L81) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid_device.cuh:35](../../solver/grid_device.cuh#L35) | [`sample_offset()`](../../solver/grid_device.cuh#L34) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_curve()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:200](../../headless/runtime/volume_process.cu#L200) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:519](../../headless/runtime/volume_process.cu#L519) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1025](../../solver/particles.cu#L1025) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1259](../../solver/particles.cu#L1259) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1613](../../solver/particles.cu#L1613) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `sample_offset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:39](../../solver/forces.cu#L39) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:477](../../headless/runtime/volume_process.cu#L477) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `store()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:757](../../solver/advection.cu#L757) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:845](../../solver/advection.cu#L845) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:233](../../solver/collision.cu#L233) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:452](../../solver/collision.cu#L452) | [`prepare_collision_kernel()`](../../solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:549](../../solver/collision.cu#L549) | [`collision_boundaries()`](../../solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:566](../../solver/collision.cu#L566) | [`extrapolate()`](../../solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:68](../../solver/diffusion.cu#L68) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:47](../../solver/forces.cu#L47) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:75](../../solver/forces.cu#L75) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:230](../../solver/forces.cu#L230) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:617](../../solver/forces.cu#L617) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid.cu:76](../../solver/grid.cu#L76) | [`clear_values()`](../../solver/grid.cu#L68) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:603](../../headless/runtime/volume_process.cu#L603) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1656](../../solver/particles.cu#L1656) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:53](../../solver/pressure.cu#L53) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:234](../../solver/pressure.cu#L234) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:367](../../solver/pressure.cu#L367) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:479](../../solver/pressure.cu#L479) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:569](../../solver/pressure.cu#L569) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:679](../../solver/pressure.cu#L679) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:737](../../solver/pressure.cu#L737) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:774](../../solver/pressure.cu#L774) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:807](../../solver/pressure.cu#L807) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1178](../../solver/pressure.cu#L1178) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1436](../../solver/pressure.cu#L1436) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1581](../../solver/pressure.cu#L1581) | [`copy_pressure()`](../../solver/pressure.cu#L1578) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1586](../../solver/pressure.cu#L1586) | [`accumulate_pressure()`](../../solver/pressure.cu#L1583) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:336](../../solver/vorticles.cu#L336) | [`inject_vorticles()`](../../solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid_device.cuh:48](../../solver/grid_device.cuh#L48) | [`store()`](../../solver/grid_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `image_atomic_or()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:234](../../solver/collision.cu#L234) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
