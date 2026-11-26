# Editor Volume Processing

The Windows editor filters raw scalars on demand before rendering or exporting a processed volume. It borrows the alternate scalar fields until the next solver step and issues work on the solver stream. Output mask shapes and modulation curves belong to the editor.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `OutputConfig`

Controls viewport scalar filtering, border ramps, ordered channel modulation, and density scaling.

Defaults are declared on the members of [`OutputConfig`](../../editor/runtime/volume_process.cuh#L15).

```cpp
struct OutputConfig {
    bool colored_smoke_mode{};

    // ============================================================================
    // Shape and Border Masks
    // ============================================================================
    int start_shapes{};
    int num_shapes{};
    bool show_masking_shapes{};
    float border_mask_ramp{1.0f};
    float x_minus_border{};
    float x_minus_width{};
    float x_plus_border{};
    float x_plus_width{};
    float y_minus_border{};
    float y_minus_width{};
    float y_plus_border{};
    float y_plus_width{};
    float z_minus_border{};
    float z_minus_width{};
    float z_plus_border{};
    float z_plus_width{};

    // ============================================================================
    // Volume Filters
    // ============================================================================
    int volume_post_process{};
    float motionblur_intensity{1.0f};
    float4 weight_box{1.0f, 0.0f, 0.0f, 0.0f};
    float4 weight_gaussian{};
    float4 weight_max{};
    float4 weight_sharpen{};
    float4 weight_dilate{};
    float dilate_softness{5.0f};

    // ============================================================================
    // Density and Temperature Settings
    // ============================================================================
    float smoke_density_scale{1.0f};
    float smoke_density_min{};
    float smoke_density_clamp{1.0f};
    float fuel_density_scale{};
    float fuel_density_min{0.049999997f};
    float flames_density_scale{1.0f};
    float flames_density_min{};
    float max_temperature{4400.0f};

    // ============================================================================
    // Channel Modulation
    // ============================================================================
    int modulation_count{};
    int4 modulation_source_combustion{};
    float4 modulation_source_min{};
    float4 modulation_source_max{};
    int4 modulation_source_ramp{};
    int4 modulation_mask_source{};
    float4 modulation_mask_min{};
    float4 modulation_mask_max{};
    int4 modulation_mask_ramp{};
    int4 modulation_target_combustion{};
    float4 modulation_target_mask_min{};
    float4 modulation_target_mask_max{};
    float4 modulation_min_intensity{};
    float4 modulation_max_intensity{};

    // ============================================================================
    // Modulation Noise
    // ============================================================================
    int4 modulation_per_octave_ramp{};
    float4 modulation_noise_position[4]{};
    float4 modulation_noise_size{};
    float4 modulation_noise_adv{};
    float4 modulation_noise_speed{};
    int4 modulation_noise_octaves{};
    int4 modulation_noise_seed{};
    float4 modulation_noise_lacunarity{};
    float4 modulation_noise_gain{};
    float4 modulation_constant_amplitude{};
};
```

### `colored_smoke_mode`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:638](../../editor/runtime/volume_process.cu#L638) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [editor/runtime/volume_process.cu:462](../../editor/runtime/volume_process.cu#L462) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:255](../../editor/runtime/scene_inputs.cu#L255) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [editor/runtime/volume_process.cu:154](../../editor/runtime/volume_process.cu#L154) | [`OutputParameters::mask_distance()`](../../editor/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [editor/runtime/volume_process.cu:620](../../editor/runtime/volume_process.cu#L620) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [editor/runtime/scene_inputs.cu:255](../../editor/runtime/scene_inputs.cu#L255) | [`SceneInputs::update()`](../../editor/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [editor/runtime/volume_process.cu:154](../../editor/runtime/volume_process.cu#L154) | [`OutputParameters::mask_distance()`](../../editor/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:621](../../editor/runtime/volume_process.cu#L621) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:458](../../editor/runtime/volume_process.cu#L458) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `show_masking_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:597](../../editor/runtime/volume_process.cu#L597) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `border_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:640](../../editor/runtime/volume_process.cu#L640) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:454](../../editor/runtime/volume_process.cu#L454) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:440](../../editor/runtime/volume_process.cu#L440) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:439](../../editor/runtime/volume_process.cu#L439) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:447](../../editor/runtime/volume_process.cu#L447) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:445](../../editor/runtime/volume_process.cu#L445) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:442](../../editor/runtime/volume_process.cu#L442) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:441](../../editor/runtime/volume_process.cu#L441) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:450](../../editor/runtime/volume_process.cu#L450) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:448](../../editor/runtime/volume_process.cu#L448) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:444](../../editor/runtime/volume_process.cu#L444) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:443](../../editor/runtime/volume_process.cu#L443) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:453](../../editor/runtime/volume_process.cu#L453) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:642](../../editor/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:451](../../editor/runtime/volume_process.cu#L451) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `volume_post_process`

Selects no filter (0), motion blur (1), sharpening (2), or dilation (3).

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:639](../../editor/runtime/volume_process.cu#L639) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:295](../../editor/runtime/volume_process.cu#L295) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `motionblur_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:644](../../editor/runtime/volume_process.cu#L644) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:311](../../editor/runtime/volume_process.cu#L311) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_box`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:646](../../editor/runtime/volume_process.cu#L646) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [editor/runtime/volume_process.cu:321](../../editor/runtime/volume_process.cu#L321) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_gaussian`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:646](../../editor/runtime/volume_process.cu#L646) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [editor/runtime/volume_process.cu:323](../../editor/runtime/volume_process.cu#L323) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_max`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:646](../../editor/runtime/volume_process.cu#L646) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [editor/runtime/volume_process.cu:322](../../editor/runtime/volume_process.cu#L322) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_sharpen`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:656](../../editor/runtime/volume_process.cu#L656) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:363](../../editor/runtime/volume_process.cu#L363) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `weight_dilate`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:657](../../editor/runtime/volume_process.cu#L657) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:424](../../editor/runtime/volume_process.cu#L424) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `dilate_softness`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:645](../../editor/runtime/volume_process.cu#L645) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:401](../../editor/runtime/volume_process.cu#L401) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:710](../../editor/runtime/volume_process.cu#L710) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:594](../../editor/runtime/volume_process.cu#L594) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:711](../../editor/runtime/volume_process.cu#L711) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:594](../../editor/runtime/volume_process.cu#L594) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_clamp`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:712](../../editor/runtime/volume_process.cu#L712) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:594](../../editor/runtime/volume_process.cu#L594) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:715](../../editor/runtime/volume_process.cu#L715) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:595](../../editor/runtime/volume_process.cu#L595) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:716](../../editor/runtime/volume_process.cu#L716) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:595](../../editor/runtime/volume_process.cu#L595) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:713](../../editor/runtime/volume_process.cu#L713) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:596](../../editor/runtime/volume_process.cu#L596) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:714](../../editor/runtime/volume_process.cu#L714) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:596](../../editor/runtime/volume_process.cu#L596) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_temperature`

Scale used when mapping between temperature and a modulation coordinate.

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:496](../../editor/runtime/volume_process.cu#L496) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `modulation_count`

Number of active modulation slots processed in order.

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:662](../../editor/runtime/volume_process.cu#L662) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:730](../../editor/runtime/volume_process.cu#L730) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:470](../../editor/runtime/volume_process.cu#L470) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:667](../../editor/runtime/volume_process.cu#L667) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:487](../../editor/runtime/volume_process.cu#L487) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_min`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:671](../../editor/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:546](../../editor/runtime/volume_process.cu#L546) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_max`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:672](../../editor/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:546](../../editor/runtime/volume_process.cu#L546) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:689](../../editor/runtime/volume_process.cu#L689) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:547](../../editor/runtime/volume_process.cu#L547) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_source`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:668](../../editor/runtime/volume_process.cu#L668) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:488](../../editor/runtime/volume_process.cu#L488) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:671](../../editor/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:518](../../editor/runtime/volume_process.cu#L518) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:672](../../editor/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:518](../../editor/runtime/volume_process.cu#L518) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:690](../../editor/runtime/volume_process.cu#L690) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:519](../../editor/runtime/volume_process.cu#L519) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:669](../../editor/runtime/volume_process.cu#L669) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:551](../../editor/runtime/volume_process.cu#L551) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:671](../../editor/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:585](../../editor/runtime/volume_process.cu#L585) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_target_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:672](../../editor/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:585](../../editor/runtime/volume_process.cu#L585) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_min_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:671](../../editor/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:549](../../editor/runtime/volume_process.cu#L549) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_max_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:672](../../editor/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:549](../../editor/runtime/volume_process.cu#L549) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_per_octave_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:200](../../editor/runtime/volume_process.cu#L200) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:688](../../editor/runtime/volume_process.cu#L688) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_position`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:184](../../editor/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:679](../../editor/runtime/volume_process.cu#L679) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_size`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:199](../../editor/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:680](../../editor/runtime/volume_process.cu#L680) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_adv`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:184](../../editor/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:681](../../editor/runtime/volume_process.cu#L681) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:199](../../editor/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:682](../../editor/runtime/volume_process.cu#L682) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_octaves`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:188](../../editor/runtime/volume_process.cu#L188) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:683](../../editor/runtime/volume_process.cu#L683) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_seed`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:185](../../editor/runtime/volume_process.cu#L185) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:684](../../editor/runtime/volume_process.cu#L684) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_lacunarity`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:204](../../editor/runtime/volume_process.cu#L204) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:685](../../editor/runtime/volume_process.cu#L685) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_gain`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:203](../../editor/runtime/volume_process.cu#L203) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:686](../../editor/runtime/volume_process.cu#L686) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_constant_amplitude`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:687](../../editor/runtime/volume_process.cu#L687) | [`VolumeProcess::configure()`](../../editor/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [editor/runtime/volume_process.cu:489](../../editor/runtime/volume_process.cu#L489) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `OutputParameters`

Binds the scalar and velocity inputs, layered ramps, shape queries, and display output.

```cpp
struct OutputParameters {
    Field<Format::half4> x_input{};
    Field<Format::half4> velocity_input{};
    Field<Format::half4> x_output{};
    Field<Format::float1> curves_texture{};
    const DistanceOp* ops_masks{};
    const Particle* part{};
    float dt{};
    float time_in_seconds{};
    float upscale{1.f};
    editor::OutputConfig config;

    __device__ __forceinline__ float shape_distance(float3 p, DistanceOp op, float3& extra_speed) const;
    __device__ __forceinline__ float mask_distance(float3 p) const;
    __device__ __forceinline__ float modulation_noise(int3 index, int i) const;
    __device__ __forceinline__ float4 sample_input_tricubic(float3 uvw, float3 resolution) const;
};
```

### `x_input`

Base or independently evolved upscaled scalar input.

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:252](../../editor/runtime/volume_process.cu#L252) | [`OutputParameters::sample_input_tricubic()`](../../editor/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [editor/runtime/volume_process.cu:275](../../editor/runtime/volume_process.cu#L275) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×56 |
| [editor/runtime/volume_process.cu:738](../../editor/runtime/volume_process.cu#L738) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:311](../../editor/runtime/volume_process.cu#L311) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [editor/runtime/volume_process.cu:739](../../editor/runtime/volume_process.cu#L739) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

Display scalar field at the requested output resolution.

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:603](../../editor/runtime/volume_process.cu#L603) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:740](../../editor/runtime/volume_process.cu#L740) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `curves_texture`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:200](../../editor/runtime/volume_process.cu#L200) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:519](../../editor/runtime/volume_process.cu#L519) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [editor/runtime/volume_process.cu:741](../../editor/runtime/volume_process.cu#L741) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_masks`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:155](../../editor/runtime/volume_process.cu#L155) | [`OutputParameters::mask_distance()`](../../editor/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:742](../../editor/runtime/volume_process.cu#L742) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:78](../../editor/runtime/volume_process.cu#L78) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [editor/runtime/volume_process.cu:743](../../editor/runtime/volume_process.cu#L743) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:314](../../editor/runtime/volume_process.cu#L314) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [editor/runtime/volume_process.cu:744](../../editor/runtime/volume_process.cu#L744) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:131](../../editor/runtime/volume_process.cu#L131) | [`OutputParameters::shape_distance()`](../../editor/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:199](../../editor/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:745](../../editor/runtime/volume_process.cu#L745) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:184](../../editor/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [editor/runtime/volume_process.cu:286](../../editor/runtime/volume_process.cu#L286) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [editor/runtime/volume_process.cu:751](../../editor/runtime/volume_process.cu#L751) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:184](../../editor/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../editor/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [editor/runtime/volume_process.cu:154](../../editor/runtime/volume_process.cu#L154) | [`OutputParameters::mask_distance()`](../../editor/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [editor/runtime/volume_process.cu:295](../../editor/runtime/volume_process.cu#L295) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×63 |
| [editor/runtime/volume_process.cu:746](../../editor/runtime/volume_process.cu#L746) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `OutputParameters::shape_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:157](../../editor/runtime/volume_process.cu#L157) | [`OutputParameters::mask_distance()`](../../editor/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::mask_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:459](../../editor/runtime/volume_process.cu#L459) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::modulation_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:492](../../editor/runtime/volume_process.cu#L492) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::sample_input_tricubic()`

| Source | Usage | Calls |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:288](../../editor/runtime/volume_process.cu#L288) | [`mask()`](../../editor/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [editor/runtime/volume_process.cu:747](../../editor/runtime/volume_process.cu#L747) | [`VolumeProcess::process()`](../../editor/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `VolumeProcess::process()`

The shared drawing path and the native field exporter request processed scalars for the selected state. The base pass writes to `grid.next.scalars`. When upscaling is enabled, the second pass writes to `grid.upscaled_scalars[1]` and reads either the base scalars (fast upscaler) or the simulated high-resolution scalars. [Frame rendering](../../editor/render/renderer.cpp#L296) · [Field export](../../editor/headless.cpp#L108)

During rendering, the volume compute shader takes its pixel coordinates from `SV_DispatchThreadID` and passes them to the ray marcher for dithering. [Volume shader entry point](../../editor/render/shaders/volume.slang#L842)
