import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';

/// Stub worker pool for platforms without `dart:isolate` (e.g. Web).
final class FastSvgRasterWorkerPool {
  bool get isSupported => false;

  Future<Uint8List>? submit({
    required int sceneId,
    required FastSvgScene scene,
    required int width,
    required int height,
    required int? currentColorArgb,
    Map<int, PixelVectorImage>? resolvedImages,
  }) => null;

  void dispose() {}
}
