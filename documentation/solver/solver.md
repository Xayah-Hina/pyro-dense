# Solver

The `pyro_solver` static library owns the CUDA simulation. CMake declares the solver target for both Windows and Arch Linux. Its Windows branch adds the USD runtime sources to the editor and headless executables. [Build targets](../../CMakeLists.txt)

Construct `Solver(size, pressure_levels, settings)` with base-cell dimensions, a positive level count and the physical voxel size in `settings.voxel_size`. The constructor selects CUDA device 0, creates its pool and stream, allocates the grid and pressure hierarchy, and calls `reset()`. For the native API, populate the scene's host descriptors and upload them before stepping. The application performs that binding from a sampled USD scene. A reset rewinds the clock and clears simulation fields, pressure history, particle scheduling state, diffusion history and vorticle slots. The bound scene descriptors remain available for the next step. [Constructor and reset](../../solver/solver.cu#L9) · [Scene binding](../../app/simulation/simulation.cu#L81)

## One simulation step

| Order | Operation | Result |
| --- | --- | --- |
| 1 | Advance the clock | Increment `frame` and add `1.0 / fps` to `time`, where `fps` is the single-precision conversion of `1.0 / config.timestep`. |
| 2 | [Extrapolate scalars](collision.md) and [advect](advection.md) | Use the preceding obstacle mask to fill scalar scratch. Write advected velocity to `grid.next.velocity` and base scalars to `grid.state.scalars`. |
| 3 | [Apply sources](forces.md), [inject existing particles](particles.md) and [diffuse](diffusion.md) | Update velocity, scalars and source divergence. Diffusion swaps field handles after each three-axis pass. |
| 4 | Update [vorticles](vorticles.md), apply grid confinement, then inject vorticles | Enabled banks sample velocity before confinement and add their spin and push afterward. |
| 5 | Prepare current collisions and [project velocity](pressure.md) | Populate obstacle masks and moving-solid velocities, then correct `grid.next.velocity`. |
| 6 | Advance particles and swap velocity handles | Births and dynamics use the projected field. The completed step exposes velocity in `grid.state.velocity`. |

`advance<true>(stages)` records seven caller-supplied CUDA events, numbered 0–6, from just before extrapolation through the end of particle dynamics. The application's `Simulation::advance` uses the default specialization. GPU work is ordered on the solver stream. Host field readback waits for its copy, and the solver destructor synchronizes the stream. [Step implementation](../../solver/solver.cu#L31) · [Application stepping and readback](../../app/simulation/simulation.cu#L34)

[Grid storage](grid.md) · [Device access](grid_device.md) · [Scene descriptors](scene.md) · [Device queries](scene_device.md) · [Shape operations](shape.md) · [Math primitives](math.md)

## `Config`

Native grid and physics settings for one simulation. [Declaration](../../solver/solver.cuh#L17)

```cpp
struct Config {
    double timestep{1.0 / 60.0};
    int upscale{1};
    bool fast_upscaler{};
    float voxel_size{};
    unsigned int boundary_mask{};

    AdvectionConfig advection{};
    SourceConfig source{};
    DiffusionConfig diffusion{};
    VorticityConfig vorticity{};
    PressureConfig pressure{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`timestep`](../../solver/solver.cuh#L21) — Simulation timestep in seconds. At the start of each step, the solver converts it to a single-precision frequency. The clock advances by the reciprocal of that frequency, and diffusion, collisions, and particles share the same frequency. Advection and source injection receive the timestep in seconds. | [`Solver::advance()`](../../solver/solver.cu#L36) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L147) |
| [`upscale`](../../solver/solver.cuh#L22) — Linear resolution multiplier for the optional scalar grid. | [`Solver::advance()`](../../solver/solver.cu#L58) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L65) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L148) · [`Solver::Solver()`](../../solver/solver.cu#L14) |
| [`fast_upscaler`](../../solver/solver.cuh#L23) — Uses display-time reconstruction from base scalars when enabled. | [`Solver::advance()`](../../solver/solver.cu#L49) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L96) |
| [`voxel_size`](../../solver/solver.cuh#L24) — World-space length of a base voxel. Set this to a positive value before stepping. The native aggregate initializes it to zero. | [`Solver::advance()`](../../solver/solver.cu#L49) · [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L117) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L149) |
| [`boundary_mask`](../../solver/solver.cuh#L25) — Closed domain faces in the order Z−, Z+, X−, X+, Y−, Y+. | [`Solver::advance()`](../../solver/solver.cu#L78) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L153) |
| [`advection`](../../solver/solver.cuh#L30) | [`Solver::advance()`](../../solver/solver.cu#L49) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L154) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L373) |
| [`source`](../../solver/solver.cuh#L31) | [`Solver::advance()`](../../solver/solver.cu#L56) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L158) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L329) |
| [`diffusion`](../../solver/solver.cuh#L32) | [`Solver::advance()`](../../solver/solver.cu#L58) |
| [`vorticity`](../../solver/solver.cuh#L33) | [`Solver::advance()`](../../solver/solver.cu#L69) · [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L156) |
| [`pressure`](../../solver/solver.cuh#L34) | [`Solver::advance()`](../../solver/solver.cu#L48) |

## `Solver`

Owns the grid, scene, stage state, and the CUDA stream used for one simulation. [Declaration](../../solver/solver.cuh#L36)

```cpp
struct Solver {
    ::cuda::device_ref device;
    ::cuda::device_memory_pool pool;
    ::cuda::stream stream;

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

| Member | Selected use sites |
| --- | --- |
| [`device`](../../solver/solver.cuh#L40) | [`Solver::Solver()`](../../solver/solver.cu#L10) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L38) |
| [`pool`](../../solver/solver.cuh#L41) | [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L169) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L265) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L86) · [`Solver::Solver()`](../../solver/solver.cu#L11) |
| [`stream`](../../solver/solver.cuh#L42) | [`Solver::~Solver()`](../../solver/solver.cu#L20) · [`Solver::reset()`](../../solver/solver.cu#L24) · [`Solver::advance()`](../../solver/solver.cu#L47) · [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L169) · [`Simulation::Simulation()`](../../app/simulation/simulation.cu#L19) · [`Simulation::~Simulation()`](../../app/simulation/simulation.cu#L24) · [`Simulation::read_field()`](../../app/simulation/simulation.cu#L53) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L62) · [`Simulation::voxel_shape()`](../../app/simulation/simulation.cu#L204) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L265) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L85) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L33) · [`Solver::Solver()`](../../solver/solver.cu#L12) |
| [`config`](../../solver/solver.cuh#L47) | [`Solver::advance()`](../../solver/solver.cu#L36) · [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L117) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L329) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L373) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L96) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L65) · [`Solver::Solver()`](../../solver/solver.cu#L13) |
| [`frame`](../../solver/solver.cuh#L48) — Number of calls to `advance` since reset. | [`Solver::reset()`](../../solver/solver.cu#L22) · [`Solver::advance()`](../../solver/solver.cu#L37) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L74) |
| [`time`](../../solver/solver.cuh#L49) — Accumulated simulation time in seconds. | [`Solver::reset()`](../../solver/solver.cu#L23) · [`Solver::advance()`](../../solver/solver.cu#L38) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L74) |
| [`grid`](../../solver/solver.cuh#L51) | [`Solver::reset()`](../../solver/solver.cu#L24) · [`Solver::advance()`](../../solver/solver.cu#L48) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L84) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L61) · [`Solver::Solver()`](../../solver/solver.cu#L14) |
| [`scene`](../../solver/solver.cuh#L52) | [`Solver::advance()`](../../solver/solver.cu#L56) · [`Simulation::Simulation()`](../../app/simulation/simulation.cu#L19) · [`Simulation::bind_sample()`](../../app/simulation/simulation.cu#L82) · [`Simulation::append_union()`](../../app/simulation/simulation.cu#L242) · [`Simulation::bind_volume_emitters()`](../../app/simulation/simulation.cu#L322) · [`Simulation::bind_colliders()`](../../app/simulation/simulation.cu#L372) · [`Solver::Solver()`](../../solver/solver.cu#L15) |
| [`particles`](../../solver/solver.cuh#L53) | [`Solver::reset()`](../../solver/solver.cu#L26) · [`Solver::advance()`](../../solver/solver.cu#L57) · [`Simulation::read_particles()`](../../app/simulation/simulation.cu#L59) · [`Simulation::bind_particle_emitters()`](../../app/simulation/simulation.cu#L396) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L70) · [`Solver::Solver()`](../../solver/solver.cu#L16) |
| [`pressure`](../../solver/solver.cuh#L54) | [`Solver::reset()`](../../solver/solver.cu#L25) · [`Solver::advance()`](../../solver/solver.cu#L48) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L63) · [`Solver::Solver()`](../../solver/solver.cu#L17) |
| [`diffusion`](../../solver/solver.cuh#L55) | [`Solver::reset()`](../../solver/solver.cu#L27) · [`Solver::advance()`](../../solver/solver.cu#L58) |
| [`vorticles`](../../solver/solver.cuh#L56) — Enabled banks update before grid confinement and inject afterward. Each bank owns its configuration and slots. [Step order](../../solver/solver.cu#L67) | [`Solver::reset()`](../../solver/solver.cu#L28) · [`Solver::advance()`](../../solver/solver.cu#L67) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L265) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `Solver::Solver()`

[solver.cu:9](../../solver/solver.cu#L9)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Simulation::make_solver()`](../../app/simulation/simulation.cu#L145) | [app/simulation/simulation.cu:175](../../app/simulation/simulation.cu#L175) | Call | 1 |

### `Solver::~Solver()`

[solver.cu:20](../../solver/solver.cu#L20)

Waits for queued stream work before releasing the solver members.

### `Solver::reset()`

[solver.cu:21](../../solver/solver.cu#L21)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::Solver()`](../../solver/solver.cu#L9) | [solver/solver.cu:18](../../solver/solver.cu#L18) | Call | 1 |

### `Solver::advance()`

[solver.cu:31](../../solver/solver.cu#L31)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Simulation::advance()`](../../app/simulation/simulation.cu#L34) | [app/simulation/simulation.cu:36](../../app/simulation/simulation.cu#L36) | Call | 1 |
