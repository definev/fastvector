# FastSVG On-Screen Flutter Benchmark — macOS (Impeller/Metal)

- **Date:** 2026-12-18T00:27:15.734882
- **Device:** Apple M5 (macOS 27.2.1)
- **Target Refresh Rate:** 120.0 Hz (frame budget 8.33 ms)
- **Warmup / Measure:** 2s / 6s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S4: Complex Stress Pan & Zoom (6 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **120.9** | 0.20 / 0.34 | 0.41 / 0.76 | 0.72 / 1.22 | 0.0% / 0.0% | 16.6% | 193.2 |
| FastSVG (vector) | **118.6** | 0.25 / 1.41 | 2.58 / 6.79 | 3.15 / 7.25 | 2.5% / 0.0% | 59.1% | 154.0 |
| flutter_svg (SVG) | **116.6** | 0.10 / 0.38 | 2.90 / 7.42 | 3.15 / 7.97 | 4.4% / 1.1% | 55.3% | 161.1 |
| flutter_svg (.vec) | **120.6** | 0.10 / 0.41 | 2.88 / 7.28 | 3.20 / 7.61 | 3.5% / 0.3% | 55.4% | 174.7 |
| jovial_svg (SI) | **119.8** | 0.31 / 2.29 | 1.56 / 8.95 | 3.31 / 13.78 | 10.4% / 1.5% | 53.2% | 171.9 |

## S6: Cold Launch Storm TTFF (70 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **265.22** | 211.4–273.1 | 265.22 | 219.8 |
| FastSVG (vector) | **78.58** | 74.7–99.0 | 78.58 | 221.4 |
| flutter_svg (SVG) | **99.41** | 95.7–132.3 | 99.41 | 235.4 |
| flutter_svg (.vec) | **25.74** | 24.4–28.1 | 25.74 | 207.8 |
| jovial_svg (SI) | **158.07** | 157.7–159.6 | 158.07 | 239.3 |

## S7: Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **120.9** | 0.17 / 0.30 | 0.32 / 0.64 | 0.61 / 1.09 | 0.0% / 0.0% | 12.2% | 152.2 |
| FastSVG (vector) | **104.3** | 0.24 / 0.45 | 2.44 / 3.18 | 2.81 / 3.66 | 0.0% / 0.0% | 36.5% | 151.0 |
| flutter_svg (SVG) | **120.9** | 0.09 / 0.24 | 2.52 / 3.72 | 2.74 / 4.00 | 0.0% / 0.0% | 37.2% | 153.4 |
| flutter_svg (.vec) | **120.9** | 0.10 / 0.24 | 2.40 / 3.79 | 2.63 / 4.02 | 0.3% / 0.0% | 37.2% | 146.9 |
| jovial_svg (SI) | **121.0** | 0.23 / 0.45 | 0.81 / 4.49 | 1.31 / 4.71 | 0.1% / 0.0% | 32.2% | 116.5 |

