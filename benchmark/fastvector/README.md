# FastVector CPU Benchmark

This benchmark calls `fastvector` directly using Dart AOT. Each combination of operation, size, and mode runs in its own process. No Lottie files, Flutter engine, mobile device, or external comparison library is required.

## Running from the repository root

Requires Python 3, the workspace Dart SDK, and a C compiler for Native Assets. Run `flutter pub get` if the workspace is not yet initialized. The runner uses only the Python standard library and limits the build hook to `--root-package=fastvector`.

```sh
# Run all 22 cases × 3 sizes × 2 modes
python3 benchmark/fastvector/run.py

# Compare mask intersection and clip overhead when drawing repeatedly
python3 benchmark/fastvector/run.py --cases coverage smallMask direct clipped

# Compare direct drawing, layer drawing, and both blur-bounds variants
python3 benchmark/fastvector/run.py --cases badge layer blur blurBounds

# Quick run for gradient-related operations
python3 benchmark/fastvector/run.py --cases solid linear horizontal vertical radial radialFade --sizes 256 512

# Verify all cases at 64 px and invalid argument handling
python3 benchmark/fastvector/test_runner.py
```

By default, results are written to `build/bench/fastvector_cpu/results.json`. Pass `--output <file>` to keep multiple runs. The [PR 01 baseline](../results/fastvector_baseline.json) is stored separately. For comparisons, use the same device, SDK, benchmark configuration, and sizes. Run sequentially on an idle machine, verify checksums, and compare p50 and p95 per `(case, mode, size)`.

## Cases

| Name | Single operation |
| --- | --- |
| `flatten` | Flattens four cubic Bézier curves into a closed contour with tolerance set to 0.25 px |
| `stroke` | Expands a 4 px stroke with round joins on a pre-flattened contour |
| `boolean` | Intersects the contour with an off-center rectangle |
| `scanline` | Rasterizes the contour into pixel coverage runs (RLE spans) |
| `coverage` | Intersects two pre-built RLE masks from the contour and rectangle |
| `smallMask` | Intersects the same contour with a centered 24×24 box. Both RLE masks are created before timing |
| `solid`, `linear`, `radial` | Fills the entire surface with a solid color or two-stop gradient. Linear is diagonal; radial has radius equal to half the width |
| `horizontal`, `vertical` | Same two opaque colors as `linear`. Horizontal repeats the same color ramp on every row; vertical has a single color per row |
| `radialFade` | Centered gradient with radius equal to one-third of the width, fading from opaque to transparent. Rows completely outside the radius leave the background untouched |
| `badge`, `layer`, `blur` | Draws a centered 24×24 badge directly, through an alpha-128 layer bounded to the box, or through a full-surface blur layer with sigma 1 px |
| `bezierBadge` | Redraws a closed path of two cubic Bézier curves inside a 24×24 box. The path is created before timing; flattening and rasterization are timed on every draw |
| `blurBounds` | Same content and sigma as `blur`, passing the 24×24 bounds to `saveBlurLayer`. The runner verifies both checksums match when both variants are run in the same mode and size |
| `allocate` | Creates a `PixelBufferSurface`, writes the first pixel, reads the first and last pixels, then disposes. The OS may lazily commit memory pages |
| `direct`, `record`, `replay` | Same 16-rectangle grid. Separately measures direct drawing, clearing and re-recording into a recorder, or replaying recorded commands (including rasterization) |
| `clipped` | Draws the same grid as `direct` with a centered rectangular clip whose width and height are 75% of the surface. The clip is created once before timing. Sizes divisible by 8 yield integer-pixel clip edges |

## Reading the metrics

- **Mode** — `dart` disables geometry and raster kernels (pixels and spans may still live in native memory). `native` prefers native kernels when supported and fails if the library is missing. Some operations still run in Dart or fall back to Dart when exceeding kernel limits.
- **Timing** — `firstUs` is the first call after fixture setup, excluding process startup. The runner doubles the batch size until reaching `--target-us 2000` or 65,536 ops. After `--warmup 5` warmup batches, it times `--rounds 31` batches. `p50Us` and `p95Us` are nearest-rank (ceiling) percentiles of the **mean time per op within each batch**. `batch` records the operation count per batch.
- **Memory** — `maxRssBytes` is peak process RSS, including the Dart runtime, fixtures, scratch buffers, and verification steps. Do not infer bytes allocated per draw from RSS.
- **Kernels** — Enables `FASTLOTTIE_TELEMETRY` in both modes. `kernelCallsPerOp` counts instrumented geometry and raster kernel calls. `geometryCopyBytesPerOp` counts only geometry-copy bytes recorded by the native counter. For example, a gradient command may call C to compute coverage and sample colors in Dart.
- **Write throughput** — `outputGBps` for `solid` is `4 bytes × pixel count / p50`, in decimal GB/s. This is output pixel volume divided by draw time, not a direct DRAM bandwidth measurement.
- **Verification** — Surfaces are reused across draws, so alpha can accumulate. Outside the timed window, checksums of the first draw and one post-warmup draw are compared on a cleared background. The runner fails on empty or unstable output, mismatches among the three grid-drawing variants, or kernel calls in `dart` mode. Checksum differences between the two modes are flagged for separate review. Cross-backend golden image checks belong to PR 02.

## 2026-12-12 Baseline

Apple M5, macOS ARM64, Dart 3.15.0-219.0.dev AOT, engine `327f26b`. Table lists p50 at 512×512 in µs/op. All 45 Dart/native pairs had matching checksums on this sample set.

| Operation | Dart | Native-preferred |
| --- | ---: | ---: |
| Scanline | 24.008 | 8.125 |
| Solid fill | 33.617 | 18.580 |
| Linear gradient | 3,670.375 | 3,617.625 |
| Radial gradient | 3,687.584 | 3,656.625 |
| 24×24 badge | 1.257 | 0.415 |
| Badge in layer | 4.089 | 3.154 |
| Badge with full-surface blur | 8,039.375 | 8,239.333 |

At this size, scanline is substantially faster with native kernels enabled. Both gradients still take roughly 3.6 ms per fill. When evaluating PR 03, compare all three sizes against `solid`. For PR 04, keep the 24×24 badge fixed, vary the surface size, and compare `badge`, `layer`, `blur`, and peak RSS.

### Layer memory from PR 04

The PR 01 baseline includes 15 cases. Compare `blurBounds` against `blur` in the same run to evaluate passing explicit draw bounds. At 512×512, `blur` still needs a 1 MiB layer and scans the entire layer for content. With `blurBounds`, 3 px padding on each side brings the layer size to 30×30. Both use a 30×24 scratch buffer for the horizontal pass. Total pixel storage for the bounded layer and scratch buffer is 6,480 bytes, excluding the destination surface and bookkeeping overhead.

Each canvas retains at most one idle layer and one blur scratch buffer, each capped at 1 MiB. Active nested layers are allocated separately. Call `dispose()` on the canvas to release retained memory.
