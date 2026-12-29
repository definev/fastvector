# fastsvg_core

Pure-Dart SVG parser, security sandbox, compile-once static scene engine,
zero-reparse runtime styling, vector hit-testing, and headless renderer built
on [`fastvector`](https://pub.dev/packages/fastvector).

> Building a Flutter app? Use [`package:fastsvg`](https://pub.dev/packages/fastsvg), which re-exports `fastsvg_core` and adds `FastSvg` widgets, `FastSvgController`, and a shared multi-core raster cache.

---

## Highlights

- **Zero external parser dependencies** — Streaming XML, SVG path (`M/L/H/V/C/S/Q/T/A/Z`), and CSS `<style>` parser in pure Dart.
- **Compile once into an immutable `FastSvgScene`** — Share one scene across canvases, sizes, themes, and isolates without re-parsing XML.
- **Portable across CPU SIMD & Flutter GPU** — Renders through `fastvector`'s `VectorCanvas` (C11 NEON/SSE2 native kernels, Wasm SIMD, pure Dart fallback, or Flutter's `FlutterVectorCanvas`).
- **Hardened network & file loaders** — `FastSvgDocument.loadNetwork` (HTTP/HTTPS-only, streaming byte budgets, request coalescing, and cancellation tokens on both native `dart:io` and Web `fetch`; cross-origin sensitive header stripping and validate-before-write LRU disk caching apply to native `dart:io`) and `FastSvgDocument.loadFile` (pre-read `stat()` check & byte-capped streaming on `dart:io`).
- **Zero-reparse runtime styling** — Override `currentColor`, `tint`, CSS custom properties (`var(--token)`), `#id` / `.class` properties (`FastSvgNodeOverride`), SF-Symbols-style `FastSvgPalette`, and `strokeWidthScale` at draw time via `FastSvgDrawContext`.
- **CSS keyframe sampling** — Compile supported `@keyframes` and draw a frame with `FastSvgDrawContext(animationTime: ...)`, including host-triggered rules and reduced-motion handling.
- **Curve-accurate vector hit-testing** — `scene.hitTest(point)` / `scene.hitTestAll(point)` honor transforms, clips, fill rules (`nonZero`/`evenOdd`), stroked paths, `pointer-events`, and active overrides.
- **Secure Static Mode by default** — Rejects DTD/XXE, `<script>`, inline event handlers, and external `<image>` URLs, with configurable `SvgLimits` and `tolerant` / `strict` diagnostics.

---

## Installation

Requires **Dart `^3.11.0`**.

```sh
dart pub add fastsvg_core fastvector
```

---

## Quick Start (Headless Rendering & Hit-Testing)

```dart
import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';

void main() {
  const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <style>
    .bg { fill: var(--bg, #1E293B); }
    .accent { fill: currentColor; }
  </style>
  <rect id="card" class="bg" x="4" y="4" width="56" height="56" rx="14" />
  <circle id="dot" class="accent" cx="32" cy="32" r="14" />
</svg>
''';

  final scene = FastSvgDocument.parse(svg);

  const drawContext = FastSvgDrawContext(
    currentColor: Color32(0xFF38BDF8),
    tokens: {'--bg': Color32(0xFF0F172A)},
  );

  // Curve-accurate vector hit test
  final hit = scene.hitTest(const Offset2D(32, 32), context: drawContext);
  print('Hit node: #${hit?.nodeId}');

  // Render headlessly to premultiplied BGRA8888 pixels
  final backend = SoftwareVectorBackend();
  final surface = scene.renderToSurface(
    backend,
    128,
    128,
    context: drawContext,
  );
  try {
    final bgra = surface.copyBgraBytes();
    print('Rendered ${bgra.length} bytes');
  } finally {
    surface.dispose();
    backend.dispose();
  }
}
```

---

## Security & Diagnostics

Use `SvgCompileOptions` to tighten budgets or fail fast in CI:

```dart
final scene = FastSvgDocument.parseBytes(
  utf8Bytes,
  options: const SvgCompileOptions(
    mode: SvgDiagnosticMode.strict,
    limits: SvgLimits(
      maxSourceBytes: 512 * 1024,
      maxExpandedNodes: 10000,
    ),
  ),
);
```

- **`SvgDiagnosticMode.tolerant`** *(default)*: compiles supported content and attaches warnings to `scene.diagnostics`.
- **`SvgDiagnosticMode.strict`**: throws `SvgStrictException` if any diagnostic is emitted.
- **Fatal errors** (malformed root XML, DTD/XXE, or exceeded document `SvgLimits` such as `maxSourceBytes`, `maxDepth`, `maxExpandedNodes`, `maxSegments`) throw `SvgParseException`. Embedded `<image>` payload limits (`maxImageBytes`) or malformed embedded `<image>` data URIs drop the image with an error diagnostic in `tolerant` mode (and throw `SvgStrictException` in `strict` mode).

---

## Supported SVG Scope

- **Geometry & structure:** all path commands, `rect` (`rx ≠ ry`), `circle`, `ellipse`, `line`, `polygon`, `polyline`, `transform`, `transform-origin`, `transform-box`, nested `<svg>`, `viewBox`, `preserveAspectRatio`, `<defs>`, `<g>`, `<symbol>`, `<use>`, multi-child `<clipPath>`, `<switch>` (`systemLanguage`), `<title>`/`<desc>`.
- **Paint, effects & media:** fills, strokes, caps/joins/miter, `stroke-dasharray`/`dashoffset` (including zero-length dots and `pathLength`), linear & radial gradients (`gradientTransform`, `objectBoundingBox`, `spreadMethod`), `<mask>` (BT.709 luminance & alpha), Filter DAG (`feGaussianBlur`, `feDropShadow`, `feOffset`, `feFlood`, `feComposite`, `feMerge`, `feColorMatrix`, `feBlend`), `mix-blend-mode`/`isolation`, `<marker>` (`context-fill`/`context-stroke`), `vector-effect="non-scaling-stroke"`, `paint-order`, `<image>` (data URI PNG/JPEG/GIF/BMP via native decoder on `dart:io` or caller/Flutter `VectorImageDecoder` on Web + nested `data:image/svg+xml`), and `<pattern>` (including `patternTransform` and Figma image fills).
- **CSS & runtime styling:** `<style>` cascade (`.class`, `#id`, tag, combinators, attribute selectors, `:first-child`/`:last-child`/`:nth-child`/`:not`, `:root`, `!important`), `var(--token, fallback)`, and a subset of CSS `@keyframes` animation properties and timing controls.
- **Current limitations:** `<text>` / `<tspan>` / `<textPath>`, SMIL animations, `<script>`, and `<foreignObject>` are not supported.

See the full architecture & conformance report in [`doc/fastsvg.md`](https://github.com/definev/fastvector/blob/main/doc/fastsvg.md).

## License

Licensed under the [Apache License 2.0](https://github.com/definev/fastvector/blob/main/LICENSE).
