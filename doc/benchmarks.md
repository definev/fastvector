# Performance Benchmarks

This document summarizes standardized software-renderer benchmarks, end-to-end on-screen display stress tests (`S1–S5`), and real-world Flutter app comparisons for **FastLottie** and **FastVector** (`2.1.1`, updated `2026-12-19` on Apple M5 and Google Pixel 7a; iPhone 16 data from `2.1.0`, PRs #78–#79).

- Apple M5 software renderer report (16 fixtures): [`benchmark/results/report.md`](../benchmark/results/report.md)
- Pixel 7a 6-engine software renderer report: [`benchmark/results/report_pixel7a.md`](../benchmark/results/report_pixel7a.md)
- Pixel 7a on-screen `S1–S5` stress report: [`benchmark/results/report_onscreen_pixel7a.md`](../benchmark/results/report_onscreen_pixel7a.md) · [`results_onscreen_pixel7a.json`](../benchmark/results/results_onscreen_pixel7a.json)
- iPhone 16 on-screen `S1–S5` stress report: [`benchmark/results/report_onscreen_iphone16.md`](../benchmark/results/report_onscreen_iphone16.md) · [`results_onscreen_iphone16.json`](../benchmark/results/results_onscreen_iphone16.json)
- Isolated FastVector CPU microbenchmarks: [`benchmark/fastvector/README.md`](../benchmark/fastvector/README.md)

---

## 1. Software Renderer Head-to-Head (`FastLottie 2.1.1`, 16-Fixture Suite)

Standardized 1-thread uncached benchmark across 16 fixtures (6 core JSON + 10 Telegram TGS, 24 sample frames each, 3 warmup + 15 timed rounds, no partial/dirty-rect, premultiplied 32-bit `BGRA8888`/`ARGB8888`, 35.0–65.0 dB PSNR vs `ThorVG 1.2` / `rlottie`, 37.6–79.9 dB vs `tlottie`). Geometric mean median frame time in **µs/frame** (lower is faster).

> To avoid inflating geomeans with the static `features` fixture, the summary tables below report the **15 dynamic fixtures** (and the **10 Telegram TGS** subset separately). Full `16/16` and per-fixture breakdowns are in [`report.md`](../benchmark/results/report.md) and [`report_pixel7a.md`](../benchmark/results/report_pixel7a.md).

### 1.1 Desktop — Apple M5 *(macOS 27.2.1, Dart 3.15 AOT)*

| Subset | Resolution | `FL FFI 1T` *(uncached)* | `FL Pure Dart` | `FL Retained` *(opt-in)* | `tlottie 1.0.7` *(Rust 1T)* | `ThorVG 1.2` *(C++ 1T)* | `ThorVG 4T Smart` | `rlottie` *(TG C++ 1T)* | `FL FFI 1T` vs `tlottie` / `ThorVG 1T` / `rlottie` |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **15 dynamic** | **128×128** | **63.5** | 117.0 | 24.7 | 54.3 | 105.6 | 80.2 | 183.9 | 0.86× / **1.66×** / **2.90×** |
| **15 dynamic** | **256×256** | **110.8** | 207.8 | 53.6 | 134.2 | 176.1 | 125.0 | 276.0 | **1.21×** / **1.59×** / **2.49×** |
| **15 dynamic** | **512×512** | **228.1** | 428.3 | 171.2 | 320.3 | 327.5 | 243.5 | 516.2 | **1.40×** / **1.44×** / **2.26×** |
| **10 TGS** | **128×128** | **150.2** | 271.6 | 49.6 | 121.4 | 239.9 | 129.4 | 443.7 | 0.81× / **1.60×** / **2.95×** |
| **10 TGS** | **256×256** | **283.3** | 500.0 | 116.0 | 325.6 | 410.1 | 214.0 | 674.9 | **1.15×** / **1.45×** / **2.38×** |
| **10 TGS** | **512×512** | **584.5** | 1031.5 | 440.8 | 779.4 | 772.6 | 438.1 | 1286.3 | **1.33×** / **1.32×** / **2.20×** |

- Single-threaded uncached `FL FFI 1T` outperforms even 4-thread `ThorVG 4T Smart` across the 15 dynamic fixtures (`63.5` vs `80.2`, `110.8` vs `125.0`, `228.1` vs `243.5 µs`).
- **Pure Dart (no FFI/C)** stays faster than C++ `rlottie (TG)` at every resolution (`117.0` vs `183.9`, `207.8` vs `276.0`, `428.3` vs `516.2 µs`).
- **UTF-8 parse & compile from RAM (16 fixtures):** `18.0 µs – 4.40 ms` total (`10.0 µs – 1.68 ms` compile-only).

### 1.2 Mobile — Google Pixel 7a *(Tensor G2, Cortex-X1 `cpu6` @ 2.85 GHz pinned, Android 17, ART `-m speed`)*

Strict uncached mode (`--temporal-tiles=0` for `FL FFI 1T`, `Thermal Status = 1`, `36.5–37.0 °C` while USB-charged):

| Subset | Resolution | `FL FFI 1T` *(strict)* | `FL Pure Dart` | `FL Retained` *(opt-in)* | `tlottie 1.0.7` *(Rust 1T)* | `ThorVG 1.2` *(1T)* | `dotLottie 0.18.1` *(1T)* | `rlottie` *(TG 1T)* | `lottie-android 6.7.1` |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **15 dynamic** | **128×128** | **160.3** | 314.4 | 61.7 | 145.5 | 284.0 | 284.5 | 406.8 | 455.1 |
| **15 dynamic** | **256×256** | **264.8** | 529.3 | 123.8 | 342.7 | 455.6 | 491.0 | 638.1 | 717.4 |
| **15 dynamic** | **512×512** | **547.4** | 1071.7 | 401.5 | 803.1 | 881.5 | 1014.1 | 1230.3 | 1221.8 |
| **10 TGS** | **128×128** | **365.1** | 699.9 | 123.6 | 346.7 | 636.6 | 665.3 | 1005.8 | 1039.2 |
| **10 TGS** | **256×256** | **637.3** | 1218.8 | 266.9 | 872.6 | 1026.1 | 1172.8 | 1590.4 | 1712.7 |
| **10 TGS** | **512×512** | **1302.3** | 2483.0 | 1023.2 | 1972.2 | 1933.2 | 2406.7 | 3025.2 | 2928.8 |

- On `10 TGS` at `256×256` / `512×512`, `FL FFI 1T` is **1.37× / 1.51×** faster than `tlottie`, **1.61× / 1.48×** vs `ThorVG 1T`, **1.84× / 1.85×** vs `dotLottie 1T`, **2.50× / 2.32×** vs `rlottie`, and **2.69× / 2.25×** vs `lottie-android`.
- **Parse & compile geomean (16 fixtures):** `2.70 ms` (`1.09 ms` compile-only) vs `dotLottie` `3.84 ms` and `lottie-android` `5.50 ms` (native C/Rust: `tlottie` `0.81 ms`, `rlottie` `1.01 ms`, `ThorVG` `1.09 ms`).

---

## 2. End-to-End On-Screen Display Stress (`S1–S5`, `--release` AOT)

Five identical real-world scenarios using the same 16-fixture corpus (`3 s` warmup + `10 s` steady-state, CPU% `100%` = 1 full core across all threads):

- **`S1` Chat Sticker Grid:** 16 unique animations, 4×4 grid (`88×88` dp/pt).
- **`S2` Emoji / Reaction Wall:** 24× shared `tg_vicat_1`, 4×6 grid (`80×80` dp/pt).
- **`S3` Full-Screen Hero:** 1× `tg_vicat_1` at `380×380` dp/pt (`~929×929` px on Pixel 7a, `1140×1140` px on iPhone 16).
- **`S4` Continuous Scroll Feed:** 60 rows × 4 = 240 stickers (`88×88` dp/pt), auto-scroll at `600` dp/pt per second.
- **`S5` Cold Launch Storm:** Cold load, mount, and first rendered frame of all 16 unique animations (TTFF).

### 2.1 Android — Google Pixel 7a *(90 Hz, `11.11 ms` budget, DPR `2.444`, Impeller/Vulkan)*

4-way head-to-head (`Thermal Status = 1`, `36.9–37.9 °C`; FPS from `SurfaceFlinger --latency` for native and `FrameTiming` for Flutter; RAM from `dumpsys meminfo` Total PSS):

| Scenario | `FastLottie Raster` *(default)* | `FastLottie Vector` *(GPU)* | `dotlottie-android 0.18.1` | `lottie-android 6.7.1 HW` |
| :--- | :--- | :--- | :--- | :--- |
| **S1** (16 unique) | **90.0 FPS** · p95 `4.85 ms` · **`0.1%` jank** · CPU `197.2%` · `285.1 MiB` | `89.0 FPS` · p95 `22.81 ms` · `87.8%` · CPU `147.4%` · `259.4 MiB` | `79.6 FPS` · p95 `17.08 ms` · `47.1%` · CPU `107.6%` · `139.3 MiB` | `79.3 FPS` · p95 `26.12 ms` · `100.0%` · CPU `139.4%` · `217.0 MiB` |
| **S2** (24× shared) | **90.0 FPS** · p95 `5.18 ms` · **`0.1%` jank** · **CPU `67.5%`** · `212.7 MiB` | `50.5 FPS` · p95 `44.59 ms` · `100.0%` · CPU `155.9%` · `325.0 MiB` | `22.9 FPS` · p95 `82.03 ms` · `99.6%` · CPU `109.4%` · `189.7 MiB` | `32.3 FPS` · p95 `108.83 ms` · `100.0%` · CPU `192.5%` · `320.3 MiB` |
| **S3** (Hero 929px) | **90.0 FPS** · p95 `4.73 ms` · **`0.2%` jank** · CPU `89.9%` · `248.9 MiB` | `90.0 FPS` · p95 `14.13 ms` · `20.3%` · CPU `102.5%` · `241.8 MiB` | `28.4 FPS` · p95 `27.11 ms` · `27.9%` · CPU `75.1%` · `128.7 MiB` | `77.4 FPS` · p95 `25.61 ms` · `100.0%` · CPU `144.0%` · `270.9 MiB` |
| **S4** (240 scroll) | **90.0 FPS** · p95 `5.74 ms` · **`0.1%` jank** · CPU `196.5%` · `267.9 MiB` | `69.6 FPS` · p95 `31.49 ms` · `100.0%` · CPU `154.9%` · `375.6 MiB` | `22.9 FPS` · p95 `130.21 ms` · `100.0%` · CPU `115.9%` · `240.7 MiB` | `37.7 FPS` · p95 `89.91 ms` · `100.0%` · CPU `170.0%` · `457.7 MiB` |
| **S5** (Cold TTFF) | TTFF **`189.8 ms`** *(load `166.5`)* · `273.0 MiB` | TTFF `161.3 ms` *(load `133.4`)* · `247.4 MiB` | TTFF `60.0 ms` *(lazy parse)* · `153.9 MiB` | TTFF `305.8 ms` *(load `127.0`)* · `241.3 MiB` |

**Round 1 optimization impact — Android (`ui.Image` → `HardwareBuffer` 4-slot sync FFI-JNI + native C shared cache, PR #75 / #76):**

| Scenario | Total PSS (MiB) | Total p95 (ms) | CPU% (all) | TTFF (ms) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **S1** | 369.0 → **275.2** (`-93.8`) | 5.22 → **4.96** | 215% → **190.6%** | — | `GL mtrack 123 → 30.6 MiB`, `Unknown 67 → 30.0 MiB` *(live `258.4 MiB`)* |
| **S2** | 346.2 → **201.2** (`-145.0`) | 6.19 → **5.25** | 67% → **66.4%** | — | `0.0%` jank (`0/910`) |
| **S3** | 290.5 → **242.3** (`-48.2`) | 10.17 → **5.51** | 156% → **92.5%** | — | **-41% CPU**, `0.1%` jank |
| **S4** | 518.0 → **281.3** (`-236.7`) | 6.63 → **6.61** | 344% → **195.2%** | — | **-149 pp CPU** |
| **S5** | 320.8 → **257.4** (`-63.4`) | — | — | 1130.3 → **124.3** | **9.1× faster TTFF** |

### 2.2 iOS — iPhone 16 *(60 Hz, `16.67 ms` budget, DPR `3.0`, A18, iOS 27.2.1, Impeller/Metal)*

4-way head-to-head measured identically inside both processes via `task_info(TASK_VM_INFO).phys_footprint` (Xcode Memory Gauge / Jetsam) and `task_info(MACH_TASK_BASIC_INFO + TASK_THREAD_TIMES_INFO)` (`MTL_HUD_ENABLED=0` for `dotlottie-ios` to disable a system-wide Metal Performance HUD overlay; see [`report_onscreen_iphone16.md`](../benchmark/results/report_onscreen_iphone16.md) for thermal details):

| Scenario | `FastLottie Raster` *(default)* | `FastLottie Vector` *(GPU)* | `dotlottie-ios 0.18.0` *(ThorVG)* | `lottie-ios 4.6.1` *(`.automatic`)* |
| :--- | :--- | :--- | :--- | :--- |
| **S1** (16 unique) | **60.1 FPS** · UI p95 `0.36 ms` · `0.0%` jank · CPU `92.3%` · `195.2 MiB` | **60.1 FPS** · p95 `10.97 ms` · `0.0%` · CPU `66.5%` · `180.5 MiB` | **60.1 FPS** · UI p95 `19.97 ms` · `0.0%` · CPU `58.2%` · `102.9 MiB` | **60.1 FPS** · UI p95 `8.21 ms` · `0.0%` · CPU `22.4%`\* · `100.6 MiB`\* |
| **S2** (24× shared) | **60.1 FPS** · UI p95 `0.33 ms` · `0.0%` jank · CPU `12.7%` · **`143.2 MiB`** | **60.1 FPS** · p95 `6.88 ms` · `0.0%` · CPU `56.7%` · `253.0 MiB` | `22.9 FPS` · UI p95 `42.07 ms` · `92.8%` jank · CPU `89.4%` · `173.3 MiB` | **60.1 FPS** · UI p95 `0.07 ms` · `0.0%` · CPU `0.5%`\* · `120.4 MiB`\* |
| **S3** (Hero 1140px) | **60.1 FPS** · UI p95 `0.18 ms` · `0.0%` jank · CPU `33.2%` · `188.6 MiB` | **60.1 FPS** · p95 `4.86 ms` · `0.0%` · CPU `29.6%` · `163.6 MiB` | **60.1 FPS** · UI p95 `12.91 ms` · `0.0%` · CPU `39.8%` · `72.3 MiB` | **60.1 FPS** · UI p95 `0.10 ms` · `0.0%` · CPU `0.7%`\* · `15.0 MiB`\* |
| **S4** (240 scroll) | **60.1 FPS** · UI p95 `0.80 ms` · **`0.0%` jank** · CPU `90.5%` · **`194.2 MiB`** | **60.1 FPS** · p95 `12.26 ms` · `0.0%` · CPU `52.9%` · `245.4 MiB` | `17.6 FPS` · UI p95 `131.57 ms` · `65.7%` jank · CPU `97.2%` · `195.9 MiB` *(pk `246.8`)* | `34.2 FPS` · UI p95 `119.10 ms` · `15.4%` jank · CPU `74.4%` · `207.1 MiB` *(pk `224.3`)* |
| **S5** (Cold TTFF) | **TTFF `54.4 ms`** *(load `42.7`)* · `202.3 MiB` | TTFF `62.4 ms` *(load `39.4`)* · `192.9 MiB` | TTFF `337.9 ms` *(lazy mount)* · `126.4 MiB` | TTFF `269.1 ms` *(load `190.3`)* · `119.1 MiB` |

_\*`lottie-ios` runs `CoreAnimation` for `15/16` views in `S1`, `24/24` in `S2`, and `1/1` in `S3`, offloading interpolation and GPU rendering to `backboardd` outside app-process `phys_footprint` and CPU% counters._

**Round 2 optimization impact — iOS (`ui.Image` → `CVPixelBuffer`/`IOSurface` 3-slot sync FFI + zero-scratch direct `BGRA8888` decode, PR #78 / #79):**

All 10 before/after runs executed at `thermal_state = nominal`, `60.1 FPS`, `0.0%` jank, with `ui.decodeImageFromPixels` swaps dropping `3,612 → 0` and non-internal Metal/`IOAccelerator` footprint flattened to the `~112 MiB` Flutter Impeller baseline across all 5 scenarios:

| Scenario | `phys_footprint` end (MiB) | `phys_footprint` peak (MiB) | CPU% (all) | UI p95 (ms) | Total p95 (ms) | TTFF (ms) | Presents / 10s |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | ---: |
| **S1** | 272.1 → **195.2** (`-76.9`, `-28.3%`) | 293.1 → **199.2** (`-93.9`) | 113.5% → **92.3%** (`-18.7%`) | 0.78 → **0.36** | 1.67 → **1.33** | 131.7 → **47.6** | `7,224` |
| **S2** | 189.5 → **143.2** (`-46.3`, `-24.4%`) | 205.3 → **143.8** (`-61.5`) | 16.1% → **12.7%** (`-21.1%`) | 0.82 → **0.33** | 1.76 → **1.10** | 40.1 → **23.6** | `301` |
| **S3** | 264.8 → **188.6** (`-76.2`, `-28.8%`) | 268.6 → **193.5** (`-75.1`) | 50.1% → **33.2%** (`-33.7%`) | 0.12 → **0.18** | 0.57 → **0.98** | 18.3 → **22.6** | `301` |
| **S4** | 294.5 → **194.2** (`-100.3`, `-34.1%`) | 311.3 → **201.6** (`-109.7`) | 106.8% → **90.5%** (`-15.3%`) | 1.06 → **0.80** | 2.25 → **1.79** | 62.2 → **52.4** | `7,209` |
| **S5** | 334.2 → **202.3** (`-131.9`, **`-39.5%`**) | 334.2 → **202.3** (`-131.9`) | 92.1% → **90.1%** | — | — | 67.0 → **54.4** | `1,296` |

---

## 3. Real-World App Benchmarks *(Zato Cupertino Chat, `--release`)*

Measured on the external `zato` sticker-chat app (94 TGS stickers + 969 animated emojis):

- **Android Pixel 7a (90 Hz, PR #75):**
  - `round2_benchmark` scrolling p95: `ministrip_42mib` `14.21 → 5.42 ms` (**-61.9%**), `pingpong_42mib` `21.23 → 5.31 ms` (**-75.0%**).
  - `chat_scroll_probe`: 5/6 phases with **0 gaps `> 16.5 ms`** (`90.2–91.0 FPS`).
  - `chat_memory_benchmark`: `churn_5` PSS `-45.6` to `-60.0 MiB`, `disposed` `-52.2` to `-78.3 MiB`.
  - `worker_queue_benchmark`: 8-tile first-paint p95 `41.31 → 18.88 ms` (**-54.3%**).
- **iOS iPhone 16 (60 Hz, PR #78, same-binary A/B, `MTL_HUD_ENABLED=0`):**
  - `round2_benchmark` (`FastLottie` widget): `ministrip_tight_2mib` scrolling p95 `6.77 → 2.97 ms` (**2.28×** faster, max `8.63 → 4.48 ms`); `pingpong_tight_2mib` `6.67 → 3.14 ms` (**2.12×**); `ministrip_42mib` `gpu_bytes` `29.46 → 2.57 MiB` (**-91.3%**), `reserved_bytes` `32.04 → 6.71 MiB`, `swaps 2,683 → 0`, `cold_idle` p95 `2.01 → 1.34 ms`, scrolling max `8.31 → 4.45 ms` (p95 `2.52 → 3.46 ms`).
  - `instruments_benchmark` (`101 s` `CupertinoChatScreen`, which draws inline emojis & picker tiles via `FastLottiePlayer.draw()`): with the `allowHardwareSurface: false` fix in PR #78, stays on Mini-Strip with zero regression (`23,413` vs `23,409` swaps, `50.62 s` vs `50.58 s` CPU, `300.2` vs `302.6 MiB` peak, 19/19 phases `thermal=nominal`).
  - `chat_scroll_probe`: **6/6 phases locked at `60.1 FPS`, 0 gaps `> 20 ms`** (max `16.7–17.0 ms`).

---

## 4. Performance Notes & Trade-Offs

- **Zero-copy hardware surfaces (`useHardwareSurfaces: true`, default) are widget-only:** `FastLottie` widgets composite directly via `TextureLayer` (`HardwareBuffer` 4-slot ring via FFI→JNI on Android API 29+, `CVPixelBuffer`/`IOSurface` 3-slot ring via FFI host ops on iOS), eliminating `ui.decodeImageFromPixels` and `ImmutableBuffer` churn. Direct `FastLottiePlayer.draw(canvas, ...)` calls cannot attach a `TextureLayer` and automatically stay on batched Mini-Strip `ui.Image` buffers.
- **No Flutter Engine fork & zero `MethodChannel`:** Both Android and iOS register native texture lifecycles over synchronous C FFI with a `(w, h)` LIFO recycle pool (1.5 s idle trim + memory-pressure trim) and store compressed `FLQ`/`RLE32`/`RAW32` frames in a shared native C cache outside the Dart GC heap.
- **Engine baseline floor vs native libraries:** Total process RAM for `FastLottie` includes Flutter + Impeller (`~132 MiB` on iPhone 16 at DPR `3.0`, including `~112 MiB` Metal/`IOAccelerator` baseline). Native libraries (`dotlottie`, `lottie-ios`) remain smaller on single-sticker or small static-grid views (`S1`, `S3`), while `FastLottie Raster` beats them in total RAM, frame pacing, and jank on dense shared grids and scrolling feeds (`S2`, `S4`) and delivers **4.9–6.2×** faster cold TTFF on iOS (`S5`).
- **Per-tile `TextureLayer` compositing trade-off:** Each unique visible hardware surface adds a `TextureLayer` instead of batching into a single `Canvas.drawImageRect` call. On dense unconstrained grids (e.g., iPhone 16 `round2` `ministrip_42mib` scrolling), `Raster p95` rises slightly (`0.50 → 1.39 ms`, still under 9% of the `16.67 ms` budget) in exchange for eliminating `ui.Image` upload churn and cutting `gpu_bytes` by `91%`.
- **Single large hero vs many stickers:** For a single complex hero (`S3`), `FastLottieRenderMode.vector()` uses slightly less total RAM/CPU (`163.6 MiB` / `29.6%` vs `188.6 MiB` / `33.2%` on iPhone 16), while `FastLottieRenderMode.raster()` (`CVPixelBuffer`) delivers **~5× lower frame p95** (`0.98` vs `4.86 ms`) and scales cleanly to dense multi-sticker screens (`S1`, `S2`, `S4`).
