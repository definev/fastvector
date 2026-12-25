/// Platform-neutral vector drawing, geometry, and pixel storage.
library;

export 'src/backend/recording_canvas.dart';
export 'src/backend/vector_canvas.dart';
export 'src/core/image.dart';
export 'src/core/image_decoder.dart';
export 'src/core/paint.dart';
export 'src/core/primitives.dart';
export 'src/geometry/path_geometry.dart';
export 'src/geometry/polygon_boolean.dart';
export 'src/geometry/raster_geometry.dart';
export 'src/geometry/vector_path.dart' hide PolylineSink;
export 'src/platform/simd_stub.dart'
    if (dart.library.ffi) 'src/platform/simd_io.dart'
    if (dart.library.js_interop) 'src/platform/simd_wasm.dart'
    show
        NativePixelBuffer,
        NativeCoverageWorkspace,
        NativeTileEngine,
        isSimdSupported;
export 'src/software/compositing.dart';
export 'src/software/gradient_lut.dart' show buildGradientLut;
export 'src/software/image_sampler.dart';
export 'src/software/pixel_buffer_surface.dart';
export 'src/software/raster_profiler.dart';
export 'src/software/scanline_rasterizer.dart';
export 'src/software/software_backend.dart';
export 'src/software/software_workspace.dart';
export 'src/software/swar_blender.dart';
export 'src/software/vector_pixels.dart' show blurRadius, blurSurfaceInto;
