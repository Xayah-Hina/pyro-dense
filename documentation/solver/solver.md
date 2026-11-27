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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:38](../../headless/runtime/scene_inputs.cu#L38) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/shape_inputs.cu:69](../../headless/runtime/shape_inputs.cu#L69) | [`ShapeInputs::append_shape()`](../../headless/runtime/shape_inputs.cu#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:623](../../headless/runtime/volume_process.cu#L623) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:113](../../headless/graph/definitions/physics_bindings.hpp#L113) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `upscale`

Linear resolution multiplier for the optional scalar grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:214](../../headless/runtime/runtime.cu#L214) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:114](../../headless/graph/definitions/physics_bindings.hpp#L114) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fast_upscaler`

Uses display-time reconstruction from base scalars when enabled.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:633](../../headless/runtime/volume_process.cu#L633) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:115](../../headless/graph/definitions/physics_bindings.hpp#L115) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `voxel_size`

World-space size of a base-grid voxel.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:62](../../headless/runtime/scene_inputs.cu#L62) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `boundary_mask`

Closed domain faces in the order Z−, Z+, X−, X+, Y−, Y+.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:116](../../headless/graph/definitions/physics_bindings.hpp#L116) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:80](../../solver/solver.cu#L80) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `advection`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:144](../../headless/runtime/runtime.cu#L144) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:44](../../headless/runtime/scene_inputs.cu#L44) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:498](../../headless/runtime/volume_process.cu#L498) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:117](../../headless/graph/definitions/physics_bindings.hpp#L117) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `source`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:50](../../headless/runtime/scene_inputs.cu#L50) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:124](../../headless/graph/definitions/physics_bindings.hpp#L124) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×35 |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:180](../../headless/graph/definitions/physics_bindings.hpp#L180) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:159](../../headless/graph/definitions/physics_bindings.hpp#L159) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [solver.cu:71](../../solver/solver.cu#L71) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:168](../../headless/graph/definitions/physics_bindings.hpp#L168) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×12 |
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:89](../../headless/main.cpp#L89) | [`SimulateCommand::run()`](../../headless/main.cpp#L76) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:30](../../headless/runtime/runtime.cu#L30) | [`Runtime::Runtime()`](../../headless/runtime/runtime.cu#L16) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:103](../../headless/runtime/runtime.cu#L103) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [solver.cu:10](../../solver/solver.cu#L10) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:19](../../headless/session.cpp#L19) | [`Session::Session()`](../../headless/session.cpp#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:53](../../headless/session.cpp#L53) | [`Session::refresh()`](../../headless/session.cpp#L25) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:151](../../headless/runtime/runtime.cu#L151) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:116](../../headless/runtime/scene_inputs.cu#L116) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:493](../../headless/runtime/volume_process.cu#L493) | [`VolumeProcess::VolumeProcess()`](../../headless/runtime/volume_process.cu#L492) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:613](../../headless/runtime/volume_process.cu#L613) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:11](../../solver/solver.cu#L11) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:19](../../headless/session.cpp#L19) | [`Session::Session()`](../../headless/session.cpp#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:53](../../headless/session.cpp#L53) | [`Session::refresh()`](../../headless/session.cpp#L25) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:91](../../headless/main.cpp#L91) | [`SimulateCommand::run()`](../../headless/main.cpp#L76) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:276](../../headless/runtime/particle_sources.cu#L276) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:111](../../headless/runtime/runtime.cu#L111) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:116](../../headless/runtime/scene_inputs.cu#L116) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:493](../../headless/runtime/volume_process.cu#L493) | [`VolumeProcess::VolumeProcess()`](../../headless/runtime/volume_process.cu#L492) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:608](../../headless/runtime/volume_process.cu#L608) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:12](../../solver/solver.cu#L12) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:20](../../solver/solver.cu#L20) | [`Solver::~Solver()`](../../solver/solver.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:49](../../solver/solver.cu#L49) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |
| [solver.cu:97](../../solver/solver.cu#L97) | [`Solver::synchronize()`](../../solver/solver.cu#L97) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:214](../../headless/runtime/runtime.cu#L214) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:144](../../headless/runtime/runtime.cu#L144) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:37](../../headless/runtime/scene_inputs.cu#L37) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/shape_inputs.cu:69](../../headless/runtime/shape_inputs.cu#L69) | [`ShapeInputs::append_shape()`](../../headless/runtime/shape_inputs.cu#L66) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:498](../../headless/runtime/volume_process.cu#L498) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:623](../../headless/runtime/volume_process.cu#L623) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:13](../../solver/solver.cu#L13) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `frame`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:65](../../headless/session.cpp#L65) | [`Session::advance()`](../../headless/session.cpp#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:218](../../headless/runtime/runtime.cu#L218) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/renderer.cpp:296](../../headless/render/renderer.cpp#L296) | [`Renderer::draw_frame()`](../../headless/render/renderer.cpp#L290) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:154](../../headless/runtime/runtime.cu#L154) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:76](../../headless/runtime/scene_inputs.cu#L76) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:22](../../solver/solver.cu#L22) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../solver/solver.cu#L39) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:65](../../headless/session.cpp#L65) | [`Session::advance()`](../../headless/session.cpp#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:218](../../headless/runtime/runtime.cu#L218) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/renderer.cpp:296](../../headless/render/renderer.cpp#L296) | [`Renderer::draw_frame()`](../../headless/render/renderer.cpp#L290) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:88](../../headless/runtime/runtime.cu#L88) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:82](../../headless/runtime/scene_inputs.cu#L82) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:624](../../headless/runtime/volume_process.cu#L624) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:23](../../solver/solver.cu#L23) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:40](../../solver/solver.cu#L40) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `grid`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:19](../../headless/session.cpp#L19) | [`Session::Session()`](../../headless/session.cpp#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:53](../../headless/session.cpp#L53) | [`Session::refresh()`](../../headless/session.cpp#L25) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:210](../../headless/runtime/runtime.cu#L210) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:151](../../headless/runtime/runtime.cu#L151) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:81](../../headless/runtime/scene_inputs.cu#L81) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:607](../../headless/runtime/volume_process.cu#L607) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `scene`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/renderer.cpp:296](../../headless/render/renderer.cpp#L296) | [`Renderer::draw_frame()`](../../headless/render/renderer.cpp#L290) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:276](../../headless/runtime/particle_sources.cu#L276) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:136](../../headless/runtime/runtime.cu#L136) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:221](../../headless/runtime/runtime.cu#L221) | [`Runtime::update_appearance()`](../../headless/runtime/runtime.cu#L220) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:347](../../headless/runtime/scene_inputs.cu#L347) | [`SceneInputs::append_force()`](../../headless/runtime/scene_inputs.cu#L343) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:32](../../headless/runtime/scene_inputs.cu#L32) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:622](../../headless/runtime/volume_process.cu#L622) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:15](../../solver/solver.cu#L15) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/renderer.cpp:298](../../headless/render/renderer.cpp#L298) | [`Renderer::draw_frame()`](../../headless/render/renderer.cpp#L290) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:41](../../headless/runtime/particle_sources.cu#L41) | [`ParticleSources::append()`](../../headless/runtime/particle_sources.cu#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:15](../../headless/runtime/particle_sources.cu#L15) | [`ParticleSources::prepare()`](../../headless/runtime/particle_sources.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/particle_sources.cu:284](../../headless/runtime/particle_sources.cu#L284) | [`ParticleSources::upload_curves()`](../../headless/runtime/particle_sources.cu#L258) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:495](../../headless/runtime/runtime.cu#L495) | [`Runtime::update_appearance()`](../../headless/runtime/runtime.cu#L220) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:248](../../headless/runtime/scene_inputs.cu#L248) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×11 |
| [solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:212](../../headless/runtime/runtime.cu#L212) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:151](../../headless/runtime/runtime.cu#L151) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:17](../../solver/solver.cu#L17) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:25](../../solver/solver.cu#L25) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:27](../../solver/solver.cu#L27) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticles`

Each enabled bank advances and injects velocity during the solver step. Its configuration and particle state belong to that bank. [Step order](../../solver/solver.cu#L30)

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:116](../../headless/runtime/scene_inputs.cu#L116) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:30](../../solver/solver.cu#L30) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:69](../../solver/solver.cu#L69) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Solver::Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:23](../../headless/runtime/runtime.cu#L23) | [`Runtime::Runtime()`](../../headless/runtime/runtime.cu#L16) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:116](../../headless/runtime/runtime.cu#L116) | [`Runtime::advance()`](../../headless/runtime/runtime.cu#L65) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `Solver::synchronize()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:84](../../headless/main.cpp#L84) | [`SimulateCommand::run()`](../../headless/main.cpp#L76) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:209](../../headless/runtime/runtime.cu#L209) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L190) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:47](../../headless/runtime/runtime.cu#L47) | [`Runtime::~Runtime()`](../../headless/runtime/runtime.cu#L47) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
