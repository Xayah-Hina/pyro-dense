# Diffusion

Diffusion accumulates variance between steps. For each configured speed it adds `speed² / (fps * voxel_size²)`, caps the accumulator at 160, and consumes it once it reaches 0.0625. In colored-smoke mode the RGB channels use the shared color variance. Velocity has its own accumulator. [Variance and target selection](../../solver/diffusion.cu#L76)

Each target splits large variances across passes. A separately evolved upscaled scalar field uses variance multiplied by `upscale²`. Each pass derives a shared radius from the largest channel sigma, rounds it up to a multiple of four, and normalizes the discrete Gaussian separately for each channel. Scalar radii are capped at 40 voxels. A velocity radius above 40 raises an error. [Pass construction](../../solver/diffusion.cu#L102)

For a scheduled pass, X writes current to scratch, Y writes back to current, and Z writes to scratch. A handle swap publishes the result. The same dispatch handles working velocity, base scalars and optional upscaled scalars. [Axis dispatch](../../solver/diffusion.cu#L167)

## `DiffusionCoefficients`

Per-channel exponential coefficient and reciprocal sum used to normalize a discrete Gaussian. [Declaration](../../solver/diffusion.cuh#L12)

```cpp
struct DiffusionCoefficients {
    float4 negative_reciprocal_half_sigma_squared;
    float4 reciprocal_total_weight;
};
```

| Member | Selected use sites |
| --- | --- |
| [`negative_reciprocal_half_sigma_squared`](../../solver/diffusion.cuh#L13) — Per-channel `-1 / (2 * sigma^2)` in voxel units. | [`diffuse_kernel()`](../../solver/diffusion.cu#L50) · [`Diffusion::prepare()`](../../solver/diffusion.cu#L154) |
| [`reciprocal_total_weight`](../../solver/diffusion.cuh#L14) — Per-channel reciprocal of the sum over the finite kernel radius. | [`diffuse_kernel()`](../../solver/diffusion.cu#L50) · [`Diffusion::prepare()`](../../solver/diffusion.cu#L155) |

## `DiffusionConfig`

Controls diffusion speed separately for scalars, color, and velocity. [Declaration](../../solver/diffusion.cuh#L16)

```cpp
struct DiffusionConfig {
    float4 speed{0, .77f, 0, 0};
    float color_speed{};
    float velocity_speed{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`speed`](../../solver/diffusion.cuh#L17) — Per-channel diffusion speed before the mode-specific color substitution. | [`Diffusion::prepare()`](../../solver/diffusion.cu#L86) |
| [`color_speed`](../../solver/diffusion.cuh#L18) — Shared diffusion speed for the RGB lanes in colored-smoke mode. | [`Diffusion::prepare()`](../../solver/diffusion.cu#L92) |
| [`velocity_speed`](../../solver/diffusion.cuh#L19) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L92) |

## `DiffusionPass`

Describes one separable convolution. Targets 0, 1, and 2 are velocity, base scalars, and upscaled scalars. [Declaration](../../solver/diffusion.cuh#L21)

```cpp
struct DiffusionPass {
    int target;
    int radius;
    DiffusionCoefficients coefficients;
};
```

| Member | Selected use sites |
| --- | --- |
| [`target`](../../solver/diffusion.cuh#L22) | [`Diffusion::apply()`](../../solver/diffusion.cu#L169) |
| [`radius`](../../solver/diffusion.cuh#L23) — Compile-time kernel radius selected at dispatch, in voxels. | [`Diffusion::apply()`](../../solver/diffusion.cu#L179) |
| [`coefficients`](../../solver/diffusion.cuh#L24) | [`Diffusion::apply()`](../../solver/diffusion.cu#L174) |

## `Diffusion`

Holds accumulated variance and the convolution passes ready for the current step. [Declaration](../../solver/diffusion.cuh#L26)

```cpp
struct Diffusion {
    void reset();
    void prepare(const DiffusionConfig& config, float fps, float voxel_size, bool colored_smoke, int upscale);
    void apply(Grid& grid, ::cuda::stream_ref stream);

private:
    float4 variance{};
    float color_variance{};
    float velocity_variance{};
    std::vector<DiffusionPass> passes;
};
```

| Member | Selected use sites |
| --- | --- |
| [`variance`](../../solver/diffusion.cuh#L32) — Pending scalar-channel variance in base voxel units squared. | [`Diffusion::reset()`](../../solver/diffusion.cu#L71) · [`Diffusion::prepare()`](../../solver/diffusion.cu#L87) |
| [`color_variance`](../../solver/diffusion.cuh#L33) | [`Diffusion::reset()`](../../solver/diffusion.cu#L72) · [`Diffusion::prepare()`](../../solver/diffusion.cu#L93) |
| [`velocity_variance`](../../solver/diffusion.cuh#L34) | [`Diffusion::reset()`](../../solver/diffusion.cu#L72) · [`Diffusion::prepare()`](../../solver/diffusion.cu#L94) |
| [`passes`](../../solver/diffusion.cuh#L35) | [`Diffusion::reset()`](../../solver/diffusion.cu#L73) · [`Diffusion::prepare()`](../../solver/diffusion.cu#L77) · [`Diffusion::apply()`](../../solver/diffusion.cu#L168) |

## `DiffusionParameters`

Binds an input/output field pair, the current axis bound, and per-channel Gaussian coefficients. [Declaration](../../solver/diffusion.cu#L13)

```cpp
struct DiffusionParameters {
    Field<Format::half4> input;
    Field<Format::half4> output;
    int upper_bound;
    DiffusionCoefficients config;
};
```

| Member | Selected use sites |
| --- | --- |
| [`input`](../../solver/diffusion.cu#L14) | [`diffuse_kernel()`](../../solver/diffusion.cu#L39) |
| [`output`](../../solver/diffusion.cu#L15) | [`diffuse_kernel()`](../../solver/diffusion.cu#L68) |
| [`upper_bound`](../../solver/diffusion.cu#L16) — Grid extent along the active convolution axis. | [`diffuse_kernel()`](../../solver/diffusion.cu#L37) |
| [`config`](../../solver/diffusion.cu#L17) | [`diffuse_kernel()`](../../solver/diffusion.cu#L50) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `diffuse_kernel()`

[diffusion.cu:20](../../solver/diffusion.cu#L20)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Diffusion::apply()`](../../solver/diffusion.cu#L167) | [solver/diffusion.cu:174](../../solver/diffusion.cu#L174) | Launch | 3 |

### `Diffusion::reset()`

[diffusion.cu:70](../../solver/diffusion.cu#L70)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::reset()`](../../solver/solver.cu#L21) | [solver/solver.cu:27](../../solver/solver.cu#L27) | Call | 1 |

### `Diffusion::prepare()`

[diffusion.cu:76](../../solver/diffusion.cu#L76)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:58](../../solver/solver.cu#L58) | Call | 1 |

### `Diffusion::apply()`

[diffusion.cu:167](../../solver/diffusion.cu#L167)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:59](../../solver/solver.cu#L59) | Call | 1 |

Local functions include [`launch`](../../solver/diffusion.cu#L172).
