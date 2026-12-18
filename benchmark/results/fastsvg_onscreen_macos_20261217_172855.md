# FastSVG On-Screen Flutter Benchmark — macOS (Impeller/Metal)

- **Date:** 2026-12-17T17:30:06.723507
- **Device:** Apple M5 (macOS 27.2.1)
- **Target Refresh Rate:** 120.0 Hz (frame budget 8.33 ms)
- **Warmup / Measure:** 3s / 8s (S6: 3 cold processes/engine)
- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`

## S1: Animated 100-Icon Wall

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **121.0** | 0.70 / 1.28 | 0.58 / 1.13 | 1.41 / 2.56 | 0.0% / 0.0% | 22.8% | 183.6 |

## S2: Infinite Scroll Feed (240 icons, 700 dp/s)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **121.0** | 0.38 / 0.59 | 0.75 / 1.22 | 1.31 / 2.05 | 0.0% / 0.0% | 26.1% | 193.3 |

## S3: Dynamic currentColor / Theme Switch (2,180+ shapes)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **121.0** | 0.28 / 0.52 | 0.41 / 0.82 | 0.84 / 1.51 | 0.0% / 0.0% | 26.4% | 176.0 |

## S4: Complex Stress Pan & Zoom (5 stress SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **121.0** | 0.16 / 0.25 | 0.32 / 0.56 | 0.62 / 1.01 | 0.0% / 0.0% | 12.7% | 210.6 |

## S5: Heavy Real-World Showcase (5 wikimedia/app SVGs)

| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | RSS (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| FastSVG (raster/default) | **98.5** | 0.20 / 0.33 | 0.45 / 0.91 | 0.81 / 1.45 | 0.0% / 0.0% | 14.1% | 154.8 |

## S6: Cold Launch Storm TTFF (69 cold SVGs)

| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |
|---|---:|---:|---:|---:|
| FastSVG (raster/default) | **65.22** | 54.1–72.3 | 65.22 | 219.3 |

