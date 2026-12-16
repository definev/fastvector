<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/logo.svg" alt="FastLottie logo" width="120" />
</p>

<h1 align="center">FastLottie</h1>

<p align="center">
  <strong>High-performance 2D Lottie (<code>.json</code>), dotLottie (<code>.lottie</code>), and Telegram sticker (<code>.tgs</code>) renderer for Flutter</strong>
</p>

<p align="center">
  Compile-once UTF-8 parser · Off-UI C/Wasm software rasterization · Live theming &amp; styling · Zero PlatformView overhead
</p>

---

## Why FastLottie?

- **Compile once, off the UI thread** — Parses `.json`, `.tgs`, and `.lottie` bundles from UTF-8 bytes into an immutable columnar `TypedData` scene graph with `Float32x4` SIMD interpolation. Multiple widgets share one `FastLottieComposition` without re-parsing.
- **Off-UI C / Wasm raster pipeline** — Persistent background isolates (with NEON/SSE2 native C kernels via Dart Native Assets) and Web Workers rasterize frames into double-buffered **Mini-Strips**. The Flutter UI thread only draws a cached texture (`canvas.drawImageRect`).
- **Automatic deduplication & bounded memory** — Identical animations share raster buffers and GPU textures automatically, backed by LZ4/FLQ compressed RAM caching, optional `.flcache` disk storage, and 64-bit content-fingerprint GPU upload deduplication.
- **Live styling without recompiling** — Switch dotLottie v2 themes or override colors, gradients, stroke widths, opacity, and transforms at runtime while keeping playback state intact.
- **Zero PlatformView tax** — Renders directly inside Flutter's own compositing tree (`LeafRenderObjectWidget`) at 90–120 Hz, with shared vsync tickers and automatic reduced-motion support.
- **Fail-fast diagnostics** — Unsupported features throw `UnsupportedLottieException` with the exact JSON path instead of silently misrendering (with opt-in `FastLottieCompliance.lenient`).

> Looking for head-to-head numbers vs `ThorVG`, `rlottie`, `tlottie`, `dotlottie-android`, `lottie-android`, and `lottie-ios`? See **[Performance Benchmarks](https://github.com/definev/fastvector/blob/main/doc/benchmarks.md)**.

| Rocket (`emoji_u1f680.tgs`) | Fire (`emoji_u1f525.tgs`) | Rainbow (`emoji_u1f308.tgs`) | Party (`emoji_u1f973.tgs`) |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-rocket.gif" width="136" alt="Animated Noto Emoji Rocket" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-fire.gif" width="136" alt="Animated Noto Emoji Fire" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-rainbow.gif" width="136" alt="Animated Noto Emoji Rainbow" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-noto-party.gif" width="136" alt="Animated Noto Emoji Party" /> |
| Gradients · masks · flame morph | Path morphing · layered shapes | Trim paths · curved strokes | Precomps · confetti · morphing |

<sub>Rendered by FastLottie from Google Animated Noto Emoji (CC BY 4.0).</sub>

---

## Installation

Requires **Dart `^3.14.0`** and **Flutter `>=3.50.0`**.

```sh
flutter pub add fastlottie
```

Declare your `.json`, `.tgs`, or `.lottie` assets in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/tgs/emoji_u1f680.tgs
    - assets/ui/settings.json
    - assets/bundle.lottie
```

---

## Quick Start & Sources

Render in one line — `FastLottie.asset` loads and compiles off the UI isolate on native platforms, autoplays in a loop, and uses the shared off-UI raster pipeline by default:

```dart
import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';

class RocketSticker extends StatelessWidget {
  const RocketSticker({super.key});

  @override
  Widget build(BuildContext context) {
    return FastLottie.asset(
      'assets/tgs/emoji_u1f680.tgs',
      width: 128,
      height: 128,
    );
  }
}
```

### Assets, Bytes, Network & dotLottie Bundles

All source widgets share playback and layout parameters plus `placeholderBuilder` and `errorBuilder`:

```dart
// 1. Flutter asset (.json, .tgs, or .lottie)
FastLottie.asset(
  'assets/tgs/emoji_u1f525.tgs',
  width: 128,
  height: 128,
  placeholderBuilder: (context) => const SizedBox.shrink(),
  errorBuilder: (context, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Failed to load — tap to retry'),
  ),
);

// 2. Selecting an animation inside a dotLottie v1/v2 bundle
// (Use DotLottieManifest.fromBytes(bytes).animationIds to list IDs)
FastLottie.asset(
  'assets/status.lottie',
  options: const FastLottieOptions(animationId: 'success'),
);

// 3. In-memory bytes (reused across rebuilds with equal payloads)
FastLottie.bytes(stickerBytes, width: 128, height: 128);

// 4. HTTP(S) network source (coalesces concurrent fetches & cancels on dispose)
FastLottie.network(
  Uri.parse('https://example.com/emoji_u1f680.tgs'),
  width: 128,
  height: 128,
  sourceCacheDirectory: rawCacheDir.path, // Optional bounded LRU raw download cache on native
);
```

---

## Live Styling & Theming (`FastLottieStyle`)

Recolor animated UI icons, switch dotLottie v2 themes, or animate colors, stroke widths, opacity, and transforms at runtime **without reloading the source or restarting playback**.

### Styled Animated UI Icons (`example/assets/ui/`)

| `heart.json` | `notification.json` | `settings.json` | `bookmark.json` |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-heart.gif" width="128" alt="Animated coral heart icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-bell.gif" width="128" alt="Animated amber notification icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-settings.gif" width="128" alt="Animated blue settings icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-bookmark.gif" width="128" alt="Animated emerald bookmark icon" /> |
| `rgb(0xF43F5E)` | `rgb(0xF59E0B)` | `rgb(0x0364F7)` | `rgb(0x10B981)` |

### Progressive & Keyframed Overrides (`settings.json`)

| Original | Color Override | + Stroke Width | + Transform | Keyframed Style |
| :---: | :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-original.png" width="120" alt="Original settings icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-color.png" width="120" alt="Blue settings icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-stroke.png" width="120" alt="Purple bold stroke settings icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-transform.png" width="120" alt="Orange rotated settings icon" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-style-live.gif" width="120" alt="Keyframed color and strokeWidth animation" /> |
| Default source | `rgb(0x0364F7)` | `strokeWidth(2.6)` | `rotateBy(24)` · `scaleBy(1.08)` | `rgbKeyframes` + `strokeWidthKeyframes` |

<sub>Icons from <code>useAnimations</code> (MIT License, bundled in <code>example/assets/ui/</code>).</sub>

```dart
// Pass a style directly to any source widget:
FastLottie.asset(
  'assets/ui/settings.json',
  width: 64,
  height: 64,
  style: FastLottieStyle(
    values: [
      LottieTarget.originalRgb(0x000000).rgb(0x7C3AED),
      const LottieTarget.all().strokeWidth(2.6),
    ],
  ),
);

// Or derive independent styled variants from one compiled composition:
final base = await FastLottieComposition.loadAsset(
  'assets/ui/settings.json',
  options: const FastLottieOptions(indexProperties: true),
);
final accent = base.withStyle(
  FastLottieStyle(
    values: [
      LottieTarget.originalRgb(0x000000).rgb(0x0364F7),
      const LottieTarget.all().rotateBy(24),
    ],
  ),
);
```

> **Flutter `Color` helper:** The `FlutterLottieTarget` extension lets you pass Flutter `Color` instances directly (e.g. `LottieTarget.slot('accent').color(Theme.of(context).colorScheme.primary)`).

---

## Choosing a Render Mode (`FastLottieRenderMode`)

![FastLottie render modes](https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastlottie-render-modes.svg)

| Mode | How it renders | Best suited for |
| :--- | :--- | :--- |
| **`FastLottieRenderMode.raster()`** *(default)* | Off-UI isolate / Web Worker rasterizes into double-buffered Mini-Strips + FLQ/LZ4 RAM cache; UI thread draws a cached `ui.Image`. | Sticker pickers, feeds, repeated icons, 90–120 Hz smooth scrolling with zero UI jank. |
| **`FastLottieRenderMode.poster()`** | Renders and shares a single static cached frame texture. | Dense thumbnail grids, static previews, minimal memory & reduced-motion fallbacks. |
| **`FastLottieRenderMode.vector()`** | Evaluates and draws paths directly to `FlutterVectorCanvas` (Impeller/Skia) with an optional `FastLottiePictureCache`. | Hero animations, pinch-to-zoom, arbitrary dynamic scaling, or subframe scrubbing (`useFrameRate: false`). |

```dart
// Custom shared raster cache (dispose when owner is disposed)
final thumbnails = FastLottieRasterCache(
  maximumBytes: 32 * 1024 * 1024,
  resolutionScale: 0.5,
  maximumFrameRate: 30,
  diskCacheDirectory: cacheDir.path, // Optional persistent .flcache directory
);

FastLottie(
  composition: composition,
  width: 64,
  height: 64,
  mode: FastLottieRenderMode.raster(cache: thumbnails),
);

// Direct vector mode with shared ui.Picture cache
final pictureCache = FastLottiePictureCache();
FastLottie(
  composition: composition,
  width: 240,
  height: 240,
  mode: FastLottieRenderMode.vector(pictureCache: pictureCache),
);
```

Set `FastLottieRasterCache.defaultDiskDirectory = cacheDirectory.path;` once at startup to enable persistent `.flcache` disk caching for the default raster pipeline.

---

## Playback Control, Shared Compositions & Visibility

### Imperative Playback (`controller`)

`FastLottie` autoplays and loops by default (`animate: true`, `repeat: true`) and pauses at frame 0 when reduced motion is enabled (`MediaQuery.disableAnimationsOf(context)`). Pass any Flutter `Animation<double>` (such as an `AnimationController`) to drive progress yourself:

```dart
FastLottie(
  composition: composition,
  controller: animationController,
  width: 160,
  height: 160,
);
```

### Sharing One `FastLottieComposition`

Compile once outside `build()` and reuse across many widgets — zero re-parsing and shared cached frames:

```dart
final composition = await FastLottieComposition.loadAsset('assets/tgs/emoji_u1f680.tgs');

Row(
  children: [
    FastLottie(composition: composition, width: 96, height: 96),
    FastLottie(composition: composition, width: 96, height: 96),
    FastLottie(composition: composition, width: 96, height: 96),
  ],
);
```

### Pausing Off-Screen Subtrees (`FastLottiePlaybackScope`)

```dart
FastLottiePlaybackScope(
  playback: isVisible
      ? FastLottiePlayback.active
      : isNearViewport
          ? FastLottiePlayback.prewarm // Displays frame-0 poster, pauses ticker
          : FastLottiePlayback.hidden, // Keeps layout size, releases cache lease
  child: FastLottie(composition: composition, width: 128, height: 128),
);
```

### Direct `Canvas` Drawing & Full-Loop Prewarm (`FastLottiePlayer`)

```dart
final player = FastLottiePlayer(composition);

// Option A: Draw directly inside a CustomPainter
player.draw(canvas, rect, progress, devicePixelRatio: dpr);

// Option B: Pre-render every frame of a short loop upfront, then display with FastLottieView
await player.prepareRaster(width: 128, height: 128, devicePixelRatio: dpr);
// FastLottieView(player: player, progress: controller, width: 128, height: 128)

player.dispose();
```

---

## Shape Modifiers, Diagnostics & Web Support

| Round Corners (`rd`) | Repeater (`rp`) | Trim Paths & Dashes (`tm`) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-round-corners.gif" width="136" alt="Animated round corners" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-repeater.gif" width="136" alt="Animated radial repeater" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-trim.gif" width="136" alt="Animated trim paths" /> |

- **Supported subset:** Shape, null, solid, and precomp layers (stretch & time remapping), 17 blend modes, alpha/luma mattes, masks, cubic Bézier morphing, animated Round Corners, static Repeaters, Trim Paths, Merge Paths, linear/radial gradients, animated dashes, Inner Shadow, and compiled property/path expressions.
- **Error handling & lenient mode:** Out-of-scope features (text, image layers, 3D layers, dotLottie state machines) throw `UnsupportedLottieException` with `e.jsonPath`. Pass `FastLottieOptions(compliance: FastLottieCompliance.lenient)` to tolerate extra metadata and omit unsupported optional layer effects while inspecting `composition.warnings`.
- **Flutter Web:** `FastLottieRasterCache` automatically launches dedicated Web Workers with bundled `fastlottie_worker.js` and `fastlottie_simd.wasm` (from `fastvector_flutter`), with automatic cross-origin Blob shim fallback. Call `await ensureSimdReady();` only if you need main-thread software SIMD in JS builds. For long-lived CDN caching, build with `flutter build web --web-content-hash`.

---

## Guides & Documentation

- [User Guide](https://github.com/definev/fastvector/blob/main/packages/fastlottie/doc/user-guide.md) — Loading patterns, scroll/visibility tuning, error handling, and Web Worker setup.
- [Choosing a Rendering Mode](https://github.com/definev/fastvector/blob/main/packages/fastlottie/doc/choosing-a-mode.md) — Deep dive into `.raster()`, `.poster()`, `.vector()`, and `prepareRaster`.
- [Supported Features & Designer Checklist](https://github.com/definev/fastvector/blob/main/packages/fastlottie/doc/supported-features.md) — Supported 2D subset and `UnsupportedLottieException` guide.
- [Migrating from `package:lottie`](https://github.com/definev/fastvector/blob/main/packages/fastlottie/doc/migrating-from-lottie.md) — API mapping and behavioral differences.
- [Performance Benchmarks](https://github.com/definev/fastvector/blob/main/doc/benchmarks.md) — Head-to-head software renderer & Flutter release benchmarks.

## Related Packages

- [`fastlottie_core`](https://pub.dev/packages/fastlottie_core) — Headless pure-Dart Lottie / dotLottie / TGS engine.
- [`fastvector`](https://pub.dev/packages/fastvector) — Underlying 2D vector geometry and CPU rasterizer.
- [`fastvector_flutter`](https://pub.dev/packages/fastvector_flutter) — Flutter `Canvas`, `ui.Image`, and Web Wasm bridge.

## License

Licensed under the [Apache License 2.0](LICENSE).
