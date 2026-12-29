## 0.4.0

- Compile CSS `@keyframes` and animation declarations into scene tracks, including transforms, opacity, stroke dash offsets, inset clips, and supported colors and stroke widths.
- Sample animation tracks at a supplied draw time, including timing functions, delays, iteration counts, directions, fill modes, host triggers, and reduced-motion rules.

## 0.3.0

- **Morph quality & visual fidelity:**
  - Added optimal circular seam alignment and inclusive `[0..1]` loop sampling for open ↔ closed contour morphs, eliminating abrupt closing/opening snaps.
  - Fixed `nonZero` multi-island inversion by canonicalizing winding per spatially disjoint root tree (with O(1) AABB pre-checks before containment ray-casting).
  - Added scene-level rigid-block alignment (`applyMorphGlobalAlignment`) so rotating/scaling multi-layer icons stay locked together instead of detaching along straight chords.
  - Added true linear and radial gradient morphing (including gradient ↔ solid and stop token/`currentColor` resolution) and LUT-accelerated premultiplied Oklab color interpolation.
  - Added mid-morph support for `FastSvgDrawContext.palette`, `idOverrides`, `classOverrides`, `<g id>` inheritance, `non-scaling-stroke`, `paint-order`, `mix-blend-mode`, `preserveAspectRatio` interpolation, and zero-length round/square-cap stroke dots.
  - Added `velocity` capture on `FastSvgMorphPlan.snapshot(...)` and `FastSvgMorphPlan.projectedVelocity` for directional spring retargeting.
- **Morph performance:**
  - Generalized lossless plan-time piecewise-linear vertex compaction (`MorphPathPlan.compactForDraw`) across open polylines, closed polygons, and collapsing/emerging shapes (41–64% fewer per-frame vertices on icon corpora).
  - Fused interpolation and simplification into a single zero-allocation `writeToPath` pass, removed per-layer closures and per-frame `tint` paint allocations in `FastSvgMorphPlan.draw`, and pruned invisible ghost layers during continuous retargeting (`peak_layers` reduced from 29 to 17).
  - Eliminated redundant `Float64List` copies in `MorphContourBuilder`/`MorphShape`, added epsilon tolerance in `_isElevatedLine`, warm-started `_invertArcLength`, and reused precomputed energies in `_procrustesShifted`.

## 0.2.1

- Lowered Dart SDK constraint from `^3.14.0` to `^3.11.0`, relaxed `test` dev_dependency to `^1.25.15`, and updated `fastvector` dependency to `^0.2.3`.
- Replaced Dart 3.12 private named parameters in `FastSvgMorphPlan._` and `_DrawScratch` with standard named parameters + initializer lists.
- Formatted sources to match Dart 3.11 `dart_style`.

## 0.2.0

- Added contour sampling, path matching, and SVG scene morphing with `FastSvgMorphPlan`, reusable scratch buffers and snapshots for retargeting.
- Resting frames draw the original scenes. Intermediate frames use sampled geometry and approximate gradient colors. Images and patterns do not participate in the morph.
- Optimized straight strokes and projection during interpolation.

## 0.1.0

### New APIs
- **Parsing & compilation (`package:fastsvg_core/fastsvg_core.dart`):** `FastSvgDocument.parse`, `FastSvgDocument.parseBytes`, `FastSvgScene`, `SvgCompileOptions`, `SvgLimits`, `SvgDiagnosticMode` (`tolerant` / `strict`), `SvgDiagnostic`, `SvgParseException`, and `SvgStrictException`.
- **Network & file loading:** `FastSvgDocument.loadNetwork`, `fetchNetworkBytes`, `clearNetworkDiskCache`, `loadFile`, `readFileBytes`, `statFile`, `FastSvgCancelToken`, `SvgRequestCoalescer`, `FastSvgNetworkException`, `FastSvgNetworkCancelledException`, and `FastSvgFileException` (native `dart:io` HTTP + LRU disk cache & file I/O; browser `fetch` on Web).
- **Headless & canvas rendering:** `FastSvgScene.draw(...)` (portable across CPU `SoftwareVectorBackend` and Flutter `FlutterVectorCanvas`) and `FastSvgScene.renderToSurface(...)` for premultiplied BGRA8888 output.
- **Zero-reparse runtime styling:** `FastSvgDrawContext` (`currentColor`, `tint`, CSS `var(--token)` `tokens`, `#id` / `.class` `FastSvgNodeOverride`, SF-Symbols-inspired `FastSvgPalette`, and `strokeWidthScale`).
- **Vector hit-testing:** `FastSvgScene.hitTest(...)` and `FastSvgScene.hitTestAll(...)` returning `FastSvgHitResult` with transform, clip, fill-rule, stroke, and `pointer-events` fidelity.

### Highlights
- Initial release of `fastsvg_core`: dependency-free streaming XML/path/CSS parser (with fast UTF-16 XML scanning and Base64 data-URI decoding, #107) and compile-once static SVG scene engine built on `fastvector`.
- Secure Static Mode by default: rejects DTD/XXE, `<script>`, inline event handlers, and external `<image>` URLs unless explicitly opted in, with configurable `SvgLimits`.
- Supports SVG geometry & path commands, transforms (`transform-origin`/`transform-box`), viewBox/preserveAspectRatio, linear & radial gradients (`gradientTransform`, `objectBoundingBox`), `<defs>`/`<symbol>`/`<use>`, multi-child and grouped `<clipPath>` (#96), `<mask>` (BT.709 luminance & alpha), Filter DAG with shared filter result reuse across branches (#97) (`feGaussianBlur`, `feDropShadow`, `feOffset`, `feFlood`, `feComposite`, `feMerge`, `feColorMatrix`, `feBlend`), `mix-blend-mode`, `<marker>` (including `context-fill`/`context-stroke`), `non-scaling-stroke`, `paint-order`, `<image>` (data URI raster & nested `data:image/svg+xml`), `<pattern>` (including Figma image fills and `patternTransform`), `<switch>` (`systemLanguage`), and CSS `<style>` selectors/variables with runtime paint preservation (#96).
- Validated against `rsvg-convert` across 29 P0+P1+P2 conformance fixtures (including complex filter/mask artwork) and adversarial regression suites.
