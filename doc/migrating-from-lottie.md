Step-by-step guide for migrating existing Flutter apps from `package:lottie` to
`package:fastlottie`.

---

## 1. Quick API Mapping

| `package:lottie` | `package:fastlottie` | Notes |
| :--- | :--- | :--- |
| `Lottie.asset('assets/anim.json')` | `FastLottie.asset('assets/anim.json')` | Accepts `.json`, `.tgs` and dotLottie v1/v2 bundles. |
| `Lottie.asset('assets/anim.json', package: 'pkg')` | `FastLottie.asset('packages/pkg/assets/anim.json')` | Prefix asset keys from dependency packages with `packages/<pkg>/`. |
| `Lottie.memory(bytes)` | `FastLottie.bytes(bytes)` | Reuses decoded compositions across rebuilds when bytes match. |
| `Lottie.network(url)` | `FastLottie.network(Uri.parse(url))` | Accepts `Uri`; coalesces concurrent fetches and cancels on dispose. |
| `Lottie.file(file)` | `FastLottie.bytes(await file.readAsBytes())` | Load local file bytes first, then pass to `FastLottie.bytes` or `FastLottieComposition.fromBytesAsync`. |
| `Lottie(composition: comp)` | `FastLottie(composition: comp)` | `FastLottie` plays compiled `FastLottieComposition` instances. |
| `AssetLottie` / `MemoryLottie` / `NetworkLottie` | `FastLottieComposition.loadAsset` / `fromBytesAsync` / `loadNetwork` | Native parsing & compilation run off the UI isolate automatically. |
| `renderCache: RenderCache.raster` | Default (`FastLottieRenderMode.raster()`) or `FastLottieRenderMode.raster(cache: ...)` | Off-UI raster pipeline is enabled by default with a 32 MiB bounded cache. |
| `renderCache: RenderCache.drawingCommands` | `mode: FastLottieRenderMode.vector(pictureCache: FastLottiePictureCache())` | Records reusable `ui.Picture` display lists without raster buffers. |
| `frameRate: FrameRate.max` | `mode: const FastLottieRenderMode.vector(useFrameRate: false)` | Evaluates subframes smoothly between authored FPS keyframes. |
| `frameRate: FrameRate(30)` | `mode: const FastLottieRenderMode.raster(maximumFrameRate: 30)` | Caps sampling rate in shared raster caches without slowing playback. |
| `addRepaintBoundary: true` | `repaintBoundary: true` | Defaults to `true` in `lottie`, `false` in `fastlottie` (opt in when needed). |
| `errorBuilder(context, error, stackTrace)` | `errorBuilder(context, error, retry)` | `fastlottie` provides a built-in `retry` callback directly. |

---

## 2. Common Migration Examples

### Asset / Network Widget with Loading & Retry UI

**Before (`package:lottie`):**

```dart
Lottie.network(
  'https://example.com/sticker.json',
  width: 128,
  height: 128,
  frameBuilder: (context, child, composition) =>
      composition == null ? const CircularProgressIndicator() : child,
  errorBuilder: (context, error, stackTrace) => const Text('Failed to load'),
);
```

**After (`package:fastlottie`):**

```dart
FastLottie.network(
  Uri.parse('https://example.com/sticker.tgs'),
  width: 128,
  height: 128,
  sourceCacheDirectory: rawCacheDir.path, // Optional bounded native raw cache
  placeholderBuilder: (context) => const CircularProgressIndicator(),
  errorBuilder: (context, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Failed to load — tap to retry'),
  ),
);
```

### Replacing `onLoaded` and `reverse: true`

`package:lottie` widgets expose `onLoaded(LottieComposition)` so callers can read
`composition.duration` after async loading, plus a `reverse` boolean. In
`fastlottie`, load the `FastLottieComposition` explicitly when you drive your
own `AnimationController`:

**Before (`package:lottie`):**

```dart
Lottie.asset(
  'assets/badge.json',
  controller: _controller,
  onLoaded: (composition) {
    _controller
      ..duration = composition.duration
      ..repeat(reverse: true);
  },
);
```

**After (`package:fastlottie`):**

```dart
Future<void> _initAnimation() async {
  final composition = await FastLottieComposition.loadAsset('assets/badge.json');
  if (!mounted) return;
  _controller.duration = composition.duration;
  _controller.repeat(reverse: true);
  setState(() => _composition = composition);
}

// In build():
if (_composition case final composition?) {
  return FastLottie(
    composition: composition,
    controller: _controller,
    width: 128,
    height: 128,
  );
}
```

### Sharing One Animation Across Repeated Widgets

Instead of relying on an implicit global composition cache keyed by asset name,
compile the `FastLottieComposition` once outside `build()` and reuse it across
every `FastLottie` instance (this also shares cached raster textures when
dimensions match):

```dart
final badge = await FastLottieComposition.loadAsset('assets/badge.tgs');

Row(
  children: [
    FastLottie(composition: badge, width: 48, height: 48),
    FastLottie(composition: badge, width: 48, height: 48),
    FastLottie(composition: badge, width: 48, height: 48),
  ],
);
```

---

## 3. Key Behavioral Differences & Limitations

1. **Strict validation (`UnsupportedLottieException`):**
   `fastlottie` targets a high-performance 2D Lottie & Telegram TGS subset.
   Features outside that subset (such as text/font layers, embedded bitmap
   images, 3D layers, animated repeater parameters, or arbitrary JS expressions) throw
   `UnsupportedLottieException` with `error.jsonPath` during loading instead of
   silently skipping layers or falling back. See the **Supported Features**
   topic before migrating complex After Effects exports.
2. **Reduced-motion accessibility is built in:**
   `FastLottie` automatically pauses at frame 0 when
   `MediaQuery.disableAnimationsOf(context)` is `true` (unless driven by an
   external `controller`).
3. **Features without a direct equivalent in `fastlottie`:**
   - **Runtime `delegates` / `ValueDelegate`** — Use `FastLottieStyle` with
     `LottieTarget.path(['**', 'Fill']).color(color)` or a named slot.
     Use `composition.withStyle(style)` on an indexed composition for live
     updates. See [dynamic properties](user-guide.md#dynamic-properties)
     for supported properties and keyframes. Per-frame callbacks are unsupported.
   - **Embedded images & fonts (`imageProviderFactory`, text layers):** Outside
     the 2D vector subset.
   - **Archive decoders** — Load dotLottie v1/v2 bundles directly. Replace a
     ZIP file picker with `FastLottieOptions(animationId: 'success')`. Generic
     ZIP archives without a dotLottie manifest require manual extraction.
   - **`onWarning` callback:** Replaced by deterministic compile-time
     `UnsupportedLottieException` errors.
4. **Explicit disposal of caller-owned caches & players:**
   Default `FastLottie` widgets manage their shared cache lifecycle
   automatically. Whenever you instantiate `FastLottiePlayer`,
   `FastLottieRasterCache`, or `FastLottiePictureCache` yourself, always call
   `dispose()` when the owning state is destroyed.
