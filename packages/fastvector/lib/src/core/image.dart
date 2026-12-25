import 'dart:math' as math;
import 'dart:typed_data';

import '../software/pixel_buffer_surface.dart';

/// Sampling filter quality for image blits and [VectorImageShader] fills.
enum FilterQuality2D {
  /// Nearest-neighbor texel lookup (crisp pixel art / `image-rendering: pixelated`).
  none,

  /// 2×2 bilinear interpolation.
  low,

  /// Bilinear interpolation with mipmap level selection when minifying (< 0.5×).
  medium,

  /// Trilinear interpolation between adjacent mipmap levels when minifying,
  /// and bilinear interpolation when magnifying.
  high,
}

/// Immutable 2D raster image contract shared between CPU (`fastvector`) and
/// GPU (`fastvector_flutter`) backends.
abstract interface class VectorImage {
  /// Image width in physical pixels.
  int get width;

  /// Image height in physical pixels.
  int get height;

  /// Stable identifier for backend texture/buffer caching.
  int get imageId;

  /// Estimated uncompressed RGBA/BGRA byte size (`width * height * 4`).
  int get byteSize;

  /// Premultiplied BGRA8888 pixel storage (`0xAARRGGBB` little-endian) when
  /// CPU-resident, or `null` for GPU-only images (e.g. `FlutterVectorImage`).
  Uint32List? get premulBgraPixels;

  /// Row stride in pixels (always `>= width` when [premulBgraPixels] is non-null).
  int get rowStride;

  /// Whether every pixel in this image is known to have alpha == 255.
  bool get isOpaque;
}

int _nextVectorImageId = 1;

/// GC-managed, Isolate-transferable CPU image backed by premultiplied BGRA8888
/// pixels (`Uint32List` words `0xAARRGGBB` on little-endian hosts).
final class PixelVectorImage implements VectorImage {
  PixelVectorImage._(
    this.width,
    this.height,
    this._pixels,
    this.rowStride,
    this.isOpaque,
    int? imageId,
  ) : imageId = imageId ?? _nextVectorImageId++;

  /// Creates an image from premultiplied BGRA8888 `Uint32List` pixels.
  ///
  /// Copies [pixels] by default so the image remains deeply immutable.
  factory PixelVectorImage.fromPremultipliedBgra(
    int width,
    int height,
    Uint32List pixels, {
    int? rowStride,
    bool copy = true,
    bool? isOpaque,
    int? imageId,
  }) {
    final stride = rowStride ?? width;
    _validateDimensions(width, height, stride, pixels.length);
    final Uint32List storage;
    if (copy) {
      if (stride == width) {
        storage = Uint32List.fromList(
          Uint32List.sublistView(pixels, 0, width * height),
        );
      } else {
        storage = Uint32List(width * height);
        for (var y = 0; y < height; y++) {
          storage.setRange(y * width, (y + 1) * width, pixels, y * stride);
        }
      }
    } else {
      storage = pixels;
    }
    final finalStride = copy ? width : stride;
    final opaque = isOpaque ?? _scanOpaque(storage, width, height, finalStride);
    return PixelVectorImage._(
      width,
      height,
      storage,
      finalStride,
      opaque,
      imageId,
    );
  }

  /// Creates an image from straight-alpha RGBA8888 bytes (`[R, G, B, A]`),
  /// premultiplying RGB by alpha and swizzling to BGRA8888.
  factory PixelVectorImage.fromStraightRgba(
    int width,
    int height,
    Uint8List rgbaBytes, {
    int? rowBytes,
    int? imageId,
  }) {
    final rb = rowBytes ?? width * 4;
    if (width <= 0 || height <= 0 || rb < width * 4) {
      throw ArgumentError(
        'Invalid image dimensions: ${width}x$height (rowBytes=$rb)',
      );
    }
    if (height > 0 && rgbaBytes.length < (height - 1) * rb + width * 4) {
      throw ArgumentError('RGBA buffer too short for ${width}x$height');
    }
    final out = Uint32List(width * height);
    var opaque = true;
    var dst = 0;
    for (var y = 0; y < height; y++) {
      var src = y * rb;
      for (var x = 0; x < width; x++) {
        final r = rgbaBytes[src];
        final g = rgbaBytes[src + 1];
        final b = rgbaBytes[src + 2];
        final a = rgbaBytes[src + 3];
        src += 4;
        if (a == 255) {
          out[dst++] = 0xFF000000 | (r << 16) | (g << 8) | b;
        } else if (a == 0) {
          opaque = false;
          out[dst++] = 0;
        } else {
          opaque = false;
          final pr = (r * a + 127) ~/ 255;
          final pg = (g * a + 127) ~/ 255;
          final pb = (b * a + 127) ~/ 255;
          out[dst++] = (a << 24) | (pr << 16) | (pg << 8) | pb;
        }
      }
    }
    return PixelVectorImage._(width, height, out, width, opaque, imageId);
  }

  /// Creates an image from premultiplied RGBA8888 bytes (`[R, G, B, A]`),
  /// swizzling R and B to BGRA8888 without re-premultiplying.
  factory PixelVectorImage.fromPremultipliedRgba(
    int width,
    int height,
    Uint8List rgbaBytes, {
    int? rowBytes,
    int? imageId,
  }) {
    final rb = rowBytes ?? width * 4;
    if (width <= 0 || height <= 0 || rb < width * 4) {
      throw ArgumentError(
        'Invalid image dimensions: ${width}x$height (rowBytes=$rb)',
      );
    }
    if (height > 0 && rgbaBytes.length < (height - 1) * rb + width * 4) {
      throw ArgumentError('RGBA buffer too short for ${width}x$height');
    }
    final out = Uint32List(width * height);
    var opaque = true;
    var dst = 0;
    for (var y = 0; y < height; y++) {
      var src = y * rb;
      for (var x = 0; x < width; x++) {
        final r = rgbaBytes[src];
        final g = rgbaBytes[src + 1];
        final b = rgbaBytes[src + 2];
        final a = rgbaBytes[src + 3];
        src += 4;
        if (a != 255) opaque = false;
        out[dst++] = (a << 24) | (r << 16) | (g << 8) | b;
      }
    }
    return PixelVectorImage._(width, height, out, width, opaque, imageId);
  }

  /// Snapshots a [PixelBufferSurface] into an immutable [PixelVectorImage].
  factory PixelVectorImage.fromSurface(
    PixelBufferSurface surface, {
    int? imageId,
  }) => PixelVectorImage.fromPremultipliedBgra(
    surface.width,
    surface.height,
    surface.buffer.typedList,
    rowStride: surface.rowStride,
    copy: true,
    imageId: imageId,
  );

  static void _validateDimensions(int w, int h, int stride, int len) {
    RangeError.checkValueInInterval(w, 1, 65535, 'width');
    RangeError.checkValueInInterval(h, 1, 65535, 'height');
    if (stride < w || len < (h - 1) * stride + w) {
      throw ArgumentError(
        'Pixel buffer length $len too small for ${w}x$h (stride=$stride)',
      );
    }
  }

  static bool _scanOpaque(Uint32List pixels, int w, int h, int stride) {
    for (var y = 0; y < h; y++) {
      final base = y * stride;
      for (var x = 0; x < w; x++) {
        if ((pixels[base + x] >>> 24) != 255) return false;
      }
    }
    return true;
  }

  @override
  final int width;

  @override
  final int height;

  @override
  final int imageId;

  @override
  final int rowStride;

  @override
  final bool isOpaque;

  final Uint32List _pixels;

  List<PixelVectorImage>? _mipmaps;
  ({int left, int top, int right, int bottom})? _nonZeroBounds;

  /// Tight pixel bounding box `[left, right) × [top, bottom)` enclosing all
  /// non-zero pixels (empty when `right <= left` or `bottom <= top`).
  ({int left, int top, int right, int bottom}) get nonZeroBounds {
    final cached = _nonZeroBounds;
    if (cached != null) return cached;
    if (isOpaque) {
      return _nonZeroBounds = (left: 0, top: 0, right: width, bottom: height);
    }
    final px = _pixels;
    final w = width;
    final h = height;
    final stride = rowStride;

    var top = 0;
    outerTop:
    while (top < h) {
      final row = top * stride;
      for (var x = 0; x < w; x++) {
        if (px[row + x] != 0) break outerTop;
      }
      top++;
    }
    if (top >= h) {
      return _nonZeroBounds = (left: 0, top: 0, right: 0, bottom: 0);
    }

    var bottom = h;
    outerBottom:
    while (bottom > top + 1) {
      final row = (bottom - 1) * stride;
      for (var x = 0; x < w; x++) {
        if (px[row + x] != 0) break outerBottom;
      }
      bottom--;
    }

    var left = 0;
    outerLeft:
    while (left < w) {
      for (var y = top; y < bottom; y++) {
        if (px[y * stride + left] != 0) break outerLeft;
      }
      left++;
    }

    var right = w;
    outerRight:
    while (right > left + 1) {
      final col = right - 1;
      for (var y = top; y < bottom; y++) {
        if (px[y * stride + col] != 0) break outerRight;
      }
      right--;
    }

    return _nonZeroBounds = (
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    );
  }

  @override
  int get byteSize => width * height * 4;

  @override
  Uint32List get premulBgraPixels => _pixels;

  /// Returns a tightly-packed little-endian BGRA8888 byte copy suitable for
  /// `ui.decodeImageFromPixels(..., ui.PixelFormat.bgra8888)`.
  Uint8List copyBgraBytes() {
    final count = width * height;
    if (rowStride == width &&
        !const bool.fromEnvironment('dart.tool.dart2wasm') &&
        Endian.host == Endian.little) {
      return Uint8List.fromList(Uint8List.sublistView(_pixels, 0, count));
    }
    final data = ByteData(count * 4);
    var out = 0;
    for (var y = 0; y < height; y++) {
      final row = y * rowStride;
      for (var x = 0; x < width; x++) {
        data.setUint32(out, _pixels[row + x], Endian.little);
        out += 4;
      }
    }
    return data.buffer.asUint8List();
  }

  /// Lazily builds and returns the 2× box-filtered mipmap chain where level 0
  /// is `this` and each subsequent level halves both dimensions down to `1×1`.
  List<PixelVectorImage> _ensureMipmaps() {
    final existing = _mipmaps;
    if (existing != null) return existing;
    final chain = <PixelVectorImage>[this];
    var cur = this;
    while (cur.width > 1 || cur.height > 1) {
      cur = _downsample2x(cur);
      chain.add(cur);
    }
    return _mipmaps = chain;
  }

  /// Number of mipmap levels available (building the chain lazily).
  int get mipLevelCount => _ensureMipmaps().length;

  /// Returns mipmap [level] (`0` = full resolution, clamped to valid range).
  PixelVectorImage mipLevel(int level) {
    if (level <= 0) return this;
    final chain = _ensureMipmaps();
    return chain[level < chain.length ? level : chain.length - 1];
  }

  /// Selects the appropriate mipmap level for a minification scale factor `s`
  /// (`dstPixels / srcPixels`). Returns `this` when `scale >= 0.5`.
  PixelVectorImage mipLevelForScale(double scale) {
    if (!(scale > 0) || scale >= 0.5 || (width <= 1 && height <= 1)) {
      return this;
    }
    final lod = (math.log(1.0 / scale) / math.ln2).floor();
    return mipLevel(lod);
  }

  /// Returns `(level0, level1, frac)` for trilinear interpolation at [scale].
  (PixelVectorImage, PixelVectorImage, double) trilinearLevelsForScale(
    double scale,
  ) {
    if (!(scale > 0) || scale >= 1.0 || (width <= 1 && height <= 1)) {
      return (this, this, 0.0);
    }
    final chain = _ensureMipmaps();
    final lod = (math.log(1.0 / scale) / math.ln2).clamp(
      0.0,
      (chain.length - 1).toDouble(),
    );
    final i0 = lod.floor();
    final i1 = math.min(i0 + 1, chain.length - 1);
    return (chain[i0], chain[i1], lod - i0);
  }

  static PixelVectorImage _downsample2x(PixelVectorImage src) {
    final sw = src.width;
    final sh = src.height;
    final ss = src.rowStride;
    final sp = src._pixels;
    final dw = math.max(1, sw >> 1);
    final dh = math.max(1, sh >> 1);
    final dp = Uint32List(dw * dh);
    for (var y = 0; y < dh; y++) {
      final y0 = math.min(y * 2, sh - 1);
      final y1 = math.min(y0 + 1, sh - 1);
      final r0 = y0 * ss;
      final r1 = y1 * ss;
      final dstRow = y * dw;
      for (var x = 0; x < dw; x++) {
        final x0 = math.min(x * 2, sw - 1);
        final x1 = math.min(x0 + 1, sw - 1);
        final p00 = sp[r0 + x0];
        final p10 = sp[r0 + x1];
        final p01 = sp[r1 + x0];
        final p11 = sp[r1 + x1];
        final rb =
            ((p00 & 0x00FF00FF) +
                (p10 & 0x00FF00FF) +
                (p01 & 0x00FF00FF) +
                (p11 & 0x00FF00FF) +
                0x00020002) >>
            2;
        final ag =
            (((p00 >>> 8) & 0x00FF00FF) +
                ((p10 >>> 8) & 0x00FF00FF) +
                ((p01 >>> 8) & 0x00FF00FF) +
                ((p11 >>> 8) & 0x00FF00FF) +
                0x00020002) >>
            2;
        dp[dstRow + x] = (rb & 0x00FF00FF) | ((ag & 0x00FF00FF) << 8);
      }
    }
    return PixelVectorImage._(dw, dh, dp, dw, src.isOpaque, null);
  }
}
