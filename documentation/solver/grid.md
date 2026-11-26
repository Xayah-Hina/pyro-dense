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

[`Format`](../../pyro/solver/grid.cuh#L18)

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:13](../../pyro/solver/grid_device.cuh#L13) | [`load()`](../../pyro/solver/grid_device.cuh#L12) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:25](../../pyro/solver/grid_device.cuh#L25) | [`load_uint()`](../../pyro/solver/grid_device.cuh#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `linear`

Linear texture object used for normalized samples.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:29](../../pyro/solver/grid_device.cuh#L29) | [`sample_linear()`](../../pyro/solver/grid_device.cuh#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:32](../../pyro/solver/grid_device.cuh#L32) | [`sample_curve()`](../../pyro/solver/grid_device.cuh#L32) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1842](../../pyro/solver/particles.cu#L1842) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `surface`

Surface object used for voxel stores.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:18](../../editor/render/interop.cu#L18) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:105](../../editor/render/interop.cu#L105) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:65](../../pyro/main.cu#L65) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:41](../../pyro/solver/grid_device.cuh#L41) | [`store()`](../../pyro/solver/grid_device.cuh#L38) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:55](../../pyro/solver/grid_device.cuh#L55) | [`store()`](../../pyro/solver/grid_device.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1602](../../pyro/solver/pressure.cu#L1602) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:58](../../pyro/solver/scene.cu#L58) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `size`

Field extent in texels.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:16](../../editor/render/interop.cu#L16) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:107](../../editor/render/interop.cu#L107) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:66](../../pyro/main.cu#L66) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:1041](../../pyro/solver/advection.cu#L1041) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:600](../../pyro/solver/collision.cu#L600) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:649](../../pyro/solver/collision.cu#L649) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:165](../../pyro/solver/diffusion.cu#L165) | [`Diffusion::apply()`](../../pyro/solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:146](../../pyro/solver/forces.cu#L146) | [`vorticity_confinement()`](../../pyro/solver/forces.cu#L95) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:407](../../pyro/solver/forces.cu#L407) | [`inject()`](../../pyro/solver/forces.cu#L400) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:650](../../pyro/solver/forces.cu#L650) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:18](../../pyro/solver/grid_device.cuh#L18) | [`load_clamped()`](../../pyro/solver/grid_device.cuh#L17) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:23](../../pyro/solver/grid_device.cuh#L23) | [`load_uint()`](../../pyro/solver/grid_device.cuh#L21) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:35](../../pyro/solver/grid_device.cuh#L35) | [`sample_offset()`](../../pyro/solver/grid_device.cuh#L34) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:53](../../pyro/solver/grid_device.cuh#L53) | [`store()`](../../pyro/solver/grid_device.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:267](../../pyro/solver/output.cu#L267) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:619](../../pyro/solver/output.cu#L619) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:942](../../pyro/solver/particles.cu#L942) | [`spawn_particles_kernel()`](../../pyro/solver/particles.cu#L377) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1175](../../pyro/solver/particles.cu#L1175) | [`update_particles_kernel()`](../../pyro/solver/particles.cu#L1136) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1641](../../pyro/solver/particles.cu#L1641) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1730](../../pyro/solver/particles.cu#L1730) | [`Particles::upload_gradients()`](../../pyro/solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:28](../../pyro/solver/pressure.cu#L28) | [`hourglass_filter()`](../../pyro/solver/pressure.cu#L17) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1554](../../pyro/solver/pressure.cu#L1554) | [`copy_pressure()`](../../pyro/solver/pressure.cu#L1552) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1559](../../pyro/solver/pressure.cu#L1559) | [`accumulate_pressure()`](../../pyro/solver/pressure.cu#L1557) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1682](../../pyro/solver/pressure.cu#L1682) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:58](../../pyro/solver/scene.cu#L58) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:96](../../pyro/solver/scene.cu#L96) | [`sample_shape_particles_kernel()`](../../pyro/solver/scene.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:65](../../pyro/solver/vorticles.cu#L65) | [`update_vorticles()`](../../pyro/solver/vorticles.cu#L46) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/vorticles.cu:352](../../pyro/solver/vorticles.cu#L352) | [`Vorticles::inject()`](../../pyro/solver/vorticles.cu#L351) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:75](../../pyro/solver/grid.cu#L75) | [`clear_values()`](../../pyro/solver/grid.cu#L68) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:81](../../pyro/solver/grid.cu#L81) | [`clear_field()`](../../pyro/solver/grid.cu#L80) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:86](../../pyro/solver/grid.cu#L86) | [`clear_field()`](../../pyro/solver/grid.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:57](../../pyro/solver/grid_device.cuh#L57) | [`image_atomic_or()`](../../pyro/solver/grid_device.cuh#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:123](../../pyro/solver/grid.cu#L123) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `size`

Logical extent of the linear word grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:227](../../pyro/solver/collision.cu#L227) | [`workgroup_collision()`](../../pyro/solver/collision.cu#L220) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:622](../../pyro/solver/collision.cu#L622) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/grid_device.cuh:57](../../pyro/solver/grid_device.cuh#L57) | [`image_atomic_or()`](../../pyro/solver/grid_device.cuh#L57) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:75](../../pyro/solver/grid.cu#L75) | [`clear_values()`](../../pyro/solver/grid.cu#L68) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:81](../../pyro/solver/grid.cu#L81) | [`clear_field()`](../../pyro/solver/grid.cu#L80) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:86](../../pyro/solver/grid.cu#L86) | [`clear_field()`](../../pyro/solver/grid.cu#L85) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [grid.cu:123](../../pyro/solver/grid.cu#L123) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1736](../../pyro/solver/particles.cu#L1736) | [`Particles::upload_gradients()`](../../pyro/solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1603](../../pyro/solver/pressure.cu#L1603) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:70](../../pyro/solver/scene.cu#L70) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:26](../../pyro/solver/grid.cu#L26) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L13) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:50](../../pyro/solver/grid.cu#L50) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:55](../../pyro/solver/grid.cu#L55) | [`FieldStorage::operator=()`](../../pyro/solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:65](../../pyro/solver/grid.cu#L65) | [`FieldStorage::~FieldStorage()`](../../pyro/solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `point`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:41](../../pyro/solver/grid.cu#L41) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:51](../../pyro/solver/grid.cu#L51) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:56](../../pyro/solver/grid.cu#L56) | [`FieldStorage::operator=()`](../../pyro/solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:62](../../pyro/solver/grid.cu#L62) | [`FieldStorage::~FieldStorage()`](../../pyro/solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `linear`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:46](../../pyro/solver/grid.cu#L46) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:52](../../pyro/solver/grid.cu#L52) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:57](../../pyro/solver/grid.cu#L57) | [`FieldStorage::operator=()`](../../pyro/solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:63](../../pyro/solver/grid.cu#L63) | [`FieldStorage::~FieldStorage()`](../../pyro/solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `surface`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:58](../../pyro/solver/scene.cu#L58) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:30](../../pyro/solver/grid.cu#L30) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L13) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:53](../../pyro/solver/grid.cu#L53) | [`FieldStorage::FieldStorage()`](../../pyro/solver/grid.cu#L49) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:58](../../pyro/solver/grid.cu#L58) | [`FieldStorage::operator=()`](../../pyro/solver/grid.cu#L54) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:64](../../pyro/solver/grid.cu#L64) | [`FieldStorage::~FieldStorage()`](../../pyro/solver/grid.cu#L61) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cuh:53](../../pyro/solver/grid.cuh#L53) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:79](../../pyro/main.cu#L79) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:804](../../pyro/node/runtime.cu#L804) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:992](../../pyro/solver/advection.cu#L992) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:630](../../pyro/solver/collision.cu#L630) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:163](../../pyro/solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../pyro/solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:630](../../pyro/solver/forces.cu#L630) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1641](../../pyro/solver/particles.cu#L1641) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1925](../../pyro/solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1840](../../pyro/solver/particles.cu#L1840) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1602](../../pyro/solver/pressure.cu#L1602) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:69](../../pyro/solver/solver.cu#L69) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:106](../../pyro/solver/grid.cu#L106) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `scalars`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:15](../../editor/render/interop.cu#L15) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:104](../../editor/render/interop.cu#L104) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:80](../../pyro/main.cu#L80) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:993](../../pyro/solver/advection.cu#L993) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:598](../../pyro/solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:163](../../pyro/solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../pyro/solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:631](../../pyro/solver/forces.cu#L631) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:664](../../pyro/solver/forces.cu#L664) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:605](../../pyro/solver/output.cu#L605) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1681](../../pyro/solver/particles.cu#L1681) | [`apply_particle_injection_kernel()`](../../pyro/solver/particles.cu#L1639) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1925](../../pyro/solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:107](../../pyro/solver/grid.cu#L107) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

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
    Grid(int3 size, ::cuda::stream_ref stream, ::cuda::device_memory_pool& pool, int upscale = 1);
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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:87](../../pyro/main.cu#L87) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:329](../../pyro/node/runtime.cu#L329) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:996](../../pyro/solver/advection.cu#L996) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×11 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:598](../../pyro/solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:618](../../pyro/solver/collision.cu#L618) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:640](../../pyro/solver/forces.cu#L640) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×7 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:614](../../pyro/solver/output.cu#L614) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1755](../../pyro/solver/particles.cu#L1755) | [`Particles::inject_volume()`](../../pyro/solver/particles.cu#L1747) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1603](../../pyro/solver/pressure.cu#L1603) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:97](../../pyro/solver/grid.cu#L97) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×17 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:1038](../../pyro/solver/advection.cu#L1038) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:599](../../pyro/solver/collision.cu#L599) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:647](../../pyro/solver/forces.cu#L647) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:615](../../pyro/solver/output.cu#L615) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1926](../../pyro/solver/particles.cu#L1926) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:98](../../pyro/solver/grid.cu#L98) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:128](../../pyro/solver/grid.cu#L128) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `upscaled_scalars`

Index 0 holds high-resolution simulation scalars. Index 1 serves as the alternate field and receives display output.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:15](../../editor/render/interop.cu#L15) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:104](../../editor/render/interop.cu#L104) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:83](../../pyro/main.cu#L83) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:1039](../../pyro/solver/advection.cu#L1039) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:600](../../pyro/solver/collision.cu#L600) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:163](../../pyro/solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../pyro/solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:648](../../pyro/solver/forces.cu#L648) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:616](../../pyro/solver/output.cu#L616) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1929](../../pyro/solver/particles.cu#L1929) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:111](../../pyro/solver/grid.cu#L111) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [grid.cu:129](../../pyro/solver/grid.cu#L129) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `state`

Current base fields. Velocity handles alternate at the end of each step.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:15](../../editor/render/interop.cu#L15) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:79](../../pyro/main.cu#L79) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:804](../../pyro/node/runtime.cu#L804) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:992](../../pyro/solver/advection.cu#L992) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:598](../../pyro/solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:163](../../pyro/solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../pyro/solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:631](../../pyro/solver/forces.cu#L631) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:663](../../pyro/solver/forces.cu#L663) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:605](../../pyro/solver/output.cu#L605) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1925](../../pyro/solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1632](../../pyro/solver/pressure.cu#L1632) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:93](../../pyro/solver/solver.cu#L93) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:106](../../pyro/solver/grid.cu#L106) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `next`

Alternate base fields used for velocity output, scalar extrapolation, and display scalars at different stages.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:15](../../editor/render/interop.cu#L15) | [`Interop::Interop()`](../../editor/render/interop.cu#L11) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/render/interop.cu:104](../../editor/render/interop.cu#L104) | [`Interop::publish()`](../../editor/render/interop.cu#L62) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/main.cu:83](../../pyro/main.cu#L83) | [`main()`](../../pyro/main.cu#L14) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/advection.cu:993](../../pyro/solver/advection.cu#L993) | [`Advection::apply()`](../../pyro/solver/advection.cu#L983) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:598](../../pyro/solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:630](../../pyro/solver/collision.cu#L630) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/diffusion.cu:163](../../pyro/solver/diffusion.cu#L163) | [`Diffusion::apply()`](../../pyro/solver/diffusion.cu#L161) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:630](../../pyro/solver/forces.cu#L630) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/output.cu:607](../../pyro/solver/output.cu#L607) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1925](../../pyro/solver/particles.cu#L1925) | [`Particles::inject_particles()`](../../pyro/solver/particles.cu#L1917) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1840](../../pyro/solver/particles.cu#L1840) | [`Particles::advance()`](../../pyro/solver/particles.cu#L1760) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1602](../../pyro/solver/pressure.cu#L1602) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:69](../../pyro/solver/solver.cu#L69) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>READ</strong></span> ×4 |
| [grid.cu:108](../../pyro/solver/grid.cu#L108) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `extra_divergence`

Source term added to the negative velocity divergence in the pressure right-hand side.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:634](../../pyro/solver/forces.cu#L634) | [`Forces::apply_sources()`](../../pyro/solver/forces.cu#L628) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1635](../../pyro/solver/pressure.cu#L1635) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:120](../../pyro/solver/grid.cu#L120) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:130](../../pyro/solver/grid.cu#L130) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `velocity_coarse`

Velocity reduced by a factor of four along each axis.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:661](../../pyro/solver/forces.cu#L661) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [grid.cu:121](../../pyro/solver/grid.cu#L121) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `vorticity_coarse`

Vertex curl computed on the reduced velocity grid.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/forces.cu:662](../../pyro/solver/forces.cu#L662) | [`Forces::apply_vorticity()`](../../pyro/solver/forces.cu#L660) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [grid.cu:122](../../pyro/solver/grid.cu#L122) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_groups`

One flag per 8 × 8 × 8 base-cell group.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:598](../../pyro/solver/collision.cu#L598) | [`Collision::extrapolate_scalars()`](../../pyro/solver/collision.cu#L593) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:610](../../pyro/solver/collision.cu#L610) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×6 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1636](../../pyro/solver/pressure.cu#L1636) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:123](../../pyro/solver/grid.cu#L123) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:131](../../pyro/solver/grid.cu#L131) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `collision_tiles`

An eight-bit group mask per 16 × 16 × 16 base-cell tile.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:611](../../pyro/solver/collision.cu#L611) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1637](../../pyro/solver/pressure.cu#L1637) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [grid.cu:124](../../pyro/solver/grid.cu#L124) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [grid.cu:132](../../pyro/solver/grid.cu#L132) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `storage`

Owns the CUDA arrays behind the base and optional upscaled field views.

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:106](../../pyro/solver/grid.cu#L106) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |

### `group_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:99](../../pyro/solver/grid.cu#L99) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `tile_storage`

| Source | Usage | Access |
| --- | --- | --- |
| [grid.cu:100](../../pyro/solver/grid.cu#L100) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `create_field()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/particles.cu:1732](../../pyro/solver/particles.cu#L1732) | [`Particles::upload_gradients()`](../../pyro/solver/particles.cu#L1724) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1573](../../pyro/solver/pressure.cu#L1573) | [`Pressure::Pressure()`](../../pyro/solver/pressure.cu#L1568) | <span style="color: #2383e2"><strong>CALL</strong></span> ×4 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1603](../../pyro/solver/pressure.cu#L1603) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/scene.cu:60](../../pyro/solver/scene.cu#L60) | [`Scene::upload_curves()`](../../pyro/solver/scene.cu#L53) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid.cu:106](../../pyro/solver/grid.cu#L106) | [`Grid::Grid()`](../../pyro/solver/grid.cu#L96) | <span style="color: #2383e2"><strong>CALL</strong></span> ×9 |

### `FieldStorage::FieldStorage()`

| Source | Usage | Calls |
| --- | --- | --- |
| [grid.cuh:52](../../pyro/solver/grid.cuh#L52) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `FieldStorage::operator=`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1606](../../pyro/solver/pressure.cu#L1606) | [`Pressure::project()`](../../pyro/solver/pressure.cu#L1588) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [grid.cuh:52](../../pyro/solver/grid.cuh#L52) | [`create_field()`](../../pyro/solver/grid.cuh#L51) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `FieldStorage::~FieldStorage()`

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

### `clear_values()`

| Source | Usage | Calls |
| --- | --- | --- |
| [grid.cu:81](../../pyro/solver/grid.cu#L81) | [`clear_field()`](../../pyro/solver/grid.cu#L80) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |
| [grid.cu:86](../../pyro/solver/grid.cu#L86) | [`clear_field()`](../../pyro/solver/grid.cu#L85) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×1 |

### `clear_field()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/collision.cu:610](../../pyro/solver/collision.cu#L610) | [`Collision::prepare()`](../../pyro/solver/collision.cu#L605) | <span style="color: #2383e2"><strong>CALL</strong></span> ×3 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/pressure.cu:1584](../../pyro/solver/pressure.cu#L1584) | [`Pressure::reset()`](../../pyro/solver/pressure.cu#L1581) | <span style="color: #2383e2"><strong>CALL</strong></span> ×2 |
| [grid.cu:127](../../pyro/solver/grid.cu#L127) | [`Grid::reset()`](../../pyro/solver/grid.cu#L126) | <span style="color: #2383e2"><strong>CALL</strong></span> ×5 |

### `Grid::Grid()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:14](../../pyro/solver/solver.cu#L14) | [`Solver::Solver()`](../../pyro/solver/solver.cu#L9) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `Grid::reset()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:24](../../pyro/solver/solver.cu#L24) | [`Solver::reset()`](../../pyro/solver/solver.cu#L21) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
