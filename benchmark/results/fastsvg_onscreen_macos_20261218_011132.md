# FastSVG On-Screen Flutter Benchmark — macOS (Impeller/Metal)

- **Date:** 2026-12-18T01:12:24.633125
- **Device:** Apple M5 (macOS 27.2.1)
- **Target Refresh Rate:** 120.0 Hz (frame budget 8.33 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S4: Complex Stress Pan & Zoom (6 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **120.9** | 0.16 / 0.22 | 0.34 / 0.51 | 0.70 / 0.96 | 0.0% / 0.0% | 14.3% | 226.4 |
| FastSVG (vector) | **120.6** | 0.22 / 0.44 | 0.65 / 2.77 | 1.08 / 3.38 | 0.3% / 0.0% | 23.8% | 167.1 |

## S6: Cold Launch Storm TTFF (70 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **213.25** | 212.9–219.2 | 213.25 | 217.7 |
| FastSVG (vector) | **82.47** | 80.1–88.8 | 82.47 | 210.1 |

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **120.9** | 0.16 / 0.23 | 0.34 / 0.48 | 0.70 / 0.93 | 0.0% / 0.0% | 11.4% | 152.6 |
| FastSVG (vector) | **120.9** | 0.06 / 0.28 | 2.66 / 3.86 | 2.90 / 4.19 | 0.3% / 0.0% | 38.6% | 150.9 |

