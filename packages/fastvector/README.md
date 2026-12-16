# FastVector

Pure-Dart 2D vector geometry and CPU software rasterization with optional native C/FFI and WebAssembly SIMD kernels.

> **Pre-1.0 notice:** `fastvector` is currently `0.1.x` while its standalone public API stabilizes after being extracted from [`fastlottie`](https://pub.dev/packages/fastlottie).

## Highlights

- **Backend-neutral drawing API** — Author vector scenes once against `VectorCanvas` and replay them to either a headless CPU `PixelBufferSurface` or Flutter's GPU `Canvas` (via [`fastvector_flutter`](https://pub.dev/packages/fastvector_flutter)).
- **Complete 2D geometry & compositing** — Cubic Bézier paths (`DartVectorPath`), flattened polylines (`PolyPath`), stroke expansion (caps, joins, miters, dashes), polygon boolean ops (`PathOp2D`), linear & radial gradients, clips, blend modes (`BlendMode2D`), and Gaussian blur layers.
- **Native & Wasm acceleration built in** — Automatically compiles C11 SIMD kernels (NEON / SSE2) on Android, iOS, macOS, Linux, and Windows via Dart Native Assets hooks, with Wasm SIMD support on web and a bit-compatible pure-Dart fallback everywhere.
- **Zero Flutter dependency** — Runs in CLI tools, backend servers, background isolates, and Web Workers.

![FastVector portable canvas pipeline](https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastvector-pipeline.svg)

---

## Installation

Requires **Dart `^3.14.0`**.

```sh
dart pub add fastvector
```

---

## Drawing & Compositing APIs

Every visual below is rendered directly by `SoftwareVectorBackend` into a premultiplied BGRA8888 `PixelBufferSurface`:

| Rounded Rect & Linear Gradient | Cubic Bézier & Radial Gradient | Clip Path & Blend Modes | Gaussian Blur Layer |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-rounded-gradient.png" width="144" alt="Rounded rect with linear gradient and stroke" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bezier-radial.png" width="144" alt="Cubic Bezier path with radial gradient" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-clip-blend.png" width="144" alt="Circular clip path with multiply blend mode" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-blur-layer.png" width="144" alt="Gaussian blur glow layer behind star badge" /> |
| `drawRoundedRect`<br>`VectorGradient.linear`<br>`VectorStyle.stroke` | `DartVectorPath.cubicTo`<br>`VectorGradient.radial`<br>`StrokeCap2D.round` | `clipPath`<br>`BlendMode2D.multiply`<br>`save()` / `restore()` | `saveBlurLayer(bounds, 15, 15)`<br>`drawBezierPath` |

### Quick Start: Software Rendering

Always dispose `SoftwareVectorCanvas`, `PixelBufferSurface`, and `SoftwareVectorBackend` inside `try / finally` so native FFI pixel buffers are released promptly.

```dart
import 'package:fastvector/fastvector.dart';

void main() {
  final backend = SoftwareVectorBackend();
  final surface = PixelBufferSurface(256, 256);
  final canvas = backend.openCanvas(surface);

  try {
    final fill = VectorPaint()
      ..shader = VectorGradient.linear(
        const Offset2D(32, 32),
        const Offset2D(224, 224),
        const [Color32(0xFF1FE0F4), Color32(0xFF1294EC), Color32(0xFF0364F7)],
        const [0.0, 0.52, 1.0],
      );
    canvas.drawRoundedRect(const Rect2D.fromLTWH(36, 42, 184, 172), 36, fill);

    final check = canvas.paths.create()
      ..moveTo(86, 134)
      ..lineTo(116, 164)
      ..lineTo(174, 96);
    canvas.drawBezierPath(
      check,
      VectorPaint()
        ..style = VectorStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap2D.round
        ..strokeJoin = StrokeJoin2D.round
        ..color = const Color32(0xFFFCD514),
    );

    // Premultiplied BGRA8888 pixel bytes (little-endian).
    final bgraBytes = surface.copyBgraBytes();
    print('Rendered ${bgraBytes.length} bytes');
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}
```

### Animated Blur Layers & Blend Modes

Bounded offscreen layers (`saveBlurLayer`, `saveLayer`) reuse scratch buffers across frames, making animated glows and blend-mode compositing fast on CPU:

| Animated Blur + Multiply Blend | Code Pattern |
| :---: | :--- |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-anim-blur-blend.gif" width="156" alt="Animated blur halo and multiply blend orbs" /> | `saveBlurLayer(bounds, 12, 12)` isolates and blurs the background halo; foreground circles compose over it with `BlendMode2D.multiply`. |

```dart
// Bounded Gaussian blur halo
canvas.saveBlurLayer(const Rect2D.fromLTWH(8, 8, 164, 164), 12, 12);
canvas.drawBezierPath(cyanGlow, VectorPaint()..color = const Color32(0xFF1FE0F4));
canvas.drawBezierPath(violetGlow, VectorPaint()..color = const Color32(0xFF8B5CF6));
canvas.restore();

// Foreground shapes composited with BlendMode2D
canvas.drawBezierPath(orb1, VectorPaint()..color = const Color32(0xEE0EA5E9));
canvas.drawBezierPath(
  orb2,
  VectorPaint()
    ..color = const Color32(0xEEF43F5E)
    ..blendMode = BlendMode2D.multiply,
);
```

---

## Polygon Boolean Operations (`PathOp2D`)

Combine arbitrary paths with `canvas.paths.combine(PathOp2D.*, pathA, pathB)` — or call `PolygonBoolean.combine` directly on `PolyPath` with a reusable `PolygonBooleanScratch` for zero-churn per-frame updates:

| Inputs (`A`, `B`) | `PathOp2D.union` | `PathOp2D.intersect` | `PathOp2D.difference` | `PathOp2D.xor` | Live `xor` Motion |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bool-inputs.png" width="112" alt="Boolean inputs rounded rect and circle" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bool-union.png" width="112" alt="PathOp2D.union output" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bool-intersect.png" width="112" alt="PathOp2D.intersect output" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bool-difference.png" width="112" alt="PathOp2D.difference output" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bool-xor.png" width="112" alt="PathOp2D.xor output" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-anim-boolean.gif" width="112" alt="Animated polygon boolean xor" /> |
| Rounded rect + circle | `A ∪ B` | `A ∩ B` | `A \ B` | `A ⊕ B` | Per-frame `combine` |

```dart
final combined = canvas.paths.combine(PathOp2D.xor, rectPath, circlePath);
canvas.drawBezierPath(combined, fillPaint);
```

---

## Portable Display Lists (`VectorCommandRecorder`)

Record a draw sequence once with `VectorCommandRecorder.portable()` and replay it onto any backend (`SoftwareVectorBackend` or `FlutterVectorCanvas`):

```dart
final recorder = VectorCommandRecorder.portable();
recorder.drawRoundedRect(
  const Rect2D.fromLTWH(8, 8, 112, 112),
  20,
  VectorPaint()..color = const Color32(0xFF0364F7),
);

// Replay into CPU surface (or FlutterVectorCanvas on Flutter)
recorder.replay(softwareCanvas);
recorder.dispose();
```

---

## Library Entry Points

| Library | Purpose |
| :--- | :--- |
| `package:fastvector/fastvector.dart` | Core primitives (`Rect2D`, `Offset2D`, `Affine2D`, `Color32`, `VectorPaint`, `VectorGradient`), `VectorCanvas`, `VectorCommandRecorder`, `DartVectorPath`, `PolyPath`, `PolygonBoolean`, `SoftwareVectorBackend`, `PixelBufferSurface`. |
| `package:fastvector/wasm.dart` | Web Wasm kernel bootstrap (`initializeWasmKernels(Uint8List wasmBytes)`). No-op on native platforms. |
| `package:fastvector/kernels.dart` | Low-level conditional FFI/Wasm/pure-Dart coverage, blending, geometry, tile kernels, and telemetry for custom renderers. |

## Native Assets & Web Wasm

- **Native (Android, iOS, macOS, Linux, Windows):** `hook/build.dart` compiles `native/*.c` automatically via Dart Native Assets. Pass `SoftwareVectorBackend(preferNative: false)` to force the pure-Dart rasterizer for testing or parity checks.
- **Web:** Load compiled `fastlottie_simd.wasm` bytes via `initializeWasmKernels(bytes)` from `package:fastvector/wasm.dart`, or use `ensureFastVectorWasmReady()` from [`fastvector_flutter`](https://pub.dev/packages/fastvector_flutter).

## Related Packages & Benchmarks

- [`fastvector_flutter`](https://pub.dev/packages/fastvector_flutter) — Flutter `Canvas`, `Picture`, `ui.Image` adapters, and bundled Wasm SIMD loader.
- [`fastlottie_core`](https://pub.dev/packages/fastlottie_core) — Headless Lottie / dotLottie / TGS engine built on `fastvector`.
- [`fastlottie`](https://pub.dev/packages/fastlottie) — Flutter Lottie / dotLottie / TGS widgets and caches.
- [Performance Benchmarks](https://github.com/definev/fastvector/blob/main/doc/benchmarks.md) · [FastVector CPU Microbenchmarks](https://github.com/definev/fastvector/blob/main/benchmark/fastvector/README.md).

## License

Licensed under the [Apache License 2.0](LICENSE).
