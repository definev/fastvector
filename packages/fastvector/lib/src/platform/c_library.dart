import 'package:code_assets/code_assets.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

/// Native coverage, blending, geometry, and tile kernels.
CLibrary createCLibrary(OS targetOS) => CLibrary(
  name: 'fastvector_simd',
  assetName: 'fastvector_simd.dart',
  includes: const ['native'],
  sources: const [
    'native/fastlottie_coverage.c',
    'native/fastlottie_simd.c',
    'native/fastlottie_geometry.c',
    'native/fastlottie_tile.c',
    'native/fastvector_image.c',
  ],
  libraries: [if (targetOS == OS.linux || targetOS == OS.android) 'm'],
  std: 'c11',
  optimizationLevel: OptimizationLevel.o3,
);
