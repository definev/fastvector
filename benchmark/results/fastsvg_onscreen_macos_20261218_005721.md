# FastSVG On-Screen Flutter Benchmark — macOS (Impeller/Metal)

- **Date:** 2026-12-18T00:57:41.356319
- **Device:** Apple M5 (macOS 27.2.1)
- **Target Refresh Rate:** 120.0 Hz (frame budget 8.33 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **121.0** | 0.13 / 0.17 | 0.28 / 0.38 | 0.52 / 0.67 | 0.0% / 0.0% | 10.3% | 150.7 |
| FastSVG (vector) | **121.0** | 0.14 / 0.17 | 2.38 / 3.20 | 2.65 / 3.50 | 0.0% / 0.0% | 35.0% | 149.0 |

