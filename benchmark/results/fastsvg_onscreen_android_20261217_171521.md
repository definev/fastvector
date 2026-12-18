# FastSVG On-Screen Flutter Benchmark — Android (Impeller/Vulkan — Pixel 7a (Android 17, arm64-v8a))

- **Date:** 2026-12-17T17:24:08.912760
- **Device:** Pixel 7a (Android 17, arm64-v8a)
- **Target Refresh Rate:** 90.0 Hz (frame budget 11.11 ms)
- **Warmup / Measure:** 3s / 8s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S1: Animated 100-Icon Wall

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **90.6** | 2.23 / 4.33 | 1.50 / 2.76 | 5.34 / 8.19 | 0.4% / 0.0% | 68.5% | 269.0 |
| FastSVG (picture) | **52.4** | 8.33 / 10.45 | 19.55 / 20.85 | 34.40 / 40.89 | 100.0% / 100.0% | 161.2% | 264.1 |
| FastSVG (vector) | **53.2** | 10.24 / 12.58 | 18.89 / 19.97 | 34.31 / 40.35 | 100.0% / 100.0% | 167.7% | 261.7 |

## S2: Infinite Scroll Feed (240 icons, 700 dp/s)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **91.0** | 1.16 / 2.02 | 2.29 / 3.37 | 5.18 / 7.48 | 0.8% / 0.0% | 71.5% | 288.0 |
| FastSVG (picture) | **91.1** | 1.20 / 1.87 | 7.98 / 10.20 | 10.60 / 13.15 | 36.4% / 0.7% | 122.6% | 293.5 |
| FastSVG (vector) | **91.2** | 1.31 / 2.21 | 7.94 / 9.83 | 10.67 / 14.28 | 36.7% / 0.4% | 122.7% | 312.8 |

## S3: Dynamic currentColor / Theme Switch (2,180+ shapes)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **70.7** | 0.91 / 42.19 | 1.24 / 2.09 | 3.93 / 71.08 | 11.3% / 11.0% | 90.3% | 293.8 |
| FastSVG (vector) | **91.1** | 6.44 / 7.30 | 7.75 / 8.34 | 15.01 / 16.41 | 99.7% / 0.0% | 152.8% | 227.3 |
| FastSVG (picture) | **85.9** | 3.62 / 5.48 | 8.04 / 9.59 | 13.31 / 31.88 | 94.0% / 7.8% | 143.6% | 237.0 |

## S4: Complex Stress Pan & Zoom (5 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **88.1** | 0.67 / 1.32 | 1.12 / 1.70 | 3.56 / 5.44 | 1.0% / 0.7% | 65.7% | 274.7 |
| FastSVG (picture) | **72.2** | 1.25 / 3.56 | 8.10 / 30.75 | 12.61 / 56.49 | 68.3% / 24.0% | 144.5% | 567.6 |
| FastSVG (vector) | **73.7** | 3.81 / 6.83 | 8.00 / 27.65 | 14.37 / 52.92 | 85.1% / 24.2% | 152.0% | 605.9 |

## S5: Heavy Real-World Showcase (5 wikimedia/app SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **89.4** | 0.79 / 1.29 | 1.19 / 1.72 | 3.92 / 5.68 | 0.8% / 0.6% | 66.6% | 243.5 |
| FastSVG (picture) | **78.3** | 1.13 / 5.32 | 5.72 / 25.57 | 8.23 / 48.69 | 16.6% / 11.3% | 100.3% | 280.8 |
| FastSVG (vector) | **78.1** | 1.87 / 10.29 | 5.48 / 24.72 | 9.04 / 51.56 | 40.3% / 11.2% | 103.9% | 280.4 |

## S6: Cold Launch Storm TTFF (69 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **264.72** | 261.1–266.2 | 264.72 | 250.4 |
| FastSVG (vector) | **144.34** | 141.7–145.0 | 144.34 | 357.6 |
| FastSVG (picture) | **140.27** | 118.8–145.8 | 140.27 | 355.9 |

