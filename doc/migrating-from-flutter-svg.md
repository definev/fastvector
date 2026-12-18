# Migrating from `flutter_svg`

Step-by-step guide for migrating existing Flutter apps from
`package:flutter_svg` to `package:fastsvg`.

---

## 1. Quick API Mapping

| `package:flutter_svg` | `package:fastsvg` | Notes |
| :--- | :--- | :--- |
| `SvgPicture.asset('assets/icon.svg')` | `FastSvg.asset('assets/icon.svg')` | Automatically shares compiled `FastSvgScene` & raster textures via `FastSvgSceneCache`. |
| `SvgPicture.asset('assets/icon.svg', package: 'pkg')` | `FastSvg.asset('assets/icon.svg', package: 'pkg')` | Resolves to `packages/pkg/assets/icon.svg`. |
| `SvgPicture.string(xml)` | `FastSvg.string(xml)` | Compiles synchronously; for repeated widgets reuse a `FastSvgScene` via `FastSvg.scene`. |
| `SvgPicture.memory(bytes)` | `FastSvg.memory(bytes)` | Compiles UTF-8 bytes; enforces `SvgLimits` by default. |
| `SvgPicture.network(url, headers: h)` | `FastSvg.network(url, headers: h)` | Coalesces concurrent fetches, cancels on dispose, enforces byte caps, and supports optional bounded LRU disk caching (`sourceCacheDirectory`) or custom `networkLoader`. |
| `SvgPicture.file(file)` | `FastSvg.file(file)` | Pre-checks `stat()` (size & `mtime`) before reading so subsequent loads invalidate stale cache entries after disk edits, and compiles cleanly on Web (reports `UnsupportedError` to `errorBuilder`). |
| `SvgPicture(AssetBytesLoader('icon.svg.vec'))` | `FastSvg.asset('icon.svg')` or `FastSvg.scene(scene)` | No build-time `.vec` step needed; call `FastSvg.precacheAsset(...)` for frame-0 rendering. |
| `colorFilter: ColorFilter.mode(c, BlendMode.srcIn)` | `tint: c` | Post-compositing `srcIn` tint without reparsing the SVG. |
| `theme: SvgTheme(currentColor: c)` | `currentColor: c` | Zero-reparse runtime color; auto-inherits `IconTheme.of(context).color` when the SVG uses `currentColor`. |
| `colorMapper: MyColorMapper()` | `tokens: {'--accent': c}`, `palette: ...`, or `controller: FastSvgController(...)` | Zero-reparse draw-time styling via CSS variables, `#id`/`.class` overrides, or SF-Symbols-style palettes. |
| `width` / `height` / `fit` / `alignment` | `width` / `height` / `fit` / `alignment` | Same layout semantics (`fit` defaults to `BoxFit.contain`, `alignment` to `Alignment.center`). |
| `matchTextDirection: true` | `matchTextDirection: true` | Mirrors both rendered output and `onTapNode` hit-test coordinates horizontally in RTL. |
| `placeholderBuilder` | `placeholderBuilder` | Rendered while `asset`, `network`, or `file` sources are loading. |
| `errorBuilder(context, error, stackTrace)` | `errorBuilder(context, error, retry)` | Built-in `retry` callback reloads the source cleanly. |
| `semanticsLabel` / `excludeFromSemantics` | `semanticsLabel` / `excludeFromSemantics` | Defaults to root `<title>` + `<desc>` text when not overridden. |

---

## 2. Common Migration Examples

### Monochrome & Themed Icons

In `flutter_svg`, changing `currentColor` via `SvgTheme` or swapping a
`ColorMapper` forces re-parsing / re-compiling the SVG picture. In `fastsvg`,
`currentColor`, `tint`, `tokens`, and `palette` are applied at draw time with
zero reparsing.

**Before (`package:flutter_svg`):**

```dart
SvgPicture.asset(
  'assets/icons/bell.svg',
  width: 24,
  height: 24,
  colorFilter: ColorFilter.mode(
    Theme.of(context).colorScheme.primary,
    BlendMode.srcIn,
  ),
);
```

**After (`package:fastsvg`):**

```dart
// Option A: Whole-icon monochrome tint (equivalent to BlendMode.srcIn)
FastSvg.asset(
  'assets/icons/bell.svg',
  width: 24,
  height: 24,
  tint: Theme.of(context).colorScheme.primary,
);

// Option B: SVG authored with fill="currentColor" or stroke="currentColor"
// Automatically inherits IconTheme.of(context).color, or pass currentColor:
FastSvg.asset(
  'assets/icons/bell.svg',
  width: 24,
  height: 24,
  currentColor: Theme.of(context).colorScheme.primary,
);
```

### Network SVGs with Loading, Retry & Disk Cache

**Before (`package:flutter_svg`):**

```dart
SvgPicture.network(
  'https://example.com/map.svg',
  width: 300,
  height: 200,
  headers: const {'Authorization': 'Bearer token'},
  placeholderBuilder: (_) => const CircularProgressIndicator(),
);
```

**After (`package:fastsvg`):**

```dart
FastSvg.network(
  'https://example.com/map.svg',
  width: 300,
  height: 200,
  headers: const {'Authorization': 'Bearer token'},
  sourceCacheDirectory: svgCacheDir.path, // Optional bounded native LRU disk cache
  placeholderBuilder: (_) => const CircularProgressIndicator(),
  errorBuilder: (_, error, retry) => GestureDetector(
    onTap: retry,
    child: const Text('Failed to load — tap to retry'),
  ),
);
```

`FastSvg.network` enforces `http`/`https`-only schemes, strips sensitive
headers (`Authorization`, `Cookie`) across cross-origin redirects, enforces
streaming byte caps (`compileOptions.limits.maxSourceBytes` by default),
coalesces concurrent requests across widgets, and cancels in-flight sockets
when all requesting widgets dispose. To plug in `package:http` or `dio`, pass a
custom `networkLoader:`.

### Replacing `ColorMapper` with CSS Variables, Palettes, or `FastSvgController`

`flutter_svg`'s `ColorMapper` runs during parsing and requires rebuilding the
picture whenever theme colors change. `fastsvg` supports CSS custom properties
(`var(--token, fallback)`), SF-Symbols-style palettes, and imperative `#id` /
`.class` overrides without reparsing or rebuilding parent widgets.

**Before (`package:flutter_svg`):**

```dart
SvgPicture.asset(
  'assets/illustrations/badge.svg',
  colorMapper: _ThemeColorMapper(isDark: isDark),
);
```

**After (`package:fastsvg`):**

```dart
// 1. Reactive CSS custom properties (zero reparse on theme switch)
FastSvg.asset(
  'assets/illustrations/badge.svg',
  tokens: {
    '--surface': isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
    '--accent': const Color(0xFF38BDF8),
  },
);

// 2. Multi-tone icons using SF-Symbols-style palette modes
FastSvg.asset(
  'assets/icons/weather.svg',
  palette: const FastSvgPalette.palette(
    primary: Color32(0xFF0EA5E9),
    secondary: Color32(0xFFF59E0B),
  ),
);

// 3. 120 FPS imperative updates (e.g., animations or interactive selections)
final controller = FastSvgController();
// ...
controller.batch(() {
  controller.setToken('--sky', skyColor);
  controller.setIdOverride(
    'tower',
    const FastSvgNodeOverride(visible: false),
  );
});

FastSvg.scene(
  scene,
  controller: controller,
  renderMode: FastSvgRenderMode.vector,
);
```

### Precaching & Sharing One Compiled Scene Across Lists

`FastSvg.asset` automatically shares compiled `FastSvgScene` instances through
`FastSvgSceneCache.instance`, so repeated icons in a `ListView.builder` already
parse once and share raster textures. For zero-placeholder frame-0 startup
icons (e.g. tab bars or splash screens), call `FastSvg.precacheAsset`:

```dart
await FastSvg.precacheAsset('assets/icons/star.svg');

// Subsequent widgets resolve synchronously on frame 0:
FastSvg.asset('assets/icons/star.svg', width: 24, height: 24);
```

`FastSvg.precacheNetwork` and `FastSvg.precacheFile` are also available.

---

## 3. Choosing a Rendering Mode

`FastSvg` exposes two render modes via `FastSvgRenderMode`:

| Mode | How it renders | Best for |
| :--- | :--- | :--- |
| `FastSvgRenderMode.raster` *(default)* | Rasterizes off the UI thread with FastVector's C11/NEON SIMD engine into a bounded LRU `ui.Image` cache (`FastSvgRasterCache.instance`) and draws one textured quad per frame. | Icon grids, scrollable lists, filter/mask/pattern-heavy illustrations, 90–120 Hz steady scrolling and pan/zoom. |
| `FastSvgRenderMode.vector` | Draws directly to Flutter's `Canvas` (Impeller/Skia) with backend-cached `ui.Path` objects. | Pinch-to-zoom viewports (`InteractiveViewer`), continuously animated sizes, or per-frame `FastSvgController` mutations. |

---

## 4. Key Behavioral Differences & Limitations

1. **No `<text>` / `<tspan>` / `<textPath>` rendering yet:**
   `fastsvg 0.1.0` targets icon, UI, and illustration SVGs without text
   shaping. If your SVGs contain `<text>` elements, convert text to paths
   (outlines) at export time, or keep `flutter_svg` for text-heavy SVGs until
   text support ships.
2. **Secure Static Mode & deterministic diagnostics:**
   By default (`SvgCompileOptions()`), `fastsvg` blocks DTD/XXE declarations,
   `<script>`, inline event handlers, and external `<image href="...">` URLs,
   and enforces `SvgLimits` (2 MiB source, depth 64, 50k expanded nodes, 200k
   segments).
   - In `SvgDiagnosticMode.tolerant` *(default)*, unsupported features are
     recorded on `scene.diagnostics` instead of being silently dropped without
     trace.
   - In `SvgDiagnosticMode.strict`, any diagnostic throws `SvgStrictException`
     — ideal for CI asset checks.
   - To allow external `<image>` references (non-`data:` URIs), opt in via
     `compileOptions: const SvgCompileOptions(allowExternalImageRefs: true)`
     and provide an `imageResolver:`.
3. **Broader static SVG fidelity (filters, patterns, CSS `<style>`, hit-test):**
   Compared to `flutter_svg`, `fastsvg` adds support for CSS `<style>` blocks
   and `var(--token)` variables, full `<pattern>` transforms and Figma image
   fills, nested `data:image/svg+xml` `<image>` elements, `<marker>`,
   `vector-effect="non-scaling-stroke"`, `paint-order`, richer `<filter>` DAGs
   (`feDropShadow`, `feFlood`, `feComposite`, `feColorMatrix`, `feBlend`), and
   accurate vector hit-testing via `onTapNode` on `FastSvg.*` widgets.
4. **Vector-graphics `.vec` binaries are not compatible:**
   `fastsvg` parses standard `.svg` XML directly (no `vector_graphics_compiler`
   build step required). Replace `AssetBytesLoader('foo.svg.vec')` with
   `FastSvg.asset('foo.svg')` or precompiled `FastSvgScene` instances.
5. **Custom cache & controller cleanup:**
   Default shared caches (`FastSvgSceneCache.instance`,
   `FastSvgRasterCache.instance`, `FlutterVectorImageCache.instance`) are
   managed automatically. Whenever you instantiate your own `FastSvgController`,
   call `dispose()` in your `State.dispose()`; for a custom
   `FastSvgRasterCache`, call `clear()`.
