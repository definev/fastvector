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
