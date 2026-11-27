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
| [headless/runtime/volume_process.cu:583](../../headless/runtime/volume_process.cu#L583) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:351](../../headless/runtime/volume_process.cu#L351) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:269](../../headless/runtime/scene_inputs.cu#L269) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:44](../../headless/runtime/volume_process.cu#L44) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L35) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/runtime/volume_process.cu:501](../../headless/runtime/volume_process.cu#L501) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [headless/runtime/scene_inputs.cu:269](../../headless/runtime/scene_inputs.cu#L269) | [`SceneInputs::update()`](../../headless/runtime/scene_inputs.cu#L26) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:44](../../headless/runtime/volume_process.cu#L44) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L35) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:502](../../headless/runtime/volume_process.cu#L502) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:347](../../headless/runtime/volume_process.cu#L347) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `border_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:520](../../headless/runtime/volume_process.cu#L520) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:343](../../headless/runtime/volume_process.cu#L343) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:329](../../headless/runtime/volume_process.cu#L329) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:328](../../headless/runtime/volume_process.cu#L328) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:336](../../headless/runtime/volume_process.cu#L336) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:334](../../headless/runtime/volume_process.cu#L334) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:331](../../headless/runtime/volume_process.cu#L331) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:330](../../headless/runtime/volume_process.cu#L330) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:339](../../headless/runtime/volume_process.cu#L339) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:337](../../headless/runtime/volume_process.cu#L337) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:333](../../headless/runtime/volume_process.cu#L333) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:332](../../headless/runtime/volume_process.cu#L332) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:342](../../headless/runtime/volume_process.cu#L342) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:522](../../headless/runtime/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:340](../../headless/runtime/volume_process.cu#L340) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `volume_post_process`

Selects no filter (0), motion blur (1), sharpening (2), or dilation (3).

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:519](../../headless/runtime/volume_process.cu#L519) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `motionblur_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:524](../../headless/runtime/volume_process.cu#L524) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:200](../../headless/runtime/volume_process.cu#L200) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_box`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:526](../../headless/runtime/volume_process.cu#L526) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:210](../../headless/runtime/volume_process.cu#L210) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_gaussian`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:526](../../headless/runtime/volume_process.cu#L526) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:212](../../headless/runtime/volume_process.cu#L212) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:526](../../headless/runtime/volume_process.cu#L526) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/runtime/volume_process.cu:211](../../headless/runtime/volume_process.cu#L211) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_sharpen`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:536](../../headless/runtime/volume_process.cu#L536) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:252](../../headless/runtime/volume_process.cu#L252) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `weight_dilate`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:537](../../headless/runtime/volume_process.cu#L537) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:313](../../headless/runtime/volume_process.cu#L313) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `dilate_softness`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:525](../../headless/runtime/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:290](../../headless/runtime/volume_process.cu#L290) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:589](../../headless/runtime/volume_process.cu#L589) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:483](../../headless/runtime/volume_process.cu#L483) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:590](../../headless/runtime/volume_process.cu#L590) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:483](../../headless/runtime/volume_process.cu#L483) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_clamp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:591](../../headless/runtime/volume_process.cu#L591) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:483](../../headless/runtime/volume_process.cu#L483) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:594](../../headless/runtime/volume_process.cu#L594) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:484](../../headless/runtime/volume_process.cu#L484) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:595](../../headless/runtime/volume_process.cu#L595) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:484](../../headless/runtime/volume_process.cu#L484) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:592](../../headless/runtime/volume_process.cu#L592) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:485](../../headless/runtime/volume_process.cu#L485) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:593](../../headless/runtime/volume_process.cu#L593) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:485](../../headless/runtime/volume_process.cu#L485) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_temperature`

Scale used when mapping between temperature and a modulation coordinate.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:385](../../headless/runtime/volume_process.cu#L385) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `modulation_count`

Enabled slots are packed in evaluation order. Each authored slot still owns three texture rows. For slot `s`, the octave, source and mask ramps use rows `3*s`, `3*s + 1` and `3*s + 2`. Disabling an earlier slot preserves the later slot's curves. The runtime bakes authored curves during frame-zero initialization. [Output configuration](../../headless/runtime/volume_process.cu#L542) · [Frame-zero setup](../../headless/runtime/runtime.cu#L42)

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:542](../../headless/runtime/volume_process.cu#L542) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:609](../../headless/runtime/volume_process.cu#L609) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:359](../../headless/runtime/volume_process.cu#L359) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:547](../../headless/runtime/volume_process.cu#L547) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:376](../../headless/runtime/volume_process.cu#L376) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:551](../../headless/runtime/volume_process.cu#L551) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:435](../../headless/runtime/volume_process.cu#L435) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:552](../../headless/runtime/volume_process.cu#L552) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:435](../../headless/runtime/volume_process.cu#L435) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:568](../../headless/runtime/volume_process.cu#L568) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:436](../../headless/runtime/volume_process.cu#L436) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_source`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:548](../../headless/runtime/volume_process.cu#L548) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:377](../../headless/runtime/volume_process.cu#L377) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:551](../../headless/runtime/volume_process.cu#L551) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:407](../../headless/runtime/volume_process.cu#L407) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:552](../../headless/runtime/volume_process.cu#L552) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:407](../../headless/runtime/volume_process.cu#L407) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:569](../../headless/runtime/volume_process.cu#L569) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:408](../../headless/runtime/volume_process.cu#L408) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:549](../../headless/runtime/volume_process.cu#L549) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:440](../../headless/runtime/volume_process.cu#L440) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:551](../../headless/runtime/volume_process.cu#L551) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:474](../../headless/runtime/volume_process.cu#L474) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_target_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:552](../../headless/runtime/volume_process.cu#L552) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:474](../../headless/runtime/volume_process.cu#L474) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_min_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:551](../../headless/runtime/volume_process.cu#L551) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:438](../../headless/runtime/volume_process.cu#L438) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_max_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:552](../../headless/runtime/volume_process.cu#L552) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:438](../../headless/runtime/volume_process.cu#L438) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_per_octave_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:89](../../headless/runtime/volume_process.cu#L89) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:567](../../headless/runtime/volume_process.cu#L567) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_position`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:73](../../headless/runtime/volume_process.cu#L73) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:559](../../headless/runtime/volume_process.cu#L559) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_size`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:88](../../headless/runtime/volume_process.cu#L88) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:560](../../headless/runtime/volume_process.cu#L560) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:88](../../headless/runtime/volume_process.cu#L88) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:561](../../headless/runtime/volume_process.cu#L561) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_octaves`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:77](../../headless/runtime/volume_process.cu#L77) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:562](../../headless/runtime/volume_process.cu#L562) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_seed`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:74](../../headless/runtime/volume_process.cu#L74) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:563](../../headless/runtime/volume_process.cu#L563) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_lacunarity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:93](../../headless/runtime/volume_process.cu#L93) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:564](../../headless/runtime/volume_process.cu#L564) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_gain`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:92](../../headless/runtime/volume_process.cu#L92) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:565](../../headless/runtime/volume_process.cu#L565) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_constant_amplitude`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:566](../../headless/runtime/volume_process.cu#L566) | [`VolumeProcess::configure()`](../../headless/runtime/volume_process.cu#L495) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/runtime/volume_process.cu:378](../../headless/runtime/volume_process.cu#L378) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
    headless::OutputConfig config;

    __device__ __forceinline__ float mask_distance(float3 p) const;
    __device__ __forceinline__ float modulation_noise(int3 index, int i) const;
    __device__ __forceinline__ float4 sample_input_tricubic(float3 uvw, float3 resolution) const;
};
```

### `x_input`

Base or independently evolved upscaled scalar input.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:141](../../headless/runtime/volume_process.cu#L141) | [`OutputParameters::sample_input_tricubic()`](../../headless/runtime/volume_process.cu#L105) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/runtime/volume_process.cu:164](../../headless/runtime/volume_process.cu#L164) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×56 |
| [headless/runtime/volume_process.cu:617](../../headless/runtime/volume_process.cu#L617) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:200](../../headless/runtime/volume_process.cu#L200) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/runtime/volume_process.cu:618](../../headless/runtime/volume_process.cu#L618) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

Display scalar field at the requested output resolution.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:487](../../headless/runtime/volume_process.cu#L487) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:619](../../headless/runtime/volume_process.cu#L619) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `curves_texture`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:89](../../headless/runtime/volume_process.cu#L89) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:408](../../headless/runtime/volume_process.cu#L408) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/runtime/volume_process.cu:620](../../headless/runtime/volume_process.cu#L620) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_masks`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:45](../../headless/runtime/volume_process.cu#L45) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L35) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:621](../../headless/runtime/volume_process.cu#L621) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:47](../../headless/runtime/volume_process.cu#L47) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L35) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:622](../../headless/runtime/volume_process.cu#L622) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:203](../../headless/runtime/volume_process.cu#L203) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/runtime/volume_process.cu:623](../../headless/runtime/volume_process.cu#L623) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:47](../../headless/runtime/volume_process.cu#L47) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L35) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:88](../../headless/runtime/volume_process.cu#L88) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:624](../../headless/runtime/volume_process.cu#L624) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:73](../../headless/runtime/volume_process.cu#L73) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/runtime/volume_process.cu:175](../../headless/runtime/volume_process.cu#L175) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [headless/runtime/volume_process.cu:630](../../headless/runtime/volume_process.cu#L630) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:73](../../headless/runtime/volume_process.cu#L73) | [`OutputParameters::modulation_noise()`](../../headless/runtime/volume_process.cu#L72) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/runtime/volume_process.cu:44](../../headless/runtime/volume_process.cu#L44) | [`OutputParameters::mask_distance()`](../../headless/runtime/volume_process.cu#L35) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [headless/runtime/volume_process.cu:184](../../headless/runtime/volume_process.cu#L184) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>READ</strong></span> ×62 |
| [headless/runtime/volume_process.cu:625](../../headless/runtime/volume_process.cu#L625) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `OutputParameters::mask_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:348](../../headless/runtime/volume_process.cu#L348) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::modulation_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:381](../../headless/runtime/volume_process.cu#L381) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::sample_input_tricubic()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:177](../../headless/runtime/volume_process.cu#L177) | [`mask()`](../../headless/runtime/volume_process.cu#L163) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/runtime/volume_process.cu:626](../../headless/runtime/volume_process.cu#L626) | [`VolumeProcess::process()`](../../headless/runtime/volume_process.cu#L605) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `VolumeProcess::process()`

The shared drawing path and the native field exporter request processed scalars for the selected state. The base pass writes to `grid.next.scalars`. When upscaling is enabled, the second pass writes to `grid.upscaled_scalars[1]` and reads either the base scalars (fast upscaler) or the simulated high-resolution scalars. [Frame rendering](../../headless/render/renderer.cpp#L297) · [Field export](../../headless/runtime/runtime.cu#L208)

During rendering, the volume compute shader takes its pixel coordinates from `SV_DispatchThreadID` and passes them to the ray marcher for dithering. [Volume shader entry point](../../headless/render/shaders/volume.slang#L749)

| Source | Usage | Calls |
| --- | --- | --- |
| - | - | - |

The renderer takes smoke and flame gradients from the active Shading node. Layers 0 and 1 hold sampled colors. Layers 2 and 3 hold their prefix sums for high-quality interval sampling. The renderer uploads these layers when the colors change or the texture is recreated. [Gradient inputs](../../headless/runtime/runtime.cu#L250) · [Texture upload](../../headless/render/renderer.cpp#L360) · [Smoke sampling](../../headless/render/shaders/volume.slang#L277)

A pure simulation session constructs the solver and output processor. It prepares appearance data when a renderer is requested. In a rendering session, volume-depth precomputation runs for shaded volumes, and a positive bloom intensity enables the six-level bloom chain. [Session initialization](../../headless/session.cpp#L16) · [Volume depth](../../headless/render/renderer.cpp#L488) · [Bloom](../../headless/render/renderer.cpp#L545)
