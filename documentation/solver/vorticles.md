# Vorticles

Spawns and advects vortex primitives, then injects their spin and axial push into the velocity field.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `Vorticle`

Persistent vortex state including position, axis, size, and age.

```cpp
struct Vorticle {
    float3 position;
    float size;
    float3 rotation_axis;
    float rotation_velocity;
    float lifetime;
    float current_lifetime;
    float advection_intensity;
    float push_velocity;
};
```

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:65](../../pyro/solver/vorticles.cu#L65) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×54 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×20 |
| [vorticles.cu:292](../../pyro/solver/vorticles.cu#L292) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:70](../../pyro/solver/vorticles.cu#L70) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| [vorticles.cu:292](../../pyro/solver/vorticles.cu#L292) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:191](../../pyro/solver/vorticles.cu#L191) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×8 |
| [vorticles.cu:298](../../pyro/solver/vorticles.cu#L298) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `rotation_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:227](../../pyro/solver/vorticles.cu#L227) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:298](../../pyro/solver/vorticles.cu#L298) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:42](../../pyro/solver/vorticles.cu#L42) | [`initialize_vorticles()`](../../pyro/solver/vorticles.cu#L40) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:230](../../pyro/solver/vorticles.cu#L230) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `current_lifetime`

Normalized age. An age of at least one schedules a respawn.

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:43](../../pyro/solver/vorticles.cu#L43) | [`initialize_vorticles()`](../../pyro/solver/vorticles.cu#L40) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:49](../../pyro/solver/vorticles.cu#L49) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [vorticles.cu:299](../../pyro/solver/vorticles.cu#L299) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `advection_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:232](../../pyro/solver/vorticles.cu#L232) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `push_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:229](../../pyro/solver/vorticles.cu#L229) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:299](../../pyro/solver/vorticles.cu#L299) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `VorticleConfig`

Controls vortex spawning, orientation, advection, and injection.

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

    // ============================================================================
    // Spawn Shape and Orientation
    // ============================================================================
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

### `count`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:559](../../pyro/node/runtime.cu#L559) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:127](../../pyro/solver/vorticles.cu#L127) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [vorticles.cu:290](../../pyro/solver/vorticles.cu#L290) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:560](../../pyro/node/runtime.cu#L560) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:350](../../pyro/solver/vorticles.cu#L350) | [`Vorticles::update()`](../../pyro/solver/vorticles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:70](../../pyro/solver/vorticles.cu#L70) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `max_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:70](../../pyro/solver/vorticles.cu#L70) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:324](../../pyro/solver/vorticles.cu#L324) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:227](../../pyro/solver/vorticles.cu#L227) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:227](../../pyro/solver/vorticles.cu#L227) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_push_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:228](../../pyro/solver/vorticles.cu#L228) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `max_push_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:228](../../pyro/solver/vorticles.cu#L228) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:230](../../pyro/solver/vorticles.cu#L230) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:230](../../pyro/solver/vorticles.cu#L230) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `advection`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:232](../../pyro/solver/vorticles.cu#L232) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `damping`

Controls how strongly the current rotation axis is retained when following local curl.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:252](../../pyro/solver/vorticles.cu#L252) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `spawn_position_type`

Selects the domain (0), box (1), sphere (2), line (3), or spiral (4).

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:567](../../pyro/node/runtime.cu#L567) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:62](../../pyro/solver/vorticles.cu#L62) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `param0`

Box X half-extent, sphere radius, line length, or spiral starting radius.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:584](../../pyro/node/runtime.cu#L584) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| [vorticles.cu:97](../../pyro/solver/vorticles.cu#L97) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `param1`

Box Y half-extent or spiral turns.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:584](../../pyro/node/runtime.cu#L584) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [vorticles.cu:97](../../pyro/solver/vorticles.cu#L97) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `param2`

Box Z half-extent or spiral height.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:584](../../pyro/node/runtime.cu#L584) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [vorticles.cu:97](../../pyro/solver/vorticles.cu#L97) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `param3`

Fractional radial shrink across the spiral.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:584](../../pyro/node/runtime.cu#L584) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [vorticles.cu:160](../../pyro/solver/vorticles.cu#L160) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:576](../../pyro/node/runtime.cu#L576) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:103](../../pyro/solver/vorticles.cu#L103) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:579](../../pyro/node/runtime.cu#L579) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:103](../../pyro/solver/vorticles.cu#L103) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:571](../../pyro/node/runtime.cu#L571) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:79](../../pyro/solver/vorticles.cu#L79) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_rotation_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:568](../../pyro/node/runtime.cu#L568) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:193](../../pyro/solver/vorticles.cu#L193) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:569](../../pyro/node/runtime.cu#L569) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:214](../../pyro/solver/vorticles.cu#L214) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `orientation_const`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:581](../../pyro/node/runtime.cu#L581) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:195](../../pyro/solver/vorticles.cu#L195) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `invert_rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:572](../../pyro/node/runtime.cu#L572) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:219](../../pyro/solver/vorticles.cu#L219) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `randomize_rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:573](../../pyro/node/runtime.cu#L573) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:220](../../pyro/solver/vorticles.cu#L220) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `randomize_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:583](../../pyro/node/runtime.cu#L583) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:98](../../pyro/solver/vorticles.cu#L98) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |

### `randomize_orientation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:562](../../pyro/node/runtime.cu#L562) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:222](../../pyro/solver/vorticles.cu#L222) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `size_spreading`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:570](../../pyro/node/runtime.cu#L570) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:134](../../pyro/solver/vorticles.cu#L134) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## `Vorticles`

Owns a bank of vorticle slots and its host configuration.

```cpp
struct Vorticles {
    std::uint64_t id{};
    bool enabled{true};
    VorticleConfig config;
    ::cuda::buffer<Vorticle, ::cuda::mr::device_accessible> values;
    Vorticles(std::uint64_t id, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool);
    void reset(::cuda::stream_ref stream);
    void update(Field<Format::half4> velocity, int frame, float timestep, ::cuda::stream_ref stream);
    void inject(Field<Format::half4> velocity, ::cuda::stream_ref stream);
};
```

### `id`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:555](../../pyro/node/runtime.cu#L555) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:345](../../pyro/solver/vorticles.cu#L345) | [`Vorticles::Vorticles()`](../../pyro/solver/vorticles.cu#L344) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `enabled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:548](../../pyro/node/runtime.cu#L548) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:69](../../pyro/solver/solver.cu#L69) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:557](../../pyro/node/runtime.cu#L557) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:350](../../pyro/solver/vorticles.cu#L350) | [`Vorticles::update()`](../../pyro/solver/vorticles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [vorticles.cu:353](../../pyro/solver/vorticles.cu#L353) | [`Vorticles::inject()`](../../pyro/solver/vorticles.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `values`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:346](../../pyro/solver/vorticles.cu#L346) | [`Vorticles::Vorticles()`](../../pyro/solver/vorticles.cu#L344) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:349](../../pyro/solver/vorticles.cu#L349) | [`Vorticles::reset()`](../../pyro/solver/vorticles.cu#L349) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:350](../../pyro/solver/vorticles.cu#L350) | [`Vorticles::update()`](../../pyro/solver/vorticles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:353](../../pyro/solver/vorticles.cu#L353) | [`Vorticles::inject()`](../../pyro/solver/vorticles.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `vorticle_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:55](../../pyro/solver/vorticles.cu#L55) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `vorticle_length()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:98](../../pyro/solver/vorticles.cu#L98) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [vorticles.cu:295](../../pyro/solver/vorticles.cu#L295) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `vorticle_normalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:67](../../pyro/solver/vorticles.cu#L67) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [vorticles.cu:327](../../pyro/solver/vorticles.cu#L327) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `vorticle_cross()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:68](../../pyro/solver/vorticles.cu#L68) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [vorticles.cu:327](../../pyro/solver/vorticles.cu#L327) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `vorticle_rotate()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:103](../../pyro/solver/vorticles.cu#L103) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `initialize_vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:349](../../pyro/solver/vorticles.cu#L349) | [`Vorticles::reset()`](../../pyro/solver/vorticles.cu#L349) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `update_vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:350](../../pyro/solver/vorticles.cu#L350) | [`Vorticles::update()`](../../pyro/solver/vorticles.cu#L350) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `accumulate_vorticle()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:329](../../pyro/solver/vorticles.cu#L329) | [`inject_vorticles()`](../../pyro/solver/vorticles.cu#L282) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `inject_vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:353](../../pyro/solver/vorticles.cu#L353) | [`Vorticles::inject()`](../../pyro/solver/vorticles.cu#L351) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Vorticles::Vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:553](../../pyro/node/runtime.cu#L553) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Vorticles::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:30](../../pyro/solver/solver.cu#L30) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [vorticles.cu:347](../../pyro/solver/vorticles.cu#L347) | [`Vorticles::Vorticles()`](../../pyro/solver/vorticles.cu#L344) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Vorticles::update()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:69](../../pyro/solver/solver.cu#L69) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Vorticles::inject()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:72](../../pyro/solver/solver.cu#L72) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
