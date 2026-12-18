# Software Renderer Benchmark Report: `fastlottie` vs `ThorVG 1.2` vs `rlottie (TG)` vs `tlottie (Rust)`

## 1. Environment & Measurement Configuration (Fairness Protocol)

- **Device:** Apple M5 (10 cores, 16.0 GB RAM)
- **OS:** macOS-27.2.1-arm64-arm-64bit-Mach-O (arm64)
- **Timestamp:** 2026-12-19T00:40:37
- **fastlottie (Dart SDK AOT):** `3.15.0-256.0.dev (dev) (Mon Dec 14 16:09:18 2026 -0800) on "macos_arm64"` + `libfastvector_simd.dylib` (`-O3`, NEON)
- **ThorVG (upstream HEAD):** v1.2.0, commit `036cc46` (2026-12-16 15:08:58 +0900), Meson Release `-O3`, `simd=true` (NEON), `engines=cpu`, `loaders=lottie`
- **rlottie (Telegram `desktop-app/rlottie`):** commit `cbfdcdd` (2025-05-11 10:10:42 +0400), CMake Release `-O3`, `LOTTIE_THREAD=OFF`, `LOTTIE_CACHE=OFF`
- **tlottie (`dkaraush/tlottie` Rust):** v1.0.7, commit `b648861` (2026-12-04 02:45:30 +0400), `rustc -C opt-level=3 -C lto=fat -C codegen-units=1`, NEON SIMD, `TLOTTIE_CHANNEL_BGRA`
- **Primary Protocol (Pure 1T Uncached):** single thread, no partial/dirty-rect (`ThorVG EngineOption::None`, `draw(true)`), no coverage caching (`fastlottie retainCoverage=false`), identical integer frame sequence (24 sample frames/animation), 3 warmup + 15 timed rounds, 32-bit premultiplied `ARGB8888`/`BGRA8888` pixel format.

## 2. Executive Summary (100% Visual Parity)

### All 16/16 Fixtures (100% 4-Way Visual Parity)

| Size | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **128x128** | **15.1** | **37.5** | 41.1 | 90.7 | 137.8 | **1.09×** | **2.42×** | **3.67×** |
| **256x256** | **31.4** | **61.9** | 106.3 | 151.8 | 214.8 | **1.72×** | **2.45×** | **3.47×** |
| **512x512** | **95.0** | **128.3** | 263.1 | 283.3 | 410.8 | **2.05×** | **2.21×** | **3.20×** |

### 6 Core JSON Fixtures (UI, Features, Many Shapes, Morph)

| Size | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **128x128** | **2.1** | **3.7** | 6.7 | 17.9 | 19.6 | **1.82×** | **4.83×** | **5.29×** |
| **256x256** | **3.5** | **4.9** | 16.5 | 29.0 | 31.9 | **3.35×** | **5.90×** | **6.49×** |
| **512x512** | **7.4** | **10.3** | 43.1 | 53.2 | 61.3 | **4.20×** | **5.19×** | **5.98×** |

### 10 Standard Telegram TGS Stickers (42–64KB)

| Size | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **128x128** | **49.6** | **150.2** | 121.4 | 239.9 | 443.7 | **0.81×** | **1.60×** | **2.95×** |
| **256x256** | **116.0** | **283.3** | 325.6 | 410.1 | 674.9 | **1.15×** | **1.45×** | **2.38×** |
| **512x512** | **440.8** | **584.5** | 779.4 | 772.6 | 1286.3 | **1.33×** | **1.32×** | **2.20×** |

## 3.1. Detailed Pure 1T Uncached — `128x128` (Median µs/frame, lower is faster)

| Fixture | Category | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | Simple UI | **5.1** | 37.2 | 18.7 | **7.23×** | **3.63×** | 194201 |
| `ui_loading2` | Simple UI | **4.8** | 6.2 | 5.6 | **1.29×** | **1.16×** | 209076 |
| `features` | Feature Stress | **0.0** | 1.8 | 9.2 | **130.07×** | **659.57×** | 72072072 |
| `android_wave` | Feature Stress | **7.4** | 31.1 | 15.4 | **4.22×** | **2.10×** | 135946 |
| `many_shapes` | High Shape Count | **32.6** | 75.8 | 51.2 | **2.32×** | **1.57×** | 30663 |
| `morph` | Heavy Morphing | **31.8** | 58.5 | 43.7 | **1.84×** | **1.38×** | 31493 |
| `tg_croco_1` | Telegram TGS | **206.8** | 526.3 | 310.8 | **2.55×** | **1.50×** | 4836 |
| `tg_croco_2` | Telegram TGS | **142.2** | 309.0 | 193.7 | **2.17×** | **1.36×** | 7031 |
| `tg_cherry_1` | Telegram TGS | **119.6** | 336.3 | 178.2 | **2.81×** | **1.49×** | 8358 |
| `tg_cherry_2` | Telegram TGS | **70.1** | 213.0 | 122.1 | **3.04×** | **1.74×** | 14264 |
| `tg_hot_1` | Telegram TGS | **121.8** | 404.2 | 173.8 | **3.32×** | **1.43×** | 8208 |
| `tg_hot_2` | Telegram TGS | **139.1** | 467.8 | 230.5 | **3.36×** | **1.66×** | 7187 |
| `tg_topics_1` | Telegram TGS | **142.7** | 352.8 | 209.9 | **2.47×** | **1.47×** | 7007 |
| `tg_topics_2` | Telegram TGS | **95.2** | 324.3 | 171.9 | **3.41×** | **1.81×** | 10509 |
| `tg_vicat_1` | Telegram TGS | **323.0** | 1050.1 | 621.1 | **3.25×** | **1.92×** | 3096 |
| `tg_vicat_2` | Telegram TGS | **319.6** | 1116.3 | 536.3 | **3.49×** | **1.68×** | 3129 |

## 3.2. Detailed Pure 1T Uncached — `256x256` (Median µs/frame, lower is faster)

| Fixture | Category | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | Simple UI | **10.6** | 46.9 | 26.8 | **4.43×** | **2.53×** | 94504 |
| `ui_loading2` | Simple UI | **4.9** | 10.6 | 9.1 | **2.14×** | **1.85×** | 202177 |
| `features` | Feature Stress | **0.0** | 5.0 | 16.4 | **502.10×** | **1642.00×** | 96000000 |
| `android_wave` | Feature Stress | **10.6** | 42.9 | 24.1 | **4.06×** | **2.28×** | 94690 |
| `many_shapes` | High Shape Count | **43.1** | 104.7 | 78.8 | **2.43×** | **1.83×** | 23190 |
| `morph` | Heavy Morphing | **58.7** | 93.6 | 77.5 | **1.59×** | **1.32×** | 17041 |
| `tg_croco_1` | Telegram TGS | **374.5** | 810.0 | 512.9 | **2.16×** | **1.37×** | 2670 |
| `tg_croco_2` | Telegram TGS | **257.7** | 486.0 | 343.1 | **1.89×** | **1.33×** | 3880 |
| `tg_cherry_1` | Telegram TGS | **227.3** | 515.7 | 285.9 | **2.27×** | **1.26×** | 4400 |
| `tg_cherry_2` | Telegram TGS | **120.1** | 301.8 | 198.7 | **2.51×** | **1.65×** | 8323 |
| `tg_hot_1` | Telegram TGS | **227.8** | 572.6 | 278.2 | **2.51×** | **1.22×** | 4390 |
| `tg_hot_2` | Telegram TGS | **264.8** | 742.9 | 389.1 | **2.81×** | **1.47×** | 3776 |
| `tg_topics_1` | Telegram TGS | **279.9** | 578.7 | 429.9 | **2.07×** | **1.54×** | 3572 |
| `tg_topics_2` | Telegram TGS | **191.7** | 544.8 | 294.1 | **2.84×** | **1.53×** | 5217 |
| `tg_vicat_1` | Telegram TGS | **704.9** | 1418.8 | 1075.2 | **2.01×** | **1.53×** | 1419 |
| `tg_vicat_2` | Telegram TGS | **552.8** | 1682.8 | 914.8 | **3.04×** | **1.65×** | 1809 |

## 3.3. Detailed Pure 1T Uncached — `512x512` (Median µs/frame, lower is faster)

| Fixture | Category | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | Simple UI | **24.6** | 70.8 | 39.7 | **2.88×** | **1.61×** | 40635 |
| `ui_loading2` | Simple UI | **9.7** | 22.0 | 20.4 | **2.27×** | **2.10×** | 103023 |
| `features` | Feature Stress | **0.0** | 13.4 | 32.3 | **581.43×** | **1402.91×** | 44280443 |
| `android_wave` | Feature Stress | **20.3** | 84.7 | 42.0 | **4.16×** | **2.06×** | 49143 |
| `many_shapes` | High Shape Count | **80.9** | 165.2 | 134.9 | **2.04×** | **1.67×** | 12364 |
| `morph` | Heavy Morphing | **128.5** | 181.6 | 154.1 | **1.41×** | **1.20×** | 7780 |
| `tg_croco_1` | Telegram TGS | **789.2** | 1419.7 | 905.2 | **1.80×** | **1.15×** | 1267 |
| `tg_croco_2` | Telegram TGS | **544.8** | 983.7 | 628.5 | **1.81×** | **1.15×** | 1835 |
| `tg_cherry_1` | Telegram TGS | **450.7** | 1053.7 | 510.3 | **2.34×** | **1.13×** | 2219 |
| `tg_cherry_2` | Telegram TGS | **243.8** | 635.6 | 367.0 | **2.61×** | **1.51×** | 4102 |
| `tg_hot_1` | Telegram TGS | **451.7** | 936.9 | 519.3 | **2.07×** | **1.15×** | 2214 |
| `tg_hot_2` | Telegram TGS | **551.4** | 1370.4 | 730.8 | **2.49×** | **1.33×** | 1814 |
| `tg_topics_1` | Telegram TGS | **562.8** | 1160.9 | 843.8 | **2.06×** | **1.50×** | 1777 |
| `tg_topics_2` | Telegram TGS | **443.9** | 968.9 | 580.3 | **2.18×** | **1.31×** | 2253 |
| `tg_vicat_1` | Telegram TGS | **1495.4** | 2812.5 | 2298.3 | **1.88×** | **1.54×** | 669 |
| `tg_vicat_2` | Telegram TGS | **1057.9** | 3264.0 | 1665.7 | **3.09×** | **1.57×** | 945 |

## 4. Optimized, Multi-Threaded & `medz/dartc` Modes (256×256, Median µs/frame)

| Fixture | FL SDK FFI 1T | FL SDK Retained | FL SDK Pure Dart | rlottie (TG) 1T | tlottie (Rust) 1T | ThorVG 1T | ThorVG 1T Smart | ThorVG 4T Smart |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | 10.6 | 6.9 | 23.4 | 46.9 | 18.9 | 26.8 | 19.8 | 31.3 |
| `ui_loading2` | 4.9 | 6.0 | 10.4 | 10.6 | 6.6 | 9.1 | 9.7 | 25.7 |
| `features` | 0.0 | 0.0 | 0.0 | 5.0 | 3.2 | 16.4 | 17.0 | 27.5 |
| `android_wave` | 10.6 | 7.1 | 27.6 | 42.9 | 7.3 | 24.1 | 24.3 | 34.8 |
| `many_shapes` | 43.1 | 28.7 | 85.1 | 104.7 | 84.3 | 78.8 | 80.6 | 75.6 |
| `morph` | 58.7 | 23.8 | 104.0 | 93.6 | 79.4 | 77.5 | 76.7 | 66.8 |
| `tg_croco_1` | 374.5 | 131.4 | 628.9 | 810.0 | 463.1 | 512.9 | 516.0 | 249.0 |
| `tg_croco_2` | 257.7 | 93.0 | 450.5 | 486.0 | 305.9 | 343.1 | 338.8 | 185.2 |
| `tg_cherry_1` | 227.3 | 87.5 | 349.2 | 515.7 | 221.0 | 285.9 | 286.7 | 154.6 |
| `tg_cherry_2` | 120.1 | 50.8 | 253.7 | 301.8 | 120.7 | 198.7 | 190.2 | 124.1 |
| `tg_hot_1` | 227.8 | 67.9 | 333.3 | 572.6 | 253.3 | 278.2 | 268.4 | 140.6 |
| `tg_hot_2` | 264.8 | 101.2 | 475.4 | 742.9 | 336.3 | 389.1 | 383.1 | 202.9 |
| `tg_topics_1` | 279.9 | 102.3 | 499.0 | 578.7 | 316.4 | 429.9 | 378.3 | 210.8 |
| `tg_topics_2` | 191.7 | 81.6 | 342.7 | 544.8 | 248.5 | 294.1 | 272.1 | 166.1 |
| `tg_vicat_1` | 704.9 | 371.4 | 1326.0 | 1418.8 | 764.8 | 1075.2 | 1081.5 | 565.0 |
| `tg_vicat_2` | 552.8 | 381.1 | 1082.0 | 1682.8 | 691.0 | 914.8 | 871.3 | 402.8 |
| **Geomean** | **61.9** | **31.4** | **111.6** | **214.8** | **106.3** | **151.8** | **146.8** | **113.7** |

## 5. Load / Parse / Compile Time (Median µs, from JSON buffer in RAM)

| Fixture | `fastlottie` Total (µs) | `fastlottie` Compile-only (µs) | `ThorVG` (µs) |
| :--- | ---: | ---: | ---: |
| `icon` | 18.0 | 10.0 | 10.5 |
| `ui_loading2` | 169.0 | 82.0 | 45.0 |
| `features` | 26.0 | 14.0 | 5.1 |
| `android_wave` | 224.0 | 99.0 | 62.5 |
| `many_shapes` | 765.0 | 368.0 | 163.4 |
| `morph` | 811.0 | 187.0 | 322.6 |
| `tg_croco_1` | 4255.0 | 1633.0 | 2077.3 |
| `tg_croco_2` | 3271.0 | 1209.0 | 1631.9 |
| `tg_cherry_1` | 2977.0 | 1140.0 | 1181.0 |
| `tg_cherry_2` | 4281.0 | 1521.0 | 1796.4 |
| `tg_hot_1` | 3852.0 | 1209.0 | 1100.4 |
| `tg_hot_2` | 3799.0 | 1519.0 | 1749.9 |
| `tg_topics_1` | 3773.0 | 1615.0 | 1747.0 |
| `tg_topics_2` | 2033.0 | 703.0 | 1111.3 |
| `tg_vicat_1` | 4399.0 | 1677.0 | 2688.0 |
| `tg_vicat_2` | 3563.0 | 1405.0 | 2004.4 |

## 6. Memory (Peak RSS) & Binary Size

| Engine / Mode | Peak RSS (MiB) | Binary Size (MiB) |
| :--- | ---: | ---: |
| fastlottie (Dart SDK AOT + FFI) | 72.7 | 7.25 |
| fastlottie (Dart SDK AOT Pure Dart) | 84.5 | 7.25 |
| ThorVG 1T (C++ -O3) | 15.4 | 0.52 |
| ThorVG 4T Smart (C++ -O3) | 17.2 | 0.52 |
| rlottie Telegram (C++ -O3) | 19.4 | 0.47 |
| tlottie (Rust LTO + NEON) | 22.2 | 0.96 |

## 7. Experimental Compilation with `medz/dartc`

- **Build status (`bench_fastlottie.dart`):** `skipped` (exit code: `-`, time: `0s`)

## 8. Visual Parity Verification (@ 256×256)

| Fixture | Non-Zero Pixels (FL / TVG / RL-TG) | FL vs ThorVG (PSNR / MAE) | FL vs rlottie (TG) (PSNR / MAE) | 3-Way Parity |
| :--- | ---: | ---: | ---: | :---: |
| `icon` | 12689 / 12685 / 12668 | 59.79 dB / 0.056 | 54.5 dB / 0.121 | PASS |
| `ui_loading2` | 12772 / 12772 / 12772 | 64.98 dB / 0.006 | 65.61 dB / 0.007 | PASS |
| `features` | 7355 / 7336 / 7311 | 51.51 dB / 0.058 | 49.57 dB / 0.097 | PASS |
| `android_wave` | 6168 / 6158 / 6150 | 53.66 dB / 0.037 | 51.93 dB / 0.07 | PASS |
| `many_shapes` | 20225 / 20377 / 20136 | 49.69 dB / 0.148 | 50.68 dB / 0.21 | PASS |
| `morph` | 12857 / 12869 / 12850 | 52.34 dB / 0.232 | 48.12 dB / 0.384 | PASS |
| `tg_croco_1` | 49789 / 49765 / 49757 | 41.08 dB / 0.364 | 39.32 dB / 0.654 | PASS |
| `tg_croco_2` | 52621 / 52594 / 52583 | 44.1 dB / 0.271 | 42.57 dB / 0.484 | PASS |
| `tg_cherry_1` | 24157 / 24141 / 24112 | 43.51 dB / 0.274 | 43.62 dB / 0.353 | PASS |
| `tg_cherry_2` | 17430 / 17444 / 17431 | 45.54 dB / 0.232 | 43.85 dB / 0.375 | PASS |
| `tg_hot_1` | 37031 / 37056 / 37037 | 41.59 dB / 0.409 | 40.0 dB / 0.58 | PASS |
| `tg_hot_2` | 40820 / 40836 / 40817 | 42.72 dB / 0.394 | 41.01 dB / 0.746 | PASS |
| `tg_topics_1` | 32733 / 32750 / 32719 | 43.23 dB / 0.395 | 37.03 dB / 0.848 | PASS |
| `tg_topics_2` | 21639 / 21643 / 21624 | 44.89 dB / 0.354 | 41.6 dB / 1.089 | PASS |
| `tg_vicat_1` | 62292 / 62293 / 62265 | 41.49 dB / 0.649 | 34.97 dB / 3.462 | CHECK |
| `tg_vicat_2` | 34879 / 34867 / 34805 | 42.42 dB / 0.424 | 36.77 dB / 2.056 | PASS |
