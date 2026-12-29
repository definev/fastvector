## FastSVG 0.4.0 (`fastsvg_core 0.4.0`, `fastsvg 0.4.0`)

- Added CSS `@keyframes` compilation and timed scene rendering for supported transforms, opacity, stroke dash offsets, inset clips, colors, and stroke widths.
- Added Flutter autoplay and controller playback, host triggers, repeat, completion callbacks, and reduced-motion handling. Shared controllers synchronize attached widgets and their active timelines. (#120)

## FastSVG 0.3.0 (`fastsvg_core 0.3.0`, `fastsvg 0.3.0`)

### fastsvg_core 0.3.0
- Added optimal circular seam alignment and inclusive `[0..1]` loop sampling for open ↔ closed contour morphs, independent `nonZero` root-tree winding canonicalization, and scene-level rigid-block alignment across multi-layer icons.
- Added linear/radial gradient morphing (including gradient ↔ solid), LUT-accelerated premultiplied Oklab color interpolation, mid-morph `palette` / `idOverrides` / `classOverrides` / `<g id>` / `non-scaling-stroke` / `paint-order` / `mix-blend-mode` / `preserveAspectRatio` / zero-length round-dot support, and directional spring velocity projection (`snapshot(..., velocity: v)` → `projectedVelocity`).
- Generalized lossless plan-time piecewise-linear vertex compaction (`MorphPathPlan.compactForDraw`), fused single-pass zero-allocation `writeToPath`, eliminated per-layer closures and `tint` paint allocations, and pruned faint ghost layers during continuous retargeting (`peak_layers` 29 → 17).

### fastsvg 0.3.0
- **Breaking:** Renamed `AnimatedFastSvgMorph` to `AnimatedFastSvg`.
- Added `FastSvgSource` (`scene`, `string`, `memory`, `asset`, `file`, `filePath`, `network`), async auto-morphing constructors (`AnimatedFastSvg.asset`, `.file`, `.network`, `.memory`, `.source`), and controlled `FastSvgMorph.assets`, `.files`, `.networks`, `.sources`, and `.frames` backed by `FastSvgSceneCache`, `FastSvgCancelToken`, `placeholderBuilder`, and `errorBuilder` (with `retry`).
- Added `palette`, `idOverrides`, and `classOverrides` support to `AnimatedFastSvg` and `FastSvgMorph`, C1-continuous directional spring velocity projection on interruption/reversal, fixed-list `FastSvgMorphFrames` with `nearestIndex`/`drawAt`, and `updateTargetWorkDuration` on Android `FastSvgPlugin`.

## 2.2.1 (Workspace Release: `fastvector 0.2.3`, `fastvector_flutter 0.2.3`, `fastlottie_core 2.2.1`, `fastlottie 2.2.1`, `fastsvg_core 0.2.1`, `fastsvg 0.2.1`)

### SDK & Dependency Compatibility
- Lowered Dart SDK constraint from `^3.14.0` to **`^3.11.0`** across all 6 publishable packages and Flutter constraint from `>=3.50.0` to **`>=3.47.0`** across all Flutter packages (`fastvector_flutter`, `fastlottie`, `fastsvg`) to keep transitive `hooks`/`code_assets`/`native_toolchain_c` (`meta ^1.19.0`) dependency resolution clean on Flutter stable `3.47+`.
- Replaced Dart 3.12 private named parameters in `BitstreamStore`, `_RenderFastSvg`, `FastSvgMorphPlan._`, and `_DrawScratch` with standard named parameters + initializer lists (no public API changes).
- Replaced Dart 3.14 `Int32x4` helpers (`Int32x4.zero()`, `Int32x4.splat()`, `.anyTrue`, `.equal(...).allTrue`) in software rasterization and cache codecs with Dart 3.11-compatible equivalents, and upgraded software alpha-matte compositing (`compositing.dart`) to 64-bit `Uint64List` SWAR (`-6.8%` faster on 512×512 alpha-matte microbenchmark; end-to-end AOT parity within measurement noise).
- Relaxed `meta` (`^1.16.0`), `test` (`^1.25.15`), and `lottie` (`^3.3.1` dev_dependency) constraints for clean resolution across Flutter `3.47+`, added the required `FlutterFramework` dependency to `packages/fastlottie/ios/fastlottie/Package.swift` for iOS Swift Package Manager compatibility, formatted all packages to Dart 3.11 `dart_style`, and synced Android/iOS plugin versions to `2.2.1`.

## 2.2.0 (Workspace Release: `fastvector 0.2.2`, `fastvector_flutter 0.2.2`, `fastlottie_core 2.2.0`, `fastlottie 2.2.0`)

### FastLottie (`2.2.0`) & FastLottie Core (`2.2.0`)
- **Lottie Image Layers (`ty: 2`) (#116):** Full support for embedded base64 data URI images and dotLottie ZIP image assets (`PNG`, `JPEG`, `BMP`, `GIF`, `WebP`) in both DOM and UTF-8 streaming compilers, software rasterizer, and Flutter `Canvas` / Impeller, with `FastLottieComposition.hasImages` and GPU texture prewarming.
- **Lottie Spec Wave 2 (#117):**
  - Arbitrary track matte parent targeting (`tp`), including shared and hidden matte sources.
  - Auto-Orient along motion path (`ao: 1`) via analytical spatial Bézier tangents.
  - Gaussian Blur (`ef.ty: 29`, `ADBE Gaussian Blur 2`) and Drop Shadow (`ef.ty: 25` `ADBE Drop Shadow` with Shadow Only & layer style `sy.ty: 1`) across Flutter `Canvas`/Impeller and native C SIMD / Dart software rendering.
  - Animated Repeater (`rp`) with animated count, fractional offsets, and animated transform/opacity ramps.
  - Offset Path (`op`) shape modifier (Miter, Round, and Bevel joins with miter limit) for rectangles, ellipses, polystars, and arbitrary Bézier paths.
  - Timeline Markers (`LottieMarker`) parsed in both streaming and DOM compilers and exposed via `markers`, `marker(name)`, and `markerProgressRange(name)` on `LottieScene` and `FastLottieComposition`.
- **After Effects / Bodymovin strict-mode compatibility (#117):** Accept standard integer layer `hix`, 2D-equivalent `rz` when `rx`/`ry`/`or` are static zero, transparent solid layers (`sc: ""`), legacy `ADBE Fill` mask parameter `ty: 3`, `fillEnabled` on fills, disabled effects (`en: 0`/`false`), and non-visual AE control rigs (`ADBE * Control`, `Pseudo/*`). Raises strict `rlottie` corpus acceptance to `75/93` (`80.6%`).
- **Lossless Performance Optimizations (#116):** Opacity-based layer lifetime tightening, direct rotated precomp rendering (up to `12–15%` faster on rotated precomps), non-zero-origin image span blitting, redundant clip elision, and native zlib threshold tuning. Refreshed bundled `fastlottie_worker.js` and synced Android/iOS plugin versions to `2.2.0`.

### FastVector (`0.2.2`) & FastVector Flutter (`0.2.2`)
- Exported `image_sampler.dart` and `blurRadius` / `blurSurfaceInto` from `package:fastvector/fastvector.dart`, added `PixelVectorImage.nonZeroBounds`, and accelerated C11 image sampling with a fixed-point CLAMP bilinear fast path and ARM NEON RGBA→BGRA decode swizzling (#116).
- Added `FlutterVectorImageCache.touchGpuImage` (`O(1)` MRU promotion on draw), raised default cache budgets (`maxGpuBytes = 96 MiB`, `maxPixelBytes = 64 MiB`), and wired `onCacheMiss` on disposed `FlutterVectorImage` handles to prevent multi-animation carousel texture eviction flicker (#116).

## SVG morphing (#115)

### fastsvg_core 0.2.0

- Added contour sampling, path matching, and SVG scene morphing with `FastSvgMorphPlan`, reusable scratch buffers and snapshots for retargeting.
- Resting frames draw the original scenes. Intermediate frames use sampled geometry and approximate gradient colors. Images and patterns do not participate in the morph.
- Optimized straight strokes and projection during interpolation.

### fastsvg 0.2.0

- Added `FastSvgMorph` for animation-driven transitions and `AnimatedFastSvgMorph` for interruptible spring transitions. Both accept compiled scenes or SVG strings.
- Added spring presets and support for the system setting to disable implicit animations.
- Added `FastSvgMorphFrames` for prewarming and replaying discrete frames, and opt-in Android scheduling hints via `FastSvgMorphPerformanceHint`.

### fastvector 0.2.1

- Added the optional `VectorLineCanvas` interface for drawing a single stroked line without building a path.

### fastvector_flutter 0.2.1

- Implemented `VectorLineCanvas` in `FlutterVectorCanvas` using `Canvas.drawLine`.

## 2.1.1 (Workspace Release: `fastvector 0.2.0`, `fastvector_flutter 0.2.0`, `fastlottie_core 2.1.1`, `fastlottie 2.1.1`, `fastsvg_core 0.1.0`, `fastsvg 0.1.0`)

### New Packages
- **`fastsvg_core` (`0.1.0`) & `fastsvg` (`0.1.0`):** Pure-Dart SVG parser, Secure Static Mode sandbox, immutable scene compiler, Filter DAG, runtime styling (`FastSvgController`, CSS `var(--token)` tokens, SF-Symbols-inspired palettes, `#id`/`.class` overrides), vector hit-testing (`onTapNode`), and Flutter widgets with off-UI SIMD raster and direct vector modes (#84–#88, #96–#99, #107).

### FastVector (`0.2.0`) & FastVector Flutter (`0.2.0`)
- Changed `VectorPaint.shader` to `sealed class VectorShader?` (`VectorGradient` and `VectorImageShader`), added `VectorImage`, `PixelVectorImage`, `FlutterVectorImage`, `FlutterVectorImageCache`, packed SoA `DartVectorPath`, BT.709 SVG luminance matte, and full Porter-Duff blend modes (#83).
- Accelerated solid-rectangle fills, Gaussian blur, pooled scratch layers, NEON/SWAR gradients, polygon booleans, path buffer growth, `RleSpans.intersect`, and native coverage/tile buffers (#109, #110).
- Hardened contour range validation, software draw clipping, and failed image decode / offscreen recording cleanup (#94, #95), and refreshed the bundled `fastlottie_simd.wasm` asset.

### FastLottie (`2.1.1`) & FastLottie Core (`2.1.1`)
- Optimized UTF-8 streaming compilation, `O(1)` track sampling, scene graph layout, DOM compiler, visibility intervals, scene forking, and the software renderer (#111, #112).
- Fixed hidden `MergePaths` path preservation, solid-layer hex color validation/expansion, separate hardware surface job recovery, and deferred eviction repaints with evicted raster request redispatch (#90–#93).
- Refreshed interactive gallery showcase, benchmarks, and the bundled `fastlottie_worker.js` Web Worker asset (#100–#108).

## 2.1.0

### New APIs
- **Runtime styling & dotLottie v2 themes (`FastLottieStyle`, `LottieTarget`, `FlutterLottieTarget`):**
  - `FastLottieStyle({String? themeId, Iterable<LottieValue> values})` (with `FastLottieStyle.empty` and `.merge(other)`) to compose dotLottie v2 color themes and ordered runtime overrides.
  - `LottieTarget` selectors — `LottieTarget.slot(name)`, `LottieTarget.path(['Layer', '**', 'Fill 1'])` (with `*` and `**` wildcards), `LottieTarget.originalRgb(0xRRGGBB)`, and `const LottieTarget.all()` — paired with property builders (`rgb`, `gradientRgb`, `opacity`, `multiplyOpacity`, `strokeWidth`, `rotation`, `rotateBy`, `positionXY`, `translateXY`, `scaleXY`, `scaleBy`, and `*Keyframes` variants via `LottieKeyframe<T>`).
  - `FlutterLottieTarget` extension adding Flutter-native units on `LottieTarget`: `color(Color)`, `position(Offset)`, `translate(Offset)`, and `scale(Offset)`.
  - Live restyling without reloading or restarting playback: `style:` parameter on `FastLottie.asset`, `FastLottie.bytes`, and `FastLottie.network`, plus `FastLottieComposition.withStyle([style])`, `FastLottieComposition.bindings` (`Iterable<LottieBinding>`), and `FastLottieComposition.sharesAnimationWith(other)`.
- **dotLottie v1/v2 bundle inspection & selection (`DotLottieManifest`, `FastLottieOptions`):**
  - `DotLottieManifest.fromBytes(bytes)` exposing `animationIds`, `defaultAnimationId`, `themeIds`, `initialThemes`, and `themeIdsFor(animationId)` without compiling a scene.
  - `FastLottieOptions` additions: `animationId`, `style`, `indexProperties`, and `withStyle(...)`.
  - `decodeLottieBytes(bytes, {animationId, themeId, maximumBytes})` in `package:fastlottie/decoding.dart`.
- **Modular standalone packages:**
  - `fastvector` (`0.1.0`): platform-neutral 2D vector canvas, geometry/boolean ops, software scanline rasterizer, and optional C/FFI + Wasm SIMD kernels.
  - `fastvector_flutter` (`0.1.0`): `FlutterVectorBackend`, `FlutterVectorCanvas`, `FlutterPixelBridge`, and bundled Wasm loader (`ensureFastVectorWasmReady`).
  - `fastlottie_core` (`2.1.0`): headless pure-Dart Lottie/dotLottie/TGS decoding, compilation, software rendering (`LottieScene`, `FastLottieSoftwareSession`), and frame caching.

### Features
- Load dotLottie v1/v2 bundles directly from assets, bytes, or URLs. Select a vector animation with `FastLottieOptions.animationId` or list IDs and compatible themes with `DotLottieManifest.fromBytes` (#63, #66). Image layers and state machines remain unsupported.
- Apply static and keyframed dotLottie v2 Color rules to solid fills and strokes. Use `FastLottieStyle` for color, gradient, opacity, stroke width, and transform overrides in JSON, TGS, and dotLottie (#67, #68). Indexing for path and original-color selectors is opt-in (`FastLottieOptions.indexProperties`).
- Change themes and slot colors without reloading the source or restarting playback. Use `FastLottieComposition.withStyle` for independent variants of one compiled animation.
- Render animated Round Corners and static Repeaters in software and on Flutter Canvas (#67).

### Architecture & Performance
- Extracted the rendering engine and headless Lottie pipeline into modular packages: `fastvector`, `fastvector_flutter`, and `fastlottie_core` (#48).
- **Android zero-copy `HardwareBuffer` FFI-JNI pipeline (`#75`):** Added the Android `FastLottiePlugin` (`dev.fastlottie`, `fastlottie_surface_jni.c`) to stream rasterized frames straight into `FlutterTexture` without `decodeImageFromPixels` copies, backed by the shared native C frame cache in `fastlottie_core` and stress root-cause fixes across `FastLottieRasterCache`, `FastLottiePictureCache`, `FastLottiePlayer`, and widgets.
- **iOS zero-copy `CVPixelBuffer` / `IOSurface` FFI pipeline (`#78`):** Added the iOS `FastLottiePlugin` (CocoaPods + Swift Package Manager, iOS 15+) with a 3-slot `IOSurface`-backed `CVPixelBuffer` ring, `(w, h)` LIFO surface pooling and idle trimming, unified `HardwareSurfaceBridge`, and a Mini-Strip guard in `player.draw()`.
- Accelerated software rendering and playback with span-based gradient shading, bounded layers with reusable blur scratch, fused rectangular clips, reusable path/boolean scratch buffers, short interior edge & ARM64 fixed-point optimizations, static stroke outline reuse, and held-frame picture/image sharing (#50–#65).
- Hardened native C kernels, FFI/Wasm lifecycle, geometry, and compositing, plus gradient decoding, single-point stroke preservation, and Wasm initialization retry (#49, #72).
- Updated release benchmarks with Android Pixel 7a and iPhone 16 on-screen S1–S5 stress harnesses (`doc/benchmarks.md`) and refreshed package documentation & examples (#73, #74, #76, #79, #81).

## 2.0.0

### Breaking Changes
- **Unified `FastLottieRenderMode` across widgets and `FastLottiePlayer`:**
  - Removed the 8 legacy per-parameter render options (`usePipeline`, `rasterCache`, `rasterMode`, `pictureCache`, `cache`, `resolutionScale`, `maximumFrameRate`, `useFrameRate`) from `FastLottie`, `FastLottieAsset`, `FastLottieBytes`, `FastLottieNetwork`, and `FastLottie.network`, replacing them with a single `mode` parameter (default: `const FastLottieRenderMode.raster()`).
  - Updated `FastLottiePlayer` to accept `FastLottiePlayer(composition, {FastLottieRenderMode mode = const FastLottieRenderMode.vector()})` instead of individual cache/mode parameters. Passing `FastLottieRenderMode.raster()` or `FastLottieRenderMode.poster()` without an explicit `cache` acquires the default shared raster cache and releases it on `player.dispose()`.
  - Renamed the cache parameter on `FastLottieRenderMode.raster(cache: ...)` and `FastLottieRenderMode.poster(cache: ...)` from `rasterCache` to `cache`, moved `useFrameRate` into `FastLottieRenderMode.vector(cache: ..., pictureCache: ..., useFrameRate: true)`, and added value equality (`==` / `hashCode`) to all render modes.
  - Removed the `FastLottieRasterMode` enum (replaced by `FastLottieRenderMode.poster(...)` and `player.isPoster`). `FastLottieView` and `FastLottiePlayer.draw` retain their `useFrameRate` parameter.
- **Minimum SDK bump (`#35`):** Raised Dart SDK constraint from `^3.13.0` to `^3.14.0` and Flutter constraint from `>=3.47.1` to `>=3.50.0` to support Dart 3.14 SIMD/SWAR hot-loop vectorization and unsafe bounds-check/interrupt elision pragmas.
- **Internal hook helper relocated (`#25`):** Moved `hook/c_library.dart` to `lib/src/platform/c_library.dart` to conform to Dart Native Assets pub packaging rules.

#### Migration Guide (1.x → 2.0.0)

1. Upgrade your toolchain to **Dart `^3.14.0`** / **Flutter `>=3.50.0`**.
2. Replace removed per-parameter render options with `mode: FastLottieRenderMode.*`:

| 1.x | 2.0.0 |
| :--- | :--- |
| `FastLottie(..., rasterCache: c, resolutionScale: 0.5, maximumFrameRate: 30)` | `FastLottie(..., mode: FastLottieRenderMode.raster(cache: c, resolutionScale: 0.5, maximumFrameRate: 30))` |
| `FastLottie(..., rasterCache: c, rasterMode: FastLottieRasterMode.poster)` | `FastLottie(..., mode: FastLottieRenderMode.poster(cache: c))` |
| `FastLottie(..., usePipeline: false, pictureCache: p, cache: lim, useFrameRate: false)` | `FastLottie(..., mode: FastLottieRenderMode.vector(pictureCache: p, cache: lim, useFrameRate: false))` |
| `FastLottie(..., usePipeline: false, cache: FastLottieCache.none)` | `FastLottie(..., mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none))` |
| `FastLottiePlayer(comp, rasterCache: c, rasterMode: FastLottieRasterMode.poster)` | `FastLottiePlayer(comp, mode: FastLottieRenderMode.poster(cache: c))` |
| `FastLottiePlayer(comp, cache: FastLottieCache.none)` | `FastLottiePlayer(comp, mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none))` |
| `player.rasterMode == FastLottieRasterMode.poster` | `player.isPoster` |

*(Passing `FastLottieRenderMode.raster()` or `FastLottieRenderMode.poster()` without `cache` to `FastLottiePlayer` automatically acquires the default shared raster cache and releases it when `player.dispose()` is called.)*

### Features & API
- **Lenient Lottie compilation (`#27`):** Added `FastLottieCompliance` (`strict` default, `lenient` opt-in) on `FastLottieOptions`, `FastLottieWarning`, and `FastLottieComposition.warnings` so callers can accept extra document metadata, empty font lists, layer `hix` metadata, and unsupported optional layer effects while inspecting omitted JSON paths. Extended the Web Worker wire protocol with a dedicated lenient registration opcode (`_registerLenientScene`) for safe fallback on older worker bundles.
- **Opt-in multi-frame loop coverage cache (`#36`):** Added `retainLoopCoverage` (default `false`) and `loopCoverageByteBudget` parameters to `FastLottieSoftwareSession` (`package:fastlottie/testing.dart`) and `RasterWorkspace` to opt into multi-frame loop coverage caching (2–4 MiB default budget) without regressing baseline memory usage.

### Performance & Engine
- **Flat scene graph & precomp inlining (`#29`, `#30`):** Added `_FlatScene` compiled flat draw stream with topologically sorted transform table (`parentIdx < i`), static group folding (`97.6%` of groups folded, `-75.5%` Tier C `canvas.save()` calls), non-drawable layer skipping, axis-aligned precomp inlining, and an `O(1)`-cursor timeline visibility interval index for staggered scenes (`>= 24` top-level blocks). Verified 100% bit-exact across 4,740 frames / 1,185 corpus files without changing `contentKey`.
- **Zero-copy transformed native solid fill kernel (`#31`):** Added `fl_dense_raster_solid_xform_borrowed` in `native/fastlottie_coverage.c` (with FFI/stub/Wasm bindings) to transform cached static leaf polylines directly into 24.8 fixed-point edges and NEON/SSE2 solid span fills in a single leaf FFI call, eliminating Dart-side `PolyPath.appendTransformed()` copies.
- **Dart 3.14 SIMD, SWAR & pragma vectorization (`#35`):** Vectorized hot loops across `lottie_json_reader.dart` (SWAR `Uint64List` expression scanning), `track.dart`, `scanline_rasterizer.dart`, `software_scene.dart`, `swar_blender.dart`, `raster_geometry.dart`, and cache codecs (`flq.dart`, `lz4.dart`, `rle32.dart`, `cache_codec_stub.dart`, `cache_codec_io.dart`, plus fast `bytesEqualU8` byte comparison in `FastLottie.bytes`) using Dart 3.14 SIMD/SWAR and `@pragma('vm:unsafe:no-bounds-checks')` / `@pragma('vm:unsafe:no-interrupts')`. Improves Pure Dart 1T software rendering by up to `1.17×` (`456.4 µs` → `390.2 µs` at `512×512`) and FFI 1T uncached by up to `1.06×`.
- **Dynamic gradient LUT cache & native scanline hot-loop opts (`b3aeb1d`):** Added per-scene dynamic gradient LUT caching and optimized native scanline edge stepping (`fl_mark_row`, exact quotient/remainder `FLStep`).

### Bug Fixes & Platform Hygiene
- **Flutter Web stable compatibility (`#23`):** Switched isolate conditional imports in `composition.dart`, `raster_browser_stub.dart`, `raster_worker.dart`, and `worker_pool.dart` from `dart.library.isolate` to `dart.library.io`.
- **Pub packaging & Web cache guard (`#25`, `#27`):** Added local `.fvm`/`.vscode` ignores to `.pubignore` and guarded `FLQ` RAM codec paths on Web.
- **Memory regression fix (`#36`):** Reverted multi-frame loop coverage caching to opt-in (`retainLoopCoverage: false` by default) and fixed per-entry byte accounting in `RasterWorkspace`.

### Benchmarks & Documentation
- **Standardized 4-way software renderer benchmark suite (`4e1d0e8`):** Added `benchmark/` harnesses comparing `fastlottie` (FFI 1T uncached, opt-in retained coverage, Pure Dart 1T, and `medz/dartc`) against `ThorVG 1.2`, `Telegram rlottie`, and `tlottie (Rust)` across 16 fixtures (6 core JSON + 10 Telegram TGS) at `128×128`, `256×256`, and `512×512` with verified 4-way visual parity (`benchmark/results/report.md`).
- **Expanded Dartdoc topics & repository guides (`#24`, `#28`, `#33`):** Added `dartdoc_options.yaml` and topic guides (`doc/user-guide.md`, `doc/choosing-a-mode.md`, `doc/supported-features.md`, `doc/migrating-from-lottie.md`), updated `doc/architecture.md` and `doc/data-layout.md`, and documented Web asset regeneration policy in `AGENTS.md`.

## 1.1.0

### Rendering & Widgets
- Replace `CustomPaint` + implicit `RepaintBoundary` wrappers with a dedicated `LeafRenderObjectWidget` (`_RenderFastLottie`), eliminating per-build painter allocations, deferring raster work strictly to `paint`, and adding size-keyed frame memoization for smooth scrolling.
- Add `repaintBoundary` (default `false`), `semanticLabel`, and `excludeFromSemantics` options to `FastLottie`, `FastLottie.asset`, `FastLottie.bytes`, `FastLottie.network`, and `FastLottieView`.
- Reuse decoded compositions in `FastLottie.bytes` across rebuilds with equal byte payloads, and harden shared-clock lifecycle across `deactivate`/`activate`, hidden playback, and offscreen subtrees.
- Preserve `FilterQuality.high` instead of clamping to `FilterQuality.medium`.

### Performance & Caching
- Crop raster strips to tight union bounding boxes with exact slot compaction and zero-texture allocation for blank strips.
- Add decoupled cropped-frame `FLQ` and `FLR32` L1 RAM codecs with canonical fingerprints, native C cache acceleration, and `.flcache` versioning/append fixes.
- Reduce tail latency across UI, decoding, and rasterization: eager texture drain, direct `decodeImageFromPixels` dispatch, NEON `blend_rect` specialization, zero-copy single-chunk gzip decompression, WasmGC / JS Web Worker hot-path optimizations, and reduced genericity overhead.
- Harden `FastLottieRasterCache` lifecycle with lazy binding-observer attachment, post-paint byte-budgeted image disposal (`disposalBatchSize` default `16`), worker crash recovery, and configurable `FastLottieRasterCache.defaultIdleGracePeriod` (5s in apps, `Duration.zero` in tests) plus `FastLottieRasterCache.disposeIdleDefaultCache()`.

### Visual Correctness & Safety
- Add pure-Dart 2D polygon boolean kernel for stroked `MergePaths` and `TrimPaths`.
- Fix BT.601 premultiplied luminance and blend-mode isolation for Luma Mattes, precomposition blend isolation, Inner Shadow 32-bit shift sign-extension on JS, gradient rendering, and `Float32` easing bounds.
- Harden untrusted input and native/Wasm boundaries: prefix-free 128-bit `contentKey` (FLK2), JSON/group nesting limits, frame-span and 200k compiler command budgets, raster dimension bounds, `dst_len` checks across FFI/Wasm kernels, and NaN/Inf subdivision guards.

### Network, Web & API Hygiene
- Add Web network loading, cross-origin Web Worker blob-shim fallback, versioned Wasm/Worker assets with clean Dart fallback on ABI mismatch, request coalescing in `FastLottieComposition.loadNetwork`, and bounded `.flbin` LRU source disk caching (`maximumSourceCacheBytes` and `FastLottieComposition.defaultMaximumNetworkDiskBytes`).
- Move internal debug/benchmark exports (`FastLottieSoftwareSession`, `debugRenderSoftwareFrame`, `debugForkRasterScene`, `debugTakePreparedRasterScene`) out of `package:fastlottie/fastlottie.dart` into `package:fastlottie/testing.dart`, and remove legacy `FLM1` scene snapshots and tile playback plumbing.

## 1.0.0

- Organize renderer internals by responsibility and split the public entry
  point into focused libraries. Imports from `package:fastlottie/src/` need
  the new paths. The `fastlottie.dart` and `decoding.dart` entry points keep
  their exports.

- Add `FastLottie.asset` and `FastLottie.bytes` loading widgets with placeholder,
  error and retry builders. Share playback configuration and source lifecycle
  with the network widget; asset loading follows `DefaultAssetBundle`.
- Report invalid raster settings by parameter name, reject oversized prepared
  images before allocation, and remove unused frame-index aliases.

- Unify ping-pong and mini-strip configuration as `FastLottieRasterCache` with
  `framesPerStrip`: null selects adaptive strips, 1 selects single frames, and
  larger values select fixed strip sizes. Replace the strategy enum and named
  factories with this setting, and rename `pingPongSwaps` to `bufferSwaps`.
  Migrate `.pingPong(...)` to `(framesPerStrip: 1, ...)`, `.miniStrip(...)` to
  `(...)`, and `stripFrames` to `framesPerStrip`. The unnamed constructor now
  defaults to adaptive strips, matching the widget's existing default pipeline.

- Compare vector cache limits and compile options by value so equivalent widget
  settings retain their player state.
- Retain and dispose the FastLottieView repaint notifier with its widget state;
  reload network compositions when the response byte limit changes.

- Split software rasterization into focused parts and use named payload fields
  for Dart worker messages while preserving the version 3 browser wire format.
- Enforce import ordering and unawaited-future checks, with documentation checks
  on the public library entry points and their parts.

- Shared raster playback uses double-buffered ping-pong caching, worker
  rasterization and compressed RAM/disk storage.
- Precompositions support stretch and time remapping. Solid layers are supported.

- Schedule frames from live consumer sample rates; suppress duplicate
  painter samples, preserve fractional sampling, remove duplicate grid boundaries
  and avoid repeated raster admission scans while budget remains pinned/full.

- Prepare first-player state/static flags on decoding workers; lazy player scenes
  avoid graph forks on shared raster hits. Skip expression path allocation for
  expression-free layers.

- Animated skew/axis, compiled content-property expression references and Layer
  Control support.

- TGS/gzip detection, native background UTF-8 decode/compile and shared compiled
  templates; creating a player no longer recompiles the JSON model.
- Precomp, spatial position, nonuniform stroke and linear/radial gradient support.
- Trim paths (simultaneous/individual), animated stroke dashes, four adjacent
  matte modes, reversed rectangles and closure-changing morphs following rlottie.
  Pixel checks use a differential TGS suite and an optional native rlottie oracle.

- Raster preparation accepts logical sizes and an explicit device pixel ratio,
  rounds physical allocations up without stretching fractional content, and
  accounts for the actual pixel allocation in its memory budget.

## 0.1.0

- Compiled 2D shape renderer with temporal easing, path morphing, fill/stroke,
  nested groups, parenting, and explicit unsupported-feature diagnostics.
- Bounded vector picture cache and optional budgeted raster prewarming.
- Animation-driven widgets, asset loading, source FPS and subframe playback.
- Opt-in Float32x4 morph interpolation; scalar remains the default.
- Differential tests against lottie 3.8.2 and release benchmark harness.

- Add complete-loop texture atlases with cooperative preparation, exact RGBA
  accounting, cancellation and shared playback.
