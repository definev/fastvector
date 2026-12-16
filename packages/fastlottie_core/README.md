# FastLottie Core

Pure-Dart Lottie JSON (`.json`), dotLottie v1/v2 (`.lottie`), and Telegram sticker (`.tgs`) decoding, scene compilation, live property styling, software rendering, and frame caching — with zero Flutter dependency.

Use `fastlottie_core` when you need headless Lottie rendering in CLI tools, backend servers, test harnesses, video/thumbnail pipelines, or custom UI engines. For Flutter apps and widgets, use [`fastlottie`](https://pub.dev/packages/fastlottie).

---

## Installation

Requires **Dart `^3.14.0`**.

```sh
dart pub add fastlottie_core
```

---

## Headless Software Rendering (`LottieScene` + `LottieSoftwareSession`)

Compile source bytes once into an immutable `LottieScene`, then evaluate and rasterize any frame with `LottieSoftwareSession` into premultiplied BGRA8888 pixels:

| Animated Output | `t = 0.00` | `t = 0.30` | `t = 0.60` | `t = 0.90` |
| :---: | :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-party.gif" width="124" alt="Animated Noto Emoji party face" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-party-0.png" width="124" alt="Frame at t=0.00" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-party-1.png" width="124" alt="Frame at t=0.30" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-party-2.png" width="124" alt="Frame at t=0.60" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-party-3.png" width="124" alt="Frame at t=0.90" /> |

<sub>Rendered headlessly from Google Animated Noto Emoji (<code>emoji_u1f973.tgs</code>, CC BY 4.0).</sub>

```dart
import 'dart:io';
import 'package:fastlottie_core/fastlottie_core.dart';

void main() {
  final bytes = File('assets/tgs/emoji_u1f973.tgs').readAsBytesSync();
  final scene = LottieScene.fromBytes(bytes);
  final session = LottieSoftwareSession(
    scene,
    pixelWidth: 256,
    pixelHeight: 256,
  );

  try {
    session.renderFrame(scene.start);
    // Premultiplied BGRA8888 pixels (256 * 256 * 4 bytes).
    final bgra = session.copyBgraBytes();
    print('Rendered ${bgra.length} bytes (${scene.width}x${scene.height} @ ${scene.frameRate} fps)');
  } finally {
    session.dispose();
    scene.dispose();
  }
}
```

You can also draw a `LottieScene` directly into any `fastvector` `VectorCanvas` (such as `SoftwareVectorBackend` or `FlutterVectorCanvas`) using `scene.draw(canvas, frame)`.

---

## Supported Modifiers & Formats

`fastlottie_core` compiles standard Lottie `.json`, gzip-compressed `.tgs`, and `.lottie` (dotLottie v1/v2) archives — including animated **Round Corners (`rd`)**, static **Repeaters (`rp`)**, **Trim Paths (`tm`) & animated dashes**, **Merge Paths**, **gradients**, **masks**, **track mattes**, and **precompositions**:

| Animated Round Corners (`rd`) | Repeater (`rp`) | Trim Paths & Dashes (`tm`) | Telegram Sticker (`.tgs`) |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-round-corners.gif" width="140" alt="Animated round corners polystar" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-repeater.gif" width="140" alt="Rotating 12-copy radial repeater" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-trim.gif" width="140" alt="Animated trim paths and dashed stroke" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-rocket.gif" width="140" alt="Animated Noto Emoji rocket TGS" /> |
| Keyframed corner radius | 12× copies · rotation + opacity ramp | Animated start/end/offset + dashes | Gzipped Lottie (Noto Emoji) |

Features outside the supported 2D vector subset (such as image layers, text layers, 3D layers, or dotLottie state machines) fail fast with `UnsupportedLottieException` including the exact JSON path. Opt in to `FastLottieOptions(compliance: FastLottieCompliance.lenient)` to tolerate extra metadata and omit unsupported optional layer effects while inspecting `scene.warnings`.

---

## Live Styling (`FastLottieStyle` & `LottieTarget`)

Override semantic color slots (`sid`), gradients, opacity, stroke widths, and sub-layer transforms — including **keyframed dynamic overrides** (`rgbKeyframes`, `strokeWidthKeyframes`, `opacityKeyframes`, `rotationKeyframes`, `positionXYKeyframes`, `scaleXYKeyframes`) — without re-parsing the source.

Below is a single compiled duotone icon (`doc/assets/icons/compass.json`) with four semantic color slots (`surface`, `fill`, `stroke`, `accent`) and named layers (`Compass`, `Needle`):

| Original | Semantic Color Slots | + Ring Stroke Width | + Needle Transform | Keyframed Live Style |
| :---: | :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-original.png" width="124" alt="Original Indigo compass icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-color.png" width="124" alt="Emerald and Amber slot-styled compass" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-stroke.png" width="124" alt="Purple compass with thick ring stroke" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-transform.png" width="124" alt="Orange compass with rotated scaled needle" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-live.gif" width="124" alt="Keyframed palette and ring stroke animation" /> |
| Default palette | `slot('surface' / 'fill' / 'stroke' / 'accent')` | `path(['Compass', 'Outline', '**']).strokeWidth(10)` | `path(['Needle']).rotateBy(-82)` · `scaleBy(1.16)` | `rgbKeyframes` + `strokeWidthKeyframes` |

```dart
import 'package:fastlottie_core/fastlottie_core.dart';

final base = LottieScene.fromBytes(
  bytes,
  options: const FastLottieOptions(indexProperties: true),
);

final styled = base.withStyle(
  FastLottieStyle(
    themeId: 'dark', // Applied for dotLottie v2 bundles; ignored on JSON/TGS
    values: [
      LottieTarget.slot('surface').rgbKeyframes(const [
        (frame: 0, value: 0xEEF2FF, hold: false),
        (frame: 20, value: 0xFFF1F2, hold: false),
        (frame: 40, value: 0xECFDF5, hold: false),
        (frame: 60, value: 0xEEF2FF, hold: false),
      ]),
      LottieTarget.slot('stroke').rgbKeyframes(const [
        (frame: 0, value: 0x312E81, hold: false),
        (frame: 20, value: 0x9F1239, hold: false),
        (frame: 40, value: 0x065F46, hold: false),
        (frame: 60, value: 0x312E81, hold: false),
      ]),
      LottieTarget.slot('accent').rgbKeyframes(const [
        (frame: 0, value: 0x06B6D4, hold: false),
        (frame: 20, value: 0xF59E0B, hold: false),
        (frame: 40, value: 0x10B981, hold: false),
        (frame: 60, value: 0x06B6D4, hold: false),
      ]),
      LottieTarget.path(['Compass', 'Outline', '**']).strokeWidthKeyframes(const [
        (frame: 0, value: 7.5, hold: false),
        (frame: 30, value: 13.5, hold: false),
        (frame: 60, value: 7.5, hold: false),
      ]),
    ],
  ),
);

// Reset back to the original compiled snapshot.
final restored = styled.withStyle();
```

- **Selectors:** `LottieTarget.slot(id)`, `LottieTarget.path(['Layer', '**', 'Stroke'])`, `LottieTarget.originalRgb(0xRRGGBB)`, or `const LottieTarget.all()`.
- **Discovery:** Inspect `scene.bindings` to list available paths, slot IDs, and constant solid RGB values.
- **Indexing:** Theme and color slot overrides work without indexing; path, original-color, stroke, gradient, opacity, and transform rules require `FastLottieOptions(indexProperties: true)` on the base scene.

---

## Working with dotLottie Bundles (`.lottie`)

Inspect manifest metadata, pick a specific animation, and list compatible v2 themes:

```dart
final manifest = DotLottieManifest.fromBytes(bundleBytes);
print('Animations: ${manifest.animationIds}');
print('Themes: ${manifest.themeIdsFor(manifest.defaultAnimationId)}');

final scene = LottieScene.fromBytes(
  bundleBytes,
  options: const FastLottieOptions(animationId: 'success'),
);
```

---

## Library Entry Points

| Library | Responsibility |
| :--- | :--- |
| `package:fastlottie_core/fastlottie_core.dart` | `LottieScene`, `LottieSoftwareSession`, `FastLottieOptions`, `FastLottieStyle`, `LottieTarget`, `DotLottieManifest`, `decodeLottieBytes`, network & worker types. |
| `package:fastlottie_core/decoding.dart` | Low-level gzip/TGS and dotLottie bundle decoding (`decodeLottieBytes`, `DotLottieManifest`, `FastLottieStyle`, `LottieTarget`). |
| `package:fastlottie_core/cache.dart` | Cropped-frame `FLQ`, `FLR32`, and `LZ4` RAM/disk frame codecs (`BitstreamCache`) with native C acceleration. |
| `package:fastlottie_core/network.dart` | HTTP(S) fetching, request coalescing, cancellation (`FastLottieCancelToken`), and bounded LRU disk caching. |
| `package:fastlottie_core/workers.dart` | Background isolate worker pool and browser worker bridge for off-UI rasterization. |
| `package:fastlottie_core/browser_worker.dart` | Browser Web Worker entrypoint wiring for custom web worker bundles. |
| `package:fastlottie_core/playback.dart` | Shared timeline/frame quantization and playback scheduling helpers. |
| `package:fastlottie_core/diagnostics.dart` | Scene census and profiling utilities. |

## Native Assets

On native platforms, `hook/build.dart` compiles `native/fastlottie_cache.c` and `native/worker_cancel.c` automatically via Dart Native Assets to accelerate `FLQ`/`LZ4` frame compression and cooperative worker cancellation. On Web, pure-Dart fallbacks are used automatically.

## Related Packages & Documentation

- [`fastlottie`](https://pub.dev/packages/fastlottie) — Flutter widgets, `FastLottieComposition`, `FastLottiePlayer`, and shared caches.
- [`fastvector`](https://pub.dev/packages/fastvector) — Underlying 2D vector geometry and software rasterizer.
- [Supported Features](https://github.com/definev/fastvector/blob/main/doc/supported-ops.md) · [Architecture](https://github.com/definev/fastvector/blob/main/doc/architecture.md) · [Performance Benchmarks](https://github.com/definev/fastvector/blob/main/doc/benchmarks.md).

## License

Licensed under the [Apache License 2.0](LICENSE).
