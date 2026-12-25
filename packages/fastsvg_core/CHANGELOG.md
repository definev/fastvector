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
