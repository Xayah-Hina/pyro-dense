# Advection

`Advection::apply` traces each destination voxel backward through the base velocity field. The base pass transports velocity and scalars. A second, scalar-only pass runs when `grid.upscale > 1 && !fast_upscaler`. Both use the same base-grid velocity and normalized domain offset. [Field bindings and dispatch](../../solver/advection.cu#L973)

| Quantity | Calculation |
| --- | --- |
| Starting point in normalized coordinates | `(index + 0.5) * inverse_upscale_scale / grid.size + advection_offset_scaled` |
| Normalized velocity displacement | `velocity * (100 * timestep) / grid.size` |
| Normalized domain translation | `config.advection_offset * timestep / voxel_size / grid.size` |
| Cubic sampling tile | An 8 × 8 × 8 block bounds its departure points and adds a four-sample stencil per axis. Tiles of up to 4,092 entries fit in shared memory. Larger tiles use texture fetches with the same interpolation selection. |

Euler, Heun and RK4 use trilinear velocity samples for the trajectory. Velocity and scalar interpolation settings separately control the final samples at the departure point. The base velocity write applies a smooth damping factor outside the box bounded by the outer cell centers. [Backtrace](../../solver/advection.cu#L809) · [Cubic tile](../../solver/advection.cu#L858) · [Boundary damping](../../solver/advection.cu#L722)

## `AdvectionConfig`

Solver settings for advection sampling, backtracing, and domain motion. [Declaration](../../solver/advection.cuh#L10)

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

| Member | Selected use sites |
| --- | --- |
| [`advection_offset`](../../solver/advection.cuh#L11) — Translation velocity, in meters per second, used to shift the sampling coordinates. `Advection::apply()` converts it to a displacement for the current time step. | [`advect_kernel()`](../../solver/advection.cu#L859) · [`Advection::apply()`](../../solver/advection.cu#L989) |
| [`colored_smoke_mode`](../../solver/advection.cuh#L12) — Selects the scalar channel layout. Colored smoke uses `(smoke, red, green, blue)`. Combustion uses `(smoke, temperature, fuel, flames)`. | [`advect_texture()`](../../solver/advection.cu#L759) · [`advect_kernel()`](../../solver/advection.cu#L943) · [`Solver::advance()`](../../solver/solver.cu#L57) |
| [`limit_voxels`](../../solver/advection.cuh#L13) — Adds a per-channel upper bound to cubic scalar interpolation using the maximum of the eight central samples. Cubic scalar resamplers use zero as the lower bound. | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L334) · [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L478) · [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L714) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L155) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L373) |
| [`limit_velocity`](../../solver/advection.cuh#L14) — Clamps each component of the cubic velocity result to the range of that component among the eight central samples. | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L208) · [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L595) |
| [`velocity_interpolation`](../../solver/advection.cuh#L15) — Selects the sampler for the advected velocity. `0` selects trilinear interpolation and `1` selects cubic interpolation. Backtracing samples the velocity field trilinearly. | [`Advection::apply()`](../../solver/advection.cu#L1012) |
| [`voxel_interpolation`](../../solver/advection.cuh#L16) — Selects the scalar sampling path. `0` uses trilinear interpolation for all channels. With `1`, colored smoke uses cubic interpolation for all channels, while combustion uses cubic interpolation for smoke and flames and trilinear interpolation for temperature and fuel. | [`Advection::apply()`](../../solver/advection.cu#L1013) |
| [`backtrace_order`](../../solver/advection.cuh#L17) — Selects the integrator used to locate the departure point. `0` selects Euler, `1` selects Heun, and `2` selects classical RK4. | [`Advection::apply()`](../../solver/advection.cu#L1005) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L154) |

## `Advection`

Host entry point for base and optional upscaled advection. [Declaration](../../solver/advection.cuh#L19)

```cpp
struct Advection {
    static void apply(Grid& grid, const AdvectionConfig& config, float timestep, float voxel_size, bool fast_upscaler, ::cuda::stream_ref stream);
};
```

## `AdvectParameters`

Kernel parameters for a single base-grid or upscaled advection dispatch. [Declaration](../../solver/advection.cu#L11)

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

| Member | Selected use sites |
| --- | --- |
| [`velocity_input`](../../solver/advection.cu#L12) — The base-grid velocity field sampled by both advection passes. `Advection::apply()` binds it to `grid.state.velocity` before dispatch. | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L109) · [`advect_texture()`](../../solver/advection.cu#L745) · [`advect_kernel()`](../../solver/advection.cu#L811) · [`Advection::apply()`](../../solver/advection.cu#L982) |
| [`voxel_input`](../../solver/advection.cu#L13) — The scalar field sampled at the departure point. The base pass reads `grid.next.scalars` after collision extrapolation. The upscaled pass reads `grid.upscaled_scalars[1]`. | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L234) · [`advect_texture()`](../../solver/advection.cu#L758) · [`advect_kernel()`](../../solver/advection.cu#L835) · [`Advection::apply()`](../../solver/advection.cu#L983) |
| [`velocity_output`](../../solver/advection.cu#L14) — The destination velocity field, bound to `grid.next.velocity`. The base pass stores the three velocity components in `xyz` and zero in `w`. | [`advect_texture()`](../../solver/advection.cu#L747) · [`advect_kernel()`](../../solver/advection.cu#L910) · [`Advection::apply()`](../../solver/advection.cu#L984) |
| [`voxel_output`](../../solver/advection.cu#L15) — The destination scalar field. The base pass writes `grid.state.scalars`, and the upscaled pass writes `grid.upscaled_scalars[0]`. | [`advect_texture()`](../../solver/advection.cu#L773) · [`advect_kernel()`](../../solver/advection.cu#L835) · [`Advection::apply()`](../../solver/advection.cu#L985) |
| [`num_velocity_voxels`](../../solver/advection.cu#L16) — The base velocity grid dimensions. They convert normalized coordinates to voxel units for cubic velocity sampling and boundary damping. | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L96) · [`advect_boundary_damping()`](../../solver/advection.cu#L731) · [`Advection::apply()`](../../solver/advection.cu#L986) |
| [`num_voxel_voxels`](../../solver/advection.cu#L17) — The scalar grid dimensions for the current pass. They determine the launch grid, the cubic scalar sampling coordinates, and the bounds for shared-memory scalar loads. | [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L222) · [`advect_kernel()`](../../solver/advection.cu#L936) · [`Advection::apply()`](../../solver/advection.cu#L987) |
| [`dt`](../../solver/advection.cu#L18) — The time factor `100 * timestep` used to express the backtrace displacement in base-grid voxel units. | [`advect_kernel()`](../../solver/advection.cu#L859) · [`Advection::apply()`](../../solver/advection.cu#L990) |
| [`dt_scaled`](../../solver/advection.cu#L19) — The time factor divided componentwise by the base-grid dimensions. Multiplying it by velocity gives a displacement in normalized texture coordinates. | [`advect_texture()`](../../solver/advection.cu#L744) · [`advect_kernel()`](../../solver/advection.cu#L821) · [`Advection::apply()`](../../solver/advection.cu#L991) |
| [`advection_offset_scaled`](../../solver/advection.cu#L20) — The time-step translation in normalized base-grid coordinates. It shifts the backtrace starting point in both passes. | [`advect_kernel()`](../../solver/advection.cu#L810) · [`Advection::apply()`](../../solver/advection.cu#L993) |
| [`uvw_scale`](../../solver/advection.cu#L21) — The componentwise reciprocal of the base-grid dimensions, used to convert voxel coordinates to normalized texture coordinates. | [`advect_kernel()`](../../solver/advection.cu#L810) · [`Advection::apply()`](../../solver/advection.cu#L992) |
| [`upscale_scale`](../../solver/advection.cu#L22) — The ratio of destination-grid resolution to base-grid resolution. It is `1` for the base pass and `grid.upscale` for the upscaled pass. The tiled path uses it to express velocity displacement in destination-grid voxels. | [`advect_kernel()`](../../solver/advection.cu#L859) · [`Advection::apply()`](../../solver/advection.cu#L1032) |
| [`inverse_upscale_scale`](../../solver/advection.cu#L23) — The reciprocal of `upscale_scale`. It maps a destination voxel center back to base-grid voxel coordinates before normalization. | [`advect_kernel()`](../../solver/advection.cu#L810) · [`Advection::apply()`](../../solver/advection.cu#L1033) |
| [`config`](../../solver/advection.cu#L24) — A copy of the input configuration. `Advection::apply()` replaces its `advection_offset` with the step's translation in the current pass's voxel units. | [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L208) · [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L334) · [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L478) · [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L595) · [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L714) · [`advect_texture()`](../../solver/advection.cu#L759) · [`advect_kernel()`](../../solver/advection.cu#L859) · [`Advection::apply()`](../../solver/advection.cu#L994) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `multiply_add()`

[advection.cu:31](../../solver/advection.cu#L31)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`cubic_weights()`](../../solver/advection.cu#L33) | [solver/advection.cu:44](../../solver/advection.cu#L44) | Call | 6 |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:746](../../solver/advection.cu#L746) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:844](../../solver/advection.cu#L844) | Call | 6 |

### `cubic_weights()`

[advection.cu:33](../../solver/advection.cu#L33)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:100](../../solver/advection.cu#L100) | Call | 1 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:226](../../solver/advection.cu#L226) | Call | 1 |
| [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L367) | [solver/advection.cu:377](../../solver/advection.cu#L377) | Call | 1 |
| [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L485) | [solver/advection.cu:495](../../solver/advection.cu#L495) | Call | 1 |
| [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L603) | [solver/advection.cu:613](../../solver/advection.cu#L613) | Call | 1 |

### `cubic_blend()`

[advection.cu:73](../../solver/advection.cu#L73)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_texture()`](../../solver/advection.cu#L90) | [solver/advection.cu:125](../../solver/advection.cu#L125) | Call | 21 |
| [`advect_resample_voxel_cubic_texture()`](../../solver/advection.cu#L216) | [solver/advection.cu:250](../../solver/advection.cu#L250) | Call | 21 |
| [`advect_resample_smoke_flames_cubic_shared()`](../../solver/advection.cu#L367) | [solver/advection.cu:394](../../solver/advection.cu#L394) | Call | 21 |
| [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L485) | [solver/advection.cu:512](../../solver/advection.cu#L512) | Call | 21 |
| [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L603) | [solver/advection.cu:630](../../solver/advection.cu#L630) | Call | 21 |

### `advect_resample_velocity_cubic_texture()`

[advection.cu:90](../../solver/advection.cu#L90)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:744](../../solver/advection.cu#L744) | Call | 1 |

### `advect_resample_voxel_cubic_texture()`

[advection.cu:216](../../solver/advection.cu#L216)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:760](../../solver/advection.cu#L760) | Call | 2 |

### `advect_unpack_ab3()`

[advection.cu:347](../../solver/advection.cu#L347)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_velocity_cubic_shared()`](../../solver/advection.cu#L485) | [solver/advection.cu:496](../../solver/advection.cu#L496) | Call | 64 |

### `advect_unpack_ab()`

[advection.cu:357](../../solver/advection.cu#L357)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_resample_voxel_cubic_shared()`](../../solver/advection.cu#L603) | [solver/advection.cu:614](../../solver/advection.cu#L614) | Call | 64 |

### `advect_resample_smoke_flames_cubic_shared()`

[advection.cu:367](../../solver/advection.cu#L367)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:947](../../solver/advection.cu#L947) | Call | 1 |

### `advect_resample_velocity_cubic_shared()`

[advection.cu:485](../../solver/advection.cu#L485)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:908](../../solver/advection.cu#L908) | Call | 1 |

### `advect_resample_voxel_cubic_shared()`

[advection.cu:603](../../solver/advection.cu#L603)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:944](../../solver/advection.cu#L944) | Call | 1 |

### `advect_boundary_damping()`

[advection.cu:722](../../solver/advection.cu#L722)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_texture()`](../../solver/advection.cu#L736) | [solver/advection.cu:746](../../solver/advection.cu#L746) | Call | 1 |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:909](../../solver/advection.cu#L909) | Call | 2 |

### `advect_texture()`

[advection.cu:736](../../solver/advection.cu#L736)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`advect_kernel()`](../../solver/advection.cu#L780) | [solver/advection.cu:966](../../solver/advection.cu#L966) | Call | 2 |

### `advect_kernel()`

[advection.cu:780](../../solver/advection.cu#L780)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Advection::apply()`](../../solver/advection.cu#L973) | [solver/advection.cu:1006](../../solver/advection.cu#L1006) | Launch | 3 |

Local functions include [`midpoint`](../../solver/advection.cu#L826).

### `Advection::apply()`

[advection.cu:973](../../solver/advection.cu#L973)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:49](../../solver/solver.cu#L49) | Call | 1 |

Local functions include [`launch`](../../solver/advection.cu#L1003), [`dispatch`](../../solver/advection.cu#L1011).
