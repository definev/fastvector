import 'package:native_toolchain_c/native_toolchain_c.dart';

final cLibrary = CLibrary(
  name: 'fastlottie_cache',
  assetName: 'fastlottie_cache.dart',
  sources: [
    'native/fastlottie_cache.c',
    'native/fl_shared_cache.c',
    'native/worker_cancel.c',
  ],
  optimizationLevel: OptimizationLevel.o3,
);
