# Solver

Owns the CUDA execution resources and orders the stages of one simulation step.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `Config`

Top-level simulation settings shared by the node runtime and solver.

```cpp
struct Config {
    // ============================================================================
    // Time Step and Domain Settings
    // ============================================================================
    double timestep{1.0 / 60.0};
    int upscale{1};
    bool fast_upscaler{};
    float voxel_size{.5f};
    unsigned int boundary_mask{};

    // ============================================================================
    // Solver Stage Settings
    // ============================================================================
    AdvectionConfig advection;
    SourceConfig source;
    DiffusionConfig diffusion;
    VorticityConfig vorticity;
    PressureConfig pressure;
    OutputConfig output;
};
```

### `timestep`

Simulation timestep in seconds.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:257](../../pyro/node/runtime.cu#L257) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:153](../../pyro/node/schema.cuh#L153) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../pyro/solver/solver.cu#L39) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |

### `upscale`

Linear resolution multiplier for the optional scalar grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:83](../../pyro/main.cu#L83) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:154](../../pyro/node/schema.cuh#L154) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:14](../../pyro/solver/solver.cu#L14) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:59](../../pyro/solver/solver.cu#L59) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fast_upscaler`

Uses display-time reconstruction from base scalars when enabled.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:155](../../pyro/node/schema.cuh#L155) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../pyro/solver/solver.cu#L50) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `voxel_size`

World-space size of a base-grid voxel.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:29](../../pyro/node/runtime.cu#L29) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:310](../../pyro/node/runtime.cu#L310) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../pyro/solver/solver.cu#L50) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `boundary_mask`

Closed domain faces in the order Z−, Z+, X−, X+, Y−, Y+.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:156](../../pyro/node/schema.cuh#L156) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:79](../../pyro/solver/solver.cu#L79) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `advection`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:217](../../pyro/node/runtime.cu#L217) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:167](../../pyro/node/runtime.cu#L167) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:157](../../pyro/node/schema.cuh#L157) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:50](../../pyro/solver/solver.cu#L50) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `source`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:297](../../pyro/node/runtime.cu#L297) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:164](../../pyro/node/schema.cuh#L164) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×35 |
| [solver.cu:57](../../pyro/solver/solver.cu#L57) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:220](../../pyro/node/schema.cuh#L220) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [solver.cu:59](../../pyro/solver/solver.cu#L59) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:199](../../pyro/node/schema.cuh#L199) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [solver.cu:70](../../pyro/solver/solver.cu#L70) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cuh:208](../../pyro/node/schema.cuh#L208) | [`SceneCompiler::bind_parameters()`](../../pyro/node/schema.cuh#L152) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 |
| [solver.cu:49](../../pyro/solver/solver.cu#L49) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `output`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:727](../../pyro/node/runtime.cu#L727) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:90](../../pyro/solver/solver.cu#L90) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Solver`

Owns the grid, scene, stage state, and the CUDA stream used for one simulation.

```cpp
struct Solver {
    // ============================================================================
    // CUDA Execution Resources
    // ============================================================================
    ::cuda::device_ref device;
    ::cuda::device_memory_pool pool;
    ::cuda::stream stream;

    // ============================================================================
    // Simulation Settings and State
    // ============================================================================
    Config config;
    int frame{};
    double time{};

    Grid grid;
    Scene scene;
    Particles particles;
    Pressure pressure;
    Diffusion diffusion;
    std::vector<Vorticles> vorticles;

    explicit Solver(int3 size, int pressure_levels = 4, const Config& settings = {});
    Solver(const Solver&)            = delete;
    Solver& operator=(const Solver&) = delete;
    ~Solver() noexcept;
    void reset();
    template <bool profiling = false>
    void advance(const cudaEvent_t* stages = nullptr);
    void synchronize();
};
```

### `device`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:49](../../pyro/main.cu#L49) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:41](../../pyro/node/runtime.cu#L41) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:127](../../pyro/node/runtime.cu#L127) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:10](../../pyro/solver/solver.cu#L10) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:553](../../pyro/node/runtime.cu#L553) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:11](../../pyro/solver/solver.cu#L11) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:60](../../editor/render/interop.cu#L60) | [`Interop::wait_for_render()`](../../editor/render/interop.cu#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:98](../../editor/render/interop.cu#L98) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:51](../../pyro/main.cu#L51) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:553](../../pyro/node/runtime.cu#L553) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [solver.cu:12](../../pyro/solver/solver.cu#L12) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:20](../../pyro/solver/solver.cu#L20) | [`Solver::~Solver()`](../../pyro/solver/solver.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:24](../../pyro/solver/solver.cu#L24) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:48](../../pyro/solver/solver.cu#L48) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |
| [solver.cu:97](../../pyro/solver/solver.cu#L97) | [`Solver::synchronize()`](../../pyro/solver/solver.cu#L97) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:83](../../pyro/main.cu#L83) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:217](../../pyro/node/runtime.cu#L217) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×27 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:13](../../pyro/solver/solver.cu#L13) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../pyro/solver/solver.cu#L39) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×28 |

### `frame`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/editor.cpp:405](../../editor/editor.cpp#L405) | [`Application::run_interactive()`](../../editor/editor.cpp#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/editor.cpp:513](../../editor/editor.cpp#L513) | [`Application::run_batch()`](../../editor/editor.cpp#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:66](../../editor/render/interop.cu#L66) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:87](../../pyro/main.cu#L87) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:324](../../pyro/node/runtime.cu#L324) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:177](../../pyro/node/runtime.cu#L177) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:22](../../pyro/solver/solver.cu#L22) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../pyro/solver/solver.cu#L38) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/editor.cpp:438](../../editor/editor.cpp#L438) | [`Application::run_interactive()`](../../editor/editor.cpp#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/editor.cpp:513](../../editor/editor.cpp#L513) | [`Application::run_batch()`](../../editor/editor.cpp#L476) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:65](../../editor/render/interop.cu#L65) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:87](../../pyro/main.cu#L87) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:332](../../pyro/node/runtime.cu#L332) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:108](../../pyro/node/runtime.cu#L108) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:23](../../pyro/solver/solver.cu#L23) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../pyro/solver/solver.cu#L39) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `grid`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:15](../../editor/render/interop.cu#L15) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:104](../../editor/render/interop.cu#L104) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:79](../../pyro/main.cu#L79) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:329](../../pyro/node/runtime.cu#L329) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:14](../../pyro/solver/solver.cu#L14) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:24](../../pyro/solver/solver.cu#L24) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:49](../../pyro/solver/solver.cu#L49) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `scene`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:64](../../editor/render/interop.cu#L64) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:67](../../pyro/node/runtime.cu#L67) | [`Runtime::apply()`](../../pyro/node/runtime.cu#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [solver.cu:15](../../pyro/solver/solver.cu#L15) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:57](../../pyro/solver/solver.cu#L57) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:627](../../pyro/node/runtime.cu#L627) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×27 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:100](../../pyro/node/runtime.cu#L100) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:16](../../pyro/solver/solver.cu#L16) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:26](../../pyro/solver/solver.cu#L26) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:58](../../pyro/solver/solver.cu#L58) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:81](../../pyro/main.cu#L81) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:17](../../pyro/solver/solver.cu#L17) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:25](../../pyro/solver/solver.cu#L25) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:49](../../pyro/solver/solver.cu#L49) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:27](../../pyro/solver/solver.cu#L27) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:59](../../pyro/solver/solver.cu#L59) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:548](../../pyro/node/runtime.cu#L548) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:30](../../pyro/solver/solver.cu#L30) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:68](../../pyro/solver/solver.cu#L68) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Solver::Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:35](../../pyro/node/runtime.cu#L35) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Solver::~Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `Solver::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| [solver.cu:18](../../pyro/solver/solver.cu#L18) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Solver::advance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:136](../../pyro/node/runtime.cu#L136) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `Solver::synchronize()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:47](../../editor/render/interop.cu#L47) | [`Interop::~Interop()`](../../editor/render/interop.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:44](../../pyro/main.cu#L44) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
