# FastSVG On-Screen Flutter Benchmark — Android (Impeller/Vulkan — Pixel 7a (Android 17, arm64-v8a))

- **Date:** 2026-12-18T01:14:07.049825
- **Device:** Pixel 7a (Android 17, arm64-v8a)
- **Target Refresh Rate:** 90.0 Hz (frame budget 11.11 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S4: Complex Stress Pan & Zoom (6 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 0.69 / 1.32 | 0.91 / 1.54 | 3.06 / 4.59 | 0.2% / 0.0% | 62.9% | 301.7 |
| FastSVG (vector) | **88.8** | 0.77 / 2.02 | 1.75 / 6.71 | 4.08 / 10.73 | 4.3% / 1.7% | 86.8% | 315.3 |

## S6: Cold Launch Storm TTFF (70 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **642.50** | 638.7–680.7 | 642.50 | 259.8 |
| FastSVG (vector) | **230.14** | 228.8–235.2 | 230.14 | 302.5 |

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 0.30 / 1.05 | 0.39 / 1.49 | 1.55 / 4.33 | 0.0% / 0.0% | 42.2% | 208.2 |
| FastSVG (vector) | **91.0** | 0.31 / 1.15 | 0.68 / 2.52 | 1.76 / 5.25 | 0.0% / 0.0% | 48.4% | 213.6 |

