## 0.2.3

- Lowered Dart SDK constraint from `^3.14.0` to `^3.11.0` and relaxed `test` dev_dependency to `^1.25.15`.
- Replaced Dart 3.14 `Int32x4.splat` / `.anyTrue` / `.equal(...).allTrue` usages in `scanline_rasterizer.dart`, `swar_blender.dart`, and `compositing.dart` with Dart 3.11-compatible equivalents, upgrading software alpha-matte compositing to 64-bit `Uint64List` SWAR.
- Formatted sources to match Dart 3.11 `dart_style`.

## 0.2.2

- Exported `image_sampler.dart` and `blurRadius` / `blurSurfaceInto` from `package:fastvector/fastvector.dart`.
- Added cached `PixelVectorImage.nonZeroBounds` for tight non-transparent pixel bounds.
- Added a fixed-point CLAMP bilinear fast path and ARM NEON RGBA→BGRA swizzling in `fastvector_image.c` (#116).

## 0.2.1

- Added the optional `VectorLineCanvas` interface for drawing a single stroked line without building a path.

## 0.2.0

### Breaking Changes
- **`VectorPaint.shader`:** Changed from `VectorGradient?` to `sealed class VectorShader?` with subtypes `VectorGradient` and `VectorImageShader`.

### New APIs
- **Images & pattern shaders:** `VectorImage`, `PixelVectorImage` (premultiplied BGRA8888 with lazy mipmaps), `VectorImageShader` (`clamp`/`repeat`/`mirror`/`decal`, `FilterQuality2D`, `Affine2D`), `VectorCanvas.drawImageRect`, `VectorCanvas.renderOffscreenImage`, and native image decoding (`stb_image.h` + `fastvector_image.c`).
- **Packed SoA `DartVectorPath`:** Rebuilt path storage on `TypedData` with `quadraticTo`, `arcToSvg`, analytic `getBounds()`, `contains(Offset2D)`, and `VectorPathMetric.getTangentForOffset()`.
- **Gradients, masks & compositing:** Added `VectorGradient.transform` and `focalRadius`, `MatteMode2D.svgLuminance` / `invertedSvgLuminance` (BT.709), full Porter-Duff `BlendMode2D` modes, `drawRoundedRect(..., {double? radiusY})` (`rx ≠ ry`), and SVG zero-length dot dashing.

### Improvements
- Added native C11 `fastvector_image_spans_v2` (with ARM NEON RGBA→BGRA swizzling in `fastvector_decode_image`), NEON 4-pixel exact Gaussian blur, `nativeBlendSubrectAlpha`, and exact sweep-line `winding_rasterizer` fallback when polygon boolean normalization exceeds split/coordinate budgets.
- Accelerated solid-rectangle fills, Gaussian blur, pooled scratch layers, NEON/SWAR gradient shading, polygon boolean operations, path buffer growth, `RleSpans.intersect`, and native coverage/tile buffers (#109, #110).
- Hardened contour range validation and software draw clipping (#94), fixed steep/discontinuous gradient stops on wide spans, and enabled native stroke expansion by default in `SoftwareVectorBackend`.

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
