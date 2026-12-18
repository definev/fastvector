import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastvector/fastvector.dart';

import 'pixel_bridge.dart';

/// GPU-backed [VectorImage] wrapping a Flutter [ui.Image] directly for
/// zero-copy drawing on [FlutterVectorCanvas].
///
/// When [ownsImage] is `true` (default), call [dispose] once no canvas or
/// pending frame references this image.
final class FlutterVectorImage implements VectorImage {
  FlutterVectorImage(
    this.image, {
    int? imageId,
    this.isOpaque = false,
    this.ownsImage = true,
  }) : width = image.width,
       height = image.height,
       imageId = imageId ?? identityHashCode(image);

  final ui.Image image;

  @override
  final int width;

  @override
  final int height;

  @override
  final int imageId;

  @override
  final bool isOpaque;

  final bool ownsImage;
  PixelVectorImage? _cachedPixels;
  bool _disposed = false;

  bool get isDisposed => _disposed;

  @override
  int get byteSize => width * height * 4;

  @override
  int get rowStride => width;

  @override
  Uint32List? get premulBgraPixels => _cachedPixels?.premulBgraPixels;

  /// Lazily reads this GPU texture back to a CPU premultiplied BGRA8888
  /// [PixelVectorImage] (needed only if passing a [FlutterVectorImage] to
  /// [SoftwareVectorBackend] or a background worker isolate).
  Future<PixelVectorImage> toPixelVectorImage() async {
    final existing = _cachedPixels;
    if (existing != null) return existing;
    if (_disposed) {
      throw StateError('FlutterVectorImage has been disposed');
    }
    final pixels = await FlutterPixelBridge.toPixelVectorImage(
      image,
      imageId: imageId,
    );
    _cachedPixels = pixels;
    return pixels;
  }

  /// Releases the underlying [ui.Image] if owned by this wrapper.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (ownsImage) image.dispose();
  }
}

/// Decodes PNG, JPEG, WebP, GIF, BMP (and OS-supported formats like HEIC/AVIF)
/// using Flutter's native platform codecs off the UI thread with zero extra
/// binary size.
final class FlutterPlatformImageDecoder implements VectorImageDecoder {
  const FlutterPlatformImageDecoder();

  @override
  Future<FlutterVectorImage?> decode(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) async {
    if (bytes.isEmpty) return null;
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        final rawW = descriptor.width;
        final rawH = descriptor.height;
        if (rawW <= 0 || rawH <= 0) return null;

        final targetW = options.targetWidth;
        final targetH = options.targetHeight;
        final hasTargetW = targetW != null && targetW > 0;
        final hasTargetH = targetH != null && targetH > 0;
        final int effW;
        final int effH;
        if (hasTargetW && hasTargetH) {
          effW = targetW;
          effH = targetH;
        } else if (hasTargetW) {
          effW = targetW;
          final scaledH = (rawH * targetW / rawW).round();
          effH = scaledH < 1 ? 1 : scaledH;
        } else if (hasTargetH) {
          effH = targetH;
          final scaledW = (rawW * targetH / rawH).round();
          effW = scaledW < 1 ? 1 : scaledW;
        } else {
          effW = rawW;
          effH = rawH;
        }

        if (effW > options.maxDimension ||
            effH > options.maxDimension ||
            effW * effH > options.maxPixels) {
          return null;
        }

        final codec = await descriptor.instantiateCodec(
          targetWidth: hasTargetW ? targetW : null,
          targetHeight: hasTargetH ? targetH : null,
        );
        try {
          final frame = await codec.getNextFrame();
          return FlutterVectorImage(frame.image);
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } catch (_) {
      return null;
    } finally {
      buffer.dispose();
    }
  }

  /// Decodes [bytes] via Flutter's native codec and reads the pixels into an
  /// Isolate-transferable [PixelVectorImage] (releasing the temporary GPU image).
  Future<PixelVectorImage?> decodeToPixels(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) async {
    final gpu = await decode(bytes, options: options);
    if (gpu == null) return null;
    try {
      return await gpu.toPixelVectorImage();
    } finally {
      gpu.dispose();
    }
  }
}
