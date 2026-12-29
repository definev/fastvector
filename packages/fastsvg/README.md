<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/README.md"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/bento-wide.png" alt="FastSVG for Flutter — tap a petal, switch between day and night, and restyle icons" /></a>
</p>

<h1 align="center">FastSVG</h1>

<p align="center">
  <strong>Interactive SVGs for Flutter. Compile once, then style and hit-test individual shapes.</strong>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/README.md">Interactive gallery</a> ·
  <a href="#measured-performance">Benchmarks</a> ·
  <a href="#svg-effects-and-images">SVG effects</a> ·
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/doc/migrating-from-flutter-svg.md">Migrate from <code>flutter_svg</code></a>
</p>

## Why FastSVG?

| What you want to build | What FastSVG gives you |
| --- | --- |
| [A map you can tap](#tap-individual-shapes) | Hit the actual fill or stroke, then read the SVG ID, classes and local coordinates. |
| [An illustration that changes with your app](#live-styling) | Update CSS variables, move a layer or hide a group in one repaint, without parsing XML again. |
| [A family of icons](#icon-palettes) | Turn one SVG into monochrome, hierarchical and three-color variants. |
| [A scrolling grid or a zoomable canvas](#rendering-and-performance) | Share a compiled scene across widgets. Cache textures for repeated draws or paint vectors at the current scale. |

**More recipes** · [Loading](#load-once-reuse-anywhere) · [Animation](#animate-a-layer) · [Images](#embedded-and-external-images) · [Accessibility](#accessibility-and-localization) · [Diagnostics](#diagnostics-and-limits) · [Custom painting](#draw-on-a-custom-canvas) · [Headless Dart](#render-without-flutter)

## Quick start

Requires Flutter `>=3.47.0` and Dart `^3.11.0`. Supports Android, iOS, macOS, Windows, Linux and web.

```sh
flutter pub add fastsvg
```

Already have SVG markup? Use `FastSvg.string(xml, width: 160, height: 100)`.

For an interactive example, paste this into `lib/main.dart`. **Tap the sun** to switch between day and night. The sky and sun change together. Tapping the hills leaves the scene unchanged.

<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/tap-sun.gif" alt="Two taps on the sun switch the sky and sun between day and night." width="486" />
</p>

```dart
import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/widgets.dart';

const xml = '''
<svg viewBox="0 0 160 100">
  <title>Sun over the hills</title>
  <rect width="160" height="100" rx="12" fill="var(--sky, #FFBA85)"/>
  <circle id="sun" cx="106" cy="38" r="22" fill="var(--sun, #FF552E)"/>
  <path class="hill" d="M0 76 Q35 12 100 76 V88 H0Z" fill="#7163C4"/>
  <path class="hill" d="M0 76 Q98 88 160 48 V88 Q160 100 148 100
    H12 Q0 100 0 88Z" fill="#282452"/>
</svg>
''';

void main() => runApp(const Directionality(
  textDirection: TextDirection.ltr,
  child: ColoredBox(color: Color(0xFFFFF5E8), child: Center(child: Sunset())),
));

class Sunset extends StatefulWidget {
  const Sunset({super.key});

  @override
  State<Sunset> createState() => _SunsetState();
}

class _SunsetState extends State<Sunset> {
  final controller = FastSvgController();

  @override
  Widget build(BuildContext context) => FastSvg.string(
    xml,
    width: 320,
    height: 200,
    controller: controller,
    onTapNode: (hit) {
      if (hit.nodeId != 'sun') return;
      if (controller.tokens.isEmpty) {
        controller.setTokens(const {
          '--sky': Color(0xFF353478),
          '--sun': Color(0xFFFFF4CB),
        });
      } else {
        controller.clear();
      }
    },
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
```

`setTokens` sends one notification. The renderer repaints directly, so the parent widget can stay out of the update loop. See the [animated landscape](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/landscape.dart) for a version driven by a Flutter animation.

## CSS keyframe animations

`FastSvg` plays supported SVG CSS `@keyframes` automatically. Rules gated by
an external host selector such as `[data-gesture="play"]` can be started with
a controller:

```dart
final controller = FastSvgController();

// In a widget, pass the controller to the SVG and call play on interaction.
FastSvg.asset('assets/animated-icon.svg', controller: controller);
controller.play();
```

Use `pause()`, `seek()`, `stop()`, `setPlaybackSpeed()`, or `play(repeat: true)`
to control playback. Dispose the controller when it is no longer needed.
`FastSvg` also accepts `animate`, `triggerActive`, `playbackSpeed`, `repeat`,
and `onAnimationComplete`. SVG reduced-motion rules are honored when Flutter's
`MediaQuery` disables animations. Supported animation properties include
transforms, opacity, stroke dash offset, inset clips, and selected paint values;
this is a subset of CSS animation rather than a full browser CSS engine.

## Load once, reuse anywhere

<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/loading.gif" alt="After a failed load, tapping Retry loads the sunset. RTL mirrors the same scene." width="486" />
</p>

`FastSvg.string(xml)` accepts inline XML, and `FastSvg.memory(bytes)` accepts UTF-8 bytes. For bundled files, declare the asset under `flutter.assets` in `pubspec.yaml` and load it with `FastSvg.asset` (compiled scenes are shared automatically through `FastSvgSceneCache.instance`, and `package:` is supported for assets inside dependency packages).

```yaml
flutter:
  assets:
    - assets/sunset.svg
```

```dart
FastSvg.asset(
  'assets/sunset.svg',
  width: 240,
  height: 160,
  fit: BoxFit.contain,
  alignment: Alignment.bottomCenter,
  matchTextDirection: true, // Mirrors rendering & onTapNode in RTL
  placeholderBuilder: (_) => const SizedBox(width: 240, height: 160),
  errorBuilder: (_, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Tap to retry'),
  ),
  onReady: () => debugPrint('Sunset ready'),
);
```

Use `FastSvg.network` for URLs and `FastSvg.file` for local files on native platforms.

```dart
// HTTP(S)-only with coalescing, cancel-on-dispose, byte limits & optional LRU disk cache
FastSvg.network(
  'https://example.com/map.svg',
  width: 300,
  height: 200,
  sourceCacheDirectory: svgCacheDir.path,
  placeholderBuilder: (_) => const CircularProgressIndicator(),
  errorBuilder: (_, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Failed to load — tap to retry'),
  ),
);

// Local file with stat() size & mtime validation (reloads stale cache entries on subsequent loads; Web-safe)
FastSvg.file(
  File('/path/to/icon.svg'),
  width: 64,
  height: 64,
);
```

To eliminate frame-0 placeholder flash on startup screens, warm `FastSvgSceneCache.instance` upfront with `FastSvg.precacheAsset` or `FastSvg.precacheNetwork` (`FastSvg.precacheFile` warms the compiled scene cache across subsequent `stat()` checks).

**For explicit scene sharing**, parse once outside `build`. Each widget can have its own size, style and tap handler.

<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/scenes.gif" alt="Three instances of one sunset scene change colors independently." width="486" />
</p>

```dart
final scene = FastSvgDocument.parse(xml); // Or FastSvgDocument.parseBytes(bytes).

Widget previews() => Row(
  children: [
    FastSvg.scene(scene, width: 120, height: 75),
    FastSvg.scene(
      scene,
      width: 120,
      height: 75,
      tokens: const {'--sky': Color(0xFF353478), '--sun': Color(0xFFFFF4CB)},
    ),
  ],
);
```

## Live styling

The examples below reuse `xml`, `scene` and the controller attached to the sunset. Use Flutter `Color` for widget colors and tokens. For palettes, node paints and geometry, add `fastvector` as a direct dependency with `flutter pub add fastvector`.

```dart
import 'package:fastvector/fastvector.dart';
```

### CSS variables

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/landscape.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/tokens.gif" alt="Four CSS token sets recolor the same mountain lake at dawn, noon, sunset and night." width="486" /></a>
</p>

Give a paint a fallback in the SVG. You can also use variables in gradient stops and filter flood colors.

```xml
<style>
  :root { --sky: #FFBA85; }
  .sky { fill: var(--sky, #FFBA85); }
</style>
<rect class="sky" width="160" height="100"/>
```

```dart
FastSvg.scene(scene, tokens: const {'--sky': Color(0xFF353478)});
```

```dart
controller.setToken('sky', const Color(0xFF353478)); // Or '--sky'.
controller.removeToken('sky'); // Restore the fallback.
```

### Theme color, tint and stroke weight

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/icons.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/stroke.gif" alt="Compare a selective currentColor change, a whole-icon tint and a change in stroke weight." width="486" /></a>
</p>

Use `currentColor` for selected paints. Without an explicit color, FastSVG reads the nearest `IconTheme`. Use `tint` to recolor the composited result, including fixed colors.

```dart
const icon = '''
<svg viewBox="0 0 24 24" fill="none">
  <circle data-role="secondary" cx="12" cy="12" r="10"
          stroke="#FF9977" stroke-width="2"/>
  <path data-role="primary" d="M7 12l3 3 7-7" stroke="currentColor"
        stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

FastSvg.string(icon, currentColor: const Color(0xFF5029A5)); // Check only.
FastSvg.string(icon, tint: const Color(0xFF353478));        // Whole icon.
FastSvg.string(icon, strokeWidthScale: 1.5);                // Both strokes.
```

### Icon palettes

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/symbols.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/palette.gif" alt="The same layered icons in monochrome, hierarchical and three-color palettes." width="486" /></a>
</p>

Mark layers with `data-role="primary"`, `"secondary"` or `"tertiary"`, or use the corresponding class names. Without a role, FastSVG uses paint order. The first shape is primary, the second secondary and the rest tertiary.

```dart
const ink = Color32(0xFF282452);
const palettes = [
  FastSvgPalette.monochrome(ink),
  FastSvgPalette.hierarchical(ink, secondaryOpacity: 0.25),
  FastSvgPalette.palette(primary: ink, secondary: Color32(0xFFFFBA85)),
];

Row(children: [
  for (final palette in palettes)
    FastSvg.string(icon, width: 48, height: 48, palette: palette),
]);
```

Monochrome gives every shape the same color. Hierarchical varies the opacity by role. The explicit palette assigns independent colors, with an optional `tertiary` for a third layer. [Browse all 24 layered icons](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/symbols.dart).

To connect a color picker or slider to an icon, attach a controller and update it from the control's callback.

| Change | Controller call |
| --- | --- |
| Theme color | `controller.setCurrentColor(const Color(0xFF5029A5))` |
| Whole icon | `controller.setTint(const Color(0xFF353478))` |
| Stroke weight | `controller.setStrokeWidthScale(1.5)` |
| Layer colors | `controller.setPalette(palettes.last)` |
| Reset all controller changes | `controller.clear()` |

### Change one element or a whole class

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/experiments.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/overrides.gif" alt="An ID colors just petal-2 on the left. A class colors every petal on the right." width="486" /></a>
</p>

Pass names without `#` or `.`. Try either line on the [gallery flower](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart). An ID override takes precedence over class paint values.

```dart
const paint = FastSvgNodeOverride(fill: Color32(0xFFFF542F));
controller.setIdOverride('petal-2', paint); // One petal.
controller.setClassOverride('petal', paint); // All petals.
```

Back in the sunset, use `batch` to change several properties with one notification.

```dart
controller.batch(() {
  controller.setToken('sky', const Color(0xFFFF9F86));
  controller.setClassOverride(
    'hill',
    const FastSvgNodeOverride(fill: Color32(0xFF42316B), opacity: 0.8),
  );
  controller.setIdOverride(
    'sun',
    const FastSvgNodeOverride(transform: Affine2D(1, 0, 0, 1, 0, 12)),
  );
});
```

Each setter replaces the override for that key. Hide a group with `visible: false`, or adjust an outline with `stroke`, `strokeWidth` and `strokeWidthScale`.

```dart
controller.setIdOverride('sun', const FastSvgNodeOverride(visible: false));
controller.removeIdOverride('sun');
controller.removeClassOverride('hill');
```

### Animate a layer

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/landscape.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/motion.gif" alt="A slider moves the sun behind the mountains as the sky darkens and the stars appear." width="486" /></a>
</p>

Call this function from a slider or an `AnimationController` listener with a value from 0 to 1. The sun moves in SVG units, so the motion scales with the illustration.

```dart
void setSunset(double t) {
  const day = Color(0xFFFFBA85);
  const night = Color(0xFF353478);
  controller.batch(() {
    controller.setToken('sky', Color.lerp(day, night, t)!);
    controller.setIdOverride(
      'sun',
      FastSvgNodeOverride(transform: Affine2D(1, 0, 0, 1, 0, 34 * t)),
    );
  });
}
```

## Tap individual shapes

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/experiments.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/hit-test.gif" alt="Tapping each petal reveals its SVG ID and changes only that petal’s fill." width="486" /></a>
</p>

`onTapNode` returns the topmost hit, even in raster mode. Hit testing uses the vector geometry, including transforms, clips, fill rules, strokes and active overrides. Set `pointer-events="none"` on decorative overlays to let taps through.

Use the [flower SVG](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart) to paint one petal at a time. The same callback works on the sun and hills in the quick start if you give each shape an ID.

```dart
FastSvg.scene(
  scene,
  controller: controller,
  onTapNode: (hit) {
    final id = hit.nodeId;
    if (id == null) return;
    controller.setIdOverride(
      id,
      const FastSvgNodeOverride(fill: Color32(0xFFFF542F)),
    );
  },
);
```

Use `hit.nodeId` for the shape itself or `hit.nearestId` to fall back to its closest named group. `hit.localPoint` is in the element's own coordinates. [Try painting individual petals](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/experiments.dart).

For custom gestures, query the scene directly. The unmodified sunset has a 160 × 100 viewport.

```dart
const point = Offset2D(106, 38);
final top = scene.hitTest(point);      // The sun.
final stack = scene.hitTestAll(point); // The sun, then the sky.
debugPrint('${top?.nodeId} · ${stack.length} hits');
```

For a resized or edited scene, pass the same destination rectangle and style used for painting.

```dart
final hit = scene.hitTest(
  const Offset2D(212, 76),
  viewport: const Rect2D.fromLTWH(0, 0, 320, 200),
  context: controller.toDrawContext(),
);
debugPrint(hit?.nearestId);
```

## Android scheduling hints for morphs

For a group of continuously animating icons, wrap the group once and rebuild
with `enabled: false` when playback stops.

```dart
FastSvgMorphPerformanceHint(
  enabled: isPlaying,
  target: const Duration(microseconds: 3200),
  child: morphGrid,
)
```

On Android 12 and later this requests a CPU scheduling hint for the platform
thread. Use it when Flutter runs UI work on that thread. The target covers
synchronous paint work only. Put the wrapper inside any repaint boundary
that paints the group independently. Active groups share one session with
the shortest requested target. The session closes when the app becomes
inactive or all groups are disabled or detached.

The wrapper is optional and works with direct drawing. It changes neither
path sampling nor caching. Unsupported platforms and unavailable sessions
continue drawing normally. Measure on your target devices before enabling
it since sustained hints may increase power use.

## Rendering and performance

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/archive.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/zoom.gif" alt="Zooming in on the tiger’s eye compares a fixed-size raster texture with vector paths." width="486" /></a>
</p>

| Mode | Best fit | What gets reused |
| --- | --- | --- |
| `FastSvgRenderMode.raster` (default) | Lists, grids, complex artwork at a stable size | A shared `ui.Image` keyed by scene identity, pixel size bucket and effective `currentColor`. Tint is applied at paint time. |
| `FastSvgRenderMode.vector` | Deep zoom, changing sizes and live edits | Cached paths and, for repeated paints with the same style, a recorded `ui.Picture`. |

FastSVG **switches to vector mode automatically** when you attach a controller, supply nonempty tokens or a palette, or set `strokeWidthScale` to a value other than 1. A tap handler alone keeps raster mode available.

```dart
FastSvg.scene(scene, renderMode: FastSvgRenderMode.raster);
InteractiveViewer(
  maxScale: 12,
  child: FastSvg.scene(scene, renderMode: FastSvgRenderMode.vector),
);
```

Native raster mode uses background isolates and FastVector's software renderer with SIMD where available. Web uses the main-isolate fallback. The default raster cache has a 32 MiB budget and caps the longest edge at 768 physical pixels. Textures still in use can temporarily exceed the budget.

### Warm the raster cache

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/wave.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/cache.gif" alt="The gallery animates 24 pre-rendered icons by scaling and rotating their cached textures." width="486" /></a>
</p>

The [icon wave](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/wave.dart) scales and rotates cached icons. Prefetch at the size and device pixel ratio you intend to display. If the SVG uses `currentColor`, pass the matching `Color32` to `prefetch` too.

```dart
final cache = FastSvgRasterCache(maxBytes: 8 * 1024 * 1024);

Future<void> warmUp(BuildContext context) async {
  await cache.prefetch(
    scene,
    logicalWidth: 160,
    logicalHeight: 100,
    devicePixelRatio: View.of(context).devicePixelRatio,
  );
}

Widget thumbnail() =>
    FastSvg.scene(scene, width: 160, height: 100, rasterCache: cache);
```

Keep a custom cache alive across builds and call `cache.clear()` when its owner is disposed. For the shared default, use `FastSvgRasterCache.instance`. Inspect `length` and `currentBytes` to track its usage.

### Measured performance

In the **six-SVG pan and zoom** benchmark, cached raster draws had lower frame times. In the **70-SVG cold launch** benchmark, vector mode showed the first frame sooner.

| Device and report | Pan and zoom · p95 total frame time | Cold launch · median time to first frame |
| --- | --- | --- |
| [Pixel 7a · 90 Hz](https://github.com/definev/fastvector/blob/main/benchmark/results/fastsvg_onscreen_android_20261218_011255.md) | Raster **4.59 ms** · Vector 10.73 ms | Raster 642.50 ms · Vector **230.14 ms** |
| [Apple M5 · 120 Hz](https://github.com/definev/fastvector/blob/main/benchmark/results/fastsvg_onscreen_macos_20261218_011132.md) | Raster **0.96 ms** · Vector 3.38 ms | Raster 213.25 ms · Vector **82.47 ms** |

FastSVG 0.1.0 on Impeller. The pan and zoom runs used a 2-second warmup and 6-second sample. Cold launch used three fresh processes per mode. Results depend on device and artwork.

The [Flutter regression test](https://github.com/definev/fastvector/blob/main/packages/fastsvg/test/fastsvg_flutter_parity_test.dart) also checks that **1,000 redraws create zero additional paths** after warmup when changing one icon's `currentColor` across three sizes.

## SVG effects and images

Click a GIF for the full gallery artwork. Try the smaller examples below inside the quick start’s `<svg viewBox="0 0 160 100">` or in the [XML playground](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/editor.dart).

### Reuse geometry and blend layers

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/blend.gif" alt="Overlapping gradient discs reveal the difference between Multiply, Screen and Difference." width="486" /></a>
</p>

```xml
<defs><circle id="disc" cy="50" r="36"/></defs>
<g style="isolation:isolate">
  <use href="#disc" x="58" fill="#FF7F50"/>
  <use href="#disc" x="102" fill="#9274FF" style="mix-blend-mode:multiply"/>
</g>
```

Each `<use>` supplies a different fill. Isolation keeps the blend inside the group.

### Gradients and filters

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/filter.gif" alt="A gradient ribbon cycles through its original colors, a drop shadow, hue rotation and blur." width="486" /></a>
</p>

```xml
<defs>
  <linearGradient id="glow" gradientTransform="rotate(45 .5 .5)">
    <stop stop-color="var(--sun, #FF552E)"/>
    <stop offset="1" stop-color="#FFCA75"/>
  </linearGradient>
  <filter id="shadow">
    <feDropShadow dx="0" dy="3" stdDeviation="2" flood-color="#7C356D"/>
  </filter>
</defs>
<circle cx="80" cy="50" r="32" fill="url(#glow)" filter="url(#shadow)"/>
```

Combine linear or radial gradients with `feGaussianBlur`, `feDropShadow`, `feOffset`, `feFlood`, `feComposite`, `feMerge`, `feColorMatrix` and `feBlend`. See the [ribbon and blend examples](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart).

### Patterns, clips and masks

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/pattern.gif" alt="The same tile repeats across a rectangle, a hard clip and a soft luminance mask." width="486" /></a>
</p>

```xml
<defs>
  <pattern id="dots" width="10" height="10" patternUnits="userSpaceOnUse">
    <circle cx="5" cy="5" r="4" fill="#FF552E"/>
  </pattern>
  <clipPath id="disc"><circle cx="80" cy="50" r="45"/></clipPath>
  <mask id="fade" mask-type="alpha">
    <rect width="160" height="100" fill="white" opacity=".6"/>
  </mask>
</defs>
<rect width="160" height="100" fill="url(#dots)"
      clip-path="url(#disc)" mask="url(#fade)"/>
```

Use a clip for a hard edge and an alpha or luminance mask for transparency. Patterns can also use `patternTransform` and embedded images, including Figma image fills.

### Markers and non-scaling strokes

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/markers.gif" alt="Dashes travel along seven curves while the arrowheads follow the stroke color and direction." width="486" /></a>
</p>

```xml
<defs>
  <marker id="arrow" orient="auto" markerWidth="4" markerHeight="4" refY="2">
    <path d="M0 0L4 2 0 4Z" fill="context-stroke"/>
  </marker>
</defs>
<path d="M12 70 Q70 10 130 50" fill="none" stroke="#7163C4"
      stroke-width="4" stroke-dasharray="8 4" marker-end="url(#arrow)"
      vector-effect="non-scaling-stroke"/>
```

`context-stroke` matches the arrowhead to the line. Use `pathLength` to normalize dash spacing and `paint-order` to control how fill, stroke and markers overlap.

### Embedded and external images

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/postcard.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/postcard.gif" alt="Two stamps show a nested SVG sailboat and a low-resolution PNG supplied by the image resolver." width="486" /></a>
</p>

Embedded raster data and nested `data:image/svg+xml` images work directly. External `<image>` references are blocked by default. To supply a local PNG, enable references at compile time and return bytes only for the expected name.

```dart
FastSvg.string(
  '<svg viewBox="0 0 64 64"><image href="boat.png" width="64" height="64"/></svg>',
  compileOptions: const SvgCompileOptions(allowExternalImageRefs: true),
  imageResolver: (href) async {
    if (href != 'boat.png') return null;
    final data = await rootBundle.load('assets/boat.png');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  },
);
```

Import `rootBundle` from `package:flutter/services.dart` and declare `assets/boat.png` in your Flutter assets. The resolver can also return a decoded `VectorImage`. [See the postcard demo](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/postcard.dart) for both image sources.

## Accessibility and localization

<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/locale.gif" alt="The image label changes and is then excluded. The language switch picks a circle for Vietnamese and a square otherwise." width="486" />
</p>

The captions on the left illustrate the image label exposed to assistive technology. FastSVG reads it from the root `<title>` and `<desc>`. Override it for a specific context, or omit decorative artwork from the semantics tree.

```dart
FastSvg.scene(scene, semanticsLabel: 'Sunset over violet hills');
FastSvg.scene(scene, excludeFromSemantics: true);
```

For artwork with a `<switch>`, set `systemLanguage` to select a localized branch. Put the fallback last.

```dart
FastSvg.string(
  '''<svg viewBox="0 0 24 24"><switch>
    <circle systemLanguage="vi" cx="12" cy="12" r="10" fill="#FF552E"/>
    <rect width="24" height="24" rx="5" fill="#7163C4"/>
  </switch></svg>''',
  compileOptions: const SvgCompileOptions(systemLanguage: 'vi-VN'),
);
```

## Diagnostics and limits

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/editor.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/diagnostics.gif" alt="Tolerant mode draws the supported circle. Strict mode rejects the script and external image reference." width="486" /></a>
</p>

The [gallery sample](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/data/prints.dart) includes a circle, a script and an external image. The default **tolerant** mode renders supported content and records diagnostics. Scripts and inline event handlers never run. Malformed XML, DTD declarations and oversized input can throw `SvgParseException` even in tolerant mode.

```dart
const sample = '''<svg viewBox="0 0 80 80">
  <script>blocked()</script>
  <circle cx="40" cy="40" r="32" fill="#FF6239"/>
  <image href="https://example.org/photo.png"/>
</svg>''';
final preview = FastSvgDocument.parse(sample);
for (final issue in preview.diagnostics) {
  debugPrint(issue.toString()); // Code, message and source location when available.
}
```

Use **strict** mode in asset tests to fail on any diagnostic. Limit source size, nesting, expanded nodes, path segments and image dimensions with `SvgLimits`.

```dart
try {
  FastSvgDocument.parse(
    sample,
    options: const SvgCompileOptions(
      mode: SvgDiagnosticMode.strict,
      limits: SvgLimits(maxSourceBytes: 512 * 1024, maxDepth: 32),
    ),
  );
} on SvgStrictException catch (error) {
  debugPrint(error.diagnostics.join('\n'));
  rethrow;
} on SvgParseException catch (error) {
  debugPrint(error.diagnostic.toString());
  rethrow;
}
```

**Scope** covers SVG paths, basic shapes, nested viewports, `<defs>`, `<symbol>`, `<use>`, CSS selectors, supported CSS keyframe animations and the effects above. Convert `<text>`, `<tspan>` and `<textPath>` to outlines. SMIL animation and HTML in `<foreignObject>` are unsupported.

## Draw on a custom canvas

<p align="center">
  <a href="https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/landscape.dart"><img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/canvas.gif" alt="The same landscape fits a changing canvas viewport while retaining its aspect ratio." width="486" /></a>
</p>

For a chart or a custom painter, add `fastvector_flutter` with `flutter pub add fastvector_flutter`. Use the controller as your `CustomPainter`'s `repaint` listenable, then call this helper from `paint`.

```dart
import 'package:fastvector_flutter/fastvector_flutter.dart';
```

```dart
void paintScene(Canvas canvas, Size size, FastSvgController controller) {
  final target = FlutterVectorCanvas(canvas);
  try {
    scene.draw(
      target,
      viewport: Rect2D.fromLTWH(0, 0, size.width, size.height),
      context: controller.toDrawContext(),
    );
  } finally {
    target.dispose();
  }
}
```

To budget decoded images separately from rendered SVG textures, pass a long-lived image cache to the widget. Call `images.clear()` when its owner is disposed.

```dart
final images = FlutterVectorImageCache(maxGpuBytes: 16 * 1024 * 1024);
FastSvg.string(xml, imageCache: images);
```

## Render without Flutter

<p align="center">
  <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fastsvg/demos/headless.gif" alt="The software renderer draws one sunset at 40 × 25, 80 × 50 and 160 × 100 pixels." width="486" />
</p>

For a Dart CLI or server, run `dart pub add fastsvg_core fastvector`. The [same scene API](https://github.com/definev/fastvector/blob/main/packages/fastsvg_core/README.md) can render raw, premultiplied BGRA pixels for thumbnails or image tests.

```dart
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';

Uint8List thumbnailPixels(String xml) {
  final backend = SoftwareVectorBackend();
  try {
    final surface = FastSvgDocument.parse(xml).renderToSurface(backend, 160, 100);
    try {
      return surface.copyBgraBytes();
    } finally {
      surface.dispose();
    }
  } finally {
    backend.dispose();
  }
}
```

## Interactive gallery

Run the [example app](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/README.md) from the repository root.

```sh
cd packages/fastsvg/example
flutter pub get
flutter run
```

| Explore | Try it |
| --- | --- |
| [Gallery](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/landscape.dart) | Scrub through sunset, move the clouds or hide the tower. |
| [Icons](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/icons.dart) | Switch palettes and stroke weights, then try the [icon wave](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/wave.dart). |
| [Archive](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/archive.dart) | Drag the divider to compare raster and vector at the same zoom. |
| [Playground](https://github.com/definev/fastvector/blob/main/packages/fastsvg/example/lib/demos/editor.dart) | Paste your own SVG, turn on strict mode and inspect diagnostics. |

[Migration guide](https://github.com/definev/fastvector/blob/main/packages/fastsvg/doc/migrating-from-flutter-svg.md) · [Architecture and benchmarks (Vietnamese)](https://github.com/definev/fastvector/blob/main/doc/fastsvg.md) · [Apache 2.0 license](https://github.com/definev/fastvector/blob/main/LICENSE)
