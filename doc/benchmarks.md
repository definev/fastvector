# Performance Benchmarks

This document collects standardized software renderer benchmarks and release-build Flutter app comparisons for **FastLottie** and **FastVector**.

- Full 16-fixture software renderer report: [`benchmark/results/report.md`](../benchmark/results/report.md)
- Isolated FastVector CPU microbenchmarks: [`benchmark/fastvector/README.md`](../benchmark/fastvector/README.md)

---

## 1. Software Renderer Head-to-Head (`FastLottie 2.0.0`, Apple M5, 16 fixtures)

Standardized single-threaded uncached benchmark across 16 fixtures (6 core JSON + 10 Telegram TGS, 24 frames each, 3 warmup + 15 timed rounds) with **100% 4-way visual parity** (35.0–80.1 dB PSNR). Geometric mean median frame time in **µs/frame** (lower is faster):

| Resolution | FastLottie 1T Uncached (FFI) | FastLottie 1T Pure Dart | FastLottie 1T Retained *(opt-in)* | `tlottie` (Rust 1T) | `ThorVG 1.2` (C++ 1T) | `rlottie` (TG C++ 1T) | Uncached FFI vs ThorVG / rlottie / tlottie |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **128×128** | **78.8 µs** | 116.8 µs | 22.5 µs | 37.5 µs | 89.4 µs | 129.0 µs | **1.13×** / **1.64×** / 0.48× |
| **256×256** | **131.4 µs** | 205.2 µs | 51.2 µs | 99.6 µs | 150.7 µs | 208.3 µs | **1.15×** / **1.58×** / 0.76× |
| **512×512** | **250.5 µs** | 390.2 µs | 177.4 µs | 249.8 µs | 293.6 µs | 399.8 µs | **1.17×** / **1.60×** / **1.00×** *(1.03× on TGS)* |

Key takeaways:

- **Pure Dart (no FFI/C)** alone outperforms C++ `rlottie (TG)` across all three resolutions (`116.8` vs `129.0 µs` at `128×128`, `205.2` vs `208.3 µs` at `256×256`, `390.2` vs `399.8 µs` at `512×512`).
- **Opt-in loop coverage cache (`retainLoopCoverage: true`)** reaches `22.5` / `51.2` / `177.4 µs` — outperforming even 4-thread `ThorVG 4T Smart` (`72.6` / `113.9` / `217.0 µs`) and `tlottie (Rust)` across every resolution.
- **UTF-8 parse & compile (Apple M5, 2.0.0):** **18.0 µs – 5.54 ms** total (`9.0 µs – 1.90 ms` compile-only) across the 16-fixture suite.

---

## 2. Flutter App-Level Head-to-Head *(Release Builds)*

End-to-end Flutter frame timings and memory measured on release builds (mobile & Flutter host measurements from 1.1.0 harness; Apple M5 parse/compile updated for 2.0.0):

| Workload | FastLottie (Flutter) | Native / Alternative Baseline | Result |
| :--- | :--- | :--- | :--- |
| **16 unique stickers @ 90 Hz** *(Pixel 7a, 11.11 ms budget)* | **1.19 ms** med · 2.01 ms p95 · **0.0% jank** *(prewarm)* · **257.7 MiB** PSS<br>`1.27 ms` med · `2.21 ms` p95 *(pipeline)* | `dotlottie-android 0.18.0` (C++): 12.5 ms med (`10.9 ms` `ui+rt`), 61.7% jank<br>`lottie-android 6.7.1` (Kotlin HW): 25.5 ms med (`12.0 ms` `ui+rt`), 100% jank, 378.9 MiB PSS<br>`lottie_native` (PlatformView): 521.9 MiB PSS | **10.5×–21.4× faster frames**, lighter than pure Kotlin (incl. Flutter engine) |
| **24× shared sticker @ 120 Hz** *(Apple M5)* | **221.4 MiB** RAM · **14.0% CPU** · **0.0% jank** *(prewarm)*<br>**0.39 ms** med · 0.84 ms p95 *(pipeline)* | `lottie-ios 4.6.1` (Swift `.automatic` fallback): 3.45 GiB RAM (`3,531 MiB`), 70.2% CPU, 57.5% jank | **15.9× less RAM**, **5× lower CPU** |
| **24× shared sticker cold load** *(Pixel 7a)* | **82.4 ms** *(24× grid)* · **31.9 ms** *(single)* | `dotlottie-android 0.18.0` (C++): 677.8 ms *(24× grid)* · 112.6 ms *(single)* | **8.2× faster 24× load** *(3.5× single)* |
| **UTF-8 parse & compile** *(ARM64 release)* | **42 µs – 12.0 ms** *(Pixel 7a)*<br>**18 µs – 5.54 ms** *(Apple M5, 2.0.0)* | `lottie-android 6.7.1` (Kotlin): 320 µs – 39.2 ms *(925 µs icon)*<br>`lottie-ios 4.6.1` (Swift): 94.1 µs – 31.5 ms | **2.0×–22.0× faster** vs Kotlin<br>**3.8×–9.2× faster** vs Swift *(1.1.0 suite)* |
