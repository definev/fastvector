## 0.1.0

### New APIs
- **Vector drawing & recording (`package:fastvector/fastvector.dart`):** `VectorCanvas`, `VectorBackend`, `VectorSurface`, `VectorCommandRecorder`, `VectorPaint`, `VectorGradient`, `BlendMode2D`, `Color32`, `Rect2D`, `Offset2D`, and `Affine2D`.
- **Geometry & path operations:** `DartVectorPath`, `PolyPath`, stroke expansion, dashing, trimming, round corners, and 2D polygon booleans (`PathOp2D`).
- **Software rasterization & pixel surfaces:** `SoftwareVectorBackend`, `SoftwareVectorCanvas`, `SoftwareVectorWorkspace`, and premultiplied BGRA8888 `PixelBufferSurface` (with `NativePixelBuffer.rawAddress` for zero-copy off-heap handoff to hardware surfaces).
- **Native & Wasm SIMD kernels (`package:fastvector/wasm.dart`, `package:fastvector/kernels.dart`):** `NativePixelBuffer`, `NativeCoverageWorkspace`, `NativeTileEngine`, and `isSimdSupported`.

### Highlights
- Initial standalone release of `fastvector`, extracted from `fastlottie`.
- Software scanline rasterizer with span-based linear/radial gradient shading, bounded layers with reusable blur scratch buffers, rectangular clip fusion, and blend-mode/matte compositing.
- Optional native C/FFI (built via Dart Native Assets hooks) and WebAssembly SIMD kernels with hardened bounds, lifecycle, and compositing checks (#75).
