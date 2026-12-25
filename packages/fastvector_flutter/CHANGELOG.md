## 0.2.3

- Lowered Dart SDK constraint from `^3.14.0` to `^3.11.0` and Flutter constraint from `>=3.50.0` to `>=3.47.0`.
- Updated `fastvector` dependency to `^0.2.3` and formatted sources to Dart 3.11 `dart_style`.

## 0.2.2

- Added `FlutterVectorImageCache.touchGpuImage` for `O(1)` MRU promotion of actively drawn textures and raised default cache budgets (`maxGpuBytes = 96 MiB`, `maxPixelBytes = 64 MiB`) (#116).
- Invoked `onCacheMiss` in `FlutterVectorCanvas` when a cached `FlutterVectorImage` has been disposed, preventing eviction flicker in multi-animation carousels (#116).
- Updated `fastvector` dependency to `^0.2.2`.

## 0.2.1

- Implemented `VectorLineCanvas` in `FlutterVectorCanvas` using `Canvas.drawLine`.

## 0.2.0

### New APIs
- **Image & pattern bridge:** `FlutterVectorImage` and `FlutterVectorImageCache` (bounded LRU GPU texture cache with pin/unpin lifecycle and deferred post-frame disposal).
- **`FlutterVectorCanvas` parity:** Implemented `drawImageRect`, `renderOffscreenImage`, `VectorImageShader` (`ui.ImageShader`), `VectorGradient.transform` / `focalRadius`, BT.709 SVG luminance matte, and full Porter-Duff blend modes.

### Bug Fixes & Assets
- Released failed async image decodes and offscreen `PictureRecorder` recordings cleanly, and made encoded image cache keys use JS-safe 32-bit FNV-1a multiplication (#95).
- Rebuilt the bundled `fastlottie_simd.wasm` WebAssembly SIMD kernel to include the `fastvector 0.2.0` C kernel optimizations.

### Dependencies
- Updated `fastvector` constraint to `^0.2.0`.

## 0.1.0

### New APIs
- **Flutter Canvas backend (`package:fastvector_flutter/fastvector_flutter.dart`):** `FlutterVectorBackend`, `FlutterVectorCanvas`, and `FlutterCanvasSurface` to draw `fastvector` paths, gradients, blends, clips, and blur layers directly onto Flutter `Canvas` / `PictureRecorder`.
- **Pixel surface bridge:** `FlutterPixelBridge.toImage(PixelBufferSurface)` and `FlutterPixelBridge.decodeBgra(...)` for converting premultiplied BGRA8888 buffers to Flutter `ui.Image` across native and web.
- **Web Wasm loader:** `bundledFastVectorWasmAsset` and `ensureFastVectorWasmReady({bool enableOnDartWasm})` for initializing the bundled Wasm SIMD kernel on Flutter Web.

### Highlights
- Initial standalone release of `fastvector_flutter`, extracted from `fastlottie`.
