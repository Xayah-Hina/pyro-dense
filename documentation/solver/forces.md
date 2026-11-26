# Forces

Injects scalar sources and velocity, updates combustion and extinction, and applies fine and coarse vorticity confinement.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `SourceConfig`

Controls emission, velocity sources, scalar decay, thermochemistry, buoyancy, and volume masking.

The default values are defined in [`default_source_config`](../../solver/forces.cuh#L80).

```cpp
struct SourceConfig {
    int advection_mode;
    bool colored_smoke_mode{};

    // ============================================================================
    // Body Forces and Wind
    // ============================================================================
    float buoyancy;
    float smoke_weight;
    float fuel_weight;
    float overall_gravity;
    int start_forces{};
    int num_forces{};
    float force_tightness;
    float force_dissipation_rate;
    float3 wind_direction;
    float wind_speed;
    float wind_chaos;
    float3 wind_randomization;

    // ============================================================================
    // Scalar Cooling and Dissipation
    // ============================================================================
    float temperature_cooling;
    float smoke_dissipation;
    float smoke_dissipation_rate;
    float fuel_dissipation;
    float fuel_dissipation_rate;
    float flames_dissipation;
    float flames_dissipation_rate;

    // ============================================================================
    // Combustion, Extinction, and Shredding
    // ============================================================================
    float combustion_ignition_temperature;
    float combustion_prog_combustion;
    float combustion_fuel_loss;
    float combustion_flames_gain;
    float combustion_temperature_gain;
    float combustion_gas_release;
    float fuel_oif;
    float flames_oxygen_weight;
    float extinction_smoke_temperature;
    float combustion_prog_extinction;
    float extinction_flames_loss;
    float extinction_smoke_gain;
    float shredding_intensity;
    float shredding_temp_threshold;
    float shredding_threshold_width;
    int mask_shape;
    float mask_intensity;
    float mask_distance;
    float3 pressure_offset{};
};
```

### `advection_mode`

Bit 0 enables velocity and divergence stores. Bit 1 enables scalar stores.

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:410](../../solver/forces.cu#L410) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [forces.cu:649](../../solver/forces.cu#L649) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `colored_smoke_mode`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:63](../../editor/runtime/scene_inputs.cu#L63) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:645](../../solver/forces.cu#L645) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `buoyancy`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:105](../../editor/graph/definitions/physics_bindings.hpp#L105) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:565](../../solver/forces.cu#L565) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_weight`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:106](../../editor/graph/definitions/physics_bindings.hpp#L106) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:563](../../solver/forces.cu#L563) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_weight`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:107](../../editor/graph/definitions/physics_bindings.hpp#L107) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:564](../../solver/forces.cu#L564) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `overall_gravity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:108](../../editor/graph/definitions/physics_bindings.hpp#L108) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:566](../../solver/forces.cu#L566) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:154](../../editor/runtime/scene_inputs.cu#L154) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:506](../../solver/forces.cu#L506) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_forces`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:157](../../editor/runtime/scene_inputs.cu#L157) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:505](../../solver/forces.cu#L505) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `force_tightness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:109](../../editor/graph/definitions/physics_bindings.hpp#L109) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:509](../../solver/forces.cu#L509) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `force_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:110](../../editor/graph/definitions/physics_bindings.hpp#L110) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:438](../../solver/forces.cu#L438) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `wind_direction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:59](../../editor/runtime/scene_inputs.cu#L59) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:111](../../editor/graph/definitions/physics_bindings.hpp#L111) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:423](../../solver/forces.cu#L423) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `wind_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:60](../../editor/runtime/scene_inputs.cu#L60) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:112](../../editor/graph/definitions/physics_bindings.hpp#L112) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:422](../../solver/forces.cu#L422) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `wind_chaos`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:113](../../editor/graph/definitions/physics_bindings.hpp#L113) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:422](../../solver/forces.cu#L422) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `wind_randomization`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:114](../../editor/graph/definitions/physics_bindings.hpp#L114) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:427](../../solver/forces.cu#L427) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `temperature_cooling`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:115](../../editor/graph/definitions/physics_bindings.hpp#L115) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:347](../../solver/forces.cu#L347) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_dissipation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:116](../../editor/graph/definitions/physics_bindings.hpp#L116) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:348](../../solver/forces.cu#L348) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:518](../../solver/forces.cu#L518) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:117](../../editor/graph/definitions/physics_bindings.hpp#L117) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:348](../../solver/forces.cu#L348) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:518](../../solver/forces.cu#L518) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_dissipation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:118](../../editor/graph/definitions/physics_bindings.hpp#L118) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:345](../../solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:119](../../editor/graph/definitions/physics_bindings.hpp#L119) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:345](../../solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_dissipation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:120](../../editor/graph/definitions/physics_bindings.hpp#L120) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:346](../../solver/forces.cu#L346) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_dissipation_rate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:121](../../editor/graph/definitions/physics_bindings.hpp#L121) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:346](../../solver/forces.cu#L346) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_ignition_temperature`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:122](../../editor/graph/definitions/physics_bindings.hpp#L122) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:383](../../solver/forces.cu#L383) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `combustion_prog_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:123](../../editor/graph/definitions/physics_bindings.hpp#L123) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:385](../../solver/forces.cu#L385) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_fuel_loss`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:124](../../editor/graph/definitions/physics_bindings.hpp#L124) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:388](../../solver/forces.cu#L388) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_flames_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:125](../../editor/graph/definitions/physics_bindings.hpp#L125) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:389](../../solver/forces.cu#L389) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_temperature_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:126](../../editor/graph/definitions/physics_bindings.hpp#L126) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:390](../../solver/forces.cu#L390) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `combustion_gas_release`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:127](../../editor/graph/definitions/physics_bindings.hpp#L127) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:391](../../solver/forces.cu#L391) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_oif`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:128](../../editor/graph/definitions/physics_bindings.hpp#L128) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:359](../../solver/forces.cu#L359) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_oxygen_weight`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:129](../../editor/graph/definitions/physics_bindings.hpp#L129) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:358](../../solver/forces.cu#L358) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extinction_smoke_temperature`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:130](../../editor/graph/definitions/physics_bindings.hpp#L130) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:367](../../solver/forces.cu#L367) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `combustion_prog_extinction`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:131](../../editor/graph/definitions/physics_bindings.hpp#L131) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:370](../../solver/forces.cu#L370) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extinction_flames_loss`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:132](../../editor/graph/definitions/physics_bindings.hpp#L132) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:373](../../solver/forces.cu#L373) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extinction_smoke_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:133](../../editor/graph/definitions/physics_bindings.hpp#L133) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:374](../../solver/forces.cu#L374) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shredding_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:134](../../editor/graph/definitions/physics_bindings.hpp#L134) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:541](../../solver/forces.cu#L541) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shredding_temp_threshold`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:135](../../editor/graph/definitions/physics_bindings.hpp#L135) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:539](../../solver/forces.cu#L539) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `shredding_threshold_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:136](../../editor/graph/definitions/physics_bindings.hpp#L136) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:540](../../solver/forces.cu#L540) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_shape`

Selects a sphere, box, or cylinder mask in normalized domain coordinates.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:137](../../editor/graph/definitions/physics_bindings.hpp#L137) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:596](../../solver/forces.cu#L596) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:138](../../editor/graph/definitions/physics_bindings.hpp#L138) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:594](../../solver/forces.cu#L594) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `mask_distance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:139](../../editor/graph/definitions/physics_bindings.hpp#L139) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:597](../../solver/forces.cu#L597) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pressure_offset`

Offset used when sampling animated emitter divergence noise.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:50](../../editor/runtime/scene_inputs.cu#L50) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:643](../../solver/forces.cu#L643) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `VorticityConfig`

Controls the two confinement scales and their local masks.

The default values are defined in [`default_vorticity_config`](../../solver/forces.cuh#L119).

```cpp
struct VorticityConfig {
    float vorticity;
    float large_vorticity;
    float vorticity_velocity;
    float vorticity_temperature;
    float vorticity_smoke;
    float vorticity_constant;
    float2 vorticity_temperature_thresholds;
    float2 vorticity_smoke_thresholds;
    float vorticity_ramp;
};
```

### `vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:140](../../editor/graph/definitions/physics_bindings.hpp#L140) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:166](../../solver/forces.cu#L166) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `large_vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:141](../../editor/graph/definitions/physics_bindings.hpp#L141) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:194](../../solver/forces.cu#L194) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `vorticity_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:142](../../editor/graph/definitions/physics_bindings.hpp#L142) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:159](../../solver/forces.cu#L159) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_temperature`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:143](../../editor/graph/definitions/physics_bindings.hpp#L143) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:158](../../solver/forces.cu#L158) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_smoke`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:144](../../editor/graph/definitions/physics_bindings.hpp#L144) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:160](../../solver/forces.cu#L160) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_constant`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:145](../../editor/graph/definitions/physics_bindings.hpp#L145) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:161](../../solver/forces.cu#L161) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_temperature_thresholds`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:146](../../editor/graph/definitions/physics_bindings.hpp#L146) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:162](../../solver/forces.cu#L162) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticity_smoke_thresholds`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:147](../../editor/graph/definitions/physics_bindings.hpp#L147) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:163](../../solver/forces.cu#L163) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticity_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:148](../../editor/graph/definitions/physics_bindings.hpp#L148) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [forces.cu:187](../../solver/forces.cu#L187) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

## `VelocityReductionParameters`

Binds the base velocity field to the velocity grid reduced by four in each dimension.

```cpp
struct VelocityReductionParameters {
    Field<Format::half4> velocity_input;
    Field<Format::half4> reduced_velocity_output;
    float3 reciprocal_size;
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:39](../../solver/forces.cu#L39) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reduced_velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:47](../../solver/forces.cu#L47) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reciprocal_size`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:37](../../solver/forces.cu#L37) | [`velocity_reduction()`](../../solver/forces.cu#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `VorticityParameters`

Maps cell-centered velocity to vertex-centered curl.

```cpp
struct VorticityParameters {
    Field<Format::half4> velocity_input;
    Field<Format::half4> vorticity_output;
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:59](../../solver/forces.cu#L59) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:662](../../solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `vorticity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:75](../../solver/forces.cu#L75) | [`vorticity()`](../../solver/forces.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:662](../../solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `VorticityConfinementParameters`

Binds fine and coarse curl, scalar masks, and the velocity field to update.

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

### `vorticity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:88](../../solver/forces.cu#L88) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:146](../../solver/forces.cu#L146) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:148](../../solver/forces.cu#L148) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:150](../../solver/forces.cu#L150) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `vorticity_small_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:200](../../solver/forces.cu#L200) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_coarse_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:149](../../solver/forces.cu#L149) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:230](../../solver/forces.cu#L230) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:87](../../solver/forces.cu#L87) | [`vorticity_confinement_fetch_and_encode()`](../../solver/forces.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:229](../../solver/forces.cu#L229) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:158](../../solver/forces.cu#L158) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×20 |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| [forces.cu:276](../../solver/forces.cu#L276) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [forces.cu:323](../../solver/forces.cu#L323) | [`inject_get_emitter_velocity()`](../../solver/forces.cu#L317) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:423](../../solver/forces.cu#L423) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [forces.cu:637](../../solver/forces.cu#L637) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:407](../../solver/forces.cu#L407) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [forces.cu:630](../../solver/forces.cu#L630) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_input`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:408](../../solver/forces.cu#L408) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [forces.cu:631](../../solver/forces.cu#L631) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:618](../../solver/forces.cu#L618) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:632](../../solver/forces.cu#L632) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_output`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:620](../../solver/forces.cu#L620) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:633](../../solver/forces.cu#L633) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `extra_divergence_output`

Expansion and source divergence forwarded to the pressure right-hand side.

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:617](../../solver/forces.cu#L617) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:634](../../solver/forces.cu#L634) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:268](../../solver/forces.cu#L268) | [`inject_get_emitter_mask()`](../../solver/forces.cu#L262) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:452](../../solver/forces.cu#L452) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:635](../../solver/forces.cu#L635) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `emitter_count`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:450](../../solver/forces.cu#L450) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:636](../../solver/forces.cu#L636) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_voxels`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:595](../../solver/forces.cu#L595) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:640](../../solver/forces.cu#L640) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:372](../../solver/forces.cu#L372) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [forces.cu:429](../../solver/forces.cu#L429) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [forces.cu:641](../../solver/forces.cu#L641) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pressure_offset`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:466](../../solver/forces.cu#L466) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [forces.cu:643](../../solver/forces.cu#L643) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [forces.cu:345](../../solver/forces.cu#L345) | [`inject_emit_voxel_combustion()`](../../solver/forces.cu#L339) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |
| [forces.cu:410](../../solver/forces.cu#L410) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×29 |
| [forces.cu:644](../../solver/forces.cu#L644) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `velocity_reduction()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `vorticity()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:662](../../solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `vorticity_confinement_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:105](../../solver/forces.cu#L105) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `vorticity_confinement_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:172](../../solver/forces.cu#L172) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `vorticity_confinement()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `inject_noise_continuous_in1_d_out3_d()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:425](../../solver/forces.cu#L425) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject_get_emitter_mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:454](../../solver/forces.cu#L454) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject_get_emitter_velocity()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:456](../../solver/forces.cu#L456) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject_emit_voxel_combustion()`

| Source | Usage | Calls |
| --- | --- | --- |
| [forces.cu:525](../../solver/forces.cu#L525) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `inject()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:72](../../solver/solver.cu#L72) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:350](../../solver/vorticles.cu#L350) | [`Vorticles::inject()`](../../solver/vorticles.cu#L350) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cuh:91](../../solver/vorticles.cuh#L91) | [`Vorticles()`](../../solver/vorticles.cuh#L88) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [forces.cu:645](../../solver/forces.cu#L645) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×4 |

### `Forces::apply_sources()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:57](../../solver/solver.cu#L57) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Forces::apply_vorticity()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
