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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:45](../../headless/playback/playback.cu#L45) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:97](../../headless/playback/shape_inputs.cu#L97) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:626](../../headless/volume_process.cu#L626) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:113](../../headless/graph/definitions/physics_bindings.hpp#L113) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `upscale`

Linear resolution multiplier for the optional scalar grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:125](../../headless/main.cpp#L125) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:114](../../headless/graph/definitions/physics_bindings.hpp#L114) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fast_upscaler`

Uses display-time reconstruction from base scalars when enabled.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:636](../../headless/volume_process.cu#L636) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:115](../../headless/graph/definitions/physics_bindings.hpp#L115) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `voxel_size`

World-space size of a base-grid voxel.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:69](../../headless/playback/playback.cu#L69) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:51](../../headless/playback/playback.cu#L51) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:55](../../headless/session.cpp#L55) | [`Session::refresh()`](../../headless/session.cpp#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/graph/definitions/physics_bindings.hpp:117](../../headless/graph/definitions/physics_bindings.hpp#L117) | [`PhysicsBindings::bind_parameters()`](../../headless/graph/definitions/physics_bindings.hpp#L112) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `source`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:57](../../headless/playback/playback.cu#L57) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×6 |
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:89](../../headless/main.cpp#L89) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:154](../../headless/session.cpp#L154) | [`Session::initialize()`](../../headless/session.cpp#L199) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:181](../../headless/session.cpp#L181) | [`Session::Timing::start()`](../../headless/session.cpp#L177) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [solver.cu:10](../../solver/solver.cu#L10) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:26](../../headless/session.cpp#L26) | [`Session::Session()`](../../headless/session.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:88](../../headless/session.cpp#L88) | [`Session::refresh()`](../../headless/session.cpp#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:194](../../headless/session.cpp#L194) | [`Session::Timing::finish()`](../../headless/session.cpp#L191) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:95](../../headless/playback/playback.cu#L95) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:503](../../headless/volume_process.cu#L503) | [`VolumeProcess::VolumeProcess()`](../../headless/volume_process.cu#L502) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:615](../../headless/volume_process.cu#L615) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:11](../../solver/solver.cu#L11) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:26](../../headless/session.cpp#L26) | [`Session::Session()`](../../headless/session.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:88](../../headless/session.cpp#L88) | [`Session::refresh()`](../../headless/session.cpp#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:91](../../headless/main.cpp#L91) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:280](../../headless/playback/particle_sources.cu#L280) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:189](../../headless/session.cpp#L189) | [`Session::Timing::start()`](../../headless/session.cpp#L177) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:95](../../headless/playback/playback.cu#L95) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:503](../../headless/volume_process.cu#L503) | [`VolumeProcess::VolumeProcess()`](../../headless/volume_process.cu#L502) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:610](../../headless/volume_process.cu#L610) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:12](../../solver/solver.cu#L12) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:20](../../solver/solver.cu#L20) | [`Solver::~Solver()`](../../solver/solver.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:49](../../solver/solver.cu#L49) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |
| [solver.cu:97](../../solver/solver.cu#L97) | [`Solver::synchronize()`](../../solver/solver.cu#L97) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:125](../../headless/main.cpp#L125) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:44](../../headless/playback/playback.cu#L44) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/shape_inputs.cu:97](../../headless/playback/shape_inputs.cu#L97) | [`ShapeInputs::append_shape()`](../../headless/playback/shape_inputs.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:55](../../headless/session.cpp#L55) | [`Session::refresh()`](../../headless/session.cpp#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:626](../../headless/volume_process.cu#L626) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:13](../../solver/solver.cu#L13) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |

### `frame`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:140](../../headless/session.cpp#L140) | [`Session::advance()`](../../headless/session.cpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:129](../../headless/main.cpp#L129) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:174](../../headless/session.cpp#L174) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:197](../../headless/session.cpp#L197) | [`Session::Timing::finish()`](../../headless/session.cpp#L191) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:22](../../solver/solver.cu#L22) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../solver/solver.cu#L39) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:140](../../headless/session.cpp#L140) | [`Session::advance()`](../../headless/session.cpp#L93) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:129](../../headless/main.cpp#L129) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:174](../../headless/session.cpp#L174) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:112](../../headless/session.cpp#L112) | [`Session::advance()`](../../headless/session.cpp#L93) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:75](../../headless/playback/playback.cu#L75) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:627](../../headless/volume_process.cu#L627) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:23](../../solver/solver.cu#L23) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:40](../../solver/solver.cu#L40) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `grid`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:26](../../headless/session.cpp#L26) | [`Session::Session()`](../../headless/session.cpp#L15) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:88](../../headless/session.cpp#L88) | [`Session::refresh()`](../../headless/session.cpp#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:121](../../headless/main.cpp#L121) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:194](../../headless/session.cpp#L194) | [`Session::Timing::finish()`](../../headless/session.cpp#L191) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:243](../../headless/playback/playback.cu#L243) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:609](../../headless/volume_process.cu#L609) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |

### `scene`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:458](../../headless/session.cpp#L458) | [`Session::build_appearance()`](../../headless/session.cpp#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:304](../../headless/playback/playback.cu#L304) | [`Playback::commit_step()`](../../headless/playback/playback.cu#L275) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:173](../../headless/session.cpp#L173) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:280](../../headless/playback/particle_sources.cu#L280) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:37](../../headless/playback/playback.cu#L37) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/volume_process.cu:625](../../headless/volume_process.cu#L625) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:15](../../solver/solver.cu#L15) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:172](../../headless/session.cpp#L172) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:161](../../headless/playback/playback.cu#L161) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:156](../../headless/playback/playback.cu#L156) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/particle_sources.cu:291](../../headless/playback/particle_sources.cu#L291) | [`ParticleSources::upload_curves()`](../../headless/playback/particle_sources.cu#L264) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:228](../../headless/playback/playback.cu#L228) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×11 |
| [solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:123](../../headless/main.cpp#L123) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:194](../../headless/session.cpp#L194) | [`Session::Timing::finish()`](../../headless/session.cpp#L191) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/playback/playback.cu:95](../../headless/playback/playback.cu#L95) | [`Playback::apply_inputs()`](../../headless/playback/playback.cu#L36) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| [solver.cu:30](../../solver/solver.cu#L30) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:69](../../solver/solver.cu#L69) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Solver::Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:201](../../headless/session.cpp#L201) | [`Session::initialize()`](../../headless/session.cpp#L199) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:127](../../headless/session.cpp#L127) | [`Session::advance()`](../../headless/session.cpp#L93) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |

### `Solver::synchronize()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/main.cpp:84](../../headless/main.cpp#L84) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/session.cpp:31](../../headless/session.cpp#L31) | [`Session::~Session()`](../../headless/session.cpp#L29) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
