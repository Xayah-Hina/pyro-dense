# Forces

Injects scalar sources and velocity, updates combustion and extinction, and applies fine and coarse vorticity confinement.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `SourceConfig`

Controls emission, velocity sources, scalar decay, thermochemistry, buoyancy, and volume masking.

```cpp
struct SourceConfig {
    int advection_mode = 3;
    bool colored_smoke_mode{};

    // ============================================================================
    // Body Forces and Wind
    // ============================================================================
    float buoyancy = 0.400000006f;
    float smoke_weight{};
    float fuel_weight{};
    float overall_gravity = 0.0500000007f;
    int start_forces{};
    int num_forces{};
    float force_tightness{};
    float force_dissipation_rate = 1.0f;
    float3 wind_direction{};
    float wind_speed{};
    float wind_chaos{};
    float3 wind_randomization = make_float3(0.200000003f, 1.0f, 0.0f);

    // ============================================================================
    // Scalar Cooling and Dissipation
    // ============================================================================
    float temperature_cooling = 0.993592918f;
    float smoke_dissipation{};
    float smoke_dissipation_rate = 0.997193694f;
    float fuel_dissipation{};
    float fuel_dissipation_rate = 1.0f;
    float flames_dissipation{};
    float flames_dissipation_rate         = 1.0f;

    // ============================================================================
    // Combustion, Extinction, and Shredding
    // ============================================================================
    float combustion_ignition_temperature = 2600.0f;
    float combustion_prog_combustion      = 0.5f;
    float combustion_fuel_loss            = 0.439999998f;
    float combustion_flames_gain          = 1.0f;
    float combustion_temperature_gain     = 4800.0f;
    float combustion_gas_release          = 0.600000024f;
    float fuel_oif                        = 0.400000006f;
    float flames_oxygen_weight{};
    float extinction_smoke_temperature = 2160.00098f;
    float combustion_prog_extinction   = 0.5f;
    float extinction_flames_loss       = 1.0f;
    float extinction_smoke_gain        = 1.0f;
    float shredding_intensity{};
    float shredding_temp_threshold  = 1400.0f;
    float shredding_threshold_width = 200.0f;
    int mask_shape{};
    float mask_intensity{};
    float mask_distance = 0.25f;
    float3 pressure_offset{};
};
```

### `advection_mode`

Bit 0 enables velocity and divergence stores. Bit 1 enables scalar stores.

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:410](../../pyro/solver/forces.cu#L410) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [forces.cu:649](../../pyro/solver/forces.cu#L649) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colored_smoke_mode`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:311](../../pyro/node/runtime.cu#L311) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:645](../../pyro/solver/forces.cu#L645) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `buoyancy`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:164](../../pyro/node/schema.cuh#L164) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:565](../../pyro/solver/forces.cu#L565) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_weight`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:165](../../pyro/node/schema.cuh#L165) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:563](../../pyro/solver/forces.cu#L563) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_weight`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:166](../../pyro/node/schema.cuh#L166) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:564](../../pyro/solver/forces.cu#L564) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `overall_gravity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:167](../../pyro/node/schema.cuh#L167) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:566](../../pyro/solver/forces.cu#L566) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:600](../../pyro/node/runtime.cu#L600) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:506](../../pyro/solver/forces.cu#L506) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:603](../../pyro/node/runtime.cu#L603) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:505](../../pyro/solver/forces.cu#L505) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `force_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:168](../../pyro/node/schema.cuh#L168) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:509](../../pyro/solver/forces.cu#L509) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `force_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:169](../../pyro/node/schema.cuh#L169) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:438](../../pyro/solver/forces.cu#L438) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `wind_direction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:307](../../pyro/node/runtime.cu#L307) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:170](../../pyro/node/schema.cuh#L170) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:423](../../pyro/solver/forces.cu#L423) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `wind_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:308](../../pyro/node/runtime.cu#L308) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:171](../../pyro/node/schema.cuh#L171) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:422](../../pyro/solver/forces.cu#L422) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `wind_chaos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:172](../../pyro/node/schema.cuh#L172) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:422](../../pyro/solver/forces.cu#L422) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `wind_randomization`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:173](../../pyro/node/schema.cuh#L173) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:427](../../pyro/solver/forces.cu#L427) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_cooling`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:174](../../pyro/node/schema.cuh#L174) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:347](../../pyro/solver/forces.cu#L347) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_dissipation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:175](../../pyro/node/schema.cuh#L175) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:348](../../pyro/solver/forces.cu#L348) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:518](../../pyro/solver/forces.cu#L518) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:176](../../pyro/node/schema.cuh#L176) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:348](../../pyro/solver/forces.cu#L348) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:518](../../pyro/solver/forces.cu#L518) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_dissipation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:177](../../pyro/node/schema.cuh#L177) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:345](../../pyro/solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:178](../../pyro/node/schema.cuh#L178) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:345](../../pyro/solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_dissipation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:179](../../pyro/node/schema.cuh#L179) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:346](../../pyro/solver/forces.cu#L346) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:180](../../pyro/node/schema.cuh#L180) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:346](../../pyro/solver/forces.cu#L346) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_ignition_temperature`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:181](../../pyro/node/schema.cuh#L181) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:383](../../pyro/solver/forces.cu#L383) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `combustion_prog_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:182](../../pyro/node/schema.cuh#L182) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:385](../../pyro/solver/forces.cu#L385) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_fuel_loss`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:183](../../pyro/node/schema.cuh#L183) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:388](../../pyro/solver/forces.cu#L388) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_flames_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:184](../../pyro/node/schema.cuh#L184) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:389](../../pyro/solver/forces.cu#L389) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_temperature_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:185](../../pyro/node/schema.cuh#L185) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:390](../../pyro/solver/forces.cu#L390) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_gas_release`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:186](../../pyro/node/schema.cuh#L186) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:391](../../pyro/solver/forces.cu#L391) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_oif`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:187](../../pyro/node/schema.cuh#L187) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:359](../../pyro/solver/forces.cu#L359) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_oxygen_weight`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:188](../../pyro/node/schema.cuh#L188) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:358](../../pyro/solver/forces.cu#L358) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extinction_smoke_temperature`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:189](../../pyro/node/schema.cuh#L189) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:367](../../pyro/solver/forces.cu#L367) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `combustion_prog_extinction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:190](../../pyro/node/schema.cuh#L190) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:370](../../pyro/solver/forces.cu#L370) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extinction_flames_loss`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:191](../../pyro/node/schema.cuh#L191) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:373](../../pyro/solver/forces.cu#L373) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extinction_smoke_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:192](../../pyro/node/schema.cuh#L192) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:374](../../pyro/solver/forces.cu#L374) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shredding_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:193](../../pyro/node/schema.cuh#L193) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:541](../../pyro/solver/forces.cu#L541) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shredding_temp_threshold`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:194](../../pyro/node/schema.cuh#L194) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:539](../../pyro/solver/forces.cu#L539) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shredding_threshold_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:195](../../pyro/node/schema.cuh#L195) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:540](../../pyro/solver/forces.cu#L540) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_shape`

Selects a sphere, box, or cylinder mask in normalized domain coordinates.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:196](../../pyro/node/schema.cuh#L196) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:596](../../pyro/solver/forces.cu#L596) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:197](../../pyro/node/schema.cuh#L197) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:594](../../pyro/solver/forces.cu#L594) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_distance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:198](../../pyro/node/schema.cuh#L198) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:597](../../pyro/solver/forces.cu#L597) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pressure_offset`

Offset used when sampling animated emitter divergence noise.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:297](../../pyro/node/runtime.cu#L297) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:643](../../pyro/solver/forces.cu#L643) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `VorticityConfig`

Controls the two confinement scales and their local masks.

```cpp
struct VorticityConfig {
    float vorticity = 0.199999988f;
    float large_vorticity{};
    float vorticity_velocity = 1.0f;
    float vorticity_temperature{};
    float vorticity_smoke{};
    float vorticity_constant                = 0.199999988f;
    float2 vorticity_temperature_thresholds = make_float2(0.0f, 10000.0f);
    float2 vorticity_smoke_thresholds       = make_float2(0.0f, 3.0f);
    float vorticity_ramp                    = 999.999939f;
};
```

### `vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:199](../../pyro/node/schema.cuh#L199) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:70](../../pyro/solver/solver.cu#L70) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:166](../../pyro/solver/forces.cu#L166) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `large_vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:200](../../pyro/node/schema.cuh#L200) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:70](../../pyro/solver/solver.cu#L70) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:194](../../pyro/solver/forces.cu#L194) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `vorticity_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:201](../../pyro/node/schema.cuh#L201) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:159](../../pyro/solver/forces.cu#L159) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_temperature`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:202](../../pyro/node/schema.cuh#L202) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:158](../../pyro/solver/forces.cu#L158) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:203](../../pyro/node/schema.cuh#L203) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:160](../../pyro/solver/forces.cu#L160) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_constant`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:204](../../pyro/node/schema.cuh#L204) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:161](../../pyro/solver/forces.cu#L161) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_temperature_thresholds`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:205](../../pyro/node/schema.cuh#L205) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:162](../../pyro/solver/forces.cu#L162) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticity_smoke_thresholds`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:206](../../pyro/node/schema.cuh#L206) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:163](../../pyro/solver/forces.cu#L163) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticity_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:207](../../pyro/node/schema.cuh#L207) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:187](../../pyro/solver/forces.cu#L187) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

## `VelocityReductionParameters`

Binds the base velocity field to the velocity grid reduced by four in each dimension.

```cpp
struct VelocityReductionParameters {
    Field<Format::half4> velocity_input{};
    Field<Format::half4> reduced_velocity_output{};
    float3 reciprocal_size{};
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:39](../../pyro/solver/forces.cu#L39) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reduced_velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:47](../../pyro/solver/forces.cu#L47) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reciprocal_size`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:37](../../pyro/solver/forces.cu#L37) | [`velocity_reduction()`](../../pyro/solver/forces.cu#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `VorticityParameters`

Maps cell-centered velocity to vertex-centered curl.

```cpp
struct VorticityParameters {
    Field<Format::half4> velocity_input{};
    Field<Format::half4> vorticity_output{};
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:59](../../pyro/solver/forces.cu#L59) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:662](../../pyro/solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `vorticity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:75](../../pyro/solver/forces.cu#L75) | [`vorticity()`](../../pyro/solver/forces.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:662](../../pyro/solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `VorticityConfinementParameters`

Binds fine and coarse curl, scalar masks, and the velocity field to update.

```cpp
struct VorticityConfinementParameters {
    Field<Format::half4> vorticity_input{};
    Field<Format::half4> velocity_input{};
    Field<Format::half4> voxel_input{};
    Field<Format::half4> vorticity_small_input{};
    Field<Format::half4> velocity_coarse_input{};
    Field<Format::half4> velocity_output{};
    int3 size{};
    float dt{};
    VorticityConfig config;
};
```

### `vorticity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:88](../../pyro/solver/forces.cu#L88) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:146](../../pyro/solver/forces.cu#L146) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:148](../../pyro/solver/forces.cu#L148) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:150](../../pyro/solver/forces.cu#L150) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `vorticity_small_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:200](../../pyro/solver/forces.cu#L200) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_coarse_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:149](../../pyro/solver/forces.cu#L149) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:230](../../pyro/solver/forces.cu#L230) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:87](../../pyro/solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../pyro/solver/forces.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:229](../../pyro/solver/forces.cu#L229) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:158](../../pyro/solver/forces.cu#L158) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×20 |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `InjectionParameters`

Carries the scene queries, emitter descriptors, and grid views used by the injection kernel.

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

### `queries`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:276](../../pyro/solver/forces.cu#L276) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [forces.cu:323](../../pyro/solver/forces.cu#L323) | [`inject_get_emitter_velocity()`](../../pyro/solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:423](../../pyro/solver/forces.cu#L423) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:637](../../pyro/solver/forces.cu#L637) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:407](../../pyro/solver/forces.cu#L407) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [forces.cu:630](../../pyro/solver/forces.cu#L630) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:408](../../pyro/solver/forces.cu#L408) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [forces.cu:631](../../pyro/solver/forces.cu#L631) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:618](../../pyro/solver/forces.cu#L618) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:632](../../pyro/solver/forces.cu#L632) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:620](../../pyro/solver/forces.cu#L620) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:633](../../pyro/solver/forces.cu#L633) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `extra_divergence_output`

Expansion and source divergence forwarded to the pressure right-hand side.

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:617](../../pyro/solver/forces.cu#L617) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:634](../../pyro/solver/forces.cu#L634) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:268](../../pyro/solver/forces.cu#L268) | [`inject_get_emitter_mask()`](../../pyro/solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:452](../../pyro/solver/forces.cu#L452) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:635](../../pyro/solver/forces.cu#L635) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_count`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:450](../../pyro/solver/forces.cu#L450) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:636](../../pyro/solver/forces.cu#L636) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_voxels`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:595](../../pyro/solver/forces.cu#L595) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:640](../../pyro/solver/forces.cu#L640) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:372](../../pyro/solver/forces.cu#L372) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [forces.cu:429](../../pyro/solver/forces.cu#L429) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [forces.cu:641](../../pyro/solver/forces.cu#L641) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pressure_offset`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:466](../../pyro/solver/forces.cu#L466) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:643](../../pyro/solver/forces.cu#L643) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:345](../../pyro/solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../pyro/solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |
| [forces.cu:410](../../pyro/solver/forces.cu#L410) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×29 |
| [forces.cu:644](../../pyro/solver/forces.cu#L644) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `velocity_reduction()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `vorticity()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:662](../../pyro/solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `vorticity_confinement_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:105](../../pyro/solver/forces.cu#L105) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `vorticity_confinement_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:172](../../pyro/solver/forces.cu#L172) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `vorticity_confinement()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `inject_noise_continuous_in1_d_out3_d()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:425](../../pyro/solver/forces.cu#L425) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject_get_emitter_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:454](../../pyro/solver/forces.cu#L454) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject_get_emitter_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:456](../../pyro/solver/forces.cu#L456) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject_emit_voxel_combustion()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:525](../../pyro/solver/forces.cu#L525) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:72](../../pyro/solver/solver.cu#L72) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:351](../../pyro/solver/vorticles.cu#L351) | [`Vorticles::inject()`](../../pyro/solver/vorticles.cu#L351) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cuh:65](../../pyro/solver/vorticles.cuh#L65) | [`Vorticles`](../../pyro/solver/vorticles.cuh#L57) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [forces.cu:645](../../pyro/solver/forces.cu#L645) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×4 |

### `Forces::apply_sources()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:57](../../pyro/solver/solver.cu#L57) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Forces::apply_vorticity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:70](../../pyro/solver/solver.cu#L70) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
