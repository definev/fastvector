# End-to-End On-Screen Display Stress Test Report — Pixel 7a (90 Hz)

## 1. Environment & Measurement Protocol

- **Device:** Google Pixel 7a (Tensor G2 `GS201`, Android 17, `arm64-v8a`, **90 Hz** display = **11.11 ms/frame** budget, DPR `2.444`).
- **Timestamp:** 2026-12-19T01:15:47
- **4 On-Screen Configurations (`--release` AOT, ART `-m speed` for native Android):**
  1. `FastLottie Raster (default)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.raster()` (off-UI C/NEON + shared `FastLottieRasterCache`)
  2. `FastLottie Vector (GPU)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.vector()` (GPU Impeller + `FastLottiePictureCache`)
  3. `dotlottie-android 0.18.1`: Native Android Release · `DotLottieDrawable` on `ImageView` (C++/Rust ThorVG + Bitmap upload HWUI)
  4. `lottie-android 6.7.1 HW`: Native Android Release · `LottieAnimationView` (`RenderMode.HARDWARE`, Kotlin + Android HWUI GPU)
- **Measurement window:** 3s warmup + 10s steady-state (~900 frames @ 90 Hz), cooled down between runs (this run executed at `Thermal Status = 1`, `36.9–37.9 °C`).
- **Synchronized OS & framework metrics:** SurfaceFlinger delivered FPS & present gaps (`> 16.67 ms`), end-to-end FrameTiming / FrameMetrics (`UI`, `Raster/GPU`, `Total p50/p95`), total process CPU% (`/proc/<pid>/stat`, 100% = 1 full core), Total PSS & Graphics RAM (`dumpsys meminfo`), and Cold TTFF.

## 2. Results by Stress Scenario

### S1 — Chat Sticker Grid (16 unique, 4×4)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.46 / 4.85** | 1.10 | 2.12 | **0.1%** | **197.2%** | **285.1** | 143.0 |
| **FastLottie Vector (GPU)** | **89.0** *(FT)* | **15.75 / 22.81** | 11.98 | 9.40 | **87.8%** | **147.4%** | **259.4** | 155.3 |
| **dotlottie-android 0.18.1** | **79.6** *(SF)* | **10.89 / 17.08** | 14.09 | 1.63 | **47.1%** | **107.6%** | **139.3** | 66.7 |
| **lottie-android 6.7.1 HW** | **79.3** *(SF)* | **23.80 / 26.12** | 9.31 | 7.93 | **100.0%** | **139.4%** | **217.0** | 135.4 |

### S2 — Emoji Wall (24× shared tg_vicat_1)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.75 / 5.18** | 0.87 | 2.03 | **0.1%** | **67.5%** | **212.7** | 139.8 |
| **FastLottie Vector (GPU)** | **50.5** *(FT)* | **35.88 / 44.59** | 12.61 | 21.74 | **100.0%** | **155.9%** | **325.0** | 217.0 |
| **dotlottie-android 0.18.1** | **22.9** *(SF)* | **76.44 / 82.03** | 65.92 | 1.61 | **99.6%** | **109.4%** | **189.7** | 70.3 |
| **lottie-android 6.7.1 HW** | **32.3** *(SF)* | **98.36 / 108.83** | 28.99 | 30.64 | **100.0%** | **192.5%** | **320.3** | 218.3 |

### S3 — Full-Screen Hero (1× 380×380 dp)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.30 / 4.73** | 0.80 | 1.51 | **0.2%** | **89.9%** | **248.9** | 150.1 |
| **FastLottie Vector (GPU)** | **90.0** *(FT)* | **8.04 / 14.13** | 5.27 | 6.90 | **20.3%** | **102.5%** | **241.8** | 161.3 |
| **dotlottie-android 0.18.1** | **28.4** *(SF)* | **3.10 / 27.11** | 22.11 | 1.51 | **27.9%** | **75.1%** | **128.7** | 67.6 |
| **lottie-android 6.7.1 HW** | **77.4** *(SF)* | **25.03 / 25.61** | 4.18 | 12.69 | **100.0%** | **144.0%** | **270.9** | 207.2 |

### S4 — Continuous Scroll Feed (240 stickers, 600 dp/s)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **4.09 / 5.74** | 2.14 | 2.30 | **0.1%** | **196.5%** | **267.9** | 141.8 |
| **FastLottie Vector (GPU)** | **69.6** *(FT)* | **24.35 / 31.49** | 15.35 | 14.19 | **100.0%** | **154.9%** | **375.6** | 258.0 |
| **dotlottie-android 0.18.1** | **22.9** *(SF)* | **61.09 / 130.21** | 97.23 | 2.82 | **100.0%** | **115.9%** | **240.7** | 86.4 |
| **lottie-android 6.7.1 HW** | **37.7** *(SF)* | **76.85 / 89.91** | 34.93 | 19.28 | **100.0%** | **170.0%** | **457.7** | 212.2 |

### S5 — Cold Launch Storm (16 unique TTFF)

| Configuration | Load/Parse 16 files (ms) | Cold TTFF (ms) | Total PSS (MiB) | Graphics (MiB) | TTFF Notes |
| :--- | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster (default)** | **166.5** | 189.8 | 273.0 | 150.8 | Parallel compile on 4 workers + mount 16 widgets + first GPU raster frame |
| **FastLottie Vector (GPU)** | **133.4** | 161.3 | 247.4 | 158.7 | Parallel compile & scene prep on 4 workers + mount 16 widgets + first Impeller frame |
| **dotlottie-android 0.18.1** | **23.6** | 60.0 | 153.9 | 66.7 | Load reads JSON strings only; `DotLottieDrawable` parses/inits lazily on UI thread after first frame |
| **lottie-android 6.7.1 HW** | **127.0** | 305.8 | 241.3 | 126.0 | Parallel parse of 16 `LottieComposition`s (103ms) + mount & first frame draw (270ms) |

## 3. Quick Comparison: FPS / Frame p95 (ms) / CPU% / PSS (MiB)

| Scenario | `FastLottie Raster` | `FastLottie Vector` | `dotlottie-android 0.18.1` | `lottie-android 6.7.1` |
| :--- | :--- | :--- | :--- | :--- |
| **S1** Chat Sticker Grid | **90 FPS** · p95 `4.8ms` · CPU `197%` · `285 MiB` | **89 FPS** · p95 `22.8ms` · CPU `147%` · `259 MiB` | **80 FPS** · p95 `17.1ms` · CPU `108%` · `139 MiB` | **79 FPS** · p95 `26.1ms` · CPU `139%` · `217 MiB` |
| **S2** Emoji Wall | **90 FPS** · p95 `5.2ms` · CPU `68%` · `213 MiB` | **50 FPS** · p95 `44.6ms` · CPU `156%` · `325 MiB` | **23 FPS** · p95 `82.0ms` · CPU `109%` · `190 MiB` | **32 FPS** · p95 `108.8ms` · CPU `192%` · `320 MiB` |
| **S3** Full-Screen Hero | **90 FPS** · p95 `4.7ms` · CPU `90%` · `249 MiB` | **90 FPS** · p95 `14.1ms` · CPU `102%` · `242 MiB` | **28 FPS** · p95 `27.1ms` · CPU `75%` · `129 MiB` | **77 FPS** · p95 `25.6ms` · CPU `144%` · `271 MiB` |
| **S4** Continuous Scroll Feed | **90 FPS** · p95 `5.7ms` · CPU `196%` · `268 MiB` | **70 FPS** · p95 `31.5ms` · CPU `155%` · `376 MiB` | **23 FPS** · p95 `130.2ms` · CPU `116%` · `241 MiB` | **38 FPS** · p95 `89.9ms` · CPU `170%` · `458 MiB` |
| **S5** Cold Launch Storm | Load **`167ms`** · PSS `273 MiB` | Load **`133ms`** · PSS `247 MiB` | Load **`24ms`** · PSS `154 MiB` | Load **`127ms`** · PSS `241 MiB` |

> **FPS Note:** *(SF)* is measured from `dumpsys SurfaceFlinger --latency`; *(FT)* is computed from actual Flutter `FrameTiming` completions inside the 10.0s window (capped at 90.0 FPS). All 20 runs started at `Thermal Status = 1` (`36.9–37.9 °C`).
