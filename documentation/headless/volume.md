# Headless Volume Processing

The headless runtime filters raw scalars on demand before rendering or exporting a processed volume. It borrows the alternate scalar fields until the next solver step and issues work on the solver stream. Output mask shapes and modulation curves belong to the headless runtime.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `OutputConfig`

Controls viewport scalar filtering, border ramps, ordered channel modulation, and density scaling.

Defaults are declared on the members of [`OutputConfig`](../../headless/runtime/volume_process.cuh#L15).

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
| [headless/runtime/volume_process.cu:638](../../headless/runtime/volume_process.cu#L638) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:462](../../headless/runtime/volume_process.cu#L462) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:255](../../headless/runtime/scene_inputs.cu#L255) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:154](../../headless/runtime/volume_process.cu#L154) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/runtime/volume_process.cu:620](../../headless/runtime/volume_process.cu#L620) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:255](../../headless/runtime/scene_inputs.cu#L255) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:154](../../headless/runtime/volume_process.cu#L154) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:621](../../headless/runtime/volume_process.cu#L621) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:458](../../headless/runtime/volume_process.cu#L458) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `show_masking_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:597](../../headless/runtime/volume_process.cu#L597) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `border_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:640](../../headless/runtime/volume_process.cu#L640) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:454](../../headless/runtime/volume_process.cu#L454) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:440](../../headless/runtime/volume_process.cu#L440) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:439](../../headless/runtime/volume_process.cu#L439) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:447](../../headless/runtime/volume_process.cu#L447) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:445](../../headless/runtime/volume_process.cu#L445) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:442](../../headless/runtime/volume_process.cu#L442) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:441](../../headless/runtime/volume_process.cu#L441) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:450](../../headless/runtime/volume_process.cu#L450) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:448](../../headless/runtime/volume_process.cu#L448) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:444](../../headless/runtime/volume_process.cu#L444) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:443](../../headless/runtime/volume_process.cu#L443) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:453](../../headless/runtime/volume_process.cu#L453) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:642](../../headless/runtime/volume_process.cu#L642) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:451](../../headless/runtime/volume_process.cu#L451) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `volume_post_process`

Selects no filter (0), motion blur (1), sharpening (2), or dilation (3).

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:639](../../headless/runtime/volume_process.cu#L639) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:295](../../headless/runtime/volume_process.cu#L295) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `motionblur_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:644](../../headless/runtime/volume_process.cu#L644) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:311](../../headless/runtime/volume_process.cu#L311) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_box`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:646](../../headless/runtime/volume_process.cu#L646) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:321](../../headless/runtime/volume_process.cu#L321) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_gaussian`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:646](../../headless/runtime/volume_process.cu#L646) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:323](../../headless/runtime/volume_process.cu#L323) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:646](../../headless/runtime/volume_process.cu#L646) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:322](../../headless/runtime/volume_process.cu#L322) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_sharpen`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:656](../../headless/runtime/volume_process.cu#L656) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:363](../../headless/runtime/volume_process.cu#L363) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `weight_dilate`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:657](../../headless/runtime/volume_process.cu#L657) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:424](../../headless/runtime/volume_process.cu#L424) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `dilate_softness`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:645](../../headless/runtime/volume_process.cu#L645) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:401](../../headless/runtime/volume_process.cu#L401) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:710](../../headless/runtime/volume_process.cu#L710) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:594](../../headless/runtime/volume_process.cu#L594) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:711](../../headless/runtime/volume_process.cu#L711) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:594](../../headless/runtime/volume_process.cu#L594) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_clamp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:712](../../headless/runtime/volume_process.cu#L712) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:594](../../headless/runtime/volume_process.cu#L594) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:715](../../headless/runtime/volume_process.cu#L715) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:595](../../headless/runtime/volume_process.cu#L595) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:716](../../headless/runtime/volume_process.cu#L716) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:595](../../headless/runtime/volume_process.cu#L595) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:713](../../headless/runtime/volume_process.cu#L713) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:596](../../headless/runtime/volume_process.cu#L596) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:714](../../headless/runtime/volume_process.cu#L714) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:596](../../headless/runtime/volume_process.cu#L596) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_temperature`

Scale used when mapping between temperature and a modulation coordinate.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:496](../../headless/runtime/volume_process.cu#L496) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `modulation_count`

Number of active modulation slots processed in order.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:662](../../headless/runtime/volume_process.cu#L662) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:730](../../headless/runtime/volume_process.cu#L730) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:470](../../headless/runtime/volume_process.cu#L470) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:667](../../headless/runtime/volume_process.cu#L667) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:487](../../headless/runtime/volume_process.cu#L487) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:671](../../headless/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:546](../../headless/runtime/volume_process.cu#L546) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:672](../../headless/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:546](../../headless/runtime/volume_process.cu#L546) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:689](../../headless/runtime/volume_process.cu#L689) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:547](../../headless/runtime/volume_process.cu#L547) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_source`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:668](../../headless/runtime/volume_process.cu#L668) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:488](../../headless/runtime/volume_process.cu#L488) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:671](../../headless/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:518](../../headless/runtime/volume_process.cu#L518) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:672](../../headless/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:518](../../headless/runtime/volume_process.cu#L518) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:690](../../headless/runtime/volume_process.cu#L690) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:519](../../headless/runtime/volume_process.cu#L519) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:669](../../headless/runtime/volume_process.cu#L669) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:551](../../headless/runtime/volume_process.cu#L551) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:671](../../headless/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:585](../../headless/runtime/volume_process.cu#L585) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_target_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:672](../../headless/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:585](../../headless/runtime/volume_process.cu#L585) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_min_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:671](../../headless/runtime/volume_process.cu#L671) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:549](../../headless/runtime/volume_process.cu#L549) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_max_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:672](../../headless/runtime/volume_process.cu#L672) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:549](../../headless/runtime/volume_process.cu#L549) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_per_octave_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:200](../../headless/runtime/volume_process.cu#L200) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:688](../../headless/runtime/volume_process.cu#L688) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_position`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:679](../../headless/runtime/volume_process.cu#L679) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_size`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:199](../../headless/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:680](../../headless/runtime/volume_process.cu#L680) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_adv`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:681](../../headless/runtime/volume_process.cu#L681) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:199](../../headless/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:682](../../headless/runtime/volume_process.cu#L682) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_octaves`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:188](../../headless/runtime/volume_process.cu#L188) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:683](../../headless/runtime/volume_process.cu#L683) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_seed`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:185](../../headless/runtime/volume_process.cu#L185) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:684](../../headless/runtime/volume_process.cu#L684) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_lacunarity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:204](../../headless/runtime/volume_process.cu#L204) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:685](../../headless/runtime/volume_process.cu#L685) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_gain`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:203](../../headless/runtime/volume_process.cu#L203) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:686](../../headless/runtime/volume_process.cu#L686) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_constant_amplitude`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:687](../../headless/runtime/volume_process.cu#L687) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L614) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:489](../../headless/runtime/volume_process.cu#L489) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
| [headless/runtime/volume_process.cu:252](../../headless/runtime/volume_process.cu#L252) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L216) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/runtime/volume_process.cu:275](../../headless/runtime/volume_process.cu#L275) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×56 |
| [headless/runtime/volume_process.cu:738](../../headless/runtime/volume_process.cu#L738) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:311](../../headless/runtime/volume_process.cu#L311) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/runtime/volume_process.cu:739](../../headless/runtime/volume_process.cu#L739) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

Display scalar field at the requested output resolution.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:603](../../headless/runtime/volume_process.cu#L603) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:740](../../headless/runtime/volume_process.cu#L740) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `curves_texture`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:200](../../headless/runtime/volume_process.cu#L200) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:519](../../headless/runtime/volume_process.cu#L519) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/runtime/volume_process.cu:741](../../headless/runtime/volume_process.cu#L741) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_masks`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:155](../../headless/runtime/volume_process.cu#L155) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:742](../../headless/runtime/volume_process.cu#L742) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:78](../../headless/runtime/volume_process.cu#L78) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [headless/runtime/volume_process.cu:743](../../headless/runtime/volume_process.cu#L743) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:314](../../headless/runtime/volume_process.cu#L314) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/runtime/volume_process.cu:744](../../headless/runtime/volume_process.cu#L744) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:131](../../headless/runtime/volume_process.cu#L131) | [`OutputParameters::shape_distance()`](../../headless/runtime/volume_process.cu#L37) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:199](../../headless/runtime/volume_process.cu#L199) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:745](../../headless/runtime/volume_process.cu#L745) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:286](../../headless/runtime/volume_process.cu#L286) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [headless/runtime/volume_process.cu:751](../../headless/runtime/volume_process.cu#L751) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L182) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [headless/runtime/volume_process.cu:154](../../headless/runtime/volume_process.cu#L154) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [headless/runtime/volume_process.cu:295](../../headless/runtime/volume_process.cu#L295) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>READ</strong></span> ×63 |
| [headless/runtime/volume_process.cu:746](../../headless/runtime/volume_process.cu#L746) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `OutputParameters::shape_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:157](../../headless/runtime/volume_process.cu#L157) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L145) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::mask_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:459](../../headless/runtime/volume_process.cu#L459) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::modulation_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:492](../../headless/runtime/volume_process.cu#L492) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::sample_input_tricubic()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:288](../../headless/runtime/volume_process.cu#L288) | [`mask()`](../../headless/runtime/volume_process.cu#L274) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:747](../../headless/runtime/volume_process.cu#L747) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L726) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `VolumeProcess::process()`

The shared drawing path and the native field exporter request processed scalars for the selected state. The base pass writes to `grid.next.scalars`. When upscaling is enabled, the second pass writes to `grid.upscaled_scalars[1]` and reads either the base scalars (fast upscaler) or the simulated high-resolution scalars. [Frame rendering](../../headless/render/renderer.cpp#L296) · [Field export](../../headless/runtime/runtime.cu#L207)

During rendering, the volume compute shader takes its pixel coordinates from `SV_DispatchThreadID` and passes them to the ray marcher for dithering. [Volume shader entry point](../../headless/render/shaders/volume.slang#L842)
