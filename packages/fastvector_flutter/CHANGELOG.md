## 0.1.0

- Initial standalone release of `fastvector_flutter`, extracted from `fastlottie`.
- Added `FlutterVectorBackend` and `FlutterVectorCanvas` to draw `fastvector` paths, gradients, blends, clips, and blur layers directly to Flutter `Canvas` / `PictureRecorder`.
- Added `FlutterPixelBridge` for converting premultiplied BGRA8888 `PixelBufferSurface` buffers to and from Flutter `ui.Image` across native and web platforms.
- Bundled the web Wasm SIMD kernel asset (`bundledFastVectorWasmAsset`) and browser loader (`ensureFastVectorWasmReady`).
