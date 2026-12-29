## 0.4.0

- Play supported CSS `@keyframes` in `FastSvg`, with autoplay, host triggers, reduced-motion handling, playback speed, repeat, and completion callbacks.
- Add `FastSvgController` playback, pause, seek, stop, and reset controls. Shared controllers advance once per frame and coordinate active animation durations across attached widgets.
- Update the `fastsvg_core` dependency to `^0.4.0`.

## 0.3.0

- **Breaking:** Renamed `AnimatedFastSvgMorph` to `AnimatedFastSvg`.
- Added `FastSvgSource` sealed union (`scene`, `string`, `memory`, `asset`, `file`, `filePath`, `network`) and async auto-morphing constructors `AnimatedFastSvg.asset`, `AnimatedFastSvg.file`, `AnimatedFastSvg.network`, `AnimatedFastSvg.memory`, and `AnimatedFastSvg.source` backed by `FastSvgSceneCache`, `FastSvgCancelToken`, `placeholderBuilder`, and `errorBuilder` (with `retry`).
- Added `FastSvgMorph.assets`, `FastSvgMorph.files`, `FastSvgMorph.networks`, `FastSvgMorph.sources`, and `FastSvgMorph.frames` for controlled transitions across all source types and discrete frame caches.
- Added `palette`, `idOverrides`, and `classOverrides` runtime styling support to `AnimatedFastSvg` and `FastSvgMorph` so overrides no longer pop at `t = 0` or `t = 1`.
- Enabled C1-continuous directional spring velocity projection across mid-flight interruptions and direction reversals in `AnimatedFastSvg`.
- Optimized `FastSvgMorphFrames` with fixed-length `List<ui.Picture?>` storage, zero-offset fast path, and `nearestIndex` / `drawAt` helpers; updated Android `FastSvgPlugin` to call `updateTargetWorkDuration` instead of recreating active ADPF hint sessions.

## 0.2.1

- Lowered Dart SDK constraint from `^3.14.0` to `^3.11.0` and Flutter constraint from `>=3.50.0` to `>=3.47.0`.
- Replaced Dart 3.12 private named parameters in `_RenderFastSvg` with standard named parameters + initializer lists.
- Updated dependencies to `fastsvg_core: ^0.2.1`, `fastvector: ^0.2.3`, and `fastvector_flutter: ^0.2.3`, and formatted sources to Dart 3.11 `dart_style`.

## 0.2.0

- Added `FastSvgMorph` for animation-driven transitions and `AnimatedFastSvgMorph` for interruptible spring transitions. Both accept compiled scenes or SVG strings.
- Added spring presets and support for the system setting to disable implicit animations.
- Added `FastSvgMorphFrames` for prewarming and replaying discrete frames, and opt-in Android scheduling hints via `FastSvgMorphPerformanceHint`.

## 0.1.0

### New APIs
- **Flutter widgets (`package:fastsvg/fastsvg.dart`):** `FastSvg.asset` (with `package:` support), `FastSvg.network`, `FastSvg.file` (Web-safe conditional export), `FastSvg.string`, `FastSvg.memory`, and `FastSvg.scene` (re-exporting `package:fastsvg_core/fastsvg_core.dart`).
- **Scene caching, precaching & UX:** `FastSvgSceneCache` (bounded shared LRU with concurrent load coalescing and `stat()` `mtime`/size change detection for files), `FastSvg.precacheAsset` / `precacheNetwork` / `precacheFile`, `placeholderBuilder`, `errorBuilder` (with `retry` callback), and `matchTextDirection` (RTL mirroring for both rendering and `onTapNode` hit-testing).
- **Render modes (`FastSvgRenderMode`):** `raster` (default off-UI C11/NEON SIMD rasterization into a bounded shared `ui.Image` LRU cache) and `vector` (direct Impeller/Skia `Canvas` drawing with backend-cached `ui.Path` geometry).
- **Imperative runtime styling:** `FastSvgController` (`setToken`, `setTokens`, `setIdOverride`, `setClassOverride`, `setPalette`, `setCurrentColor`, `setTint`, `setStrokeWidthScale`, and `batch`) triggering direct repaints without reparsing XML or rebuilding parent widgets.
- **Interactive hit-testing & image resolution:** `onTapNode` on `FastSvg.*` widgets for accurate path/stroke hit detection, `FastSvgImageResolver` for opt-in external `<image>` resolution, and `FastSvgRasterCache` for custom cache budgets.

### Highlights
- Initial release of `fastsvg`, powered by `fastsvg_core` and `fastvector_flutter`.
- Delivers smooth 90–120 FPS on-screen pan/zoom rendering on macOS and Android with zero per-frame Impeller path tessellation in `raster` mode, synchronized worker scene caches (#99), and accurate hit-testing for resolved images without explicit dimensions (#98), while maintaining CPU ↔ Flutter parity across gradients, masks, filters, `<image>`, and `<pattern>`.
- Automatic accessibility label extraction from root `<title>` and `<desc>` elements, overridable via `semanticsLabel` and `excludeFromSemantics`.
