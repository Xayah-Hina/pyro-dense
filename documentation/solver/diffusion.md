# Diffusion

Accumulates per-channel variance, then applies separable Gaussian convolution along X, Y, and Z.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `DiffusionCoefficients`

Per-channel exponential coefficient and reciprocal sum used to normalize a discrete Gaussian.

```cpp
struct DiffusionCoefficients {
    float4 negative_reciprocal_half_sigma_squared;
    float4 reciprocal_total_weight;
};
```

### `negative_reciprocal_half_sigma_squared`

Per-channel `-1 / (2 * sigma^2)` in voxel units.

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:50](../../solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [diffusion.cu:148](../../solver/diffusion.cu#L148) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `reciprocal_total_weight`

Per-channel reciprocal of the sum over the finite kernel radius.

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:50](../../solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [diffusion.cu:149](../../solver/diffusion.cu#L149) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `DiffusionConfig`

Controls diffusion speed separately for scalars, color, and velocity.

Defaults are declared on the members of [`DiffusionConfig`](../../solver/diffusion.cuh#L16).

```cpp
struct DiffusionConfig {
    float4 speed{0, .77f, 0, 0};
    float color_speed{};
    float velocity_speed{};
};
```

### `speed`

Per-channel diffusion speed before the mode-specific color substitution.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:180](../../headless/graph/definitions/physics_bindings.hpp#L180) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [diffusion.cu:80](../../solver/diffusion.cu#L80) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `color_speed`

Shared diffusion speed for the RGB lanes in colored-smoke mode.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:184](../../headless/graph/definitions/physics_bindings.hpp#L184) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:86](../../solver/diffusion.cu#L86) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:185](../../headless/graph/definitions/physics_bindings.hpp#L185) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:86](../../solver/diffusion.cu#L86) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `DiffusionPass`

Describes one separable convolution. Targets 0, 1, and 2 are velocity, base scalars, and upscaled scalars.

```cpp
struct DiffusionPass {
    int target;
    int radius;
    DiffusionCoefficients coefficients;
};
```

### `target`

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:151](../../solver/diffusion.cu#L151) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:163](../../solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `radius`

Compile-time kernel radius selected at dispatch, in voxels.

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:151](../../solver/diffusion.cu#L151) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:173](../../solver/diffusion.cu#L173) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `coefficients`

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:151](../../solver/diffusion.cu#L151) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:168](../../solver/diffusion.cu#L168) | [`Diffusion::apply() / launch`](../../solver/diffusion.cu#L166) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

## `Diffusion`

Holds accumulated variance and the convolution passes ready for the current step.

```cpp
struct Diffusion {
    float4 variance{};
    float color_variance{};
    float velocity_variance{};
    std::vector<DiffusionPass> passes;
    void prepare(const DiffusionConfig& config, float fps, float voxel_size, bool colored_smoke, int upscale);
    void apply(Grid& grid, ::cuda::stream_ref stream);
};
```

### `variance`

Pending scalar-channel variance in base voxel units squared.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:27](../../solver/solver.cu#L27) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:81](../../solver/diffusion.cu#L81) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `color_variance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:28](../../solver/solver.cu#L28) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:87](../../solver/diffusion.cu#L87) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `velocity_variance`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:28](../../solver/solver.cu#L28) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:88](../../solver/diffusion.cu#L88) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `passes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:29](../../solver/solver.cu#L29) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [diffusion.cu:71](../../solver/diffusion.cu#L71) | [`Diffusion::prepare()`](../../solver/diffusion.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [diffusion.cu:162](../../solver/diffusion.cu#L162) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `DiffusionParameters`

Binds an input/output field pair, the current axis bound, and per-channel Gaussian coefficients.

```cpp
struct DiffusionParameters {
    Field<Format::half4> input;
    Field<Format::half4> output;
    int upper_bound;
    DiffusionCoefficients config;
};
```

### `input`

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:39](../../solver/diffusion.cu#L39) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [diffusion.cu:168](../../solver/diffusion.cu#L168) | [`Diffusion::apply() / launch`](../../solver/diffusion.cu#L166) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `output`

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:68](../../solver/diffusion.cu#L68) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [diffusion.cu:168](../../solver/diffusion.cu#L168) | [`Diffusion::apply() / launch`](../../solver/diffusion.cu#L166) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `upper_bound`

Grid extent along the active convolution axis.

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:37](../../solver/diffusion.cu#L37) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [diffusion.cu:168](../../solver/diffusion.cu#L168) | [`Diffusion::apply() / launch`](../../solver/diffusion.cu#L166) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [diffusion.cu:50](../../solver/diffusion.cu#L50) | [`diffuse_kernel()`](../../solver/diffusion.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [diffusion.cu:168](../../solver/diffusion.cu#L168) | [`Diffusion::apply() / launch`](../../solver/diffusion.cu#L166) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `diffuse_kernel()`

| Source | Usage | Calls |
| --- | --- | --- |
| [diffusion.cu:168](../../solver/diffusion.cu#L168) | [`Diffusion::apply() / launch`](../../solver/diffusion.cu#L166) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `Diffusion::prepare()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Diffusion::apply()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:61](../../solver/solver.cu#L61) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Diffusion::apply() / launch`

| Source | Usage | Calls |
| --- | --- | --- |
| [diffusion.cu:174](../../solver/diffusion.cu#L174) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
