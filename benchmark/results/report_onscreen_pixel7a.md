# Báo cáo Stress Test Hiển thị End-to-End trên Màn hình Pixel 7a (90 Hz)

## 1. Môi trường & Giao thức đo

- **Thiết bị:** Google Pixel 7a (Tensor G2 `GS201`, Android 17, `arm64-v8a`, màn hình **90 Hz** = ngân sách **11.11 ms/frame**, DPR `2.444`).
- **Thời điểm đo:** 2026-12-16T18:04:06
- **4 cấu hình On-Screen (`--release` AOT, ART `-m speed` cho Android native):**
  1. `FastLottie Raster (default)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.raster()` (off-UI C/NEON + shared `FastLottieRasterCache`)
  2. `FastLottie Vector (GPU)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.vector()` (GPU Impeller + `FastLottiePictureCache`)
  3. `dotlottie-android 0.18.1`: Native Android Release · `DotLottieDrawable` trên `ImageView` (C++/Rust ThorVG + Bitmap upload HWUI)
  4. `lottie-android 6.7.1 HW`: Native Android Release · `LottieAnimationView` (`RenderMode.HARDWARE`, Kotlin + Android HWUI GPU)
- **Cửa sổ đo:** 3s warmup + 10s steady-state (~900 frames @ 90 Hz), cooldown về `Thermal Status = 0` giữa mỗi lượt.
- **Chỉ số đo đồng bộ tầng OS & Framework:** SurfaceFlinger delivered FPS & present gaps (`> 16.67 ms`), end-to-end FrameTiming / FrameMetrics (`UI`, `Raster/GPU`, `Total p50/p95`), tổng CPU% toàn tiến trình (`/proc/<pid>/stat`, 100% = 1 nhân đầy), Total PSS & Graphics RAM (`dumpsys meminfo`), và Cold TTFF.

## 2. Tổng hợp theo từng Usecase Stress Test

### S1 — Chat Sticker Grid (16 unique, 4×4)

| Cấu hình | **FPS thực tế** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.52 / 4.96** | 1.24 | 1.86 | **0.2%** | **190.6%** | **275.2** | 143.9 |
| **FastLottie Vector (GPU)** | **90.0** *(FT)* | **14.97 / 21.82** | 11.77 | 8.89 | **83.8%** | **141.0%** | **256.4** | 157.6 |
| **dotlottie-android 0.18.1** | **79.8** *(SF)* | **11.08 / 17.32** | 14.54 | 1.49 | **49.7%** | **105.4%** | **151.2** | 66.7 |
| **lottie-android 6.7.1 HW** | **78.5** *(SF)* | **23.85 / 25.49** | 9.22 | 7.97 | **100.0%** | **135.9%** | **220.4** | 129.4 |

### S2 — Emoji Wall (24× shared tg_vicat_1)

| Cấu hình | **FPS thực tế** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.66 / 5.25** | 1.00 | 2.14 | **0.0%** | **66.4%** | **201.2** | 129.8 |
| **FastLottie Vector (GPU)** | **53.6** *(FT)* | **34.25 / 41.98** | 12.52 | 20.15 | **100.0%** | **166.9%** | **330.2** | 227.1 |
| **dotlottie-android 0.18.1** | **22.2** *(SF)* | **79.70 / 87.77** | 62.07 | 1.59 | **100.0%** | **110.0%** | **191.2** | 74.0 |
| **lottie-android 6.7.1 HW** | **34.5** *(SF)* | **91.69 / 101.44** | 26.87 | 28.42 | **100.0%** | **193.5%** | **308.7** | 205.6 |

### S3 — Full-Screen Hero (1× 380×380 dp)

| Cấu hình | **FPS thực tế** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **3.42 / 5.51** | 1.08 | 1.55 | **0.1%** | **92.5%** | **242.3** | 153.6 |
| **FastLottie Vector (GPU)** | **90.0** *(FT)* | **7.77 / 14.34** | 7.25 | 6.57 | **23.2%** | **99.7%** | **237.4** | 161.6 |
| **dotlottie-android 0.18.1** | **28.4** *(SF)* | **4.92 / 27.31** | 22.21 | 1.42 | **49.2%** | **74.9%** | **122.7** | 67.6 |
| **lottie-android 6.7.1 HW** | **76.8** *(SF)* | **25.07 / 25.86** | 4.09 | 12.70 | **99.9%** | **143.0%** | **259.4** | 203.4 |

### S4 — Continuous Scroll Feed (240 stickers, 600 dp/s)

| Cấu hình | **FPS thực tế** | **Frame Total p50 / p95 (ms)** | UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **FastLottie Raster (default)** | **90.0** *(FT)* | **4.87 / 6.61** | 2.61 | 2.54 | **0.2%** | **195.2%** | **281.3** | 156.4 |
| **FastLottie Vector (GPU)** | **69.9** *(FT)* | **24.29 / 32.19** | 16.24 | 14.02 | **100.0%** | **156.5%** | **378.0** | 258.7 |
| **dotlottie-android 0.18.1** | **24.1** *(SF)* | **59.60 / 125.46** | 91.12 | 2.73 | **100.0%** | **115.8%** | **246.1** | 90.4 |
| **lottie-android 6.7.1 HW** | **37.8** *(SF)* | **76.18 / 88.99** | 34.58 | 19.36 | **100.0%** | **170.2%** | **449.0** | 203.0 |

### S5 — Cold Launch Storm (16 unique TTFF)

| Cấu hình | Load/Parse 16 file (ms) | Cold TTFF đo được (ms) | Total PSS (MiB) | Graphics (MiB) | Ghi chú đo TTFF |
| :--- | ---: | ---: | ---: | ---: | :--- |
| **FastLottie Raster (default)** | **116.4** | 124.3 | 257.4 | 144.4 | Compile song song 4 worker + mount 16 widget + GPU raster frame đầu tiên |
| **FastLottie Vector (GPU)** | **110.2** | 133.8 | 247.8 | 157.4 | Compile & chuẩn bị scene song song 4 worker + mount 16 widget + Impeller frame đầu |
| **dotlottie-android 0.18.1** | **27.3** | 56.5 | 156.5 | 66.7 | Load chỉ đọc JSON string; `DotLottieDrawable` parse/init lazy trên UI thread sau frame đầu |
| **lottie-android 6.7.1 HW** | **103.1** | 269.9 | 250.7 | 125.6 | Parse 16 `LottieComposition` song song (103ms) + mount & vẽ frame đầu (270ms) |

## 3. Bảng so sánh nhanh: FPS / Frame p95 (ms) / CPU% / PSS (MiB)

| Kịch bản | `FastLottie Raster` | `FastLottie Vector` | `dotlottie-android 0.18.1` | `lottie-android 6.7.1` |
| :--- | :--- | :--- | :--- | :--- |
| **S1** Chat Sticker Grid | **90 FPS** · p95 `5.0ms` · CPU `191%` · `275 MiB` | **90 FPS** · p95 `21.8ms` · CPU `141%` · `256 MiB` | **80 FPS** · p95 `17.3ms` · CPU `105%` · `151 MiB` | **78 FPS** · p95 `25.5ms` · CPU `136%` · `220 MiB` |
| **S2** Emoji Wall | **90 FPS** · p95 `5.3ms` · CPU `66%` · `201 MiB` | **54 FPS** · p95 `42.0ms` · CPU `167%` · `330 MiB` | **22 FPS** · p95 `87.8ms` · CPU `110%` · `191 MiB` | **34 FPS** · p95 `101.4ms` · CPU `194%` · `309 MiB` |
| **S3** Full-Screen Hero | **90 FPS** · p95 `5.5ms` · CPU `92%` · `242 MiB` | **90 FPS** · p95 `14.3ms` · CPU `100%` · `237 MiB` | **28 FPS** · p95 `27.3ms` · CPU `75%` · `123 MiB` | **77 FPS** · p95 `25.9ms` · CPU `143%` · `259 MiB` |
| **S4** Continuous Scroll Feed | **90 FPS** · p95 `6.6ms` · CPU `195%` · `281 MiB` | **70 FPS** · p95 `32.2ms` · CPU `156%` · `378 MiB` | **24 FPS** · p95 `125.5ms` · CPU `116%` · `246 MiB` | **38 FPS** · p95 `89.0ms` · CPU `170%` · `449 MiB` |
| **S5** Cold Launch Storm | Load **`116ms`** · PSS `257 MiB` | Load **`110ms`** · PSS `248 MiB` | Load **`27ms`** · PSS `156 MiB` | Load **`103ms`** · PSS `251 MiB` |

> **Chú thích FPS:** *(SF)* đo từ `dumpsys SurfaceFlinger --latency`; *(FT)* đo từ số lượng `FrameTiming` thực tế Flutter hoàn tất trong cửa sổ 10.0s (tối đa 90.0 FPS). Tất cả 20 lượt đo đều bắt đầu ở `Thermal Status = 0` (`34.4–36.0 °C`).
