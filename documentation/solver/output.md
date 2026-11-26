# Output

Writes display scalars from solver state through optional reconstruction, filtering, and modulation.

Counts cover direct field accesses and explicit initialization. Writes through a pointer or field view count as reads of the handle.

## `OutputConfig`

Controls viewport scalar filtering, border ramps, ordered channel modulation, and density scaling.

```cpp
struct OutputConfig {
    bool colored_smoke_mode{};

    // ============================================================================
    // Shape and Border Masks
    // ============================================================================
    int start_shapes{};
    int num_shapes{};
    bool show_masking_shapes{};
    float border_mask_ramp = 1.0f;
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
    float motionblur_intensity = 1.0f;
    float4 weight_box          = make_float4(1.0f, 0.0f, 0.0f, 0.0f);
    float4 weight_gaussian{};
    float4 weight_max{};
    float4 weight_sharpen{};
    float4 weight_dilate{};
    float dilate_softness     = 5.0f;

    // ============================================================================
    // Density and Temperature Settings
    // ============================================================================
    float smoke_density_scale = 1.0f;
    float smoke_density_min{};
    float smoke_density_clamp = 1.0f;
    float fuel_density_scale{};
    float fuel_density_min     = 0.049999997f;
    float flames_density_scale = 1.0f;
    float flames_density_min{};
    float max_temperature = 4400.0f;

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
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:750](../../pyro/node/runtime.cu#L750) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:194](../../pyro/node/schema.cu#L194) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:454](../../pyro/solver/output.cu#L454) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `start_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:733](../../pyro/node/runtime.cu#L733) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:451](../../pyro/solver/output.cu#L451) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `num_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:734](../../pyro/node/runtime.cu#L734) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:450](../../pyro/solver/output.cu#L450) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `show_masking_shapes`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:589](../../pyro/solver/output.cu#L589) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `border_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:196](../../pyro/node/schema.cu#L196) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:446](../../pyro/solver/output.cu#L446) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:432](../../pyro/solver/output.cu#L432) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:431](../../pyro/solver/output.cu#L431) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:439](../../pyro/solver/output.cu#L439) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `x_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:437](../../pyro/solver/output.cu#L437) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:434](../../pyro/solver/output.cu#L434) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:433](../../pyro/solver/output.cu#L433) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:442](../../pyro/solver/output.cu#L442) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `y_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:440](../../pyro/solver/output.cu#L440) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_border`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:436](../../pyro/solver/output.cu#L436) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_minus_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:435](../../pyro/solver/output.cu#L435) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_border`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:445](../../pyro/solver/output.cu#L445) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `z_plus_width`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:198](../../pyro/node/schema.cu#L198) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:443](../../pyro/solver/output.cu#L443) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `volume_post_process`

Selects no filter (0), motion blur (1), sharpening (2), or dilation (3).

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:195](../../pyro/node/schema.cu#L195) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:287](../../pyro/solver/output.cu#L287) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `motionblur_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:200](../../pyro/node/schema.cu#L200) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:303](../../pyro/solver/output.cu#L303) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_box`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:202](../../pyro/node/schema.cu#L202) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [output.cu:313](../../pyro/solver/output.cu#L313) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_gaussian`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:202](../../pyro/node/schema.cu#L202) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [output.cu:315](../../pyro/solver/output.cu#L315) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:202](../../pyro/node/schema.cu#L202) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |
| [output.cu:314](../../pyro/solver/output.cu#L314) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `weight_sharpen`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:212](../../pyro/node/schema.cu#L212) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:355](../../pyro/solver/output.cu#L355) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `weight_dilate`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:213](../../pyro/node/schema.cu#L213) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:416](../../pyro/solver/output.cu#L416) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `dilate_softness`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:201](../../pyro/node/schema.cu#L201) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:393](../../pyro/solver/output.cu#L393) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `smoke_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:742](../../pyro/node/runtime.cu#L742) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:586](../../pyro/solver/output.cu#L586) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:743](../../pyro/node/runtime.cu#L743) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:586](../../pyro/solver/output.cu#L586) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `smoke_density_clamp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:744](../../pyro/node/runtime.cu#L744) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:586](../../pyro/solver/output.cu#L586) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:747](../../pyro/node/runtime.cu#L747) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:587](../../pyro/solver/output.cu#L587) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `fuel_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:748](../../pyro/node/runtime.cu#L748) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:587](../../pyro/solver/output.cu#L587) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_scale`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:745](../../pyro/node/runtime.cu#L745) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:588](../../pyro/solver/output.cu#L588) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `flames_density_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:746](../../pyro/node/runtime.cu#L746) | [`Runtime::update_scene()`](../../pyro/node/runtime.cu#L206) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:588](../../pyro/solver/output.cu#L588) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `max_temperature`

Scale used when mapping between temperature and a modulation coordinate.

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:488](../../pyro/solver/output.cu#L488) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×10 |

### `modulation_count`

Number of active modulation slots processed in order.

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:218](../../pyro/node/schema.cu#L218) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:462](../../pyro/solver/output.cu#L462) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:223](../../pyro/node/schema.cu#L223) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:479](../../pyro/solver/output.cu#L479) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:227](../../pyro/node/schema.cu#L227) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:538](../../pyro/solver/output.cu#L538) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_source_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:228](../../pyro/node/schema.cu#L228) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:538](../../pyro/solver/output.cu#L538) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_source_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:245](../../pyro/node/schema.cu#L245) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:539](../../pyro/solver/output.cu#L539) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_source`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:224](../../pyro/node/schema.cu#L224) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:480](../../pyro/solver/output.cu#L480) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:227](../../pyro/node/schema.cu#L227) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:510](../../pyro/solver/output.cu#L510) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:228](../../pyro/node/schema.cu#L228) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:510](../../pyro/solver/output.cu#L510) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_mask_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:246](../../pyro/node/schema.cu#L246) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:511](../../pyro/solver/output.cu#L511) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_combustion`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:225](../../pyro/node/schema.cu#L225) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:543](../../pyro/solver/output.cu#L543) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_target_mask_min`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:227](../../pyro/node/schema.cu#L227) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:577](../../pyro/solver/output.cu#L577) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_target_mask_max`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:228](../../pyro/node/schema.cu#L228) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:577](../../pyro/solver/output.cu#L577) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_min_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:227](../../pyro/node/schema.cu#L227) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:541](../../pyro/solver/output.cu#L541) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |

### `modulation_max_intensity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:228](../../pyro/node/schema.cu#L228) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:541](../../pyro/solver/output.cu#L541) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_per_octave_ramp`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:244](../../pyro/node/schema.cu#L244) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:192](../../pyro/solver/output.cu#L192) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_position`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:235](../../pyro/node/schema.cu#L235) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_size`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:236](../../pyro/node/schema.cu#L236) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:191](../../pyro/solver/output.cu#L191) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_adv`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:237](../../pyro/node/schema.cu#L237) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_speed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:238](../../pyro/node/schema.cu#L238) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:191](../../pyro/solver/output.cu#L191) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_octaves`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:239](../../pyro/node/schema.cu#L239) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:180](../../pyro/solver/output.cu#L180) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_seed`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:240](../../pyro/node/schema.cu#L240) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:177](../../pyro/solver/output.cu#L177) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_lacunarity`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:241](../../pyro/node/schema.cu#L241) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:196](../../pyro/solver/output.cu#L196) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_noise_gain`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:242](../../pyro/node/schema.cu#L242) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:195](../../pyro/solver/output.cu#L195) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

### `modulation_constant_amplitude`

| Source | Usage | Access |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/schema.cu:243](../../pyro/node/schema.cu#L243) | [`SceneCompiler::compile_output()`](../../pyro/node/schema.cu#L190) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |
| [output.cu:481](../../pyro/solver/output.cu#L481) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |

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
    OutputConfig config;
};
```

### `x_input`

Base or independently evolved upscaled scalar input.

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:267](../../pyro/solver/output.cu#L267) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×63 |
| [output.cu:605](../../pyro/solver/output.cu#L605) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×3 |

### `velocity_input`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:303](../../pyro/solver/output.cu#L303) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×8 |
| [output.cu:606](../../pyro/solver/output.cu#L606) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `x_output`

Display scalar field at the requested output resolution.

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:595](../../pyro/solver/output.cu#L595) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:607](../../pyro/solver/output.cu#L607) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 · <span style="color: #d9730d"><strong>WRITE</strong></span> ×2 |

### `curves_texture`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:192](../../pyro/solver/output.cu#L192) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:511](../../pyro/solver/output.cu#L511) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [output.cu:608](../../pyro/solver/output.cu#L608) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `ops_masks`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:146](../../pyro/solver/output.cu#L146) | [`mask_get_masks_mask_noramp()`](../../pyro/solver/output.cu#L136) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:609](../../pyro/solver/output.cu#L609) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `part`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:69](../../pyro/solver/output.cu#L69) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×3 |
| [output.cu:610](../../pyro/solver/output.cu#L610) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `dt`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:306](../../pyro/solver/output.cu#L306) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×2 |
| [output.cu:611](../../pyro/solver/output.cu#L611) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `time_in_seconds`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:122](../../pyro/solver/output.cu#L122) | [`mask_signed_distance_distance_op()`](../../pyro/solver/output.cu#L28) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:191](../../pyro/solver/output.cu#L191) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:612](../../pyro/solver/output.cu#L612) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `upscale`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×1 |
| [output.cu:278](../../pyro/solver/output.cu#L278) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×5 |
| [output.cu:618](../../pyro/solver/output.cu#L618) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

### `config`

| Source | Usage | Access |
| --- | --- | --- |
| [output.cu:176](../../pyro/solver/output.cu#L176) | [`mask_get_noise_at()`](../../pyro/solver/output.cu#L174) | <span style="color: #2383e2"><strong>READ</strong></span> ×9 |
| [output.cu:287](../../pyro/solver/output.cu#L287) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>READ</strong></span> ×65 |
| [output.cu:613](../../pyro/solver/output.cu#L613) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>WRITE</strong></span> ×1 |

## Function and Kernel Calls

Counts are static call sites grouped by caller. Source links open the first site in each group.

### `mask_signed_distance_distance_op()`

| Source | Usage | Calls |
| --- | --- | --- |
| [output.cu:148](../../pyro/solver/output.cu#L148) | [`mask_get_masks_mask_noramp()`](../../pyro/solver/output.cu#L136) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `mask_get_masks_mask_noramp()`

| Source | Usage | Calls |
| --- | --- | --- |
| [output.cu:451](../../pyro/solver/output.cu#L451) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `mask_linearstep()`

| Source | Usage | Calls |
| --- | --- | --- |
| [output.cu:452](../../pyro/solver/output.cu#L452) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `mask_get_noise_at()`

| Source | Usage | Calls |
| --- | --- | --- |
| [output.cu:484](../../pyro/solver/output.cu#L484) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |

### `mask_sample_tricubic()`

| Source | Usage | Calls |
| --- | --- | --- |
| [output.cu:280](../../pyro/solver/output.cu#L280) | [`mask()`](../../pyro/solver/output.cu#L266) | <span style="color: #2383e2"><strong>CALL</strong></span> ×7 |

### `mask()`

| Source | Usage | Calls |
| --- | --- | --- |
| [output.cu:614](../../pyro/solver/output.cu#L614) | [`ScalarOutput::finalize()`](../../pyro/solver/output.cu#L603) | <span style="color: #d9730d"><strong>LAUNCH</strong></span> ×3 |

### `ScalarOutput::finalize()`

| Source | Usage | Calls |
| --- | --- | --- |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:54](../../pyro/node/runtime.cu#L54) | [`Runtime::Runtime()`](../../pyro/node/runtime.cu#L18) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:82](../../pyro/node/runtime.cu#L82) | [`Runtime::refresh()`](../../pyro/node/runtime.cu#L73) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/node/runtime.cu:109](../../pyro/node/runtime.cu#L109) | [`Runtime::advance()`](../../pyro/node/runtime.cu#L87) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
| <span style="color: #9065b0"><strong>EXTERNAL</strong></span> · [pyro/solver/solver.cu:90](../../pyro/solver/solver.cu#L90) | [`Solver::advance()`](../../pyro/solver/solver.cu#L33) | <span style="color: #2383e2"><strong>CALL</strong></span> ×1 |
