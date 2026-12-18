# FastSVG rendering regressions

The [core cases](../packages/fastsvg_core/test/adversarial_svg_test.dart) build each SVG inline. The default wrapper is a 16 × 8 viewport. The pixel helper copies premultiplied pixels from a normal draw and from a draw with an unused runtime token. It checks every pixel for agreement between the cached plan and the override executor before checking the expected result. The [Flutter cases](../packages/fastsvg/test/fastsvg_flutter_parity_test.dart) read back pixels from a recorded picture.

Run from the repository root with workspace dependencies installed.

```sh
(cd packages/fastsvg_core && dart test test/adversarial_svg_test.dart -r expanded)
(cd packages/fastsvg_core && dart test test/winding_fallback_test.dart -r expanded)
(cd packages/fastvector && dart test test/winding_rasterizer_test.dart -r expanded)
(cd packages/fastsvg && flutter test --no-pub test/fastsvg_flutter_parity_test.dart)
```

## Reproduced failures

| Stage | Minimal input or test condition | Observed failure and expected result |
| --- | --- | --- |
| XML and cascade | `<rect width="8" height="8" fill="red" q:fill="blue"/>` with `xmlns:q="urn:metadata"` | Stripping the prefix changed the first pixel to blue. Only the unqualified fill should apply. Duplicate attributes and illegal character references also reached compilation. |
| Coordinates | A unit-wide shape in `viewBox="0 0 8 4"` with root `transform="translate(3)"` | The shape began at x = 0. Applying the outer translation after the 2× viewBox scale covers columns 3 and 4. A separate test catches rounding to Float32 before a large translation cancels. |
| Path construction | `M99 99M2 1C2 9 10 9 10 1M-5 -5` | Empty moves expanded the bounds to [−5, −5, 99, 99]. The cubic reaches y = 7 at t = ½. Its bounds are [2, 1, 10, 7]. |
| Winding | `M0 0L1 1H0L1 0Z` in one pixel | Signed areas canceled to zero. Each triangular lobe covers ¼ of the pixel, giving alpha 128. The suite also checks repeated contours and oppositely directed disjoint regions. |
| Stroke | `M0 1H4M4 1H0` at width 1 | The same half-pixel was counted twice, yielding alpha 255 instead of 128. A zero-length segment wound opposite to the ordinary stroke could also cut a hole. |
| Dashes and caps | `M2 4H11` with round caps and `stroke-dasharray="0 6"` | Clamping the final gap to the end of the line invented a dot at x = 11. The only dots are at 2 and 8. A diagonal square dot separately checks tangent orientation. |
| Gradient | Black and white stops both at 0.50045 across 8192 columns | The 1024-entry lookup table switched at 4096. The first center satisfying (x + ½) / 8192 ≥ 0.50045 is 4100. Steep intervals and discontinuities use the original stops. |
| Clip and mask | Reuse a 50% wide definition in viewports 4 and 12 units wide | The second instance reused the first width. The expected covered intervals are [0, 2) and [4, 10). A half-opaque red mask checks luminance alpha near 27 and alpha-only coverage near 128. |
| Compositing | Red flood named a, blue flood, then an offset reading and redefining a | The filter read blue. Its input must resolve to the preceding red definition. Overlapping translucent dots also need a single paint operation. |
| Antialiasing | Reverse the triangle `M0 0H.5V.50390625` | One winding produced 33 and the other 32. Integer coverage must round the magnitude of twice-area identically in Dart and C. |
| Rejection and recovery | A curved dashed stroke exceeds a 16-interval limit inside a transformed opacity group | An exception left the caller inside a saved canvas state. The test draws a pixel outside the SVG viewport after the error to verify restoration. |

## Winding when polygon normalization fails

The [SVG regressions](../packages/fastsvg_core/test/winding_fallback_test.dart) use an offscreen contour with a subdivided horizontal edge to vary the number of segments without changing the visible geometry. In a 1 × 1 viewport, two copies of `M0 0H.5V1H0Z` with even-odd fill produced alpha 0 at 8,191 and 8,192 vertices, then 255 at 8,193. The old fallback integrated signed winding across the pixel and applied parity to the result. Parity must be evaluated at each point first.

| Geometry | Old alpha | Expected alpha |
| --- | ---: | ---: |
| 2,050 identical left halves, nonzero | 255 | 128 |
| Disjoint halves with opposite winding | 0 | 255 |
| Bow tie `M0 0L1 1H0L.5 0Z`, lobe areas 1/12 and 1/3 | 64 | 107 |
| 128 horizontal and 128 vertical stripes, each 1/256 wide, nonzero | 255 | 191 |
| Two identical left halves in an alpha mask over 50% opaque paint | 128 | 64 |

The stripes use only 1,024 vertices. Their intersections exhaust the split budget. A separate case triggers the coordinate guard with a distant triangle. The [polygon solver](../packages/fastvector/lib/src/geometry/polygon_boolean.dart) keeps both budgets. When normalization is unavailable, the [fallback](../packages/fastvector/lib/src/software/winding_rasterizer.dart) sweeps the transformed edges in Dart for both backend preferences. It combines coincident edges, tracks winding between crossings, and integrates only boundaries that change the fill state. It rounds the accumulated pixel area once before passing spans to the existing paint and clip operations.

The [independent reference test](../packages/fastvector/test/winding_rasterizer_test.dart) checks 5,000 seeded paths under both rules across six clipped pixels each. It partitions each pixel at all edge intersections, vertices and column crossings. Between consecutive cuts each interval has linear width, so its midpoint gives the exact mean width in real arithmetic. Ray casting classifies each interval independently. A separate SVG checks the alpha of every column when 8,192 edges cross at the same point.

## Limits of the checks

The fallback uses vertices on a 1/256-pixel grid and double-precision integration with a 1e-12 pixel-area allowance for rounding ties. It stores edges, a queue of adjacent crossings and one row of coverage differences, plus output spans. Distinct crossings can still grow quadratically with edge count. These tests do not establish a worst-case rendering time or byte equality with every native rasterizer. Curves, stroke arcs and hit tests still use approximations. The [reference fixture suite](../packages/fastsvg_core/test/conformance_test.dart) checks image differences against tolerances.
