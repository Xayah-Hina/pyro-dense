# Grid Device

Provides typed voxel reads and writes, normalized texture sampling, layered curve sampling, and atomic updates to word fields.

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `load()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/editor.cpp:185](../../editor/editor.cpp#L185) | [`Application::run_interactive()`](../../editor/editor.cpp#L182) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/editor.cpp:477](../../editor/editor.cpp#L477) | [`Application::run_batch()`](../../editor/editor.cpp#L476) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:41](../../pyro/main.cu#L41) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/graph.cu:2820](../../pyro/node/graph.cu#L2820) | [`Graph::load()`](../../pyro/node/graph.cu#L2820) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:234](../../pyro/solver/advection.cu#L234) | [`advect_resample_voxel_cubic_texture()`](../../pyro/solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:945](../../pyro/solver/advection.cu#L945) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:563](../../pyro/solver/collision.cu#L563) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:39](../../pyro/solver/diffusion.cu#L39) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:59](../../pyro/solver/forces.cu#L59) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:88](../../pyro/solver/forces.cu#L88) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:148](../../pyro/solver/forces.cu#L148) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:414](../../pyro/solver/forces.cu#L414) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:284](../../pyro/solver/output.cu#L284) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1654](../../pyro/solver/particles.cu#L1654) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:29](../../pyro/solver/pressure.cu#L29) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:127](../../pyro/solver/pressure.cu#L127) | [`divergence_fetch_and_encode()`](../../pyro/solver/pressure.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:131](../../pyro/solver/pressure.cu#L131) | [`divergence_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L130) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:233](../../pyro/solver/pressure.cu#L233) | [`gradient_fetch_and_encode()`](../../pyro/solver/pressure.cu#L232) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:296](../../pyro/solver/pressure.cu#L296) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:351](../../pyro/solver/pressure.cu#L351) | [`restrict_fetch_and_encode()`](../../pyro/solver/pressure.cu#L350) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:476](../../pyro/solver/pressure.cu#L476) | [`prolongate_fetch_and_encode()`](../../pyro/solver/pressure.cu#L462) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:542](../../pyro/solver/pressure.cu#L542) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:566](../../pyro/solver/pressure.cu#L566) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:584](../../pyro/solver/pressure.cu#L584) | [`corner_sor_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L572) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:596](../../pyro/solver/pressure.cu#L596) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:659](../../pyro/solver/pressure.cu#L659) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:716](../../pyro/solver/pressure.cu#L716) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:754](../../pyro/solver/pressure.cu#L754) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1012](../../pyro/solver/pressure.cu#L1012) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1019](../../pyro/solver/pressure.cu#L1019) | [`corner_residual_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1018) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1081](../../pyro/solver/pressure.cu#L1081) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1255](../../pyro/solver/pressure.cu#L1255) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1263](../../pyro/solver/pressure.cu#L1263) | [`vertex_correction_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1261) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1367](../../pyro/solver/pressure.cu#L1367) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1555](../../pyro/solver/pressure.cu#L1555) | [`copy_pressure()`](../../pyro/solver/pressure.cu#L1552) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1560](../../pyro/solver/pressure.cu#L1560) | [`accumulate_pressure()`](../../pyro/solver/pressure.cu#L1557) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:242](../../pyro/solver/vorticles.cu#L242) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:334](../../pyro/solver/vorticles.cu#L334) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid_device.cuh:18](../../pyro/solver/grid_device.cuh#L18) | [`load_clamped()`](../../pyro/solver/grid_device.cuh#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `load_clamped()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:109](../../pyro/solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../pyro/solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:912](../../pyro/solver/advection.cu#L912) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `load_uint()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:450](../../pyro/solver/collision.cu#L450) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:551](../../pyro/solver/collision.cu#L551) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:564](../../pyro/solver/collision.cu#L564) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:220](../../pyro/solver/pressure.cu#L220) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:292](../../pyro/solver/pressure.cu#L292) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:567](../../pyro/solver/pressure.cu#L567) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:785](../../pyro/solver/pressure.cu#L785) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1013](../../pyro/solver/pressure.cu#L1013) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1025](../../pyro/solver/pressure.cu#L1025) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1256](../../pyro/solver/pressure.cu#L1256) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1269](../../pyro/solver/pressure.cu#L1269) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_linear()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:346](../../pyro/solver/advection.cu#L346) | [`advect_resample_voxel_linear_texture()`](../../pyro/solver/advection.cu#L346) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:755](../../pyro/solver/advection.cu#L755) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:821](../../pyro/solver/advection.cu#L821) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:149](../../pyro/solver/forces.cu#L149) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:244](../../pyro/solver/output.cu#L244) | [`mask_sample_tricubic()`](../../pyro/solver/output.cu#L208) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:303](../../pyro/solver/output.cu#L303) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×36 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:968](../../pyro/solver/particles.cu#L968) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1302](../../pyro/solver/particles.cu#L1302) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:96](../../pyro/solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid_device.cuh:35](../../pyro/solver/grid_device.cuh#L35) | [`sample_offset()`](../../pyro/solver/grid_device.cuh#L34) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `sample_curve()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:192](../../pyro/solver/output.cu#L192) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:511](../../pyro/solver/output.cu#L511) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1025](../../pyro/solver/particles.cu#L1025) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1259](../../pyro/solver/particles.cu#L1259) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1613](../../pyro/solver/particles.cu#L1613) | [`scatter_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1579) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `sample_offset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:39](../../pyro/solver/forces.cu#L39) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:469](../../pyro/solver/output.cu#L469) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `store()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:757](../../pyro/solver/advection.cu#L757) | [`advect_texture()`](../../pyro/solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:845](../../pyro/solver/advection.cu#L845) | [`advect_kernel()`](../../pyro/solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:233](../../pyro/solver/collision.cu#L233) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:452](../../pyro/solver/collision.cu#L452) | [`prepare_collision_kernel()`](../../pyro/solver/collision.cu#L445) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:549](../../pyro/solver/collision.cu#L549) | [`collision_boundaries()`](../../pyro/solver/collision.cu#L544) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:566](../../pyro/solver/collision.cu#L566) | [`extrapolate()`](../../pyro/solver/collision.cu#L561) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:68](../../pyro/solver/diffusion.cu#L68) | [`diffuse_kernel()`](../../pyro/solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:47](../../pyro/solver/forces.cu#L47) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:75](../../pyro/solver/forces.cu#L75) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:230](../../pyro/solver/forces.cu#L230) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:617](../../pyro/solver/forces.cu#L617) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid.cu:76](../../pyro/solver/grid.cu#L76) | [`clear_values()`](../../pyro/solver/grid.cu#L68) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:595](../../pyro/solver/output.cu#L595) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1656](../../pyro/solver/particles.cu#L1656) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:51](../../pyro/solver/pressure.cu#L51) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:223](../../pyro/solver/pressure.cu#L223) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:341](../../pyro/solver/pressure.cu#L341) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:453](../../pyro/solver/pressure.cu#L453) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:543](../../pyro/solver/pressure.cu#L543) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:653](../../pyro/solver/pressure.cu#L653) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:711](../../pyro/solver/pressure.cu#L711) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:748](../../pyro/solver/pressure.cu#L748) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:781](../../pyro/solver/pressure.cu#L781) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1152](../../pyro/solver/pressure.cu#L1152) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1410](../../pyro/solver/pressure.cu#L1410) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1555](../../pyro/solver/pressure.cu#L1555) | [`copy_pressure()`](../../pyro/solver/pressure.cu#L1552) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1560](../../pyro/solver/pressure.cu#L1560) | [`accumulate_pressure()`](../../pyro/solver/pressure.cu#L1557) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:336](../../pyro/solver/vorticles.cu#L336) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid_device.cuh:48](../../pyro/solver/grid_device.cuh#L48) | [`store()`](../../pyro/solver/grid_device.cuh#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `image_atomic_or()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:234](../../pyro/solver/collision.cu#L234) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
