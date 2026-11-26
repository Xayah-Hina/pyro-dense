# Grid

Owns dense CUDA fields and exposes their texture, surface, or linear-buffer views to the solver stages.

## `Format`

Storage kinds select the representation and the matching device operation.

| Format | Storage |
| --- | --- |
| `half4` | Four FP16 channels in a CUDA array |
| `half1` | One FP16 channel in a CUDA array |
| `byte_uint` | One unsigned byte in a CUDA array |
| `word_uint` | One unsigned 32-bit word in a linear buffer |
| `float1` | One FP32 channel in a CUDA array |
| `float4` | Four FP32 channels in a CUDA array |

[`Format`](../../solver/grid.cuh#L18)

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `Field`

A non-owning typed view of a CUDA array.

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

### `format`

Compile-time storage tag attached to the view.

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `point`

Point texture object used for discrete reads in texel coordinates.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:13](../../solver/grid_device.cuh#L13) | [`load()`](../../solver/grid_device.cuh#L12) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:25](../../solver/grid_device.cuh#L25) | [`load_uint()`](../../solver/grid_device.cuh#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `linear`

Linear texture object used for normalized samples.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:29](../../solver/grid_device.cuh#L29) | [`sample_linear()`](../../solver/grid_device.cuh#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:32](../../solver/grid_device.cuh#L32) | [`sample_curve()`](../../solver/grid_device.cuh#L32) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1842](../../solver/particles.cu#L1842) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `surface`

Surface object used for voxel stores.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:72](../../headless/render/interop.cu#L72) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:140](../../headless/render/interop.cu#L140) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:193](../../headless/runtime/runtime.cu#L193) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:41](../../solver/grid_device.cuh#L41) | [`store()`](../../solver/grid_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:55](../../solver/grid_device.cuh#L55) | [`store()`](../../solver/grid_device.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1628](../../solver/pressure.cu#L1628) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

Field extent in texels.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:67](../../headless/render/interop.cu#L67) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:142](../../headless/render/interop.cu#L142) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:194](../../headless/runtime/runtime.cu#L194) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:1041](../../solver/advection.cu#L1041) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:601](../../solver/collision.cu#L601) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:667](../../solver/collision.cu#L667) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:165](../../solver/diffusion.cu#L165) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:146](../../solver/forces.cu#L146) | [`vorticity_confinement()`](../../solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:407](../../solver/forces.cu#L407) | [`inject()`](../../solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:650](../../solver/forces.cu#L650) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:18](../../solver/grid_device.cuh#L18) | [`load_clamped()`](../../solver/grid_device.cuh#L17) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:23](../../solver/grid_device.cuh#L23) | [`load_uint()`](../../solver/grid_device.cuh#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:35](../../solver/grid_device.cuh#L35) | [`sample_offset()`](../../solver/grid_device.cuh#L34) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:53](../../solver/grid_device.cuh#L53) | [`store()`](../../solver/grid_device.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:275](../../headless/runtime/volume_process.cu#L275) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:752](../../headless/runtime/volume_process.cu#L752) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:942](../../solver/particles.cu#L942) | [`spawn_particles_kernel()`](../../solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1175](../../solver/particles.cu#L1175) | [`update_particles_kernel()`](../../solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1641](../../solver/particles.cu#L1641) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1730](../../solver/particles.cu#L1730) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:30](../../solver/pressure.cu#L30) | [`hourglass_filter()`](../../solver/pressure.cu#L19) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1580](../../solver/pressure.cu#L1580) | [`copy_pressure()`](../../solver/pressure.cu#L1578) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1585](../../solver/pressure.cu#L1585) | [`accumulate_pressure()`](../../solver/pressure.cu#L1583) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1708](../../solver/pressure.cu#L1708) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:13](../../solver/scene.cu#L13) | [`CurveTable::upload()`](../../solver/scene.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:81](../../solver/scene.cu#L81) | [`sample_shape_particles_kernel()`](../../solver/scene.cu#L70) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:65](../../solver/vorticles.cu#L65) | [`update_vorticles()`](../../solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/vorticles.cu:351](../../solver/vorticles.cu#L351) | [`Vorticles::inject()`](../../solver/vorticles.cu#L350) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:75](../../solver/grid.cu#L75) | [`clear_values()`](../../solver/grid.cu#L68) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:81](../../solver/grid.cu#L81) | [`clear_field()`](../../solver/grid.cu#L80) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:86](../../solver/grid.cu#L86) | [`clear_field()`](../../solver/grid.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## `Field<Format::word_uint>`

A non-owning view of a linear unsigned-word grid. Its X coordinate is contiguous.

```cpp
template <>
struct Field<Format::word_uint> {
    static constexpr Format format = Format::word_uint;
    unsigned int* words{};
    int3 size{};
};
```

### `format`

| Source | Usage | Access |
| --- | --- | --- |
| - | - | - |

### `words`

Pointer to linear, X-major word storage.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:57](../../solver/grid_device.cuh#L57) | [`image_atomic_or()`](../../solver/grid_device.cuh#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:123](../../solver/grid.cu#L123) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `size`

Logical extent of the linear word grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:227](../../solver/collision.cu#L227) | [`workgroup_collision()`](../../solver/collision.cu#L220) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:640](../../solver/collision.cu#L640) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/grid_device.cuh:57](../../solver/grid_device.cuh#L57) | [`image_atomic_or()`](../../solver/grid_device.cuh#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:75](../../solver/grid.cu#L75) | [`clear_values()`](../../solver/grid.cu#L68) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:81](../../solver/grid.cu#L81) | [`clear_field()`](../../solver/grid.cu#L80) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:86](../../solver/grid.cu#L86) | [`clear_field()`](../../solver/grid.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:123](../../solver/grid.cu#L123) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

## `FieldStorage`

Owns a CUDA array and its texture and surface objects.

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

### `array`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1736](../../solver/particles.cu#L1736) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1629](../../solver/pressure.cu#L1629) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:16](../../solver/scene.cu#L16) | [`CurveTable::upload()`](../../solver/scene.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:26](../../solver/grid.cu#L26) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:50](../../solver/grid.cu#L50) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:55](../../solver/grid.cu#L55) | [`FieldStorage::operator=()`](../../solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:65](../../solver/grid.cu#L65) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `point`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:41](../../solver/grid.cu#L41) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:51](../../solver/grid.cu#L51) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:56](../../solver/grid.cu#L56) | [`FieldStorage::operator=()`](../../solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:62](../../solver/grid.cu#L62) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `linear`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:46](../../solver/grid.cu#L46) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:52](../../solver/grid.cu#L52) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:57](../../solver/grid.cu#L57) | [`FieldStorage::operator=()`](../../solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:63](../../solver/grid.cu#L63) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `surface`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:30](../../solver/grid.cu#L30) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:53](../../solver/grid.cu#L53) | [`FieldStorage::FieldStorage()`](../../solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:58](../../solver/grid.cu#L58) | [`FieldStorage::operator=()`](../../solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:64](../../solver/grid.cu#L64) | [`FieldStorage::~FieldStorage()`](../../solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cuh:53](../../solver/grid.cuh#L53) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `Fields`

Pairs the base-resolution velocity and scalar views.

```cpp
struct Fields {
    Field<Format::half4> velocity;
    Field<Format::half4> scalars;
};
```

### `velocity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:209](../../headless/runtime/runtime.cu#L209) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:271](../../headless/runtime/scene_inputs.cu#L271) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:739](../../headless/runtime/volume_process.cu#L739) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:992](../../solver/advection.cu#L992) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:648](../../solver/collision.cu#L648) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:163](../../solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:630](../../solver/forces.cu#L630) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1641](../../solver/particles.cu#L1641) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1925](../../solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1840](../../solver/particles.cu#L1840) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1628](../../solver/pressure.cu#L1628) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:106](../../solver/grid.cu#L106) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1794](../../solver/pressure.cu#L1794) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `scalars`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:210](../../headless/runtime/runtime.cu#L210) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:69](../../headless/render/interop.cu#L69) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:139](../../headless/render/interop.cu#L139) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:738](../../headless/runtime/volume_process.cu#L738) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:993](../../solver/advection.cu#L993) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:163](../../solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:631](../../solver/forces.cu#L631) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:664](../../solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1681](../../solver/particles.cu#L1681) | [`apply_particle_injection_kernel()`](../../solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1925](../../solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:107](../../solver/grid.cu#L107) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

## `Grid`

Owns base state, ping-pong storage, collision flags, and optional upscaled scalar fields.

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

### `size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:217](../../headless/runtime/runtime.cu#L217) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:67](../../headless/render/interop.cu#L67) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:149](../../headless/render/interop.cu#L149) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:81](../../headless/runtime/scene_inputs.cu#L81) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:747](../../headless/runtime/volume_process.cu#L747) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:996](../../solver/advection.cu#L996) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:636](../../solver/collision.cu#L636) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:640](../../solver/forces.cu#L640) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1755](../../solver/particles.cu#L1755) | [`Particles::inject_volume()`](../../solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1629](../../solver/pressure.cu#L1629) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:97](../../solver/grid.cu#L97) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×17 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1788](../../solver/pressure.cu#L1788) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:1038](../../solver/advection.cu#L1038) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:605](../../solver/collision.cu#L605) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:647](../../solver/forces.cu#L647) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:69](../../headless/render/interop.cu#L69) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:137](../../headless/render/interop.cu#L137) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:748](../../headless/runtime/volume_process.cu#L748) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1926](../../solver/particles.cu#L1926) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:98](../../solver/grid.cu#L98) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:128](../../solver/grid.cu#L128) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `upscaled_scalars`

Index 0 holds high-resolution simulation scalars. Index 1 serves as the alternate field and receives display output.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:213](../../headless/runtime/runtime.cu#L213) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:69](../../headless/render/interop.cu#L69) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:139](../../headless/render/interop.cu#L139) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:749](../../headless/runtime/volume_process.cu#L749) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:1039](../../solver/advection.cu#L1039) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:601](../../solver/collision.cu#L601) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:163](../../solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:648](../../solver/forces.cu#L648) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1929](../../solver/particles.cu#L1929) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:111](../../solver/grid.cu#L111) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:129](../../solver/grid.cu#L129) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `state`

Current base fields. Velocity handles alternate at the end of each step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:209](../../headless/runtime/runtime.cu#L209) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:69](../../headless/render/interop.cu#L69) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:271](../../headless/runtime/scene_inputs.cu#L271) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:738](../../headless/runtime/volume_process.cu#L738) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:992](../../solver/advection.cu#L992) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:163](../../solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:631](../../solver/forces.cu#L631) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:663](../../solver/forces.cu#L663) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1925](../../solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1658](../../solver/pressure.cu#L1658) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:93](../../solver/solver.cu#L93) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:106](../../solver/grid.cu#L106) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1794](../../solver/pressure.cu#L1794) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `next`

Alternate base fields used for velocity output, scalar extrapolation, and display scalars at different stages.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/runtime.cu:213](../../headless/runtime/runtime.cu#L213) | [`Runtime::write_fields()`](../../headless/runtime/runtime.cu#L189) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:69](../../headless/render/interop.cu#L69) | [`Interop::Interop()`](../../headless/render/interop.cu#L59) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/render/interop.cu:139](../../headless/render/interop.cu#L139) | [`Interop::publish()`](../../headless/render/interop.cu#L129) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/volume_process.cu:740](../../headless/runtime/volume_process.cu#L740) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/advection.cu:993](../../solver/advection.cu#L993) | [`Advection::apply()`](../../solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:648](../../solver/collision.cu#L648) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/diffusion.cu:163](../../solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:630](../../solver/forces.cu#L630) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1925](../../solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1840](../../solver/particles.cu#L1840) | [`Particles::advance()`](../../solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1628](../../solver/pressure.cu#L1628) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:70](../../solver/solver.cu#L70) | [`Solver::advance()`](../../solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [grid.cu:108](../../solver/grid.cu#L108) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `extra_divergence`

Source term added to the negative velocity divergence in the pressure right-hand side.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:634](../../solver/forces.cu#L634) | [`Forces::apply_sources()`](../../solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1661](../../solver/pressure.cu#L1661) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:120](../../solver/grid.cu#L120) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:130](../../solver/grid.cu#L130) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1794](../../solver/pressure.cu#L1794) | [`Pressure::measure_residual()`](../../solver/pressure.cu#L1787) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_coarse`

Velocity reduced by a factor of four along each axis.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:661](../../solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [grid.cu:121](../../solver/grid.cu#L121) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_coarse`

Vertex curl computed on the reduced velocity grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/forces.cu:662](../../solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:122](../../solver/grid.cu#L122) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_groups`

One flag per 8 × 8 × 8 base-cell group.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:598](../../solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:628](../../solver/collision.cu#L628) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1662](../../solver/pressure.cu#L1662) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:123](../../solver/grid.cu#L123) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:131](../../solver/grid.cu#L131) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_tiles`

An eight-bit group mask per 16 × 16 × 16 base-cell tile.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:629](../../solver/collision.cu#L629) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1663](../../solver/pressure.cu#L1663) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:124](../../solver/grid.cu#L124) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:132](../../solver/grid.cu#L132) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `storage`

Owns the CUDA arrays behind the base and optional upscaled field views.

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:106](../../solver/grid.cu#L106) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |

### `group_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:99](../../solver/grid.cu#L99) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `tile_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:100](../../solver/grid.cu#L100) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `create_field()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/particles.cu:1732](../../solver/particles.cu#L1732) | [`Particles::upload_gradients()`](../../solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1599](../../solver/pressure.cu#L1599) | [`Pressure::Pressure()`](../../solver/pressure.cu#L1594) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1629](../../solver/pressure.cu#L1629) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/scene.cu:20](../../solver/scene.cu#L20) | [`CurveTable::upload()`](../../solver/scene.cu#L13) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid.cu:106](../../solver/grid.cu#L106) | [`Grid::Grid()`](../../solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `FieldStorage::FieldStorage()`

| Source | Usage | Calls |
| --- | --- | --- |
| [grid.cuh:52](../../solver/grid.cuh#L52) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `FieldStorage::operator=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1632](../../solver/pressure.cu#L1632) | [`Pressure::project()`](../../solver/pressure.cu#L1614) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid.cuh:52](../../solver/grid.cuh#L52) | [`create_field()`](../../solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `FieldStorage::~FieldStorage()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `clear_values()`

| Source | Usage | Calls |
| --- | --- | --- |
| [grid.cu:81](../../solver/grid.cu#L81) | [`clear_field()`](../../solver/grid.cu#L80) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [grid.cu:86](../../solver/grid.cu#L86) | [`clear_field()`](../../solver/grid.cu#L85) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `clear_field()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/collision.cu:628](../../solver/collision.cu#L628) | [`Collision::prepare()`](../../solver/collision.cu#L623) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/pressure.cu:1610](../../solver/pressure.cu#L1610) | [`Pressure::reset()`](../../solver/pressure.cu#L1607) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [grid.cu:127](../../solver/grid.cu#L127) | [`Grid::reset()`](../../solver/grid.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `Grid::Grid()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:14](../../solver/solver.cu#L14) | [`Solver::Solver()`](../../solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Grid::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [solver/solver.cu:24](../../solver/solver.cu#L24) | [`Solver::reset()`](../../solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
