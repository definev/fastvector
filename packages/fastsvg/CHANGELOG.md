## 0.1.0

### New APIs
- **Flutter widgets (`package:fastsvg/fastsvg.dart`):** `FastSvg.asset` (with `package:` support), `FastSvg.network`, `FastSvg.file` (Web-safe conditional export), `FastSvg.string`, `FastSvg.memory`, and `FastSvg.scene` (re-exporting `package:fastsvg_core/fastsvg_core.dart`).
- **Scene caching, precaching & UX:** `FastSvgSceneCache` (bounded shared LRU with concurrent load coalescing and `stat()` `mtime`/size change detection for files), `FastSvg.precacheAsset` / `precacheNetwork` / `precacheFile`, `placeholderBuilder`, `errorBuilder` (with `retry` callback), and `matchTextDirection` (RTL mirroring for both rendering and `onTapNode` hit-testing).
- **Render modes (`FastSvgRenderMode`):** `raster` (default off-UI C11/NEON SIMD rasterization into a bounded shared `ui.Image` LRU cache) and `vector` (direct Impeller/Skia `Canvas` drawing with backend-cached `ui.Path` geometry).
- **Imperative runtime styling:** `FastSvgController` (`setToken`, `setTokens`, `setIdOverride`, `setClassOverride`, `setPalette`, `setCurrentColor`, `setTint`, `setStrokeWidthScale`, and `batch`) triggering direct repaints without reparsing XML or rebuilding parent widgets.
- **Interactive hit-testing & image resolution:** `FastSvg(onTapNode: ...)` for accurate path/stroke hit detection, `FastSvgImageResolver` for opt-in external `<image>` resolution, and `FastSvgRasterCache` for custom cache budgets.

### Highlights
- Initial release of `fastsvg`, powered by `fastsvg_core` and `fastvector_flutter`.
- Delivers 90–120 FPS on-screen rendering on macOS and Android with lower GPU memory and zero per-frame Impeller path tessellation in `raster` mode, while maintaining full CPU ↔ Flutter parity across gradients, masks, filters, `<image>`, and `<pattern>`.
- Automatic accessibility label extraction from root `<title>` and `<desc>` elements, overridable via `semanticsLabel` and `excludeFromSemantics`.
