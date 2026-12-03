# Grid

`Grid` owns the dense simulation allocations. Kernels receive small `Field` views by value. A view carries the handles and extent needed for access, while its parent storage controls the allocation's lifetime. [Allocation](../../solver/grid.cu#L96) · [Device reads and writes](grid_device.md)

| Field | Extent | Use during a step |
| --- | --- | --- |
| `state.velocity`, `next.velocity` | Base | Read the previous velocity, advect and project into the working velocity, then swap the handles. |
| `state.scalars`, `next.scalars` | Base | Simulation scalars and their alternate. Extrapolation writes the alternate before advection. Output processing also writes its display result there. |
| `upscaled_scalars[0]`, `[1]` | Base extent multiplied by `upscale` on every axis | Allocated when `upscale > 1`. Index 0 holds separately evolved scalars when enabled. Index 1 receives extrapolation and display output at different times. |
| `extra_divergence` | Base | FP16 source contribution to the pressure right-hand side. |
| `velocity_coarse`, `vorticity_coarse` | Base extent divided by four, rounded up per axis | Reduced velocity and its curl for large-scale confinement. |
| `collision_groups`, `collision_tiles` | Base extent divided by 8 and 16 respectively, rounded up | A word flag for each 8-cell group and a packed mask of eight groups for each 16-cell tile. |

`Grid::reset` clears the base fields, both coarse fields, collision masks, expansion and any allocated upscaled fields. Pressure-level storage has its own reset, which initializes the fluid-corner masks to 255. [Grid reset](../../solver/grid.cu#L126) · [Pressure reset](../../solver/pressure.cu#L1584) · [Display dispatch](../../app/simulation/volume_process.cu#L95)

## `Format`

Storage kinds select the representation and the matching device operation. [Declaration](../../solver/grid.cuh#L18)

| Format | Storage |
| --- | --- |
| `half4` | Four FP16 channels in a CUDA array |
| `half1` | One FP16 channel in a CUDA array |
| `byte_uint` | One unsigned byte in a CUDA array |
| `word_uint` | One unsigned 32-bit word in a linear buffer |
| `float1` | One FP32 channel in a CUDA array |
| `float4` | Four FP32 channels in a CUDA array |

## `Field`

A non-owning typed view of a CUDA array. [Declaration](../../solver/grid.cuh#L20)

```cpp
template <Format storage_format>
struct Field {
    static constexpr Format format = storage_format;
    cudaTextureObject_t point{};
    cudaTextureObject_t linear{};
    cudaSurfaceObject_t surface{};
    int3 size{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`format`](../../solver/grid.cuh#L21) — Compile-time storage tag attached to the view. | — |
| [`point`](../../solver/grid.cuh#L22) — Point texture object used for discrete reads in texel coordinates. | [`load()`](../../solver/grid_device.cuh#L13) · [`load_uint()`](../../solver/grid_device.cuh#L25) |
| [`linear`](../../solver/grid.cuh#L23) — Linear texture object used for normalized samples. | [`sample_linear()`](../../solver/grid_device.cuh#L29) · [`sample_curve()`](../../solver/grid_device.cuh#L32) · [`Particles::advance()`](../../solver/particles.cu#L1657) |
| [`surface`](../../solver/grid.cuh#L24) — Surface object used for voxel stores. | [`store()`](../../solver/grid_device.cuh#L41) · [`store()`](../../solver/grid_device.cuh#L55) · [`Pressure::project()`](../../solver/pressure.cu#L1605) |
| [`size`](../../solver/grid.cuh#L25) — Field extent in texels. | [`Advection::apply()`](../../solver/advection.cu#L1031) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L381) · [`vorticity_confinement()`](../../solver/forces.cu#L147) · [`inject()`](../../solver/forces.cu#L408) · [`Forces::apply_sources()`](../../solver/forces.cu#L653) · [`Forces::apply_vorticity()`](../../solver/forces.cu#L664) · [`clear_values()`](../../solver/grid.cu#L75) · [`clear_field()`](../../solver/grid.cu#L81) · [`clear_field()`](../../solver/grid.cu#L86) · [`load_clamped()`](../../solver/grid_device.cuh#L18) · [`sample_offset()`](../../solver/grid_device.cuh#L35) · [`spawn_particles_kernel()`](../../solver/particles.cu#L764) · [`ParticleDynamicsParameters::move_particle()`](../../solver/particles.cu#L968) · [`update_particles_kernel()`](../../solver/particles.cu#L1094) · [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1418) · [`Particles::upload_gradients()`](../../solver/particles.cu#L1507) · [`hourglass_filter()`](../../solver/pressure.cu#L30) · [`divergence()`](../../solver/pressure.cu#L227) · [`copy_pressure()`](../../solver/pressure.cu#L1557) · [`accumulate_pressure()`](../../solver/pressure.cu#L1562) · [`Pressure::project()`](../../solver/pressure.cu#L1685) · [`CurveTable::upload()`](../../solver/scene.cu#L19) · [`sample_shape_particles_kernel()`](../../solver/scene.cu#L82) · [`update_vorticles()`](../../solver/vorticles.cu#L64) · [`Vorticles::inject()`](../../solver/vorticles.cu#L349) · [`bake_distance()`](../../app/simulation/mesh_volume.cu#L54) |

## `Field<Format::word_uint>`

A non-owning view of a linear unsigned-word grid. Its X coordinate is contiguous. [Declaration](../../solver/grid.cuh#L28)

```cpp
template <>
struct Field<Format::word_uint> {
    static constexpr Format format = Format::word_uint;
    unsigned int* words{};
    int3 size{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`format`](../../solver/grid.cuh#L29) | — |
| [`words`](../../solver/grid.cuh#L30) — Pointer to linear, X-major word storage. | [`image_atomic_or()`](../../solver/grid_device.cuh#L57) · [`load_uint()`](../../solver/grid_device.cuh#L24) · [`store()`](../../solver/grid_device.cuh#L54) |
| [`size`](../../solver/grid.cuh#L31) — Logical extent of the linear word grid. | [`workgroup_collision()`](../../solver/collision.cu#L114) · [`Collision::prepare()`](../../solver/collision.cu#L412) · [`image_atomic_or()`](../../solver/grid_device.cuh#L57) · [`load_uint()`](../../solver/grid_device.cuh#L23) · [`store()`](../../solver/grid_device.cuh#L53) · [`clear_values()`](../../solver/grid.cu#L75) · [`clear_field()`](../../solver/grid.cu#L81) · [`clear_field()`](../../solver/grid.cu#L86) |

## `FieldStorage`

Owns a CUDA array and its texture and surface objects. [Declaration](../../solver/grid.cuh#L37)

```cpp
struct FieldStorage {
    cudaArray_t array{};
    cudaTextureObject_t point{};
    cudaTextureObject_t linear{};
    cudaSurfaceObject_t surface{};
    FieldStorage() = default;
    FieldStorage(int3 size, Format format, bool border, bool layered = false);
    FieldStorage(const FieldStorage&)            = delete;
    FieldStorage& operator=(const FieldStorage&) = delete;
    FieldStorage(FieldStorage&& other) noexcept;
    FieldStorage& operator=(FieldStorage&& other) noexcept;
    ~FieldStorage() noexcept;
};
```

| Member | Selected use sites |
| --- | --- |
| [`array`](../../solver/grid.cuh#L38) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L65) · [`Particles::upload_gradients()`](../../solver/particles.cu#L1513) · [`Pressure::project()`](../../solver/pressure.cu#L1606) · [`CurveTable::upload()`](../../solver/scene.cu#L31) · [`FieldStorage::operator=`](../../solver/grid.cu#L55) |
| [`point`](../../solver/grid.cuh#L39) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L62) · [`create_field()`](../../solver/grid.cuh#L53) · [`FieldStorage::operator=`](../../solver/grid.cu#L56) |
| [`linear`](../../solver/grid.cuh#L40) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L63) · [`create_field()`](../../solver/grid.cuh#L53) · [`FieldStorage::operator=`](../../solver/grid.cu#L57) |
| [`surface`](../../solver/grid.cuh#L41) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L64) · [`create_field()`](../../solver/grid.cuh#L53) · [`FieldStorage::operator=`](../../solver/grid.cu#L58) |

## `Fields`

Pairs the base-resolution velocity and scalar views. [Declaration](../../solver/grid.cuh#L64)

```cpp
struct Fields {
    Field<Format::half4> velocity;
    Field<Format::half4> scalars;
};
```

| Member | Selected use sites |
| --- | --- |
| [`velocity`](../../solver/grid.cuh#L65) | [`Advection::apply()`](../../solver/advection.cu#L982) · [`Collision::prepare()`](../../solver/collision.cu#L420) · [`Diffusion::apply()`](../../solver/diffusion.cu#L169) · [`Forces::apply_sources()`](../../solver/forces.cu#L633) · [`Forces::apply_vorticity()`](../../solver/forces.cu#L664) · [`Grid::Grid()`](../../solver/grid.cu#L106) · [`Grid::reset()`](../../solver/grid.cu#L127) · [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1418) · [`Particles::inject_volume()`](../../solver/particles.cu#L1546) · [`Particles::advance()`](../../solver/particles.cu#L1655) · [`Pressure::project()`](../../solver/pressure.cu#L1605) · [`Pressure::measure_residual()`](../../solver/pressure.cu#L1771) · [`Solver::advance()`](../../solver/solver.cu#L68) |
| [`scalars`](../../solver/grid.cuh#L66) | [`Advection::apply()`](../../solver/advection.cu#L983) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L373) · [`Diffusion::apply()`](../../solver/diffusion.cu#L169) · [`Forces::apply_sources()`](../../solver/forces.cu#L634) · [`Forces::apply_vorticity()`](../../solver/forces.cu#L667) · [`Grid::Grid()`](../../solver/grid.cu#L107) · [`Grid::reset()`](../../solver/grid.cu#L127) · [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1469) · [`Particles::inject_volume()`](../../solver/particles.cu#L1546) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L95) · [`Interop::Interop()`](../../app/render/interop.cu#L62) |

## `Grid`

Owns base state, ping-pong storage, collision flags, and optional upscaled scalar fields. [Declaration](../../solver/grid.cuh#L68)

```cpp
struct Grid {
    const int3 size;
    const int upscale;
    std::array<Field<Format::half4>, 2> upscaled_scalars;
    Fields state;
    Fields next;
    Field<Format::half1> extra_divergence;
    Field<Format::half4> velocity_coarse;
    Field<Format::half4> vorticity_coarse;
    Field<Format::word_uint> collision_groups;
    Field<Format::word_uint> collision_tiles;
    Grid(int3 size, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, int upscale);
    Grid(const Grid&)            = delete;
    Grid& operator=(const Grid&) = delete;
    void reset(::cuda::stream_ref stream);

private:
    std::array<FieldStorage, 9> storage;
    ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> group_storage;
    ::cuda::buffer<unsigned int, ::cuda::mr::device_accessible> tile_storage;
};
```

| Member | Selected use sites |
| --- | --- |
| [`size`](../../solver/grid.cuh#L69) | [`Advection::apply()`](../../solver/advection.cu#L986) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L370) · [`Collision::prepare()`](../../solver/collision.cu#L408) · [`Forces::apply_sources()`](../../solver/forces.cu#L643) · [`Forces::apply_vorticity()`](../../solver/forces.cu#L664) · [`Particles::inject_volume()`](../../solver/particles.cu#L1532) · [`Pressure::project()`](../../solver/pressure.cu#L1606) · [`Pressure::measure_residual()`](../../solver/pressure.cu#L1765) · [`Interop::Interop()`](../../app/render/interop.cu#L60) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L74) · [`Grid::Grid()`](../../solver/grid.cu#L97) |
| [`upscale`](../../solver/grid.cuh#L70) | [`Advection::apply()`](../../solver/advection.cu#L1028) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L380) · [`Forces::apply_sources()`](../../solver/forces.cu#L650) · [`Grid::reset()`](../../solver/grid.cu#L128) · [`Particles::inject_volume()`](../../solver/particles.cu#L1547) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L96) · [`Interop::Interop()`](../../app/render/interop.cu#L62) · [`Grid::Grid()`](../../solver/grid.cu#L98) |
| [`upscaled_scalars`](../../solver/grid.cuh#L71) — Index 0 is the simulation field for separately evolved high-resolution scalars. Index 1 holds extrapolation scratch or processed display output, depending on the stage. | [`Advection::apply()`](../../solver/advection.cu#L1029) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L381) · [`Diffusion::apply()`](../../solver/diffusion.cu#L169) · [`Forces::apply_sources()`](../../solver/forces.cu#L651) · [`Grid::reset()`](../../solver/grid.cu#L129) · [`Particles::inject_volume()`](../../solver/particles.cu#L1550) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L96) · [`Interop::Interop()`](../../app/render/interop.cu#L62) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L65) |
| [`state`](../../solver/grid.cuh#L72) — Current base fields. Velocity handles alternate at the end of each step. | [`Advection::apply()`](../../solver/advection.cu#L982) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L373) · [`Diffusion::apply()`](../../solver/diffusion.cu#L169) · [`Forces::apply_sources()`](../../solver/forces.cu#L634) · [`Forces::apply_vorticity()`](../../solver/forces.cu#L666) · [`Grid::reset()`](../../solver/grid.cu#L127) · [`Particles::inject_volume()`](../../solver/particles.cu#L1546) · [`Pressure::project()`](../../solver/pressure.cu#L1635) · [`Pressure::measure_residual()`](../../solver/pressure.cu#L1771) · [`Solver::advance()`](../../solver/solver.cu#L91) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L95) · [`Interop::Interop()`](../../app/render/interop.cu#L62) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L61) · [`Grid::Grid()`](../../solver/grid.cu#L106) |
| [`next`](../../solver/grid.cuh#L73) — Alternate base fields used for velocity output, scalar extrapolation, and display scalars at different stages. | [`Advection::apply()`](../../solver/advection.cu#L983) · [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L376) · [`Collision::prepare()`](../../solver/collision.cu#L420) · [`Diffusion::apply()`](../../solver/diffusion.cu#L169) · [`Forces::apply_sources()`](../../solver/forces.cu#L633) · [`Forces::apply_vorticity()`](../../solver/forces.cu#L664) · [`Grid::reset()`](../../solver/grid.cu#L127) · [`Particles::inject_volume()`](../../solver/particles.cu#L1546) · [`Particles::advance()`](../../solver/particles.cu#L1655) · [`Pressure::project()`](../../solver/pressure.cu#L1605) · [`Solver::advance()`](../../solver/solver.cu#L68) · [`VolumeProcess::process()`](../../app/simulation/volume_process.cu#L95) · [`Interop::Interop()`](../../app/render/interop.cu#L62) · [`SimulateCommand::run()`](../../app/headless/headless.cpp#L65) · [`Grid::Grid()`](../../solver/grid.cu#L108) |
| [`extra_divergence`](../../solver/grid.cuh#L74) — Source term added to the negative velocity divergence in the pressure right-hand side. | [`Forces::apply_sources()`](../../solver/forces.cu#L637) · [`Grid::reset()`](../../solver/grid.cu#L130) · [`Pressure::project()`](../../solver/pressure.cu#L1638) · [`Pressure::measure_residual()`](../../solver/pressure.cu#L1771) |
| [`velocity_coarse`](../../solver/grid.cuh#L75) — Velocity reduced by a factor of four along each axis. | [`Forces::apply_vorticity()`](../../solver/forces.cu#L664) · [`Grid::reset()`](../../solver/grid.cu#L127) |
| [`vorticity_coarse`](../../solver/grid.cuh#L76) — Vertex curl computed on the reduced velocity grid. | [`Forces::apply_vorticity()`](../../solver/forces.cu#L665) · [`Grid::reset()`](../../solver/grid.cu#L127) |
| [`collision_groups`](../../solver/grid.cuh#L77) — One flag per 8 × 8 × 8 base-cell group. | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L375) · [`Collision::prepare()`](../../solver/collision.cu#L400) · [`Grid::reset()`](../../solver/grid.cu#L131) · [`Pressure::project()`](../../solver/pressure.cu#L1639) |
| [`collision_tiles`](../../solver/grid.cuh#L78) — An eight-bit group mask per 16 × 16 × 16 base-cell tile. | [`Collision::prepare()`](../../solver/collision.cu#L401) · [`Grid::reset()`](../../solver/grid.cu#L132) · [`Pressure::project()`](../../solver/pressure.cu#L1640) |
| [`storage`](../../solver/grid.cuh#L85) — Owns the CUDA arrays behind the base and optional upscaled field views. | [`Grid::Grid()`](../../solver/grid.cu#L106) |
| [`group_storage`](../../solver/grid.cuh#L86) | [`Grid::Grid()`](../../solver/grid.cu#L99) |
| [`tile_storage`](../../solver/grid.cuh#L87) | [`Grid::Grid()`](../../solver/grid.cu#L100) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `FieldStorage::FieldStorage()`

[grid.cu:13](../../solver/grid.cu#L13) · [grid.cu:49](../../solver/grid.cu#L49)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`create_field()`](../../solver/grid.cuh#L51) | [solver/grid.cuh:52](../../solver/grid.cuh#L52) | Call | 1 |

### `FieldStorage::~FieldStorage()`

[grid.cu:61](../../solver/grid.cu#L61)

Destroys the texture and surface objects before freeing the backing CUDA array.

### `clear_values()`

[grid.cu:68](../../solver/grid.cu#L68)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`clear_field()`](../../solver/grid.cu#L80) | [solver/grid.cu:81](../../solver/grid.cu#L81) | Launch | 1 |
| [`clear_field()`](../../solver/grid.cu#L85) | [solver/grid.cu:86](../../solver/grid.cu#L86) | Launch | 1 |

### `clear_field()`

[grid.cu:80](../../solver/grid.cu#L80) · [grid.cu:85](../../solver/grid.cu#L85)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Collision::prepare()`](../../solver/collision.cu#L395) | [solver/collision.cu:400](../../solver/collision.cu#L400) | Call | 3 |
| [`Grid::reset()`](../../solver/grid.cu#L126) | [solver/grid.cu:127](../../solver/grid.cu#L127) | Call | 5 |
| [`Pressure::reset()`](../../solver/pressure.cu#L1584) | [solver/pressure.cu:1587](../../solver/pressure.cu#L1587) | Call | 2 |

### `Grid::Grid()`

[grid.cu:96](../../solver/grid.cu#L96)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::Solver()`](../../solver/solver.cu#L9) | [solver/solver.cu:14](../../solver/solver.cu#L14) | Call | 1 |

### `Grid::reset()`

[grid.cu:126](../../solver/grid.cu#L126)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::reset()`](../../solver/solver.cu#L21) | [solver/solver.cu:24](../../solver/solver.cu#L24) | Call | 1 |

### `create_field()`

[grid.cuh:51](../../solver/grid.cuh#L51)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Grid::Grid()`](../../solver/grid.cu#L96) | [solver/grid.cu:106](../../solver/grid.cu#L106) | Call | 9 |
| [`Particles::upload_gradients()`](../../solver/particles.cu#L1501) | [solver/particles.cu:1509](../../solver/particles.cu#L1509) | Call | 1 |
| [`Pressure::Pressure()`](../../solver/pressure.cu#L1571) | [solver/pressure.cu:1576](../../solver/pressure.cu#L1576) | Call | 4 |
| [`Pressure::project()`](../../solver/pressure.cu#L1591) | [solver/pressure.cu:1606](../../solver/pressure.cu#L1606) | Call | 1 |
| [`CurveTable::upload()`](../../solver/scene.cu#L14) | [solver/scene.cu:21](../../solver/scene.cu#L21) | Call | 1 |
| [`MeshVolume::MeshVolume()`](../../app/simulation/mesh_volume.cu#L101) | [app/simulation/mesh_volume.cu:176](../../app/simulation/mesh_volume.cu#L176) | Call | 1 |

### `FieldStorage::operator=`

[grid.cu:54](../../solver/grid.cu#L54)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`create_field()`](../../solver/grid.cuh#L51) | [solver/grid.cuh:52](../../solver/grid.cuh#L52) | Call | 1 |
