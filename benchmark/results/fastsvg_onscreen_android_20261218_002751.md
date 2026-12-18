# FastSVG On-Screen Flutter Benchmark — Android (Impeller/Vulkan — Pixel 7a (Android 17, arm64-v8a))

- **Date:** 2026-12-18T00:33:21.548669
- **Device:** Pixel 7a (Android 17, arm64-v8a)
- **Target Refresh Rate:** 90.0 Hz (frame budget 11.11 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S4: Complex Stress Pan & Zoom (6 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **90.8** | 0.72 / 1.38 | 1.01 / 1.57 | 3.26 / 5.21 | 0.0% / 0.0% | 64.0% | 301.6 |
| FastSVG (vector) | **69.3** | 3.42 / 6.64 | 7.79 / 37.74 | 14.31 / 72.33 | 77.2% / 23.3% | 152.5% | 652.0 |
| flutter_svg (SVG) | **64.4** | 1.07 / 3.03 | 8.40 / 34.35 | 12.20 / 64.66 | 24.8% / 4.9% | 133.8% | 580.9 |
| flutter_svg (.vec) | **61.3** | 1.16 / 3.22 | 8.78 / 38.51 | 13.04 / 69.74 | 67.9% / 33.7% | 135.0% | 545.0 |
| jovial_svg (SI) | **55.6** | 4.54 / 13.48 | 8.76 / 49.45 | 18.67 / 93.03 | 85.9% / 38.6% | 147.4% | 594.1 |

## S6: Cold Launch Storm TTFF (70 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **676.34** | 654.3–793.0 | 676.34 | 269.2 |
| FastSVG (vector) | **207.41** | 206.6–217.0 | 207.41 | 374.6 |
| flutter_svg (SVG) | **331.13** | 309.5–363.4 | 331.13 | 377.6 |
| flutter_svg (.vec) | **213.84** | 211.1–231.8 | 213.84 | 345.1 |
| jovial_svg (SI) | **498.43** | 485.1–503.1 | 498.43 | 352.4 |

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 0.61 / 1.25 | 1.12 / 1.56 | 3.26 / 4.78 | 0.0% / 0.0% | 58.0% | 223.7 |
| FastSVG (vector) | **90.9** | 2.45 / 3.95 | 3.36 / 5.06 | 7.38 / 9.90 | 1.6% / 0.0% | 93.3% | 226.7 |
| flutter_svg (SVG) | **91.0** | 0.64 / 1.31 | 1.87 / 2.69 | 4.12 / 5.92 | 0.0% / 0.0% | 63.9% | 214.5 |
| flutter_svg (.vec) | **91.0** | 0.66 / 1.29 | 1.83 / 2.56 | 3.86 / 5.44 | 0.2% / 0.0% | 61.8% | 213.1 |
| jovial_svg (SI) | **86.5** | 1.29 / 2.31 | 5.44 / 13.99 | 8.42 / 24.32 | 21.4% / 7.1% | 111.7% | 666.8 |

