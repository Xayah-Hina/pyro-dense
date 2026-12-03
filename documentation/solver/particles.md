# Particles

The simulation particle pool holds 96-byte records in contiguous trail groups. Positions and emitter bounds in the USD binding use world coordinates. Dynamics convert between those coordinates and the fluid grid using the bounds and voxel size. Scene shape particles use a separate [descriptor and buffer](scene.md). [Record layout](../../solver/particles.cuh#L14) · [USD particle binding](../../app/simulation/simulation.cu#L393)

## Births, storage and dynamics

- `Particles::advance` carries fractional births per source, adds `burst_size` on a rising burst signal and multiplies the birth count by the trail-group width. Each source receives a contiguous slot interval and a range of IDs. The spawn kernel writes an ID per trail slot and retains the emitter index for dynamics, injection and lighting. [Birth scheduling](../../solver/particles.cu#L1565) · [Record writes](../../solver/particles.cu#L897)
- The active prefix ends at `spawn_cursor` and can include dead slots. A group-width change, insufficient capacity or 64 consecutive steps without births triggers selection of live leaders using `cub::DeviceSelect::If`. Repacking copies whole groups, truncates narrowed trails, and duplicates the old last slot with new IDs when widening them. A nonempty reservation rounds up to a power of two with a minimum of 256 slots. [Selection and capacity](../../solver/particles.cu#L1581) · [Group repacking](../../solver/particles.cu#L1327)
- Births and dynamics sample the projected velocity. Particle motion sweeps active particle-enabled colliders on one remaining-time interval, computes clearance from particle radius and signed distance, and resolves contacts using the normal, wall motion, restitution and sliding. Dynamics then handle domain boundaries, freezing and trails. [Swept motion](../../solver/particles.cu#L961) · [Dynamics dispatch](../../solver/particles.cu#L1677)
- The USD binding supports mesh emission (type 16) by passing a distance texture, candidate cells, grid extent, origin and spacing. The spawn branch samples the candidates and can project a point toward the surface before applying the emitter pose. [Mesh binding](../../app/simulation/simulation.cu#L426) · [Mesh sampling](../../solver/particles.cu#L637)

## Volume injection

Injection runs before the current step's births. With particles enabled it uploads the emitters' physics descriptors. If injection is enabled and the pool has slots and active channels, it clears a base-grid accumulation buffer, scatters eligible particles along their paths using one to ten samples, and applies the result to the grid. [Solver order](../../solver/solver.cu#L56) · [Injection dispatch](../../solver/particles.cu#L1524)

`lane[5]` maps velocity, smoke/color, temperature, fuel and flames to dense word offsets. Disabled channels map to −1. Each cell occupies `stride` words. Combustion adds smoke, fuel and flames and takes the maximum temperature. Colored smoke uses a packed smoke/RGB word and optionally a velocity word. Velocity is applied once per base cell. Scalar contributions reach the base grid and each separately simulated upscaled child. [Scatter operations](../../solver/particles.cu#L1385) · [Grid application](../../solver/particles.cu#L1416)

## `SimulationParticle`

Persistent GPU particle state. Several attributes share packed half pairs or flag bytes. [Declaration](../../solver/particles.cuh#L14)

```cpp
struct alignas(16) SimulationParticle {
    float3 position;
    unsigned int size_timeoffset;
    unsigned int velocity_xy;
    unsigned int velocityz_fuel;
    float current_lifetime;
    float lifetime;
    unsigned int color_xy;
    unsigned int color_zw;
    unsigned int padding_color[2];
    unsigned int packed_bounciness_sliding;
    unsigned int smoke_flames;
    unsigned int temperature_velocityscale;
    unsigned int occlusion_displaysize;
    float3 previous_position;
    unsigned int mass_physics;
    unsigned int id;
    unsigned int emitter_index;
    unsigned int padding1;
    unsigned int padding2;
};
```

| Member | Selected use sites |
| --- | --- |
| [`position`](../../solver/particles.cuh#L15) — Current world-space position. Dynamics retain the previous position for path-based injection. | [`spawn_particles_kernel()`](../../solver/particles.cu#L793) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L964) · [`update_particles_kernel()`](../../solver/particles.cu#L1069) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1371) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L71) · [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L27) |
| [`size_timeoffset`](../../solver/particles.cuh#L16) — Low half holds size. High half holds the birth-time offset used on the first step. | [`spawn_particles_kernel()`](../../solver/particles.cu#L795) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L969) · [`update_particles_kernel()`](../../solver/particles.cu#L1066) |
| [`velocity_xy`](../../solver/particles.cuh#L17) — Packed X and Y velocity components. | [`spawn_particles_kernel()`](../../solver/particles.cu#L804) · [`update_particles_kernel()`](../../solver/particles.cu#L1080) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L72) |
| [`velocityz_fuel`](../../solver/particles.cuh#L18) — Low half stores Z velocity and high half stores the fuel payload. | [`spawn_particles_kernel()`](../../solver/particles.cu#L802) · [`update_particles_kernel()`](../../solver/particles.cu#L1080) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1399) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L72) |
| [`current_lifetime`](../../solver/particles.cuh#L19) | [`spawn_particles_kernel()`](../../solver/particles.cu#L901) · [`update_particles_kernel()`](../../solver/particles.cu#L1081) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1386) · [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L41) |
| [`lifetime`](../../solver/particles.cuh#L20) — Lifetime in seconds. Positive lifetime marks a live particle. Repacking tests the group leader. | [`spawn_particles_kernel()`](../../solver/particles.cu#L900) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1048) · [`update_particles_kernel()`](../../solver/particles.cu#L1071) · [`LiveParticleGroup::operator()`](../../solver/particles.cu#L1330) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1362) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L69) · [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L24) |
| [`color_xy`](../../solver/particles.cuh#L21) — Packed red and green halves of the particle color. | [`spawn_particles_kernel()`](../../solver/particles.cu#L888) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1402) · [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L39) |
| [`color_zw`](../../solver/particles.cuh#L22) — Packed blue and alpha halves of the particle color. | [`spawn_particles_kernel()`](../../solver/particles.cu#L889) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1402) · [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L40) |
| [`padding_color`](../../solver/particles.cuh#L23) — Two reserved 32-bit words preserve the offsets in the 96-byte particle record. Particle lighting reads `color_xy` and `color_zw`. [Particle light scatter](../../app/render/interop.cu#L39) | — |
| [`packed_bounciness_sliding`](../../solver/particles.cuh#L24) — Bits 13–15 hold the fade, injection, and freeze flags. The upper two bytes hold bounciness and sliding. | [`spawn_particles_kernel()`](../../solver/particles.cu#L899) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1042) · [`update_particles_kernel()`](../../solver/particles.cu#L1072) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1361) |
| [`smoke_flames`](../../solver/particles.cuh#L25) — Packed smoke and flame payloads used by particle injection. | [`spawn_particles_kernel()`](../../solver/particles.cu#L799) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1396) |
| [`temperature_velocityscale`](../../solver/particles.cuh#L26) — Packed temperature and velocity injection scale. | [`spawn_particles_kernel()`](../../solver/particles.cu#L801) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1392) |
| [`occlusion_displaysize`](../../solver/particles.cuh#L27) | [`spawn_particles_kernel()`](../../solver/particles.cu#L907) · [`update_particles_kernel()`](../../solver/particles.cu#L1118) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1388) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L73) |
| [`previous_position`](../../solver/particles.cuh#L28) | [`spawn_particles_kernel()`](../../solver/particles.cu#L794) · [`update_particles_kernel()`](../../solver/particles.cu#L1069) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1371) |
| [`mass_physics`](../../solver/particles.cuh#L29) — Packed mass and physics coupling used by particle dynamics. | [`spawn_particles_kernel()`](../../solver/particles.cu#L798) · [`update_particles_kernel()`](../../solver/particles.cu#L1077) |
| [`id`](../../solver/particles.cuh#L30) — Persistent slot ID. Repacking keeps existing IDs and assigns new ones to any extra trail slots. | [`spawn_particles_kernel()`](../../solver/particles.cu#L909) · [`repack_particles_kernel()`](../../solver/particles.cu#L1339) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L74) |
| [`emitter_index`](../../solver/particles.cuh#L31) — Stable 32-bit source slot assigned at birth and carried through compaction. Dynamics, volume injection, and light scattering share this index. | [`spawn_particles_kernel()`](../../solver/particles.cu#L897) · [`scatter_particle_light_kernel()`](../../app/render/interop.cu#L23) · [`update_particles_kernel()`](../../solver/particles.cu#L1073) · [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1369) |
| [`padding1`](../../solver/particles.cuh#L32) | — |
| [`padding2`](../../solver/particles.cuh#L33) | — |

## `ParticleEmitter`

GPU emitter settings used by existing particles during dynamics and volume injection. [Declaration](../../solver/particles.cuh#L35)

```cpp
struct alignas(16) ParticleEmitter {
    float part_bounce_randomization;
    float part_tightness;
    float part_gravity_intensity;
    float part_velocity_damping;
    float part_colliders_repulsion_distance;
    float part_colliders_repulsion_intensity;
    int flags;
    int part_bound_type;
    int part_ground_type;
    int curve_fade_id;
    int size_curve;
    int start_shape;
    int num_shapes;
    int seed;
    float part_unfreeze_min_simulation_force;
    float part_unfreeze_min_particles_force;
};
```

| Member | Selected use sites |
| --- | --- |
| [`part_bounce_randomization`](../../solver/particles.cuh#L36) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1046) · [`update_particles_kernel()`](../../solver/particles.cu#L1194) |
| [`part_tightness`](../../solver/particles.cuh#L37) | [`update_particles_kernel()`](../../solver/particles.cu#L1104) |
| [`part_gravity_intensity`](../../solver/particles.cuh#L38) | [`update_particles_kernel()`](../../solver/particles.cu#L1091) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L477) |
| [`part_velocity_damping`](../../solver/particles.cuh#L39) | [`update_particles_kernel()`](../../solver/particles.cu#L1089) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L478) |
| [`part_colliders_repulsion_distance`](../../solver/particles.cuh#L40) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L996) |
| [`part_colliders_repulsion_intensity`](../../solver/particles.cuh#L41) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1000) |
| [`flags`](../../solver/particles.cuh#L42) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L999) · [`update_particles_kernel()`](../../solver/particles.cu#L1244) |
| [`part_bound_type`](../../solver/particles.cuh#L43) | [`update_particles_kernel()`](../../solver/particles.cu#L1202) |
| [`part_ground_type`](../../solver/particles.cuh#L44) | [`update_particles_kernel()`](../../solver/particles.cu#L1169) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L479) |
| [`curve_fade_id`](../../solver/particles.cuh#L45) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1387) |
| [`size_curve`](../../solver/particles.cuh#L46) | [`update_particles_kernel()`](../../solver/particles.cu#L1117) |
| [`start_shape`](../../solver/particles.cuh#L47) | [`update_particles_kernel()`](../../solver/particles.cu#L1248) |
| [`num_shapes`](../../solver/particles.cuh#L48) | [`update_particles_kernel()`](../../solver/particles.cu#L1248) |
| [`seed`](../../solver/particles.cuh#L49) | [`update_particles_kernel()`](../../solver/particles.cu#L1074) |
| [`part_unfreeze_min_simulation_force`](../../solver/particles.cuh#L50) | [`update_particles_kernel()`](../../solver/particles.cu#L1162) |
| [`part_unfreeze_min_particles_force`](../../solver/particles.cuh#L51) | [`update_particles_kernel()`](../../solver/particles.cu#L1106) |

## `ParticleSpawnConfig`

Controls one emitter's birth range, transform history, spawn geometry, initial attributes, and filters. [Declaration](../../solver/particles.cuh#L59)

```cpp
struct ParticleSpawnConfig {
    int part_trail_group{1};
    int num_shapes{};
    int start_shapes{};
    float3 min_bounds{};
    float3 max_bounds{};
    int emission_count{};
    unsigned int first_birth_id{};
    int first_slot{};
    float3 spawn_position{};
    float4 spawn_rotation{};
    float3 spawn_previous_position{};
    float4 spawn_previous_rotation{};
    float3 spawn_penultimate_position{};
    float4 spawn_penultimate_rotation{};
    float particles_size{};
    float particles_mass{};
    float particles_physics{};
    float particles_lifetime{};
    float4 particles_initial_color{};
    float particles_alpha{};
    int particles_initial_color_type{};
    int particles_initial_temperature_type{};
    float particles_max_speed{};
    float particles_lifetime_rnd{};
    float particles_time_rnd{};
    float particles_size_rnd{};
    float particles_mass_rnd{};
    float particles_physics_rnd{};
    int emitter_index{};
    int gradient_row{-1};
    int emitter_seed{};
    float time_in_seconds{};
    float particles_inv_cycle_duration{};
    float particles_inv_noise_frequency{};
    float particles_noise_speed{};
    float reference_velocity{};

    int emission_type{};
    int emission_style{};
    int emission_cond{};
    int entangled_count{};
    int clumped_count{};
    float clumped_size{};
    float particles_fading_probability{};
    float3 emission_box_size{};
    float emission_box_bevel{};
    float3 emission_ellipsoid_size{};
    float emission_sphere_radius{};
    float emission_cylinder_height{};
    float emission_cylinder_radius{};
    float emission_tube_thickness{};
    float emission_spiral_radius{};
    float emission_spiral_revolutions{};
    float emission_spiral_height{};
    float emission_spiral_pinching{};
    float emission_torus_minor_radius{};
    float emission_torus_major_radius{};
    cudaTextureObject_t mesh_texture{};
    const int* mesh_cells{};
    int mesh_cell_count{};
    int3 mesh_size{};
    float3 mesh_origin{};
    float mesh_spacing{};
    bool emission_surface{};
    float emission_jitter{};
    bool inject_components{};
    bool emit_frozen{};

    int part_initial_velocity_type{};
    float3 part_cone_direction{};
    bool part_cone_inherited{};
    float3 pos_force_offset{};
    float3 part_min_speed{};
    float3 part_max_speed{};
    bool part_extreme_speed{};
    float part_cone_spread{};
    float part_cone_filled{};
    float part_cone_rounding{};
    float part_emit_min{};
    float part_emit_max{};
    float part_speed_scale{};
    float particles_velocity_transfer{};
    float particles_force_rnd_coherent{};
    float particles_bounciness_min{};
    float particles_bounciness_max{};
    float particles_friction_min{};
    float particles_friction_max{};
    float particles_occlusion{};

    float part_inject_smoke{};
    float part_inject_flames{};
    float part_inject_temperature_min{};
    float part_inject_temperature_max{};
    int part_inject_temperature_ramp{};
    float part_inject_fuel{};
    float part_inject_velocity{};
    float units_scale{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`part_trail_group`](../../solver/particles.cuh#L60) | [`spawn_particles_kernel()`](../../solver/particles.cu#L374) · [`Particles::advance()`](../../solver/particles.cu#L1643) |
| [`num_shapes`](../../solver/particles.cuh#L61) | [`spawn_particles_kernel()`](../../solver/particles.cu#L767) |
| [`start_shapes`](../../solver/particles.cuh#L62) | [`spawn_particles_kernel()`](../../solver/particles.cu#L767) |
| [`min_bounds`](../../solver/particles.cuh#L63) | [`spawn_particles_kernel()`](../../solver/particles.cu#L765) · [`Particles::advance()`](../../solver/particles.cu#L1648) |
| [`max_bounds`](../../solver/particles.cuh#L64) | [`spawn_particles_kernel()`](../../solver/particles.cu#L765) · [`Particles::advance()`](../../solver/particles.cu#L1649) |
| [`emission_count`](../../solver/particles.cuh#L65) | [`spawn_particles_kernel()`](../../solver/particles.cu#L375) · [`Particles::advance()`](../../solver/particles.cu#L1644) |
| [`first_birth_id`](../../solver/particles.cuh#L66) — Base used in `id = first_birth_id + leader_slot_offset + trail_offset + 1`. | [`spawn_particles_kernel()`](../../solver/particles.cu#L390) · [`Particles::advance()`](../../solver/particles.cu#L1645) |
| [`first_slot`](../../solver/particles.cuh#L67) — Start of this source's new slots in the persistent pool. | [`spawn_particles_kernel()`](../../solver/particles.cu#L376) · [`Particles::advance()`](../../solver/particles.cu#L1646) |
| [`spawn_position`](../../solver/particles.cuh#L68) | [`spawn_particles_kernel()`](../../solver/particles.cu#L387) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L410) |
| [`spawn_rotation`](../../solver/particles.cuh#L69) | [`spawn_particles_kernel()`](../../solver/particles.cu#L388) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L411) |
| [`spawn_previous_position`](../../solver/particles.cuh#L70) | [`spawn_particles_kernel()`](../../solver/particles.cu#L385) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L410) |
| [`spawn_previous_rotation`](../../solver/particles.cuh#L71) | [`spawn_particles_kernel()`](../../solver/particles.cu#L386) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L411) |
| [`spawn_penultimate_position`](../../solver/particles.cuh#L72) | [`spawn_particles_kernel()`](../../solver/particles.cu#L385) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L410) |
| [`spawn_penultimate_rotation`](../../solver/particles.cuh#L73) | [`spawn_particles_kernel()`](../../solver/particles.cu#L386) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L411) |
| [`particles_size`](../../solver/particles.cuh#L74) | [`spawn_particles_kernel()`](../../solver/particles.cu#L795) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L460) |
| [`particles_mass`](../../solver/particles.cuh#L75) | [`spawn_particles_kernel()`](../../solver/particles.cu#L796) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L457) |
| [`particles_physics`](../../solver/particles.cuh#L76) | [`spawn_particles_kernel()`](../../solver/particles.cu#L797) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L459) |
| [`particles_lifetime`](../../solver/particles.cuh#L77) | [`spawn_particles_kernel()`](../../solver/particles.cu#L900) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L462) |
| [`particles_initial_color`](../../solver/particles.cuh#L78) | [`spawn_particles_kernel()`](../../solver/particles.cu#L803) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L472) |
| [`particles_alpha`](../../solver/particles.cuh#L79) | [`spawn_particles_kernel()`](../../solver/particles.cu#L888) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L473) |
| [`particles_initial_color_type`](../../solver/particles.cuh#L80) | [`spawn_particles_kernel()`](../../solver/particles.cu#L853) |
| [`particles_initial_temperature_type`](../../solver/particles.cuh#L81) | [`spawn_particles_kernel()`](../../solver/particles.cu#L814) |
| [`particles_max_speed`](../../solver/particles.cuh#L82) | [`spawn_particles_kernel()`](../../solver/particles.cu#L841) |
| [`particles_lifetime_rnd`](../../solver/particles.cuh#L83) | [`spawn_particles_kernel()`](../../solver/particles.cu#L900) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L463) |
| [`particles_time_rnd`](../../solver/particles.cuh#L84) | [`spawn_particles_kernel()`](../../solver/particles.cu#L788) |
| [`particles_size_rnd`](../../solver/particles.cuh#L85) | [`spawn_particles_kernel()`](../../solver/particles.cu#L795) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L461) |
| [`particles_mass_rnd`](../../solver/particles.cuh#L86) | [`spawn_particles_kernel()`](../../solver/particles.cu#L796) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L458) |
| [`particles_physics_rnd`](../../solver/particles.cuh#L87) | [`spawn_particles_kernel()`](../../solver/particles.cu#L797) |
| [`emitter_index`](../../solver/particles.cuh#L88) | [`spawn_particles_kernel()`](../../solver/particles.cu#L897) · [`Particles::advance()`](../../solver/particles.cu#L1647) |
| [`gradient_row`](../../solver/particles.cuh#L89) — Layer for gradient-based birth color. A negative row uses `particles_initial_color` in that branch. The current USD binding initializes a white birth color and leaves the gradient row at −1. | [`spawn_particles_kernel()`](../../solver/particles.cu#L886) |
| [`emitter_seed`](../../solver/particles.cuh#L90) | [`spawn_particles_kernel()`](../../solver/particles.cu#L390) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L464) |
| [`time_in_seconds`](../../solver/particles.cuh#L91) | [`spawn_particles_kernel()`](../../solver/particles.cu#L390) · [`Particles::advance()`](../../solver/particles.cu#L1650) |
| [`particles_inv_cycle_duration`](../../solver/particles.cuh#L92) | [`spawn_particles_kernel()`](../../solver/particles.cu#L828) |
| [`particles_inv_noise_frequency`](../../solver/particles.cuh#L93) | [`spawn_particles_kernel()`](../../solver/particles.cu#L821) |
| [`particles_noise_speed`](../../solver/particles.cuh#L94) | [`spawn_particles_kernel()`](../../solver/particles.cu#L822) |
| [`reference_velocity`](../../solver/particles.cuh#L95) | [`spawn_particles_kernel()`](../../solver/particles.cu#L760) |
| [`emission_type`](../../solver/particles.cuh#L100) | [`spawn_particles_kernel()`](../../solver/particles.cu#L484) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L420) |
| [`emission_style`](../../solver/particles.cuh#L101) | [`spawn_particles_kernel()`](../../solver/particles.cu#L411) |
| [`emission_cond`](../../solver/particles.cuh#L102) | [`spawn_particles_kernel()`](../../solver/particles.cu#L758) |
| [`entangled_count`](../../solver/particles.cuh#L103) | [`sample_entangled()`](../../solver/particles.cu#L359) · [`spawn_particles_kernel()`](../../solver/particles.cu#L418) |
| [`clumped_count`](../../solver/particles.cuh#L104) | [`spawn_particles_kernel()`](../../solver/particles.cu#L422) |
| [`clumped_size`](../../solver/particles.cuh#L105) | [`clump_hash()`](../../solver/particles.cu#L152) · [`spawn_particles_kernel()`](../../solver/particles.cu#L475) |
| [`particles_fading_probability`](../../solver/particles.cuh#L106) | [`spawn_particles_kernel()`](../../solver/particles.cu#L898) |
| [`emission_box_size`](../../solver/particles.cuh#L107) — For capsule sources, X holds the axial segment length and Y holds the radius. The Z-aligned sampling box has half-extents (radius, radius, half-length + radius). [Capsule sampling](../../solver/particles.cu#L235) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L166) · [`signed_distance_capsule_particles()`](../../solver/particles.cu#L176) · [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L189) · [`signed_distance_cone()`](../../solver/particles.cu#L199) · [`signed_distance_cone_rounded()`](../../solver/particles.cu#L216) · [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L229) · [`get_spawned_pos_capsule()`](../../solver/particles.cu#L237) · [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L243) · [`get_spawned_pos_cone()`](../../solver/particles.cu#L251) · [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L258) · [`spawn_particles_kernel()`](../../solver/particles.cu#L507) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L425) |
| [`emission_box_bevel`](../../solver/particles.cuh#L108) | [`signed_distance_rounded_box()`](../../solver/particles.cu#L166) · [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L230) |
| [`emission_ellipsoid_size`](../../solver/particles.cuh#L109) | [`spawn_particles_kernel()`](../../solver/particles.cu#L536) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L422) |
| [`emission_sphere_radius`](../../solver/particles.cuh#L110) | [`spawn_particles_kernel()`](../../solver/particles.cu#L521) |
| [`emission_cylinder_height`](../../solver/particles.cuh#L111) | [`spawn_particles_kernel()`](../../solver/particles.cu#L569) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L440) |
| [`emission_cylinder_radius`](../../solver/particles.cuh#L112) | [`spawn_particles_kernel()`](../../solver/particles.cu#L568) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L441) |
| [`emission_tube_thickness`](../../solver/particles.cuh#L113) | [`spawn_particles_kernel()`](../../solver/particles.cu#L585) |
| [`emission_spiral_radius`](../../solver/particles.cuh#L114) | [`spawn_particles_kernel()`](../../solver/particles.cu#L605) |
| [`emission_spiral_revolutions`](../../solver/particles.cuh#L115) | [`spawn_particles_kernel()`](../../solver/particles.cu#L604) |
| [`emission_spiral_height`](../../solver/particles.cuh#L116) | [`spawn_particles_kernel()`](../../solver/particles.cu#L606) |
| [`emission_spiral_pinching`](../../solver/particles.cuh#L117) | [`spawn_particles_kernel()`](../../solver/particles.cu#L605) |
| [`emission_torus_minor_radius`](../../solver/particles.cuh#L118) | [`spawn_particles_kernel()`](../../solver/particles.cu#L621) |
| [`emission_torus_major_radius`](../../solver/particles.cuh#L119) | [`spawn_particles_kernel()`](../../solver/particles.cu#L622) |
| [`mesh_texture`](../../solver/particles.cuh#L120) | [`spawn_particles_kernel()`](../../solver/particles.cu#L644) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L429) |
| [`mesh_cells`](../../solver/particles.cuh#L121) — Candidate mesh cells for birth sampling. `mesh_cell_count` is the length of this index list. | [`spawn_particles_kernel()`](../../solver/particles.cu#L640) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L430) |
| [`mesh_cell_count`](../../solver/particles.cuh#L122) | [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L431) |
| [`mesh_size`](../../solver/particles.cuh#L123) | [`spawn_particles_kernel()`](../../solver/particles.cu#L637) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L432) |
| [`mesh_origin`](../../solver/particles.cuh#L124) | [`spawn_particles_kernel()`](../../solver/particles.cu#L675) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L433) |
| [`mesh_spacing`](../../solver/particles.cuh#L125) — Mesh sampling-grid spacing used with `mesh_origin` when converting the accepted grid point to emitter-local coordinates. | [`spawn_particles_kernel()`](../../solver/particles.cu#L675) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L434) |
| [`emission_surface`](../../solver/particles.cuh#L126) | [`spawn_particles_kernel()`](../../solver/particles.cu#L479) |
| [`emission_jitter`](../../solver/particles.cuh#L127) | [`spawn_particles_kernel()`](../../solver/particles.cu#L697) |
| [`inject_components`](../../solver/particles.cuh#L128) | [`spawn_particles_kernel()`](../../solver/particles.cu#L898) · [`Particles::advance()`](../../solver/particles.cu#L1659) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L474) |
| [`emit_frozen`](../../solver/particles.cuh#L129) | [`spawn_particles_kernel()`](../../solver/particles.cu#L898) |
| [`part_initial_velocity_type`](../../solver/particles.cuh#L134) | [`spawn_particles_kernel()`](../../solver/particles.cu#L698) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L454) |
| [`part_cone_direction`](../../solver/particles.cuh#L135) | [`spawn_particles_kernel()`](../../solver/particles.cu#L724) |
| [`part_cone_inherited`](../../solver/particles.cuh#L136) | [`spawn_particles_kernel()`](../../solver/particles.cu#L724) |
| [`pos_force_offset`](../../solver/particles.cuh#L137) | [`spawn_particles_kernel()`](../../solver/particles.cu#L743) |
| [`part_min_speed`](../../solver/particles.cuh#L138) | [`spawn_particles_kernel()`](../../solver/particles.cu#L703) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L455) |
| [`part_max_speed`](../../solver/particles.cuh#L139) | [`spawn_particles_kernel()`](../../solver/particles.cu#L703) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L455) |
| [`part_extreme_speed`](../../solver/particles.cuh#L140) | [`spawn_particles_kernel()`](../../solver/particles.cu#L702) |
| [`part_cone_spread`](../../solver/particles.cuh#L141) | [`spawn_particles_kernel()`](../../solver/particles.cu#L715) |
| [`part_cone_filled`](../../solver/particles.cuh#L142) | [`spawn_particles_kernel()`](../../solver/particles.cu#L717) |
| [`part_cone_rounding`](../../solver/particles.cuh#L143) | [`spawn_particles_kernel()`](../../solver/particles.cu#L716) |
| [`part_emit_min`](../../solver/particles.cuh#L144) | [`spawn_particles_kernel()`](../../solver/particles.cu#L723) |
| [`part_emit_max`](../../solver/particles.cuh#L145) | [`spawn_particles_kernel()`](../../solver/particles.cu#L723) |
| [`part_speed_scale`](../../solver/particles.cuh#L146) | [`spawn_particles_kernel()`](../../solver/particles.cu#L704) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L456) |
| [`particles_velocity_transfer`](../../solver/particles.cuh#L147) | [`spawn_particles_kernel()`](../../solver/particles.cu#L781) |
| [`particles_force_rnd_coherent`](../../solver/particles.cuh#L148) | [`spawn_particles_kernel()`](../../solver/particles.cu#L701) |
| [`particles_bounciness_min`](../../solver/particles.cuh#L149) | [`spawn_particles_kernel()`](../../solver/particles.cu#L902) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L465) |
| [`particles_bounciness_max`](../../solver/particles.cuh#L150) | [`spawn_particles_kernel()`](../../solver/particles.cu#L902) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L466) |
| [`particles_friction_min`](../../solver/particles.cuh#L151) | [`spawn_particles_kernel()`](../../solver/particles.cu#L904) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L467) |
| [`particles_friction_max`](../../solver/particles.cuh#L152) | [`spawn_particles_kernel()`](../../solver/particles.cu#L904) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L468) |
| [`particles_occlusion`](../../solver/particles.cuh#L153) | [`spawn_particles_kernel()`](../../solver/particles.cu#L907) |
| [`part_inject_smoke`](../../solver/particles.cuh#L158) | [`spawn_particles_kernel()`](../../solver/particles.cu#L799) · [`Particles::advance()`](../../solver/particles.cu#L1661) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L469) |
| [`part_inject_flames`](../../solver/particles.cuh#L159) | [`spawn_particles_kernel()`](../../solver/particles.cu#L800) · [`Particles::advance()`](../../solver/particles.cu#L1664) |
| [`part_inject_temperature_min`](../../solver/particles.cuh#L160) | [`spawn_particles_kernel()`](../../solver/particles.cu#L848) · [`Particles::advance()`](../../solver/particles.cu#L1662) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L471) |
| [`part_inject_temperature_max`](../../solver/particles.cuh#L161) | [`spawn_particles_kernel()`](../../solver/particles.cu#L848) · [`Particles::advance()`](../../solver/particles.cu#L1662) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L471) |
| [`part_inject_temperature_ramp`](../../solver/particles.cuh#L162) | [`spawn_particles_kernel()`](../../solver/particles.cu#L847) |
| [`part_inject_fuel`](../../solver/particles.cuh#L163) | [`spawn_particles_kernel()`](../../solver/particles.cu#L802) · [`Particles::advance()`](../../solver/particles.cu#L1663) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L470) |
| [`part_inject_velocity`](../../solver/particles.cuh#L164) | [`spawn_particles_kernel()`](../../solver/particles.cu#L801) · [`Particles::advance()`](../../solver/particles.cu#L1660) |
| [`units_scale`](../../solver/particles.cuh#L165) | [`spawn_particles_kernel()`](../../solver/particles.cu#L693) · [`Particles::advance()`](../../solver/particles.cu#L1651) |

## `ParticleDynamicsConfig`

Supplies domain bounds, timestep, unit conversion, and trail controls for a particle update. [Declaration](../../solver/particles.cuh#L171)

```cpp
struct ParticleDynamicsConfig {
    float part_trail_inertia{};
    float part_trail_inverted_ramp{};
    int part_trail_group{1};
    int part_trail_folding{1};
    float part_trail_sphere_radius{};
    float part_trail_sphere_stretch{};
    float3 min_bounds{};
    float3 max_bounds{};
    float part_simulation_connected{};
    int forces_count{};
    float delta_time{};
    float units_scale{};
    float time_in_seconds{};
    int part_trail_type{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`part_trail_inertia`](../../solver/particles.cuh#L172) | [`update_particles_kernel()`](../../solver/particles.cu#L1292) |
| [`part_trail_inverted_ramp`](../../solver/particles.cuh#L173) | [`update_particles_kernel()`](../../solver/particles.cu#L1291) |
| [`part_trail_group`](../../solver/particles.cuh#L174) | [`update_particles_kernel()`](../../solver/particles.cu#L1057) · [`Particles::reset()`](../../solver/particles.cu#L1499) · [`Particles::advance()`](../../solver/particles.cu#L1565) |
| [`part_trail_folding`](../../solver/particles.cuh#L175) | [`update_particles_kernel()`](../../solver/particles.cu#L1280) |
| [`part_trail_sphere_radius`](../../solver/particles.cuh#L176) | [`update_particles_kernel()`](../../solver/particles.cu#L1128) |
| [`part_trail_sphere_stretch`](../../solver/particles.cuh#L177) | [`update_particles_kernel()`](../../solver/particles.cu#L1132) |
| [`min_bounds`](../../solver/particles.cuh#L178) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L968) · [`update_particles_kernel()`](../../solver/particles.cu#L1093) · [`Particles::advance()`](../../solver/particles.cu#L1679) |
| [`max_bounds`](../../solver/particles.cuh#L179) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L968) · [`update_particles_kernel()`](../../solver/particles.cu#L1093) · [`Particles::advance()`](../../solver/particles.cu#L1680) |
| [`part_simulation_connected`](../../solver/particles.cuh#L180) | [`update_particles_kernel()`](../../solver/particles.cu#L1160) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L401) |
| [`forces_count`](../../solver/particles.cuh#L181) | [`update_particles_kernel()`](../../solver/particles.cu#L1102) · [`Particles::advance()`](../../solver/particles.cu#L1684) |
| [`delta_time`](../../solver/particles.cuh#L182) | [`update_particles_kernel()`](../../solver/particles.cu#L1066) · [`Particles::advance()`](../../solver/particles.cu#L1681) |
| [`units_scale`](../../solver/particles.cuh#L183) — Conversion factor set to `voxel_size * 100` by the host. | [`update_particles_kernel()`](../../solver/particles.cu#L1103) · [`Particles::advance()`](../../solver/particles.cu#L1682) |
| [`time_in_seconds`](../../solver/particles.cuh#L184) | [`update_particles_kernel()`](../../solver/particles.cu#L1074) · [`Particles::advance()`](../../solver/particles.cu#L1683) |
| [`part_trail_type`](../../solver/particles.cuh#L185) | [`update_particles_kernel()`](../../solver/particles.cu#L1120) |

## `ParticleSource`

Host emitter state with separate spawn and dynamics settings. [Declaration](../../solver/particles.cuh#L191)

```cpp
struct ParticleSource {
    ParticleSpawnConfig spawn;
    ParticleEmitter physics;
    float rate;
    float burst_size;
    bool active;
    bool burst;
};
```

| Member | Selected use sites |
| --- | --- |
| [`spawn`](../../solver/particles.cuh#L192) | [`Particles::advance()`](../../solver/particles.cu#L1642) |
| [`physics`](../../solver/particles.cuh#L193) | [`Particles::inject_volume()`](../../solver/particles.cu#L1528) |
| [`rate`](../../solver/particles.cuh#L194) | [`Particles::advance()`](../../solver/particles.cu#L1573) |
| [`burst_size`](../../solver/particles.cuh#L195) | [`Particles::advance()`](../../solver/particles.cu#L1576) |
| [`active`](../../solver/particles.cuh#L196) | [`Particles::advance()`](../../solver/particles.cu#L1573) |
| [`burst`](../../solver/particles.cuh#L197) | [`Particles::advance()`](../../solver/particles.cu#L1576) |

## `ParticleSourceState`

Tracks fractional births and the previous burst signal. [Declaration](../../solver/particles.cuh#L199)

```cpp
struct ParticleSourceState {
    double fraction{};
    bool burst{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`fraction`](../../solver/particles.cuh#L200) — Unspent fractional births carried forward to the next step. | [`Particles::advance()`](../../solver/particles.cu#L1573) |
| [`burst`](../../solver/particles.cuh#L201) — Previous burst signal used to detect the next rising edge. | [`Particles::advance()`](../../solver/particles.cu#L1576) |

## `Particles`

Owns GPU particle data, scratch buffers, gradients, and CPU scheduling state. [Declaration](../../solver/particles.cuh#L204)

```cpp
struct Particles {
    std::vector<ParticleSource> sources;
    std::vector<ParticleSourceState> source_states;
    ParticleDynamicsConfig dynamics;
    bool enabled{};
    bool inject{};
    float3 minimum{};
    float3 maximum{};
    std::vector<DistanceOp> shapes;
    Field<Format::float4> gradients;

    unsigned int capacity{};
    unsigned int spawn_cursor{};
    unsigned int total_born{};
    ::cuda::buffer<SimulationParticle, ::cuda::mr::device_accessible> storage;
    ::cuda::buffer<ParticleEmitter, ::cuda::mr::device_accessible> emitters;
    ::cuda::buffer<DistanceOp, ::cuda::mr::device_accessible> shape_storage;
    ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> accumulation;
    Particles(::cuda::device_memory_pool& pool, ::cuda::stream_ref stream);
    void reset();
    void upload_gradients(int2 size, ::cuda::std::span<const float4> values);
    void inject_volume(Grid& grid, const Scene& scene, bool colored_smoke, bool fast_upscaler);
    void advance(Grid& grid, const Scene& scene, float fps, float voxel_size, float time);

private:
    ::cuda::device_memory_pool& pool;
    ::cuda::stream_ref stream;
    FieldStorage gradient_storage;
    unsigned int stored_group_size{1};
    unsigned int idle_steps{};
    unsigned int injection_channels{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`sources`](../../solver/particles.cuh#L205) — Per-source spawn and physics settings. Each particle retains the source index for dynamics and volume injection. | [`Particles::inject_volume()`](../../solver/particles.cu#L1527) · [`Particles::advance()`](../../solver/particles.cu#L1567) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L403) |
| [`source_states`](../../solver/particles.cuh#L206) | [`Particles::reset()`](../../solver/particles.cu#L1497) · [`Particles::advance()`](../../solver/particles.cu#L1568) |
| [`dynamics`](../../solver/particles.cuh#L207) | [`Particles::reset()`](../../solver/particles.cu#L1499) · [`Particles::advance()`](../../solver/particles.cu#L1565) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L401) |
| [`enabled`](../../solver/particles.cuh#L208) | [`Particles::inject_volume()`](../../solver/particles.cu#L1525) · [`Particles::advance()`](../../solver/particles.cu#L1558) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L397) |
| [`inject`](../../solver/particles.cuh#L209) | [`Particles::inject_volume()`](../../solver/particles.cu#L1531) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L475) |
| [`minimum`](../../solver/particles.cuh#L210) | [`Particles::inject_volume()`](../../solver/particles.cu#L1532) · [`Particles::advance()`](../../solver/particles.cu#L1648) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L399) · [`Interop::publish()`](../../app/render/interop.cu#L138) |
| [`maximum`](../../solver/particles.cuh#L211) | [`Particles::inject_volume()`](../../solver/particles.cu#L1532) · [`Particles::advance()`](../../solver/particles.cu#L1649) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L400) · [`Interop::publish()`](../../app/render/interop.cu#L138) |
| [`shapes`](../../solver/particles.cuh#L212) | [`Particles::advance()`](../../solver/particles.cu#L1632) |
| [`gradients`](../../solver/particles.cuh#L213) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1507) · [`Particles::advance()`](../../solver/particles.cu#L1657) |
| [`capacity`](../../solver/particles.cuh#L218) — Allocated pool slots. Only the prefix ending at `spawn_cursor` participates in simulation. | [`Particles::advance()`](../../solver/particles.cu#L1583) |
| [`spawn_cursor`](../../solver/particles.cuh#L219) — Length of the initialized prefix, including dead slots pending repacking. | [`Particles::reset()`](../../solver/particles.cu#L1498) · [`Particles::inject_volume()`](../../solver/particles.cu#L1531) · [`Particles::advance()`](../../solver/particles.cu#L1581) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L60) · [`Interop::publish()`](../../app/render/interop.cu#L134) |
| [`total_born`](../../solver/particles.cuh#L220) — Running ID base used for new births and extra trail slots created when a group widens. | [`Particles::reset()`](../../solver/particles.cu#L1498) · [`Particles::advance()`](../../solver/particles.cu#L1612) |
| [`storage`](../../solver/particles.cuh#L221) | [`Particles::inject_volume()`](../../solver/particles.cu#L1532) · [`Particles::advance()`](../../solver/particles.cu#L1590) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L62) · [`Interop::publish()`](../../app/render/interop.cu#L138) |
| [`emitters`](../../solver/particles.cuh#L222) | [`Particles::inject_volume()`](../../solver/particles.cu#L1529) · [`Particles::advance()`](../../solver/particles.cu#L1686) |
| [`shape_storage`](../../solver/particles.cuh#L223) | [`Particles::advance()`](../../solver/particles.cu#L1632) |
| [`accumulation`](../../solver/particles.cuh#L224) | [`Particles::inject_volume()`](../../solver/particles.cu#L1536) · [`Particles::advance()`](../../solver/particles.cu#L1605) |
| [`pool`](../../solver/particles.cuh#L232) | [`Particles::inject_volume()`](../../solver/particles.cu#L1529) · [`Particles::advance()`](../../solver/particles.cu#L1585) |
| [`stream`](../../solver/particles.cuh#L233) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1508) · [`Particles::inject_volume()`](../../solver/particles.cu#L1529) · [`Particles::advance()`](../../solver/particles.cu#L1585) |
| [`gradient_storage`](../../solver/particles.cuh#L234) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1509) |
| [`stored_group_size`](../../solver/particles.cuh#L235) — Width of the groups currently represented in storage. | [`Particles::reset()`](../../solver/particles.cu#L1499) · [`Particles::advance()`](../../solver/particles.cu#L1583) |
| [`idle_steps`](../../solver/particles.cuh#L236) — Consecutive steps with an occupied pool and no births since the last selection or birth. | [`Particles::reset()`](../../solver/particles.cu#L1498) · [`Particles::advance()`](../../solver/particles.cu#L1582) |
| [`injection_channels`](../../solver/particles.cuh#L237) — Bits seen at birth for velocity, smoke, temperature, fuel and flames. These select the per-cell accumulation layout. | [`Particles::reset()`](../../solver/particles.cu#L1498) · [`Particles::inject_volume()`](../../solver/particles.cu#L1531) · [`Particles::advance()`](../../solver/particles.cu#L1604) |

## `ParticleSpawnParameters`

Binds the destination pool, scene queries, fluid velocity, curves and gradients for a single source's birth interval. `config.first_birth_id` and `config.first_slot` provide the ID base and destination offset. [Declaration](../../solver/particles.cu#L21)

```cpp
struct ParticleSpawnParameters {
    ParticleSpawnConfig config;
    SimulationParticle* particles{};
    SceneQueries queries;
    Field<Format::half4> velocity;
    Field<Format::float1> curves;
    cudaTextureObject_t gradients{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`config`](../../solver/particles.cu#L22) | [`clump_hash()`](../../solver/particles.cu#L152) · [`signed_distance_rounded_box()`](../../solver/particles.cu#L166) · [`signed_distance_capsule_particles()`](../../solver/particles.cu#L176) · [`signed_distance_rounded_cylinder()`](../../solver/particles.cu#L189) · [`signed_distance_cone()`](../../solver/particles.cu#L199) · [`signed_distance_cone_rounded()`](../../solver/particles.cu#L216) · [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L229) · [`get_spawned_pos_capsule()`](../../solver/particles.cu#L237) · [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L243) · [`get_spawned_pos_cone()`](../../solver/particles.cu#L251) · [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L258) · [`sample_entangled()`](../../solver/particles.cu#L359) · [`spawn_particles_kernel()`](../../solver/particles.cu#L374) · [`Particles::advance()`](../../solver/particles.cu#L1642) |
| [`particles`](../../solver/particles.cu#L23) | [`spawn_particles_kernel()`](../../solver/particles.cu#L910) · [`Particles::advance()`](../../solver/particles.cu#L1652) |
| [`queries`](../../solver/particles.cu#L24) | [`spawn_particles_kernel()`](../../solver/particles.cu#L767) · [`Particles::advance()`](../../solver/particles.cu#L1653) |
| [`velocity`](../../solver/particles.cu#L25) | [`spawn_particles_kernel()`](../../solver/particles.cu#L764) · [`Particles::advance()`](../../solver/particles.cu#L1655) |
| [`curves`](../../solver/particles.cu#L26) | [`spawn_particles_kernel()`](../../solver/particles.cu#L847) · [`Particles::advance()`](../../solver/particles.cu#L1656) |
| [`gradients`](../../solver/particles.cu#L27) | [`spawn_particles_kernel()`](../../solver/particles.cu#L886) · [`Particles::advance()`](../../solver/particles.cu#L1657) |

## `ParticleDynamicsParameters`

Binds the pool, emitters, scene queries, collision inputs, curves, and fluid velocity. [Declaration](../../solver/particles.cu#L29)

```cpp
struct ParticleDynamicsParameters {
    ParticleDynamicsConfig config;
    SimulationParticle* particles{};
    const ParticleEmitter* emitters{};
    const DistanceOp* particle_shapes{};
    const DistanceOp* collision_shapes{};
    Collider colliders[8]{};
    int collider_count{};
    unsigned int count{};
    SceneQueries queries;
    Field<Format::half4> velocity;
    Field<Format::float1> curves;

    __device__ void move_particle(SimulationParticle& pt, float3& particle_velocity, float3 force_displacement, float dt,
                                  const ParticleEmitter& emitter, int seed, bool& frozen) const;
};
```

| Member | Selected use sites |
| --- | --- |
| [`config`](../../solver/particles.cu#L30) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L968) · [`update_particles_kernel()`](../../solver/particles.cu#L1057) · [`Particles::advance()`](../../solver/particles.cu#L1678) |
| [`particles`](../../solver/particles.cu#L31) | [`update_particles_kernel()`](../../solver/particles.cu#L1065) · [`Particles::advance()`](../../solver/particles.cu#L1685) |
| [`emitters`](../../solver/particles.cu#L32) | [`update_particles_kernel()`](../../solver/particles.cu#L1073) · [`Particles::advance()`](../../solver/particles.cu#L1686) |
| [`particle_shapes`](../../solver/particles.cu#L33) | [`particle_mask()`](../../solver/particles.cu#L931) · [`Particles::advance()`](../../solver/particles.cu#L1687) |
| [`collision_shapes`](../../solver/particles.cu#L34) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L1002) · [`Particles::advance()`](../../solver/particles.cu#L1688) |
| [`colliders`](../../solver/particles.cu#L35) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L982) · [`Particles::advance()`](../../solver/particles.cu#L1689) |
| [`collider_count`](../../solver/particles.cu#L36) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L963) · [`Particles::advance()`](../../solver/particles.cu#L1690) |
| [`count`](../../solver/particles.cu#L37) | [`update_particles_kernel()`](../../solver/particles.cu#L1058) · [`Particles::advance()`](../../solver/particles.cu#L1691) |
| [`queries`](../../solver/particles.cu#L38) | [`particle_mask()`](../../solver/particles.cu#L930) · [`update_particles_kernel()`](../../solver/particles.cu#L1102) · [`Particles::advance()`](../../solver/particles.cu#L1692) |
| [`velocity`](../../solver/particles.cu#L39) | [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L968) · [`update_particles_kernel()`](../../solver/particles.cu#L1094) · [`Particles::advance()`](../../solver/particles.cu#L1694) |
| [`curves`](../../solver/particles.cu#L40) | [`update_particles_kernel()`](../../solver/particles.cu#L1117) · [`Particles::advance()`](../../solver/particles.cu#L1695) |

## `ParticleInjectionParameters`

Maps the active particle slots and emitter descriptors onto a compact per-cell accumulation buffer. `lane` and `stride` describe the storage chosen for this injection. [Declaration](../../solver/particles.cu#L45)

```cpp
struct ParticleInjectionParameters {
    const SimulationParticle* particles;
    const ParticleEmitter* emitters;
    unsigned int* accumulation;
    unsigned int count;
    float3 minimum;
    float3 maximum;
    int3 size;
    bool colored_smoke;
    Field<Format::float1> curves;
    int lane[5];
    int stride;
};
```

| Member | Selected use sites |
| --- | --- |
| [`particles`](../../solver/particles.cu#L46) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1360) |
| [`emitters`](../../solver/particles.cu#L47) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1369) |
| [`accumulation`](../../solver/particles.cu#L48) — Base-grid accumulation buffer containing `stride` words per cell. | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1385) · [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1421) · [`Particles::inject_volume()`](../../solver/particles.cu#L1537) |
| [`count`](../../solver/particles.cu#L49) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1359) · [`Particles::inject_volume()`](../../solver/particles.cu#L1544) |
| [`minimum`](../../solver/particles.cu#L50) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1370) |
| [`maximum`](../../solver/particles.cu#L51) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1370) |
| [`size`](../../solver/particles.cu#L52) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1370) · [`Particles::inject_volume()`](../../solver/particles.cu#L1545) |
| [`colored_smoke`](../../solver/particles.cu#L53) | [`Particles::inject_volume()`](../../solver/particles.cu#L1548) |
| [`curves`](../../solver/particles.cu#L54) | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1387) |
| [`lane`](../../solver/particles.cu#L55) — Dense offset for each of the five logical channels. Disabled channels have offset −1. | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1389) · [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1422) · [`Particles::inject_volume()`](../../solver/particles.cu#L1534) |
| [`stride`](../../solver/particles.cu#L56) — Number of allocated words per base cell. | [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1385) · [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1421) · [`Particles::inject_volume()`](../../solver/particles.cu#L1534) |

## `LiveParticleGroup`

Predicate passed to CUB selection during pool repacking. A group is live when its leader at `group * width` has positive lifetime. [Declaration](../../solver/particles.cu#L1327)

```cpp
struct LiveParticleGroup {
    const SimulationParticle* particles;
    unsigned int width;
    __device__ bool operator()(unsigned int group) const { return particles[group * width].lifetime > 0.f; }
};
```

| Member | Selected use sites |
| --- | --- |
| [`particles`](../../solver/particles.cu#L1328) | [`LiveParticleGroup::operator()`](../../solver/particles.cu#L1330) |
| [`width`](../../solver/particles.cu#L1329) | [`LiveParticleGroup::operator()`](../../solver/particles.cu#L1330) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `particle_normalize()`

[particles.cu:59](../../solver/particles.cu#L59)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`clump_hash()`](../../solver/particles.cu#L142) | [solver/particles.cu:151](../../solver/particles.cu#L151) | Call | 1 |
| [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L270) | [solver/particles.cu:282](../../solver/particles.cu#L282) | Call | 1 |
| [`spawn_on_surface_capsule()`](../../solver/particles.cu#L286) | [solver/particles.cu:298](../../solver/particles.cu#L298) | Call | 1 |
| [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L302) | [solver/particles.cu:314](../../solver/particles.cu#L314) | Call | 1 |
| [`spawn_on_surface_cone()`](../../solver/particles.cu#L318) | [solver/particles.cu:330](../../solver/particles.cu#L330) | Call | 1 |
| [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L334) | [solver/particles.cu:346](../../solver/particles.cu#L346) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:475](../../solver/particles.cu#L475) | Call | 9 |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1050](../../solver/particles.cu#L1050) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1196](../../solver/particles.cu#L1196) | Call | 2 |

### `particle_hash()`

[particles.cu:65](../../solver/particles.cu#L65)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`continuous_hash()`](../../solver/particles.cu#L128) | [solver/particles.cu:136](../../solver/particles.cu#L136) | Call | 4 |
| [`clump_hash()`](../../solver/particles.cu#L142) | [solver/particles.cu:150](../../solver/particles.cu#L150) | Call | 2 |
| [`sample_entangled()`](../../solver/particles.cu#L357) | [solver/particles.cu:360](../../solver/particles.cu#L360) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:394](../../solver/particles.cu#L394) | Call | 9 |

### `particle_noise_hash()`

[particles.cu:75](../../solver/particles.cu#L75)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`particle_noise()`](../../solver/particles.cu#L83) | [solver/particles.cu:92](../../solver/particles.cu#L92) | Call | 7 |

### `particle_noise()`

[particles.cu:83](../../solver/particles.cu#L83)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:415](../../solver/particles.cu#L415) | Call | 1 |

### `catmull_rom_spline()`

[particles.cu:115](../../solver/particles.cu#L115)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`continuous_hash()`](../../solver/particles.cu#L128) | [solver/particles.cu:140](../../solver/particles.cu#L140) | Call | 1 |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:460](../../solver/particles.cu#L460) | Call | 1 |

### `continuous_hash()`

[particles.cu:128](../../solver/particles.cu#L128)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:418](../../solver/particles.cu#L418) | Call | 2 |

### `clump_hash()`

[particles.cu:142](../../solver/particles.cu#L142)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:422](../../solver/particles.cu#L422) | Call | 2 |

### `signed_distance_rounded_box()`

[particles.cu:160](../../solver/particles.cu#L160)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`get_spawned_pos_rounded_box()`](../../solver/particles.cu#L227) | [solver/particles.cu:232](../../solver/particles.cu#L232) | Call | 1 |
| [`spawn_on_surface_rounded_box()`](../../solver/particles.cu#L270) | [solver/particles.cu:273](../../solver/particles.cu#L273) | Call | 7 |

### `signed_distance_capsule_particles()`

[particles.cu:170](../../solver/particles.cu#L170)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_on_surface_capsule()`](../../solver/particles.cu#L286) | [solver/particles.cu:289](../../solver/particles.cu#L289) | Call | 7 |

### `signed_distance_rounded_cylinder()`

[particles.cu:184](../../solver/particles.cu#L184)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`get_spawned_pos_rounded_cylinder()`](../../solver/particles.cu#L241) | [solver/particles.cu:246](../../solver/particles.cu#L246) | Call | 1 |
| [`spawn_on_surface_rounded_cylinder()`](../../solver/particles.cu#L302) | [solver/particles.cu:305](../../solver/particles.cu#L305) | Call | 7 |

### `signed_distance_cone()`

[particles.cu:192](../../solver/particles.cu#L192)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`get_spawned_pos_cone()`](../../solver/particles.cu#L249) | [solver/particles.cu:253](../../solver/particles.cu#L253) | Call | 1 |
| [`spawn_on_surface_cone()`](../../solver/particles.cu#L318) | [solver/particles.cu:321](../../solver/particles.cu#L321) | Call | 7 |

### `signed_distance_cone_rounded()`

[particles.cu:210](../../solver/particles.cu#L210)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`get_spawned_pos_cone_rounded()`](../../solver/particles.cu#L256) | [solver/particles.cu:261](../../solver/particles.cu#L261) | Call | 1 |
| [`spawn_on_surface_cone_rounded()`](../../solver/particles.cu#L334) | [solver/particles.cu:337](../../solver/particles.cu#L337) | Call | 7 |

### `get_spawned_pos_rounded_box()`

[particles.cu:227](../../solver/particles.cu#L227)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:681](../../solver/particles.cu#L681) | Template argument | 1 |

### `get_spawned_pos_capsule()`

[particles.cu:235](../../solver/particles.cu#L235)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:682](../../solver/particles.cu#L682) | Template argument | 1 |

### `get_spawned_pos_rounded_cylinder()`

[particles.cu:241](../../solver/particles.cu#L241)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:683](../../solver/particles.cu#L683) | Template argument | 1 |

### `get_spawned_pos_cone()`

[particles.cu:249](../../solver/particles.cu#L249)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:684](../../solver/particles.cu#L684) | Template argument | 2 |

### `get_spawned_pos_cone_rounded()`

[particles.cu:256](../../solver/particles.cu#L256)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:685](../../solver/particles.cu#L685) | Template argument | 1 |

### `spawn_on_surface_rounded_box()`

[particles.cu:270](../../solver/particles.cu#L270)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:681](../../solver/particles.cu#L681) | Template argument | 1 |

### `spawn_on_surface_capsule()`

[particles.cu:286](../../solver/particles.cu#L286)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:682](../../solver/particles.cu#L682) | Template argument | 1 |

### `spawn_on_surface_rounded_cylinder()`

[particles.cu:302](../../solver/particles.cu#L302)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:683](../../solver/particles.cu#L683) | Template argument | 1 |

### `spawn_on_surface_cone()`

[particles.cu:318](../../solver/particles.cu#L318)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:684](../../solver/particles.cu#L684) | Template argument | 2 |

### `spawn_on_surface_cone_rounded()`

[particles.cu:334](../../solver/particles.cu#L334)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:685](../../solver/particles.cu#L685) | Template argument | 1 |

### `sample_entangled()`

[particles.cu:357](../../solver/particles.cu#L357)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`spawn_particles_kernel()`](../../solver/particles.cu#L373) | [solver/particles.cu:458](../../solver/particles.cu#L458) | Call | 1 |

### `spawn_particles_kernel()`

[particles.cu:373](../../solver/particles.cu#L373)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Particles::advance()`](../../solver/particles.cu#L1557) | [solver/particles.cu:1667](../../solver/particles.cu#L1667) | Launch | 1 |

Local functions include [`spawn_shape`](../../solver/particles.cu#L440), [`uniform`](../../solver/particles.cu#L632), [`distance`](../../solver/particles.cu#L649).

### `particle_hash_uint()`

[particles.cu:918](../../solver/particles.cu#L918)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1074](../../solver/particles.cu#L1074) | Call | 1 |

### `particle_bounce_noise()`

[particles.cu:919](../../solver/particles.cu#L919)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L961) | [solver/particles.cu:1048](../../solver/particles.cu#L1048) | Call | 1 |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1193](../../solver/particles.cu#L1193) | Call | 2 |

### `particle_mask()`

[particles.cu:929](../../solver/particles.cu#L929)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1248](../../solver/particles.cu#L1248) | Call | 1 |

### `fib_sphere()`

[particles.cu:934](../../solver/particles.cu#L934)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1138](../../solver/particles.cu#L1138) | Call | 1 |

### `ParticleDynamicsParameters::move_particle()`

[particles.cu:961](../../solver/particles.cu#L961)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_particles_kernel()`](../../solver/particles.cu#L1056) | [solver/particles.cu:1109](../../solver/particles.cu#L1109) | Call | 1 |

### `update_particles_kernel()`

[particles.cu:1056](../../solver/particles.cu#L1056)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Particles::advance()`](../../solver/particles.cu#L1557) | [solver/particles.cu:1697](../../solver/particles.cu#L1697) | Launch | 1 |

### `LiveParticleGroup::operator()`

[particles.cu:1330](../../solver/particles.cu#L1330)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Particles::advance()`](../../solver/particles.cu#L1557) | [solver/particles.cu:1590](../../solver/particles.cu#L1590) | Predicate | 1 |

### `repack_particles_kernel()`

[particles.cu:1333](../../solver/particles.cu#L1333)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Particles::advance()`](../../solver/particles.cu#L1557) | [solver/particles.cu:1612](../../solver/particles.cu#L1612) | Launch | 1 |

### `pack_particle_injection()`

[particles.cu:1347](../../solver/particles.cu#L1347)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`scatter_particle_injection_kernel()`](../../solver/particles.cu#L1357) | [solver/particles.cu:1393](../../solver/particles.cu#L1393) | Call | 2 |

### `unpack_particle_injection()`

[particles.cu:1355](../../solver/particles.cu#L1355)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1416) | [solver/particles.cu:1427](../../solver/particles.cu#L1427) | Call | 2 |

### `scatter_particle_injection_kernel()`

[particles.cu:1357](../../solver/particles.cu#L1357)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Particles::inject_volume()`](../../solver/particles.cu#L1524) | [solver/particles.cu:1549](../../solver/particles.cu#L1549) | Launch | 2 |

Local functions include [`fade`](../../solver/particles.cu#L1387).

### `apply_particle_injection_kernel()`

[particles.cu:1416](../../solver/particles.cu#L1416)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Particles::inject_volume()`](../../solver/particles.cu#L1524) | [solver/particles.cu:1550](../../solver/particles.cu#L1550) | Launch | 2 |

Local functions include [`word`](../../solver/particles.cu#L1422).

### `Particles::Particles()`

[particles.cu:1487](../../solver/particles.cu#L1487)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::Solver()`](../../solver/solver.cu#L9) | [solver/solver.cu:16](../../solver/solver.cu#L16) | Call | 1 |

### `Particles::reset()`

[particles.cu:1496](../../solver/particles.cu#L1496)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::reset()`](../../solver/solver.cu#L21) | [solver/solver.cu:26](../../solver/solver.cu#L26) | Call | 1 |
| [`Particles::Particles()`](../../solver/particles.cu#L1487) | [solver/particles.cu:1494](../../solver/particles.cu#L1494) | Call | 1 |

### `Particles::upload_gradients()`

[particles.cu:1501](../../solver/particles.cu#L1501)

Uploads a caller-supplied layered birth-color table. The method waits for the copy before returning.

### `Particles::inject_volume()`

[particles.cu:1524](../../solver/particles.cu#L1524)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:57](../../solver/solver.cu#L57) | Call | 1 |

### `Particles::advance()`

[particles.cu:1557](../../solver/particles.cu#L1557)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:88](../../solver/solver.cu#L88) | Call | 1 |

Local functions include [`select`](../../solver/particles.cu#L1588).
