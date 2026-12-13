<p align="center">
  <img src="doc/logo.svg" alt="FastLottie logo" width="148" />
</p>

<h1 align="center">FastLottie</h1>

<p align="center">
  <strong>Faster than native — the Lottie renderer Flutter deserves</strong>
</p>

<p align="center">
  A high-performance 2D Lottie (<code>.json</code>), dotLottie (<code>.lottie</code>) and Telegram sticker (<code>.tgs</code>) renderer for Flutter — powered by a compile-once UTF-8 byte parser, off-UI C/Wasm software rasterization, LZ4 strip caching, and zero PlatformView overhead.
</p>

<p align="center">
  <a href="#quick-start">Quick Start</a> ·
  <a href="#performance-at-a-glance">Benchmarks</a> ·
  <a href="#usage-guide">Usage Guide</a> ·
  <a href="doc/supported-ops.md">Supported Features</a> ·
  <a href="doc/architecture.md">Architecture</a>
</p>

---

## Why FastLottie?

Most Lottie players re-evaluate vector trees on the UI thread or wrap native views with heavy PlatformView overhead. **FastLottie** takes a different approach:

- **Compile once, off the UI thread** — Parses `.json`, `.tgs` and the selected animation in `.lottie` from UTF-8 bytes into an immutable columnar `TypedData` scene graph with `Float32x4` SIMD interpolation. Multiple widgets share one compiled composition without re-parsing.
- **Off-UI C / Wasm raster pipeline** — Persistent background isolates (with C/NEON/SSE2 kernels via Dart Native Assets) and Web Workers (with bundled C Wasm kernels) rasterize frames into double-buffered **Mini-Strips**. The Flutter UI thread only draws a cached texture (`canvas.drawImageRect`).
- **Automatic deduplication & bounded memory** — Identical animations share raster buffers and GPU textures automatically. Frames are compressed with LZ4 in bounded RAM and optional `.flcache` disk storage, and duplicate GPU uploads are skipped using a 64-bit content fingerprint with zero host pixel RAM.
- **Zero PlatformView tax** — Renders directly into Flutter's own compositing pipeline at 90–120 Hz. No `AndroidView`, no `UiKitView`, no extra native setup.
- **Coalesced playback & accessibility** — Repeating `FastLottie` widgets share a single vsync `Ticker`, skip redundant repaints on high-refresh displays, and respect system reduced-motion settings automatically.
- **Fail-fast diagnostics** — Features outside the supported 2D subset throw `UnsupportedLottieException` with the exact JSON path instead of silently misrendering.

### Performance at a Glance

#### Software Renderer Head-to-Head (**FastLottie 2.0.0**, Apple M5, 16 fixtures)

Standardized single-threaded uncached benchmark across 16 fixtures (6 core JSON + 10 Telegram TGS, 24 frames each, 3 warmup + 15 timed rounds) with **100% 4-way visual parity** (35.0–80.1 dB PSNR). Geometric mean median frame time in **µs/frame** (lower is faster; see [full benchmark report](benchmark/results/report.md)):

| Resolution | FastLottie 1T Uncached (FFI) | FastLottie 1T Pure Dart | FastLottie 1T Retained *(opt-in)* | `tlottie` (Rust 1T) | `ThorVG 1.2` (C++ 1T) | `rlottie` (TG C++ 1T) | Uncached FFI vs ThorVG / rlottie / tlottie |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| **128×128** | **78.8 µs** | 116.8 µs | 22.5 µs | 37.5 µs | 89.4 µs | 129.0 µs | **1.13×** / **1.64×** / 0.48× |
| **256×256** | **131.4 µs** | 205.2 µs | 51.2 µs | 99.6 µs | 150.7 µs | 208.3 µs | **1.15×** / **1.58×** / 0.76× |
| **512×512** | **250.5 µs** | 390.2 µs | 177.4 µs | 249.8 µs | 293.6 µs | 399.8 µs | **1.17×** / **1.60×** / **1.00×** *(1.03× on TGS)* |

- **Pure Dart (no FFI/C)** alone outperforms C++ `rlottie (TG)` across all three resolutions (`116.8` vs `129.0 µs` at `128×128`, `205.2` vs `208.3 µs` at `256×256`, `390.2` vs `399.8 µs` at `512×512`).
- **Opt-in loop coverage cache (`retainLoopCoverage: true`)** reaches `22.5` / `51.2` / `177.4 µs` — outperforming even 4-thread `ThorVG 4T Smart` (`72.6` / `113.9` / `217.0 µs`) and `tlottie (Rust)` across every resolution.
- **UTF-8 parse & compile (Apple M5, 2.0.0):** **18.0 µs – 5.54 ms** total (`9.0 µs – 1.90 ms` compile-only) across the 16-fixture suite.

#### Flutter App-Level Head-to-Head *(Release Builds)*

End-to-end Flutter frame timings and memory measured on release builds (mobile & Flutter host measurements from 1.1.0 harness; Apple M5 parse/compile updated for 2.0.0):

| Workload | FastLottie (Flutter) | Native / Alternative Baseline | Result |
| :--- | :--- | :--- | :--- |
| **16 unique stickers @ 90 Hz** *(Pixel 7a, 11.11 ms budget)* | **1.19 ms** med · 2.01 ms p95 · **0.0% jank** *(prewarm)* · **257.7 MiB** PSS<br>`1.27 ms` med · `2.21 ms` p95 *(pipeline)* | `dotlottie-android 0.18.0` (C++): 12.5 ms med (`10.9 ms` `ui+rt`), 61.7% jank<br>`lottie-android 6.7.1` (Kotlin HW): 25.5 ms med (`12.0 ms` `ui+rt`), 100% jank, 378.9 MiB PSS<br>`lottie_native` (PlatformView): 521.9 MiB PSS | **10.5×–21.4× faster frames**, lighter than pure Kotlin (incl. Flutter engine) |
| **24× shared sticker @ 120 Hz** *(Apple M5)* | **221.4 MiB** RAM · **14.0% CPU** · **0.0% jank** *(prewarm)*<br>**0.39 ms** med · 0.84 ms p95 *(pipeline)* | `lottie-ios 4.6.1` (Swift `.automatic` fallback): 3.45 GiB RAM (`3,531 MiB`), 70.2% CPU, 57.5% jank | **15.9× less RAM**, **5× lower CPU** |
| **24× shared sticker cold load** *(Pixel 7a)* | **82.4 ms** *(24× grid)* · **31.9 ms** *(single)* | `dotlottie-android 0.18.0` (C++): 677.8 ms *(24× grid)* · 112.6 ms *(single)* | **8.2× faster 24× load** *(3.5× single)* |
| **UTF-8 parse & compile** *(ARM64 release)* | **42 µs – 12.0 ms** *(Pixel 7a)*<br>**18 µs – 5.54 ms** *(Apple M5, 2.0.0)* | `lottie-android 6.7.1` (Kotlin): 320 µs – 39.2 ms *(925 µs icon)*<br>`lottie-ios 4.6.1` (Swift): 94.1 µs – 31.5 ms | **2.0×–22.0× faster** vs Kotlin<br>**3.8×–9.2× faster** vs Swift *(1.1.0 suite)* |

---

## Quick Start

### 1. Add the dependency

```sh
flutter pub add fastlottie
```

Or add it directly to your `pubspec.yaml`:

```yaml
dependencies:
  fastlottie: ^2.0.0
```

### 2. Declare your animation assets

Declare Lottie JSON, Telegram stickers or dotLottie v1/v2 bundles as assets.

```yaml
flutter:
  assets:
    - assets/sticker.tgs
    - assets/animation.json
    - assets/status.lottie
```

### 3. Render in one line

```dart
import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';

class StickerExample extends StatelessWidget {
  const StickerExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FastLottie.asset(
      'assets/sticker.tgs',
      width: 128,
      height: 128,
    );
  }
}
```

That's all you need. `FastLottie.asset` loads and compiles the file off the UI isolate on native platforms, autoplays in a loop, and uses the shared off-UI raster pipeline by default.

---

## Usage Guide

### 1. Loading from Assets, Bytes, or Network

Use the built-in loading widgets for single animations. All three share the same playback and layout parameters, plus `placeholderBuilder` and `errorBuilder`:

```dart
// From a Flutter asset (uses DefaultAssetBundle unless `bundle` is provided)
FastLottie.asset(
  'assets/animation.json',
  width: 160,
  height: 160,
  placeholderBuilder: (context) => const SizedBox.shrink(),
  errorBuilder: (context, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Failed to load — tap to retry'),
  ),
);

// Omit animationId to use the manifest default.
FastLottie.asset(
  'assets/status.lottie',
  options: const FastLottieOptions(animationId: 'success'),
);

// From in-memory JSON, TGS or dotLottie bytes
FastLottie.bytes(
  stickerBytes,
  width: 128,
  height: 128,
);

// From an HTTP(S) URL (coalesces concurrent fetches and cancels on dispose or URI change)
FastLottie.network(
  Uri.parse('https://example.com/sticker.tgs'),
  width: 128,
  height: 128,
  sourceCacheDirectory: rawCacheDir.path, // Optional bounded LRU raw download cache on native (64 MiB default)
  placeholderBuilder: (context) => const SizedBox.shrink(),
  errorBuilder: (context, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Retry'),
  ),
);
```

> **Note on network loading:** Direct HTTP(S) fetching works out of the box on both native platforms (`dart:io`, with bounded `.flbin` LRU caching via `FastLottieComposition.defaultMaximumNetworkDiskBytes`) and Flutter Web (browser `fetch` + `AbortController`, subject to CORS). Concurrent loads for the same resource are coalesced automatically, and stale results arriving after disposal or source changes are ignored. Pass a custom `loader` (`FastLottieNetworkByteLoader`) whenever you need custom auth or HTTP middleware.

For dotLottie bundles, `DotLottieManifest.fromBytes(bytes).animationIds` lists
the available animations. Use `themeIdsFor(animationId)` on the manifest to list
compatible v2 themes. Set `FastLottieOptions(themeId: 'dark')` to select a theme
or pass `colors: const {'accent': Color(0xff3168ff)}` to a source widget to
override a solid fill or stroke with that slot ID. See the [color guide](doc/user-guide.md#color-slots-and-dotlottie-v2-themes)
and [supported features](doc/supported-features.md). Image layers, fonts and
state machine playback remain unsupported.

### 2. Controlling Playback

`FastLottie` autoplays and loops by default (`animate: true`, `repeat: true`), and pauses automatically at frame 0 when the user enables reduced motion (`MediaQuery.disableAnimationsOf(context)`).

- Play once: `repeat: false`
- Display static frame 0: `animate: false`
- Control layout: `fit: BoxFit.contain`, `alignment: Alignment.center`
- Drive progress yourself: pass any `Animation<double>` (such as an `AnimationController`) to `controller`:

```dart
class ControlledSticker extends StatefulWidget {
  const ControlledSticker({super.key, required this.composition});

  final FastLottieComposition composition;

  @override
  State<ControlledSticker> createState() => _ControlledStickerState();
}

class _ControlledStickerState extends State<ControlledSticker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.composition.duration,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _controller.forward(from: 0),
      child: FastLottie(
        composition: widget.composition,
        controller: _controller,
        width: 160,
        height: 160,
      ),
    );
  }
}
```

### 3. Sharing One Composition Across Multiple Widgets

When the same animation appears multiple times on screen (chat reactions, sticker packs, repeated icons), compile it **once** outside `build()` and pass the shared `FastLottieComposition` to each widget:

```dart
// Load and compile once (runs off the UI isolate on native platforms)
final composition = await FastLottieComposition.loadAsset('assets/sticker.tgs');
// Or from bytes / network:
// final composition = await FastLottieComposition.fromBytesAsync(bytes);
// final composition = await FastLottieComposition.loadNetwork(uri);

// Reuse freely across as many widgets as you want — zero re-parsing, shared raster cache
Row(
  children: [
    FastLottie(composition: composition, width: 96, height: 96),
    FastLottie(composition: composition, width: 96, height: 96),
    FastLottie(composition: composition, width: 96, height: 96),
  ],
);
```

### 4. Tuning the Shared Raster Cache (Grids, Thumbnails & Disk Cache)

By default, widgets share an internal double-buffered raster cache (`32 MiB` GPU budget, adaptive strip sizing, progressive first-frame startup, and 64-bit fingerprint upload deduplication).

To enable persistent `.flcache` disk caching for the default pipeline, set the directory once at startup:

```dart
FastLottieRasterCache.defaultDiskDirectory = cacheDirectory.path;
```

To customize the memory budget, resolution, frame rate, or strip size for a specific section of your app (such as a dense thumbnail picker), create your own `FastLottieRasterCache` in the owning state and **dispose it** when no longer used:

```dart
// Create once in the owner and call `thumbnails.dispose()` in `dispose()`.
final thumbnails = FastLottieRasterCache(
  maximumBytes: 32 * 1024 * 1024,    // GPU texture budget (default: 32 MiB)
  resolutionScale: 0.5,               // Half width & height (1/4 pixels)
  maximumFrameRate: 30,               // Cap sample rate without slowing playback
  framesPerStrip: null,               // null = adaptive, 1 = single frame, 4 = 4-frame strips
  diskCacheDirectory: cacheDir.path,  // Optional persistent .flcache directory
);

FastLottie(
  composition: composition,
  width: 64,
  height: 64,
  // Use `FastLottieRenderMode.poster(cache: thumbnails)` to show only frame 0
  // on the same cache key.
  mode: FastLottieRenderMode.raster(cache: thumbnails),
);
```

### 5. Pausing Off-Screen Animations (`FastLottiePlaybackScope`)

In scrollable feeds, tabs, or sticker pickers, wrap items in `FastLottiePlaybackScope` to control playback without per-tick `RenderBox` layout polling:

```dart
FastLottiePlaybackScope(
  playback: isVisible
      ? FastLottiePlayback.active
      : isNearViewport
          ? FastLottiePlayback.prewarm // Paints a frame-0 poster, pauses ticker
          : FastLottiePlayback.hidden, // Keeps layout size, releases cache lease
  child: FastLottie(
    composition: composition,
    width: 128,
    height: 128,
  ),
);
```

### 6. Choosing a Rendering Mode (Raster vs. Vector vs. Direct Canvas)

Choose a widget renderer with `mode`, or use a caller-owned player for `Canvas` drawing and upfront raster preparation.

| Mode | How to Enable | Best For |
| :--- | :--- | :--- |
| **Shared Raster Pipeline** *(Default)* | `FastLottieRenderMode.raster()` | Chat feeds, sticker grids, and multiple simultaneous animations with bounded VRAM. |
| **Poster** | `FastLottieRenderMode.poster()` | Holds the first source frame for thumbnails and previews. |
| **Vector Playback** | `FastLottieRenderMode.vector()` | Crisp scaling or subframe scrubbing (`useFrameRate: false`). |
| **Full-Loop Prewarm / Direct Canvas** | `FastLottiePlayer` + `prepareRaster(...)` or `player.draw(...)` | Short loops needing minimal draw overhead, or custom `CustomPainter` integration. |

**Vector mode with shared picture cache:**

```dart
// Reuse recorded ui.Picture display lists across scroll lifecycles (dispose when done).
final pictureCache = FastLottiePictureCache();

FastLottie(
  composition: composition,
  width: 240,
  height: 240,
  mode: FastLottieRenderMode.vector(pictureCache: pictureCache),
);
```

**Direct `Canvas` drawing & full-loop raster prewarming:**

```dart
final player = FastLottiePlayer(composition);

// Option A: Draw directly inside a CustomPainter
player.draw(canvas, rect, progress, devicePixelRatio: dpr);

// Option B: Pre-render every frame of a short loop upfront, then display with FastLottieView
await player.prepareRaster(
  width: 128,
  height: 128,
  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
);
// Display: FastLottieView(player: player, progress: controller, width: 128, height: 128)

// Always dispose caller-owned players when finished
player.dispose();
```

### 7. Flutter Web Support

On Web, `FastLottieRasterCache` automatically starts dedicated Web Workers (**2** workers when the browser reports ≥ 4 logical cores, otherwise **1**; override with `workerCount: 1`). Each worker maintains its own compiled scenes and share of the LZ4 budget, runs the bundled standalone C Wasm kernels when available, and transfers completed pixel strips back to Flutter.

- Same-origin worker assets launch directly; cross-origin CDN worker assets automatically boot through a same-origin `importScripts` Blob shim (subject to browser CSP `worker-src blob:`), falling back inline if Web Workers are blocked or unavailable.
- For direct main-thread software rendering in JavaScript builds, call `await ensureSimdReady();` after `WidgetsFlutterBinding.ensureInitialized()` to load the C Wasm kernels. Flutter `--wasm` keeps inline rasterization in Dart memory by default (pass `enableOnDartWasm: true` only to opt in; browser worker acceleration works independently).
- The vector Wasm asset ships in `fastvector_flutter`. The worker JavaScript ships in `fastlottie`.
- For production Web deploys with long-lived asset caching, build with `flutter build web --web-content-hash` so Flutter automatically content-hashes `fastlottie_worker.js` and `fastlottie_simd.wasm`.

Maintainers can run `node tool/test_web_worker.cjs` to test a worker compiled into a temporary directory, or pass `--bundled` to test the checked-in worker. For a release, run `dart run tool/build_wasm.dart --release` with Zig and `dart run tool/build_web_worker.dart --release`. Use `--output <path>` with either builder for development assets and `--check` with the worker builder to compare against a release bundle.

---

## Supported Lottie Features & Error Handling

FastLottie supports a comprehensive 2D Lottie & Telegram TGS subset:

- **Layers:** Shape, null, solid, precomp (with start offset, stretch, and animated time remapping), parenting, 17 layer blend modes, alpha/luma track mattes (normal & inverted), and layer masks (Add, Subtract, Intersect, Difference, inverted, opacity, expansion).
- **Shapes & Modifiers:** Cubic Bézier paths (with morphing), rectangles, ellipses, stars/polygons, nested groups, animated round corners, static repeaters, simultaneous & individual trim paths, and boolean merge paths.
- **Paint & Effects:** Solid fills/strokes, linear & radial gradients (with animated stops & focal points), animated stroke dashes, sharp Inner Shadow, `ADBE Fill`, `ADBE Set Matte3`, `ADBE Layer Control`, and compiled property/path expressions.

Out-of-scope features (such as text/fonts, embedded raster images, 3D layers, animated repeater parameters, and arbitrary JavaScript expressions) fail fast with `UnsupportedLottieException` so you can catch them explicitly:

```dart
try {
  final composition = await FastLottieComposition.loadAsset('assets/anim.json');
} on UnsupportedLottieException catch (e) {
  debugPrint('Unsupported feature (${e.jsonPath}): ${e.message}');
}
```

Opt in to `FastLottieOptions(compliance: FastLottieCompliance.lenient)` to
accept extra metadata and omit unsupported optional layer effects. Check
`composition.warnings` for the affected JSON paths. See [Supported Features](doc/supported-ops.md)
for the renderer's supported subset.

---

## Documentation

- [Roadmap (Tiếng Việt)](doc/ROADMAP.md) — Six-month plan for FastLottie, FastSVG, and the shared FastVector engine
- [User Guide](doc/user-guide.md) — Loading techniques, scroll & visibility tuning, error handling, and Web builds
- [Choosing a Rendering Mode](doc/choosing-a-mode.md) — Decision guide for Shared Raster, Poster, Vector, Prewarm, and Direct Canvas modes
- [Supported Features & Designer Checklist](doc/supported-features.md) — Supported 2D subset, After Effects export checklist, and `UnsupportedLottieException` guide
- [Migrating from `package:lottie`](doc/migrating-from-lottie.md) — API mapping, code examples, and behavioral differences
- [Architecture](doc/architecture.md) — End-to-end pipeline, worker sharding, Mini-Strips, and `.flcache` format
- [Supported Features](doc/supported-ops.md) — Complete list of supported Lottie / TGS operators and constraints
- [Shared Raster Cache & LoD](doc/lod-cache.md) — Memory budgets, `resolutionScale`, and `maximumFrameRate`
- [Full-Loop Raster Preparation & DPR](doc/dpr-raster.md) — Memory math and usage guide for `prepareRaster`
- [Playback Tuning & Visibility](doc/playback-experiments.md) — Progressive startup, 64-bit upload deduplication, and `FastLottiePlaybackScope`
- [Native Raster Playback](doc/native-playback.md) — Native C/SIMD kernels and worker playback
- [Data Layout & SIMD](doc/data-layout.md) — Columnar `TypedData` tracks and `Float32x4` interpolation
- [Software Renderer Benchmarks](benchmark/results/report.md) — Standardized 16-fixture comparison vs `ThorVG 1.2`, `rlottie (TG)`, and `tlottie (Rust)`
- [FastVector CPU Benchmarks](benchmark/fastvector/README.md) — Isolated geometry, raster, compositing, and command timings in Dart and native modes
- [Minimal Example](example/README.md) — Smallest runnable Flutter integration

## Development

The Dart Pub Workspace contains four packages and the Flutter showcase.

| Package | Responsibility |
| --- | --- |
| [fastvector](packages/fastvector) | Pure-Dart vector commands, portable recording, CPU canvas and geometry, with optional C and Wasm kernels |
| [fastlottie_core](packages/fastlottie_core) | Headless Lottie and TGS engine, software sessions, workers, network loading and frame codecs |
| [fastvector_flutter](packages/fastvector_flutter) | Flutter Canvas, image conversion and Wasm asset loading |
| [fastlottie](packages/fastlottie) | Flutter compositions, players, widgets and presentation caches |

From the workspace root, resolve dependencies and analyze all members. Run tests from each package directory.

```sh
flutter pub get
dart analyze
(cd packages/fastvector && dart test)
(cd packages/fastlottie_core && dart test)
(cd packages/fastvector_flutter && flutter test)
(cd packages/fastlottie && flutter test)
(cd example && flutter test)
```

A standalone Dart application can use `package:fastlottie_core/fastlottie_core.dart` to decode JSON, TGS or dotLottie and render without Flutter.

```dart
import 'package:fastlottie_core/fastlottie_core.dart';

final scene = LottieScene.fromBytes(bytes);
final session = LottieSoftwareSession(scene, pixelWidth: 128, pixelHeight: 128);
try {
  session.renderFrame(scene.start);
  final bgra = session.copyBgraBytes();
  // Consume the premultiplied BGRA8888 frame.
} finally {
  session.dispose();
  scene.dispose();
}
```

## License

Licensed under the [Apache License 2.0](LICENSE).
