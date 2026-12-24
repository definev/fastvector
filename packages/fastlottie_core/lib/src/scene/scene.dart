part of '../renderer/raster_core.dart';

abstract class _Draw {
  bool get isStatic;
  void draw(VectorCanvas canvas, double frame, int alpha);
  Rect2D? drawBounds(double frame);
}

abstract class _PathSource {
  bool get isStatic;
  bool get isPathStatic;
  VectorPath vectorPath(double frame, VectorPathFactory paths);
  Rect2D? pathBounds(double frame);
}

Rect2D? _unionRect(Rect2D? a, Rect2D? b) {
  if (a == null) return b;
  if (b == null) return a;
  return Rect2D.fromLTRB(
    a.left < b.left ? a.left : b.left,
    a.top < b.top ? a.top : b.top,
    a.right > b.right ? a.right : b.right,
    a.bottom > b.bottom ? a.bottom : b.bottom,
  );
}

@pragma('vm:prefer-inline')
double _clampPercent(double value) {
  if (value.isNaN || value <= 0.0) return 0.0;
  if (value >= 100.0) return 100.0;
  return value;
}

@pragma('vm:prefer-inline')
int _clampOpacityPercent(double value) {
  if (value.isNaN || value <= 0.0) return 0;
  if (value >= 100.0) return 100;
  return value.round();
}

@pragma('vm:prefer-inline')
int _clampUnitByte(double value) {
  if (value.isNaN || value <= 0.0) return 0;
  if (value >= 1.0) return 255;
  return (value * 255.0 + 0.5).toInt();
}

/// Tightens a layer's `[ip, op)` lifetime by trimming leading and trailing
/// spans where its opacity track is provably zero (constant 0, hold 0, or
/// linear 0->0 segments). Produces bit-identical rendering while allowing
/// `_FlatScene`'s O(1) visibility interval index to skip inactive layers.
(double, double) _tightenOpacityLifetime(double ip, double op, Track opacity) {
  if (ip >= op) return (ip, op);
  final cnst = opacity.constant;
  if (cnst != null) {
    return cnst[0] <= 0.0 ? (ip, ip) : (ip, op);
  }
  final kf = opacity.keyframes;
  if (kf == null || kf.count == 0) return (ip, op);
  final values = kf.values;
  final vOff = kf.valuesOffset;
  final stride = kf.stride;
  final count = kf.count;

  double startVal(int k) => values[vOff + k * stride];
  double endVal(int k) => kf.hasEnd(k)
      ? values[vOff + kf.endOffset(k)]
      : (k + 1 < count ? startVal(k + 1) : startVal(k));
  bool zeroSpan(int k) {
    final sv = startVal(k);
    if (sv > 0.0) return false;
    if (kf.isHold(k)) return true;
    final ev = endVal(k);
    if (sv == 0.0 && ev == 0.0) return true;
    return ev <= 0.0 && (kf.flagsAt(k) & Keyframes.linearFlag) != 0;
  }

  var tightIp = ip;
  if (startVal(0) <= 0.0) {
    var t = kf.timeAt(0);
    var k = 0;
    while (k < count - 1 && zeroSpan(k)) {
      k++;
      t = kf.timeAt(k);
    }
    if (k == count - 1 && startVal(k) <= 0.0) {
      return (ip, ip);
    }
    if (t > tightIp) tightIp = t;
  }

  var tightOp = op;
  final last = count - 1;
  if (startVal(last) <= 0.0) {
    var t = kf.timeAt(last);
    var k = last;
    while (k > 0 && zeroSpan(k - 1)) {
      k--;
      t = kf.timeAt(k);
    }
    if (t < tightOp) tightOp = t;
  }

  return tightIp >= tightOp ? (ip, ip) : (tightIp, tightOp);
}

class _Transform {
  _Transform(
    this.anchor,
    this.position,
    this.scale,
    this.rotation,
    this.opacity,
    this.x,
    this.y, [
    this.skew,
    this.skewAxis,
    this.autoOrient = false,
  ]) : _flags = _computeFlags(
         anchor,
         position,
         scale,
         rotation,
         opacity,
         x,
         y,
         skew,
         skewAxis,
         autoOrient,
       );

  static final _Transform _identityInstance = _Transform(
    Track.zero2,
    Track.zero2,
    Track.hundred2,
    Track.zero,
    Track.hundred,
    null,
    null,
  );
  factory _Transform.identity() => _identityInstance;

  static const int _fSpatialStatic = 1 << 0;
  static const int _fTranslationOnly = 1 << 1;
  static const int _fAxisAligned = 1 << 2;
  static const int _fSpatialIdentity = 1 << 3;
  static const int _fStatic = 1 << 4;
  static const int _fFullyOpaque = 1 << 5;

  static int _computeFlags(
    Track anchor,
    Track position,
    Track scale,
    Track rotation,
    Track opacity,
    Track? x,
    Track? y,
    Track? skew,
    Track? skewAxis,
    bool autoOrient,
  ) {
    final posStatic = x == null && y == null
        ? position.isStatic
        : ((x?.isStatic ?? true) && (y?.isStatic ?? true));
    final activeAutoOrient = autoOrient && !posStatic;
    final spatialStatic =
        anchor.isStatic &&
        posStatic &&
        scale.isStatic &&
        rotation.isStatic &&
        (skew?.isStatic ?? true) &&
        (skewAxis?.isStatic ?? true);
    final axisAligned =
        !activeAutoOrient && _isConst1(rotation, 0) && _isConst1(skew, 0);
    final translationOnly = axisAligned && _isConst2(scale, 100, 100);
    final spatialIdentity =
        translationOnly &&
        _isConst2(anchor, 0, 0) &&
        (x == null && y == null
            ? _isConst2(position, 0, 0)
            : (_isConst1(x, 0) && _isConst1(y, 0)));
    final isSt = spatialStatic && opacity.isStatic;
    final opaque = _isConst1(opacity, 100);
    return (spatialStatic ? _fSpatialStatic : 0) |
        (translationOnly ? _fTranslationOnly : 0) |
        (axisAligned ? _fAxisAligned : 0) |
        (spatialIdentity ? _fSpatialIdentity : 0) |
        (isSt ? _fStatic : 0) |
        (opaque ? _fFullyOpaque : 0);
  }

  final Track anchor, position, scale, rotation, opacity;
  final Track? x, y;
  final Track? skew, skewAxis;
  final bool autoOrient;
  final int _flags;
  // Only non-translation transforms need storage. Match the six-value
  // layout used by the flat scene and the software matrix stack.
  Float64List? _matrixData;

  Affine2D _canvasTransform(double frame) {
    final m = matrix(frame);
    return Affine2D(m[0], m[1], m[2], m[3], m[4], m[5]);
  }

  double _dx = 0, _dy = 0;
  double _lastFrame = double.nan;

  static bool _isConst2(Track t, double a, double b) =>
      t.isStatic && t.constant![0] == a && t.constant![1] == b;
  static bool _isConst1(Track? t, double v) =>
      t == null || (t.isStatic && t.constant![0] == v);

  bool get isSpatialStatic => (_flags & _fSpatialStatic) != 0;
  bool get isTranslationOnly => (_flags & _fTranslationOnly) != 0;
  bool get isAxisAligned => (_flags & _fAxisAligned) != 0;
  bool get isSpatialIdentity => (_flags & _fSpatialIdentity) != 0;
  bool get isStatic => (_flags & _fStatic) != 0;
  bool get isFullyOpaque => (_flags & _fFullyOpaque) != 0;
  bool get isDrawIdentity =>
      (_flags & (_fSpatialIdentity | _fFullyOpaque)) ==
      (_fSpatialIdentity | _fFullyOpaque);

  void _evalTranslation(double frame) {
    if (_lastFrame == frame || (isSpatialStatic && !_lastFrame.isNaN)) return;
    _lastFrame = frame;
    final a = anchor.at(frame);
    final px = x, py = y;
    final p = px == null || py == null ? position.at(frame) : null;
    _dx = (px == null ? p![0] : px.scalar(frame)) - a[0];
    _dy = (py == null ? p![1] : py.scalar(frame)) - a[1];
  }

  double _autoOrientRadians(double frame) {
    const half = 0.5;
    final px = x, py = y;
    double x0, y0, x1, y1;
    if (px == null && py == null) {
      final p0 = position.at(frame - half);
      x0 = p0[0];
      y0 = p0[1];
      final p1 = position.at(frame + half);
      x1 = p1[0];
      y1 = p1[1];
    } else {
      x0 = px == null ? position.at(frame - half)[0] : px.scalar(frame - half);
      y0 = py == null ? position.at(frame - half)[1] : py.scalar(frame - half);
      x1 = px == null ? position.at(frame + half)[0] : px.scalar(frame + half);
      y1 = py == null ? position.at(frame + half)[1] : py.scalar(frame + half);
    }
    var dx = x1 - x0;
    var dy = y1 - y0;
    if (dx == 0.0 && dy == 0.0) {
      const eps = 0.05;
      if (px == null && py == null) {
        final pc = position.at(frame);
        final cx = pc[0], cy = pc[1];
        final pf = position.at(frame + eps);
        dx = pf[0] - cx;
        dy = pf[1] - cy;
        if (dx == 0.0 && dy == 0.0) {
          final pb = position.at(frame - eps);
          dx = cx - pb[0];
          dy = cy - pb[1];
        }
      } else {
        final cx = px == null ? position.at(frame)[0] : px.scalar(frame);
        final cy = py == null ? position.at(frame)[1] : py.scalar(frame);
        dx =
            (px == null
                ? position.at(frame + eps)[0]
                : px.scalar(frame + eps)) -
            cx;
        dy =
            (py == null
                ? position.at(frame + eps)[1]
                : py.scalar(frame + eps)) -
            cy;
        if (dx == 0.0 && dy == 0.0) {
          dx =
              cx -
              (px == null
                  ? position.at(frame - eps)[0]
                  : px.scalar(frame - eps));
          dy =
              cy -
              (py == null
                  ? position.at(frame - eps)[1]
                  : py.scalar(frame - eps));
        }
      }
    }
    return (dx == 0.0 && dy == 0.0) ? 0.0 : math.atan2(dy, dx);
  }

  Float64List matrix(double frame) {
    if (_lastFrame == frame || (isSpatialStatic && !_lastFrame.isNaN)) {
      return _matrixData!;
    }
    _lastFrame = frame;
    final m = _matrixData ??= Float64List(6);
    final a = anchor.at(frame), s = scale.at(frame);
    final ax = a[0], ay = a[1], sx = s[0] / 100, sy = s[1] / 100;
    final px = x, py = y;
    final p = px == null || py == null ? position.at(frame) : null;
    final posX = px == null ? p![0] : px.scalar(frame);
    final posY = py == null ? p![1] : py.scalar(frame);
    final rotDeg = rotation.scalar(frame);
    final autoRad = autoOrient ? _autoOrientRadians(frame) : 0.0;
    final totalRad = rotDeg * (math.pi / 180) + autoRad;
    final cos = totalRad.abs() < 1e-7 ? 1.0 : math.cos(totalRad);
    final sin = totalRad.abs() < 1e-7 ? 0.0 : math.sin(totalRad);
    m[0] = cos * sx;
    m[1] = sin * sx;
    m[2] = -sin * sy;
    m[3] = cos * sy;
    final skewTrack = skew;
    final k = skewTrack == null ? 0.0 : skewTrack.scalar(frame);
    if (k != 0) {
      final axisTrack = skewAxis;
      final axis =
          (90 - (axisTrack == null ? 0.0 : axisTrack.scalar(frame))) *
          math.pi /
          180;
      final c = math.cos(axis),
          sn = math.sin(axis),
          t = math.tan(k * math.pi / 180);
      final ma = 1 + t * c * sn,
          mb = -t * sn * sn,
          md = t * c * c,
          me = 1 - t * c * sn;
      m[0] = (cos * ma - sin * mb) * sx;
      m[1] = (sin * ma + cos * mb) * sx;
      m[2] = (cos * md - sin * me) * sy;
      m[3] = (sin * md + cos * me) * sy;
    }
    m[4] = posX - m[0] * ax - m[2] * ay;
    m[5] = posY - m[1] * ax - m[3] * ay;
    return m;
  }

  Rect2D transformRect(Rect2D r, double frame) {
    if (isSpatialIdentity) return r;
    if (isTranslationOnly) {
      _evalTranslation(frame);
      return (_dx.abs() < 1e-5 && _dy.abs() < 1e-5)
          ? r
          : r.shift(Offset2D(_dx, _dy));
    }
    final m = matrix(frame);
    final a = m[0], b = m[1], c = m[2], d = m[3], tx = m[4], ty = m[5];
    final cx = (r.left + r.right) * 0.5;
    final cy = (r.top + r.bottom) * 0.5;
    final hw = (r.right - r.left) * 0.5;
    final hh = (r.bottom - r.top) * 0.5;
    final ncx = a * cx + c * cy + tx;
    final ncy = b * cx + d * cy + ty;
    final nhw = a.abs() * hw + c.abs() * hh;
    final nhh = b.abs() * hw + d.abs() * hh;
    return Rect2D.fromLTRB(ncx - nhw, ncy - nhh, ncx + nhw, ncy + nhh);
  }

  void transformBoundsInto(
    double left,
    double top,
    double right,
    double bottom,
    double frame,
    Float64List out4,
  ) {
    if (isSpatialIdentity) {
      out4[0] = left;
      out4[1] = top;
      out4[2] = right;
      out4[3] = bottom;
      return;
    }
    if (isTranslationOnly) {
      _evalTranslation(frame);
      if (_dx.abs() < 1e-5 && _dy.abs() < 1e-5) {
        out4[0] = left;
        out4[1] = top;
        out4[2] = right;
        out4[3] = bottom;
      } else {
        out4[0] = left + _dx;
        out4[1] = top + _dy;
        out4[2] = right + _dx;
        out4[3] = bottom + _dy;
      }
      return;
    }
    final m = matrix(frame);
    final a = m[0], b = m[1], c = m[2], d = m[3], tx = m[4], ty = m[5];
    final cx = (left + right) * 0.5;
    final cy = (top + bottom) * 0.5;
    final hw = (right - left) * 0.5;
    final hh = (bottom - top) * 0.5;
    final ncx = a * cx + c * cy + tx;
    final ncy = b * cx + d * cy + ty;
    final nhw = a.abs() * hw + c.abs() * hh;
    final nhh = b.abs() * hw + d.abs() * hh;
    out4[0] = ncx - nhw;
    out4[1] = ncy - nhh;
    out4[2] = ncx + nhw;
    out4[3] = ncy + nhh;
  }
}

class _Mask {
  _Mask(this.geometry, this.mode, this.opacity, this.inverted, {this.expand});
  final _BezierGeometry geometry;
  final String mode; // 'a', 's', 'i', 'f', 'n'
  final Track opacity;
  final bool inverted;
  final Track? expand;

  late final bool isStatic =
      geometry.isStatic && opacity.isStatic && (expand?.isStatic ?? true);
  late final bool isPathStatic =
      geometry.isStatic && (expand?.isStatic ?? true);

  VectorPath? _cachedPath;
  double _lastPathFrame = double.nan;
  PolyPath? _expandOutline;
  PolyPath? _expandBand;
  StrokeScratch? _expandScratch;

  bool get clipsToPathAlone =>
      !inverted && (mode == 'a' || mode == 'i' || mode == 'f');

  VectorPath vectorPath(double frame, VectorPathFactory paths) {
    final exp = expand;
    if (exp == null) return geometry.vectorPath(frame, paths);
    if (isPathStatic && !_lastPathFrame.isNaN) return _cachedPath!;
    if (_lastPathFrame == frame) return _cachedPath!;
    _lastPathFrame = frame;
    final amount = exp.scalar(frame);
    final original = geometry.vectorPath(frame, paths);
    if (amount == 0) return _cachedPath = original;
    final outline = isPathStatic ? PolyPath() : (_expandOutline ??= PolyPath());
    final band = isPathStatic ? PolyPath() : (_expandBand ??= PolyPath());
    final scratch = isPathStatic
        ? StrokeScratch()
        : (_expandScratch ??= StrokeScratch());
    outline.clear();
    band.clear();
    _flattenLeaf(geometry, frame, .01, outline);
    _expandMaskBand(outline, amount, .1, band, scratch);
    final border = paths.create();
    for (var i = 0; i < band.contourCount; i++) {
      final start = band.contourStart[i], end = band.contourEnd[i];
      border.moveTo(band.vx[start], band.vy[start]);
      for (var j = start + 1; j < end; j++) {
        border.lineTo(band.vx[j], band.vy[j]);
      }
      border.close();
    }
    return _cachedPath = paths.combine(
      amount > 0 ? PathOp2D.union : PathOp2D.difference,
      original,
      border,
    );
  }
}

/// Style parameters in composition coordinates (applied after layer transforms).
class _InnerShadow {
  _InnerShadow(this.dx, this.dy, this.argb);
  final double dx, dy;
  final int argb;

  int get opacity => argb >>> 24;

  int channel(int shift) =>
      255 - SwarBlender.div255((255 - ((argb >>> shift) & 255)) * opacity);
}

class _FillEffect {
  _FillEffect(this.color, this.opacity);
  final Track color, opacity;

  bool get isStatic => color.isStatic && opacity.isStatic;

  int argb(double frame) {
    final rgb = color.at(frame);
    return (_clampUnitByte(opacity.scalar(frame)) << 24) |
        (_clampUnitByte(rgb[0]) << 16) |
        (_clampUnitByte(rgb[1]) << 8) |
        _clampUnitByte(rgb[2]);
  }
}

/// Compiled image asset referenced by one or more Lottie `ty: 2` image layers.
///
/// On native platforms, PNG/JPEG/BMP/GIF images are decoded synchronously via
/// `fastvector`'s C11 `stb_image` decoder into an Isolate-transferable
/// premultiplied BGRA8888 [PixelVectorImage]. When native decoding is
/// unavailable (Web) or the format requires a platform codec (e.g. WebP),
/// [encodedBytes] is retained so the Flutter host can decode and attach a
/// [VectorImage] via [attachRuntimeImage].
final class LottieImageAsset {
  LottieImageAsset({
    required this.id,
    required this.width,
    required this.height,
    required this.contentHash1,
    required this.contentHash2,
    required this.format,
    this.encodedBytes,
  });

  static const int maxEncodedBytes = 16 * 1024 * 1024;
  static const int maxDimension = 4096;
  static const int maxPixels = 16 * 1024 * 1024;

  final String id;
  final double width;
  final double height;
  final int contentHash1;
  final int contentHash2;
  final EncodedImageFormat format;
  final Uint8List? encodedBytes;

  PixelVectorImage? _decodedPixels;
  bool _nativeDecodeAttempted = false;
  VectorImage? _runtimeImage;

  /// Already-decoded CPU pixels, or `null` if not yet decoded on CPU.
  PixelVectorImage? get decodedPixels => _decodedPixels;

  /// Resolved image for GPU-backed `VectorCanvas.drawImageRect` (prefers a
  /// zero-copy GPU [VectorImage] attached via [attachRuntimeImage]).
  VectorImage? get vectorImage => _runtimeImage ?? _decodedPixels;

  /// Resolved CPU pixels for software rasterization, lazily decoding
  /// [encodedBytes] on first access via `NativeVectorImageDecoder` when needed.
  PixelVectorImage? get pixelImage {
    final decoded = _decodedPixels;
    if (decoded != null) return decoded;
    final runtime = _runtimeImage;
    if (runtime is PixelVectorImage) return runtime;
    if (_nativeDecodeAttempted) return null;
    _nativeDecodeAttempted = true;
    final bytes = encodedBytes;
    if (bytes == null ||
        !isNativeImageDecodeSupported ||
        format == EncodedImageFormat.webp) {
      return null;
    }
    return _decodedPixels = const NativeVectorImageDecoder().decode(
      bytes,
      options: const ImageDecodeOptions(
        maxDimension: maxDimension,
        maxPixels: maxPixels,
      ),
    );
  }

  /// Whether this asset has not yet been prepared for GPU vector drawing.
  bool get needsGpuPrepare =>
      _runtimeImage == null && _decodedPixels == null && encodedBytes != null;

  /// Whether software rendering requires a platform codec decode (e.g. WebP).
  bool get needsSoftwarePlatformDecode =>
      format == EncodedImageFormat.webp &&
      _decodedPixels == null &&
      _runtimeImage is! PixelVectorImage &&
      encodedBytes != null;

  /// Authored logical width (falling back to decoded pixel width).
  double get effectiveWidth =>
      width > 0 ? width : (vectorImage?.width.toDouble() ?? 0.0);

  /// Authored logical height (falling back to decoded pixel height).
  double get effectiveHeight =>
      height > 0 ? height : (vectorImage?.height.toDouble() ?? 0.0);

  /// Attaches a platform-decoded [VectorImage] (called on the UI isolate).
  void attachRuntimeImage(VectorImage image) {
    _runtimeImage = image;
    if (image is PixelVectorImage && _decodedPixels == null) {
      _decodedPixels = image;
    }
  }

  static final Int8List _b64DecodeTable = _buildB64Table();

  static Int8List _buildB64Table() {
    final t = Int8List(128)..fillRange(0, 128, -1);
    for (var i = 0; i < 26; i++) {
      t[0x41 + i] = i; // A-Z
      t[0x61 + i] = 26 + i; // a-z
    }
    for (var i = 0; i < 10; i++) {
      t[0x30 + i] = 52 + i; // 0-9
    }
    t[0x2B] = 62; // +
    t[0x2D] = 62; // - (base64url)
    t[0x2F] = 63; // /
    t[0x5F] = 63; // _ (base64url)
    return t;
  }

  static (int, int) hashBytes(Uint8List bytes) {
    var h1 = 0x811C9DC5;
    var h2 = 0x9E3779B9;
    final len = bytes.length;
    h1 = _ContentKeyHasher._mul32(h1 ^ len, 0x01000193);
    h2 = _ContentKeyHasher._mul32((h2 + len) & 0xFFFFFFFF, 0x85EBCA6B);
    var i = 0;
    final end4 = len & ~3;
    while (i < end4) {
      final word =
          bytes[i] |
          (bytes[i + 1] << 8) |
          (bytes[i + 2] << 16) |
          (bytes[i + 3] << 24);
      h1 = _ContentKeyHasher._mul32(h1 ^ word, 0x01000193);
      h2 = _ContentKeyHasher._mul32((h2 + word) & 0xFFFFFFFF, 0x85EBCA6B);
      h2 ^= h2 >>> 16;
      i += 4;
    }
    while (i < len) {
      final b = bytes[i++];
      h1 = _ContentKeyHasher._mul32(h1 ^ b, 0x01000193);
      h2 = _ContentKeyHasher._mul32((h2 + b) & 0xFFFFFFFF, 0x85EBCA6B);
    }
    return (h1, h2);
  }

  /// Decodes a JSON-quoted `"data:...;base64,..."` directly from UTF-8 bytes
  /// without allocating an intermediate UTF-16 `String`.
  ///
  /// Returns `null` if the string at [quotePos] is not a valid base64 data URI.
  static Uint8List? decodeDataUriUtf8(Uint8List b, int quotePos) {
    final len = b.length;
    if (quotePos < 0 || quotePos >= len || b[quotePos] != 0x22) return null;
    var p = quotePos + 1;
    while (p < len &&
        (b[p] == 0x20 || b[p] == 0x09 || b[p] == 0x0A || b[p] == 0x0D)) {
      p++;
    }
    // Check case-insensitive "data:" prefix.
    if (p + 5 > len ||
        (b[p] | 0x20) != 0x64 ||
        (b[p + 1] | 0x20) != 0x61 ||
        (b[p + 2] | 0x20) != 0x74 ||
        (b[p + 3] | 0x20) != 0x61 ||
        b[p + 4] != 0x3A) {
      return null;
    }
    p += 5;
    // Scan header up to ',' (stopping at closing '"').
    var comma = -1;
    final metaStart = p;
    while (p < len) {
      final c = b[p];
      if (c == 0x22) return null;
      if (c == 0x2C) {
        comma = p;
        break;
      }
      if (c == 0x5C) {
        p += 2;
        continue;
      }
      p++;
    }
    if (comma < 0) return null;
    // Verify ";base64" or "base64" immediately before comma.
    if (!_endsWithBase64Utf8(b, metaStart, comma)) return null;

    final payloadStart = comma + 1;
    // Find closing '"' (JSON strings in base64 may contain '\/' escapes).
    var end = payloadStart;
    var hasBackslash = false;
    while (end < len) {
      final c = b[end];
      if (c == 0x22) break;
      if (c == 0x5C) {
        hasBackslash = true;
        end += 2;
        continue;
      }
      end++;
    }
    if (end >= len || b[end] != 0x22) return null;
    final span = end - payloadStart;
    if (span <= 0 || span > (maxEncodedBytes * 4) ~/ 3 + 128) return null;

    return _decodeBase64Range(
      b,
      payloadStart,
      end,
      unescapeJsonSlash: hasBackslash,
    );
  }

  static bool _endsWithBase64Utf8(Uint8List b, int start, int end) {
    // Match "base64" (6 bytes) preceded by start or ';'.
    if (end - start < 6) return false;
    final i = end - 6;
    if ((b[i] | 0x20) != 0x62 ||
        (b[i + 1] | 0x20) != 0x61 ||
        (b[i + 2] | 0x20) != 0x73 ||
        (b[i + 3] | 0x20) != 0x65 ||
        b[i + 4] != 0x36 ||
        b[i + 5] != 0x34) {
      return false;
    }
    return i == start || b[i - 1] == 0x3B;
  }

  static Uint8List? _decodeBase64Range(
    Uint8List src,
    int start,
    int end, {
    required bool unescapeJsonSlash,
  }) {
    final table = _b64DecodeTable;
    final maxOut = ((end - start) * 3) ~/ 4 + 3;
    final out = Uint8List(maxOut);
    var outPos = 0;
    var acc = 0;
    var bits = 0;
    var sawPad = false;

    var i = start;
    while (i < end) {
      var c = src[i++];
      if (unescapeJsonSlash && c == 0x5C) {
        if (i >= end) return null;
        final next = src[i++];
        if (next == 0x2F) {
          c = 0x2F; // \/ -> /
        } else if (next == 0x6E || next == 0x72 || next == 0x74) {
          continue; // escaped whitespace \n, \r, \t
        } else {
          return null;
        }
      }
      if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D) continue;
      if (c == 0x3D) {
        sawPad = true;
        continue;
      }
      if (sawPad || c >= 128) return null;
      final v = table[c];
      if (v < 0) return null;
      acc = (acc << 6) | v;
      bits += 6;
      if (bits >= 8) {
        bits -= 8;
        if (outPos >= maxEncodedBytes) return null;
        out[outPos++] = (acc >>> bits) & 0xFF;
      }
    }
    if (outPos == 0 || outPos > maxEncodedBytes) return null;
    return outPos == out.length ? out : Uint8List.sublistView(out, 0, outPos);
  }

  static Uint8List? decodeDataUri(String uri) {
    final trimmed = uri.trim();
    if (trimmed.length < 5) return null;
    final prefix = trimmed.substring(0, 5).toLowerCase();
    if (prefix != 'data:') return null;
    final comma = trimmed.indexOf(',', 5);
    if (comma < 0) return null;
    final meta = trimmed.substring(5, comma).toLowerCase();
    if (!meta.endsWith(';base64') && meta != 'base64') return null;
    final payloadStart = comma + 1;
    final payloadLen = trimmed.length - payloadStart;
    if (payloadLen <= 0 || payloadLen > (maxEncodedBytes * 4) ~/ 3 + 128) {
      return null;
    }
    final table = _b64DecodeTable;
    final out = Uint8List((payloadLen * 3) ~/ 4 + 3);
    var outPos = 0;
    var acc = 0;
    var bits = 0;
    var sawPad = false;
    for (var i = payloadStart; i < trimmed.length; i++) {
      final c = trimmed.codeUnitAt(i);
      if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D) continue;
      if (c == 0x3D) {
        sawPad = true;
        continue;
      }
      if (sawPad || c >= 128) return null;
      final v = table[c];
      if (v < 0) return null;
      acc = (acc << 6) | v;
      bits += 6;
      if (bits >= 8) {
        bits -= 8;
        if (outPos >= maxEncodedBytes) return null;
        out[outPos++] = (acc >>> bits) & 0xFF;
      }
    }
    if (outPos == 0 || outPos > maxEncodedBytes) return null;
    return outPos == out.length ? out : Uint8List.sublistView(out, 0, outPos);
  }

  static (int, int)? _probeDimensions(
    Uint8List bytes,
    EncodedImageFormat format,
  ) {
    final len = bytes.length;
    switch (format) {
      case EncodedImageFormat.png:
        if (len < 24 ||
            bytes[12] != 0x49 ||
            bytes[13] != 0x48 ||
            bytes[14] != 0x44 ||
            bytes[15] != 0x52) {
          return null;
        }
        final w =
            (bytes[16] << 24) |
            (bytes[17] << 16) |
            (bytes[18] << 8) |
            bytes[19];
        final h =
            (bytes[20] << 24) |
            (bytes[21] << 16) |
            (bytes[22] << 8) |
            bytes[23];
        return (w, h);
      case EncodedImageFormat.gif:
        if (len < 10) return null;
        return (bytes[6] | (bytes[7] << 8), bytes[8] | (bytes[9] << 8));
      case EncodedImageFormat.bmp:
        if (len < 26) return null;
        final bd = ByteData.sublistView(bytes);
        final w = bd.getInt32(18, Endian.little);
        final rawH = bd.getInt32(22, Endian.little);
        return (w, rawH < 0 ? -rawH : rawH);
      case EncodedImageFormat.jpeg:
        var i = 2;
        while (i + 4 <= len) {
          if (bytes[i] != 0xFF) return null;
          while (i < len && bytes[i] == 0xFF) {
            i++;
          }
          if (i >= len) return null;
          final marker = bytes[i++];
          if (marker == 0xD9 || marker == 0xDA) return null;
          if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) continue;
          if (i + 2 > len) return null;
          final segLen = (bytes[i] << 8) | bytes[i + 1];
          if (segLen < 2 || i + segLen > len) return null;
          final isSof =
              marker >= 0xC0 &&
              marker <= 0xCF &&
              marker != 0xC4 &&
              marker != 0xC8 &&
              marker != 0xCC;
          if (isSof) {
            if (segLen < 7) return null;
            final h = (bytes[i + 3] << 8) | bytes[i + 4];
            final w = (bytes[i + 5] << 8) | bytes[i + 6];
            return (w, h);
          }
          i += segLen;
        }
        return null;
      case EncodedImageFormat.webp:
        if (len < 30) return null;
        final c0 = bytes[12], c1 = bytes[13], c2 = bytes[14], c3 = bytes[15];
        if (c0 == 0x56 && c1 == 0x50 && c2 == 0x38 && c3 == 0x20) {
          // VP8 lossy
          final w = (bytes[26] | (bytes[27] << 8)) & 0x3FFF;
          final h = (bytes[28] | (bytes[29] << 8)) & 0x3FFF;
          return (w, h);
        }
        if (c0 == 0x56 && c1 == 0x50 && c2 == 0x38 && c3 == 0x4C) {
          // VP8L lossless
          final bits =
              bytes[21] |
              (bytes[22] << 8) |
              (bytes[23] << 16) |
              (bytes[24] << 24);
          return ((bits & 0x3FFF) + 1, ((bits >>> 14) & 0x3FFF) + 1);
        }
        if (c0 == 0x56 && c1 == 0x50 && c2 == 0x38 && c3 == 0x58) {
          // VP8X extended
          final w = 1 + (bytes[24] | (bytes[25] << 8) | (bytes[26] << 16));
          final h = 1 + (bytes[27] | (bytes[28] << 8) | (bytes[29] << 16));
          return (w, h);
        }
        return null;
      default:
        return null;
    }
  }

  static Uint8List? lookupBundleImage(
    Map<String, Uint8List> bundleImages,
    String dir,
    String path,
  ) {
    if (bundleImages.isEmpty) return null;
    String normalize(String raw) {
      var s = raw.replaceAll('\\', '/').trim();
      while (s.startsWith('./')) {
        s = s.substring(2);
      }
      while (s.startsWith('/')) {
        s = s.substring(1);
      }
      while (s.contains('//')) {
        s = s.replaceAll('//', '/');
      }
      return s.toLowerCase();
    }

    final combined = dir.isEmpty ? path : '$dir/$path';
    final candidates = <String>[
      normalize(combined),
      normalize(path),
      if (!combined.contains('/')) 'images/${normalize(path)}',
      if (!combined.contains('/')) 'i/${normalize(path)}',
    ];
    for (final key in candidates) {
      final hit = bundleImages[key];
      if (hit != null) return hit;
    }
    return null;
  }

  static LottieImageAsset? decodeFromBytes({
    required String id,
    required Uint8List bytes,
    required double authoredWidth,
    required double authoredHeight,
  }) {
    if (bytes.isEmpty || bytes.length > maxEncodedBytes) return null;
    final format = VectorImageDecoder.sniff(bytes);
    if (format == EncodedImageFormat.unknown ||
        format == EncodedImageFormat.svg) {
      return null;
    }
    final dims = _probeDimensions(bytes, format);
    if (dims == null) return null;
    final (pw, ph) = dims;
    if (pw <= 0 ||
        ph <= 0 ||
        pw > maxDimension ||
        ph > maxDimension ||
        pw * ph > maxPixels) {
      return null;
    }
    final (h1, h2) = hashBytes(bytes);
    final w = authoredWidth > 0 ? authoredWidth : pw.toDouble();
    final h = authoredHeight > 0 ? authoredHeight : ph.toDouble();
    return LottieImageAsset(
      id: id,
      width: w,
      height: h,
      contentHash1: h1,
      contentHash2: h2,
      format: format,
      encodedBytes: bytes,
    );
  }
}

/// A named timeline marker defined in a Lottie document (`markers`).
final class LottieMarker {
  const LottieMarker({
    required this.name,
    required this.startFrame,
    required this.durationFrames,
  });

  /// Marker comment / label (`cm`).
  final String name;

  /// Start frame in composition frame coordinates (`tm`).
  final double startFrame;

  /// Duration in frames (`dr`, non-negative).
  final double durationFrames;

  /// End frame (`startFrame + durationFrames`).
  double get endFrame => startFrame + durationFrames;

  @override
  bool operator ==(Object other) =>
      other is LottieMarker &&
      other.name == name &&
      other.startFrame == startFrame &&
      other.durationFrames == durationFrames;

  @override
  int get hashCode => Object.hash(name, startFrame, durationFrames);

  @override
  String toString() =>
      'LottieMarker($name, start: $startFrame, duration: $durationFrames)';
}

LottieMarker? _findMarker(List<LottieMarker> markers, String name) {
  for (var i = 0; i < markers.length; i++) {
    if (markers[i].name == name) return markers[i];
  }
  final trimmed = name.trim();
  for (var i = 0; i < markers.length; i++) {
    if (markers[i].name.trim() == trimmed) return markers[i];
  }
  return null;
}

class _LayerCanvasState {
  _LayerCanvasState(this.blendMode);
  final int blendMode;
  late final VectorPaint contentPaint = VectorPaint();
  late final VectorPaint imagePaint = VectorPaint()
    ..filterQuality = FilterQuality2D.medium;
  late final VectorPaint? blendPaint = switch (_resolveBlendMode(blendMode)) {
    final mode? => VectorPaint()..blendMode = mode,
    null => null,
  };
  late final VectorPaint maskAlphaPaint = VectorPaint();
  VectorPath? cachedCombinedMask;
  double lastCombinedMaskFrame = double.nan;
}

class _BlurEffect {
  _BlurEffect(this.blurriness, [this.dimensions = 1]);
  final Track blurriness;

  /// 1 = Horizontal & Vertical, 2 = Horizontal only, 3 = Vertical only.
  final int dimensions;

  late final bool isStatic = blurriness.isStatic;

  /// Matches Skia/Flutter MaskFilter & package:lottie (`r * 0.57735 + 0.5`).
  static double sigmaForRadius(double radius) =>
      radius <= 0.0 ? 0.0 : radius * 0.57735 + 0.5;

  (double, double) sigmas(double frame) {
    final r = blurriness.scalar(frame);
    if (r <= 0.0) return (0.0, 0.0);
    final s = sigmaForRadius(r);
    return switch (dimensions) {
      2 => (s, 0.0),
      3 => (0.0, s),
      _ => (s, s),
    };
  }
}

class _DropShadow {
  _DropShadow({
    required this.color,
    required this.opacity,
    required this.angle,
    required this.distance,
    required this.softness,
    required this.opacityScale,
    required this.isLayerStyle,
    this.shadowOnly = false,
  });

  final Track color; // RGB 0..1
  final Track opacity; // 0..255 (ef.ty:25) or 0..100 (sy.ty:1)
  final Track angle; // degrees
  final Track distance;
  final Track softness;

  /// 1.0 for ef.ty:25 (0..255), 2.55 for sy.ty:1 (0..100%).
  final double opacityScale;

  /// true for sy.ty:1 (light angle Y-up: dx=-cos*d, dy=sin*d);
  /// false for ef.ty:25 (direction clockwise from up: dx=sin*d, dy=-cos*d).
  final bool isLayerStyle;
  final bool shadowOnly;

  late final bool isStatic =
      color.isStatic &&
      opacity.isStatic &&
      angle.isStatic &&
      distance.isStatic &&
      softness.isStatic;

  (double dx, double dy, double sigma, int argb) evaluate(double frame) {
    final op = (opacity.scalar(frame) * opacityScale).round().clamp(0, 255);
    final rgb = color.at(frame);
    final argb =
        (op << 24) |
        ((rgb[0] * 255).round().clamp(0, 255) << 16) |
        ((rgb[1] * 255).round().clamp(0, 255) << 8) |
        (rgb[2] * 255).round().clamp(0, 255);
    final dist = math.max(0.0, distance.scalar(frame));
    final rad = (angle.scalar(frame) % 360.0) * (math.pi / 180.0);
    final double dx, dy;
    if (isLayerStyle) {
      dx = -math.cos(rad) * dist;
      dy = math.sin(rad) * dist;
    } else {
      dx = math.sin(rad) * dist;
      dy = -math.cos(rad) * dist;
    }
    final sigma = _BlurEffect.sigmaForRadius(softness.scalar(frame));
    return (dx, dy, sigma, argb);
  }
}

class _Layer {
  _Layer(
    this.transform,
    this.group,
    this.ip,
    this.op,
    this.hidden, {
    this.child,
    this.image,
    this.offset = 0,
    this.stretch = 1,
    this.timeRemap,
    this.matteType = 0,
    this.masks,
    this.blendMode = 0,
    this.innerShadow,
    this.fillEffect,
    this.blurEffect,
    this.dropShadow,
    this.usesSetMatte = false,
  });
  final _Transform transform;
  _Group? group;
  double ip, op;
  bool hidden;
  _Compiler? child;
  LottieImageAsset? image;
  final double offset, stretch;
  final Track? timeRemap;
  final int matteType;
  List<_Mask>? masks;
  final int blendMode;
  _InnerShadow? innerShadow;
  _FillEffect? fillEffect;
  _BlurEffect? blurEffect;
  _DropShadow? dropShadow;
  final bool usesSetMatte;
  _Layer? matte;
  bool isMatteSource = false;
  int childCount = 0;
  bool get hasChildren => childCount != 0;
  bool get hasContent => group != null || child != null || image != null;
  int index = 0;
  _LayerCanvasState? _canvas;
  _LayerCanvasState _ensureCanvas() => _canvas ??= _LayerCanvasState(blendMode);
  VectorPaint get contentPaint => _ensureCanvas().contentPaint;
  VectorPaint? get blendPaint => _ensureCanvas().blendPaint;
  VectorPaint get _maskAlphaPaint => _ensureCanvas().maskAlphaPaint;
  _Layer? parent;

  void stripHiddenContent() {
    group = null;
    child = null;
    image = null;
    masks = null;
    innerShadow = null;
    fillEffect = null;
    blurEffect = null;
    dropShadow = null;
    matte = null;
  }

  // Accumulate inherited properties from the nearest cached ancestor.
  // A forward parent reference may span the entire layer array.
  static const _known = 1,
      _animated = 2,
      _rotated = 4,
      _transformed = 8,
      _dynamicProps = 16;
  int _chainFlags = 0;

  int get _inherited {
    if (_chainFlags != 0) return _chainFlags;
    final p = parent;
    if (p == null || p._chainFlags != 0) {
      return _cacheFlags(p?._chainFlags ?? _known);
    }
    final path = <_Layer>[this];
    _Layer? ancestor = p;
    while (ancestor != null && ancestor._chainFlags == 0) {
      path.add(ancestor);
      ancestor = ancestor.parent;
    }
    var flags = ancestor?._chainFlags ?? _known;
    for (var i = path.length - 1; i >= 0; i--) {
      flags = path[i]._cacheFlags(flags);
    }
    return flags;
  }

  int _cacheFlags(int flags) {
    if (!transform.isSpatialStatic) flags |= _animated;
    if (!transform.isAxisAligned) flags |= _rotated;
    if (!transform.isSpatialIdentity) flags |= _transformed;
    if (flags & _dynamicProps == 0 &&
        (!transform.isStatic ||
            !(timeRemap?.isStatic ?? true) ||
            !(group?.isStatic ?? true) ||
            !(fillEffect?.isStatic ?? true) ||
            !(blurEffect?.isStatic ?? true) ||
            !(dropShadow?.isStatic ?? true) ||
            !(masks?.every((m) => m.isStatic) ?? true))) {
      flags |= _dynamicProps;
    }
    return _chainFlags = flags;
  }

  bool get isLayerPropsStatic => _inherited & _dynamicProps == 0;
  bool get hasStaticSpatialChain => _inherited & _animated == 0;
  bool get hasAxisAlignedSpatialChain => _inherited & _rotated == 0;
  bool get hasAnySpatialTransform => _inherited & _transformed != 0;
  late final bool isStatic = isLayerPropsStatic && (child?.isStatic ?? true);

  double childFrame(double frame) => timeRemap != null
      ? timeRemap!.scalar(frame) * child!.fps
      : (frame - offset) / stretch;

  bool isStaticInRange(
    double rangeStart,
    double rangeEnd, {
    bool startClosed = true,
    bool endClosed = false,
  }) {
    if (hidden || !hasContent) return true;
    if (rangeStart >= rangeEnd) return true;
    final alwaysHidden =
        rangeStart >= op || (endClosed ? rangeEnd < ip : rangeEnd <= ip);
    if (alwaysHidden) return true;
    final alwaysVisible =
        rangeStart >= ip && (endClosed ? rangeEnd < op : rangeEnd <= op);
    if (!alwaysVisible) return false;
    if (!isLayerPropsStatic) return false;
    if (child != null) {
      if (timeRemap != null) {
        return timeRemap!.isStatic;
      }
      if (stretch > 0) {
        return child!.isStaticInRange(
          (rangeStart - offset) / stretch,
          (rangeEnd - offset) / stretch,
          startClosed: startClosed,
          endClosed: endClosed,
        );
      }
      return child!.isStaticInRange(
        (rangeEnd - offset) / stretch,
        (rangeStart - offset) / stretch,
        startClosed: endClosed,
        endClosed: startClosed,
      );
    }
    return true;
  }

  late final bool hasActiveMasks = masks?.any((m) => m.mode != 'n') ?? false;
  late final bool hasStaticMaskCoverage =
      masks?.every((m) => m.mode == 'n' || m.isStatic) ?? false;
  late final bool _hasStaticCombinedMask = () {
    final list = masks;
    if (list == null || list.isEmpty) return true;
    var hasCombined = false;
    var needsLocalBounds = false;
    for (var i = 0; i < list.length; i++) {
      final m = list[i];
      if (m.mode == 'n') continue;
      if (!m.isPathStatic) return false;
      if (m.inverted) {
        needsLocalBounds = true;
      } else if (m.mode == 's' && !hasCombined) {
        needsLocalBounds = true;
      }
      hasCombined = true;
    }
    return !needsLocalBounds || (child == null && (group?.isStatic ?? true));
  }();
  late final bool usesNonNormalBlend =
      blendMode != 0 || (child?.hasNonNormalBlend ?? false);

  Rect2D? _cachedWorldBounds;
  double _lastWorldBoundsFrame = double.nan;
  double _wbFrame = double.nan;
  bool _wbHas = false;
  double _wbL = 0, _wbT = 0, _wbR = 0, _wbB = 0;

  void applyParents(VectorCanvas canvas, double frame) {
    final p = parent;
    if (p != null && p.hasAnySpatialTransform) {
      if (p.parent == null) {
        p._applyTransform(canvas, frame);
      } else {
        final path = <_Layer>[];
        for (_Layer? node = p; node != null; node = node.parent) {
          if (!node.transform.isSpatialIdentity) path.add(node);
        }
        for (var i = path.length - 1; i >= 0; i--) {
          path[i]._applyTransform(canvas, frame);
        }
      }
    }
    _applyTransform(canvas, frame);
  }

  void _applyTransform(VectorCanvas canvas, double frame) {
    if (!transform.isSpatialIdentity) {
      if (transform.isTranslationOnly) {
        transform._evalTranslation(frame);
        if (transform._dx != 0 || transform._dy != 0) {
          canvas.translate(transform._dx, transform._dy);
        }
      } else {
        canvas.transform(transform._canvasTransform(frame));
      }
    }
  }

  bool writeWorldBounds(double frame, Float64List out4, Float64List tmp4) {
    if (!visible(frame)) return false;
    if ((child == null && isStatic && !_wbFrame.isNaN) || _wbFrame == frame) {
      if (!_wbHas) return false;
      out4[0] = _wbL;
      out4[1] = _wbT;
      out4[2] = _wbR;
      out4[3] = _wbB;
      return true;
    }
    _wbFrame = frame;
    var has = false;
    double l = 0, t = 0, r = 0, b = 0;
    final g = group;
    if (g != null && g.writeDrawBounds(frame, out4, tmp4)) {
      has = true;
      l = out4[0];
      t = out4[1];
      r = out4[2];
      b = out4[3];
    }
    final c = child;
    if (c != null && c.writeWorldBounds(childFrame(frame), out4, tmp4)) {
      if (!has) {
        has = true;
        l = out4[0];
        t = out4[1];
        r = out4[2];
        b = out4[3];
      } else {
        if (out4[0] < l) l = out4[0];
        if (out4[1] < t) t = out4[1];
        if (out4[2] > r) r = out4[2];
        if (out4[3] > b) b = out4[3];
      }
    }
    final img = image;
    if (img != null) {
      final iw = img.effectiveWidth;
      final ih = img.effectiveHeight;
      if (iw > 0 && ih > 0) {
        if (!has) {
          has = true;
          l = 0.0;
          t = 0.0;
          r = iw;
          b = ih;
        } else {
          if (0.0 < l) l = 0.0;
          if (0.0 < t) t = 0.0;
          if (iw > r) r = iw;
          if (ih > b) b = ih;
        }
      }
    }
    if (!has) {
      _wbHas = false;
      return false;
    }
    final ms = masks;
    if (ms != null &&
        (ms.length == 1 && ms.single.clipsToPathAlone ||
            ms.every((m) => m.mode == 'a' && !m.inverted))) {
      var hasMask = false;
      double ml = 0, mt = 0, mr = 0, mb = 0;
      for (var i = 0; i < ms.length; i++) {
        final m = ms[i];
        if (m.clipsToPathAlone && m.geometry.writeBounds(frame, tmp4)) {
          final exp = m.expand?.scalar(frame) ?? 0.0;
          final pad = exp > 0.0 ? exp : 0.0;
          final x0 = tmp4[0] - pad, y0 = tmp4[1] - pad;
          final x1 = tmp4[2] + pad, y1 = tmp4[3] + pad;
          if (!hasMask) {
            hasMask = true;
            ml = x0;
            mt = y0;
            mr = x1;
            mb = y1;
          } else {
            if (x0 < ml) ml = x0;
            if (y0 < mt) mt = y0;
            if (x1 > mr) mr = x1;
            if (y1 > mb) mb = y1;
          }
        }
      }
      if (hasMask) {
        if (ml > l) l = ml;
        if (mt > t) t = mt;
        if (mr < r) r = mr;
        if (mb < b) b = mb;
        if (l >= r || t >= b) {
          _wbHas = false;
          return false;
        }
      }
    }
    for (_Layer? p = this; p != null; p = p.parent) {
      p.transform.transformBoundsInto(l, t, r, b, frame, out4);
      l = out4[0];
      t = out4[1];
      r = out4[2];
      b = out4[3];
    }
    final blur = blurEffect;
    if (blur != null) {
      final (sx, sy) = blur.sigmas(frame);
      if (sx > 0.0) {
        final px = (sx * 3.0).ceilToDouble();
        l -= px;
        r += px;
      }
      if (sy > 0.0) {
        final py = (sy * 3.0).ceilToDouble();
        t -= py;
        b += py;
      }
    }
    final ds = dropShadow;
    if (ds != null) {
      final (dx, dy, sigma, argb) = ds.evaluate(frame);
      if ((argb >>> 24) > 0) {
        final pad = sigma > 0.0 ? (sigma * 3.0).ceilToDouble() : 1.0;
        final sl = l + dx - pad;
        final st = t + dy - pad;
        final sr = r + dx + pad;
        final sb = b + dy + pad;
        if (ds.shadowOnly) {
          l = sl;
          t = st;
          r = sr;
          b = sb;
        } else {
          if (sl < l) l = sl;
          if (st < t) t = st;
          if (sr > r) r = sr;
          if (sb > b) b = sb;
        }
      } else if (ds.shadowOnly) {
        _wbHas = false;
        return false;
      }
    }
    _wbHas = true;
    _wbL = l;
    _wbT = t;
    _wbR = r;
    _wbB = b;
    out4[0] = l;
    out4[1] = t;
    out4[2] = r;
    out4[3] = b;
    return true;
  }

  Rect2D? worldBounds(double frame) {
    if (!visible(frame)) return null;
    if (child == null && isStatic && !_lastWorldBoundsFrame.isNaN) {
      return _cachedWorldBounds;
    }
    if (_lastWorldBoundsFrame == frame) return _cachedWorldBounds;
    _lastWorldBoundsFrame = frame;
    var bounds = _localContentBounds(frame);
    if (bounds == null) return _cachedWorldBounds = null;
    if (masks != null &&
        (masks!.length == 1 && masks!.single.clipsToPathAlone ||
            masks!.every((m) => m.mode == 'a' && !m.inverted))) {
      Rect2D? maskBounds;
      for (var i = 0; i < masks!.length; i++) {
        final m = masks![i];
        if (m.clipsToPathAlone) {
          final mb = m.geometry
              .pathBounds(frame)
              ?.inflate(math.max(0, m.expand?.scalar(frame) ?? 0));
          if (mb != null) maskBounds = _unionRect(maskBounds, mb);
        }
      }
      if (maskBounds != null) {
        bounds = bounds.intersect(maskBounds);
        if (bounds.isEmpty) return _cachedWorldBounds = null;
      }
    }
    for (_Layer? p = this; p != null; p = p.parent) {
      bounds = p.transform.transformRect(bounds!, frame);
    }
    final blur = blurEffect;
    if (blur != null) {
      final (sx, sy) = blur.sigmas(frame);
      if (sx > 0.0 || sy > 0.0) {
        final px = sx > 0.0 ? (sx * 3.0).ceilToDouble() : 0.0;
        final py = sy > 0.0 ? (sy * 3.0).ceilToDouble() : 0.0;
        bounds = Rect2D.fromLTRB(
          bounds!.left - px,
          bounds.top - py,
          bounds.right + px,
          bounds.bottom + py,
        );
      }
    }
    final ds = dropShadow;
    if (ds != null) {
      final (dx, dy, sigma, argb) = ds.evaluate(frame);
      if ((argb >>> 24) > 0) {
        final pad = sigma > 0.0 ? (sigma * 3.0).ceilToDouble() : 1.0;
        final sRect = Rect2D.fromLTRB(
          bounds!.left + dx - pad,
          bounds.top + dy - pad,
          bounds.right + dx + pad,
          bounds.bottom + dy + pad,
        );
        bounds = ds.shadowOnly ? sRect : _unionRect(bounds, sRect);
      } else if (ds.shadowOnly) {
        return _cachedWorldBounds = null;
      }
    }
    return _cachedWorldBounds = bounds;
  }

  Rect2D? _localContentBounds(double frame) {
    var bounds = group?.drawBounds(frame);
    final img = image;
    if (img != null) {
      final iw = img.effectiveWidth;
      final ih = img.effectiveHeight;
      if (iw > 0 && ih > 0) {
        bounds = _unionRect(bounds, Rect2D.fromLTWH(0, 0, iw, ih));
      }
    }
    if (child != null) {
      bounds = _unionRect(bounds, child!.worldBounds(childFrame(frame)));
    }
    return bounds;
  }

  bool visible(double frame) =>
      !hidden && hasContent && frame >= ip && frame < op;

  void _drawImage(VectorCanvas canvas, int alpha) {
    final img = image;
    if (img == null || alpha == 0) return;
    final resolved = canvas.capabilities.supportsNativeBezier
        ? img.vectorImage
        : img.pixelImage;
    if (resolved == null) return;
    final iw = img.effectiveWidth;
    final ih = img.effectiveHeight;
    if (iw <= 0 || ih <= 0) return;
    final paint = _ensureCanvas().imagePaint
      ..color = Color32.fromARGB(alpha, 0, 0, 0);
    canvas.drawImageRect(
      resolved,
      Rect2D.fromLTWH(
        0,
        0,
        resolved.width.toDouble(),
        resolved.height.toDouble(),
      ),
      Rect2D.fromLTWH(0, 0, iw, ih),
      paint,
    );
  }

  int layerAlpha(double frame, int parentAlpha) =>
      (parentAlpha *
              _clampOpacityPercent(transform.opacity.scalar(frame)) /
              100)
          .toInt()
          .clamp(0, 255);

  int singleMaskAlpha(double frame) {
    final ms = masks;
    if (ms != null && ms.length == 1 && ms[0].clipsToPathAlone) {
      return (_clampPercent(ms[0].opacity.scalar(frame)) * 255 / 100)
          .round()
          .clamp(0, 255);
    }
    return 255;
  }

  int effectiveAlpha(double frame, int parentAlpha) =>
      (layerAlpha(frame, parentAlpha) * singleMaskAlpha(frame) / 255).round();

  void draw(
    VectorCanvas canvas,
    double frame,
    int parentAlpha, {
    bool alphaOnly = false,
    bool applyBlendMode = true,
    bool applyDropShadow = true,
    bool applyBlur = true,
  }) {
    if (!visible(frame)) return;
    final alpha = layerAlpha(frame, parentAlpha);
    final maskAlpha = singleMaskAlpha(frame);
    if (alpha == 0 || maskAlpha == 0) return;
    final cf = child != null ? childFrame(frame) : 0.0;
    final uiBlendMode = applyBlendMode ? _resolveBlendMode(blendMode) : null;
    final ds = applyDropShadow && !alphaOnly ? dropShadow : null;
    if (ds != null) {
      final (dx, dy, sigma, argb) = ds.evaluate(frame);
      final rawBounds = worldBounds(frame)?.inflate(1);
      final shadowAlpha = SwarBlender.div255(
        (argb >>> 24) * SwarBlender.div255(alpha * maskAlpha),
      );
      if (shadowAlpha > 0 && rawBounds != null) {
        final shadowColor = Color32((argb & 0xFFFFFF) | (shadowAlpha << 24));
        final filter = VectorColorFilter.mode(shadowColor, BlendMode2D.srcIn);
        canvas.save();
        if (dx != 0.0 || dy != 0.0) canvas.translate(dx, dy);
        if (sigma > 0.0) {
          canvas.saveBlurLayer(rawBounds, sigma, sigma, colorFilter: filter);
        } else {
          canvas.saveLayer(
            rawBounds,
            VectorPaint()
              ..blendMode = uiBlendMode ?? BlendMode2D.srcOver
              ..colorFilter = filter,
          );
        }
        draw(
          canvas,
          frame,
          255,
          alphaOnly: true,
          applyBlendMode: false,
          applyDropShadow: false,
          applyBlur: applyBlur,
        );
        canvas.restore();
        canvas.restore();
      }
      if (ds.shadowOnly) return;
      draw(
        canvas,
        frame,
        parentAlpha,
        alphaOnly: alphaOnly,
        applyBlendMode: applyBlendMode,
        applyDropShadow: false,
        applyBlur: applyBlur,
      );
      return;
    }
    final blur = applyBlur ? blurEffect : null;
    if (blur != null) {
      final (sx, sy) = blur.sigmas(frame);
      if (sx > 0.0 || sy > 0.0) {
        final bounds = worldBounds(frame)?.inflate(1);
        canvas.saveBlurLayer(bounds, sx, sy);
        draw(
          canvas,
          frame,
          parentAlpha,
          alphaOnly: alphaOnly,
          applyBlendMode: applyBlendMode,
          applyDropShadow: false,
          applyBlur: false,
        );
        canvas.restore();
        return;
      }
    }
    final fill = fillEffect?.argb(frame);
    if (fill != null && (!alphaOnly || fill >>> 24 != 255)) {
      final bounds = worldBounds(frame)?.inflate(1);
      if (bounds == null) return;
      final opacity = SwarBlender.div255((fill >>> 24) * maskAlpha);
      if (opacity == 0) return;
      canvas.saveLayer(
        bounds,
        VectorPaint()
          ..blendMode = uiBlendMode ?? BlendMode2D.srcOver
          ..colorFilter = VectorColorFilter.mode(
            Color32((fill & 0xffffff) | (opacity << 24)),
            BlendMode2D.srcIn,
          ),
      );
      _drawContent(canvas, frame, cf, alpha);
      canvas.restore();
      return;
    }
    final shadow = alphaOnly && alpha == 255 && maskAlpha == 255
        ? null
        : innerShadow;
    if (shadow != null) {
      final bounds = worldBounds(frame)?.inflate(1);
      if (bounds == null) return;
      final opacity = SwarBlender.div255(alpha * maskAlpha);
      canvas.applyInnerShadow(
        bounds,
        Offset2D(shadow.dx, shadow.dy),
        Color32(shadow.argb),
        (target) => _drawContent(target, frame, cf, 255),
        paint: VectorPaint()
          ..blendMode = uiBlendMode ?? BlendMode2D.srcOver
          ..color = Color32.fromARGB(opacity, 0, 0, 0),
      );
      return;
    }
    if (!hasAnySpatialTransform && !hasActiveMasks && uiBlendMode == null) {
      group?.draw(canvas, frame, alpha);
      _drawImage(canvas, alpha);
      child?.draw(canvas, cf, alpha);
      return;
    }
    if (uiBlendMode != null) {
      final bounds = worldBounds(frame)?.inflate(1) ?? Rect2D.largest;
      canvas.saveLayer(bounds, blendPaint!);
    } else {
      canvas.save();
    }
    applyParents(canvas, frame);
    if (hasActiveMasks && _hasComplexMaskOpacity(frame)) {
      _drawWithComplexCanvasMasks(canvas, frame, cf, alpha);
      canvas.restore();
      return;
    }
    if (hasActiveMasks) {
      _applyCanvasMasks(canvas, frame);
    }
    if (maskAlpha != 255) {
      var localBounds = _localContentBounds(frame);
      if (localBounds != null) {
        final m = masks![0];
        final mb = m.geometry
            .pathBounds(frame)
            ?.inflate(math.max(0.0, m.expand?.scalar(frame) ?? 0.0));
        if (mb != null) {
          localBounds = localBounds.intersect(mb);
        }
        if (localBounds.isEmpty) {
          canvas.restore();
          return;
        }
      }
      canvas.saveLayer(
        localBounds?.inflate(1),
        _maskAlphaPaint..color = Color32.fromARGB(maskAlpha, 0, 0, 0),
      );
    }
    group?.draw(canvas, frame, alpha);
    _drawImage(canvas, alpha);
    child?.draw(canvas, cf, alpha);
    if (maskAlpha != 255) canvas.restore();
    canvas.restore();
  }

  bool _hasComplexMaskOpacity(double frame) {
    final list = masks;
    if (list == null || list.isEmpty) return false;
    if (list.length == 1 && list[0].clipsToPathAlone) return false;
    for (var i = 0; i < list.length; i++) {
      final m = list[i];
      if (m.mode == 'n') continue;
      if (_clampOpacityPercent(m.opacity.scalar(frame)) < 100) return true;
    }
    return false;
  }

  void _drawWithComplexCanvasMasks(
    VectorCanvas canvas,
    double frame,
    double cf,
    int alpha,
  ) {
    final list = masks!;
    final bounds = (_localContentBounds(frame) ?? Rect2D.largest).inflate(1);
    canvas.saveLayer(bounds, VectorPaint());
    group?.draw(canvas, frame, alpha);
    _drawImage(canvas, alpha);
    child?.draw(canvas, cf, alpha);
    canvas.saveLayer(bounds, VectorPaint()..blendMode = BlendMode2D.dstIn);
    final opaqueWhite = VectorPaint()..color = const Color32(0xFFFFFFFF);
    var started = false;
    for (var i = 0; i < list.length; i++) {
      final m = list[i];
      if (m.mode == 'n') continue;
      final mAlpha = (_clampPercent(m.opacity.scalar(frame)) * 255 / 100)
          .round()
          .clamp(0, 255);
      final p = m.vectorPath(frame, canvas.paths);
      if (!started && m.mode == 's') {
        canvas.drawRect(bounds, opaqueWhite);
      }
      final blend = !started && m.mode != 's'
          ? BlendMode2D.srcOver
          : switch (m.mode) {
              's' => BlendMode2D.dstOut,
              'i' => BlendMode2D.dstIn,
              'f' => BlendMode2D.xor,
              _ => BlendMode2D.srcOver,
            };
      if (m.inverted) {
        canvas.saveLayer(bounds, VectorPaint()..blendMode = blend);
        canvas.drawRect(bounds, opaqueWhite);
        if (mAlpha > 0) {
          canvas.drawBezierPath(
            p,
            VectorPaint()
              ..blendMode = BlendMode2D.dstOut
              ..color = Color32.fromARGB(mAlpha, 255, 255, 255),
          );
        }
        canvas.restore();
      } else if (blend == BlendMode2D.dstIn) {
        // drawPath(dstIn) in Skia skips pixels outside p; isolate in a
        // saveLayer(dstIn) so the empty area outside p clears uncovered mask pixels.
        canvas.saveLayer(bounds, VectorPaint()..blendMode = BlendMode2D.dstIn);
        if (mAlpha > 0) {
          canvas.drawBezierPath(
            p,
            VectorPaint()..color = Color32.fromARGB(mAlpha, 255, 255, 255),
          );
        }
        canvas.restore();
      } else if (mAlpha > 0) {
        canvas.drawBezierPath(
          p,
          VectorPaint()
            ..blendMode = blend
            ..color = Color32.fromARGB(mAlpha, 255, 255, 255),
        );
      }
      started = true;
    }
    canvas.restore();
    canvas.restore();
  }

  void _drawContent(
    VectorCanvas canvas,
    double frame,
    double childFrame,
    int alpha,
  ) {
    canvas.save();
    applyParents(canvas, frame);
    if (hasActiveMasks && _hasComplexMaskOpacity(frame)) {
      _drawWithComplexCanvasMasks(canvas, frame, childFrame, alpha);
      canvas.restore();
      return;
    }
    if (hasActiveMasks) _applyCanvasMasks(canvas, frame);
    group?.draw(canvas, frame, alpha);
    _drawImage(canvas, alpha);
    child?.draw(canvas, childFrame, alpha);
    canvas.restore();
  }

  void _applyCanvasMasks(VectorCanvas canvas, double frame) {
    final list = masks;
    if (list == null || list.isEmpty) return;
    if (list.length == 1) {
      final m = list[0];
      if (m.clipsToPathAlone) {
        canvas.clipPath(m.vectorPath(frame, canvas.paths));
        return;
      }
      if (m.mode == 'n') return;
    }
    final ui = _ensureCanvas();
    if ((_hasStaticCombinedMask && !ui.lastCombinedMaskFrame.isNaN) ||
        ui.lastCombinedMaskFrame == frame) {
      final cached = ui.cachedCombinedMask;
      if (cached != null) canvas.clipPath(cached);
      return;
    }
    VectorPath? combined;
    Rect2D? localBounds;
    for (var i = 0; i < list.length; i++) {
      final m = list[i];
      if (m.mode == 'n') continue;
      var p = m.vectorPath(frame, canvas.paths);
      if (m.inverted) {
        final b = localBounds ??= _localContentBounds(frame) ?? Rect2D.largest;
        p = canvas.paths.combine(
          PathOp2D.difference,
          canvas.paths.create()..addRect(b),
          p,
        );
      }
      if (m.mode == 'a') {
        combined = combined == null
            ? p
            : canvas.paths.combine(PathOp2D.union, combined, p);
      } else if (m.mode == 's') {
        // Masks are authored in layer-local coordinates and this method runs
        // after the layer/parent transforms have been installed on VectorCanvas.
        // Using worldBounds here applies those transforms a second time.
        final base =
            combined ??
            (canvas.paths.create()..addRect(
              localBounds ??= _localContentBounds(frame) ?? Rect2D.largest,
            ));
        combined = canvas.paths.combine(PathOp2D.difference, base, p);
      } else if (m.mode == 'i') {
        combined = combined == null
            ? p
            : canvas.paths.combine(PathOp2D.intersect, combined, p);
      } else if (m.mode == 'f') {
        combined = combined == null
            ? p
            : canvas.paths.combine(PathOp2D.xor, combined, p);
      }
    }
    ui.lastCombinedMaskFrame = frame;
    ui.cachedCombinedMask = combined;
    if (combined != null) {
      canvas.clipPath(combined);
    }
  }
}

BlendMode2D? _resolveBlendMode(int bm) => switch (bm) {
  1 => BlendMode2D.multiply,
  2 => BlendMode2D.screen,
  3 => BlendMode2D.overlay,
  4 => BlendMode2D.darken,
  5 => BlendMode2D.lighten,
  6 => BlendMode2D.colorDodge,
  7 => BlendMode2D.colorBurn,
  8 => BlendMode2D.hardLight,
  9 => BlendMode2D.softLight,
  10 => BlendMode2D.difference,
  11 => BlendMode2D.exclusion,
  12 => BlendMode2D.hue,
  13 => BlendMode2D.saturation,
  14 => BlendMode2D.color,
  15 => BlendMode2D.luminosity,
  16 => BlendMode2D.plus,
  _ => null,
};

final class _GroupCanvasState {
  VectorPath? cachedPath;
  VectorPath? ownedPath;
  double lastFrame = double.nan;
  Rect2D? cachedPathBounds;
  Rect2D? cachedDrawBounds;
  double lastPathBoundsFrame = double.nan;
  double lastDrawBoundsFrame = double.nan;
}

class _Group implements _PathSource, _Draw {
  _Group(List<_PathSource> sources, List<_Draw> draws, this.transform)
    : _sources = _packSources(sources),
      _draws = _packDraws(draws);

  _Group._packed(this._sources, this._draws, this.transform);

  static Object _packSources(List<_PathSource> list) => list.length == 1
      ? list[0]
      : (list.isEmpty
            ? const <_PathSource>[]
            : List<_PathSource>.of(list, growable: false));

  static Object _packDraws(List<_Draw> list) => list.length == 1
      ? list[0]
      : (list.isEmpty
            ? const <_Draw>[]
            : List<_Draw>.of(list, growable: false));

  Object _sources;
  final Object _draws;
  final _Transform transform;
  int _flags = 0;
  List<_Draw>? _softwareDraws;
  _Style? _singlePaint;
  _GroupCanvasState? _canvas;

  @pragma('vm:prefer-inline')
  int get sourceCount => _sources is List ? (_sources as List).length : 1;

  @pragma('vm:prefer-inline')
  _PathSource sourceAt(int i) => _sources is List
      ? (_sources as List<_PathSource>)[i]
      : _sources as _PathSource;

  List<_PathSource> get sources => _sources is List
      ? _sources as List<_PathSource>
      : <_PathSource>[_sources as _PathSource];

  @pragma('vm:prefer-inline')
  int get drawCount => _draws is List ? _draws.length : 1;

  @pragma('vm:prefer-inline')
  _Draw drawAt(int i) =>
      _draws is List ? (_draws as List<_Draw>)[i] : _draws as _Draw;

  List<_Draw> get draws =>
      _draws is List ? _draws as List<_Draw> : <_Draw>[_draws as _Draw];

  void unwrapSources(void Function(_PathSource) visitSource) {
    final raw = _sources;
    if (raw is List) {
      final list = raw as List<_PathSource>;
      for (var i = 0; i < list.length; i++) {
        var s = list[i];
        if (s is _Shape) {
          var next = s.content;
          while (next is _Shape) {
            next = next.content;
          }
          s = list[i] = next;
        }
        visitSource(s);
      }
    } else {
      var s = raw as _PathSource;
      if (s is _Shape) {
        var next = s.content;
        while (next is _Shape) {
          next = next.content;
        }
        s = _sources = next;
      }
      visitSource(s);
    }
  }

  static const int _fFlagsInit = 1 << 0;
  static const int _fHasPathContent = 1 << 1;
  static const int _fHasBooleanPath = 1 << 2;
  static const int _fIsStatic = 1 << 3;
  static const int _fIsPathStatic = 1 << 4;
  static const int _fSinglePaintInit = 1 << 5;
  static const int _fUnwrapped = 1 << 6;

  void _initFlags() {
    var f = _fFlagsInit;
    var hasPath = false;
    var hasBool = false;
    var srcStatic = true;
    var srcPathStatic = true;
    final sn = sourceCount;
    for (var i = 0; i < sn; i++) {
      final s = sourceAt(i);
      if (!hasPath && (s is! _Group || s.hasPathContent)) hasPath = true;
      if (!hasBool && _hasBooleanPath(s)) hasBool = true;
      if (srcStatic && !s.isStatic) srcStatic = false;
      if (srcPathStatic && !s.isPathStatic) srcPathStatic = false;
    }
    var drawStatic = srcStatic && transform.isStatic;
    if (drawStatic) {
      final dn = drawCount;
      for (var i = 0; i < dn; i++) {
        if (!drawAt(i).isStatic) {
          drawStatic = false;
          break;
        }
      }
    }
    if (hasPath) f |= _fHasPathContent;
    if (hasBool) f |= _fHasBooleanPath;
    if (drawStatic) f |= _fIsStatic;
    if (srcPathStatic && transform.isSpatialStatic) f |= _fIsPathStatic;
    _flags |= f;
  }

  bool get hasPathContent {
    if ((_flags & _fFlagsInit) == 0) _initFlags();
    return (_flags & _fHasPathContent) != 0;
  }

  bool get hasBooleanPath {
    if ((_flags & _fFlagsInit) == 0) _initFlags();
    return (_flags & _fHasBooleanPath) != 0;
  }

  @override
  bool get isStatic {
    if ((_flags & _fFlagsInit) == 0) _initFlags();
    return (_flags & _fIsStatic) != 0;
  }

  @override
  bool get isPathStatic {
    if ((_flags & _fFlagsInit) == 0) _initFlags();
    return (_flags & _fIsPathStatic) != 0;
  }

  // Software traversal can bypass groups that cannot change their children's
  // drawing. Keep the original tree for paths, bounds and content keys.
  List<_Draw> get softwareDraws => _softwareDraws ??= _flattenIdentityDraws();

  List<_Draw> _flattenIdentityDraws() {
    final dn = drawCount;
    if (dn == 0) return const <_Draw>[];
    if (dn == 1) {
      final child = drawAt(0);
      return child is _Group && child.transform.isDrawIdentity
          ? child.softwareDraws
          : draws;
    }
    final list = _draws as List<_Draw>;
    List<_Draw>? flat;
    for (var i = 0; i < dn; i++) {
      final draw = list[i];
      if (draw is _Group && draw.transform.isDrawIdentity) {
        flat ??= list.sublist(0, i);
        flat.addAll(draw.softwareDraws);
      } else {
        flat?.add(draw);
      }
    }
    return flat ?? list;
  }

  // Multiple paint commands must first composite together using source-over.
  _Style? get singlePaint {
    if ((_flags & _fSinglePaintInit) != 0) return _singlePaint;
    _flags |= _fSinglePaintInit;
    final sw = softwareDraws;
    if (sw.length != 1) return _singlePaint = null;
    final only = sw.single;
    return _singlePaint = switch (only) {
      _Style style => style,
      _Group group => group.singlePaint,
      _ => null,
    };
  }

  _GroupCanvasState _ensureCanvas() => _canvas ??= _GroupCanvasState();

  @override
  VectorPath vectorPath(double frame, VectorPathFactory paths) {
    final ui = _ensureCanvas();
    if (ui.cachedPath != null && (isPathStatic || ui.lastFrame == frame)) {
      return ui.cachedPath!;
    }
    ui.lastFrame = frame;
    final sn = sourceCount;
    if (transform.isSpatialIdentity && sn == 1) {
      return ui.cachedPath = sourceAt(0).vectorPath(frame, paths);
    }
    final path = (ui.ownedPath ??= paths.create())..reset();
    if (transform.isSpatialIdentity) {
      for (var i = sn - 1; i >= 0; i--) {
        path.addPath(sourceAt(i).vectorPath(frame, paths), Offset2D.zero);
      }
    } else if (transform.isTranslationOnly) {
      transform._evalTranslation(frame);
      final offset = Offset2D(transform._dx, transform._dy);
      for (var i = sn - 1; i >= 0; i--) {
        path.addPath(sourceAt(i).vectorPath(frame, paths), offset);
      }
    } else {
      final matrix = transform._canvasTransform(frame);
      for (var i = sn - 1; i >= 0; i--) {
        path.addPath(
          sourceAt(i).vectorPath(frame, paths),
          Offset2D.zero,
          transform: matrix,
        );
      }
    }
    return ui.cachedPath = path;
  }

  @override
  Rect2D? pathBounds(double frame) {
    final ui = _ensureCanvas();
    if (isPathStatic && !ui.lastPathBoundsFrame.isNaN) {
      return ui.cachedPathBounds;
    }
    if (ui.lastPathBoundsFrame == frame) return ui.cachedPathBounds;
    ui.lastPathBoundsFrame = frame;
    Rect2D? acc;
    final sn = sourceCount;
    for (var i = 0; i < sn; i++) {
      acc = _unionRect(acc, sourceAt(i).pathBounds(frame));
    }
    if (acc == null) return ui.cachedPathBounds = null;
    return ui.cachedPathBounds = transform.transformRect(acc, frame);
  }

  bool writeDrawBounds(double frame, Float64List out4, Float64List tmp4) {
    if (_clampOpacityPercent(transform.opacity.scalar(frame)) <= 0) {
      return false;
    }
    var has = false;
    double l = 0, t = 0, r = 0, b = 0;
    final dn = drawCount;
    for (var i = 0; i < dn; i++) {
      final d = drawAt(i);
      final ok = d is _Style
          ? d.writeDrawBounds(frame, out4, tmp4)
          : d is _RepeaterDraw
          ? d.writeDrawBounds(frame, out4, tmp4)
          : (d as _Group).writeDrawBounds(frame, out4, tmp4);
      if (ok) {
        if (!has) {
          has = true;
          l = out4[0];
          t = out4[1];
          r = out4[2];
          b = out4[3];
        } else {
          if (out4[0] < l) l = out4[0];
          if (out4[1] < t) t = out4[1];
          if (out4[2] > r) r = out4[2];
          if (out4[3] > b) b = out4[3];
        }
      }
    }
    if (!has) return false;
    transform.transformBoundsInto(l, t, r, b, frame, out4);
    return true;
  }

  @override
  Rect2D? drawBounds(double frame) {
    final ui = _ensureCanvas();
    if (isStatic && !ui.lastDrawBoundsFrame.isNaN) return ui.cachedDrawBounds;
    if (ui.lastDrawBoundsFrame == frame) return ui.cachedDrawBounds;
    ui.lastDrawBoundsFrame = frame;
    if (_clampOpacityPercent(transform.opacity.scalar(frame)) <= 0) {
      return ui.cachedDrawBounds = null;
    }
    Rect2D? acc;
    final dn = drawCount;
    for (var i = 0; i < dn; i++) {
      acc = _unionRect(acc, drawAt(i).drawBounds(frame));
    }
    if (acc == null) return ui.cachedDrawBounds = null;
    return ui.cachedDrawBounds = transform.transformRect(acc, frame);
  }

  late final bool hasDynamicRepeater = _computeHasDynamicRepeater();

  bool _computeHasDynamicRepeater() {
    for (var i = 0; i < drawCount; i++) {
      final d = drawAt(i);
      if (d is _RepeaterDraw) return true;
      if (d is _Group && d.hasDynamicRepeater) return true;
    }
    return false;
  }

  @override
  void draw(VectorCanvas canvas, double frame, int alpha) {
    alpha =
        (alpha * _clampOpacityPercent(transform.opacity.scalar(frame)) / 100)
            .round()
            .clamp(0, 255);
    if (alpha == 0) return;
    final dn = drawCount;
    if (transform.isSpatialIdentity) {
      for (var i = dn - 1; i >= 0; i--) {
        drawAt(i).draw(canvas, frame, alpha);
      }
      return;
    }
    if (transform.isTranslationOnly) {
      transform._evalTranslation(frame);
      if (transform._dx == 0 && transform._dy == 0) {
        for (var i = dn - 1; i >= 0; i--) {
          drawAt(i).draw(canvas, frame, alpha);
        }
        return;
      }
      canvas.save();
      canvas.translate(transform._dx, transform._dy);
      for (var i = dn - 1; i >= 0; i--) {
        drawAt(i).draw(canvas, frame, alpha);
      }
      canvas.restore();
      return;
    }
    canvas.save();
    canvas.transform(transform._canvasTransform(frame));
    for (var i = dn - 1; i >= 0; i--) {
      drawAt(i).draw(canvas, frame, alpha);
    }
    canvas.restore();
  }
}

class _RepeaterDraw extends _Draw {
  _RepeaterDraw(
    this.content,
    this.copies,
    this.offset,
    this.startOpacity,
    this.endOpacity,
    this.step,
    this.mode,
  );

  final _Group content;
  final Track copies, offset, startOpacity, endOpacity;
  final _Transform step;
  final int mode; // 1 = below, 2 = above

  static const int maxCopies = 256;

  @override
  late final bool isStatic =
      content.isStatic &&
      copies.isStatic &&
      offset.isStatic &&
      startOpacity.isStatic &&
      endOpacity.isStatic &&
      step.isStatic;

  int copyCount(double frame) {
    final c = copies.scalar(frame);
    if (!(c > 0.0)) return 0;
    return c.ceil().clamp(0, maxCopies);
  }

  /// Writes the copy affine matrix `[a, b, c, d, tx, ty]` for copy parameter [t].
  /// Matches After Effects / Lottie repeater transform order:
  /// `T(anchor + pos*t) * S(scale^t) * R(rot*t) * T(-anchor)`.
  void writeCopyMatrix(double frame, double t, Float64List out6) {
    final a = step.anchor.at(frame);
    final ax = a[0], ay = a[1];
    final s = step.scale.at(frame);
    final sxBase = s[0] / 100.0;
    final syBase = s[1] / 100.0;
    final sx = sxBase == 1.0
        ? 1.0
        : (sxBase <= 0.0 && t != t.truncateToDouble())
        ? 0.0
        : math.pow(sxBase, t).toDouble();
    final sy = syBase == 1.0
        ? 1.0
        : (syBase <= 0.0 && t != t.truncateToDouble())
        ? 0.0
        : math.pow(syBase, t).toDouble();
    final px = step.x, py = step.y;
    final p = px == null || py == null ? step.position.at(frame) : null;
    final dx = px == null ? p![0] : px.scalar(frame);
    final dy = py == null ? p![1] : py.scalar(frame);
    final rotDeg = step.rotation.scalar(frame) * t;
    final rad = rotDeg * (math.pi / 180.0);
    final cos = rad.abs() < 1e-7 ? 1.0 : math.cos(rad);
    final sin = rad.abs() < 1e-7 ? 0.0 : math.sin(rad);
    // S(sx, sy) * R(rad) rotates before scaling around anchor.
    final m0 = sx * cos;
    final m1 = sy * sin;
    final m2 = -sx * sin;
    final m3 = sy * cos;
    out6[0] = m0;
    out6[1] = m1;
    out6[2] = m2;
    out6[3] = m3;
    out6[4] = ax + dx * t - m0 * ax - m2 * ay;
    out6[5] = ay + dy * t - m1 * ax - m3 * ay;
  }

  int copyAlpha(double frame, int baseAlpha, int i, int n) {
    final so = _clampOpacityPercent(startOpacity.scalar(frame));
    final eo = _clampOpacityPercent(endOpacity.scalar(frame));
    final pct = n <= 1 ? so : so + (eo - so) * i / (n - 1);
    return (baseAlpha * pct / 100.0).round().clamp(0, 255);
  }

  final Float64List _mat6 = Float64List(6);
  final Float64List _childBounds4 = Float64List(4);

  bool writeDrawBounds(double frame, Float64List out4, Float64List tmp4) {
    final n = copyCount(frame);
    if (n <= 0) return false;
    final cb = _childBounds4;
    if (!content.writeDrawBounds(frame, cb, tmp4)) return false;
    final cl = cb[0], ct = cb[1], cr = cb[2], cbot = cb[3];
    final cx = (cl + cr) * 0.5, cy = (ct + cbot) * 0.5;
    final hw = (cr - cl) * 0.5, hh = (cbot - ct) * 0.5;
    final shift = offset.scalar(frame);
    final m = _mat6;
    var has = false;
    double l = 0, top = 0, r = 0, b = 0;
    for (var i = 0; i < n; i++) {
      if (copyAlpha(frame, 255, i, n) == 0) continue;
      final t = (mode == 1 ? i : n - 1 - i) + shift;
      writeCopyMatrix(frame, t, m);
      final ncx = m[0] * cx + m[2] * cy + m[4];
      final ncy = m[1] * cx + m[3] * cy + m[5];
      final nhw = m[0].abs() * hw + m[2].abs() * hh;
      final nhh = m[1].abs() * hw + m[3].abs() * hh;
      final ll = ncx - nhw, lt = ncy - nhh, lr = ncx + nhw, lb = ncy + nhh;
      if (!has) {
        has = true;
        l = ll;
        top = lt;
        r = lr;
        b = lb;
      } else {
        if (ll < l) l = ll;
        if (lt < top) top = lt;
        if (lr > r) r = lr;
        if (lb > b) b = lb;
      }
    }
    if (!has) return false;
    out4[0] = l;
    out4[1] = top;
    out4[2] = r;
    out4[3] = b;
    return true;
  }

  @override
  Rect2D? drawBounds(double frame) {
    final out4 = Float64List(4);
    final tmp4 = Float64List(4);
    if (!writeDrawBounds(frame, out4, tmp4)) return null;
    return Rect2D.fromLTRB(out4[0], out4[1], out4[2], out4[3]);
  }

  @override
  void draw(VectorCanvas canvas, double frame, int alpha) {
    final n = copyCount(frame);
    if (n <= 0 || alpha == 0) return;
    final shift = offset.scalar(frame);
    final m = _mat6;
    for (var i = n - 1; i >= 0; i--) {
      final a = copyAlpha(frame, alpha, i, n);
      if (a == 0) continue;
      final t = (mode == 1 ? i : n - 1 - i) + shift;
      writeCopyMatrix(frame, t, m);
      canvas.save();
      canvas.transform(Affine2D(m[0], m[1], m[2], m[3], m[4], m[5]));
      content.draw(canvas, frame, a);
      canvas.restore();
    }
  }
}

class _MergePathSource implements _PathSource {
  _MergePathSource(this.sources, this.mode);
  final List<_PathSource> sources;
  final int mode;
  late final bool hasBooleanPath = mode != 1 || sources.any(_hasBooleanPath);

  @override
  late final bool isStatic = sources.every((s) => s.isStatic);
  @override
  late final bool isPathStatic = sources.every((s) => s.isPathStatic);

  VectorPath? _cached;
  double _last = double.nan;
  Rect2D? _cachedBounds;
  double _lastBoundsFrame = double.nan;

  @override
  VectorPath vectorPath(double frame, VectorPathFactory paths) {
    if (_cached != null && (isPathStatic || _last == frame)) {
      return _cached!;
    }
    _last = frame;
    if (sources.length < 2) {
      return _cached =
          sources.length == 1 && (mode == 1 || mode == 2 || mode == 5)
          ? sources[0].vectorPath(frame, paths)
          : paths.create();
    }

    if (mode == 1) {
      final p = paths.create();
      for (var i = 0; i < sources.length; i++) {
        p.addPath(sources[i].vectorPath(frame, paths), Offset2D.zero);
      }
      return _cached = p;
    }

    final op = switch (mode) {
      2 => PathOp2D.union,
      3 => PathOp2D.difference,
      4 => PathOp2D.intersect,
      5 => PathOp2D.xor,
      _ => PathOp2D.union,
    };

    // Fold left sequentially ((S0 op S1) op S2) per After Effects / Skottie.
    var acc = sources[0].vectorPath(frame, paths);
    for (var i = 1; i < sources.length; i++) {
      acc = paths.combine(op, acc, sources[i].vectorPath(frame, paths));
    }
    return _cached = acc;
  }

  @override
  Rect2D? pathBounds(double frame) {
    if (isPathStatic && !_lastBoundsFrame.isNaN) return _cachedBounds;
    if (_lastBoundsFrame == frame) return _cachedBounds;
    _lastBoundsFrame = frame;
    if (sources.isEmpty) return _cachedBounds = null;
    if (sources.length == 1) {
      return _cachedBounds = (mode == 3 || mode == 4)
          ? null
          : sources[0].pathBounds(frame);
    }

    if (mode == 3) {
      return _cachedBounds = sources[0].pathBounds(frame);
    }

    if (mode == 4) {
      var inter = sources[0].pathBounds(frame);
      if (inter == null) return _cachedBounds = null;
      for (var i = 1; i < sources.length; i++) {
        final b = sources[i].pathBounds(frame);
        if (b == null) return _cachedBounds = null;
        inter = inter!.intersect(b);
        if (inter.isEmpty) return _cachedBounds = null;
      }
      return _cachedBounds = inter;
    }

    Rect2D? acc;
    for (var i = 0; i < sources.length; i++) {
      acc = _unionRect(acc, sources[i].pathBounds(frame));
    }
    return _cachedBounds = acc;
  }
}

final class _GeometryCanvasState {
  VectorPath? cached;
  double last = double.nan;
  Rect2D? cachedBounds;
  double lastBoundsFrame = double.nan;
}

abstract class _Geometry implements _PathSource {
  @override
  bool get isPathStatic => isStatic;
  _GeometryCanvasState? _canvas;
  _GeometryCanvasState _ensureCanvas() => _canvas ??= _GeometryCanvasState();
  VectorPath buildVectorPath(double frame, VectorPathFactory paths);
  Rect2D computeBounds(double frame);
  bool computeBoundsInto(double frame, Float64List out4);

  bool writeBounds(double frame, Float64List out4) {
    final ui = _canvas;
    if (ui != null) {
      final cb = ui.cachedBounds;
      if (cb != null &&
          ((isStatic && !ui.lastBoundsFrame.isNaN) ||
              ui.lastBoundsFrame == frame)) {
        out4[0] = cb.left;
        out4[1] = cb.top;
        out4[2] = cb.right;
        out4[3] = cb.bottom;
        return true;
      }
    }
    return computeBoundsInto(frame, out4);
  }

  @override
  VectorPath vectorPath(double frame, VectorPathFactory paths) {
    final ui = _ensureCanvas();
    if (ui.cached != null && (isStatic || frame == ui.last)) return ui.cached!;
    ui.last = frame;
    return ui.cached = buildVectorPath(frame, paths);
  }

  @override
  Rect2D? pathBounds(double frame) {
    final ui = _ensureCanvas();
    if (isStatic && !ui.lastBoundsFrame.isNaN) return ui.cachedBounds;
    if (ui.lastBoundsFrame == frame) return ui.cachedBounds;
    ui.lastBoundsFrame = frame;
    return ui.cachedBounds = computeBounds(frame);
  }
}

VectorPath _contour(
  List<double> points,
  bool closed, {
  required VectorPath target,
  bool reverse = false,
  bool? closingCurve,
}) {
  final path = target..reset();
  final count = points.length ~/ 6;
  if (count == 0) return path;
  final hasClosing = closingCurve ?? closed;
  final startIdx = (reverse && !hasClosing) ? count - 1 : 0;
  path.moveTo(points[startIdx * 6], points[startIdx * 6 + 1]);
  final limit = hasClosing ? count : count - 1;
  for (var step = 1; step <= limit; step++) {
    final int previous, current;
    if (!reverse) {
      previous = step - 1;
      current = step == count ? 0 : step;
    } else if (hasClosing) {
      previous = (count - step + 1) % count;
      current = (count - step) % count;
    } else {
      previous = count - step;
      current = count - step - 1;
    }
    final p = previous * 6, c = current * 6;
    final out = reverse ? 2 : 4, inc = reverse ? 4 : 2;
    final ox = points[p + out], oy = points[p + out + 1];
    final ix = points[c + inc], iy = points[c + inc + 1];
    if (ox.abs() <= 1e-4 &&
        oy.abs() <= 1e-4 &&
        ix.abs() <= 1e-4 &&
        iy.abs() <= 1e-4) {
      path.lineTo(points[c], points[c + 1]);
      continue;
    }
    path.cubicTo(
      points[p] + ox,
      points[p + 1] + oy,
      points[c] + ix,
      points[c + 1] + iy,
      points[c],
      points[c + 1],
    );
  }
  if (closed) path.close();
  return path;
}

final class _BezierBounds {
  double key = double.nan;
  double left = 0, top = 0, right = 0, bottom = 0;
}

class _BezierGeometry extends _Geometry {
  _BezierGeometry(
    this.track,
    this.closed, [
    this.closures = const [],
    this.reverse = false,
  ]);
  // A fill and stroke may reference the same morph. Keep only its local
  // control hull. Stroke padding and transforms are applied by each caller.
  _BezierBounds? _lastBounds;
  final Track track;
  final bool closed;
  final List<(bool, bool)> closures;
  final bool reverse;
  @override
  bool get isStatic => track.isStatic;

  @override
  Rect2D computeBounds(double frame) {
    final pts = track.at(frame);
    if (pts.isEmpty) return Rect2D.zero;
    var minX = pts[0], maxX = pts[0], minY = pts[1], maxY = pts[1];
    for (var i = 0; i < pts.length; i += 6) {
      final vx = pts[i], vy = pts[i + 1];
      final ix = vx + pts[i + 2], iy = vy + pts[i + 3];
      final ox = vx + pts[i + 4], oy = vy + pts[i + 5];
      if (vx < minX) minX = vx;
      if (vx > maxX) maxX = vx;
      if (vy < minY) minY = vy;
      if (vy > maxY) maxY = vy;
      if (ix < minX) minX = ix;
      if (ix > maxX) maxX = ix;
      if (iy < minY) minY = iy;
      if (iy > maxY) maxY = iy;
      if (ox < minX) minX = ox;
      if (ox > maxX) maxX = ox;
      if (oy < minY) minY = oy;
      if (oy > maxY) maxY = oy;
    }
    return Rect2D.fromLTRB(minX, minY, maxX, maxY);
  }

  @override
  bool computeBoundsInto(double frame, Float64List out4) {
    final pts = track.at(frame);
    final key = track.sampleKey;
    final bounds = _lastBounds ??= _BezierBounds();
    if (bounds.key == key) {
      out4[0] = bounds.left;
      out4[1] = bounds.top;
      out4[2] = bounds.right;
      out4[3] = bounds.bottom;
      return true;
    }
    if (pts.isEmpty) {
      out4[0] = out4[1] = out4[2] = out4[3] = 0.0;
      return true;
    }
    var minX = pts[0], maxX = pts[0], minY = pts[1], maxY = pts[1];
    for (var i = 0; i < pts.length; i += 6) {
      final vx = pts[i], vy = pts[i + 1];
      final ix = vx + pts[i + 2], iy = vy + pts[i + 3];
      final ox = vx + pts[i + 4], oy = vy + pts[i + 5];
      if (vx < minX) minX = vx;
      if (vx > maxX) maxX = vx;
      if (vy < minY) minY = vy;
      if (vy > maxY) maxY = vy;
      if (ix < minX) minX = ix;
      if (ix > maxX) maxX = ix;
      if (iy < minY) minY = iy;
      if (iy > maxY) maxY = iy;
      if (ox < minX) minX = ox;
      if (ox > maxX) maxX = ox;
      if (oy < minY) minY = oy;
      if (oy > maxY) maxY = oy;
    }
    bounds.left = out4[0] = minX;
    bounds.top = out4[1] = minY;
    bounds.right = out4[2] = maxX;
    bounds.bottom = out4[3] = maxY;
    bounds.key = key;
    return true;
  }

  @override
  VectorPath buildVectorPath(double frame, VectorPathFactory paths) {
    final ui = _ensureCanvas();
    final target = ui.cached ??= paths.create();
    final points = track.at(frame);
    if (closures.isEmpty) {
      return _contour(points, closed, target: target, reverse: reverse);
    }
    if (frame <= track.keyframes!.firstTime) {
      return _contour(
        points,
        closures.first.$1,
        target: target,
        reverse: reverse,
      );
    }
    if (frame >= track.keyframes!.lastTime) {
      return _contour(
        points,
        closures.last.$1,
        target: target,
        reverse: reverse,
      );
    }
    final (startClosed, endClosed) = closures[track.segmentIndex];
    // rlottie interpolates the common cubic segments, then closes according to
    // the segment's start shape. A missing closing cubic becomes a straight
    // close; closure changes at the next key, without interpolating a bool.
    return _contour(
      points,
      startClosed,
      target: target,
      reverse: reverse,
      closingCurve: startClosed && endClosed,
    );
  }
}

class _Primitive extends _Geometry {
  _Primitive(this.ellipse, this.position, this.size, this.radius, this.reverse);
  final bool ellipse, reverse;
  final Track position, size, radius;
  @override
  bool get isStatic => position.isStatic && size.isStatic && radius.isStatic;

  @override
  Rect2D computeBounds(double frame) {
    final p = position.at(frame), s = size.at(frame);
    final hw = (s[0] * 0.5).abs(), hh = (s[1] * 0.5).abs();
    return Rect2D.fromLTRB(p[0] - hw, p[1] - hh, p[0] + hw, p[1] + hh);
  }

  @override
  bool computeBoundsInto(double frame, Float64List out4) {
    final p = position.at(frame), s = size.at(frame);
    final hw = (s[0] * 0.5).abs(), hh = (s[1] * 0.5).abs();
    out4[0] = p[0] - hw;
    out4[1] = p[1] - hh;
    out4[2] = p[0] + hw;
    out4[3] = p[1] + hh;
    return true;
  }

  @override
  VectorPath buildVectorPath(double frame, VectorPathFactory paths) {
    final ui = _ensureCanvas();
    final path = (ui.cached ??= paths.create())..reset();
    final p = position.at(frame), s = size.at(frame);
    final x = p[0], y = p[1], w = s[0] * 0.5, h = s[1] * 0.5;
    const k = .5522847498307936;
    if (ellipse) {
      final kw = w * k, kh = h * k;
      path.moveTo(x, y - h);
      if (!reverse) {
        path.cubicTo(x + kw, y - h, x + w, y - kh, x + w, y);
        path.cubicTo(x + w, y + kh, x + kw, y + h, x, y + h);
        path.cubicTo(x - kw, y + h, x - w, y + kh, x - w, y);
        path.cubicTo(x - w, y - kh, x - kw, y - h, x, y - h);
      } else {
        path.cubicTo(x - kw, y - h, x - w, y - kh, x - w, y);
        path.cubicTo(x - w, y + kh, x - kw, y + h, x, y + h);
        path.cubicTo(x + kw, y + h, x + w, y + kh, x + w, y);
        path.cubicTo(x + w, y - kh, x + kw, y - h, x, y - h);
      }
      path.close();
      return path;
    }
    final r = radius.scalar(frame).clamp(0.0, math.min(w.abs(), h.abs()));
    if (r <= 1e-4) {
      path.moveTo(x + w, y - h);
      if (!reverse) {
        path.lineTo(x + w, y + h);
        path.lineTo(x - w, y + h);
        path.lineTo(x - w, y - h);
      } else {
        path.lineTo(x - w, y - h);
        path.lineTo(x - w, y + h);
        path.lineTo(x + w, y + h);
      }
      path.close();
      return path;
    }
    if (!reverse) {
      path
        ..moveTo(x + w, y - h + r)
        ..lineTo(x + w, y + h - r)
        ..arcTo(
          Rect2D.fromLTRB(x + w - 2 * r, y + h - 2 * r, x + w, y + h),
          0,
          math.pi / 2,
          false,
        )
        ..lineTo(x - w + r, y + h)
        ..arcTo(
          Rect2D.fromLTRB(x - w, y + h - 2 * r, x - w + 2 * r, y + h),
          math.pi / 2,
          math.pi / 2,
          false,
        )
        ..lineTo(x - w, y - h + r)
        ..arcTo(
          Rect2D.fromLTRB(x - w, y - h, x - w + 2 * r, y - h + 2 * r),
          math.pi,
          math.pi / 2,
          false,
        )
        ..lineTo(x + w - r, y - h)
        ..arcTo(
          Rect2D.fromLTRB(x + w - 2 * r, y - h, x + w, y - h + 2 * r),
          3 * math.pi / 2,
          math.pi / 2,
          false,
        )
        ..close();
      return path;
    }
    final rk = r * k;
    path
      ..moveTo(x + w, y - h + r)
      ..cubicTo(x + w, y - h + r - rk, x + w - r + rk, y - h, x + w - r, y - h)
      ..lineTo(x - w + r, y - h)
      ..cubicTo(x - w + r - rk, y - h, x - w, y - h + r - rk, x - w, y - h + r)
      ..lineTo(x - w, y + h - r)
      ..cubicTo(x - w, y + h - r + rk, x - w + r - rk, y + h, x - w + r, y + h)
      ..lineTo(x + w - r, y + h)
      ..cubicTo(x + w - r + rk, y + h, x + w, y + h - r + rk, x + w, y + h - r)
      ..close();
    return path;
  }
}

class _PolyStarGeometry extends _Geometry {
  _PolyStarGeometry(
    this.isStar,
    this.points,
    this.position,
    this.rotation,
    this.outerRadius,
    this.outerRoundness,
    this.innerRadius,
    this.innerRoundness,
    this.reverse,
  );

  final bool isStar, reverse;
  final Track points, position, rotation, outerRadius, outerRoundness;
  final Track? innerRadius, innerRoundness;

  @override
  bool get isStatic =>
      points.isStatic &&
      position.isStatic &&
      rotation.isStatic &&
      outerRadius.isStatic &&
      outerRoundness.isStatic &&
      (innerRadius?.isStatic ?? true) &&
      (innerRoundness?.isStatic ?? true);

  @override
  Rect2D computeBounds(double frame) {
    final p = position.at(frame);
    final outerR = outerRadius.scalar(frame).abs();
    final outerRound = (outerRoundness.scalar(frame) * 0.01).abs();
    var maxR = outerR * (1.0 + outerRound * 0.5);
    if (isStar) {
      final innerR = (innerRadius?.scalar(frame) ?? 0.0).abs();
      final innerRound = (innerRoundness?.scalar(frame) ?? 0.0).abs() * 0.01;
      final innerMax = innerR * (1.0 + innerRound * 0.5);
      if (innerMax > maxR) maxR = innerMax;
    }
    return Rect2D.fromLTRB(p[0] - maxR, p[1] - maxR, p[0] + maxR, p[1] + maxR);
  }

  @override
  bool computeBoundsInto(double frame, Float64List out4) {
    final p = position.at(frame);
    final outerR = outerRadius.scalar(frame).abs();
    final outerRound = (outerRoundness.scalar(frame) * 0.01).abs();
    var maxR = outerR * (1.0 + outerRound * 0.5);
    if (isStar) {
      final innerR = (innerRadius?.scalar(frame) ?? 0.0).abs();
      final innerRound = (innerRoundness?.scalar(frame) ?? 0.0).abs() * 0.01;
      final innerMax = innerR * (1.0 + innerRound * 0.5);
      if (innerMax > maxR) maxR = innerMax;
    }
    out4[0] = p[0] - maxR;
    out4[1] = p[1] - maxR;
    out4[2] = p[0] + maxR;
    out4[3] = p[1] + maxR;
    return true;
  }

  @override
  VectorPath buildVectorPath(double frame, VectorPathFactory paths) {
    final ui = _ensureCanvas();
    final path = (ui.cached ??= paths.create())..reset();
    _generatePolyStar(
      frame,
      path.moveTo,
      path.lineTo,
      (x1, y1, x2, y2, x3, y3, px, py) => path.cubicTo(x1, y1, x2, y2, x3, y3),
      path.close,
    );
    return path;
  }

  void _generatePolyStar(
    double frame,
    void Function(double x, double y) moveTo,
    void Function(double x, double y) lineTo,
    void Function(
      double x1,
      double y1,
      double x2,
      double y2,
      double x3,
      double y3,
      double prevX,
      double prevY,
    )
    cubicTo,
    void Function() close,
  ) {
    final pos = position.at(frame);
    final px = pos[0], py = pos[1];
    final rot = rotation.scalar(frame);
    final or = outerRadius.scalar(frame);
    final os = outerRoundness.scalar(frame);
    final rawPts = points.scalar(frame);
    final boundedPts = rawPts.isFinite
        ? rawPts.clamp(1.0, 1024.0)
        : (rawPts > 0 ? 1024.0 : 1.0);

    if (isStar) {
      final pts = boundedPts;
      final ir = innerRadius?.scalar(frame) ?? 0.0;
      final isR = innerRoundness?.scalar(frame) ?? 0.0;
      var currentAngle = (rot - 90.0) * math.pi / 180.0;
      var anglePerPoint = 2.0 * math.pi / pts;
      if (reverse) anglePerPoint *= -1.0;
      final halfAnglePerPoint = anglePerPoint / 2.0;
      final rawPartial = pts - pts.floorToDouble();
      final partialPointAmount = (rawPartial < 1e-4 || rawPartial > 1.0 - 1e-4)
          ? 0.0
          : rawPartial;
      if (partialPointAmount != 0.0) {
        currentAngle += halfAnglePerPoint * (1.0 - partialPointAmount);
      }
      final innerRoundedness = isR / 100.0;
      final outerRoundedness = os / 100.0;

      double x, y;
      var sin = math.sin(currentAngle), cos = math.cos(currentAngle);
      double previousX, previousY;
      var partialPointRadius = 0.0;
      if (partialPointAmount != 0.0) {
        partialPointRadius = ir + partialPointAmount * (or - ir);
        x = px + partialPointRadius * cos;
        y = py + partialPointRadius * sin;
        moveTo(x, y);
        currentAngle += anglePerPoint * partialPointAmount / 2.0;
      } else {
        x = px + or * cos;
        y = py + or * sin;
        moveTo(x, y);
        currentAngle += halfAnglePerPoint;
      }

      var previousRadius = partialPointAmount == 0 ? or : partialPointRadius;
      var longSegment = false;
      final numPoints = (pts.ceil() * 2);
      for (var i = 0; i < numPoints; i++) {
        var radius = longSegment ? or : ir;
        var dTheta = halfAnglePerPoint;
        if (partialPointRadius != 0.0 && i == numPoints - 2) {
          dTheta = anglePerPoint * partialPointAmount / 2.0;
        }
        if (partialPointRadius != 0.0 && i == numPoints - 1) {
          radius = partialPointRadius;
        }
        previousX = x;
        previousY = y;
        final prevSin = sin, prevCos = cos;
        sin = math.sin(currentAngle);
        cos = math.cos(currentAngle);
        x = px + radius * cos;
        y = py + radius * sin;

        if (innerRoundedness.abs() <= 1e-4 && outerRoundedness.abs() <= 1e-4) {
          lineTo(x, y);
        } else {
          final (cp1Dx, cp1Dy) = _polyStarTangent(
            prevSin,
            prevCos,
            previousRadius,
          );
          final (cp2Dx, cp2Dy) = _polyStarTangent(sin, cos, radius);
          final cp1Roundedness = longSegment
              ? innerRoundedness
              : outerRoundedness;
          final cp2Roundedness = longSegment
              ? outerRoundedness
              : innerRoundedness;
          final cp1Radius = longSegment ? ir : or;
          final cp2Radius = longSegment ? or : ir;

          var cp1x = cp1Radius * cp1Roundedness * 0.47829 * cp1Dx;
          var cp1y = cp1Radius * cp1Roundedness * 0.47829 * cp1Dy;
          var cp2x = cp2Radius * cp2Roundedness * 0.47829 * cp2Dx;
          var cp2y = cp2Radius * cp2Roundedness * 0.47829 * cp2Dy;

          if (partialPointAmount != 0.0) {
            if (i == 0) {
              cp1x *= partialPointAmount;
              cp1y *= partialPointAmount;
            } else if (i == numPoints - 1) {
              cp2x *= partialPointAmount;
              cp2y *= partialPointAmount;
            }
          }
          cubicTo(
            previousX - cp1x,
            previousY - cp1y,
            x + cp2x,
            y + cp2y,
            x,
            y,
            previousX,
            previousY,
          );
        }
        currentAngle += dTheta;
        longSegment = !longSegment;
        previousRadius = radius;
      }
      close();
    } else {
      final pts = boundedPts.floor();
      var currentAngle = (rot - 90.0) * math.pi / 180.0;
      var anglePerPoint = 2.0 * math.pi / pts;
      if (reverse) anglePerPoint *= -1.0;
      final roundedness = os / 100.0;

      double previousX, previousY;
      var sin = math.sin(currentAngle), cos = math.cos(currentAngle);
      var x = px + or * cos;
      var y = py + or * sin;
      moveTo(x, y);
      currentAngle += anglePerPoint;

      for (var i = 0; i < pts; i++) {
        previousX = x;
        previousY = y;
        final prevSin = sin, prevCos = cos;
        sin = math.sin(currentAngle);
        cos = math.cos(currentAngle);
        x = px + or * cos;
        y = py + or * sin;

        if (roundedness.abs() > 1e-4) {
          final (cp1Dx, cp1Dy) = _polyStarTangent(prevSin, prevCos, or);
          final (cp2Dx, cp2Dy) = _polyStarTangent(sin, cos, or);
          final cp1x = or * roundedness * 0.25 * cp1Dx;
          final cp1y = or * roundedness * 0.25 * cp1Dy;
          final cp2x = or * roundedness * 0.25 * cp2Dx;
          final cp2y = or * roundedness * 0.25 * cp2Dy;

          cubicTo(
            previousX - cp1x,
            previousY - cp1y,
            x + cp2x,
            y + cp2y,
            x,
            y,
            previousX,
            previousY,
          );
        } else {
          lineTo(x, y);
        }
        currentAngle += anglePerPoint;
      }
      close();
    }
  }
}

(double, double) _polyStarTangent(double sin, double cos, double radius) {
  if (radius > 0) return (sin, -cos);
  if (radius < 0) return (-sin, cos);
  return (0, -1);
}

bool _writeSourceBounds(
  _PathSource s,
  double frame,
  Float64List out4,
  Float64List tmp4,
) {
  while (s is _Shape) {
    s = s.content;
  }
  switch (s) {
    case _Geometry g:
      return g.writeBounds(frame, out4);
    case _TrimPart t:
      return _writeSourceBounds(t.trim.inputs[t.index], frame, out4, tmp4);
    case _Group g:
      final count = g.sourceCount;
      var has = false;
      var l = 0.0, t = 0.0, r = 0.0, b = 0.0;
      for (var i = 0; i < count; i++) {
        if (!_writeSourceBounds(g.sourceAt(i), frame, tmp4, out4)) continue;
        final sl = tmp4[0], st = tmp4[1], sr = tmp4[2], sb = tmp4[3];
        if (!has) {
          l = sl;
          t = st;
          r = sr;
          b = sb;
          has = true;
        } else {
          if (sl < l) l = sl;
          if (st < t) t = st;
          if (sr > r) r = sr;
          if (sb > b) b = sb;
        }
      }
      if (!has) return false;
      g.transform.transformBoundsInto(l, t, r, b, frame, out4);
      return true;
    case _MergePathSource m:
      final srcs = m.sources;
      if (srcs.isEmpty) return false;
      if (srcs.length == 1) {
        if (m.mode == 3 || m.mode == 4) return false;
        return _writeSourceBounds(srcs[0], frame, out4, tmp4);
      }
      if (m.mode == 3) {
        return _writeSourceBounds(srcs[0], frame, out4, tmp4);
      }
      if (m.mode == 4) {
        if (!_writeSourceBounds(srcs[0], frame, tmp4, out4)) return false;
        var l = tmp4[0], t = tmp4[1], r = tmp4[2], b = tmp4[3];
        for (var i = 1; i < srcs.length; i++) {
          if (!_writeSourceBounds(srcs[i], frame, tmp4, out4)) return false;
          if (tmp4[0] > l) l = tmp4[0];
          if (tmp4[1] > t) t = tmp4[1];
          if (tmp4[2] < r) r = tmp4[2];
          if (tmp4[3] < b) b = tmp4[3];
          if (l >= r || t >= b) return false;
        }
        out4[0] = l;
        out4[1] = t;
        out4[2] = r;
        out4[3] = b;
        return true;
      }
      var has = false;
      var l = 0.0, t = 0.0, r = 0.0, b = 0.0;
      for (var i = 0; i < srcs.length; i++) {
        if (!_writeSourceBounds(srcs[i], frame, tmp4, out4)) continue;
        final sl = tmp4[0], st = tmp4[1], sr = tmp4[2], sb = tmp4[3];
        if (!has) {
          l = sl;
          t = st;
          r = sr;
          b = sb;
          has = true;
        } else {
          if (sl < l) l = sl;
          if (st < t) t = st;
          if (sr > r) r = sr;
          if (sb > b) b = sb;
        }
      }
      if (!has) return false;
      out4[0] = l;
      out4[1] = t;
      out4[2] = r;
      out4[3] = b;
      return true;
    default:
      final b = s.pathBounds(frame);
      if (b == null) return false;
      out4[0] = b.left;
      out4[1] = b.top;
      out4[2] = b.right;
      out4[3] = b.bottom;
      return true;
  }
}

class _StyleCanvasState {
  _StyleCanvasState(bool stroke, int cap, int join, double miter)
    : paint = VectorPaint()
        ..isAntiAlias = true
        ..style = stroke ? VectorStyle.stroke : VectorStyle.fill
        ..strokeCap = [
          StrokeCap2D.butt,
          StrokeCap2D.round,
          StrokeCap2D.square,
        ][cap - 1]
        ..strokeJoin = [
          StrokeJoin2D.miter,
          StrokeJoin2D.round,
          StrokeJoin2D.bevel,
        ][join - 1]
        ..strokeMiterLimit = miter;
  final VectorPaint paint;
  VectorPath? path;
  VectorPath? dashedPath;
  bool hasPath = false;
  bool hasDashed = false;
  bool checkedPrimitive = false;
  _Primitive? singlePrimitive;
  double dashFrame = double.nan;
  double last = double.nan;
  int? lastArgb;
  VectorGradient? lastShader;
  double lastStrokeWidth = double.nan;
}

class _Style implements _Draw {
  _Style(
    List<_PathSource> sources,
    this.color,
    this.opacity,
    this.width,
    bool stroke,
    bool evenOdd,
    int cap,
    int join,
    this.miter, {
    this.colorSlot,
    this.gradient,
    this.dash,
  }) : _sources = _Group._packSources(sources),
       _flags =
           (stroke ? _fStroke : 0) |
           (evenOdd ? _fEvenOdd : 0) |
           ((cap & 3) << _sCap) |
           ((join & 3) << _sJoin);

  // Fork only authored flags. The derived geometry caches are private
  // to this player and must start uninitialized after property overrides.
  _Style._packed(
    _Style original,
    this._sources,
    this.color,
    this.opacity,
    this.width,
    this.gradient,
    this.dash,
  ) : colorSlot = original.colorSlot,
      miter = original.miter,
      _flags = original._flags & (_fMetaInit - 1);

  static const int _fStroke = 1 << 0;
  static const int _fEvenOdd = 1 << 1;
  static const int _sCap = 2;
  static const int _sJoin = 4;
  static const int _fMetaInit = 1 << 6;
  static const int _fStaticPath = 1 << 7;
  static const int _fHasBooleanFill = 1 << 8;
  static const int _fHasStaticCoverage = 1 << 9;
  static const int _fStaticBoundsInit = 1 << 10;
  static const int _fFastLeafInit = 1 << 11;

  Object _sources;
  // Only an exclusively owned vector playback fork can rebind this track.
  Track color;
  final Track opacity, width;
  // Keep the original per-paint fallback even when a theme masks it.
  final _ColorSlot? colorSlot;
  int _flags;
  final double miter;
  final _GradientSpec? gradient;
  final _Dash? dash;
  _StyleCanvasState? _canvas;
  Rect2D? _staticGeometryBoundsCache;
  _PathSource? _fastLeaf;

  @pragma('vm:prefer-inline')
  bool get stroke => (_flags & _fStroke) != 0;
  @pragma('vm:prefer-inline')
  bool get evenOdd => (_flags & _fEvenOdd) != 0;
  @pragma('vm:prefer-inline')
  int get cap => (_flags >>> _sCap) & 3;
  @pragma('vm:prefer-inline')
  int get join => (_flags >>> _sJoin) & 3;

  @pragma('vm:prefer-inline')
  int get sourceCount => _sources is List ? (_sources as List).length : 1;

  @pragma('vm:prefer-inline')
  _PathSource sourceAt(int i) => _sources is List
      ? (_sources as List<_PathSource>)[i]
      : _sources as _PathSource;

  List<_PathSource> get sources => _sources is List
      ? _sources as List<_PathSource>
      : <_PathSource>[_sources as _PathSource];

  void unwrapSources(void Function(_PathSource) visitSource) {
    final raw = _sources;
    if (raw is List) {
      final list = raw as List<_PathSource>;
      for (var i = 0; i < list.length; i++) {
        var s = list[i];
        if (s is _Shape) {
          var next = s.content;
          while (next is _Shape) {
            next = next.content;
          }
          s = list[i] = next;
        }
        visitSource(s);
      }
    } else {
      var s = raw as _PathSource;
      if (s is _Shape) {
        var next = s.content;
        while (next is _Shape) {
          next = next.content;
        }
        s = _sources = next;
      }
      visitSource(s);
    }
  }

  _StyleCanvasState _ensureCanvas() =>
      _canvas ??= _StyleCanvasState(stroke, cap, join, miter);

  void _initMeta() {
    var f = _fMetaInit;
    var staticPath = true;
    var hasBool = false;
    final n = sourceCount;
    for (var i = 0; i < n; i++) {
      final s = sourceAt(i);
      if (staticPath && !s.isPathStatic) staticPath = false;
      if (!hasBool && _hasBooleanPath(s)) hasBool = true;
    }
    if (staticPath) f |= _fStaticPath;
    if (hasBool) f |= _fHasBooleanFill;
    if (staticPath && (!stroke || width.isStatic) && (dash?.isStatic ?? true)) {
      f |= _fHasStaticCoverage;
    }
    _flags |= f;
  }

  bool get _staticPath {
    if ((_flags & _fMetaInit) == 0) _initMeta();
    return (_flags & _fStaticPath) != 0;
  }

  bool get hasBooleanFill {
    if ((_flags & _fMetaInit) == 0) _initMeta();
    return (_flags & _fHasBooleanFill) != 0;
  }

  bool get hasStaticCoverage {
    if ((_flags & _fMetaInit) == 0) _initMeta();
    return (_flags & _fHasStaticCoverage) != 0;
  }

  Rect2D? get _staticGeometryBounds {
    if ((_flags & _fStaticBoundsInit) != 0) return _staticGeometryBoundsCache;
    _flags |= _fStaticBoundsInit;
    return _staticGeometryBoundsCache = _geometryBounds(0);
  }

  void _initFastLeaf() {
    _flags |= _fFastLeafInit;
    if (dash != null || sourceCount != 1) return;
    var source = sourceAt(0);
    while (source is _Shape) {
      source = source.content;
    }
    if (stroke) {
      if (source is _BezierGeometry &&
          !source.isPathStatic &&
          !source.reverse) {
        _fastLeaf = source;
      }
      return;
    }
    if (source is _BezierGeometry) {
      if (source.isPathStatic || !source.reverse) {
        _fastLeaf = source;
      }
    } else if ((source is _Primitive || source is _PolyStarGeometry) &&
        source.isPathStatic) {
      _fastLeaf = source;
    }
  }

  _PathSource? get staticFillLeaf {
    if (stroke) return null;
    if ((_flags & _fFastLeafInit) == 0) _initFastLeaf();
    final leaf = _fastLeaf;
    return leaf != null && leaf.isPathStatic ? leaf : null;
  }

  _BezierGeometry? get dynamicBezierFillLeaf {
    if (stroke) return null;
    if ((_flags & _fFastLeafInit) == 0) _initFastLeaf();
    final leaf = _fastLeaf;
    return leaf is _BezierGeometry && !leaf.isPathStatic ? leaf : null;
  }

  _BezierGeometry? get bezierStrokeLeaf {
    if (!stroke) return null;
    if ((_flags & _fFastLeafInit) == 0) _initFastLeaf();
    final leaf = _fastLeaf;
    return leaf is _BezierGeometry ? leaf : null;
  }

  Rect2D? _geometryBounds(double frame) {
    Rect2D? bounds;
    final n = sourceCount;
    for (var i = 0; i < n; i++) {
      bounds = _unionRect(bounds, sourceAt(i).pathBounds(frame));
    }
    return bounds;
  }

  @override
  bool get isStatic =>
      _staticPath &&
      color.isStatic &&
      opacity.isStatic &&
      width.isStatic &&
      (gradient?.isStatic ?? true) &&
      (dash?.isStatic ?? true);

  @override
  Rect2D? drawBounds(double frame) {
    if (_clampOpacityPercent(opacity.scalar(frame)) <= 0) return null;
    double pad = 0;
    if (stroke) {
      final w = width.scalar(frame);
      if (w <= 0) return null;
      final factor = join == 1 ? math.max(1.42, miter) : 1.42;
      pad = w * 0.5 * factor + 1.0;
    }
    final acc = _staticPath ? _staticGeometryBounds : _geometryBounds(frame);
    if (acc == null) return null;
    return pad == 0 ? acc : acc.inflate(pad);
  }

  bool writeDrawBounds(double frame, Float64List out4, Float64List tmp4) {
    if (_clampOpacityPercent(opacity.scalar(frame)) <= 0) return false;
    var pad = 0.0;
    if (stroke) {
      final w = width.scalar(frame);
      if (w <= 0) return false;
      final factor = join == 1 ? math.max(1.42, miter) : 1.42;
      pad = w * 0.5 * factor + 1.0;
    }
    if (_staticPath) {
      final staticBounds = _staticGeometryBounds;
      if (staticBounds == null) return false;
      out4[0] = staticBounds.left - pad;
      out4[1] = staticBounds.top - pad;
      out4[2] = staticBounds.right + pad;
      out4[3] = staticBounds.bottom + pad;
      return true;
    }
    final n = sourceCount;
    if (n == 1) {
      if (!_writeSourceBounds(sourceAt(0), frame, out4, tmp4)) return false;
      if (pad != 0.0) {
        out4[0] -= pad;
        out4[1] -= pad;
        out4[2] += pad;
        out4[3] += pad;
      }
      return true;
    }
    var has = false;
    var l = 0.0, t = 0.0, r = 0.0, b = 0.0;
    for (var i = 0; i < n; i++) {
      if (!_writeSourceBounds(sourceAt(i), frame, out4, tmp4)) continue;
      final sl = out4[0], st = out4[1], sr = out4[2], sb = out4[3];
      if (!has) {
        l = sl;
        t = st;
        r = sr;
        b = sb;
        has = true;
      } else {
        if (sl < l) l = sl;
        if (st < t) t = st;
        if (sr > r) r = sr;
        if (sb > b) b = sb;
      }
    }
    if (!has) return false;
    out4[0] = l - pad;
    out4[1] = t - pad;
    out4[2] = r + pad;
    out4[3] = b + pad;
    return true;
  }

  _Primitive? _resolvePrimitive(_StyleCanvasState ui) {
    if (ui.checkedPrimitive) return ui.singlePrimitive;
    ui.checkedPrimitive = true;
    if (dash == null && sourceCount == 1) {
      var s = sourceAt(0);
      while (s is _Shape) {
        s = s.content;
      }
      if (s is _Primitive && !s.ellipse) {
        ui.singlePrimitive = s;
      }
    }
    return ui.singlePrimitive;
  }

  @override
  void draw(VectorCanvas canvas, double frame, int alpha) {
    final c = color.at(frame);
    final a = (alpha * _clampOpacityPercent(opacity.scalar(frame)) / 100)
        .round()
        .clamp(0, 255);
    if (a == 0) return;
    final ui = _ensureCanvas();
    final paint = ui.paint;
    final r = _clampUnitByte(c[0]);
    final g = _clampUnitByte(c[1]);
    final b = _clampUnitByte(c[2]);
    final argb = (a << 24) | (r << 16) | (g << 8) | b;
    if (ui.lastArgb != argb) {
      ui.lastArgb = argb;
      paint.color = Color32.fromARGB(a, r, g, b);
    }
    if (gradient != null) {
      final s = gradient!.shader(frame);
      if (!identical(ui.lastShader, s)) {
        ui.lastShader = s;
        paint.shader = s;
      }
    } else if (ui.lastShader != null) {
      ui.lastShader = null;
      paint.shader = null;
    }
    if (stroke) {
      final w = width.scalar(frame);
      if (w <= 0) return;
      if (ui.lastStrokeWidth != w) {
        ui.lastStrokeWidth = w;
        paint.strokeWidth = w;
      }
    }
    final prim = _resolvePrimitive(ui);
    if (prim != null) {
      final p = prim.position.at(frame), sz = prim.size.at(frame);
      final hw = (sz[0] * 0.5).abs(), hh = (sz[1] * 0.5).abs();
      if (hw > 0 && hh > 0) {
        final rect = Rect2D.fromLTRB(
          p[0] - hw,
          p[1] - hh,
          p[0] + hw,
          p[1] + hh,
        );
        final rad = prim.radius
            .scalar(frame)
            .clamp(0.0, math.min(hw, hh))
            .toDouble();
        if (rad <= 1e-4) {
          canvas.drawRect(rect, paint);
        } else {
          canvas.drawRoundedRect(rect, rad, paint);
        }
        return;
      }
    }
    late VectorPath path;
    var pathChanged = false;
    if (sourceCount == 1 && (stroke || !evenOdd)) {
      path = sourceAt(0).vectorPath(frame, canvas.paths);
      if (!ui.hasPath || (!_staticPath && frame != ui.last)) {
        ui.hasPath = true;
        ui.last = frame;
        pathChanged = true;
      }
    } else {
      if (!ui.hasPath || (!_staticPath && frame != ui.last)) {
        ui.hasPath = true;
        ui.last = frame;
        pathChanged = true;
        final p = (ui.path ??= canvas.paths.create())
          ..reset()
          ..fillType = evenOdd ? FillRule2D.evenOdd : FillRule2D.nonZero;
        for (var i = sourceCount - 1; i >= 0; i--) {
          p.addPath(sourceAt(i).vectorPath(frame, canvas.paths), Offset2D.zero);
        }
      }
      path = ui.path!;
    }
    final pattern = dash;
    if (pattern != null) {
      if (!ui.hasDashed ||
          pathChanged ||
          (!pattern.isStatic && frame != ui.dashFrame)) {
        ui.hasDashed = true;
        ui.dashFrame = frame;
        pattern.applyInto(
          path,
          frame,
          ui.dashedPath ??= canvas.paths.create(),
          staticSource: _staticPath,
        );
      }
      path = ui.dashedPath!;
    }
    final shader = paint.shader;
    if (shader is VectorGradient) {
      canvas.drawGradient(path, shader, paint);
    } else {
      canvas.drawBezierPath(path, paint);
    }
  }
}
