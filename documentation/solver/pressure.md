# Pressure

Pressure is stored at vertices and velocity at cell centers. Each level owns three FP16 fields (solution, temporary and right-hand side) and a byte obstacle mask. Level 0 uses the base extent. Each next extent is `(size + 1) / 2` with integer division per axis. The native caller supplies the level count. The USD runtime starts at three levels. It tries depth four, then depth three. It selects `depth + 1` levels if every dimension is divisible by `2^(depth + 3)` and the grid coarsened by `2^depth` has at least 16,384 cells. [Hierarchy allocation](../../solver/pressure.cu#L1571) · [Runtime selection](../../app/simulation/simulation.cu#L164)

## Projection

1. Optionally filter the incoming velocity with the hourglass filter. At each vertex, form the flux difference from the surrounding eight cell velocities and compute `rhs = extra_divergence − divergence`. The low coordinate faces receive zero. When initialization is requested the kernel seeds pressure with `rhs / 9`. [Divergence stencil](../../solver/pressure.cu#L217)
2. For a one-level grid, relax directly. With a hierarchy, smooth, restrict the residual, solve on the coarsest level, then prolongate the correction and post-smooth on ascent. The fine grid finishes with corner SOR and wider vertex corrections. Enabling `prevent_velocity_leakage` sets the cycle count to zero and triples the final corner-SOR count. [Iteration controls](../../solver/pressure.cu#L1618) · [Multigrid solve](../../solver/pressure.cu#L1663)
3. Subtract the gradient at cell centers, writing the corrected field to `grid.next.velocity`. Each further projection starts from that velocity and reseeds pressure from its new RHS. Pressure accumulation across projections depends on swap parity. [Gradient and accumulation](../../solver/pressure.cu#L1748)

The projection replays a cached CUDA graph when available. A change to the boundary mask or any `PressureConfig` member invalidates the cache. Its four slots distinguish the working velocity surface and, for multiple projections, the initial solution parity. [Graph selection](../../solver/pressure.cu#L1591)

## Residual measurement

`measure_residual` is a separate native API. Call it after the solver's final velocity swap and keep the host `float2` destination valid until the stream copy completes. The measured quantity is `extra_divergence − divergence(grid.state.velocity)`. The first component is its RMS over `(nx−1)(ny−1)(nz−1)` interior vertices, and the second is its maximum absolute value. The measurement path does not mask out solid vertices. [Interior reduction](../../solver/pressure.cu#L225) · [Reduction and copy](../../solver/pressure.cu#L1764)

## `PressureConfig`

Controls the pressure solver's projection count, multigrid cycles, relaxation weights, and optional filtering. [Declaration](../../solver/pressure.cuh#L12)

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

| Member | Selected use sites |
| --- | --- |
| [`solve_iterations`](../../solver/pressure.cuh#L13) — Number of corner relaxation passes on the coarsest grid, or on the only grid in a single-level solve. | [`Pressure::project()`](../../solver/pressure.cu#L1619) |
| [`projection_iterations`](../../solver/pressure.cuh#L14) — Number of divergence–solve–gradient passes over velocity per step. | [`Pressure::project()`](../../solver/pressure.cu#L1606) |
| [`multigrid_cycles`](../../solver/pressure.cuh#L15) — Number of V-cycles per projection. | [`Pressure::project()`](../../solver/pressure.cu#L1618) |
| [`sor_iterations`](../../solver/pressure.cuh#L16) — Number of fine-level corner relaxation passes after multigrid. | [`Pressure::project()`](../../solver/pressure.cu#L1619) |
| [`correction_iterations`](../../solver/pressure.cuh#L17) — Number of fine-level passes using the wider vertex stencil. | [`Pressure::project()`](../../solver/pressure.cu#L1619) |
| [`smooth_weight`](../../solver/pressure.cuh#L18) — Relaxation factor during the descent and ascent of a V-cycle. | [`Pressure::project()`](../../solver/pressure.cu#L1680) |
| [`solve_weight`](../../solver/pressure.cuh#L19) — Relaxation factor during the coarse solve. | [`Pressure::project()`](../../solver/pressure.cu#L1668) |
| [`sor_weight`](../../solver/pressure.cuh#L20) — Relaxation factor during the final fine corner passes. | [`Pressure::project()`](../../solver/pressure.cu#L1733) |
| [`hourglass_filter_strength`](../../solver/pressure.cuh#L21) — Scales the grid-scale velocity correction before divergence is evaluated. | [`Pressure::project()`](../../solver/pressure.cu#L1634) |
| [`reuse_solution`](../../solver/pressure.cuh#L22) — Keeps the prior pressure estimate for the first projection of a step. | [`Pressure::project()`](../../solver/pressure.cu#L1662) |
| [`prevent_velocity_leakage`](../../solver/pressure.cuh#L23) — Skips multigrid cycles and triples the number of final corner relaxation passes. | [`Pressure::project()`](../../solver/pressure.cu#L1618) |
| [`collider_removal_amplifier`](../../solver/pressure.cuh#L24) — Blends the scalar extrapolation denominator between 27 samples and the number of fully fluid neighbors. | [`Solver::advance()`](../../solver/solver.cu#L48) |

## `PressureLevel`

One level of vertex-centered pressure, its scratch and right-hand side, and byte occupancy. [Declaration](../../solver/pressure.cuh#L28)

```cpp
struct PressureLevel {
    Field<Format::half1> solution;
    Field<Format::half1> temporary;
    Field<Format::half1> rhs;
    Field<Format::byte_uint> obstacles;
};
```

| Member | Selected use sites |
| --- | --- |
| [`solution`](../../solver/pressure.cuh#L29) — Current pressure estimate or error correction at this level. | [`Pressure::project()`](../../solver/pressure.cu#L1662) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L63) · [`Pressure::reset()`](../../solver/pressure.cu#L1587) |
| [`temporary`](../../solver/pressure.cuh#L30) — Alternate pressure field used by relaxation and residual passes. | [`Pressure::project()`](../../solver/pressure.cu#L1666) · [`Pressure::reset()`](../../solver/pressure.cu#L1587) |
| [`rhs`](../../solver/pressure.cuh#L31) — Divergence with expansion on the finest grid and restricted residual on coarse grids. | [`Pressure::project()`](../../solver/pressure.cu#L1662) · [`Pressure::reset()`](../../solver/pressure.cu#L1587) |
| [`obstacles`](../../solver/pressure.cuh#L32) — An eight-bit fluid-corner mask. A value of 255 marks a fully fluid cell. | [`Pressure::project()`](../../solver/pressure.cu#L1662) · [`Solver::advance()`](../../solver/solver.cu#L48) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L64) · [`Collision::prepare()`](../../solver/collision.cu#L421) · [`Pressure::reset()`](../../solver/pressure.cu#L1588) |

## `Pressure`

Owns the pressure hierarchy and cached CUDA graphs. [Declaration](../../solver/pressure.cuh#L34)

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

    std::array<cudaGraphExec_t, 4> graphs{};
    bool solution_parity{};
    cudaSurfaceObject_t first_velocity{};
    unsigned int captured_boundary_mask{};
    PressureConfig captured_config{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`levels`](../../solver/pressure.cuh#L35) | [`Pressure::reset()`](../../solver/pressure.cu#L1586) · [`Pressure::project()`](../../solver/pressure.cu#L1617) · [`Solver::advance()`](../../solver/solver.cu#L48) |
| [`stream`](../../solver/pressure.cuh#L45) | [`Pressure::reset()`](../../solver/pressure.cu#L1587) · [`Pressure::project()`](../../solver/pressure.cu#L1626) · [`Pressure::measure_residual()`](../../solver/pressure.cu#L1769) |
| [`storage`](../../solver/pressure.cuh#L46) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1576) |
| [`accumulated_storage`](../../solver/pressure.cuh#L47) | [`Pressure::project()`](../../solver/pressure.cu#L1606) |
| [`accumulated`](../../solver/pressure.cuh#L48) — Finest-level FP16 field allocated for multiple projection iterations. The implementation releases it when the count returns to one or less. | [`Pressure::project()`](../../solver/pressure.cu#L1606) |
| [`residual_storage`](../../solver/pressure.cuh#L49) — Lazily allocated FP32-pair workspace. It holds one partial per divergence block and one final result for the asynchronous host copy. | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1769) |
| [`graphs`](../../solver/pressure.cuh#L54) — Projection graph cache indexed by velocity surface identity and, for multiple projections, initial pressure parity. | [`Pressure::~Pressure()`](../../solver/pressure.cu#L1581) · [`Pressure::project()`](../../solver/pressure.cu#L1598) |
| [`solution_parity`](../../solver/pressure.cuh#L55) — Tracks logical pressure-buffer swaps between projections and steps. | [`Pressure::reset()`](../../solver/pressure.cu#L1585) · [`Pressure::project()`](../../solver/pressure.cu#L1620) |
| [`first_velocity`](../../solver/pressure.cuh#L56) — The first working velocity surface seen by `project`. Its identity distinguishes the two velocity-buffer cases in the graph cache. | [`Pressure::project()`](../../solver/pressure.cu#L1605) |
| [`captured_boundary_mask`](../../solver/pressure.cuh#L57) | [`Pressure::project()`](../../solver/pressure.cu#L1597) |
| [`captured_config`](../../solver/pressure.cuh#L58) | [`Pressure::project()`](../../solver/pressure.cu#L1597) |

## `DivergenceParameters`

Binds the velocity, expansion source, and outputs for the vertex-centered divergence stencil. [Declaration](../../solver/pressure.cu#L56)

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

| Member | Selected use sites |
| --- | --- |
| [`velocity_input`](../../solver/pressure.cu#L57) | [`divergence_fetch_and_encode()`](../../solver/pressure.cu#L130) · [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L134) · [`divergence()`](../../solver/pressure.cu#L227) |
| [`extra_divergence_input`](../../solver/pressure.cu#L58) | [`divergence_fetch_and_encode2()`](../../solver/pressure.cu#L135) |
| [`collision_input`](../../solver/pressure.cu#L59) | [`divergence()`](../../solver/pressure.cu#L231) |
| [`divergence_output`](../../solver/pressure.cu#L60) | [`divergence()`](../../solver/pressure.cu#L234) |
| [`pressure_output`](../../solver/pressure.cu#L61) | [`divergence()`](../../solver/pressure.cu#L235) |
| [`is_pre_divergence`](../../solver/pressure.cu#L62) — Projection constructs this with true. When false, the RHS write path also tests obstacle bit 0. | [`divergence()`](../../solver/pressure.cu#L230) |
| [`initialize_pressure`](../../solver/pressure.cu#L63) — Enables the RHS-based pressure seed on the projection path. | [`divergence()`](../../solver/pressure.cu#L235) |
| [`residual_partials`](../../solver/pressure.cu#L64) — Each diagnostic block writes a sum of squared divergence errors and their maximum absolute value. The error includes the expansion source. | [`divergence()`](../../solver/pressure.cu#L242) |

## `GradientParameters`

Binds vertex pressures and cell-centered velocities for the projection update. [Declaration](../../solver/pressure.cu#L66)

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

| Member | Selected use sites |
| --- | --- |
| [`velocity_input`](../../solver/pressure.cu#L67) | [`gradient()`](../../solver/pressure.cu#L317) |
| [`pressure_input`](../../solver/pressure.cu#L68) | [`gradient()`](../../solver/pressure.cu#L267) |
| [`collision_mask_input`](../../solver/pressure.cu#L69) | [`gradient()`](../../solver/pressure.cu#L315) |
| [`wg_collision_mask_8_input`](../../solver/pressure.cu#L70) | [`gradient()`](../../solver/pressure.cu#L313) |
| [`velocity_output`](../../solver/pressure.cu#L71) | [`gradient()`](../../solver/pressure.cu#L362) |
| [`size`](../../solver/pressure.cu#L72) | [`gradient()`](../../solver/pressure.cu#L331) |

## `RestrictParameters`

Transfers a fine residual into a coarse right-hand side and initial correction. [Declaration](../../solver/pressure.cu#L74)

```cpp
struct RestrictParameters {
    Field<Format::half1> r_input;
    Field<Format::half1> b_output;
    Field<Format::half1> x_output;
};
```

| Member | Selected use sites |
| --- | --- |
| [`r_input`](../../solver/pressure.cu#L75) | [`restrict()`](../../solver/pressure.cu#L380) |
| [`b_output`](../../solver/pressure.cu#L76) | [`restrict()`](../../solver/pressure.cu#L469) |
| [`x_output`](../../solver/pressure.cu#L77) | [`restrict()`](../../solver/pressure.cu#L470) |

## `ProlongateParameters`

Adds a coarse error correction to the finer pressure estimate. [Declaration](../../solver/pressure.cu#L79)

```cpp
struct ProlongateParameters {
    Field<Format::half1> e_input;
    Field<Format::half1> x_input;
    Field<Format::half1> x_output;
    int3 size;
    unsigned int bbox_collision_mask;
};
```

| Member | Selected use sites |
| --- | --- |
| [`e_input`](../../solver/pressure.cu#L80) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L492) |
| [`x_input`](../../solver/pressure.cu#L81) | [`prolongate()`](../../solver/pressure.cu#L556) |
| [`x_output`](../../solver/pressure.cu#L82) | [`prolongate()`](../../solver/pressure.cu#L557) |
| [`size`](../../solver/pressure.cu#L83) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L486) |
| [`bbox_collision_mask`](../../solver/pressure.cu#L84) | [`prolongate_fetch_and_encode()`](../../solver/pressure.cu#L484) |

## `CornerSorParameters`

Binds one level's pressure, right-hand side, occupancy, and relaxation controls. [Declaration](../../solver/pressure.cu#L87)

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

| Member | Selected use sites |
| --- | --- |
| [`is_top_level`](../../solver/pressure.cu#L88) | [`has_collisions()`](../../solver/pressure.cu#L798) |
| [`x_input`](../../solver/pressure.cu#L89) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L580) · [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L598) |
| [`b_input`](../../solver/pressure.cu#L90) | [`corner_sor_process1()`](../../solver/pressure.cu#L610) · [`corner_sor_process2()`](../../solver/pressure.cu#L673) · [`corner_sor_process3()`](../../solver/pressure.cu#L730) · [`corner_sor_process4()`](../../solver/pressure.cu#L768) |
| [`o_input`](../../solver/pressure.cu#L91) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L581) |
| [`wg_collision_mask_16_input`](../../solver/pressure.cu#L92) | [`has_collisions()`](../../solver/pressure.cu#L798) |
| [`x_output`](../../solver/pressure.cu#L93) | [`corner_sor_process1()`](../../solver/pressure.cu#L667) · [`corner_sor_process2()`](../../solver/pressure.cu#L725) · [`corner_sor_process3()`](../../solver/pressure.cu#L762) · [`corner_sor_process4()`](../../solver/pressure.cu#L795) |
| [`size`](../../solver/pressure.cu#L94) | [`corner_sor_fetch_and_encode()`](../../solver/pressure.cu#L573) · [`corner_sor_fetch_and_encode2()`](../../solver/pressure.cu#L591) · [`corner_sor_process1()`](../../solver/pressure.cu#L661) · [`corner_sor_process2()`](../../solver/pressure.cu#L724) · [`corner_sor_process3()`](../../solver/pressure.cu#L757) · [`corner_sor_process4()`](../../solver/pressure.cu#L794) |
| [`omega`](../../solver/pressure.cu#L95) — Blends the current pressure with the local corner-stencil solution. | [`corner_sor_process1()`](../../solver/pressure.cu#L660) · [`corner_sor_process2()`](../../solver/pressure.cu#L723) · [`corner_sor_process3()`](../../solver/pressure.cu#L756) · [`corner_sor_process4()`](../../solver/pressure.cu#L793) |
| [`wid_lower`](../../solver/pressure.cu#L96) | [`has_collisions()`](../../solver/pressure.cu#L799) |
| [`wid_upper`](../../solver/pressure.cu#L97) | [`has_collisions()`](../../solver/pressure.cu#L799) |

## `CornerResidualParameters`

Binds a level's stencil inputs and the field that receives its residual. [Declaration](../../solver/pressure.cu#L100)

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

| Member | Selected use sites |
| --- | --- |
| [`is_top_level`](../../solver/pressure.cu#L101) | [`has_collisions()`](../../solver/pressure.cu#L798) |
| [`x_input`](../../solver/pressure.cu#L102) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1025) · [`corner_residual_fetch_and_encode2()`](../../solver/pressure.cu#L1032) |
| [`b_input`](../../solver/pressure.cu#L103) | [`corner_residual()`](../../solver/pressure.cu#L1089) |
| [`o_input`](../../solver/pressure.cu#L104) | [`corner_residual_fetch_and_encode()`](../../solver/pressure.cu#L1026) |
| [`wg_collision_mask_16_input`](../../solver/pressure.cu#L105) | [`has_collisions()`](../../solver/pressure.cu#L798) |
| [`x_output`](../../solver/pressure.cu#L106) | [`corner_residual()`](../../solver/pressure.cu#L1160) |
| [`size`](../../solver/pressure.cu#L107) | [`corner_residual()`](../../solver/pressure.cu#L1122) |
| [`wid_lower`](../../solver/pressure.cu#L108) | [`has_collisions()`](../../solver/pressure.cu#L799) |
| [`wid_upper`](../../solver/pressure.cu#L109) | [`has_collisions()`](../../solver/pressure.cu#L799) |

## `VertexCorrectionParameters`

Binds the final wider vertex-stencil pass. [Declaration](../../solver/pressure.cu#L112)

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

| Member | Selected use sites |
| --- | --- |
| [`is_top_level`](../../solver/pressure.cu#L113) | [`has_collisions()`](../../solver/pressure.cu#L798) |
| [`x_input`](../../solver/pressure.cu#L114) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1263) · [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1271) |
| [`b_input`](../../solver/pressure.cu#L115) | [`vertex_correction()`](../../solver/pressure.cu#L1370) |
| [`o_input`](../../solver/pressure.cu#L116) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1264) |
| [`wg_collision_mask_16_input`](../../solver/pressure.cu#L117) | [`has_collisions()`](../../solver/pressure.cu#L798) |
| [`x_output`](../../solver/pressure.cu#L118) | [`vertex_correction()`](../../solver/pressure.cu#L1413) |
| [`size`](../../solver/pressure.cu#L119) | [`vertex_correction_fetch_and_encode()`](../../solver/pressure.cu#L1262) · [`vertex_correction_fetch_and_encode2()`](../../solver/pressure.cu#L1270) |
| [`wid_lower`](../../solver/pressure.cu#L120) | [`has_collisions()`](../../solver/pressure.cu#L799) |
| [`wid_upper`](../../solver/pressure.cu#L121) | [`has_collisions()`](../../solver/pressure.cu#L799) |

## `ResidualReduction`

Associative reduction operator used both within projection diagnostic blocks and across the resulting partials. It adds the first components and takes the larger second component. [Declaration](../../solver/pressure.cu#L146)

```cpp
struct ResidualReduction {
    __device__ float2 operator()(float2 left, float2 right) const { return make_float2(left.x + right.x, fmaxf(left.y, right.y)); }
};
```

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `hourglass_filter()`

[pressure.cu:19](../../solver/pressure.cu#L19)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1635](../../solver/pressure.cu#L1635) | Launch | 1 |

Local functions include [`fetch`](../../solver/pressure.cu#L38).

### `divergence_fetch_and_encode()`

[pressure.cu:129](../../solver/pressure.cu#L129)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:170](../../solver/pressure.cu#L170) | Call | 7 |

### `divergence_fetch_and_encode2()`

[pressure.cu:133](../../solver/pressure.cu#L133)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:160](../../solver/pressure.cu#L160) | Call | 8 |

### `divergence_decode()`

[pressure.cu:138](../../solver/pressure.cu#L138)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:203](../../solver/pressure.cu#L203) | Call | 7 |

### `divergence_decode4()`

[pressure.cu:142](../../solver/pressure.cu#L142)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:202](../../solver/pressure.cu#L202) | Call | 1 |

### `ResidualReduction::operator()`

[pressure.cu:147](../../solver/pressure.cu#L147)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:227](../../solver/pressure.cu#L227) | Call | 1 |
| [`divergence()`](../../solver/pressure.cu#L150) | [solver/pressure.cu:241](../../solver/pressure.cu#L241) | Reduction operator | 1 |
| [`finalize_residual()`](../../solver/pressure.cu#L245) | [solver/pressure.cu:249](../../solver/pressure.cu#L249) | Call | 1 |
| [`finalize_residual()`](../../solver/pressure.cu#L245) | [solver/pressure.cu:250](../../solver/pressure.cu#L250) | Reduction operator | 1 |

### `divergence()`

[pressure.cu:150](../../solver/pressure.cu#L150)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1662](../../solver/pressure.cu#L1662) | Launch | 1 |
| [`Pressure::measure_residual()`](../../solver/pressure.cu#L1764) | [solver/pressure.cu:1772](../../solver/pressure.cu#L1772) | Launch | 1 |

### `finalize_residual()`

[pressure.cu:245](../../solver/pressure.cu#L245)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::measure_residual()`](../../solver/pressure.cu#L1764) | [solver/pressure.cu:1773](../../solver/pressure.cu#L1773) | Launch | 1 |

### `gradient()`

[pressure.cu:258](../../solver/pressure.cu#L258)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1748](../../solver/pressure.cu#L1748) | Launch | 1 |

### `restrict()`

[pressure.cu:371](../../solver/pressure.cu#L371)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1682](../../solver/pressure.cu#L1682) | Launch | 2 |

### `prolongate_fetch_and_encode()`

[pressure.cu:478](../../solver/pressure.cu#L478)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`prolongate()`](../../solver/pressure.cu#L494) | [solver/pressure.cu:503](../../solver/pressure.cu#L503) | Call | 8 |

### `prolongate()`

[pressure.cu:494](../../solver/pressure.cu#L494)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1717](../../solver/pressure.cu#L1717) | Launch | 2 |

### `corner_sor_fetch_and_encode()`

[pressure.cu:567](../../solver/pressure.cu#L567)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:815](../../solver/pressure.cu#L815) | Call | 25 |

### `corner_sor_decode()`

[pressure.cu:584](../../solver/pressure.cu#L584)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:611](../../solver/pressure.cu#L611) | Call | 10 |
| [`corner_sor_process2()`](../../solver/pressure.cu#L671) | [solver/pressure.cu:674](../../solver/pressure.cu#L674) | Call | 15 |

### `corner_sor_fetch_and_encode2()`

[pressure.cu:586](../../solver/pressure.cu#L586)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:916](../../solver/pressure.cu#L916) | Call | 25 |

### `corner_sor_decode2()`

[pressure.cu:601](../../solver/pressure.cu#L601)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor_process3()`](../../solver/pressure.cu#L728) | [solver/pressure.cu:731](../../solver/pressure.cu#L731) | Call | 10 |
| [`corner_sor_process4()`](../../solver/pressure.cu#L766) | [solver/pressure.cu:769](../../solver/pressure.cu#L769) | Call | 9 |

### `corner_sor_weight()`

[pressure.cu:602](../../solver/pressure.cu#L602)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor_process1()`](../../solver/pressure.cu#L608) | [solver/pressure.cu:619](../../solver/pressure.cu#L619) | Call | 6 |

### `corner_sor_process1()`

[pressure.cu:608](../../solver/pressure.cu#L608)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:866](../../solver/pressure.cu#L866) | Call | 17 |

### `corner_sor_process2()`

[pressure.cu:671](../../solver/pressure.cu#L671)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:909](../../solver/pressure.cu#L909) | Call | 4 |

### `corner_sor_process3()`

[pressure.cu:728](../../solver/pressure.cu#L728)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:967](../../solver/pressure.cu#L967) | Call | 17 |

### `corner_sor_process4()`

[pressure.cu:766](../../solver/pressure.cu#L766)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:1010](../../solver/pressure.cu#L1010) | Call | 4 |

### `has_collisions()`

[pressure.cu:797](../../solver/pressure.cu#L797)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_sor()`](../../solver/pressure.cu#L802) | [solver/pressure.cu:813](../../solver/pressure.cu#L813) | Call | 1 |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1047](../../solver/pressure.cu#L1047) | Call | 1 |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1285](../../solver/pressure.cu#L1285) | Call | 1 |

### `corner_sor()`

[pressure.cu:802](../../solver/pressure.cu#L802)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1654](../../solver/pressure.cu#L1654) | Launch | 1 |

### `corner_residual_fetch_and_encode()`

[pressure.cu:1024](../../solver/pressure.cu#L1024)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1048](../../solver/pressure.cu#L1048) | Call | 18 |

### `corner_residual_decode()`

[pressure.cu:1029](../../solver/pressure.cu#L1029)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1090](../../solver/pressure.cu#L1090) | Call | 15 |

### `corner_residual_fetch_and_encode2()`

[pressure.cu:1031](../../solver/pressure.cu#L1031)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1163](../../solver/pressure.cu#L1163) | Call | 18 |

### `corner_residual_decode2()`

[pressure.cu:1035](../../solver/pressure.cu#L1035)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`corner_residual()`](../../solver/pressure.cu#L1037) | [solver/pressure.cu:1205](../../solver/pressure.cu#L1205) | Call | 9 |

### `corner_residual()`

[pressure.cu:1037](../../solver/pressure.cu#L1037)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1681](../../solver/pressure.cu#L1681) | Launch | 2 |

### `vertex_correction_fetch_and_encode()`

[pressure.cu:1261](../../solver/pressure.cu#L1261)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1286](../../solver/pressure.cu#L1286) | Call | 18 |

### `vertex_correction_decode()`

[pressure.cu:1267](../../solver/pressure.cu#L1267)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1324](../../solver/pressure.cu#L1324) | Call | 27 |

### `vertex_correction_fetch_and_encode2()`

[pressure.cu:1269](../../solver/pressure.cu#L1269)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1445](../../solver/pressure.cu#L1445) | Call | 18 |

### `vertex_correction_decode2()`

[pressure.cu:1274](../../solver/pressure.cu#L1274)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`vertex_correction()`](../../solver/pressure.cu#L1276) | [solver/pressure.cu:1483](../../solver/pressure.cu#L1483) | Call | 27 |

### `vertex_correction()`

[pressure.cu:1276](../../solver/pressure.cu#L1276)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1737](../../solver/pressure.cu#L1737) | Launch | 1 |

### `copy_pressure()`

[pressure.cu:1555](../../solver/pressure.cu#L1555)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1671](../../solver/pressure.cu#L1671) | Launch | 5 |

### `accumulate_pressure()`

[pressure.cu:1560](../../solver/pressure.cu#L1560)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1750](../../solver/pressure.cu#L1750) | Launch | 1 |

### `Pressure::Pressure()`

[pressure.cu:1571](../../solver/pressure.cu#L1571)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::Solver()`](../../solver/solver.cu#L9) | [solver/solver.cu:17](../../solver/solver.cu#L17) | Call | 1 |

### `Pressure::~Pressure()`

[pressure.cu:1580](../../solver/pressure.cu#L1580)

Destroys each instantiated projection graph.

### `Pressure::reset()`

[pressure.cu:1584](../../solver/pressure.cu#L1584)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::reset()`](../../solver/solver.cu#L21) | [solver/solver.cu:25](../../solver/solver.cu#L25) | Call | 1 |

### `Pressure::project()`

[pressure.cu:1591](../../solver/pressure.cu#L1591)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:81](../../solver/solver.cu#L81) | Call | 1 |

Local functions include [`bounds`](../../solver/pressure.cu#L1646), [`relax`](../../solver/pressure.cu#L1651).

### `Pressure::measure_residual()`

[pressure.cu:1764](../../solver/pressure.cu#L1764)

Explicit stream-ordered diagnostic returning RMS and maximum absolute divergence error. See [Residual measurement](#residual-measurement).
