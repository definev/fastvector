# End-to-End On-Screen Display Stress Test Report — iPhone 16 (60 Hz, A18)

## 1. Environment & Measurement Protocol

- **Device:** iPhone 16 (iPhone17,3, Apple A18, iOS 27.2.1, 1179×2556, DPR 3.0, 60 Hz)
- **Timestamp:** 2026-12-16T20:53:49
- **4 On-Screen Configurations (Release AOT):**
  1. `FastLottie Raster`: Flutter `--release` (Impeller/Metal) · `FastLottieRenderMode.raster()`
  2. `FastLottie Vector (GPU)`: Flutter `--release` (Impeller/Metal) · `FastLottieRenderMode.vector()`
  3. `dotlottie-ios 0.18.0`: Native iOS Release (Swift `-O -wholemodule`) · `DotLottieAnimation.view()` (ThorVG)
  4. `lottie-ios 4.6.1`: Native iOS Release (Swift `-O -wholemodule`) · `LottieAnimationView` (`renderingEngine: .automatic`)
- **Measurement window:** 3s warmup + 10s steady-state (~600 frames @ 60 Hz, budget `16.67 ms`).
- **Synchronized metrics (identical in both apps):**
  - **RAM (`phys_footprint`):** `task_info(TASK_VM_INFO).phys_footprint` — matches Xcode Memory Gauge & iOS Jetsam (includes dirty heap, compressed memory, `IOSurface`, and process-owned Metal GPU buffers).
  - **CPU%:** `task_info(MACH_TASK_BASIC_INFO + TASK_THREAD_TIMES_INFO)` — total user + system time across all threads (`100%` = 1 full core).
  - **FPS / Frame timing:** Flutter uses `FrameTiming` (`UI`, `Raster`, `Total` + `rasterFinish` delta); native iOS uses `CADisplayLink` (`.common` mode) for delivered FPS & vsync gaps `> 25 ms`, and `CFRunLoopObserver` for main-thread busy time (`UI p50/p95`). Note that `lottie-ios` in `CoreAnimation` mode offloads part of rendering/VRAM to `backboardd`.

## 2. Results by Stress Scenario

### S1 — Chat Sticker Grid (16 unique, 4×4, 88pt)

| Configuration | **Delivered FPS** | **UI p50 / p95 (ms)** | **Raster p95 (ms)** | **Total p50 / p95 (ms)** | **Jank (%)** | **CPU% (all)** | **Footprint end / peak (MiB)** | Thermal |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster** | **60.1** | 0.26 / 0.36 | 0.74 | **1.18 / 1.33** | **0.0%** | **92.3%** | **195.2** / 199.2 | nominal |
| **FastLottie Vector (GPU)** | **60.1** | 4.80 / 5.66 | 5.13 | **9.58 / 10.97** | **0.0%** | **66.5%** | **180.5** / 187.5 | nominal |
| **dotlottie-ios 0.18.0** | **60.1** | 15.00 / 19.97 | — | **15.00 / 19.97** | **0.0%** | **58.2%** | **102.9** / 115.2 | serious |
| **lottie-ios 4.6.1** | **60.1** | 4.56 / 8.21 | — | **4.56 / 8.21** | **0.0%** | **22.4%** | **100.6** / 102.6 | nominal |

### S2 — Emoji Wall (24× shared tg_vicat_1, 80pt)

| Configuration | **Delivered FPS** | **UI p50 / p95 (ms)** | **Raster p95 (ms)** | **Total p50 / p95 (ms)** | **Jank (%)** | **CPU% (all)** | **Footprint end / peak (MiB)** | Thermal |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster** | **60.1** | 0.20 / 0.33 | 0.53 | **0.91 / 1.10** | **0.0%** | **12.7%** | **143.2** / 143.8 | nominal |
| **FastLottie Vector (GPU)** | **60.1** | 0.75 / 0.99 | 5.80 | **6.01 / 6.88** | **0.0%** | **56.7%** | **253.0** / 256.4 | nominal |
| **dotlottie-ios 0.18.0** | **22.9** | 39.59 / 42.07 | — | **39.59 / 42.07** | **92.8%** | **89.4%** | **173.3** / 177.1 | serious |
| **lottie-ios 4.6.1** | **60.1** | 0.04 / 0.07 | — | **0.04 / 0.07** | **0.0%** | **0.5%** | **120.4** / 120.7 | nominal |

### S3 — Full-Screen Hero (1× 380×380pt = 1140×1140px)

| Configuration | **Delivered FPS** | **UI p50 / p95 (ms)** | **Raster p95 (ms)** | **Total p50 / p95 (ms)** | **Jank (%)** | **CPU% (all)** | **Footprint end / peak (MiB)** | Thermal |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster** | **60.1** | 0.11 / 0.18 | 0.48 | **0.72 / 0.98** | **0.0%** | **33.2%** | **188.6** / 193.5 | nominal |
| **FastLottie Vector (GPU)** | **60.1** | 0.97 / 1.74 | 2.77 | **3.18 / 4.86** | **0.0%** | **29.6%** | **163.6** / 165.5 | nominal |
| **dotlottie-ios 0.18.0** | **60.1** | 11.64 / 12.91 | — | **11.64 / 12.91** | **0.0%** | **39.8%** | **72.3** / 78.6 | serious |
| **lottie-ios 4.6.1** | **60.1** | 0.08 / 0.10 | — | **0.08 / 0.10** | **0.0%** | **0.7%** | **15.0** / 18.3 | nominal |

### S4 — Continuous Scroll Feed (240 stickers, 600pt/s)

| Configuration | **Delivered FPS** | **UI p50 / p95 (ms)** | **Raster p95 (ms)** | **Total p50 / p95 (ms)** | **Jank (%)** | **CPU% (all)** | **Footprint end / peak (MiB)** | Thermal |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster** | **60.1** | 0.64 / 0.80 | 0.80 | **1.56 / 1.79** | **0.0%** | **90.5%** | **194.2** / 201.6 | nominal |
| **FastLottie Vector (GPU)** | **60.1** | 2.71 / 5.38 | 6.33 | **6.27 / 12.26** | **0.0%** | **52.9%** | **245.4** / 245.4 | nominal |
| **dotlottie-ios 0.18.0** | **17.6** | 29.95 / 131.57 | — | **29.95 / 131.57** | **65.7%** | **97.2%** | **195.9** / 246.8 | serious |
| **lottie-ios 4.6.1** | **34.2** | 7.39 / 119.10 | — | **7.39 / 119.10** | **15.4%** | **74.4%** | **207.1** / 224.3 | nominal |

### S5 — Cold Launch Storm (16 unique TTFF)

| Configuration | Load/Parse 16 files (ms) | Cold TTFF (ms) | phys_footprint (MiB) | Internal / Compressed (MiB) | Notes |
| :--- | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster** | **42.7** | 54.4 | **202.3** | 89.4 / 0.0 | hw=True |
| **FastLottie Vector (GPU)** | **39.4** | 62.4 | **192.9** | 57.0 / 0.0 |  |
| **dotlottie-ios 0.18.0** | **7.1** | 337.9 | **126.4** | 232.6 / 0.0 | Reads JSON only; DotLottie initializes lazily on view mount |
| **lottie-ios 4.6.1** | **190.3** | 269.1 | **119.1** | 118.7 / 0.0 | CA=15, MT=1 |

## 3. Before (`ui.Image`) → After (`CVPixelBuffer` / `IOSurface` FFI) — `FastLottie Raster`

| Scenario | **Footprint end (MiB)** | **Footprint peak (MiB)** | **CPU% (all)** | **UI p95 (ms)** | **Total p95 (ms)** | **TTFF (ms)** | **Presents / 10s** |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | ---: |
| **S1** | 272.1 → **195.2** (-76.9) | 293.1 → **199.2** (-93.9) | 113.5% → **92.3%** (-21.2%) | 0.78 → **0.36** | 1.67 → **1.33** | 131.7 → **47.6** | `7224` |
| **S2** | 189.5 → **143.2** (-46.3) | 205.3 → **143.8** (-61.5) | 16.1% → **12.7%** (-3.4%) | 0.82 → **0.33** | 1.76 → **1.10** | 40.1 → **23.6** | `301` |
| **S3** | 264.8 → **188.6** (-76.2) | 268.6 → **193.5** (-75.1) | 50.1% → **33.2%** (-16.9%) | 0.12 → **0.18** | 0.57 → **0.98** | 18.3 → **22.6** | `301` |
| **S4** | 294.5 → **194.2** (-100.3) | 311.3 → **201.6** (-109.7) | 106.8% → **90.5%** (-16.3%) | 1.06 → **0.80** | 2.25 → **1.79** | 62.2 → **52.4** | `7209` |
| **S5** | 334.2 → **202.3** (-131.9) | 334.2 → **202.3** (-131.9) | 92.1% → **90.1%** (-2.0%) | 0.00 → **0.00** | 0.00 → **0.00** | 67.0 → **54.4** | `1296` |

## 4. Fairness & Environment Notes

- All fastlottie_raster (before & after) and fastlottie_vector runs executed at thermal_state=nominal (0).
- dotlottie_ios was re-run with MTL_HUD_ENABLED=0, MTL_DEBUG_LAYER=0, MTL_SHADER_VALIDATION=0 after visual screenshot inspection revealed the device-wide Metal Performance HUD had rendered onto all 16 CAMetalLayers. That re-run executed at thermal_state=serious (2) while delivering identical FPS to the nominal pass (S1: 60.1 vs 59.9, S2: 22.9 vs 23.0, S3: 60.1 vs 60.1, S4: 17.6 vs 17.1) and ~45-102 MiB lower phys_footprint without the HUD.
- fastlottie_raster S1/S2 sanity-checked under MTL_HUD_ENABLED=0 (S1: 193.8 vs 195.2 MiB, S2: 140.1 vs 143.2 MiB, 60.1 FPS, 0.0% jank) confirming Flutter was unaffected by the system Metal HUD.
- lottie_ios uses CoreAnimation for 15/16 animations in S1 (1/1 in S3, 24/24 in S2), offloading interpolation and GPU rendering to backboardd outside the app process phys_footprint and CPU% counters.
