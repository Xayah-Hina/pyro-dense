# Forces

The source kernel reads and updates the advected fields in place. It combines wind, volume emitters and force descriptors, updates scalar channels, applies buoyancy along Z and writes source expansion for pressure. A separately simulated upscaled scalar grid receives a second dispatch with scalar writes enabled. [Source kernel](../../solver/forces.cu#L401) · [Field binding](../../solver/forces.cu#L631)

| Mode | Scalar layout | Source behavior |
| --- | --- | --- |
| Combustion | Smoke, temperature, fuel, flames | Cooling and dissipation precede the ignition and extinction terms. Fuel consumption, flame production and gas release affect the scalars and source divergence. Buoyancy uses temperature. |
| Colored smoke | Smoke, red, green, blue | Inject smoke and color, use smoke for buoyancy and store the RGB channels in the scalar field. |

The sources select their layout through `SourceConfig::colored_smoke_mode`. Advection, particle injection and diffusion read `AdvectionConfig::colored_smoke_mode`. A native caller selecting colored smoke must set both flags consistently. The USD runtime derives gravity from `gravity_scale * voxel_size` and converts per-second smoke and temperature losses to per-step multipliers with `pow(1 − loss, timestep)`. [Source specialization](../../solver/forces.cu#L648) · [Step settings](../../solver/solver.cu#L56) · [USD domain conversion](../../app/simulation/simulation.cu#L158)

Grid vorticity runs if either confinement strength is nonzero. It reduces velocity onto a grid with one sample per four base cells along each axis, computes coarse and fine curl, then applies confinement to the working velocity. The fine curl temporarily occupies `grid.state.velocity`. [Confinement dispatch](../../solver/forces.cu#L663)

## `SourceConfig`

Controls emission, velocity sources, scalar decay, thermochemistry, buoyancy and volume masking. [Declaration](../../solver/forces.cuh#L11)

```cpp
struct SourceConfig {
    int advection_mode{3};
    bool colored_smoke_mode{};

    float buoyancy{0.400000006f};
    float smoke_weight{};
    float fuel_weight{};
    float overall_gravity{0.0500000007f};
    int start_forces{};
    int num_forces{};
    float force_tightness{};
    float force_dissipation_rate{1.0f};
    float3 wind_direction{};
    float wind_speed{};
    float wind_chaos{};
    float3 wind_randomization{0.200000003f, 1.0f, 0.0f};

    float temperature_cooling{0.993592918f};
    float smoke_dissipation{};
    float smoke_dissipation_rate{0.997193694f};
    float fuel_dissipation{};
    float fuel_dissipation_rate{1.0f};
    float flames_dissipation{};
    float flames_dissipation_rate{1.0f};

    float combustion_ignition_temperature{2600.0f};
    float combustion_prog_combustion{0.5f};
    float combustion_fuel_loss{0.439999998f};
    float combustion_flames_gain{1.0f};
    float combustion_temperature_gain{4800.0f};
    float combustion_gas_release{0.600000024f};
    float fuel_oif{0.400000006f};
    float flames_oxygen_weight{};
    float extinction_smoke_temperature{2160.00098f};
    float combustion_prog_extinction{0.5f};
    float extinction_flames_loss{1.0f};
    float extinction_smoke_gain{1.0f};
    float shredding_intensity{};
    float shredding_temp_threshold{1400.0f};
    float shredding_threshold_width{200.0f};
    int mask_shape{};
    float mask_intensity{};
    float mask_distance{0.25f};
    float3 pressure_offset{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`advection_mode`](../../solver/forces.cuh#L12) — Bit 0 enables velocity and divergence stores. Bit 1 enables scalar stores. | [`inject()`](../../solver/forces.cu#L411) · [`Forces::apply_sources()`](../../solver/forces.cu#L652) |
| [`colored_smoke_mode`](../../solver/forces.cuh#L13) | [`Forces::apply_sources()`](../../solver/forces.cu#L648) |
| [`buoyancy`](../../solver/forces.cuh#L18) | [`inject()`](../../solver/forces.cu#L568) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L158) |
| [`smoke_weight`](../../solver/forces.cuh#L19) | [`inject()`](../../solver/forces.cu#L566) |
| [`fuel_weight`](../../solver/forces.cuh#L20) | [`inject()`](../../solver/forces.cu#L567) |
| [`overall_gravity`](../../solver/forces.cuh#L21) | [`inject()`](../../solver/forces.cu#L569) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L161) |
| [`start_forces`](../../solver/forces.cuh#L22) | [`inject()`](../../solver/forces.cu#L510) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L329) |
| [`num_forces`](../../solver/forces.cuh#L23) | [`inject()`](../../solver/forces.cu#L509) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L329) |
| [`force_tightness`](../../solver/forces.cuh#L24) | [`inject()`](../../solver/forces.cu#L513) |
| [`force_dissipation_rate`](../../solver/forces.cuh#L25) | [`inject()`](../../solver/forces.cu#L439) |
| [`wind_direction`](../../solver/forces.cuh#L26) | [`inject()`](../../solver/forces.cu#L424) |
| [`wind_speed`](../../solver/forces.cuh#L27) | [`inject()`](../../solver/forces.cu#L423) |
| [`wind_chaos`](../../solver/forces.cuh#L28) | [`inject()`](../../solver/forces.cu#L423) |
| [`wind_randomization`](../../solver/forces.cuh#L29) | [`inject()`](../../solver/forces.cu#L428) |
| [`temperature_cooling`](../../solver/forces.cuh#L34) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L348) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L160) |
| [`smoke_dissipation`](../../solver/forces.cuh#L35) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L349) · [`inject()`](../../solver/forces.cu#L521) |
| [`smoke_dissipation_rate`](../../solver/forces.cuh#L36) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L349) · [`inject()`](../../solver/forces.cu#L521) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L159) |
| [`fuel_dissipation`](../../solver/forces.cuh#L37) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L346) |
| [`fuel_dissipation_rate`](../../solver/forces.cuh#L38) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L346) |
| [`flames_dissipation`](../../solver/forces.cuh#L39) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L347) |
| [`flames_dissipation_rate`](../../solver/forces.cuh#L40) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L347) |
| [`combustion_ignition_temperature`](../../solver/forces.cuh#L45) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L384) |
| [`combustion_prog_combustion`](../../solver/forces.cuh#L46) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L386) |
| [`combustion_fuel_loss`](../../solver/forces.cuh#L47) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L389) |
| [`combustion_flames_gain`](../../solver/forces.cuh#L48) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L390) |
| [`combustion_temperature_gain`](../../solver/forces.cuh#L49) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L391) |
| [`combustion_gas_release`](../../solver/forces.cuh#L50) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L392) |
| [`fuel_oif`](../../solver/forces.cuh#L51) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L360) |
| [`flames_oxygen_weight`](../../solver/forces.cuh#L52) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L359) |
| [`extinction_smoke_temperature`](../../solver/forces.cuh#L53) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L368) |
| [`combustion_prog_extinction`](../../solver/forces.cuh#L54) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L371) |
| [`extinction_flames_loss`](../../solver/forces.cuh#L55) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L374) |
| [`extinction_smoke_gain`](../../solver/forces.cuh#L56) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L375) |
| [`shredding_intensity`](../../solver/forces.cuh#L57) | [`inject()`](../../solver/forces.cu#L544) |
| [`shredding_temp_threshold`](../../solver/forces.cuh#L58) | [`inject()`](../../solver/forces.cu#L542) |
| [`shredding_threshold_width`](../../solver/forces.cuh#L59) | [`inject()`](../../solver/forces.cu#L543) |
| [`mask_shape`](../../solver/forces.cuh#L60) — Selects a sphere, box, or cylinder mask in normalized domain coordinates. | [`inject()`](../../solver/forces.cu#L599) |
| [`mask_intensity`](../../solver/forces.cuh#L61) | [`inject()`](../../solver/forces.cu#L597) |
| [`mask_distance`](../../solver/forces.cuh#L62) | [`inject()`](../../solver/forces.cu#L600) |
| [`pressure_offset`](../../solver/forces.cuh#L63) — Offset used when sampling animated emitter divergence noise. | [`Forces::apply_sources()`](../../solver/forces.cu#L646) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L162) |

## `VorticityConfig`

Controls the two confinement scales and their local masks. [Declaration](../../solver/forces.cuh#L65)

```cpp
struct VorticityConfig {
    float vorticity{0.199999988f};
    float large_vorticity{};
    float vorticity_velocity{1.0f};
    float vorticity_temperature{};
    float vorticity_smoke{};
    float vorticity_constant{0.199999988f};
    float2 vorticity_temperature_thresholds{0.0f, 10000.0f};
    float2 vorticity_smoke_thresholds{0.0f, 3.0f};
    float vorticity_ramp{999.999939f};
};
```

| Member | Selected use sites |
| --- | --- |
| [`vorticity`](../../solver/forces.cuh#L66) | [`vorticity_confinement()`](../../solver/forces.cu#L167) · [`Solver::advance()`](../../solver/solver.cu#L69) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L156) |
| [`large_vorticity`](../../solver/forces.cuh#L67) | [`vorticity_confinement()`](../../solver/forces.cu#L195) · [`Solver::advance()`](../../solver/solver.cu#L69) |
| [`vorticity_velocity`](../../solver/forces.cuh#L68) | [`vorticity_confinement()`](../../solver/forces.cu#L160) |
| [`vorticity_temperature`](../../solver/forces.cuh#L69) | [`vorticity_confinement()`](../../solver/forces.cu#L159) |
| [`vorticity_smoke`](../../solver/forces.cuh#L70) | [`vorticity_confinement()`](../../solver/forces.cu#L161) |
| [`vorticity_constant`](../../solver/forces.cuh#L71) | [`vorticity_confinement()`](../../solver/forces.cu#L162) |
| [`vorticity_temperature_thresholds`](../../solver/forces.cuh#L72) | [`vorticity_confinement()`](../../solver/forces.cu#L163) |
| [`vorticity_smoke_thresholds`](../../solver/forces.cuh#L73) | [`vorticity_confinement()`](../../solver/forces.cu#L164) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L157) |
| [`vorticity_ramp`](../../solver/forces.cuh#L74) | [`vorticity_confinement()`](../../solver/forces.cu#L188) |

## `Forces`

Host entry points for source injection and grid vorticity confinement. [Declaration](../../solver/forces.cuh#L77)

```cpp
struct Forces {
    static void apply_sources(Grid& grid, const Scene& scene, const SourceConfig& config, float timestep, float time, bool fast_upscaler, ::cuda::stream_ref stream);
    static void apply_vorticity(Grid& grid, const VorticityConfig& config, float timestep, ::cuda::stream_ref stream);
};
```

## `VelocityReductionParameters`

Binds the base velocity field to the velocity grid reduced by four in each dimension. [Declaration](../../solver/forces.cu#L11)

```cpp
struct VelocityReductionParameters {
    Field<Format::half4> velocity_input;
    Field<Format::half4> reduced_velocity_output;
    float3 reciprocal_size;
};
```

| Member | Selected use sites |
| --- | --- |
| [`velocity_input`](../../solver/forces.cu#L12) | [`velocity_reduction()`](../../solver/forces.cu#L40) |
| [`reduced_velocity_output`](../../solver/forces.cu#L13) | [`velocity_reduction()`](../../solver/forces.cu#L48) |
| [`reciprocal_size`](../../solver/forces.cu#L14) | [`velocity_reduction()`](../../solver/forces.cu#L38) |

## `VorticityParameters`

Maps cell-centered velocity to vertex-centered curl. [Declaration](../../solver/forces.cu#L16)

```cpp
struct VorticityParameters {
    Field<Format::half4> velocity_input;
    Field<Format::half4> vorticity_output;
};
```

| Member | Selected use sites |
| --- | --- |
| [`velocity_input`](../../solver/forces.cu#L17) | [`vorticity()`](../../solver/forces.cu#L60) |
| [`vorticity_output`](../../solver/forces.cu#L18) | [`vorticity()`](../../solver/forces.cu#L76) |

## `VorticityConfinementParameters`

Binds fine and coarse curl, scalar masks, and the velocity field to update. [Declaration](../../solver/forces.cu#L20)

```cpp
struct VorticityConfinementParameters {
    Field<Format::half4> vorticity_input;
    Field<Format::half4> velocity_input;
    Field<Format::half4> voxel_input;
    Field<Format::half4> vorticity_small_input;
    Field<Format::half4> velocity_coarse_input;
    Field<Format::half4> velocity_output;
    int3 size;
    float dt;
    VorticityConfig config;
};
```

| Member | Selected use sites |
| --- | --- |
| [`vorticity_input`](../../solver/forces.cu#L21) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L89) · [`vorticity_confinement()`](../../solver/forces.cu#L147) |
| [`velocity_input`](../../solver/forces.cu#L22) | [`vorticity_confinement()`](../../solver/forces.cu#L149) |
| [`voxel_input`](../../solver/forces.cu#L23) | [`vorticity_confinement()`](../../solver/forces.cu#L151) |
| [`vorticity_small_input`](../../solver/forces.cu#L24) | [`vorticity_confinement()`](../../solver/forces.cu#L201) |
| [`velocity_coarse_input`](../../solver/forces.cu#L25) | [`vorticity_confinement()`](../../solver/forces.cu#L150) |
| [`velocity_output`](../../solver/forces.cu#L26) | [`vorticity_confinement()`](../../solver/forces.cu#L231) |
| [`size`](../../solver/forces.cu#L27) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L88) |
| [`dt`](../../solver/forces.cu#L28) | [`vorticity_confinement()`](../../solver/forces.cu#L230) |
| [`config`](../../solver/forces.cu#L29) | [`vorticity_confinement()`](../../solver/forces.cu#L159) |

## `InjectionParameters`

Carries the scene queries, emitter descriptors, and grid views used by the injection kernel. [Declaration](../../solver/forces.cu#L236)

```cpp
struct InjectionParameters {
    SceneQueries queries;
    Field<Format::half4> velocity_input{};
    Field<Format::half4> voxel_input{};
    Field<Format::half4> velocity_output{};
    Field<Format::half4> voxel_output{};
    Field<Format::half1> extra_divergence_output{};
    Emitter emitter[8]{};
    int emitter_count{};
    int3 num_voxels{};
    float dt{};
    float3 pressure_offset{};
    SourceConfig config;
};
```

| Member | Selected use sites |
| --- | --- |
| [`queries`](../../solver/forces.cu#L237) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L277) · [`inject_get_emitter_velocity()`](../../solver/forces.cu#L324) · [`inject()`](../../solver/forces.cu#L424) · [`Forces::apply_sources()`](../../solver/forces.cu#L640) |
| [`velocity_input`](../../solver/forces.cu#L238) | [`inject()`](../../solver/forces.cu#L408) · [`Forces::apply_sources()`](../../solver/forces.cu#L633) |
| [`voxel_input`](../../solver/forces.cu#L239) | [`inject()`](../../solver/forces.cu#L409) · [`Forces::apply_sources()`](../../solver/forces.cu#L634) |
| [`velocity_output`](../../solver/forces.cu#L240) | [`inject()`](../../solver/forces.cu#L621) · [`Forces::apply_sources()`](../../solver/forces.cu#L635) |
| [`voxel_output`](../../solver/forces.cu#L241) | [`inject()`](../../solver/forces.cu#L623) · [`Forces::apply_sources()`](../../solver/forces.cu#L636) |
| [`extra_divergence_output`](../../solver/forces.cu#L242) — Expansion and source divergence forwarded to the pressure right-hand side. | [`inject()`](../../solver/forces.cu#L620) · [`Forces::apply_sources()`](../../solver/forces.cu#L637) |
| [`emitter`](../../solver/forces.cu#L243) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L269) · [`inject()`](../../solver/forces.cu#L454) · [`Forces::apply_sources()`](../../solver/forces.cu#L638) |
| [`emitter_count`](../../solver/forces.cu#L244) | [`inject()`](../../solver/forces.cu#L452) · [`Forces::apply_sources()`](../../solver/forces.cu#L639) |
| [`num_voxels`](../../solver/forces.cu#L245) | [`inject()`](../../solver/forces.cu#L598) · [`Forces::apply_sources()`](../../solver/forces.cu#L643) |
| [`dt`](../../solver/forces.cu#L246) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L373) · [`inject()`](../../solver/forces.cu#L430) · [`Forces::apply_sources()`](../../solver/forces.cu#L644) |
| [`pressure_offset`](../../solver/forces.cu#L247) | [`inject()`](../../solver/forces.cu#L468) · [`Forces::apply_sources()`](../../solver/forces.cu#L646) |
| [`config`](../../solver/forces.cu#L248) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L346) · [`inject()`](../../solver/forces.cu#L411) · [`Forces::apply_sources()`](../../solver/forces.cu#L647) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `velocity_reduction()`

[forces.cu:31](../../solver/forces.cu#L31)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Forces::apply_vorticity()`](../../solver/forces.cu#L663) | [solver/forces.cu:664](../../solver/forces.cu#L664) | Launch | 1 |

### `vorticity()`

[forces.cu:50](../../solver/forces.cu#L50)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Forces::apply_vorticity()`](../../solver/forces.cu#L663) | [solver/forces.cu:665](../../solver/forces.cu#L665) | Launch | 2 |

### `vorticity_confinement_fetch_and_encode()`

[forces.cu:83](../../solver/forces.cu#L83)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:106](../../solver/forces.cu#L106) | Call | 15 |

### `vorticity_confinement_decode()`

[forces.cu:92](../../solver/forces.cu#L92)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vorticity_confinement()`](../../solver/forces.cu#L96) | [solver/forces.cu:173](../../solver/forces.cu#L173) | Call | 8 |

### `vorticity_confinement()`

[forces.cu:96](../../solver/forces.cu#L96)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Forces::apply_vorticity()`](../../solver/forces.cu#L663) | [solver/forces.cu:667](../../solver/forces.cu#L667) | Launch | 1 |

### `inject_noise_continuous_in1_d_out3_d()`

[forces.cu:250](../../solver/forces.cu#L250)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:426](../../solver/forces.cu#L426) | Call | 1 |

### `inject_get_emitter_mask()`

[forces.cu:263](../../solver/forces.cu#L263)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:456](../../solver/forces.cu#L456) | Call | 1 |

### `inject_get_emitter_velocity()`

[forces.cu:318](../../solver/forces.cu#L318)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:458](../../solver/forces.cu#L458) | Call | 1 |

### `inject_emit_voxel_combustion()`

[forces.cu:340](../../solver/forces.cu#L340)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject()`](../../solver/forces.cu#L401) | [solver/forces.cu:528](../../solver/forces.cu#L528) | Call | 1 |

### `inject()`

[forces.cu:401](../../solver/forces.cu#L401)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Forces::apply_sources()`](../../solver/forces.cu#L631) | [solver/forces.cu:648](../../solver/forces.cu#L648) | Launch | 4 |

### `Forces::apply_sources()`

[forces.cu:631](../../solver/forces.cu#L631)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:56](../../solver/solver.cu#L56) | Call | 1 |

### `Forces::apply_vorticity()`

[forces.cu:663](../../solver/forces.cu#L663)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:69](../../solver/solver.cu#L69) | Call | 1 |
