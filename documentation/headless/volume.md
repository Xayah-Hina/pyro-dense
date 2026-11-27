# Headless Volume Processing

Session requests processed scalars for rendering. The simulate command also processes the final scalar field when exporting solver data. VolumeProcess owns the output masks and modulation curves, reads the current solver fields, and writes to the alternate scalar fields on the solver stream. Playback supplies evaluated shape operations when the inputs change.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `OutputConfig`

Controls viewport scalar filtering, border ramps, ordered channel modulation, and density scaling.

Defaults are declared on the members of [`OutputConfig`](../../headless/volume_process.cuh#L12).

```cpp
struct OutputConfig {
    bool colored_smoke_mode{};

    // ============================================================================
    // Shape and Border Masks
    // ============================================================================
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
| [headless/volume_process.cu:585](../../headless/volume_process.cu#L585) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:361](../../headless/volume_process.cu#L361) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `border_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:523](../../headless/volume_process.cu#L523) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:353](../../headless/volume_process.cu#L353) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:339](../../headless/volume_process.cu#L339) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:338](../../headless/volume_process.cu#L338) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:346](../../headless/volume_process.cu#L346) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:344](../../headless/volume_process.cu#L344) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:341](../../headless/volume_process.cu#L341) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:340](../../headless/volume_process.cu#L340) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:349](../../headless/volume_process.cu#L349) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:347](../../headless/volume_process.cu#L347) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:343](../../headless/volume_process.cu#L343) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:342](../../headless/volume_process.cu#L342) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:352](../../headless/volume_process.cu#L352) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:525](../../headless/volume_process.cu#L525) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:350](../../headless/volume_process.cu#L350) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `volume_post_process`

Selects no filter (0), motion blur (1), sharpening (2), or dilation (3).

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:522](../../headless/volume_process.cu#L522) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:194](../../headless/volume_process.cu#L194) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `motionblur_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:527](../../headless/volume_process.cu#L527) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:210](../../headless/volume_process.cu#L210) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_box`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:529](../../headless/volume_process.cu#L529) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/volume_process.cu:220](../../headless/volume_process.cu#L220) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_gaussian`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:529](../../headless/volume_process.cu#L529) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/volume_process.cu:222](../../headless/volume_process.cu#L222) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:529](../../headless/volume_process.cu#L529) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [headless/volume_process.cu:221](../../headless/volume_process.cu#L221) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_sharpen`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:539](../../headless/volume_process.cu#L539) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:262](../../headless/volume_process.cu#L262) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `weight_dilate`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:540](../../headless/volume_process.cu#L540) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:323](../../headless/volume_process.cu#L323) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `dilate_softness`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:528](../../headless/volume_process.cu#L528) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:300](../../headless/volume_process.cu#L300) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:591](../../headless/volume_process.cu#L591) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:493](../../headless/volume_process.cu#L493) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:592](../../headless/volume_process.cu#L592) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:493](../../headless/volume_process.cu#L493) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_clamp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:593](../../headless/volume_process.cu#L593) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:493](../../headless/volume_process.cu#L493) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:596](../../headless/volume_process.cu#L596) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:494](../../headless/volume_process.cu#L494) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:597](../../headless/volume_process.cu#L597) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:494](../../headless/volume_process.cu#L494) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:594](../../headless/volume_process.cu#L594) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:495](../../headless/volume_process.cu#L495) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:595](../../headless/volume_process.cu#L595) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:495](../../headless/volume_process.cu#L495) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_temperature`

Scale used when mapping between temperature and a modulation coordinate.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:395](../../headless/volume_process.cu#L395) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `modulation_count`

Enabled slots are packed in evaluation order. Each authored slot still owns three texture rows. For slot `s`, the octave, source and mask ramps use rows `3*s`, `3*s + 1` and `3*s + 2`. Disabling an earlier slot preserves the later slot's curves. The runtime bakes authored curves during frame-zero initialization. [Output configuration](../../headless/volume_process.cu#L545) · [Frame-zero setup](../../headless/session.cpp#L213)

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:545](../../headless/volume_process.cu#L545) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:611](../../headless/volume_process.cu#L611) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:369](../../headless/volume_process.cu#L369) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:550](../../headless/volume_process.cu#L550) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:386](../../headless/volume_process.cu#L386) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:554](../../headless/volume_process.cu#L554) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:445](../../headless/volume_process.cu#L445) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:555](../../headless/volume_process.cu#L555) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:445](../../headless/volume_process.cu#L445) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:571](../../headless/volume_process.cu#L571) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:446](../../headless/volume_process.cu#L446) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_source`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:551](../../headless/volume_process.cu#L551) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:387](../../headless/volume_process.cu#L387) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:554](../../headless/volume_process.cu#L554) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:417](../../headless/volume_process.cu#L417) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:555](../../headless/volume_process.cu#L555) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:417](../../headless/volume_process.cu#L417) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:572](../../headless/volume_process.cu#L572) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:418](../../headless/volume_process.cu#L418) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:552](../../headless/volume_process.cu#L552) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:450](../../headless/volume_process.cu#L450) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:554](../../headless/volume_process.cu#L554) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:484](../../headless/volume_process.cu#L484) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_target_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:555](../../headless/volume_process.cu#L555) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:484](../../headless/volume_process.cu#L484) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_min_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:554](../../headless/volume_process.cu#L554) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:448](../../headless/volume_process.cu#L448) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_max_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:555](../../headless/volume_process.cu#L555) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:448](../../headless/volume_process.cu#L448) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_per_octave_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:99](../../headless/volume_process.cu#L99) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:570](../../headless/volume_process.cu#L570) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_position`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:83](../../headless/volume_process.cu#L83) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:562](../../headless/volume_process.cu#L562) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_size`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:98](../../headless/volume_process.cu#L98) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:563](../../headless/volume_process.cu#L563) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:98](../../headless/volume_process.cu#L98) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:564](../../headless/volume_process.cu#L564) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_octaves`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:87](../../headless/volume_process.cu#L87) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:565](../../headless/volume_process.cu#L565) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_seed`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:84](../../headless/volume_process.cu#L84) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:566](../../headless/volume_process.cu#L566) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_lacunarity`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:103](../../headless/volume_process.cu#L103) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:567](../../headless/volume_process.cu#L567) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_noise_gain`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:102](../../headless/volume_process.cu#L102) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:568](../../headless/volume_process.cu#L568) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `modulation_constant_amplitude`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:569](../../headless/volume_process.cu#L569) | [`VolumeProcess::configure()`](../../headless/volume_process.cu#L505) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [headless/volume_process.cu:388](../../headless/volume_process.cu#L388) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

## `OutputParameters`

Binds the scalar and velocity inputs, layered ramps, shape queries, and display output.

```cpp
struct OutputParameters {
    Field<Format::half4> x_input{};
    Field<Format::half4> velocity_input{};
    Field<Format::half4> x_output{};
    Field<Format::float1> curves_texture{};
    const DistanceOp* ops_masks{};
    int mask_count{};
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
| [headless/volume_process.cu:151](../../headless/volume_process.cu#L151) | [`OutputParameters::sample_input_tricubic()`](../../headless/volume_process.cu#L115) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/volume_process.cu:174](../../headless/volume_process.cu#L174) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×56 |
| [headless/volume_process.cu:619](../../headless/volume_process.cu#L619) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:210](../../headless/volume_process.cu#L210) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/volume_process.cu:620](../../headless/volume_process.cu#L620) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

Display scalar field at the requested output resolution.

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:497](../../headless/volume_process.cu#L497) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:621](../../headless/volume_process.cu#L621) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `curves_texture`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:99](../../headless/volume_process.cu#L99) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:418](../../headless/volume_process.cu#L418) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/volume_process.cu:622](../../headless/volume_process.cu#L622) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_masks`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:55](../../headless/volume_process.cu#L55) | [`OutputParameters::mask_distance()`](../../headless/volume_process.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:624](../../headless/volume_process.cu#L624) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `mask_count`

The active output mask has one operation per entry in the uploaded array. [Mask evaluation](../../headless/volume_process.cu#L54) · [Kernel dispatch](../../headless/volume_process.cu#L623)

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:57](../../headless/volume_process.cu#L57) | [`OutputParameters::mask_distance()`](../../headless/volume_process.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:625](../../headless/volume_process.cu#L625) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:213](../../headless/volume_process.cu#L213) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [headless/volume_process.cu:626](../../headless/volume_process.cu#L626) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:57](../../headless/volume_process.cu#L57) | [`OutputParameters::mask_distance()`](../../headless/volume_process.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:98](../../headless/volume_process.cu#L98) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:627](../../headless/volume_process.cu#L627) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:83](../../headless/volume_process.cu#L83) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [headless/volume_process.cu:185](../../headless/volume_process.cu#L185) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [headless/volume_process.cu:633](../../headless/volume_process.cu#L633) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [headless/volume_process.cu:83](../../headless/volume_process.cu#L83) | [`OutputParameters::modulation_noise()`](../../headless/volume_process.cu#L82) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [headless/volume_process.cu:54](../../headless/volume_process.cu#L54) | [`OutputParameters::mask_distance()`](../../headless/volume_process.cu#L45) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [headless/volume_process.cu:194](../../headless/volume_process.cu#L194) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>READ</strong></span> ×62 |
| [headless/volume_process.cu:628](../../headless/volume_process.cu#L628) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `OutputParameters::mask_distance()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/volume_process.cu:358](../../headless/volume_process.cu#L358) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::modulation_noise()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/volume_process.cu:391](../../headless/volume_process.cu#L391) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `OutputParameters::sample_input_tricubic()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/volume_process.cu:187](../../headless/volume_process.cu#L187) | [`mask()`](../../headless/volume_process.cu#L173) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/volume_process.cu:629](../../headless/volume_process.cu#L629) | [`VolumeProcess::process()`](../../headless/volume_process.cu#L607) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `VolumeProcess::process()`

The shared drawing path and the native field exporter request processed scalars for the selected state. The base pass writes to `grid.next.scalars`. When upscaling is enabled, the second pass writes to `grid.upscaled_scalars[1]` and reads either the base scalars (fast upscaler) or the simulated high-resolution scalars. [Frame rendering](../../headless/session.cpp#L171) · [Field export](../../headless/main.cpp#L119)

During rendering, the volume compute shader takes its pixel coordinates from `SV_DispatchThreadID` and passes them to the ray marcher for dithering. [Volume shader entry point](../../headless/render/shaders/volume.slang#L533)

| Source | Usage | Calls |
| --- | --- | --- |
| [headless/session.cpp:171](../../headless/session.cpp#L171) | [`Session::draw()`](../../headless/session.cpp#L170) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| [headless/main.cpp:119](../../headless/main.cpp#L119) | [`SimulateCommand::run()`](../../headless/main.cpp#L77) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

The session builds the render appearance from the evaluated graph and solver scene. It samples the smoke and flame gradients connected to the active Shading node. Layers 0 and 1 hold sampled colors. Layers 2 and 3 hold their prefix sums for high-quality interval sampling. The renderer uploads these layers when the colors change or the texture is recreated. [Gradient inputs](../../headless/session.cpp#L247) · [Texture upload](../../headless/render/renderer.cpp#L328) · [Smoke sampling](../../headless/render/shaders/volume_color.slang#L79)

A pure simulation session constructs the solver and output processor. It prepares appearance data when a renderer is requested. In a rendering session, volume-depth precomputation runs for shaded volumes, and a positive bloom intensity enables the six-level bloom chain. [Session initialization](../../headless/session.cpp#L18) · [Volume depth](../../headless/render/renderer.cpp#L456) · [Bloom](../../headless/render/renderer.cpp#L513)

With `--hdr 1`, the headless renderer samples every pixel of each exported frame. The `.rgba32f` file contains linear RGBA values before tone mapping. The PNG contains the post-processed result from the same samples. [Frame export](../../headless/main.cpp#L55) · [Linear readback](../../headless/render/image_output.cpp#L43)
