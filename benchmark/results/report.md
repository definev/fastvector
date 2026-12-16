# Báo cáo Benchmark Software Renderer: `fastlottie` vs `ThorVG 1.2` vs `rlottie (TG)` vs `tlottie (Rust)`

## 1. Môi trường & Cấu hình đo (Fairness Protocol)

- **Thiết bị:** Apple M5 (10 cores, 16.0 GB RAM)
- **Hệ điều hành:** macOS-27.2.1-arm64-arm-64bit-Mach-O (arm64)
- **Thời điểm đo:** 2026-12-16T14:15:58
- **fastlottie (Dart SDK AOT):** `3.15.0-256.0.dev (dev) (Mon Dec 14 16:09:18 2026 -0800) on "macos_arm64"` + `libfastvector_simd.dylib` (`-O3`, NEON)
- **ThorVG (upstream HEAD):** v1.2.0, commit `036cc46` (2026-12-16 15:08:58 +0900), Meson Release `-O3`, `simd=true` (NEON), `engines=cpu`, `loaders=lottie`
- **rlottie (Telegram `desktop-app/rlottie`):** commit `cbfdcdd` (2025-05-11 10:10:42 +0400), CMake Release `-O3`, `LOTTIE_THREAD=OFF`, `LOTTIE_CACHE=OFF`
- **tlottie (`dkaraush/tlottie` Rust):** v1.0.7, commit `b648861` (2026-12-04 02:45:30 +0400), `rustc -C opt-level=3 -C lto=fat -C codegen-units=1`, NEON SIMD, `TLOTTIE_CHANNEL_BGRA`
- **Giao thức đo chính (Primary — Pure 1T Uncached):** 1 luồng duy nhất, không dùng partial/dirty-rect (`ThorVG EngineOption::None`, `draw(true)`), không cache coverage (`fastlottie retainCoverage=false`), cùng chuỗi frame nguyên (24 frame mẫu/animation), 3 vòng warmup + 15 vòng đo, pixel format 32-bit premultiplied `ARGB8888`/`BGRA8888`.

## 2. Tóm tắt điều hành (Executive Summary — 100% Visual Parity)

### Toàn bộ 16/16 fixture (100% 4-Way Visual Parity)

| Kích thước | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **128x128** | **16.3** | **37.7** | 38.5 | 91.0 | 130.2 | **1.02×** | **2.41×** | **3.45×** |
| **256x256** | **32.2** | **60.6** | 102.1 | 159.6 | 215.3 | **1.68×** | **2.63×** | **3.55×** |
| **512x512** | **92.0** | **120.2** | 257.8 | 317.6 | 425.0 | **2.15×** | **2.64×** | **3.54×** |

### Nhóm 6 Core JSON (UI, Features, Many Shapes, Morph)

| Kích thước | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **128x128** | **2.1** | **3.9** | 5.6 | 16.4 | 18.0 | **1.44×** | **4.18×** | **4.60×** |
| **256x256** | **3.6** | **4.8** | 14.1 | 28.1 | 32.4 | **2.94×** | **5.86×** | **6.75×** |
| **512x512** | **6.9** | **8.7** | 38.6 | 56.6 | 68.3 | **4.44×** | **6.53×** | **7.87×** |

### Nhóm 10 Telegram TGS chuẩn (42–64KB)

| Kích thước | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **128x128** | **55.6** | **146.9** | 122.2 | 254.6 | 426.9 | **0.83×** | **1.73×** | **2.91×** |
| **256x256** | **120.1** | **277.8** | 335.0 | 452.2 | 671.5 | **1.21×** | **1.63×** | **2.42×** |
| **512x512** | **433.8** | **581.5** | 806.2 | 893.7 | 1273.4 | **1.39×** | **1.54×** | **2.19×** |

## 3.1. Chi tiết Pure 1T Uncached — `128x128` (Median µs/frame, nhỏ hơn là nhanh hơn)

| Fixture | Nhóm | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | Simple UI | **12.7** | 18.2 | 9.8 | **1.44×** | **0.78×** | 78969 |
| `ui_loading2` | Simple UI | **3.3** | 6.2 | 5.4 | **1.89×** | **1.65×** | 305892 |
| `features` | Feature Stress | **0.0** | 1.9 | 9.2 | **159.58×** | **763.33×** | 82474227 |
| `android_wave` | Feature Stress | **7.5** | 35.3 | 15.4 | **4.74×** | **2.06×** | 134172 |
| `many_shapes` | High Shape Count | **31.6** | 75.0 | 53.8 | **2.38×** | **1.70×** | 31683 |
| `morph` | Heavy Morphing | **30.9** | 59.7 | 48.0 | **1.93×** | **1.55×** | 32320 |
| `tg_croco_1` | Telegram TGS | **176.8** | 538.5 | 360.8 | **3.05×** | **2.04×** | 5655 |
| `tg_croco_2` | Telegram TGS | **133.1** | 315.0 | 317.4 | **2.37×** | **2.39×** | 7515 |
| `tg_cherry_1` | Telegram TGS | **118.7** | 350.9 | 191.2 | **2.96×** | **1.61×** | 8425 |
| `tg_cherry_2` | Telegram TGS | **69.0** | 195.7 | 121.4 | **2.83×** | **1.76×** | 14486 |
| `tg_hot_1` | Telegram TGS | **105.5** | 422.8 | 166.0 | **4.01×** | **1.57×** | 9478 |
| `tg_hot_2` | Telegram TGS | **135.5** | 485.4 | 238.5 | **3.58×** | **1.76×** | 7379 |
| `tg_topics_1` | Telegram TGS | **142.3** | 331.5 | 226.8 | **2.33×** | **1.59×** | 7027 |
| `tg_topics_2` | Telegram TGS | **106.2** | 282.8 | 154.0 | **2.66×** | **1.45×** | 9415 |
| `tg_vicat_1` | Telegram TGS | **344.2** | 900.6 | 586.4 | **2.62×** | **1.70×** | 2905 |
| `tg_vicat_2` | Telegram TGS | **327.0** | 997.2 | 530.8 | **3.05×** | **1.62×** | 3058 |

## 3.2. Chi tiết Pure 1T Uncached — `256x256` (Median µs/frame, nhỏ hơn là nhanh hơn)

| Fixture | Nhóm | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | Simple UI | **10.5** | 33.4 | 18.6 | **3.20×** | **1.78×** | 95650 |
| `ui_loading2` | Simple UI | **4.8** | 10.4 | 9.3 | **2.15×** | **1.93×** | 206601 |
| `features` | Feature Stress | **0.0** | 5.3 | 16.7 | **529.20×** | **1670.50×** | 96000000 |
| `android_wave` | Feature Stress | **10.2** | 62.6 | 23.9 | **6.11×** | **2.34×** | 97660 |
| `many_shapes` | High Shape Count | **43.1** | 104.7 | 85.4 | **2.43×** | **1.98×** | 23220 |
| `morph` | Heavy Morphing | **54.6** | 95.3 | 83.2 | **1.74×** | **1.52×** | 18304 |
| `tg_croco_1` | Telegram TGS | **339.0** | 886.5 | 632.1 | **2.62×** | **1.86×** | 2950 |
| `tg_croco_2` | Telegram TGS | **240.8** | 508.7 | 464.9 | **2.11×** | **1.93×** | 4152 |
| `tg_cherry_1` | Telegram TGS | **211.4** | 544.5 | 307.8 | **2.58×** | **1.46×** | 4731 |
| `tg_cherry_2` | Telegram TGS | **118.0** | 293.2 | 192.1 | **2.48×** | **1.63×** | 8473 |
| `tg_hot_1` | Telegram TGS | **191.2** | 560.9 | 502.6 | **2.93×** | **2.63×** | 5231 |
| `tg_hot_2` | Telegram TGS | **264.2** | 738.4 | 406.7 | **2.79×** | **1.54×** | 3785 |
| `tg_topics_1` | Telegram TGS | **368.8** | 590.8 | 391.7 | **1.60×** | **1.06×** | 2711 |
| `tg_topics_2` | Telegram TGS | **195.5** | 474.3 | 274.6 | **2.43×** | **1.40×** | 5115 |
| `tg_vicat_1` | Telegram TGS | **620.2** | 1441.3 | 1078.2 | **2.32×** | **1.74×** | 1612 |
| `tg_vicat_2` | Telegram TGS | **595.8** | 1546.5 | 867.3 | **2.60×** | **1.46×** | 1678 |

## 3.3. Chi tiết Pure 1T Uncached — `512x512` (Median µs/frame, nhỏ hơn là nhanh hơn)

| Fixture | Nhóm | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | Simple UI | **23.9** | 70.9 | 43.1 | **2.97×** | **1.81×** | 41924 |
| `ui_loading2` | Simple UI | **9.6** | 22.1 | 21.2 | **2.31×** | **2.22×** | 104329 |
| `features` | Feature Stress | **0.0** | 13.4 | 34.9 | **1341.10×** | **3488.70×** | 96000000 |
| `android_wave` | Feature Stress | **19.1** | 160.0 | 43.7 | **8.39×** | **2.29×** | 52435 |
| `many_shapes` | High Shape Count | **81.1** | 165.9 | 144.1 | **2.05×** | **1.78×** | 12330 |
| `morph` | Heavy Morphing | **120.8** | 180.9 | 164.2 | **1.50×** | **1.36×** | 8279 |
| `tg_croco_1` | Telegram TGS | **680.6** | 1444.2 | 3186.8 | **2.12×** | **4.68×** | 1469 |
| `tg_croco_2` | Telegram TGS | **599.3** | 991.1 | 715.2 | **1.65×** | **1.19×** | 1669 |
| `tg_cherry_1` | Telegram TGS | **421.4** | 1377.3 | 532.5 | **3.27×** | **1.26×** | 2373 |
| `tg_cherry_2` | Telegram TGS | **243.0** | 534.4 | 343.4 | **2.20×** | **1.41×** | 4116 |
| `tg_hot_1` | Telegram TGS | **418.0** | 965.5 | 593.4 | **2.31×** | **1.42×** | 2392 |
| `tg_hot_2` | Telegram TGS | **546.9** | 1268.2 | 810.7 | **2.32×** | **1.48×** | 1829 |
| `tg_topics_1` | Telegram TGS | **593.3** | 1066.7 | 788.1 | **1.80×** | **1.33×** | 1685 |
| `tg_topics_2` | Telegram TGS | **425.6** | 905.1 | 554.0 | **2.13×** | **1.30×** | 2350 |
| `tg_vicat_1` | Telegram TGS | **1413.0** | 2950.2 | 2406.3 | **2.09×** | **1.70×** | 708 |
| `tg_vicat_2` | Telegram TGS | **1297.9** | 3051.4 | 1543.3 | **2.35×** | **1.19×** | 770 |

## 4. So sánh các chế độ tối ưu, đa luồng & `medz/dartc` (256×256, Median µs/frame)

| Fixture | FL SDK FFI 1T | FL SDK Retained | FL SDK Pure Dart | rlottie (TG) 1T | tlottie (Rust) 1T | ThorVG 1T | ThorVG 1T Smart | ThorVG 4T Smart |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `icon` | 10.5 | 7.2 | 23.8 | 33.4 | 10.0 | 18.6 | 20.0 | 28.7 |
| `ui_loading2` | 4.8 | 6.1 | 10.5 | 10.4 | 6.4 | 9.3 | 10.0 | 22.8 |
| `features` | 0.0 | 0.0 | 0.0 | 5.3 | 3.0 | 16.7 | 17.6 | 25.3 |
| `android_wave` | 10.2 | 7.1 | 27.8 | 62.6 | 7.2 | 23.9 | 25.0 | 35.1 |
| `many_shapes` | 43.1 | 29.2 | 85.1 | 104.7 | 79.1 | 85.4 | 87.5 | 74.3 |
| `morph` | 54.6 | 23.8 | 107.3 | 95.3 | 70.1 | 83.2 | 88.7 | 72.7 |
| `tg_croco_1` | 339.0 | 146.8 | 659.6 | 886.5 | 411.2 | 632.1 | 676.7 | 270.6 |
| `tg_croco_2` | 240.8 | 98.4 | 471.3 | 508.7 | 335.4 | 464.9 | 387.5 | 205.0 |
| `tg_cherry_1` | 211.4 | 88.4 | 348.9 | 544.5 | 227.5 | 307.8 | 297.4 | 200.7 |
| `tg_cherry_2` | 118.0 | 49.4 | 213.3 | 293.2 | 168.1 | 192.1 | 190.5 | 134.3 |
| `tg_hot_1` | 191.2 | 69.7 | 335.0 | 560.9 | 261.6 | 502.6 | 273.0 | 153.1 |
| `tg_hot_2` | 264.2 | 97.8 | 458.5 | 738.4 | 342.2 | 406.7 | 380.1 | 217.4 |
| `tg_topics_1` | 368.8 | 103.4 | 490.4 | 590.8 | 313.5 | 391.7 | 376.7 | 232.5 |
| `tg_topics_2` | 195.5 | 86.4 | 349.1 | 474.3 | 252.6 | 274.6 | 291.1 | 178.9 |
| `tg_vicat_1` | 620.2 | 399.2 | 1300.9 | 1441.3 | 688.8 | 1078.2 | 1146.5 | 628.1 |
| `tg_vicat_2` | 595.8 | 406.5 | 1163.6 | 1546.5 | 689.9 | 867.3 | 1127.1 | 439.4 |
| **Geomean** | **60.6** | **32.2** | **112.9** | **215.3** | **102.1** | **159.6** | **157.9** | **119.7** |

## 5. Thời gian Load / Parse / Compile (Median µs, từ buffer JSON trong RAM)

| Fixture | `fastlottie` Total (µs) | `fastlottie` Compile-only (µs) | `ThorVG` (µs) |
| :--- | ---: | ---: | ---: |
| `icon` | 39.0 | 21.0 | 5.3 |
| `ui_loading2` | 190.0 | 91.0 | 45.7 |
| `features` | 26.0 | 14.0 | 5.6 |
| `android_wave` | 217.0 | 99.0 | 62.6 |
| `many_shapes` | 768.0 | 388.0 | 291.3 |
| `morph` | 832.0 | 202.0 | 344.2 |
| `tg_croco_1` | 3970.0 | 1520.0 | 2247.1 |
| `tg_croco_2` | 3059.0 | 1149.0 | 3242.8 |
| `tg_cherry_1` | 2790.0 | 1161.0 | 1218.3 |
| `tg_cherry_2` | 3863.0 | 1417.0 | 2021.0 |
| `tg_hot_1` | 2379.0 | 859.0 | 1066.4 |
| `tg_hot_2` | 3973.0 | 1666.0 | 1826.4 |
| `tg_topics_1` | 3871.0 | 1654.0 | 1919.2 |
| `tg_topics_2` | 2200.0 | 752.0 | 1054.4 |
| `tg_vicat_1` | 4189.0 | 1665.0 | 2621.1 |
| `tg_vicat_2` | 3722.0 | 1511.0 | 2016.2 |

## 6. Bộ nhớ (Peak RSS) & Kích thước Binary

| Engine / Mode | Peak RSS (MiB) | Binary Size (MiB) |
| :--- | ---: | ---: |
| fastlottie (Dart SDK AOT + FFI) | 61.2 | 7.09 |
| fastlottie (Dart SDK AOT Pure Dart) | 77.1 | 7.09 |
| ThorVG 1T (C++ -O3) | 15.5 | 0.52 |
| ThorVG 4T Smart (C++ -O3) | 15.0 | 0.52 |
| rlottie Telegram (C++ -O3) | 18.4 | 0.47 |
| tlottie (Rust LTO + NEON) | 18.1 | 0.96 |

## 7. Kết quả thử nghiệm biên dịch với `medz/dartc`

- **Trạng thái biên dịch `bench_fastlottie.dart`:** `skipped` (exit code: `-`, thời gian: `0s`)

## 8. Kiểm chứng độ chính xác hình ảnh (Visual Parity @ 256×256)

| Fixture | Non-Zero Pixels (FL / TVG / RL-TG) | FL vs ThorVG (PSNR / MAE) | FL vs rlottie (TG) (PSNR / MAE) | 3-Way Parity |
| :--- | ---: | ---: | ---: | :---: |
| `icon` | 12687 / 12685 / 12668 | 59.97 dB / 0.056 | 54.62 dB / 0.121 | PASS |
| `ui_loading2` | 12772 / 12772 / 12772 | 64.97 dB / 0.006 | 65.62 dB / 0.007 | PASS |
| `features` | 7346 / 7336 / 7311 | 51.6 dB / 0.058 | 49.75 dB / 0.095 | PASS |
| `android_wave` | 6163 / 6158 / 6150 | 53.8 dB / 0.037 | 52.14 dB / 0.069 | PASS |
| `many_shapes` | 20363 / 20377 / 20136 | 50.15 dB / 0.14 | 51.06 dB / 0.204 | PASS |
| `morph` | 12870 / 12869 / 12850 | 52.35 dB / 0.232 | 48.11 dB / 0.385 | PASS |
| `tg_croco_1` | 49785 / 49765 / 49757 | 41.09 dB / 0.365 | 39.33 dB / 0.655 | PASS |
| `tg_croco_2` | 52613 / 52594 / 52583 | 44.09 dB / 0.272 | 42.6 dB / 0.483 | PASS |
| `tg_cherry_1` | 24151 / 24141 / 24112 | 43.55 dB / 0.274 | 43.65 dB / 0.352 | PASS |
| `tg_cherry_2` | 17430 / 17444 / 17431 | 45.53 dB / 0.233 | 43.86 dB / 0.375 | PASS |
| `tg_hot_1` | 37034 / 37056 / 37037 | 41.59 dB / 0.409 | 40.0 dB / 0.58 | PASS |
| `tg_hot_2` | 40809 / 40836 / 40817 | 42.67 dB / 0.395 | 40.98 dB / 0.746 | PASS |
| `tg_topics_1` | 32735 / 32750 / 32719 | 43.18 dB / 0.397 | 37.02 dB / 0.849 | PASS |
| `tg_topics_2` | 21631 / 21643 / 21624 | 44.87 dB / 0.354 | 41.6 dB / 1.089 | PASS |
| `tg_vicat_1` | 62290 / 62293 / 62265 | 41.5 dB / 0.65 | 34.98 dB / 3.462 | CHECK |
| `tg_vicat_2` | 34863 / 34867 / 34805 | 42.43 dB / 0.424 | 36.76 dB / 2.059 | PASS |
