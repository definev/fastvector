<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/logo.svg" alt="FastLottie logo" width="120" />
</p>

<h1 align="center">FastLottie</h1>

<p align="center">
  Play Lottie JSON, dotLottie files and Telegram stickers in Flutter.
</p>

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/example/assets/tgs/emoji_u1f41f.tgs"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-fish.gif" width="120" alt="Blue fish" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/example/assets/tgs/emoji_u1f419.tgs"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-octopus.gif" width="120" alt="Red octopus" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/example/assets/tgs/emoji_u1f421.tgs"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-blowfish.gif" width="120" alt="Pufferfish" /></a>
</p>

<p align="center">
  <sub>Rendered with FastLottie from <a href="https://github.com/definev/fastvector/blob/main/example/assets/ATTRIBUTION.md">Google Animated Noto Emoji</a> (CC BY 4.0). Select a sticker to see its .tgs file.</sub>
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
    - assets/icons/compass.json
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

## Animated icons

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/heart.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-heart.gif" width="102" alt="Pulsing heart" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/bell.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-bell.gif" width="102" alt="Swinging brass bell" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/spark.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-spark.gif" width="102" alt="Lightning bolt" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/compass.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-ui-compass.gif" width="102" alt="Pocket compass" /></a>
</p>

Select an icon to open its Lottie JSON. Copy the compass into `assets/icons/` to try the styles below.

### Styling a compass

These three animations use the same [compass.json](https://github.com/definev/fastvector/blob/main/doc/assets/icons/compass.json).
From left to right, the compass switches from day to night, then turns the needle 82° counterclockwise and thickens the rim.

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/compass.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-compass-day.gif" width="112" alt="Day palette with a cream dial" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/compass.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-compass-night.gif" width="112" alt="Night palette with a navy dial" /></a>
  <a href="https://github.com/definev/fastvector/blob/main/doc/assets/icons/compass.json"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-compass-bearing.gif" width="112" alt="Night palette with a wider rim and a rotated needle" /></a>
</p>

The icon defines four color slots. Change three for night mode and keep the red tip visible in both palettes.

```dart
FastLottieStyle compassStyle({required bool night}) => FastLottieStyle(
  values: [
    LottieTarget.slot('surface').rgb(night ? 0x182B38 : 0xF5F1E6),
    LottieTarget.slot('fill').rgb(night ? 0x243F50 : 0xFFFCF4),
    LottieTarget.slot('stroke').rgb(night ? 0xBFE7DE : 0x234858),
    LottieTarget.slot('accent').rgb(0xF65A42),
  ],
);

FastLottie.asset(
  'assets/icons/compass.json',
  width: 96,
  height: 96,
  style: compassStyle(night: true),
);
```

For the third compass, enable property indexing when loading the asset. This lets you target the rim and needle by name.

```dart
final base = await FastLottieComposition.loadAsset(
  'assets/icons/compass.json',
  options: const FastLottieOptions(indexProperties: true),
);
final emphasized = base.withStyle(
  FastLottieStyle(
    values: [
      ...compassStyle(night: true).values,
      LottieTarget.path(['Compass', 'Outline', '**']).strokeWidth(10),
      LottieTarget.path(['Needle']).rotateBy(-82),
      LottieTarget.path(['Needle']).scaleBy(1.16),
    ],
  ),
);
```

> **Flutter `Color` helper:** The `FlutterLottieTarget` extension lets you pass Flutter `Color` instances directly (e.g. `LottieTarget.slot('accent').color(Theme.of(context).colorScheme.primary)`).

---

## Choosing a Render Mode (`FastLottieRenderMode`)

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

| [Round corners (`rd`)](https://github.com/definev/fastvector/blob/main/doc/assets/operators/round-corners.json) | [Repeater (`rp`)](https://github.com/definev/fastvector/blob/main/doc/assets/operators/repeater.json) | [Trim paths (`tm`)](https://github.com/definev/fastvector/blob/main/doc/assets/operators/trim.json) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-round-corners.gif" width="124" alt="Corner radius from 0 to 48 px" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-repeater.gif" width="124" alt="Rotating group of 12 static copies" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-trim.gif" width="124" alt="Arc from 22% to 88% of a circle" /> |

The square changes its corner radius. The wheel rotates as one layer with 12 fixed copies. The arc animates the end of a path from 22% to 88%. Select a heading to inspect the JSON.

- **Supported subset:** Shape, null, solid, image (`ty: 2` embedded data URIs & dotLottie ZIP assets), and precomp layers (stretch & time remapping), Auto-Orient (`ao: 1`), 17 blend modes, alpha/luma mattes (including arbitrary `tp` matte targets), masks, cubic Bézier morphing, animated Round Corners, animated Repeaters (with fractional offsets), Offset Path (`op`), Trim Paths, Merge Paths, linear/radial gradients, animated dashes, Gaussian Blur (`ef.ty: 29`), Drop Shadow (`ef.ty: 25` & `sy.ty: 1`), Inner Shadow, timeline markers (`LottieMarker`), and compiled property/path expressions.
- **Error handling & lenient mode:** Out-of-scope features (text layers, 3D layers, unbundled external image paths, dotLottie state machines) throw `UnsupportedLottieException` with `e.jsonPath`. Pass `FastLottieOptions(compliance: FastLottieCompliance.lenient)` to tolerate extra metadata and omit unsupported optional layer effects while inspecting `composition.warnings`.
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

Licensed under the [Apache License 2.0](https://github.com/definev/fastvector/blob/main/LICENSE).
