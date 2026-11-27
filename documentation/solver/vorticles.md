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
    float push_velocity;
};
```

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:65](../../solver/vorticles.cu#L65) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×54 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×20 |
| [vorticles.cu:291](../../solver/vorticles.cu#L291) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:70](../../solver/vorticles.cu#L70) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| [vorticles.cu:291](../../solver/vorticles.cu#L291) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:191](../../solver/vorticles.cu#L191) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×8 |
| [vorticles.cu:297](../../solver/vorticles.cu#L297) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `rotation_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:227](../../solver/vorticles.cu#L227) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:297](../../solver/vorticles.cu#L297) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `lifetime`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:42](../../solver/vorticles.cu#L42) | [`initialize_vorticles()`](../../solver/vorticles.cu#L40) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:230](../../solver/vorticles.cu#L230) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `current_lifetime`

Normalized age. An age of at least one schedules a respawn.

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:43](../../solver/vorticles.cu#L43) | [`initialize_vorticles()`](../../solver/vorticles.cu#L40) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:49](../../solver/vorticles.cu#L49) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [vorticles.cu:298](../../solver/vorticles.cu#L298) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `push_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:229](../../solver/vorticles.cu#L229) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:298](../../solver/vorticles.cu#L298) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `VorticleConfig`

Controls vortex spawning, orientation, advection, and injection.

Defaults are declared on the members of [`VorticleConfig`](../../solver/vorticles.cuh#L21).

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:128](../../headless/runtime/scene_inputs.cu#L128) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:127](../../solver/vorticles.cu#L127) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [vorticles.cu:289](../../solver/vorticles.cu#L289) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:129](../../headless/runtime/scene_inputs.cu#L129) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:348](../../solver/vorticles.cu#L348) | [`Vorticles::update()`](../../solver/vorticles.cu#L348) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:70](../../solver/vorticles.cu#L70) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `max_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:70](../../solver/vorticles.cu#L70) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:323](../../solver/vorticles.cu#L323) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:227](../../solver/vorticles.cu#L227) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:227](../../solver/vorticles.cu#L227) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_push_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:228](../../solver/vorticles.cu#L228) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `max_push_velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:228](../../solver/vorticles.cu#L228) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `min_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:230](../../solver/vorticles.cu#L230) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_life`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:230](../../solver/vorticles.cu#L230) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `advection`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:248](../../solver/vorticles.cu#L248) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `damping`

Controls how strongly the current rotation axis is retained when following local curl.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:251](../../solver/vorticles.cu#L251) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `spawn_position_type`

Selects the domain (0), box (1), sphere (2), line (3), or spiral (4).

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:136](../../headless/runtime/scene_inputs.cu#L136) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:62](../../solver/vorticles.cu#L62) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `param0`

Box X half-extent, sphere radius, line length, or spiral starting radius.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:151](../../headless/runtime/scene_inputs.cu#L151) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×5 |
| [vorticles.cu:97](../../solver/vorticles.cu#L97) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `param1`

Box Y half-extent or spiral turns.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:151](../../headless/runtime/scene_inputs.cu#L151) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [vorticles.cu:97](../../solver/vorticles.cu#L97) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |

### `param2`

Box Z half-extent or spiral height.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:151](../../headless/runtime/scene_inputs.cu#L151) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |
| [vorticles.cu:97](../../solver/vorticles.cu#L97) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `param3`

Fractional radial shrink across the spiral.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:151](../../headless/runtime/scene_inputs.cu#L151) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [vorticles.cu:160](../../solver/vorticles.cu#L160) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:145](../../headless/runtime/scene_inputs.cu#L145) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:103](../../solver/vorticles.cu#L103) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `rotation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:146](../../headless/runtime/scene_inputs.cu#L146) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:103](../../solver/vorticles.cu#L103) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |

### `surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:140](../../headless/runtime/scene_inputs.cu#L140) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:79](../../solver/vorticles.cu#L79) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `spawn_rotation_type`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:137](../../headless/runtime/scene_inputs.cu#L137) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:193](../../solver/vorticles.cu#L193) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `spawn_rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:138](../../headless/runtime/scene_inputs.cu#L138) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:214](../../solver/vorticles.cu#L214) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `orientation_const`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:148](../../headless/runtime/scene_inputs.cu#L148) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:195](../../solver/vorticles.cu#L195) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `invert_rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:141](../../headless/runtime/scene_inputs.cu#L141) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:219](../../solver/vorticles.cu#L219) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `randomize_rotation_axis`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:142](../../headless/runtime/scene_inputs.cu#L142) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:220](../../solver/vorticles.cu#L220) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `randomize_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:150](../../headless/runtime/scene_inputs.cu#L150) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:98](../../solver/vorticles.cu#L98) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×16 |

### `randomize_orientation`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:131](../../headless/runtime/scene_inputs.cu#L131) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:222](../../solver/vorticles.cu#L222) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |

### `size_spreading`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:139](../../headless/runtime/scene_inputs.cu#L139) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:134](../../solver/vorticles.cu#L134) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## `Vorticles`

Owns a bank of vorticle slots and its host configuration. Headless associates each connected global Vorticles force with its node ID. Reordering links preserves each bank, disabling a force suspends its updates, and disconnecting it removes the bank. [Force binding](../../headless/runtime/scene_inputs.cu#L112)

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

### `enabled`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:124](../../headless/runtime/scene_inputs.cu#L124) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:126](../../headless/runtime/scene_inputs.cu#L126) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:348](../../solver/vorticles.cu#L348) | [`Vorticles::update()`](../../solver/vorticles.cu#L348) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [vorticles.cu:351](../../solver/vorticles.cu#L351) | [`Vorticles::inject()`](../../solver/vorticles.cu#L349) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `values`

| Source | Usage | Access |
| --- | --- | --- |
| [vorticles.cu:344](../../solver/vorticles.cu#L344) | [`Vorticles::Vorticles()`](../../solver/vorticles.cu#L343) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [vorticles.cu:347](../../solver/vorticles.cu#L347) | [`Vorticles::reset()`](../../solver/vorticles.cu#L347) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:348](../../solver/vorticles.cu#L348) | [`Vorticles::update()`](../../solver/vorticles.cu#L348) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [vorticles.cu:351](../../solver/vorticles.cu#L351) | [`Vorticles::inject()`](../../solver/vorticles.cu#L349) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `vorticle_hash()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:55](../../solver/vorticles.cu#L55) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×8 |

### `vorticle_length()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:98](../../solver/vorticles.cu#L98) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |
| [vorticles.cu:294](../../solver/vorticles.cu#L294) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `vorticle_normalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:67](../../solver/vorticles.cu#L67) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [vorticles.cu:326](../../solver/vorticles.cu#L326) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `vorticle_cross()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:68](../../solver/vorticles.cu#L68) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×10 |
| [vorticles.cu:326](../../solver/vorticles.cu#L326) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `vorticle_rotate()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:103](../../solver/vorticles.cu#L103) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `initialize_vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:347](../../solver/vorticles.cu#L347) | [`Vorticles::reset()`](../../solver/vorticles.cu#L347) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `update_vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:348](../../solver/vorticles.cu#L348) | [`Vorticles::update()`](../../solver/vorticles.cu#L348) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `accumulate_vorticle()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:328](../../solver/vorticles.cu#L328) | [`inject_vorticles()`](../../solver/vorticles.cu#L281) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |

### `inject_vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| [vorticles.cu:351](../../solver/vorticles.cu#L351) | [`Vorticles::inject()`](../../solver/vorticles.cu#L349) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `Vorticles::Vorticles()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:116](../../headless/runtime/scene_inputs.cu#L116) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Vorticles::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:30](../../solver/solver.cu#L30) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [vorticles.cu:345](../../solver/vorticles.cu#L345) | [`Vorticles::Vorticles()`](../../solver/vorticles.cu#L343) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Vorticles::update()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Vorticles::inject()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:73](../../solver/solver.cu#L73) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
