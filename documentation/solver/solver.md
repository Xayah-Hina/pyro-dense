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
    float voxel_size{};
    unsigned int boundary_mask{};

    // ============================================================================
    // Solver Stage Settings
    // ============================================================================
    AdvectionConfig advection{};
    SourceConfig source{};
    DiffusionConfig diffusion{};
    VorticityConfig vorticity{};
    PressureConfig pressure{};
};
```

### `timestep`

Simulation timestep in seconds. At the start of each step, the solver converts it to a single-precision frequency. The clock advances by the reciprocal of that frequency, and diffusion, collisions, and particles share the same frequency. Advection and source injection receive the timestep in seconds.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:527](../../app/simulation/volume_process.cu#L527) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/simulation.cu:147](../../app/simulation/simulation.cu#L147) | [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L145) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

Linear resolution multiplier for the optional scalar grid.

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:65](../../app/headless/headless.cpp#L65) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/simulation.cu:148](../../app/simulation/simulation.cu#L148) | [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L145) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `fast_upscaler`

Uses display-time reconstruction from base scalars when enabled.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:537](../../app/simulation/volume_process.cu#L537) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `voxel_size`

World-space size of a base-grid voxel.

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/simulation.cu:149](../../app/simulation/simulation.cu#L149) | [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L145) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `boundary_mask`

Closed domain faces in the order Z−, Z+, X−, X+, Y−, Y+.

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:80](../../solver/solver.cu#L80) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `advection`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:51](../../solver/solver.cu#L51) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `source`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:71](../../solver/solver.cu#L71) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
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
};
```

### `device`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:10](../../solver/solver.cu#L10) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:38](../../app/headless/headless.cpp#L38) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `pool`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:501](../../app/simulation/volume_process.cu#L501) | [`VolumeProcess::VolumeProcess()`](../../app/simulation/volume_process.cu#L500) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:516](../../app/simulation/volume_process.cu#L516) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:11](../../solver/solver.cu#L11) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:47](../../app/render/volume_view.cpp#L47) | [`VolumeView::VolumeView()`](../../app/render/volume_view.cpp#L44) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `stream`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:501](../../app/simulation/volume_process.cu#L501) | [`VolumeProcess::VolumeProcess()`](../../app/simulation/volume_process.cu#L500) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:511](../../app/simulation/volume_process.cu#L511) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:12](../../solver/solver.cu#L12) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:20](../../solver/solver.cu#L20) | [`Solver::~Solver()`](../../solver/solver.cu#L20) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:49](../../solver/solver.cu#L49) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:47](../../app/render/volume_view.cpp#L47) | [`VolumeView::VolumeView()`](../../app/render/volume_view.cpp#L44) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:33](../../app/headless/headless.cpp#L33) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/simulation.cu:24](../../app/simulation/simulation.cu#L24) | [`Simulation::~Simulation()`](../../app/simulation/simulation.cu#L24) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/simulation.cu:204](../../app/simulation/simulation.cu#L204) | [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L178) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:527](../../app/simulation/volume_process.cu#L527) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [solver.cu:13](../../solver/solver.cu#L13) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:38](../../solver/solver.cu#L38) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×22 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:65](../../app/headless/headless.cpp#L65) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `frame`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:22](../../solver/solver.cu#L22) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:39](../../solver/solver.cu#L39) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:74](../../app/headless/headless.cpp#L74) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:56](../../app/render/volume_view.cpp#L56) | [`VolumeView::draw()`](../../app/render/volume_view.cpp#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `time`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:528](../../app/simulation/volume_process.cu#L528) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:23](../../solver/solver.cu#L23) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:40](../../solver/solver.cu#L40) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:74](../../app/headless/headless.cpp#L74) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:56](../../app/render/volume_view.cpp#L56) | [`VolumeView::draw()`](../../app/render/volume_view.cpp#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `grid`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:510](../../app/simulation/volume_process.cu#L510) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×15 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:47](../../app/render/volume_view.cpp#L47) | [`VolumeView::VolumeView()`](../../app/render/volume_view.cpp#L44) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:61](../../app/headless/headless.cpp#L61) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |

### `scene`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/simulation/volume_process.cu:526](../../app/simulation/volume_process.cu#L526) | [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L508) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:15](../../solver/solver.cu#L15) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:58](../../solver/solver.cu#L58) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:55](../../app/render/volume_view.cpp#L55) | [`VolumeView::draw()`](../../app/render/volume_view.cpp#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `particles`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:16](../../solver/solver.cu#L16) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:26](../../solver/solver.cu#L26) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:59](../../solver/solver.cu#L59) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/render/volume_view.cpp:54](../../app/render/volume_view.cpp#L54) | [`VolumeView::draw()`](../../app/render/volume_view.cpp#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `pressure`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:17](../../solver/solver.cu#L17) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:25](../../solver/solver.cu#L25) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [solver.cu:50](../../solver/solver.cu#L50) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [app/headless/headless.cpp:63](../../app/headless/headless.cpp#L63) | [`SimulateCommand::run()`](../../app/headless/headless.cpp#L30) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `diffusion`

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:27](../../solver/solver.cu#L27) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [solver.cu:60](../../solver/solver.cu#L60) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `vorticles`

Each enabled bank advances and injects velocity during the solver step. Its configuration and particle state belong to that bank. [Step order](../../solver/solver.cu#L30)

| Source | Usage | Access |
| --- | --- | --- |
| [solver.cu:30](../../solver/solver.cu#L30) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [solver.cu:69](../../solver/solver.cu#L69) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `Solver::~Solver()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `Solver::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| [solver.cu:18](../../solver/solver.cu#L18) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
