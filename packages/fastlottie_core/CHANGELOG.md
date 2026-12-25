## 2.2.1

- Lowered Dart SDK constraint from `^3.14.0` to `^3.11.0`, relaxed `meta` to `^1.16.0` and `test` dev_dependency to `^1.25.15`, and updated `fastvector` dependency to `^0.2.3`.
- Replaced Dart 3.12 private named parameter syntax in `BitstreamStore` and Dart 3.14 `Int32x4.zero()` / `.anyTrue` in `cache_codec_stub.dart` with Dart 3.11-compatible equivalents.
- Formatted sources to match Dart 3.11 `dart_style`.

## 2.2.0

### New Features
- **Lottie Image Layers (`ty: 2`) (#116):** Full support for embedded base64 data URI images and dotLottie ZIP bundled images (`PNG`, `JPEG`, `BMP`, `GIF`, `WebP`) in both DOM and streaming compilers and software rendering.
- **Arbitrary Track Matte (`tp`) & Auto-Orient (`ao: 1`) (#117):** Non-adjacent, shared, and hidden matte source layers via `tp`, plus analytical spatial Bézier tangent alignment for `ao: 1`.
- **Gaussian Blur (`ef.ty: 29`) & Drop Shadow (`ef.ty: 25` & `sy.ty: 1`) (#117):** Full static and animated blur and drop shadow (including Shadow Only and layer style `sy.ty: 1`) using C SIMD / Dart software blur and `VectorCanvas.saveBlurLayer`.
- **Animated Repeater (`rp`) & Offset Path (`op`) (#117):** Runtime animated repeater count, fractional offsets, and animated transform/opacity ramps, plus full Offset Path (`op`) expansion/contraction with Miter, Round, and Bevel joins.
- **Timeline Markers (`LottieMarker`) (#117):** Parsed in both streaming and DOM compilers and exposed via `LottieScene.markers`, `marker(name)`, and `markerProgressRange(name)`.

### Compatibility & Performance
- **AE/Bodymovin strict-mode compatibility (#117):** Accept standard integer layer `hix`, 2D-equivalent `rz` when `rx`/`ry`/`or` are static zero, transparent solid layers (`sc: ""`), legacy `ADBE Fill` mask param `ty: 3`, `fillEnabled` on fills, disabled effects (`en: 0`/`false`), and non-visual AE control rigs (`ADBE * Control`, `Pseudo/*`).
- **Lossless optimizations (#116):** Opacity-based layer lifetime tightening, direct rotated precomp rendering, non-zero-origin image span blitting, redundant clip elision, and native zlib inflate threshold tuning.
- Updated `fastvector` dependency to `^0.2.2`.

## 2.1.1

### Performance
- Optimized the UTF-8 streaming compiler and `O(1)` track sampling (#112).
- Optimized scene graph layout, DOM compiler, visibility intervals, scene forking, and the software renderer (#111).

### Bug Fixes & Dependencies
- Preserved input paths when a `MergePaths` modifier is hidden (#90).
- Validated and expanded 3-digit / malformed solid-layer hex colors (#91).
- Updated `fastvector` dependency to `^0.2.0` and adapted scene gradient dispatch to `sealed class VectorShader`.

## 2.1.0

### New APIs
- **Headless Lottie / dotLottie / TGS pipeline (`package:fastlottie_core/fastlottie_core.dart`, `decoding.dart`, `playback.dart`, `network.dart`):**
  - `LottieScene` / `RasterScene`, `RasterWorkspace`, `renderSceneSoftware`, and `FastLottieSoftwareSession` for compiling and rendering Lottie JSON, dotLottie v1/v2, and Telegram `.tgs` animations in pure Dart without Flutter.
  - `DotLottieManifest.fromBytes(bytes)` (`animationIds`, `defaultAnimationId`, `themeIds`, `initialThemes`, `themeIdsFor`) and `decodeLottieBytes(bytes, {animationId, themeId, maximumBytes})`.
  - **Runtime styling & property binding:** `FastLottieStyle` (`themeId`, `values`, `.merge`), `LottieTarget` (`slot`, `path`, `originalRgb`, `all`), `LottieValue`, `LottieKeyframe<T>`, `LottieProperty`, `LottieOperation`, `LottieSelector`, `LottieBinding`, `LottieScene.withStyle`, `LottieScene.bindings`, `LottieScene.sharesAnimationWith`, and `FastLottieOptions` (`animationId`, `style`, `indexProperties`, `compliance`).
  - **Networking & worker execution:** `LottieNetworkLoader`, `FastLottieCancelToken`, `runInCompilePool`, and `WorkerPool`.

### Highlights
- Initial standalone release of `fastlottie_core`, extracted from `fastlottie` and aligned with `fastlottie` `2.1.0`.
- Support for animated Round Corners and static Repeaters.
- Frame caching (`FLQ`, `FLR32`, `LZ4` + native C cache acceleration via Dart Native Assets hooks), network fetching/coalescing, and isolate/browser worker pools.
- Shared native C frame cache (`fl_shared_cache.c`, `shared_native_cache_io.dart`) with cross-isolate deduplication and direct zero-copy handoff to Android/iOS hardware surfaces, along with `BitstreamCache`, `RasterWorker`, and `WorkerPool` stress-hardening fixes (#75, #78).
