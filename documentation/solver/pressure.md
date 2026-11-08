# Pressure

Builds a vertex-centered divergence right-hand side, solves it using corner relaxation and multigrid, and subtracts the pressure gradient at cell centers.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `PressureConfig`

Controls the pressure solver's projection count, multigrid cycles, relaxation weights, and optional filtering.

```cpp
struct PressureConfig {
    int solve_iterations{24};
    int projection_iterations{1};
    int multigrid_cycles{1};
    int sor_iterations{1};
    int correction_iterations{3};
    float smooth_weight{1.f};
    float solve_weight{1.f};
    float sor_weight{1.f};
    float hourglass_filter_strength{};
    bool reuse_solution{};
    bool prevent_velocity_leakage{};
    float collider_removal_amplifier{.86f};
    bool operator==(const PressureConfig&) const = default;
};
```

### `solve_iterations`

Number of corner relaxation passes on the coarsest grid, or on the only grid in a single-level solve.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:208](../../pyro/node/schema.cuh#L208) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1616](../../pyro/solver/pressure.cu#L1616) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `projection_iterations`

Number of divergence–solve–gradient passes over velocity per step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:209](../../pyro/node/schema.cuh#L209) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1603](../../pyro/solver/pressure.cu#L1603) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `multigrid_cycles`

Number of V-cycles per projection.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:210](../../pyro/node/schema.cuh#L210) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1615](../../pyro/solver/pressure.cu#L1615) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `sor_iterations`

Number of fine-level corner relaxation passes after multigrid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:211](../../pyro/node/schema.cuh#L211) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1616](../../pyro/solver/pressure.cu#L1616) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `correction_iterations`

Number of fine-level passes using the wider vertex stencil.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:212](../../pyro/node/schema.cuh#L212) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1616](../../pyro/solver/pressure.cu#L1616) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smooth_weight`

Relaxation factor during the descent and ascent of a V-cycle.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:213](../../pyro/node/schema.cuh#L213) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1677](../../pyro/solver/pressure.cu#L1677) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `solve_weight`

Relaxation factor during the coarse solve.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:214](../../pyro/node/schema.cuh#L214) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1665](../../pyro/solver/pressure.cu#L1665) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `sor_weight`

Relaxation factor during the final fine corner passes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:215](../../pyro/node/schema.cuh#L215) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1730](../../pyro/solver/pressure.cu#L1730) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `hourglass_filter_strength`

Scales the grid-scale velocity correction before divergence is evaluated.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:216](../../pyro/node/schema.cuh#L216) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1631](../../pyro/solver/pressure.cu#L1631) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `reuse_solution`

Keeps the prior pressure estimate for the first projection of a step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:217](../../pyro/node/schema.cuh#L217) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `prevent_velocity_leakage`

Skips multigrid cycles and triples the number of final corner relaxation passes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:218](../../pyro/node/schema.cuh#L218) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1615](../../pyro/solver/pressure.cu#L1615) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `collider_removal_amplifier`

Blends the scalar extrapolation denominator between 27 samples and the number of fully fluid neighbors.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:219](../../pyro/node/schema.cuh#L219) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:49](../../pyro/solver/solver.cu#L49) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `PressureLevel`

One level of vertex-centered pressure, its scratch and right-hand side, and byte occupancy.

```cpp
struct PressureLevel {
    Field<Format::half1> solution;
    Field<Format::half1> temporary;
    Field<Format::half1> rhs;
    Field<Format::byte_uint> obstacles;
};
```

### `solution`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:81](../../pyro/main.cu#L81) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1573](../../pyro/solver/pressure.cu#L1573) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1584](../../pyro/solver/pressure.cu#L1584) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×33 |

### `temporary`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1573](../../pyro/solver/pressure.cu#L1573) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1584](../../pyro/solver/pressure.cu#L1584) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1663](../../pyro/solver/pressure.cu#L1663) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×14 |

### `rhs`

Divergence with expansion on the finest grid and restricted residual on coarse grids.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1573](../../pyro/solver/pressure.cu#L1573) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1584](../../pyro/solver/pressure.cu#L1584) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `obstacles`

An eight-bit fluid-corner mask. A value of 255 marks a fully fluid cell.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:82](../../pyro/main.cu#L82) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:631](../../pyro/solver/collision.cu#L631) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:49](../../pyro/solver/solver.cu#L49) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1573](../../pyro/solver/pressure.cu#L1573) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1585](../../pyro/solver/pressure.cu#L1585) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×14 |

## `Pressure`

Owns the pressure hierarchy and cached CUDA graphs.

```cpp
struct Pressure {
    std::vector<PressureLevel> levels;
    Pressure(int3 size, int level_count, ::cuda::stream_ref stream);
    Pressure(const Pressure&)            = delete;
    Pressure& operator=(const Pressure&) = delete;
    ~Pressure() noexcept;
    void reset();
    void project(Grid& grid, unsigned int boundary_mask, const PressureConfig& config);

private:
    ::cuda::stream_ref stream;
    std::vector<FieldStorage> storage;
    FieldStorage accumulated_storage;
    Field<Format::half1> accumulated;

    // ============================================================================
    // Projection Graph Cache
    // ============================================================================
    std::array<cudaGraphExec_t, 4> graphs{};
    bool solution_parity{};
    cudaSurfaceObject_t first_velocity{};
    unsigned int captured_boundary_mask{};
    PressureConfig captured_config;
};
```

### `levels`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:81](../../pyro/main.cu#L81) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:49](../../pyro/solver/solver.cu#L49) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1569](../../pyro/solver/pressure.cu#L1569) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [pressure.cu:1583](../../pyro/solver/pressure.cu#L1583) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1614](../../pyro/solver/pressure.cu#L1614) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×54 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1570](../../pyro/solver/pressure.cu#L1570) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1584](../../pyro/solver/pressure.cu#L1584) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1623](../../pyro/solver/pressure.cu#L1623) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×20 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `storage`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1571](../../pyro/solver/pressure.cu#L1571) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulated_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1603](../../pyro/solver/pressure.cu#L1603) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulated`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1603](../../pyro/solver/pressure.cu#L1603) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `graphs`

Projection graph cache indexed by velocity surface identity and, for multiple projections, initial pressure parity.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1578](../../pyro/solver/pressure.cu#L1578) | [`Pressure::~Pressure()`](../../pyro/solver/pressure.cu#L1577) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1595](../../pyro/solver/pressure.cu#L1595) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `solution_parity`

Tracks logical pressure-buffer swaps between projections and steps.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1582](../../pyro/solver/pressure.cu#L1582) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1617](../../pyro/solver/pressure.cu#L1617) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `first_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1602](../../pyro/solver/pressure.cu#L1602) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `captured_boundary_mask`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1594](../../pyro/solver/pressure.cu#L1594) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `captured_config`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1594](../../pyro/solver/pressure.cu#L1594) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `DivergenceParameters`

Binds the velocity, expansion source, and outputs for the vertex-centered divergence stencil.

```cpp
struct DivergenceParameters {
    Field<Format::half4> velocity_input{};
    Field<Format::half1> extra_divergence_input{};
    Field<Format::byte_uint> collision_input{};
    Field<Format::half1> divergence_output{};
    Field<Format::half1> pressure_output{};
    bool is_pre_divergence   = true;
    bool initialize_pressure = true;
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:127](../../pyro/solver/pressure.cu#L127) | [`divergence_fetch_and_encode()`](../../pyro/solver/pressure.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:131](../../pyro/solver/pressure.cu#L131) | [`divergence_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L130) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `extra_divergence_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:132](../../pyro/solver/pressure.cu#L132) | [`divergence_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L130) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:220](../../pyro/solver/pressure.cu#L220) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `divergence_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:223](../../pyro/solver/pressure.cu#L223) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pressure_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:224](../../pyro/solver/pressure.cu#L224) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `is_pre_divergence`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:219](../../pyro/solver/pressure.cu#L219) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `initialize_pressure`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:224](../../pyro/solver/pressure.cu#L224) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `GradientParameters`

Binds vertex pressures and cell-centered velocities for the projection update.

```cpp
struct GradientParameters {
    Field<Format::half4> velocity_input{};
    Field<Format::half1> pressure_input{};
    Field<Format::byte_uint> collision_mask_input{};
    Field<Format::word_uint> wg_collision_mask_8_input{};
    Field<Format::half4> velocity_output{};
    int3 size{};
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:296](../../pyro/solver/pressure.cu#L296) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pressure_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:233](../../pyro/solver/pressure.cu#L233) | [`gradient_fetch_and_encode()`](../../pyro/solver/pressure.cu#L232) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_mask_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:294](../../pyro/solver/pressure.cu#L294) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_8_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:292](../../pyro/solver/pressure.cu#L292) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:341](../../pyro/solver/pressure.cu#L341) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:310](../../pyro/solver/pressure.cu#L310) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `RestrictParameters`

Transfers a fine residual into a coarse right-hand side and initial correction.

```cpp
struct RestrictParameters {
    Field<Format::half1> r_input{};
    Field<Format::half1> b_output{};
    Field<Format::half1> x_output{};
};
```

### `r_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:351](../../pyro/solver/pressure.cu#L351) | [`restrict_fetch_and_encode()`](../../pyro/solver/pressure.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1679](../../pyro/solver/pressure.cu#L1679) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `b_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:453](../../pyro/solver/pressure.cu#L453) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1679](../../pyro/solver/pressure.cu#L1679) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:454](../../pyro/solver/pressure.cu#L454) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1679](../../pyro/solver/pressure.cu#L1679) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `ProlongateParameters`

Adds a coarse error correction to the finer pressure estimate.

```cpp
struct ProlongateParameters {
    Field<Format::half1> e_input{};
    Field<Format::half1> x_input{};
    Field<Format::half1> x_output{};
    int3 size{};
    unsigned int bbox_collision_mask{};
};
```

### `e_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:476](../../pyro/solver/pressure.cu#L476) | [`prolongate_fetch_and_encode()`](../../pyro/solver/pressure.cu#L462) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1714](../../pyro/solver/pressure.cu#L1714) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:542](../../pyro/solver/pressure.cu#L542) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1714](../../pyro/solver/pressure.cu#L1714) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:543](../../pyro/solver/pressure.cu#L543) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1714](../../pyro/solver/pressure.cu#L1714) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:470](../../pyro/solver/pressure.cu#L470) | [`prolongate_fetch_and_encode()`](../../pyro/solver/pressure.cu#L462) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:1714](../../pyro/solver/pressure.cu#L1714) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `bbox_collision_mask`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:468](../../pyro/solver/pressure.cu#L468) | [`prolongate_fetch_and_encode()`](../../pyro/solver/pressure.cu#L462) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [pressure.cu:1714](../../pyro/solver/pressure.cu#L1714) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `CornerSorParameters`

Binds one level's pressure, right-hand side, occupancy, and relaxation controls.

```cpp
template <bool top_level>
struct CornerSorParameters {
    static constexpr bool is_top_level = top_level;
    Field<Format::half1> x_input{};
    Field<Format::half1> b_input{};
    Field<Format::byte_uint> o_input{};
    Field<Format::word_uint> wg_collision_mask_16_input{};
    Field<Format::half1> x_output{};
    int3 size{};
    float omega = 1.0f;
    uint3 wid_lower{};
    uint3 wid_upper{};
};
```

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:566](../../pyro/solver/pressure.cu#L566) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:584](../../pyro/solver/pressure.cu#L584) | [`corner_sor_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L572) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `b_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:596](../../pyro/solver/pressure.cu#L596) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:659](../../pyro/solver/pressure.cu#L659) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:716](../../pyro/solver/pressure.cu#L716) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:754](../../pyro/solver/pressure.cu#L754) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `o_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:567](../../pyro/solver/pressure.cu#L567) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_16_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:785](../../pyro/solver/pressure.cu#L785) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:653](../../pyro/solver/pressure.cu#L653) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:711](../../pyro/solver/pressure.cu#L711) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:748](../../pyro/solver/pressure.cu#L748) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:781](../../pyro/solver/pressure.cu#L781) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:559](../../pyro/solver/pressure.cu#L559) | [`corner_sor_fetch_and_encode()`](../../pyro/solver/pressure.cu#L553) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:577](../../pyro/solver/pressure.cu#L577) | [`corner_sor_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L572) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:647](../../pyro/solver/pressure.cu#L647) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:710](../../pyro/solver/pressure.cu#L710) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:743](../../pyro/solver/pressure.cu#L743) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:780](../../pyro/solver/pressure.cu#L780) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `omega`

Blends the current pressure with the local corner-stencil solution.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:646](../../pyro/solver/pressure.cu#L646) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:709](../../pyro/solver/pressure.cu#L709) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:742](../../pyro/solver/pressure.cu#L742) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:779](../../pyro/solver/pressure.cu#L779) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_lower`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:786](../../pyro/solver/pressure.cu#L786) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_upper`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:786](../../pyro/solver/pressure.cu#L786) | [`corner_sor_has_collisions()`](../../pyro/solver/pressure.cu#L784) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `CornerResidualParameters`

Binds a level's stencil inputs and the field that receives its residual.

```cpp
template <bool top_level>
struct CornerResidualParameters {
    static constexpr bool is_top_level = top_level;
    Field<Format::half1> x_input{};
    Field<Format::half1> b_input{};
    Field<Format::byte_uint> o_input{};
    Field<Format::word_uint> wg_collision_mask_16_input{};
    Field<Format::half1> x_output{};
    int3 size{};
    uint3 wid_lower{};
    uint3 wid_upper{};
};
```

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1012](../../pyro/solver/pressure.cu#L1012) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1019](../../pyro/solver/pressure.cu#L1019) | [`corner_residual_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1018) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `b_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1081](../../pyro/solver/pressure.cu#L1081) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `o_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1013](../../pyro/solver/pressure.cu#L1013) | [`corner_residual_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1011) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wg_collision_mask_16_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1025](../../pyro/solver/pressure.cu#L1025) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1152](../../pyro/solver/pressure.cu#L1152) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1114](../../pyro/solver/pressure.cu#L1114) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wid_lower`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1026](../../pyro/solver/pressure.cu#L1026) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wid_upper`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1026](../../pyro/solver/pressure.cu#L1026) | [`corner_residual_has_collisions()`](../../pyro/solver/pressure.cu#L1024) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `VertexCorrectionParameters`

Binds the final wider vertex-stencil pass.

```cpp
template <bool top_level>
struct VertexCorrectionParameters {
    static constexpr bool is_top_level = top_level;
    Field<Format::half1> x_input{};
    Field<Format::half1> b_input{};
    Field<Format::byte_uint> o_input{};
    Field<Format::word_uint> wg_collision_mask_16_input{};
    Field<Format::half1> x_output{};
    uint3 size{};
    uint3 wid_lower{};
    uint3 wid_upper{};
};
```

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1255](../../pyro/solver/pressure.cu#L1255) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1263](../../pyro/solver/pressure.cu#L1263) | [`vertex_correction_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1261) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `b_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1367](../../pyro/solver/pressure.cu#L1367) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `o_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1256](../../pyro/solver/pressure.cu#L1256) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_16_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1269](../../pyro/solver/pressure.cu#L1269) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1410](../../pyro/solver/pressure.cu#L1410) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1254](../../pyro/solver/pressure.cu#L1254) | [`vertex_correction_fetch_and_encode()`](../../pyro/solver/pressure.cu#L1253) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1262](../../pyro/solver/pressure.cu#L1262) | [`vertex_correction_fetch_and_encode2()`](../../pyro/solver/pressure.cu#L1261) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_lower`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1270](../../pyro/solver/pressure.cu#L1270) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_upper`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1270](../../pyro/solver/pressure.cu#L1270) | [`vertex_correction_has_collisions()`](../../pyro/solver/pressure.cu#L1268) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `PressureConfig::operator==`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1594](../../pyro/solver/pressure.cu#L1594) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `hourglass_filter()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1632](../../pyro/solver/pressure.cu#L1632) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `hourglass_filter() / fetch`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:46](../../pyro/solver/pressure.cu#L46) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `divergence_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:163](../../pyro/solver/pressure.cu#L163) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `divergence_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:153](../../pyro/solver/pressure.cu#L153) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `divergence_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:195](../../pyro/solver/pressure.cu#L195) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `divergence_decode4()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:194](../../pyro/solver/pressure.cu#L194) | [`divergence()`](../../pyro/solver/pressure.cu#L143) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `divergence()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1659](../../pyro/solver/pressure.cu#L1659) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `gradient_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:246](../../pyro/solver/pressure.cu#L246) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `gradient_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:297](../../pyro/solver/pressure.cu#L297) | [`gradient()`](../../pyro/solver/pressure.cu#L237) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `gradient()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1745](../../pyro/solver/pressure.cu#L1745) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `restrict_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:364](../../pyro/solver/pressure.cu#L364) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `restrict_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:405](../../pyro/solver/pressure.cu#L405) | [`restrict()`](../../pyro/solver/pressure.cu#L355) | <span style="color: #2383e2"><strong>CALL</strong></span> ×27 |

### `restrict()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1679](../../pyro/solver/pressure.cu#L1679) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `prolongate_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:489](../../pyro/solver/pressure.cu#L489) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prolongate_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:533](../../pyro/solver/pressure.cu#L533) | [`prolongate()`](../../pyro/solver/pressure.cu#L480) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prolongate()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1714](../../pyro/solver/pressure.cu#L1714) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `corner_sor_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:802](../../pyro/solver/pressure.cu#L802) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×25 |

### `corner_sor_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:597](../../pyro/solver/pressure.cu#L597) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [pressure.cu:660](../../pyro/solver/pressure.cu#L660) | [`corner_sor_process2()`](../../pyro/solver/pressure.cu#L657) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `corner_sor_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:903](../../pyro/solver/pressure.cu#L903) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×25 |

### `corner_sor_decode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:717](../../pyro/solver/pressure.cu#L717) | [`corner_sor_process3()`](../../pyro/solver/pressure.cu#L714) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [pressure.cu:755](../../pyro/solver/pressure.cu#L755) | [`corner_sor_process4()`](../../pyro/solver/pressure.cu#L752) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `corner_sor_weight()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:605](../../pyro/solver/pressure.cu#L605) | [`corner_sor_process1()`](../../pyro/solver/pressure.cu#L594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `corner_sor_process1()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:853](../../pyro/solver/pressure.cu#L853) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |

### `corner_sor_process2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:896](../../pyro/solver/pressure.cu#L896) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `corner_sor_process3()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:954](../../pyro/solver/pressure.cu#L954) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |

### `corner_sor_process4()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:997](../../pyro/solver/pressure.cu#L997) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `corner_sor_has_collisions()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:800](../../pyro/solver/pressure.cu#L800) | [`corner_sor()`](../../pyro/solver/pressure.cu#L789) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `corner_sor()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1651](../../pyro/solver/pressure.cu#L1651) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `corner_residual_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1040](../../pyro/solver/pressure.cu#L1040) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `corner_residual_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1082](../../pyro/solver/pressure.cu#L1082) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `corner_residual_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1155](../../pyro/solver/pressure.cu#L1155) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `corner_residual_decode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1197](../../pyro/solver/pressure.cu#L1197) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `corner_residual_has_collisions()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1039](../../pyro/solver/pressure.cu#L1039) | [`corner_residual()`](../../pyro/solver/pressure.cu#L1029) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `corner_residual()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1678](../../pyro/solver/pressure.cu#L1678) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `vertex_correction_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1283](../../pyro/solver/pressure.cu#L1283) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `vertex_correction_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1321](../../pyro/solver/pressure.cu#L1321) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×27 |

### `vertex_correction_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1442](../../pyro/solver/pressure.cu#L1442) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `vertex_correction_decode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1480](../../pyro/solver/pressure.cu#L1480) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×27 |

### `vertex_correction_has_collisions()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1282](../../pyro/solver/pressure.cu#L1282) | [`vertex_correction()`](../../pyro/solver/pressure.cu#L1273) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `vertex_correction()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1734](../../pyro/solver/pressure.cu#L1734) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `copy_pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1668](../../pyro/solver/pressure.cu#L1668) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×5 |

### `accumulate_pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1747](../../pyro/solver/pressure.cu#L1747) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Pressure::Pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:17](../../pyro/solver/solver.cu#L17) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::~Pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `Pressure::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:25](../../pyro/solver/solver.cu#L25) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::project()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:82](../../pyro/solver/solver.cu#L82) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::project() / bounds`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1650](../../pyro/solver/pressure.cu#L1650) | [`Pressure::project() / relax`](../../pyro/solver/pressure.cu#L1648) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [pressure.cu:1684](../../pyro/solver/pressure.cu#L1684) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::project() / relax`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1665](../../pyro/solver/pressure.cu#L1665) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
