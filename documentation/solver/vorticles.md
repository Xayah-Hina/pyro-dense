# Vorticles

Each `Vorticles` bank owns 512 device slots. Initialization marks every slot for respawn. The update launches two blocks of 256 threads and updates all slots. Injection uses the prefix selected by `config.count` (default 50). The solver calls enabled banks with `int(time * 60)` and a fixed step of `1/60` seconds. `Vorticles::update` adds the configured seed to that frame value. [Storage and dispatch](../../solver/vorticles.cu#L342) · [Step order](../../solver/solver.cu#L67)

A slot at normalized age one or above receives a new position, orientation, size, spin, axial push and lifetime. On subsequent updates six axial velocity samples drive advection and the blend toward local curl. The age increment is `timestep / lifetime`. [Spawn selection](../../solver/vorticles.cu#L45) · [Motion and aging](../../solver/vorticles.cu#L225)

The injection kernel culls the configured slots against each 8 × 8 × 8 tile. For cells inside a vorticle's radius, it weights tangential spin and axial push by distance and a lifetime envelope, accumulates the components in fixed point, and adds the result to the working velocity. USD vorticle fields are assigned to banks in field order. Domain force membership controls each bank's `enabled` flag. [Tile injection](../../solver/vorticles.cu#L288) · [USD field binding](../../app/simulation/simulation.cu#L264)

## `Vorticle`

Persistent vortex state including position, axis, size, and age. [Declaration](../../solver/vorticles.cuh#L11)

```cpp
struct Vorticle {
    float3 position;
    float size;
    float3 rotation_axis;
    float rotation_velocity;
    float lifetime;
    float current_lifetime;
    float push_velocity;
};
```

| Member | Selected use sites |
| --- | --- |
| [`position`](../../solver/vorticles.cuh#L12) | [`update_vorticles()`](../../solver/vorticles.cu#L64) · [`inject_vorticles()`](../../solver/vorticles.cu#L290) |
| [`size`](../../solver/vorticles.cuh#L13) | [`update_vorticles()`](../../solver/vorticles.cu#L69) · [`inject_vorticles()`](../../solver/vorticles.cu#L290) |
| [`rotation_axis`](../../solver/vorticles.cuh#L14) | [`update_vorticles()`](../../solver/vorticles.cu#L190) · [`inject_vorticles()`](../../solver/vorticles.cu#L296) |
| [`rotation_velocity`](../../solver/vorticles.cuh#L15) | [`update_vorticles()`](../../solver/vorticles.cu#L226) · [`inject_vorticles()`](../../solver/vorticles.cu#L296) |
| [`lifetime`](../../solver/vorticles.cuh#L16) | [`initialize_vorticles()`](../../solver/vorticles.cu#L41) · [`update_vorticles()`](../../solver/vorticles.cu#L229) |
| [`current_lifetime`](../../solver/vorticles.cuh#L17) — Normalized age. An age of at least one schedules a respawn. | [`initialize_vorticles()`](../../solver/vorticles.cu#L42) · [`update_vorticles()`](../../solver/vorticles.cu#L48) · [`inject_vorticles()`](../../solver/vorticles.cu#L297) |
| [`push_velocity`](../../solver/vorticles.cuh#L18) | [`update_vorticles()`](../../solver/vorticles.cu#L228) · [`inject_vorticles()`](../../solver/vorticles.cu#L297) |

## `VorticleConfig`

Controls vortex spawning, orientation, advection, and injection. [Declaration](../../solver/vorticles.cuh#L21)

```cpp
struct VorticleConfig {
    int count{50};
    int seed{};
    float min_size{10};
    float max_size{15};
    float ramp{1};
    float min_velocity{1};
    float max_velocity{2};
    float min_push_velocity{};
    float max_push_velocity{};
    float min_life{1};
    float max_life{2};
    float advection{.5f};
    float damping{.5f};

    int spawn_position_type{};
    float param0{};
    float param1{};
    float param2{};
    float param3{};
    float3 position{};
    float4 rotation{0, 0, 0, 1};
    bool surface{};
    int spawn_rotation_type{};
    int spawn_rotation_axis{};
    float3 orientation_const{0, 0, 1};
    bool invert_rotation_axis{};
    bool randomize_rotation_axis{};
    float3 randomize_position{};
    float randomize_orientation{};
    int size_spreading{};
};
```

| Member | Selected use sites |
| --- | --- |
| [`count`](../../solver/vorticles.cuh#L22) — Number of the 512 slots considered for tile injection. The line and spiral spawn modes also use it when computing relative slot position. | [`update_vorticles()`](../../solver/vorticles.cu#L126) · [`inject_vorticles()`](../../solver/vorticles.cu#L288) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L269) |
| [`seed`](../../solver/vorticles.cuh#L23) | [`Vorticles::update()`](../../solver/vorticles.cu#L347) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L270) |
| [`min_size`](../../solver/vorticles.cuh#L24) | [`update_vorticles()`](../../solver/vorticles.cu#L69) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L271) |
| [`max_size`](../../solver/vorticles.cuh#L25) | [`update_vorticles()`](../../solver/vorticles.cu#L69) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L272) |
| [`ramp`](../../solver/vorticles.cuh#L26) | [`inject_vorticles()`](../../solver/vorticles.cu#L322) |
| [`min_velocity`](../../solver/vorticles.cuh#L27) | [`update_vorticles()`](../../solver/vorticles.cu#L226) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L273) |
| [`max_velocity`](../../solver/vorticles.cuh#L28) | [`update_vorticles()`](../../solver/vorticles.cu#L226) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L274) |
| [`min_push_velocity`](../../solver/vorticles.cuh#L29) | [`update_vorticles()`](../../solver/vorticles.cu#L227) |
| [`max_push_velocity`](../../solver/vorticles.cuh#L30) | [`update_vorticles()`](../../solver/vorticles.cu#L227) |
| [`min_life`](../../solver/vorticles.cuh#L31) | [`update_vorticles()`](../../solver/vorticles.cu#L229) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L275) |
| [`max_life`](../../solver/vorticles.cuh#L32) | [`update_vorticles()`](../../solver/vorticles.cu#L229) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L276) |
| [`advection`](../../solver/vorticles.cuh#L33) | [`update_vorticles()`](../../solver/vorticles.cu#L247) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L277) |
| [`damping`](../../solver/vorticles.cuh#L34) — Controls how strongly the current rotation axis is retained when following local curl. | [`update_vorticles()`](../../solver/vorticles.cu#L250) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L278) |
| [`spawn_position_type`](../../solver/vorticles.cuh#L39) — Selects the domain (0), box (1), sphere (2), line (3), or spiral (4). | [`update_vorticles()`](../../solver/vorticles.cu#L61) |
| [`param0`](../../solver/vorticles.cuh#L40) — Box X half-extent, sphere radius, line length, or spiral starting radius. | [`update_vorticles()`](../../solver/vorticles.cu#L96) |
| [`param1`](../../solver/vorticles.cuh#L41) — Box Y half-extent or spiral turns. | [`update_vorticles()`](../../solver/vorticles.cu#L96) |
| [`param2`](../../solver/vorticles.cuh#L42) — Box Z half-extent or spiral height. | [`update_vorticles()`](../../solver/vorticles.cu#L96) |
| [`param3`](../../solver/vorticles.cuh#L43) — Fractional radial shrink across the spiral. | [`update_vorticles()`](../../solver/vorticles.cu#L159) |
| [`position`](../../solver/vorticles.cuh#L44) | [`update_vorticles()`](../../solver/vorticles.cu#L102) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L279) |
| [`rotation`](../../solver/vorticles.cuh#L45) | [`update_vorticles()`](../../solver/vorticles.cu#L102) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L280) |
| [`surface`](../../solver/vorticles.cuh#L46) | [`update_vorticles()`](../../solver/vorticles.cu#L78) |
| [`spawn_rotation_type`](../../solver/vorticles.cuh#L47) | [`update_vorticles()`](../../solver/vorticles.cu#L192) |
| [`spawn_rotation_axis`](../../solver/vorticles.cuh#L48) | [`update_vorticles()`](../../solver/vorticles.cu#L213) |
| [`orientation_const`](../../solver/vorticles.cuh#L49) | [`update_vorticles()`](../../solver/vorticles.cu#L194) |
| [`invert_rotation_axis`](../../solver/vorticles.cuh#L50) | [`update_vorticles()`](../../solver/vorticles.cu#L218) |
| [`randomize_rotation_axis`](../../solver/vorticles.cuh#L51) | [`update_vorticles()`](../../solver/vorticles.cu#L219) |
| [`randomize_position`](../../solver/vorticles.cuh#L52) | [`update_vorticles()`](../../solver/vorticles.cu#L97) |
| [`randomize_orientation`](../../solver/vorticles.cuh#L53) | [`update_vorticles()`](../../solver/vorticles.cu#L221) |
| [`size_spreading`](../../solver/vorticles.cuh#L54) | [`update_vorticles()`](../../solver/vorticles.cu#L133) |

## `Vorticles`

Owns a bank of vorticle slots and its host configuration. [Declaration](../../solver/vorticles.cuh#L56)

```cpp
struct Vorticles {
    bool enabled{true};
    VorticleConfig config{};
    ::cuda::buffer<Vorticle, ::cuda::mr::device_accessible> values;
    Vorticles(::cuda::stream_ref stream, ::cuda::device_memory_pool& pool);
    void reset(::cuda::stream_ref stream);
    void update(Field<Format::half4> velocity, int frame, float timestep, ::cuda::stream_ref stream);
    void inject(Field<Format::half4> velocity, ::cuda::stream_ref stream);
};
```

| Member | Selected use sites |
| --- | --- |
| [`enabled`](../../solver/vorticles.cuh#L57) | [`Solver::advance()`](../../solver/solver.cu#L68) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L267) |
| [`config`](../../solver/vorticles.cuh#L58) | [`Vorticles::update()`](../../solver/vorticles.cu#L347) · [`Vorticles::inject()`](../../solver/vorticles.cu#L350) · [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L268) |
| [`values`](../../solver/vorticles.cuh#L59) — Device buffer with 512 slots. The update covers the whole buffer and injection considers its configured prefix. | [`Vorticles::reset()`](../../solver/vorticles.cu#L346) · [`Vorticles::update()`](../../solver/vorticles.cu#L347) · [`Vorticles::inject()`](../../solver/vorticles.cu#L350) |

## Function and Kernel Calls

The links below each name open its definition or overloads. Each table groups the listed source expressions by enclosing caller. Counts include expressions inside local functions.

### `vorticle_hash()`

[vorticles.cu:10](../../solver/vorticles.cu#L10)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:54](../../solver/vorticles.cu#L54) | Call | 8 |

### `vorticle_normalize()`

[vorticles.cu:21](../../solver/vorticles.cu#L21)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:66](../../solver/vorticles.cu#L66) | Call | 10 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:325](../../solver/vorticles.cu#L325) | Call | 1 |

### `vorticle_cross()`

[vorticles.cu:22](../../solver/vorticles.cu#L22)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:67](../../solver/vorticles.cu#L67) | Call | 10 |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:325](../../solver/vorticles.cu#L325) | Call | 1 |

### `vorticle_rotate()`

[vorticles.cu:23](../../solver/vorticles.cu#L23)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`update_vorticles()`](../../solver/vorticles.cu#L45) | [solver/vorticles.cu:102](../../solver/vorticles.cu#L102) | Call | 5 |

### `initialize_vorticles()`

[vorticles.cu:39](../../solver/vorticles.cu#L39)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Vorticles::reset()`](../../solver/vorticles.cu#L346) | [solver/vorticles.cu:346](../../solver/vorticles.cu#L346) | Launch | 1 |

### `update_vorticles()`

[vorticles.cu:45](../../solver/vorticles.cu#L45)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Vorticles::update()`](../../solver/vorticles.cu#L347) | [solver/vorticles.cu:347](../../solver/vorticles.cu#L347) | Launch | 1 |

### `accumulate_vorticle()`

[vorticles.cu:261](../../solver/vorticles.cu#L261)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`inject_vorticles()`](../../solver/vorticles.cu#L280) | [solver/vorticles.cu:327](../../solver/vorticles.cu#L327) | Call | 3 |

### `inject_vorticles()`

[vorticles.cu:280](../../solver/vorticles.cu#L280)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Vorticles::inject()`](../../solver/vorticles.cu#L348) | [solver/vorticles.cu:350](../../solver/vorticles.cu#L350) | Launch | 1 |

### `Vorticles::Vorticles()`

[vorticles.cu:342](../../solver/vorticles.cu#L342)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Simulation::compile_fields()`](../../app/simulation/simulation.cu#L251) | [app/simulation/simulation.cu:265](../../app/simulation/simulation.cu#L265) | Call | 1 |

### `Vorticles::reset()`

[vorticles.cu:346](../../solver/vorticles.cu#L346)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::reset()`](../../solver/solver.cu#L21) | [solver/solver.cu:28](../../solver/solver.cu#L28) | Call | 1 |
| [`Vorticles::Vorticles()`](../../solver/vorticles.cu#L342) | [solver/vorticles.cu:344](../../solver/vorticles.cu#L344) | Call | 1 |

### `Vorticles::update()`

[vorticles.cu:347](../../solver/vorticles.cu#L347)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:68](../../solver/solver.cu#L68) | Call | 1 |

### `Vorticles::inject()`

[vorticles.cu:348](../../solver/vorticles.cu#L348)

| Caller | First source site | Use | Sites |
| --- | --- | --- | ---: |
| [`Solver::advance()`](../../solver/solver.cu#L31) | [solver/solver.cu:71](../../solver/solver.cu#L71) | Call | 1 |
