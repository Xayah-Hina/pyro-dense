# Pressure

Builds a vertex-centered divergence right-hand side, solves it using corner relaxation and multigrid, and subtracts the pressure gradient at cell centers.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `PressureConfig`

Controls the pressure solver's projection count, multigrid cycles, relaxation weights, and optional filtering.

Defaults are declared on the members of [`PressureConfig`](../../solver/pressure.cuh#L12).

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:168](../../headless/graph/definitions/physics_bindings.hpp#L168) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1642](../../solver/pressure.cu#L1642) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `projection_iterations`

Number of divergence–solve–gradient passes over velocity per step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:169](../../headless/graph/definitions/physics_bindings.hpp#L169) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1629](../../solver/pressure.cu#L1629) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `multigrid_cycles`

Number of V-cycles per projection.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:170](../../headless/graph/definitions/physics_bindings.hpp#L170) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1641](../../solver/pressure.cu#L1641) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `sor_iterations`

Number of fine-level corner relaxation passes after multigrid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:171](../../headless/graph/definitions/physics_bindings.hpp#L171) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1642](../../solver/pressure.cu#L1642) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `correction_iterations`

Number of fine-level passes using the wider vertex stencil.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:172](../../headless/graph/definitions/physics_bindings.hpp#L172) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1642](../../solver/pressure.cu#L1642) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smooth_weight`

Relaxation factor during the descent and ascent of a V-cycle.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:173](../../headless/graph/definitions/physics_bindings.hpp#L173) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1703](../../solver/pressure.cu#L1703) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `solve_weight`

Relaxation factor during the coarse solve.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:174](../../headless/graph/definitions/physics_bindings.hpp#L174) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1691](../../solver/pressure.cu#L1691) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `sor_weight`

Relaxation factor during the final fine corner passes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:175](../../headless/graph/definitions/physics_bindings.hpp#L175) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1756](../../solver/pressure.cu#L1756) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `hourglass_filter_strength`

Scales the grid-scale velocity correction before divergence is evaluated.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:176](../../headless/graph/definitions/physics_bindings.hpp#L176) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1657](../../solver/pressure.cu#L1657) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `reuse_solution`

Keeps the prior pressure estimate for the first projection of a step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:177](../../headless/graph/definitions/physics_bindings.hpp#L177) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `prevent_velocity_leakage`

Skips multigrid cycles and triples the number of final corner relaxation passes.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:178](../../headless/graph/definitions/physics_bindings.hpp#L178) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1641](../../solver/pressure.cu#L1641) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `collider_removal_amplifier`

Blends the scalar extrapolation denominator between 27 samples and the number of fully fluid neighbors.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:179](../../headless/graph/definitions/physics_bindings.hpp#L179) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:211](../../headless/runtime/runtime.cu#L211) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1599](../../solver/pressure.cu#L1599) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1610](../../solver/pressure.cu#L1610) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×33 |

### `temporary`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1599](../../solver/pressure.cu#L1599) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1610](../../solver/pressure.cu#L1610) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1689](../../solver/pressure.cu#L1689) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×14 |

### `rhs`

Divergence with expansion on the finest grid and restricted residual on coarse grids.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1599](../../solver/pressure.cu#L1599) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1610](../../solver/pressure.cu#L1610) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `obstacles`

An eight-bit fluid-corner mask. A value of 255 marks a fully fluid cell.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:212](../../headless/runtime/runtime.cu#L212) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:649](../../solver/collision.cu#L649) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1599](../../solver/pressure.cu#L1599) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1611](../../solver/pressure.cu#L1611) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×14 |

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
    void measure_residual(const Grid& grid, float2* destination, ::cuda::device_memory_pool& pool);

private:
    ::cuda::stream_ref stream;
    std::vector<FieldStorage> storage;
    FieldStorage accumulated_storage;
    Field<Format::half1> accumulated;
    std::optional<::cuda::buffer<float2, ::cuda::mr::device_accessible>> residual_storage;

    // ============================================================================
    // Projection Graph Cache
    // ============================================================================
    std::array<cudaGraphExec_t, 4> graphs{};
    bool solution_parity{};
    cudaSurfaceObject_t first_velocity{};
    unsigned int captured_boundary_mask{};
    PressureConfig captured_config{};
};
```

### `levels`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:211](../../headless/runtime/runtime.cu#L211) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1595](../../solver/pressure.cu#L1595) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [pressure.cu:1609](../../solver/pressure.cu#L1609) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1640](../../solver/pressure.cu#L1640) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×54 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1596](../../solver/pressure.cu#L1596) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1610](../../solver/pressure.cu#L1610) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1649](../../solver/pressure.cu#L1649) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×20 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1792](../../solver/pressure.cu#L1792) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `storage`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1597](../../solver/pressure.cu#L1597) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulated_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1629](../../solver/pressure.cu#L1629) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `accumulated`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1629](../../solver/pressure.cu#L1629) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `graphs`

Projection graph cache indexed by velocity surface identity and, for multiple projections, initial pressure parity.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1604](../../solver/pressure.cu#L1604) | [`Pressure::~Pressure()`](../../solver/pressure.cu#L1603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1621](../../solver/pressure.cu#L1621) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `solution_parity`

Tracks logical pressure-buffer swaps between projections and steps.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1608](../../solver/pressure.cu#L1608) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1643](../../solver/pressure.cu#L1643) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `first_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1628](../../solver/pressure.cu#L1628) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `captured_boundary_mask`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1620](../../solver/pressure.cu#L1620) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `captured_config`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1620](../../solver/pressure.cu#L1620) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `residual_storage`

Lazily allocated reduction workspace on the solver stream. Each CUDA block writes one partial result.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1792](../../solver/pressure.cu#L1792) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
    float2* residual_partials{};
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:130](../../solver/pressure.cu#L130) | [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:134](../../solver/pressure.cu#L134) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1794](../../solver/pressure.cu#L1794) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:227](../../solver/pressure.cu#L227) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `extra_divergence_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:135](../../solver/pressure.cu#L135) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L133) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [pressure.cu:1794](../../solver/pressure.cu#L1794) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:231](../../solver/pressure.cu#L231) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `divergence_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:234](../../solver/pressure.cu#L234) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pressure_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:235](../../solver/pressure.cu#L235) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `is_pre_divergence`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:230](../../solver/pressure.cu#L230) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `initialize_pressure`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:235](../../solver/pressure.cu#L235) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `residual_partials`

Receives one sum of squared divergences and one maximum absolute divergence per block.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:242](../../solver/pressure.cu#L242) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1794](../../solver/pressure.cu#L1794) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `GradientParameters`

Binds vertex pressures and cell-centered velocities for the projection update.

```cpp
struct GradientParameters {
    Field<Format::half4> velocity_input;
    Field<Format::half1> pressure_input;
    Field<Format::byte_uint> collision_mask_input;
    Field<Format::word_uint> wg_collision_mask_8_input;
    Field<Format::half4> velocity_output;
    int3 size;
};
```

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:322](../../solver/pressure.cu#L322) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pressure_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:259](../../solver/pressure.cu#L259) | [`gradient_fetch_and_encode()`](../../solver/pressure.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `collision_mask_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:320](../../solver/pressure.cu#L320) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_8_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:318](../../solver/pressure.cu#L318) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `velocity_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:367](../../solver/pressure.cu#L367) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:336](../../solver/pressure.cu#L336) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `RestrictParameters`

Transfers a fine residual into a coarse right-hand side and initial correction.

```cpp
struct RestrictParameters {
    Field<Format::half1> r_input;
    Field<Format::half1> b_output;
    Field<Format::half1> x_output;
};
```

### `r_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:377](../../solver/pressure.cu#L377) | [`restrict_fetch_and_encode()`](../../solver/pressure.cu#L376) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1705](../../solver/pressure.cu#L1705) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `b_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:479](../../solver/pressure.cu#L479) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1705](../../solver/pressure.cu#L1705) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:480](../../solver/pressure.cu#L480) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1705](../../solver/pressure.cu#L1705) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `ProlongateParameters`

Adds a coarse error correction to the finer pressure estimate.

```cpp
struct ProlongateParameters {
    Field<Format::half1> e_input;
    Field<Format::half1> x_input;
    Field<Format::half1> x_output;
    int3 size;
    unsigned int bbox_collision_mask;
};
```

### `e_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:502](../../solver/pressure.cu#L502) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L488) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1740](../../solver/pressure.cu#L1740) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:568](../../solver/pressure.cu#L568) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1740](../../solver/pressure.cu#L1740) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:569](../../solver/pressure.cu#L569) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1740](../../solver/pressure.cu#L1740) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:496](../../solver/pressure.cu#L496) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L488) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:1740](../../solver/pressure.cu#L1740) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `bbox_collision_mask`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:494](../../solver/pressure.cu#L494) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L488) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [pressure.cu:1740](../../solver/pressure.cu#L1740) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `CornerSorParameters`

Binds one level's pressure, right-hand side, occupancy, and relaxation controls.

```cpp
template <bool top_level>
struct CornerSorParameters {
    static constexpr bool is_top_level = top_level;
    Field<Format::half1> x_input;
    Field<Format::half1> b_input;
    Field<Format::byte_uint> o_input;
    Field<Format::word_uint> wg_collision_mask_16_input;
    Field<Format::half1> x_output;
    int3 size;
    float omega;
    uint3 wid_lower;
    uint3 wid_upper;
};
```

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:592](../../solver/pressure.cu#L592) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:610](../../solver/pressure.cu#L610) | [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L598) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `b_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:622](../../solver/pressure.cu#L622) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:685](../../solver/pressure.cu#L685) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:742](../../solver/pressure.cu#L742) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:780](../../solver/pressure.cu#L780) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `o_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:593](../../solver/pressure.cu#L593) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_16_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:811](../../solver/pressure.cu#L811) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:679](../../solver/pressure.cu#L679) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:737](../../solver/pressure.cu#L737) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:774](../../solver/pressure.cu#L774) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:807](../../solver/pressure.cu#L807) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:585](../../solver/pressure.cu#L585) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L579) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:603](../../solver/pressure.cu#L603) | [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L598) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [pressure.cu:673](../../solver/pressure.cu#L673) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:736](../../solver/pressure.cu#L736) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:769](../../solver/pressure.cu#L769) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:806](../../solver/pressure.cu#L806) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `omega`

Blends the current pressure with the local corner-stencil solution.

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:672](../../solver/pressure.cu#L672) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:735](../../solver/pressure.cu#L735) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:768](../../solver/pressure.cu#L768) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:805](../../solver/pressure.cu#L805) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_lower`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:812](../../solver/pressure.cu#L812) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_upper`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:812](../../solver/pressure.cu#L812) | [`corner_sor_has_collisions()`](../../solver/pressure.cu#L810) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `CornerResidualParameters`

Binds a level's stencil inputs and the field that receives its residual.

```cpp
template <bool top_level>
struct CornerResidualParameters {
    static constexpr bool is_top_level = top_level;
    Field<Format::half1> x_input;
    Field<Format::half1> b_input;
    Field<Format::byte_uint> o_input;
    Field<Format::word_uint> wg_collision_mask_16_input;
    Field<Format::half1> x_output;
    int3 size;
    uint3 wid_lower;
    uint3 wid_upper;
};
```

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1038](../../solver/pressure.cu#L1038) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1045](../../solver/pressure.cu#L1045) | [`corner_residual_fetch_and_encode2()`](../../solver/pressure.cu#L1044) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `b_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1107](../../solver/pressure.cu#L1107) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `o_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1039](../../solver/pressure.cu#L1039) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1037) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wg_collision_mask_16_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1051](../../solver/pressure.cu#L1051) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1178](../../solver/pressure.cu#L1178) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1140](../../solver/pressure.cu#L1140) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wid_lower`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1052](../../solver/pressure.cu#L1052) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `wid_upper`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1052](../../solver/pressure.cu#L1052) | [`corner_residual_has_collisions()`](../../solver/pressure.cu#L1050) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `VertexCorrectionParameters`

Binds the final wider vertex-stencil pass.

```cpp
template <bool top_level>
struct VertexCorrectionParameters {
    static constexpr bool is_top_level = top_level;
    Field<Format::half1> x_input;
    Field<Format::half1> b_input;
    Field<Format::byte_uint> o_input;
    Field<Format::word_uint> wg_collision_mask_16_input;
    Field<Format::half1> x_output;
    uint3 size;
    uint3 wid_lower;
    uint3 wid_upper;
};
```

### `x_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1281](../../solver/pressure.cu#L1281) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1289](../../solver/pressure.cu#L1289) | [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1287) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `b_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1393](../../solver/pressure.cu#L1393) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `o_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1282](../../solver/pressure.cu#L1282) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wg_collision_mask_16_input`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1295](../../solver/pressure.cu#L1295) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1436](../../solver/pressure.cu#L1436) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1280](../../solver/pressure.cu#L1280) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1279) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1288](../../solver/pressure.cu#L1288) | [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1287) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_lower`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1296](../../solver/pressure.cu#L1296) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `wid_upper`

| Source | Usage | Access |
| --- | --- | --- |
| [pressure.cu:1296](../../solver/pressure.cu#L1296) | [`vertex_correction_has_collisions()`](../../solver/pressure.cu#L1294) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `PressureConfig::operator==`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1620](../../solver/pressure.cu#L1620) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `hourglass_filter()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1658](../../solver/pressure.cu#L1658) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `hourglass_filter() / fetch`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:48](../../solver/pressure.cu#L48) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `divergence_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:170](../../solver/pressure.cu#L170) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `divergence_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:160](../../solver/pressure.cu#L160) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `divergence_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:203](../../solver/pressure.cu#L203) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `divergence_decode4()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:202](../../solver/pressure.cu#L202) | [`divergence()`](../../solver/pressure.cu#L150) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `divergence()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1685](../../solver/pressure.cu#L1685) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [pressure.cu:1795](../../solver/pressure.cu#L1795) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `gradient_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:272](../../solver/pressure.cu#L272) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `gradient_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:323](../../solver/pressure.cu#L323) | [`gradient()`](../../solver/pressure.cu#L263) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `gradient()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1771](../../solver/pressure.cu#L1771) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `restrict_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:390](../../solver/pressure.cu#L390) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `restrict_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:431](../../solver/pressure.cu#L431) | [`restrict()`](../../solver/pressure.cu#L381) | <span style="color: #2383e2"><strong>CALL</strong></span> ×27 |

### `restrict()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1705](../../solver/pressure.cu#L1705) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `prolongate_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:515](../../solver/pressure.cu#L515) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prolongate_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:559](../../solver/pressure.cu#L559) | [`prolongate()`](../../solver/pressure.cu#L506) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `prolongate()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1740](../../solver/pressure.cu#L1740) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `corner_sor_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:828](../../solver/pressure.cu#L828) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×25 |

### `corner_sor_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:623](../../solver/pressure.cu#L623) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [pressure.cu:686](../../solver/pressure.cu#L686) | [`corner_sor_process2()`](../../solver/pressure.cu#L683) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `corner_sor_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:929](../../solver/pressure.cu#L929) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×25 |

### `corner_sor_decode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:743](../../solver/pressure.cu#L743) | [`corner_sor_process3()`](../../solver/pressure.cu#L740) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [pressure.cu:781](../../solver/pressure.cu#L781) | [`corner_sor_process4()`](../../solver/pressure.cu#L778) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `corner_sor_weight()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:631](../../solver/pressure.cu#L631) | [`corner_sor_process1()`](../../solver/pressure.cu#L620) | <span style="color: #2383e2"><strong>CALL</strong></span> ×6 |

### `corner_sor_process1()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:879](../../solver/pressure.cu#L879) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |

### `corner_sor_process2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:922](../../solver/pressure.cu#L922) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `corner_sor_process3()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:980](../../solver/pressure.cu#L980) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×17 |

### `corner_sor_process4()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1023](../../solver/pressure.cu#L1023) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |

### `corner_sor_has_collisions()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:826](../../solver/pressure.cu#L826) | [`corner_sor()`](../../solver/pressure.cu#L815) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `corner_sor()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1677](../../solver/pressure.cu#L1677) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `corner_residual_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1066](../../solver/pressure.cu#L1066) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `corner_residual_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1108](../../solver/pressure.cu#L1108) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×15 |

### `corner_residual_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1181](../../solver/pressure.cu#L1181) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `corner_residual_decode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1223](../../solver/pressure.cu#L1223) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `corner_residual_has_collisions()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1065](../../solver/pressure.cu#L1065) | [`corner_residual()`](../../solver/pressure.cu#L1055) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `corner_residual()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1704](../../solver/pressure.cu#L1704) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×2 |

### `vertex_correction_fetch_and_encode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1309](../../solver/pressure.cu#L1309) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `vertex_correction_decode()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1347](../../solver/pressure.cu#L1347) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×27 |

### `vertex_correction_fetch_and_encode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1468](../../solver/pressure.cu#L1468) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×18 |

### `vertex_correction_decode2()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1506](../../solver/pressure.cu#L1506) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×27 |

### `vertex_correction_has_collisions()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1308](../../solver/pressure.cu#L1308) | [`vertex_correction()`](../../solver/pressure.cu#L1299) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `vertex_correction()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1760](../../solver/pressure.cu#L1760) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `copy_pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1694](../../solver/pressure.cu#L1694) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×5 |

### `accumulate_pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1773](../../solver/pressure.cu#L1773) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Pressure::Pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:17](../../solver/solver.cu#L17) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::~Pressure()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `Pressure::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:25](../../solver/solver.cu#L25) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::project()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:83](../../solver/solver.cu#L83) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::project() / bounds`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1676](../../solver/pressure.cu#L1676) | [`Pressure::project() / relax`](../../solver/pressure.cu#L1674) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [pressure.cu:1710](../../solver/pressure.cu#L1710) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Pressure::project() / relax`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1691](../../solver/pressure.cu#L1691) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `Pressure::measure_residual()`

The editor requests this measurement when profiling a simulation step. The solver measures divergence after projection over interior vertices and asynchronously copies the RMS and maximum absolute divergence to the host.

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:150](../../headless/runtime/runtime.cu#L150) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L64) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `finalize_residual()`

| Source | Usage | Calls |
| --- | --- | --- |
| [pressure.cu:1796](../../solver/pressure.cu#L1796) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
