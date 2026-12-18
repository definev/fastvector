# FastSVG On-Screen Flutter Benchmark — macOS (Impeller/Metal)

- **Date:** 2026-12-18T00:51:46.401004
- **Device:** Apple M5 (macOS 27.2.1)
- **Target Refresh Rate:** 120.0 Hz (frame budget 8.33 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S4: Complex Stress Pan & Zoom (6 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **120.8** | 0.16 / 0.24 | 0.36 / 0.59 | 0.67 / 1.04 | 0.0% / 0.0% | 15.0% | 210.6 |
| FastSVG (vector) | **119.5** | 0.16 / 0.35 | 2.58 / 6.54 | 2.93 / 6.88 | 3.3% / 0.8% | 57.6% | 152.7 |

## S6: Cold Launch Storm TTFF (70 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **240.24** | 239.6–247.2 | 240.24 | 213.3 |
| FastSVG (vector) | **84.42** | 80.8–85.2 | 84.42 | 211.0 |

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **121.0** | 0.15 / 0.23 | 0.33 / 0.55 | 0.63 / 0.98 | 0.0% / 0.0% | 11.6% | 152.3 |
| FastSVG (vector) | **0.0** | 0.00 / 0.00 | 0.00 / 0.00 | 0.00 / 0.00 | 0.0% / 0.0% | 0.0% | 148.2 |

