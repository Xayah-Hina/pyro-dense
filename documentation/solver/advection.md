# Advection

## `AdvectionConfig`

Solver settings for advection sampling, backtracing, and domain motion.

Defaults are declared on the members of [`AdvectionConfig`](../../solver/advection.cuh#L10).

```cpp
struct AdvectionConfig {
    float3 advection_offset{};
    bool colored_smoke_mode{};
    bool limit_voxels{};
    bool limit_velocity{};
    int velocity_interpolation{1};
    int voxel_interpolation{1};
    int backtrace_order{2};
};
```

### `advection_offset`

Translation velocity, in meters per second, used to shift the sampling coordinates. Playback adds domain velocity for the moving step and restores the authored offset after a static edit. `Advection::apply()` converts it to a displacement for the current time step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:49](../../headless/playback/playback.cu#L49) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:283](../../headless/playback/playback.cu#L283) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:117](../../headless/graph/definitions/physics_bindings.hpp#L117) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:869](../../solver/advection.cu#L869) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [advection.cu:999](../../solver/advection.cu#L999) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `colored_smoke_mode`

Selects the scalar channel layout. Colored smoke uses `(smoke, red, green, blue)`. Combustion uses `(smoke, temperature, fuel, flames)`.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:107](../../headless/session.cpp#L107) | [`Session::advance()`](../../headless/session.cpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:213](../../headless/session.cpp#L213) | [`Session::initialize()`](../../headless/session.cpp#L199) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:70](../../headless/playback/playback.cu#L70) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:55](../../headless/session.cpp#L55) | [`Session::refresh()`](../../headless/session.cpp#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:118](../../headless/graph/definitions/physics_bindings.hpp#L118) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [advection.cu:769](../../solver/advection.cu#L769) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:953](../../solver/advection.cu#L953) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `limit_voxels`

Adds a per-channel upper bound to cubic scalar interpolation using the maximum of the eight central samples. Cubic scalar resamplers use zero as the lower bound.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:119](../../headless/graph/definitions/physics_bindings.hpp#L119) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:334](../../solver/advection.cu#L334) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:488](../../solver/advection.cu#L488) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:724](../../solver/advection.cu#L724) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `limit_velocity`

Clamps each component of the cubic velocity result to the range of that component among the eight central samples.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:120](../../headless/graph/definitions/physics_bindings.hpp#L120) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:208](../../solver/advection.cu#L208) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:605](../../solver/advection.cu#L605) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_interpolation`

Selects the sampler for the advected velocity. `0` selects trilinear interpolation and `1` selects cubic interpolation. Backtracing samples the velocity field trilinearly.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:121](../../headless/graph/definitions/physics_bindings.hpp#L121) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:1022](../../solver/advection.cu#L1022) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `voxel_interpolation`

Selects the scalar sampling path. `0` uses trilinear interpolation for all channels. With `1`, colored smoke uses cubic interpolation for all channels, while combustion uses cubic interpolation for smoke and flames and trilinear interpolation for temperature and fuel.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:122](../../headless/graph/definitions/physics_bindings.hpp#L122) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:1023](../../solver/advection.cu#L1023) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `backtrace_order`

Selects the integrator used to locate the departure point. `0` selects Euler, `1` selects Heun, and `2` selects classical RK4.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:123](../../headless/graph/definitions/physics_bindings.hpp#L123) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:1015](../../solver/advection.cu#L1015) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `AdvectParameters`

Kernel parameters for a single base-grid or upscaled advection dispatch.

```cpp
struct AdvectParameters {
    Field<Format::half4> velocity_input{};
    Field<Format::half4> voxel_input{};
    Field<Format::half4> velocity_output{};
    Field<Format::half4> voxel_output{};
    int3 num_velocity_voxels{};
    int3 num_voxel_voxels{};
    float dt{};
    float3 dt_scaled{};
    float3 advection_offset_scaled{};
    float3 uvw_scale{};
    float upscale_scale{1.f};
    float inverse_upscale_scale{1.f};
    AdvectionConfig config;
};
```

### `velocity_input`

The base-grid velocity field sampled by both advection passes. `Advection::apply()` binds it to `grid.state.velocity` before dispatch.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:109](../../solver/advection.cu#L109) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>READ</strong></span> ×64 |
| [advection.cu:755](../../solver/advection.cu#L755) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:821](../../solver/advection.cu#L821) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 |
| [advection.cu:992](../../solver/advection.cu#L992) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_input`

The scalar field sampled at the departure point. The base pass reads `grid.next.scalars` after collision extrapolation. The upscaled pass reads `grid.upscaled_scalars[1]`.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:234](../../solver/advection.cu#L234) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×64 |
| [advection.cu:346](../../solver/advection.cu#L346) | [`advect_resample_voxel_linear_texture()`](../../solver/advection.cu#L346) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:945](../../solver/advection.cu#L945) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:993](../../solver/advection.cu#L993) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `velocity_output`

The destination velocity field, bound to `grid.next.velocity`. The base pass stores the three velocity components in `xyz` and zero in `w`.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:757](../../solver/advection.cu#L757) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:920](../../solver/advection.cu#L920) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [advection.cu:994](../../solver/advection.cu#L994) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `voxel_output`

The destination scalar field. The base pass writes `grid.state.scalars`, and the upscaled pass writes `grid.upscaled_scalars[0]`.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:783](../../solver/advection.cu#L783) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [advection.cu:845](../../solver/advection.cu#L845) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [advection.cu:995](../../solver/advection.cu#L995) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `num_velocity_voxels`

The base velocity grid dimensions. They convert normalized coordinates to voxel units for cubic velocity sampling and boundary damping.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:96](../../solver/advection.cu#L96) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:741](../../solver/advection.cu#L741) | [`advect_boundary_damping()`](../../solver/advection.cu#L732) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:996](../../solver/advection.cu#L996) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_voxel_voxels`

The scalar grid dimensions for the current pass. They determine the launch grid, the cubic scalar sampling coordinates, and the bounds for shared-memory scalar loads.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:222](../../solver/advection.cu#L222) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:946](../../solver/advection.cu#L946) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:997](../../solver/advection.cu#L997) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `dt`

The time factor `100 * timestep` used to express the backtrace displacement in base-grid voxel units.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:869](../../solver/advection.cu#L869) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [advection.cu:1000](../../solver/advection.cu#L1000) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt_scaled`

The time factor divided componentwise by the base-grid dimensions. Multiplying it by velocity gives a displacement in normalized texture coordinates.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:754](../../solver/advection.cu#L754) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [advection.cu:831](../../solver/advection.cu#L831) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×21 |
| [advection.cu:1001](../../solver/advection.cu#L1001) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `advection_offset_scaled`

The time-step translation in normalized base-grid coordinates. It shifts the backtrace starting point in both passes.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:820](../../solver/advection.cu#L820) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:1003](../../solver/advection.cu#L1003) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `uvw_scale`

The componentwise reciprocal of the base-grid dimensions, used to convert voxel coordinates to normalized texture coordinates.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:820](../../solver/advection.cu#L820) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:1002](../../solver/advection.cu#L1002) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale_scale`

The ratio of destination-grid resolution to base-grid resolution. It is `1` for the base pass and `grid.upscale` for the upscaled pass. The tiled path uses it to express velocity displacement in destination-grid voxels.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:869](../../solver/advection.cu#L869) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [advection.cu:1042](../../solver/advection.cu#L1042) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `inverse_upscale_scale`

The reciprocal of `upscale_scale`. It maps a destination voxel center back to base-grid voxel coordinates before normalization.

| Source | Usage | Access |
| --- | --- | --- |
| [advection.cu:820](../../solver/advection.cu#L820) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [advection.cu:1043](../../solver/advection.cu#L1043) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

A copy of the input configuration. `Advection::apply()` replaces its `advection_offset` with the time-step displacement in the current pass's voxel units. The table separates the whole-object assignment from direct accesses to its members.

| Field | Source | Usage | Access |
| --- | --- | --- | --- |
| `config` | [advection.cu:1004](../../solver/advection.cu#L1004) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| `config.advection_offset` | [advection.cu:869](../../solver/advection.cu#L869) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
|  | [advection.cu:1005](../../solver/advection.cu#L1005) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| `config.colored_smoke_mode` | [advection.cu:769](../../solver/advection.cu#L769) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
|  | [advection.cu:953](../../solver/advection.cu#L953) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| `config.limit_voxels` | [advection.cu:334](../../solver/advection.cu#L334) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
|  | [advection.cu:488](../../solver/advection.cu#L488) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
|  | [advection.cu:724](../../solver/advection.cu#L724) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| `config.limit_velocity` | [advection.cu:208](../../solver/advection.cu#L208) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
|  | [advection.cu:605](../../solver/advection.cu#L605) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| `config.velocity_interpolation` | - | - | - |
| `config.voxel_interpolation` | - | - | - |
| `config.backtrace_order` | - | - | - |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `multiply_add()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:44](../../solver/advection.cu#L44) | [`cubic_weights()`](../../solver/advection.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |
| [advection.cu:756](../../solver/advection.cu#L756) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [advection.cu:854](../../solver/advection.cu#L854) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `cubic_weights()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:100](../../solver/advection.cu#L100) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [advection.cu:226](../../solver/advection.cu#L226) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [advection.cu:387](../../solver/advection.cu#L387) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [advection.cu:505](../../solver/advection.cu#L505) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [advection.cu:623](../../solver/advection.cu#L623) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `cubic_blend()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:125](../../solver/advection.cu#L125) | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| [advection.cu:250](../../solver/advection.cu#L250) | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| [advection.cu:404](../../solver/advection.cu#L404) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| [advection.cu:522](../../solver/advection.cu#L522) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |
| [advection.cu:640](../../solver/advection.cu#L640) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×21 |

### `advect_resample_velocity_cubic_texture()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:754](../../solver/advection.cu#L754) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `advect_resample_voxel_cubic_texture()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:770](../../solver/advection.cu#L770) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `advect_resample_voxel_linear_texture()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:768](../../solver/advection.cu#L768) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [advection.cu:845](../../solver/advection.cu#L845) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `advect_unpack_b()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:388](../../solver/advection.cu#L388) | [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L377) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |

### `advect_unpack_ab3()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:506](../../solver/advection.cu#L506) | [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L495) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |

### `advect_unpack_ab()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:624](../../solver/advection.cu#L624) | [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L613) | <span style="color: #2383e2"><strong>CALL</strong></span> ×64 |

### `advect_resample_smoke_flames_cubic_shared()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:957](../../solver/advection.cu#L957) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `advect_resample_velocity_cubic_shared()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:918](../../solver/advection.cu#L918) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `advect_resample_voxel_cubic_shared()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:954](../../solver/advection.cu#L954) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `advect_boundary_damping()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:756](../../solver/advection.cu#L756) | [`advect_texture()`](../../solver/advection.cu#L746) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [advection.cu:919](../../solver/advection.cu#L919) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `advect_texture()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:976](../../solver/advection.cu#L976) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `advect_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:1016](../../solver/advection.cu#L1016) | [`Advection::apply() / launch`](../../solver/advection.cu#L1013) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `Advection::apply()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `advect_kernel() / midpoint`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:837](../../solver/advection.cu#L837) | [`advect_kernel()`](../../solver/advection.cu#L790) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `Advection::apply() / launch`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:1023](../../solver/advection.cu#L1023) | [`Advection::apply() / dispatch`](../../solver/advection.cu#L1021) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `Advection::apply() / dispatch`

| Source | Usage | Calls |
| --- | --- | --- |
| [advection.cu:1037](../../solver/advection.cu#L1037) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
