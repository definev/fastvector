# FastVector Flutter

Flutter `Canvas`, `Picture`, and `ui.Image` adapters plus bundled WebAssembly SIMD kernels for [`fastvector`](https://pub.dev/packages/fastvector).

> **Pre-1.0 notice:** `fastvector_flutter` is currently `0.1.x` while its standalone public API stabilizes after being extracted from [`fastlottie`](https://pub.dev/packages/fastlottie).

![FastVector Flutter bridges](https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastvector-flutter-bridge.svg)

`fastvector_flutter` connects `fastvector` to Flutter in three ways:

1. **Direct GPU drawing (`FlutterVectorCanvas` / `FlutterVectorBackend`)** — Translates `VectorCanvas` commands (paths, gradients, clips, blend modes, and blur layers) directly into Flutter `ui.Canvas` / `ui.PictureRecorder`.
2. **Pixel surface conversion (`FlutterPixelBridge`)** — Uploads premultiplied BGRA8888 `PixelBufferSurface` frames to `ui.Image` (on both native and Flutter Web) and reads `ui.Image` back into a `PixelBufferSurface`.
3. **Bundled Web Wasm SIMD loader (`ensureFastVectorWasmReady`)** — Loads the packaged `fastlottie_simd.wasm` asset on Flutter Web so `SoftwareVectorBackend` gets SIMD acceleration automatically.

---

## Installation

Requires **Dart `^3.11.0`** and **Flutter `>=3.47.0`**.

```sh
flutter pub add fastvector fastvector_flutter
```

---

## 1. Drawing to a Flutter `Canvas` (`FlutterVectorCanvas`)

Use `FlutterVectorCanvas` inside a `CustomPainter`, `RenderObject.paint`, or `ui.PictureRecorder` — or replay a portable `VectorCommandRecorder` recorded in pure Dart:

| Linear gradient | Radial gradient | Clip and multiply | Gaussian blur |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-rounded-gradient.png" width="132" alt="Three overlapping rounded cards" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-bezier-radial.png" width="132" alt="A droplet drawn with cubic curves" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-clip-blend.png" width="132" alt="Sun and hills clipped to a circle" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-blur-layer.png" width="132" alt="Two blurred discs" /> |

```dart
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';

class BadgePainter extends CustomPainter {
  @override
  void paint(Canvas flutterCanvas, Size size) {
    final canvas = FlutterVectorCanvas(flutterCanvas);
    try {
      final fill = VectorPaint()
        ..shader = VectorGradient.linear(
          const Offset2D(0, 0),
          Offset2D(size.width, size.height),
          const [Color32(0xFF1FE0F4), Color32(0xFF0364F7)],
          const [0.0, 1.0],
        );
      canvas.drawRoundedRect(
        Rect2D.fromLTWH(0, 0, size.width, size.height),
        20,
        fill,
      );
    } finally {
      canvas.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant BadgePainter oldDelegate) => false;
}
```

You can also open canvases through the `VectorBackend` interface using `const FlutterVectorBackend().openCanvas(FlutterCanvasSurface(flutterCanvas))`.

---

## 2. Converting CPU Surfaces ↔ `ui.Image` (`FlutterPixelBridge`)

Render animated or static vector frames off-screen with `SoftwareVectorBackend`, then upload them into Flutter `ui.Image` textures:

| CPU `PixelBufferSurface` Output | Upload & Readback Behavior |
| :---: | :--- |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fv-anim-blur-blend.gif" width="144" alt="Animated software rendered frames" /> | **`FlutterPixelBridge.toImage(surface)`** uploads premultiplied BGRA8888 rows via `ImmutableBuffer` + `ImageDescriptor.raw` on native, and `decodeImageFromPixels` on Flutter Web (avoiding browser BMP stride bugs).<br><br>**`FlutterPixelBridge.fromImage(image)`** reads an existing `ui.Image` back into an owned `PixelBufferSurface`. |

```dart
import 'dart:ui' as ui;

import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';

Future<ui.Image> renderBadgeImage() async {
  final backend = SoftwareVectorBackend();
  final surface = PixelBufferSurface(128, 128);
  final canvas = backend.openCanvas(surface);
  try {
    canvas.drawRoundedRect(
      const Rect2D.fromLTWH(16, 16, 96, 96),
      20,
      VectorPaint()..color = const Color32(0xFF3168FF),
    );
    // Caller owns the returned ui.Image and must call image.dispose() when done.
    return await FlutterPixelBridge.toImage(surface);
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}
```

- For streaming callback pipelines (such as raster strip caches), call `FlutterPixelBridge.decodeBgra(bytes, width, height, onImage, rowBytes: stride * 4)`.

---

## 3. Initializing Web Wasm SIMD Kernels

On Flutter Web, call `ensureFastVectorWasmReady()` once during startup before using `SoftwareVectorBackend`. On native platforms, this call is a no-op because native C kernels are already linked via Dart Native Assets hooks.

```dart
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';

Future<void> initVectorEngine() async {
  await ensureFastVectorWasmReady();
  // `isSimdSupported` reports whether native C or Wasm SIMD kernels are active.
  print('SIMD active: $isSimdSupported');
}
```

- Pass `ensureFastVectorWasmReady(enableOnDartWasm: true)` if you explicitly want to opt into the external C-Wasm module when compiled with `dart2wasm` (by default `dart2wasm` keeps inline rasterization in Dart memory to avoid JS linear-memory interop overhead).
- The bundled asset key is exported as `bundledFastVectorWasmAsset` for custom Web Worker hosts.

---

## Related Packages

- [`fastvector`](https://pub.dev/packages/fastvector) — Pure-Dart vector geometry, `VectorCanvas`, and CPU software renderer.
- [`fastlottie`](https://pub.dev/packages/fastlottie) — Flutter Lottie / dotLottie / TGS renderer powered by `fastvector_flutter`.

## License

Licensed under the [Apache License 2.0](https://github.com/definev/fastvector/blob/main/LICENSE).
