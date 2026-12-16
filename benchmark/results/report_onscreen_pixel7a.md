# End-to-End On-Screen Display Stress Test Report — Pixel 7a (90 Hz)

## 1. Environment & Measurement Protocol

- **Device:** Google Pixel 7a (Tensor G2 `GS201`, Android 17, `arm64-v8a`, **90 Hz** display = **11.11 ms/frame** budget, DPR `2.444`).
- **Timestamp:** 2026-12-16T18:04:06
- **4 On-Screen Configurations (`--release` AOT, ART `-m speed` for native Android):**
  1. `FastLottie Raster (default)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.raster()` (off-UI C/NEON + shared `FastLottieRasterCache`)
  2. `FastLottie Vector (GPU)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.vector()` (GPU Impeller + `FastLottiePictureCache`)
  3. `dotlottie-android 0.18.1`: Native Android Release · `DotLottieDrawable` on `ImageView` (C++/Rust ThorVG + Bitmap upload HWUI)
  4. `lottie-android 6.7.1 HW`: Native Android Release · `LottieAnimationView` (`RenderMode.HARDWARE`, Kotlin + Android HWUI GPU)
- **Measurement window:** 3s warmup + 10s steady-state (~900 frames @ 90 Hz), cooled down to `Thermal Status = 0` between runs.
- **Synchronized OS & framework metrics:** SurfaceFlinger delivered FPS & present gaps (`> 16.67 ms`), end-to-end FrameTiming / FrameMetrics (`UI`, `Raster/GPU`, `Total p50/p95`), total process CPU% (`/proc/<pid>/stat`, 100% = 1 full core), Total PSS & Graphics RAM (`dumpsys meminfo`), and Cold TTFF.

## 2. Results by Stress Scenario

### S1 — Chat Sticker Grid (16 unique, 4×4)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.52 / 4.96** | 1.24 | 1.86 | **0.2%** | **190.6%** | **275.2** | 143.9 |
| **FastLottie Vector (GPU)** | **90.0** *(FT)* | **14.97 / 21.82** | 11.77 | 8.89 | **83.8%** | **141.0%** | **256.4** | 157.6 |
| **dotlottie-android 0.18.1** | **79.8** *(SF)* | **11.08 / 17.32** | 14.54 | 1.49 | **49.7%** | **105.4%** | **151.2** | 66.7 |
| **lottie-android 6.7.1 HW** | **78.5** *(SF)* | **23.85 / 25.49** | 9.22 | 7.97 | **100.0%** | **135.9%** | **220.4** | 129.4 |

### S2 — Emoji Wall (24× shared tg_vicat_1)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.66 / 5.25** | 1.00 | 2.14 | **0.0%** | **66.4%** | **201.2** | 129.8 |
| **FastLottie Vector (GPU)** | **53.6** *(FT)* | **34.25 / 41.98** | 12.52 | 20.15 | **100.0%** | **166.9%** | **330.2** | 227.1 |
| **dotlottie-android 0.18.1** | **22.2** *(SF)* | **79.70 / 87.77** | 62.07 | 1.59 | **100.0%** | **110.0%** | **191.2** | 74.0 |
| **lottie-android 6.7.1 HW** | **34.5** *(SF)* | **91.69 / 101.44** | 26.87 | 28.42 | **100.0%** | **193.5%** | **308.7** | 205.6 |

### S3 — Full-Screen Hero (1× 380×380 dp)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.42 / 5.51** | 1.08 | 1.55 | **0.1%** | **92.5%** | **242.3** | 153.6 |
| **FastLottie Vector (GPU)** | **90.0** *(FT)* | **7.77 / 14.34** | 7.25 | 6.57 | **23.2%** | **99.7%** | **237.4** | 161.6 |
| **dotlottie-android 0.18.1** | **28.4** *(SF)* | **4.92 / 27.31** | 22.21 | 1.42 | **49.2%** | **74.9%** | **122.7** | 67.6 |
| **lottie-android 6.7.1 HW** | **76.8** *(SF)* | **25.07 / 25.86** | 4.09 | 12.70 | **99.9%** | **143.0%** | **259.4** | 203.4 |

### S4 — Continuous Scroll Feed (240 stickers, 600 dp/s)

| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **4.87 / 6.61** | 2.61 | 2.54 | **0.2%** | **195.2%** | **281.3** | 156.4 |
| **FastLottie Vector (GPU)** | **69.9** *(FT)* | **24.29 / 32.19** | 16.24 | 14.02 | **100.0%** | **156.5%** | **378.0** | 258.7 |
| **dotlottie-android 0.18.1** | **24.1** *(SF)* | **59.60 / 125.46** | 91.12 | 2.73 | **100.0%** | **115.8%** | **246.1** | 90.4 |
| **lottie-android 6.7.1 HW** | **37.8** *(SF)* | **76.18 / 88.99** | 34.58 | 19.36 | **100.0%** | **170.2%** | **449.0** | 203.0 |

### S5 — Cold Launch Storm (16 unique TTFF)

| Configuration | Load/Parse 16 files (ms) | Cold TTFF (ms) | Total PSS (MiB) | Graphics (MiB) | TTFF Notes |
| :--- | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster (default)** | **116.4** | 124.3 | 257.4 | 144.4 | Parallel compile on 4 workers + mount 16 widgets + first GPU raster frame |
| **FastLottie Vector (GPU)** | **110.2** | 133.8 | 247.8 | 157.4 | Parallel compile & scene prep on 4 workers + mount 16 widgets + first Impeller frame |
| **dotlottie-android 0.18.1** | **27.3** | 56.5 | 156.5 | 66.7 | Load reads JSON strings only; `DotLottieDrawable` parses/inits lazily on UI thread after first frame |
| **lottie-android 6.7.1 HW** | **103.1** | 269.9 | 250.7 | 125.6 | Parallel parse of 16 `LottieComposition`s (103ms) + mount & first frame draw (270ms) |

## 3. Quick Comparison: FPS / Frame p95 (ms) / CPU% / PSS (MiB)

| Scenario | `FastLottie Raster` | `FastLottie Vector` | `dotlottie-android 0.18.1` | `lottie-android 6.7.1` |
| :--- | :--- | :--- | :--- | :--- |
| **S1** Chat Sticker Grid | **90 FPS** · p95 `5.0ms` · CPU `191%` · `275 MiB` | **90 FPS** · p95 `21.8ms` · CPU `141%` · `256 MiB` | **80 FPS** · p95 `17.3ms` · CPU `105%` · `151 MiB` | **78 FPS** · p95 `25.5ms` · CPU `136%` · `220 MiB` |
| **S2** Emoji Wall | **90 FPS** · p95 `5.3ms` · CPU `66%` · `201 MiB` | **54 FPS** · p95 `42.0ms` · CPU `167%` · `330 MiB` | **22 FPS** · p95 `87.8ms` · CPU `110%` · `191 MiB` | **34 FPS** · p95 `101.4ms` · CPU `194%` · `309 MiB` |
| **S3** Full-Screen Hero | **90 FPS** · p95 `5.5ms` · CPU `92%` · `242 MiB` | **90 FPS** · p95 `14.3ms` · CPU `100%` · `237 MiB` | **28 FPS** · p95 `27.3ms` · CPU `75%` · `123 MiB` | **77 FPS** · p95 `25.9ms` · CPU `143%` · `259 MiB` |
| **S4** Continuous Scroll Feed | **90 FPS** · p95 `6.6ms` · CPU `195%` · `281 MiB` | **70 FPS** · p95 `32.2ms` · CPU `156%` · `378 MiB` | **24 FPS** · p95 `125.5ms` · CPU `116%` · `246 MiB` | **38 FPS** · p95 `89.0ms` · CPU `170%` · `449 MiB` |
| **S5** Cold Launch Storm | Load **`116ms`** · PSS `257 MiB` | Load **`110ms`** · PSS `248 MiB` | Load **`27ms`** · PSS `156 MiB` | Load **`103ms`** · PSS `251 MiB` |

> **FPS Note:** *(SF)* is measured from `dumpsys SurfaceFlinger --latency`; *(FT)* is computed from actual Flutter `FrameTiming` completions inside the 10.0s window (capped at 90.0 FPS). All 20 runs started at `Thermal Status = 0` (`34.4–36.0 °C`).
