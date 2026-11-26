# Solver

The standalone `pyro_solver` library owns the CUDA execution resources and advances physical fields on Windows and Arch Linux. Construct a solver with a grid size, pressure level count, and configuration. Populate the native scene descriptors, call `scene.upload()`, then call `advance()`. Synchronize before reading the result on the host.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `Config`

Native grid and physics settings for one simulation.

```cpp
struct Config {
    // ============================================================================
    // Time Step and Domain Settings
    // ============================================================================
    double timestep{1.0 / 60.0};
    int upscale{1};
    bool fast_upscaler{};
    float voxel_size;
    unsigned int boundary_mask{};

    // ============================================================================
    // Solver Stage Settings
    // ============================================================================
    AdvectionConfig advection{};
    SourceConfig source{};
    DiffusionConfig diffusion{};
    VorticityConfig vorticity{};
    PressureConfig pressure{};

    explicit constexpr Config(float voxel_size)
        : voxel_size(voxel_size) {}
};
```

### `timestep`

Simulation timestep in seconds. At the start of each step, the solver converts it to a single-precision frequency. The clock advances by the reciprocal of that frequency, and diffusion, collisions, and particles share the same frequency. Advection and source injection receive the timestep in seconds.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:38](../../editor/runtime/scene_inputs.cu#L38) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:69](../../editor/runtime/shape_inputs.cu#L69) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:744](../../editor/runtime/volume_process.cu#L744) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:113](../../editor/graph/definitions/physics_bindings.hpp#L113) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `upscale`

Linear resolution multiplier for the optional scalar grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:114](../../editor/headless.cpp#L114) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:114](../../editor/graph/definitions/physics_bindings.hpp#L114) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fast_upscaler`

Uses display-time reconstruction from base scalars when enabled.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:754](../../editor/runtime/volume_process.cu#L754) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:115](../../editor/graph/definitions/physics_bindings.hpp#L115) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `voxel_size`

World-space size of a base-grid voxel.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:62](../../editor/runtime/scene_inputs.cu#L62) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `boundary_mask`

Closed domain faces in the order Z−, Z+, X−, X+, Y−, Y+.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:116](../../editor/graph/definitions/physics_bindings.hpp#L116) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:80](../../solver/solver.cu#L80) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `advection`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:143](../../editor/runtime/runtime.cu#L143) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:45](../../editor/runtime/scene_inputs.cu#L45) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:617](../../editor/runtime/volume_process.cu#L617) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:117](../../editor/graph/definitions/physics_bindings.hpp#L117) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `source`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:50](../../editor/runtime/scene_inputs.cu#L50) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:124](../../editor/graph/definitions/physics_bindings.hpp#L124) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×35 |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:180](../../editor/graph/definitions/physics_bindings.hpp#L180) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:159](../../editor/graph/definitions/physics_bindings.hpp#L159) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [solver.cu:71](../../solver/solver.cu#L71) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/graph/definitions/physics_bindings.hpp:168](../../editor/graph/definitions/physics_bindings.hpp#L168) | [`PhysicsBindings::bind_parameters()`](../../editor/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
    int frame;
    double time;

    Grid grid;
    Scene scene;
    Particles particles;
    Pressure pressure;
    Diffusion diffusion;
    std::vector<Vorticles> vorticles;

    explicit Solver(int3 size, int pressure_levels, const Config& settings);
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:78](../../editor/headless.cpp#L78) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:28](../../editor/runtime/runtime.cu#L28) | [`Runtime::Runtime()`](../../editor/runtime/runtime.cu#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:102](../../editor/runtime/runtime.cu#L102) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [solver.cu:10](../../solver/solver.cu#L10) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:33](../../editor/headless.cpp#L33) | [`Headless::render_frames()`](../../editor/headless.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:150](../../editor/runtime/runtime.cu#L150) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:110](../../editor/runtime/scene_inputs.cu#L110) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:609](../../editor/runtime/volume_process.cu#L609) | [`VolumeProcess::VolumeProcess()`](../../editor/runtime/volume_process.cu#L608) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:734](../../editor/runtime/volume_process.cu#L734) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/ui/workspace.cpp:43](../../editor/ui/workspace.cpp#L43) | [`Workspace::run()`](../../editor/ui/workspace.cpp#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:11](../../solver/solver.cu#L11) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:33](../../editor/headless.cpp#L33) | [`Headless::render_frames()`](../../editor/headless.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:80](../../editor/headless.cpp#L80) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:276](../../editor/runtime/particle_sources.cu#L276) | [`ParticleSources::upload_curves()`](../../editor/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:110](../../editor/runtime/runtime.cu#L110) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:110](../../editor/runtime/scene_inputs.cu#L110) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:609](../../editor/runtime/volume_process.cu#L609) | [`VolumeProcess::VolumeProcess()`](../../editor/runtime/volume_process.cu#L608) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:729](../../editor/runtime/volume_process.cu#L729) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/ui/workspace.cpp:43](../../editor/ui/workspace.cpp#L43) | [`Workspace::run()`](../../editor/ui/workspace.cpp#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:12](../../solver/solver.cu#L12) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:20](../../solver/solver.cu#L20) | [`Solver::~Solver()`](../../solver/solver.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:49](../../solver/solver.cu#L49) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |
| [solver.cu:97](../../solver/solver.cu#L97) | [`Solver::synchronize()`](../../solver/solver.cu#L97) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:114](../../editor/headless.cpp#L114) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:143](../../editor/runtime/runtime.cu#L143) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:37](../../editor/runtime/scene_inputs.cu#L37) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/shape_inputs.cu:69](../../editor/runtime/shape_inputs.cu#L69) | [`ShapeInputs::append_shape()`](../../editor/runtime/shape_inputs.cu#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:617](../../editor/runtime/volume_process.cu#L617) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:744](../../editor/runtime/volume_process.cu#L744) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:13](../../solver/solver.cu#L13) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `frame`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:58](../../editor/headless.cpp#L58) | [`Headless::render_frames()`](../../editor/headless.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:118](../../editor/headless.cpp#L118) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:295](../../editor/render/renderer.cpp#L295) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:153](../../editor/runtime/runtime.cu#L153) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:76](../../editor/runtime/scene_inputs.cu#L76) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/ui/workspace.cpp:267](../../editor/ui/workspace.cpp#L267) | [`Workspace::run()`](../../editor/ui/workspace.cpp#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:22](../../solver/solver.cu#L22) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../solver/solver.cu#L39) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:58](../../editor/headless.cpp#L58) | [`Headless::render_frames()`](../../editor/headless.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:118](../../editor/headless.cpp#L118) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:295](../../editor/render/renderer.cpp#L295) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:87](../../editor/runtime/runtime.cu#L87) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:84](../../editor/runtime/scene_inputs.cu#L84) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:745](../../editor/runtime/volume_process.cu#L745) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/ui/workspace.cpp:303](../../editor/ui/workspace.cpp#L303) | [`Workspace::run()`](../../editor/ui/workspace.cpp#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:23](../../solver/solver.cu#L23) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:40](../../solver/solver.cu#L40) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `grid`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:33](../../editor/headless.cpp#L33) | [`Headless::render_frames()`](../../editor/headless.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:110](../../editor/headless.cpp#L110) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:150](../../editor/runtime/runtime.cu#L150) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:81](../../editor/runtime/scene_inputs.cu#L81) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:728](../../editor/runtime/volume_process.cu#L728) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/ui/workspace.cpp:43](../../editor/ui/workspace.cpp#L43) | [`Workspace::run()`](../../editor/ui/workspace.cpp#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `scene`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:295](../../editor/render/renderer.cpp#L295) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:276](../../editor/runtime/particle_sources.cu#L276) | [`ParticleSources::upload_curves()`](../../editor/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:135](../../editor/runtime/runtime.cu#L135) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:184](../../editor/runtime/runtime.cu#L184) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:333](../../editor/runtime/scene_inputs.cu#L333) | [`SceneInputs::append_force()`](../../editor/runtime/scene_inputs.cu#L329) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:32](../../editor/runtime/scene_inputs.cu#L32) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/volume_process.cu:743](../../editor/runtime/volume_process.cu#L743) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:15](../../solver/solver.cu#L15) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/renderer.cpp:297](../../editor/render/renderer.cpp#L297) | [`Renderer::draw_frame()`](../../editor/render/renderer.cpp#L289) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:41](../../editor/runtime/particle_sources.cu#L41) | [`ParticleSources::append()`](../../editor/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:15](../../editor/runtime/particle_sources.cu#L15) | [`ParticleSources::prepare()`](../../editor/runtime/particle_sources.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/particle_sources.cu:287](../../editor/runtime/particle_sources.cu#L287) | [`ParticleSources::upload_curves()`](../../editor/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:461](../../editor/runtime/runtime.cu#L461) | [`Runtime::update_appearance()`](../../editor/runtime/runtime.cu#L183) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:234](../../editor/runtime/scene_inputs.cu#L234) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×11 |
| [solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:112](../../editor/headless.cpp#L112) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:150](../../editor/runtime/runtime.cu#L150) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:17](../../solver/solver.cu#L17) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:25](../../solver/solver.cu#L25) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:27](../../solver/solver.cu#L27) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:105](../../editor/runtime/scene_inputs.cu#L105) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:30](../../solver/solver.cu#L30) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:69](../../solver/solver.cu#L69) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Solver::Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:21](../../editor/runtime/runtime.cu#L21) | [`Runtime::Runtime()`](../../editor/runtime/runtime.cu#L15) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Solver::~Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `Solver::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| [solver.cu:18](../../solver/solver.cu#L18) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Solver::advance()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:115](../../editor/runtime/runtime.cu#L115) | [`Runtime::advance()`](../../editor/runtime/runtime.cu#L63) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `Solver::synchronize()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/headless.cpp:73](../../editor/headless.cpp#L73) | [`Headless::simulate_fields()`](../../editor/headless.cpp#L66) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/runtime.cu:45](../../editor/runtime/runtime.cu#L45) | [`Runtime::~Runtime()`](../../editor/runtime/runtime.cu#L45) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
