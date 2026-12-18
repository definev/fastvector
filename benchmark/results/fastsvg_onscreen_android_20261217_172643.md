# FastSVG On-Screen Flutter Benchmark — Android (Impeller/Vulkan — Pixel 7a (Android 17, arm64-v8a))

- **Date:** 2026-12-17T17:28:08.164146
- **Device:** Pixel 7a (Android 17, arm64-v8a)
- **Target Refresh Rate:** 90.0 Hz (frame budget 11.11 ms)
- **Warmup / Measure:** 3s / 8s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S1: Animated 100-Icon Wall

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **90.9** | 2.97 / 4.95 | 1.78 / 2.94 | 6.39 / 9.50 | 1.2% / 0.0% | 80.1% | 264.4 |

## S2: Infinite Scroll Feed (240 icons, 700 dp/s)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 1.32 / 2.56 | 2.12 / 3.26 | 5.34 / 8.08 | 0.1% / 0.0% | 73.4% | 287.0 |

## S3: Dynamic currentColor / Theme Switch (2,180+ shapes)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **88.8** | 1.08 / 2.32 | 1.22 / 1.89 | 3.92 / 9.33 | 3.8% / 0.4% | 97.5% | 310.8 |

## S4: Complex Stress Pan & Zoom (5 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 0.47 / 1.25 | 0.92 / 1.53 | 2.88 / 4.92 | 0.3% / 0.0% | 54.0% | 282.7 |

## S5: Heavy Real-World Showcase (5 wikimedia/app SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **90.9** | 0.51 / 1.22 | 0.97 / 1.59 | 2.96 / 5.12 | 0.4% / 0.0% | 56.2% | 261.6 |

## S6: Cold Launch Storm TTFF (69 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **212.68** | 198.3–224.6 | 212.68 | 256.8 |

