Practical techniques for loading, controlling, caching, and deploying `fastlottie`
animations in Flutter across mobile, desktop, and Web.

> Looking for help deciding between the raster pipeline, vector playback, and
> `FastLottiePlayer`? See the **Choosing a Rendering Mode** topic in the sidebar.

---

## 1. Loading & Reusing Compositions

For a standalone animation, start with the source constructors on `FastLottie`:

- `FastLottie.asset('assets/sticker.tgs')` — loads declared `.json`, `.tgs` or `.lottie` assets from the ambient `DefaultAssetBundle` (or an explicit `bundle`).
- `FastLottie.bytes(bytes)` — decodes in-memory JSON, TGS or dotLottie bytes and reuses the compiled composition across widget rebuilds when bytes and options match.
- `FastLottie.network(uri)` — downloads remote `.json`/`.tgs`/`.lottie` payloads, coalesces concurrent requests for the same resource, and cancels in-flight fetches automatically on widget disposal or URI change.

All three accept `placeholderBuilder` and `errorBuilder(context, error, retry)`:

```dart
FastLottie.network(
  Uri.parse('https://example.com/sticker.tgs'),
  width: 128,
  height: 128,
  sourceCacheDirectory: rawCacheDir.path,
  placeholderBuilder: (context) => const SizedBox.shrink(),
  errorBuilder: (context, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Tap to retry'),
  ),
);
```

### Choosing an animation in a dotLottie bundle

```dart
final defaultAnimation = FastLottie.asset('assets/anim.lottie');
final success = FastLottie.asset(
  'assets/status.lottie',
  options: const FastLottieOptions(animationId: 'success'),
);
```

Use the same options with bytes, network or composition loaders. To build a
picker, read `DotLottieManifest.fromBytes(bytes).animationIds` in manifest order.
An explicit ID takes precedence over v1 `activeAnimationId` or v2
`initial.animation`. Without a default, the first animation plays. If the
bundle starts with only a state machine, specify an animation ID explicitly.

The decoder reads the root manifest, selected animation and optional selected
theme. It accepts up to 1,024 ZIP entries, 256 KiB each for the manifest and
theme, and 16 MiB of decoded animation JSON by default, including theme edits.
An unknown or incompatible ID raises `ArgumentError`. Malformed bundles raise
`FormatException`. Image layers, fonts and state machine playback are unsupported.
Flutter controls playback.

### Color slots and dotLottie v2 themes

A slot is a named property in the source JSON. For example, a solid fill with
`"c": {"sid": "accent", "a": 0, "k": [1, 0, 0]}` accepts the following override.

```dart
FastLottie.asset(
  'assets/status.lottie',
  options: const FastLottieOptions(animationId: 'success'),
  style: FastLottieStyle(themeId: 'dark', values: [
    LottieTarget.slot('accent').color(const Color(0xff3168ff)),
  ]),
);
```

Use `DotLottieManifest.fromBytes(bytes).themeIdsFor('success')` to list
compatible themes. Omit `themeId` to use the animation's `initialTheme`, if
declared. A theme can supply static or keyframed `Color` rules, including hold
frames and a shared RGB easing curve. Rules can target specific animations.
A theme listed under an animation is scoped to the animations listing it.
Other declared themes are global.

Color slots work in JSON, TGS and dotLottie, including precompositions.
A property's own value is the fallback. The document slot table overrides
it, followed by the selected theme, then `options.style`, then the widget's
`style`. RGB is opaque. Control alpha separately with opacity.

### Dynamic properties

Use one immutable style across an app and merge local rules for each asset.
A later replacement wins. Relative rules such as `rotateBy` and `scaleBy`
modify the current value, including authored keyframes.

```dart
final app = FastLottieStyle(values: [
  LottieTarget.slot('accent').color(Theme.of(context).colorScheme.primary),
]);
final badge = LottieTarget.path(['Badge']);
final style = app.merge(FastLottieStyle(values: [
  badge.rotateBy(15),
  badge.scaleBy(.9),
  LottieTarget.path(['**', 'Outline']).strokeWidth(2),
  LottieTarget.originalRgb(0xcc0000).rgb(0x3168ff),
  LottieTarget.path(['Badge', 'Glow']).opacityKeyframes([
    (frame: 0, value: .2, hold: false),
    (frame: 20, value: 1.0, hold: true),
  ]),
]));
final base = await FastLottieComposition.loadAsset(
  'assets/status.lottie',
  options: const FastLottieOptions(indexProperties: true),
);
final edited = base.withStyle(style);
assert(edited.sharesAnimationWith(base));
final restored = edited.withStyle();
```

- A path includes the names of layers, precomp instances, groups and paints.
  Use `*` for one level and `**` for any depth. Unnamed levels use an empty
  string. Inspect `base.bindings` to see actual targets. Unmatched rules do
  nothing. `LottieTarget.all()` applies to every compatible target, so opacity
  on nested ancestors can compound.
- Original RGB matches constant solid colors before theming. Use
  `gradientRgb` with one RGB per stop to preserve offsets and alpha.
  Property slots use the exact `sid` on that property.
- Position and stroke width use composition units, rotation uses degrees,
  opacity uses 0–1, and scale uses factors. Use `positionXY` to replace split
  X/Y tracks. Relative translation requires a combined position track.
- Replacement keyframes use local source frames, linear interpolation or
  hold. Colors interpolate in linear light. These rules are data that can
  travel to workers. Per-frame callbacks are unsupported.
- Ordinary loads skip the property index. Theme and color slot changes
  also work without it. Other initial rules enable it automatically.
  If you add such a rule later, a source widget reloads once to build the
  index. A preloaded composition without an index throws `StateError`.
  Enable indexing at load time when planning interactive edits.
- Each `withStyle` call replaces the complete snapshot. Omit the argument
  to restore the initial theme and authored values. Indexed edits fork
  playback state from the original template and share unchanged keyframes.
  The compiler never needs to parse the source again for those edits.

For interactive slot color changes, keep the same vector widget mounted and apply
the latest color once per frame. When the color keyframes stay the same,
the widget reuses its own paths, transforms and draw commands. Changing
the keyframes creates fresh playback state so held frames stay correct.
Simultaneous widgets keep independent playback state.

Cache keys reflect the resolved paints. Distinct colors can make raster and
shared picture caches miss on every update. For a color picker, consider
switching to raster only after the user settles on a color. A browser raster
worker can reuse its most recent vector template. A cold worker still compiles
the source once.
Older worker assets fall back to inline rendering for these features.

### Compile Once, Share Everywhere

When the same animation appears multiple times on screen (chat reactions,
repeated status icons, grid items), load the `FastLottieComposition` once
outside `build()` and pass it to every `FastLottie` widget:

```dart
// Runs decoding and compilation off the UI isolate on native platforms.
final composition = await FastLottieComposition.loadAsset('assets/badge.tgs');
// Alternatives:
// final composition = await FastLottieComposition.fromBytesAsync(bytes);
// final composition = await FastLottieComposition.loadNetwork(uri);

Row(
  children: [
    FastLottie(composition: composition, width: 48, height: 48),
    FastLottie(composition: composition, width: 48, height: 48),
    FastLottie(composition: composition, width: 48, height: 48),
  ],
);
```

**Tip:** Passing `prepareForVector: true` to `FastLottieComposition.loadAsset`
or `fromBytesAsync` prepares initial vector playback state on the compile worker
when you intend to render with `FastLottieRenderMode.vector()`. Leave it `false`
(the default) when using the raster pipeline.

### Network Caching & Custom HTTP Clients

- **Bounded native raw cache:** Pass `sourceCacheDirectory` to `FastLottie.network` or `FastLottieComposition.loadNetwork` to cache raw downloads on disk under an LRU byte cap (`FastLottieComposition.defaultMaximumNetworkDiskBytes`, 64 MiB by default; override per call with `maximumSourceCacheBytes`, or clear with `FastLottieComposition.clearNetworkDiskCache`).
- **Custom auth / headers / middleware:** Pass static `headers`, or supply a custom `loader` (`FastLottieNetworkByteLoader`) when you need signed URLs, token refresh, or custom HTTP clients.
- **Explicit cancellation:** Pass a `FastLottieCancelToken` to `FastLottieComposition.loadNetwork` or `fetchNetworkBytes` when orchestrating preloading outside widgets.

---

## 2. Playback Control, Layout & Accessibility

By default, `FastLottie` plays automatically in a loop (`animate: true`,
`repeat: true`) and shares a single vsync clock across concurrently repeating
widgets.

- **Play once:** `repeat: false`
- **Hold frame 0:** `animate: false`
- **Reduced motion:** Automatically pauses at frame 0 when `MediaQuery.disableAnimationsOf(context)` is `true`.
- **Single-dimension sizing:** Omitting either `width` or `height` preserves the composition's aspect ratio; omitting both uses `composition.size`.
- **Semantics:** Provide `semanticLabel` to expose an image semantics node, or `excludeFromSemantics: true` for purely decorative effects.
- **Repaint isolation:** Set `repaintBoundary: true` when animating inside scrolling containers or over complex static parents so animation ticks only repaint the animation layer.

### Driving Progress with an `AnimationController`

Pass any `Animation<double>` (`0.0` to `1.0`) to `controller` for interactive
scrubbing, state-driven transitions, or synchronized choreography:

```dart
late final AnimationController _controller = AnimationController(
  vsync: this,
  duration: widget.composition.duration,
);

@override
Widget build(BuildContext context) {
  return GestureDetector(
    onTap: () => _controller.forward(from: 0),
    child: FastLottie(
      composition: widget.composition,
      controller: _controller,
      // Use vector mode with useFrameRate: false when you want smooth
      // interpolation between authored keyframes instead of snapping to
      // authored FPS samples.
      mode: const FastLottieRenderMode.vector(useFrameRate: false),
      width: 160,
      height: 160,
    ),
  );
}
```

---

## 3. Techniques for Dense Lists, Grids & Feeds

### Pause Offscreen Widgets Without Layout Polling

Wrap grid cells or list rows in `FastLottiePlaybackScope` driven by your own
scroll, tab, or route visibility state:

- `FastLottiePlayback.active` — normal playback.
- `FastLottiePlayback.prewarm` — paints a frame-0 poster and pauses animation ticks (useful right outside the viewport or on inactive tabs).
- `FastLottiePlayback.hidden` — preserves layout dimensions, stops painting, stops internal ticks, and releases the widget's cache lease so visible items can reclaim budget.

```dart
FastLottiePlaybackScope(
  playback: isVisible
      ? FastLottiePlayback.active
      : isNearViewport
          ? FastLottiePlayback.prewarm
          : FastLottiePlayback.hidden,
  child: FastLottie(
    composition: composition,
    width: 96,
    height: 96,
    mode: FastLottieRenderMode.raster(cache: gridCache),
  ),
);
```

*(Note: `FastLottiePlaybackScope` never stops an external `controller` you own,
and hiding a `FastLottie.network` descendant does not abort an in-flight network
fetch.)*

### Tune a Dedicated `FastLottieRasterCache`

For sticker pickers, avatar lists, or dense grids, create a scoped
`FastLottieRasterCache` in the owning `State`, pass it to child widgets, and
**always call `dispose()`** when the owner closes:

```dart
final gridCache = FastLottieRasterCache(
  maximumBytes: 24 * 1024 * 1024,   // Retained GPU image budget (default: 32 MiB)
  resolutionScale: 0.5,              // 50% width & height = 25% pixel area
  maximumFrameRate: 30,              // Cap sample rate without slowing speed
  diskCacheDirectory: cacheDir.path, // Persist rendered frames across launches
);
```

Practical grid patterns:
- **Poster grid + animate on focus:** Render cells with `mode: FastLottieRenderMode.poster(cache: gridCache)` until hovered, selected, or centered, then switch to `FastLottieRenderMode.raster(cache: gridCache)`.
- **Throttle during fast flings:** Set `gridCache.inFlightLimit = 1` while `ScrollNotification` reports an active fling, then reset `gridCache.inFlightLimit = null` on scroll end so visible items settle cleanly.
- **Persistent disk cache for the default pipeline:** Set `FastLottieRasterCache.defaultDiskDirectory = cacheDir.path;` once during app startup.
- **Reclaim idle default cache immediately:** The shared default cache tears down automatically after `FastLottieRasterCache.defaultIdleGracePeriod` (5 seconds in app builds; `Duration.zero` under `flutter test`), or immediately via `FastLottieRasterCache.disposeIdleDefaultCache()`.

---

## 4. Handling Unsupported Features

By default, FastLottie validates the composition (including hidden layers) against its
supported 2D subset and throws `UnsupportedLottieException` with the exact
`jsonPath` instead of silently misrendering:

```dart
try {
  final composition = await FastLottieComposition.loadAsset('assets/anim.json');
  return FastLottie(composition: composition);
} on UnsupportedLottieException catch (error) {
  debugPrint('Unsupported feature at ${error.jsonPath}: ${error.message}');
  return fallbackWidget;
}
```

When using `FastLottie.asset`, `FastLottie.bytes`, or `FastLottie.network`,
handle failures directly via `errorBuilder`.

Use `FastLottieCompliance.lenient` to accept extra document metadata, empty font
lists, layer `hix` metadata, and layer effects outside the supported set. The
composition exposes each omission as a read-only warning with its JSON path.
Unsupported layers and shapes, invalid supported effects, and malformed data
required for rendering still fail validation.

```dart
final composition = await FastLottieComposition.loadAsset(
  'assets/anim.json',
  options: const FastLottieOptions(compliance: FastLottieCompliance.lenient),
);
for (final warning in composition.warnings) {
  debugPrint(warning.toString());
}
```

The same `options` argument works with the loading widgets and with synchronous
and asynchronous composition loaders.

---

## 5. Building & Deploying for Flutter Web

### Build Commands

FastLottie supports both JavaScript and WebAssembly (`--wasm`) Flutter Web
targets using Flutter `>= 3.50.0`:

```sh
# Standard Web (JavaScript) build
flutter build web --release

# WebAssembly (WasmGC) build
flutter build web --wasm --release

# Recommended for production with long-lived CDN / browser caching:
# automatically content-hashes fastlottie_worker.js and fastlottie_simd.wasm
flutter build web --web-content-hash --release
# or with Wasm:
flutter build web --wasm --web-content-hash --release
```

FastLottie bundles two web assets automatically (`lib/src/wasm/fastlottie_worker.js`
and `lib/src/wasm/fastlottie_simd.wasm`)—no manual copying or `index.html` script
tags are required.

### How Web Acceleration Works at Runtime

1. **Web Workers (`FastLottieRasterCache`, enabled by default):**
   - Starts **2** workers when the browser reports `navigator.hardwareConcurrency >= 4`, or **1** worker otherwise (override with `workerCount: 1` on `FastLottieRasterCache`).
   - Loads the bundled Wasm raster kernels inside the workers automatically.
   - Falls back cleanly to inline rasterization if Web Workers are disabled or blocked.
2. **Direct main-thread software rendering in JS builds:**
   - Not needed for the default widget pipeline (`FastLottieRenderMode.raster()`), because workers load Wasm themselves.
   - If you run direct software rendering on the main thread in JavaScript builds (`flutter build web`), call `await ensureSimdReady();` once at startup after `WidgetsFlutterBinding.ensureInitialized()`:

   ```dart
   Future<void> main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await ensureSimdReady();
     runApp(const MyApp());
   }
   ```

   - Under `flutter build web --wasm`, `ensureSimdReady()` keeps inline rasterization in Dart memory by default (`enableOnDartWasm: false`) while browser Web Workers still accelerate the shared raster pipeline independently.
3. **Disable Web Workers for debugging:**
   ```sh
   flutter build web --dart-define=FASTLOTTIE_DISABLE_WEB_WORKER=true
   ```

### CDN & Content-Security-Policy (CSP) Checklist

- **Cross-origin CDN assets:** When Flutter assets are hosted on a separate origin (CDN), FastLottie boots `fastlottie_worker.js` through a same-origin `importScripts(...)` Blob shim. Make sure your CSP allows:
  - `worker-src 'self' blob:`
  - `script-src` / `'wasm-unsafe-eval'` as required by your Flutter Web configuration
  - `connect-src` for `.wasm` fetches and remote `FastLottie.network` origins
- **CORS:** Remote `.json`/`.tgs`/`.lottie` URLs passed to `FastLottie.network` (and cross-origin worker/Wasm assets fetched from a CDN) must return appropriate `Access-Control-Allow-Origin` headers.
- **Asset caching:** Use `--web-content-hash` when deploying behind immutable/long `Cache-Control` headers so upgrades never mix mismatched worker and application bundles.
