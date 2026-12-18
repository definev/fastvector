# FastSVG On-Screen Flutter Benchmark — Android (Impeller/Vulkan — Pixel 7a (Android 17, arm64-v8a))

- **Date:** 2026-12-18T00:56:46.892088
- **Device:** Pixel 7a (Android 17, arm64-v8a)
- **Target Refresh Rate:** 45.0 Hz (frame budget 22.22 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S4: Complex Stress Pan & Zoom (6 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 0.66 / 1.11 | 0.87 / 1.50 | 2.96 / 4.63 | 0.0% / 0.0% | 60.1% | 291.7 |
| FastSVG (vector) | **73.2** | 0.94 / 2.20 | 7.76 / 27.99 | 10.96 / 53.57 | 48.1% / 23.0% | 133.0% | 385.0 |

## S6: Cold Launch Storm TTFF (70 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **710.62** | 701.5–733.3 | 710.62 | 261.1 |
| FastSVG (vector) | **224.41** | 222.1–240.6 | 224.41 | 343.2 |

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 0.85 / 1.35 | 1.40 / 1.84 | 4.08 / 5.48 | 0.2% / 0.0% | 68.4% | 216.4 |
| FastSVG (vector) | **91.0** | 0.30 / 1.03 | 0.62 / 2.51 | 1.73 / 5.24 | 0.0% / 0.0% | 46.4% | 206.1 |

