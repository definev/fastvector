import 'dart:typed_data';

import '../backend/vector_canvas.dart';
import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';

/// Premultiplied BGRA8888 pixels. Stride counts pixels, including padding.
final class PixelBufferSurface implements VectorSurface {
  PixelBufferSurface(this.width, this.height, {int? rowStride})
    : rowStride = rowStride ?? width,
      _ownsBuffer = true,
      _buffer = NativePixelBuffer(
        _pixelCount(width, height, rowStride ?? width),
      );

  /// Draws directly into [buffer]. Keep it valid and at its original size
  /// until the surface is disposed. The caller retains ownership.
  PixelBufferSurface.borrowed(
    this.width,
    this.height,
    NativePixelBuffer buffer, {
    int? rowStride,
  }) : rowStride = rowStride ?? width,
       _ownsBuffer = false,
       _buffer = buffer {
    if (buffer.typedList.length < _pixelCount(width, height, this.rowStride)) {
      throw ArgumentError.value(buffer, 'buffer', 'Too short for the surface');
    }
  }

  final int width;
  final int height;
  final int rowStride;
  final bool _ownsBuffer;
  NativePixelBuffer? _buffer;

  /// Borrowed pixel storage, valid until this surface is disposed.
  NativePixelBuffer get buffer =>
      _buffer ?? (throw StateError('PixelBufferSurface has been disposed'));

  static const int _maxPixelCount =
      0x1FFFFFFF; // Fits 32-bit byte counts (2 GiB).

  static int _pixelCount(int width, int height, int stride) {
    RangeError.checkValueInInterval(width, 0, 65535, 'width');
    RangeError.checkValueInInterval(height, 0, 65535, 'height');
    if (stride < width || (height > 0 && stride > _maxPixelCount ~/ height)) {
      throw ArgumentError.value(stride, 'rowStride');
    }
    return stride * height;
  }

  /// The returned bytes outlive the surface and are always little endian.
  Uint8List copyBgraBytes() {
    final pixels = buffer.typedList;
    final count = rowStride * height;
    if (!const bool.fromEnvironment('dart.tool.dart2wasm') &&
        Endian.host == Endian.little) {
      return Uint8List.fromList(Uint8List.sublistView(pixels, 0, count));
    }
    final data = ByteData(count * 4);
    for (var i = 0; i < count; i++) {
      data.setUint32(i * 4, pixels[i], Endian.little);
    }
    return data.buffer.asUint8List();
  }

  void dispose() {
    if (_ownsBuffer) _buffer?.dispose();
    _buffer = null;
  }
}
