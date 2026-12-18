import 'dart:async';
import 'dart:typed_data';

import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import 'image.dart';

/// Encoded image formats recognized by [VectorImageDecoder.sniff].
enum EncodedImageFormat { png, jpeg, webp, gif, bmp, svg, unknown }

/// Resource limits and optional downscale target for decoding raster images.
final class ImageDecodeOptions {
  const ImageDecodeOptions({
    this.targetWidth,
    this.targetHeight,
    this.maxPixels = 16 * 1024 * 1024,
    this.maxDimension = 4096,
  });

  /// Optional target width hint (codecs may downscale during decode).
  final int? targetWidth;

  /// Optional target height hint (codecs may downscale during decode).
  final int? targetHeight;

  /// Maximum allowed decoded pixel count (`width * height`, default 16M = 64 MiB).
  final int maxPixels;

  /// Maximum allowed width or height in pixels (default 4096).
  final int maxDimension;
}

/// Pluggable image codec contract for decoding PNG/JPEG/WebP/GIF/BMP bytes into
/// a [VectorImage].
abstract interface class VectorImageDecoder {
  /// Detects the encoded image format from magic header bytes.
  static EncodedImageFormat sniff(Uint8List bytes) {
    final len = bytes.length;
    if (len >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return EncodedImageFormat.png;
    }
    if (len >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return EncodedImageFormat.jpeg;
    }
    if (len >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return EncodedImageFormat.webp;
    }
    if (len >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61) {
      return EncodedImageFormat.gif;
    }
    if (len >= 2 && bytes[0] == 0x42 && bytes[1] == 0x4D) {
      return EncodedImageFormat.bmp;
    }
    // Check for leading XML / <svg tag (ignoring UTF-8 BOM & ASCII whitespace).
    var i = 0;
    if (len >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF) {
      i = 3;
    }
    while (i < len &&
        (bytes[i] == 0x20 ||
            bytes[i] == 0x09 ||
            bytes[i] == 0x0A ||
            bytes[i] == 0x0D)) {
      i++;
    }
    if (i < len && bytes[i] == 0x3C) {
      final probeEnd = len < i + 256 ? len : i + 256;
      final header = String.fromCharCodes(bytes, i, probeEnd).toLowerCase();
      if (header.contains('<svg')) return EncodedImageFormat.svg;
    }
    return EncodedImageFormat.unknown;
  }

  /// Decodes [bytes] into a [VectorImage], or returns `null` if the format is
  /// unsupported, malformed, or exceeds [options] resource limits.
  FutureOr<VectorImage?> decode(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  });
}

/// Native C11 (`stb_image`) decoder bundled with `fastvector` for headless
/// Dart CLI/Server and background Isolate workers.
///
/// Supports PNG, JPEG, BMP, and GIF directly into premultiplied BGRA8888
/// [PixelVectorImage] with pre-decode dimension/pixel budget enforcement.
final class NativeVectorImageDecoder implements VectorImageDecoder {
  const NativeVectorImageDecoder();

  /// Whether the native C11 image decoder is available on this platform.
  bool get isSupported => isNativeImageDecodeSupported;

  @override
  PixelVectorImage? decode(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) {
    if (bytes.isEmpty || !isNativeImageDecodeSupported) return null;
    final decoded = nativeDecodeImage(
      bytes,
      maxDimension: options.maxDimension,
      maxPixels: options.maxPixels,
    );
    if (decoded == null) return null;
    final (w, h, pixels, isOpaque) = decoded;
    return PixelVectorImage.fromPremultipliedBgra(
      w,
      h,
      pixels,
      copy: false,
      isOpaque: isOpaque,
    );
  }
}
