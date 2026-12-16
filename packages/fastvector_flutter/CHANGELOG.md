## 0.1.0

### New APIs
- **Flutter Canvas backend (`package:fastvector_flutter/fastvector_flutter.dart`):** `FlutterVectorBackend`, `FlutterVectorCanvas`, and `FlutterCanvasSurface` to draw `fastvector` paths, gradients, blends, clips, and blur layers directly onto Flutter `Canvas` / `PictureRecorder`.
- **Pixel surface bridge:** `FlutterPixelBridge.toImage(PixelBufferSurface)` and `FlutterPixelBridge.decodeBgra(...)` for converting premultiplied BGRA8888 buffers to Flutter `ui.Image` across native and web.
- **Web Wasm loader:** `bundledFastVectorWasmAsset` and `ensureFastVectorWasmReady({bool enableOnDartWasm})` for initializing the bundled Wasm SIMD kernel on Flutter Web.

### Highlights
- Initial standalone release of `fastvector_flutter`, extracted from `fastlottie`.
