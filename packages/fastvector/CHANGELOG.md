## 0.1.0

- Initial standalone release of `fastvector`, extracted from `fastlottie`.
- Platform-neutral 2D vector drawing (`VectorCanvas`, `VectorBackend`, `VectorCommandRecorder`), geometry (`PolyPath`, `DartVectorPath`, stroke expansion, polygon booleans), and premultiplied BGRA8888 `PixelBufferSurface`.
- Software scanline rasterizer (`SoftwareVectorBackend`) with span-based linear/radial gradient shading, bounded layers with reusable blur scratch buffers, rectangular clip fusion, and blend-mode/matte compositing.
- Optional native C/FFI (built via Dart Native Assets hooks) and WebAssembly SIMD kernels (`fastvector/wasm.dart`, `fastvector/kernels.dart`) with hardened bounds, lifecycle, and compositing checks.
