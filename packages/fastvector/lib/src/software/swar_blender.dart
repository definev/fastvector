import 'dart:math' as math;
import 'dart:typed_data';

import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import 'scanline_rasterizer.dart';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');
const _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');

/// 64-bit SWAR premultiplied BGRA8888 (`(A << 24) | (R << 16) | (G << 8) | B`) blenders.
abstract final class SwarBlender {
  static const int _zeroChunkPixels = 16384;
  static final Uint32List _zeroU32 = Uint32List(_zeroChunkPixels);
  static final Uint32List _gradHalfRow = Uint32List(2048);
  static ({Int32x4List? simd, Uint64List? words}) _dstViews(Uint32List dst) {
    return (
      simd: (dst.offsetInBytes & 15) == 0
          ? Int32x4List.view(dst.buffer, dst.offsetInBytes, dst.length >>> 2)
          : null,
      words: (dst.offsetInBytes & 7) == 0
          ? Uint64List.view(dst.buffer, dst.offsetInBytes, dst.length >>> 1)
          : null,
    );
  }

  /// Fast zero-fill for pixel buffers. Uses chunked `setRange` (native `memmove`
  /// in Dart VM, `array.copy` in dart2wasm, and `TypedArray.set` in dart2js),
  /// which is 10x-195x faster than `Uint32List.fillRange(0, count, 0)`.
  static void clearPixels(Uint32List dst, int count) {
    if (count <= 0) return;
    final zero = _zeroU32;
    if (count <= _zeroChunkPixels) {
      dst.setRange(0, count, zero);
      return;
    }
    var offset = 0;
    while (offset < count) {
      final end = offset + _zeroChunkPixels;
      dst.setRange(offset, end < count ? end : count, zero);
      offset = end;
    }
  }

  @pragma('vm:prefer-inline')
  static int premulBgra(int a, int r, int g, int b) {
    if (a == 0) return 0;
    if (a == 255) return (0xFF << 24) | (r << 16) | (g << 8) | b;
    final pr = (r * a + 127) ~/ 255;
    final pg = (g * a + 127) ~/ 255;
    final pb = (b * a + 127) ~/ 255;
    return (a << 24) | (pr << 16) | (pg << 8) | pb;
  }

  @pragma('vm:prefer-inline')
  static int scalePremul(int premul, int factor256) {
    if (factor256 >= 256) return premul;
    if (factor256 <= 0 || premul == 0) return 0;
    final rb =
        ((((premul & 0x00FF00FF) * factor256) + 0x00800080) >> 8) & 0x00FF00FF;
    final ag =
        ((((premul >> 8) & 0x00FF00FF) * factor256) + 0x00800080) & 0xFF00FF00;
    return rb | ag;
  }

  @pragma('vm:prefer-inline')
  static int blendSrcOver(int srcPremul, int dstPremul) {
    if (srcPremul == 0) return dstPremul;
    final sa = srcPremul >>> 24;
    if (sa == 255 || dstPremul == 0) return srcPremul;
    final ia = 255 - sa;
    final rb0 = (dstPremul & 0x00FF00FF) * ia + 0x00800080;
    final rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FF)) >> 8) & 0x00FF00FF;
    final ag0 = ((dstPremul >> 8) & 0x00FF00FF) * ia + 0x00800080;
    final ag = (ag0 + ((ag0 >> 8) & 0x00FF00FF)) & 0xFF00FF00;
    return srcPremul + (rb | ag);
  }

  @pragma('vm:prefer-inline')
  static int scalePremul255(int premul, int factor255) {
    if (factor255 >= 255) return premul;
    if (factor255 <= 0 || premul == 0) return 0;
    final rb0 = (premul & 0x00FF00FF) * factor255 + 0x00800080;
    final rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FF)) >> 8) & 0x00FF00FF;
    final ag0 = ((premul >> 8) & 0x00FF00FF) * factor255 + 0x00800080;
    final ag = (ag0 + ((ag0 >> 8) & 0x00FF00FF)) & 0xFF00FF00;
    return rb | ag;
  }

  /// Fills an integer pixel rectangle with premultiplied source-over.
  static void fillSolidRect(
    Uint32List dst,
    int offset,
    int stride,
    int width,
    int height,
    int color, {
    Int32x4List? dst4,
    Uint64List? dst64,
  }) {
    if (width <= 0 ||
        height <= 0 ||
        stride < width ||
        offset < 0 ||
        offset > dst.length ||
        width > dst.length - offset ||
        height - 1 > (dst.length - offset - width) ~/ stride) {
      return;
    }
    // Avoid keeping a surface alive after a single rectangle draw.
    final opaque = color >>> 24 == 255;
    final simd = opaque
        ? (dst4 ??
              (!_isWeb && (dst.offsetInBytes & 15) == 0
                  ? Int32x4List.view(
                      dst.buffer,
                      dst.offsetInBytes,
                      dst.length >>> 2,
                    )
                  : null))
        : null;
    final words = !opaque
        ? (dst64 ??
              (!_isWeb && (dst.offsetInBytes & 7) == 0
                  ? Uint64List.view(
                      dst.buffer,
                      dst.offsetInBytes,
                      dst.length >>> 1,
                    )
                  : null))
        : null;
    if (width == stride) {
      _fillSolidRun(dst, simd, words, offset, width * height, color);
      return;
    }
    for (var y = 0; y < height; y++) {
      _fillSolidRun(dst, simd, words, offset + y * stride, width, color);
    }
  }

  static void fillSolidSpans(
    Uint32List dst,
    int dstOriginX,
    int dstOriginY,
    int stride,
    RleSpans spans,
    int srcPremul, [
    NativePixelBuffer? nativeDst,
    Int32x4List? dst4,
    Uint64List? dst64,
  ]) {
    if (srcPremul == 0 || spans.spanCount == 0) return;
    if (nativeDst != null &&
        simdFillSolidSpans(
          nativeDst,
          dstOriginX,
          dstOriginY,
          stride,
          spans.buffer,
          spans.spanCount,
          srcPremul,
        )) {
      return;
    }
    final count = spans.spanCount * 2;
    final data = spans.data;
    Int32x4List? simd = dst4 ?? nativeDst?.simdView;
    Uint64List? words = dst64 ?? nativeDst?.wordView;
    if (!_isWeb && simd == null && words == null) {
      final views = _dstViews(dst);
      simd = views.simd;
      words = views.words;
    }
    for (var i = 0; i < count; i += 2) {
      final w0 = data[i];
      final w1 = data[i + 1];
      final y = ((w0 >>> 16) & 65535) - dstOriginY;
      final x = (w0 & 0xFFFF) - dstOriginX;
      final len = w1 >>> 8;
      final cov = (w1 & 0xFF) + 1;
      final effSrc = cov == 256 ? srcPremul : scalePremul(srcPremul, cov);
      if (effSrc == 0) continue;
      _fillSolidRun(dst, simd, words, y * stride + x, len, effSrc);
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _blendRun64Unchecked(
    Uint32List dst,
    Uint64List dst64,
    int row,
    int end,
    int effSrc,
    int ia,
  ) {
    var p = row;
    if ((p & 1) != 0) {
      final d = dst[p];
      dst[p] = d == 0 ? effSrc : _srcOverWithIa(effSrc, d, ia);
      p++;
    }
    var q = p >>> 1;
    final qEnd = end >>> 1;
    final effSrc64 = (effSrc << 32) | effSrc;
    const mask = (0x00FF00FF << 32) | 0x00FF00FF;
    const bias = (0x00800080 << 32) | 0x00800080;
    const agMask = (0xFF00FF00 << 32) | 0xFF00FF00;
    final qEnd4 = qEnd - 3;
    while (q < qEnd4) {
      final d0 = dst64[q];
      final d1 = dst64[q + 1];
      final d2 = dst64[q + 2];
      final d3 = dst64[q + 3];
      if (((d0 | d1) | (d2 | d3)) == 0) {
        dst64[q] = effSrc64;
        dst64[q + 1] = effSrc64;
        dst64[q + 2] = effSrc64;
        dst64[q + 3] = effSrc64;
        q += 4;
        continue;
      }
      final rb0 = (d0 & mask) * ia + bias;
      final rb1 = (d1 & mask) * ia + bias;
      final rb2 = (d2 & mask) * ia + bias;
      final rb3 = (d3 & mask) * ia + bias;
      final ag0 = ((d0 >>> 8) & mask) * ia + bias;
      final ag1 = ((d1 >>> 8) & mask) * ia + bias;
      final ag2 = ((d2 >>> 8) & mask) * ia + bias;
      final ag3 = ((d3 >>> 8) & mask) * ia + bias;
      final r0 = ((rb0 + ((rb0 >>> 8) & mask)) >>> 8) & mask;
      final r1 = ((rb1 + ((rb1 >>> 8) & mask)) >>> 8) & mask;
      final r2 = ((rb2 + ((rb2 >>> 8) & mask)) >>> 8) & mask;
      final r3 = ((rb3 + ((rb3 >>> 8) & mask)) >>> 8) & mask;
      final a0 = (ag0 + ((ag0 >>> 8) & mask)) & agMask;
      final a1 = (ag1 + ((ag1 >>> 8) & mask)) & agMask;
      final a2 = (ag2 + ((ag2 >>> 8) & mask)) & agMask;
      final a3 = (ag3 + ((ag3 >>> 8) & mask)) & agMask;
      dst64[q] = effSrc64 + (r0 | a0);
      dst64[q + 1] = effSrc64 + (r1 | a1);
      dst64[q + 2] = effSrc64 + (r2 | a2);
      dst64[q + 3] = effSrc64 + (r3 | a3);
      q += 4;
    }
    final qEnd2 = qEnd - 1;
    while (q < qEnd2) {
      final d0 = dst64[q];
      final d1 = dst64[q + 1];
      if ((d0 | d1) == 0) {
        dst64[q] = effSrc64;
        dst64[q + 1] = effSrc64;
        q += 2;
        continue;
      }
      final rb0 = (d0 & mask) * ia + bias;
      final rb1 = (d1 & mask) * ia + bias;
      final ag0 = ((d0 >>> 8) & mask) * ia + bias;
      final ag1 = ((d1 >>> 8) & mask) * ia + bias;
      final r0 = ((rb0 + ((rb0 >>> 8) & mask)) >>> 8) & mask;
      final r1 = ((rb1 + ((rb1 >>> 8) & mask)) >>> 8) & mask;
      final a0 = (ag0 + ((ag0 >>> 8) & mask)) & agMask;
      final a1 = (ag1 + ((ag1 >>> 8) & mask)) & agMask;
      dst64[q] = effSrc64 + (r0 | a0);
      dst64[q + 1] = effSrc64 + (r1 | a1);
      q += 2;
    }
    while (q < qEnd) {
      final d0 = dst64[q];
      if (d0 == 0) {
        dst64[q++] = effSrc64;
      } else {
        final rb0 = (d0 & mask) * ia + bias;
        final rb = ((rb0 + ((rb0 >>> 8) & mask)) >>> 8) & mask;
        final ag0 = ((d0 >>> 8) & mask) * ia + bias;
        final ag = (ag0 + ((ag0 >>> 8) & mask)) & agMask;
        dst64[q++] = effSrc64 + (rb | ag);
      }
    }
    p = q << 1;
    if (p < end) {
      final d = dst[p];
      dst[p] = d == 0 ? effSrc : _srcOverWithIa(effSrc, d, ia);
    }
  }

  /// 2-pixel packed 64-bit SWAR blend directly over a monomorphic [Uint32List]
  /// (zero `.buffer` / `Uint64List.view` overhead on dart2wasm).
  static void blendRunPacked64(
    Uint32List dst,
    int row,
    int end,
    int effSrc,
    int ia,
  ) {
    final effSrc64 = (effSrc << 32) | effSrc;
    const mask = (0x00FF00FF << 32) | 0x00FF00FF;
    const bias = (0x00800080 << 32) | 0x00800080;
    const agMask = (0xFF00FF00 << 32) | 0xFF00FF00;
    var p = row;
    final end2 = end - 1;
    while (p < end2) {
      final d0 = dst[p];
      final d1 = dst[p + 1];
      if ((d0 | d1) == 0) {
        dst[p] = effSrc;
        dst[p + 1] = effSrc;
      } else {
        final d = (d1 << 32) | d0;
        final rb0 = (d & mask) * ia + bias;
        final rb = ((rb0 + ((rb0 >>> 8) & mask)) >>> 8) & mask;
        final ag0 = ((d >>> 8) & mask) * ia + bias;
        final ag = (ag0 + ((ag0 >>> 8) & mask)) & agMask;
        final out = effSrc64 + (rb | ag);
        dst[p] = out & 0xFFFFFFFF;
        dst[p + 1] = out >>> 32;
      }
      p += 2;
    }
    if (p < end) {
      final d = dst[p];
      dst[p] = d == 0 ? effSrc : _srcOverWithIa(effSrc, d, ia);
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _fillOpaqueSimd4Unchecked(
    Uint32List dst,
    Int32x4List dst4,
    int row,
    int end,
    int effSrc,
  ) {
    var p = row;
    final alignEnd = (p + 3) & ~3;
    while (p < alignEnd) {
      dst[p++] = effSrc;
    }
    var q = p >>> 2;
    final qEnd = end >>> 2;
    final v4 = Int32x4(effSrc, effSrc, effSrc, effSrc);
    final qEnd4 = qEnd - 3;
    while (q < qEnd4) {
      dst4[q] = v4;
      dst4[q + 1] = v4;
      dst4[q + 2] = v4;
      dst4[q + 3] = v4;
      q += 4;
    }
    while (q < qEnd) {
      dst4[q++] = v4;
    }
    p = q << 2;
    while (p < end) {
      dst[p++] = effSrc;
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _fillOpaqueScalarUnchecked(
    Uint32List dst,
    int row,
    int end,
    int effSrc,
  ) {
    var p = row;
    final end4 = end - 3;
    while (p < end4) {
      dst[p] = effSrc;
      dst[p + 1] = effSrc;
      dst[p + 2] = effSrc;
      dst[p + 3] = effSrc;
      p += 4;
    }
    while (p < end) {
      dst[p++] = effSrc;
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _blendRunScalarUnchecked(
    Uint32List dst,
    int row,
    int end,
    int effSrc,
    int ia,
  ) {
    for (var p = row; p < end; p++) {
      final d = dst[p];
      dst[p] = d == 0 ? effSrc : _srcOverWithIa(effSrc, d, ia);
    }
  }

  static void _fillSolidRun(
    Uint32List dst,
    Int32x4List? dst4,
    Uint64List? dst64,
    int row,
    int len,
    int effSrc,
  ) {
    if (effSrc == 0 || len <= 0) return;
    final end = row + len;
    if (row < 0 || end > dst.length) return;
    final sa = effSrc >>> 24;
    if (sa == 255) {
      if (dst4 != null && len >= 8 && (end >>> 2) <= dst4.length) {
        _fillOpaqueSimd4Unchecked(dst, dst4, row, end, effSrc);
      } else {
        _fillOpaqueScalarUnchecked(dst, row, end, effSrc);
      }
    } else {
      final ia = 255 - sa;
      if (dst64 != null && len >= 4 && (end >>> 1) <= dst64.length) {
        _blendRun64Unchecked(dst, dst64, row, end, effSrc, ia);
      } else if (_isWasm && len >= 4) {
        blendRunPacked64(dst, row, end, effSrc, ia);
      } else {
        _blendRunScalarUnchecked(dst, row, end, effSrc, ia);
      }
    }
  }

  @pragma('vm:prefer-inline')
  static int _srcOverWithIa(int s, int d, int ia) {
    final rb0 = (d & 0x00FF00FF) * ia + 0x00800080;
    final rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FF)) >> 8) & 0x00FF00FF;
    final ag0 = ((d >> 8) & 0x00FF00FF) * ia + 0x00800080;
    final ag = (ag0 + ((ag0 >> 8) & 0x00FF00FF)) & 0xFF00FF00;
    return s + (rb | ag);
  }

  static void fillLinearGradientSpans(
    Uint32List dst,
    int dstOriginX,
    int dstOriginY,
    int stride,
    RleSpans spans,
    Uint32List lut1024,
    int opacity255,
    double ia,
    double ib,
    double ic,
    double id,
    double itx,
    double ity,
    double sx,
    double sy,
    double ex,
    double ey, {
    Int32x4List? dst4,
    Uint64List? dst64,
  }) {
    if (opacity255 == 0 || spans.spanCount == 0) return;
    final gx = ex - sx;
    final gy = ey - sy;
    final lenSq = gx * gx + gy * gy;
    if (lenSq <= 1e-12) {
      var c = lut1024[0];
      if (opacity255 < 255) c = scalePremul255(c, opacity255);
      fillSolidSpans(
        dst,
        dstOriginX,
        dstOriginY,
        stride,
        spans,
        c,
        null,
        dst4,
        dst64,
      );
      return;
    }
    final invLenSq = 1.0 / lenSq;
    final dtx = (ia * gx + ib * gy) * invLenSq;
    final count = spans.spanCount * 2;
    final data = spans.data;
    final fullOpacity = opacity255 >= 255;
    final cLoBase = fullOpacity
        ? lut1024[0]
        : scalePremul255(lut1024[0], opacity255);
    final cHiBase = fullOpacity
        ? lut1024[1023]
        : scalePremul255(lut1024[1023], opacity255);
    if (!_isWeb && dst4 == null && dst64 == null) {
      final views = _dstViews(dst);
      dst4 = views.simd;
      dst64 = views.words;
    }

    void fillClamped(int eff, int row, int len) {
      _fillSolidRun(dst, dst4, dst64, row, len, eff);
    }

    // An equal starting t gives the exact same series of LUT indices.
    // Check the LUT lazily, only when a second run could reuse the first.
    bool? opaque;
    var previousRow = 0, previousLength = 0;
    var previousT = double.nan;
    var previousTail = double.nan;
    for (var i = 0; i < count; i += 2) {
      final w0 = data[i];
      final w1 = data[i + 1];
      final wy = (w0 >>> 16) & 65535;
      final wx = w0 & 0xFFFF;
      final len = w1 >>> 8;
      final cov = (w1 & 0xFF) + 1;
      final py = wy + 0.5;
      final px = wx + 0.5;
      final lx = ia * px + ic * py + itx;
      final ly = ib * px + id * py + ity;
      final t = ((lx - sx) * gx + (ly - sy) * gy) * invLenSq;
      final row = (wy - dstOriginY) * stride + (wx - dstOriginX);
      final end = row + len;
      if (row < 0 || end > dst.length || lut1024.length < 1024) continue;

      if (dtx == 0.0) {
        final index = !(t > 0.0)
            ? 0
            : (t >= 1.0 ? 1023 : (t * 1023 + .5).toInt());
        final color = fullOpacity
            ? lut1024[index]
            : scalePremul255(lut1024[index], opacity255);
        fillClamped(cov == 256 ? color : scalePremul(color, cov), row, len);
        continue;
      }

      if (len >= 16 && cov == 256 && fullOpacity) {
        if (len == previousLength &&
            t == previousT &&
            (opaque ??= _opaqueGradient(lut1024))) {
          dst.setRange(row, end, dst, previousRow);
          previousRow = row;
          continue;
        }
        if (len == previousLength &&
            row >= previousRow + previousLength &&
            previousTail.isFinite &&
            t == previousT + dtx &&
            (opaque ??= _opaqueGradient(lut1024))) {
          dst.setRange(row, end - 1, dst, previousRow + 1);
          dst[end - 1] = lut1024[_linearIndex(previousTail)];
          previousTail += dtx;
          previousT = t;
          previousRow = row;
          continue;
        }
        previousT = t;
        previousLength = len;
        previousRow = row;
        previousTail = double.nan;
      } else {
        previousLength = 0;
      }

      // Entire span stays clamped at an endpoint: fill as a solid run.
      if (t <= 0.0 && dtx <= 0.0) {
        fillClamped(cov == 256 ? cLoBase : scalePremul(cLoBase, cov), row, len);
        continue;
      }
      if (t >= 1.0 && dtx >= 0.0) {
        fillClamped(cov == 256 ? cHiBase : scalePremul(cHiBase, cov), row, len);
        continue;
      }

      previousTail = _fillLinearGradientSpanUnchecked(
        dst,
        lut1024,
        row,
        end,
        t,
        dtx,
        cov,
        opacity255,
        fullOpacity,
        fullOpacity &&
            cov == 256 &&
            len >= 16 &&
            (opaque ??= _opaqueGradient(lut1024)),
      );
    }
  }

  @pragma('vm:prefer-inline')
  static int _linearIndex(double t) =>
      !(t > 0) ? 0 : (t >= 1 ? 1023 : (t * 1023.0 + 0.5).toInt());

  static bool _opaqueGradient(Uint32List lut) {
    for (var i = 0; i < 1024; i++) {
      if (lut[i] < 0xff000000) return false;
    }
    return true;
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static double _fillLinearGradientSpanUnchecked(
    Uint32List dst,
    Uint32List lut1024,
    int row,
    int end,
    double t,
    double dtx,
    int cov,
    int opacity255,
    bool fullOpacity,
    bool opaque,
  ) {
    var p = row;
    if (cov == 256 && fullOpacity) {
      final end4 = end - 3;
      while (p < end4) {
        final t0 = t;
        final t1 = t0 + dtx;
        final t2 = t1 + dtx;
        final t3 = t2 + dtx;
        t = t3 + dtx;
        final int i0, i1, i2, i3;
        if (t0 > 0.0 && t0 < 1.0 && t3 > 0.0 && t3 < 1.0) {
          i0 = (t0 * 1023.0 + 0.5).toInt();
          i1 = (t1 * 1023.0 + 0.5).toInt();
          i2 = (t2 * 1023.0 + 0.5).toInt();
          i3 = (t3 * 1023.0 + 0.5).toInt();
        } else {
          i0 = !(t0 > 0.0)
              ? 0
              : (t0 >= 1.0 ? 1023 : (t0 * 1023.0 + 0.5).toInt());
          i1 = !(t1 > 0.0)
              ? 0
              : (t1 >= 1.0 ? 1023 : (t1 * 1023.0 + 0.5).toInt());
          i2 = !(t2 > 0.0)
              ? 0
              : (t2 >= 1.0 ? 1023 : (t2 * 1023.0 + 0.5).toInt());
          i3 = !(t3 > 0.0)
              ? 0
              : (t3 >= 1.0 ? 1023 : (t3 * 1023.0 + 0.5).toInt());
        }
        final c0 = lut1024[i0];
        final c1 = lut1024[i1];
        final c2 = lut1024[i2];
        final c3 = lut1024[i3];
        if (opaque || (c0 & c1 & c2 & c3) >= 0xFF000000) {
          dst[p] = c0;
          dst[p + 1] = c1;
          dst[p + 2] = c2;
          dst[p + 3] = c3;
        } else {
          dst[p] = blendSrcOver(c0, dst[p]);
          dst[p + 1] = blendSrcOver(c1, dst[p + 1]);
          dst[p + 2] = blendSrcOver(c2, dst[p + 2]);
          dst[p + 3] = blendSrcOver(c3, dst[p + 3]);
        }
        p += 4;
      }
      while (p < end) {
        final clamped = !(t > 0.0)
            ? 0
            : (t >= 1.0 ? 1023 : (t * 1023.0 + 0.5).toInt());
        dst[p] = blendSrcOver(lut1024[clamped], dst[p]);
        t += dtx;
        p++;
      }
    } else if (fullOpacity) {
      while (p < end) {
        final clamped = !(t > 0.0)
            ? 0
            : (t >= 1.0 ? 1023 : (t * 1023.0 + 0.5).toInt());
        dst[p] = blendSrcOver(scalePremul(lut1024[clamped], cov), dst[p]);
        t += dtx;
        p++;
      }
    } else if (cov == 256) {
      while (p < end) {
        final clamped = !(t > 0.0)
            ? 0
            : (t >= 1.0 ? 1023 : (t * 1023.0 + 0.5).toInt());
        dst[p] = blendSrcOver(
          scalePremul255(lut1024[clamped], opacity255),
          dst[p],
        );
        t += dtx;
        p++;
      }
    } else {
      while (p < end) {
        final clamped = !(t > 0.0)
            ? 0
            : (t >= 1.0 ? 1023 : (t * 1023.0 + 0.5).toInt());
        final c = scalePremul(
          scalePremul255(lut1024[clamped], opacity255),
          cov,
        );
        dst[p] = blendSrcOver(c, dst[p]);
        t += dtx;
        p++;
      }
    }
    return t;
  }

  static void fillRadialGradientSpans(
    Uint32List dst,
    int dstOriginX,
    int dstOriginY,
    int stride,
    RleSpans spans,
    Uint32List lut1024,
    int opacity255,
    double ia,
    double ib,
    double ic,
    double id,
    double itx,
    double ity,
    double sx,
    double sy,
    double ex,
    double ey, {
    Int32x4List? dst4,
    Uint64List? dst64,
  }) {
    if (opacity255 == 0 || spans.spanCount == 0) return;
    if (lut1024.length < 1024) return;
    final rx = ex - sx;
    final ry = ey - sy;
    final radius = math.max(0.001, math.sqrt(rx * rx + ry * ry));
    final invRadius = 1.0 / radius;
    // Normalize affine step into unit-radius space so t = sqrt(dx^2 + dy^2).
    final nia = ia * invRadius;
    final nib = ib * invRadius;
    final nic = ic * invRadius;
    final nid = id * invRadius;
    final nitx = (itx - sx) * invRadius;
    final nity = (ity - sy) * invRadius;
    var count = spans.spanCount * 2;
    final data = spans.data;
    final modulateAlpha = opacity255 < 255;
    final cEndRaw = lut1024[1023];
    final cEndOp = modulateAlpha
        ? scalePremul255(cEndRaw, opacity255)
        : cEndRaw;
    final cEndOpaque = cEndRaw >= 0xFF000000;
    final axisX = nib == 0.0;
    final canReflect = !modulateAlpha && axisX && nic == 0.0;
    bool? opaque;

    for (var i = 0; i < count; i += 2) {
      final w0 = data[i];
      final w1 = data[i + 1];
      final wy = (w0 >>> 16) & 65535;
      final wx = w0 & 0xFFFF;
      final len = w1 >>> 8;
      final cov = (w1 & 0xFF) + 1;
      final py = wy + 0.5;
      final px = wx + 0.5;
      // Step normalized (dx, dy) linearly to avoid 2nd-order cancellation near center.
      final dx = nia * px + nic * py + nitx;
      final dy = nib * px + nid * py + nity;
      final row = (wy - dstOriginY) * stride + (wx - dstOriginX);
      final end = row + len;
      if (row < 0 || end > dst.length) continue;

      if (axisX && nia != 0.0) {
        final effEnd = cov == 256 ? cEndOp : scalePremul(cEndOp, cov);
        final dy2 = dy * dy;
        if (!(dy2 < 1.0)) {
          if (effEnd != 0) {
            if (!_isWeb && dst4 == null && dst64 == null) {
              final views = _dstViews(dst);
              dst4 = views.simd;
              dst64 = views.words;
            }
            _fillSolidRun(dst, dst4, dst64, row, len, effEnd);
          }
          if (canReflect &&
              cov == 256 &&
              i + 2 < count &&
              wx >= dstOriginX &&
              wx - dstOriginX + len <= stride &&
              (i == 0 || ((data[i - 2] >>> 16) & 65535) < wy) &&
              ((data[i + 2] >>> 16) & 65535) > wy) {
            final other = data[count - 2];
            final otherY = (other >>> 16) & 65535;
            if (otherY > wy &&
                other & 65535 == wx &&
                data[count - 1] == w1 &&
                (count - 2 == i + 2 ||
                    ((data[count - 4] >>> 16) & 65535) < otherY)) {
              final otherDy = nid * (otherY + .5) + nity;
              final otherRow = (otherY - dstOriginY) * stride + wx - dstOriginX;
              if ((otherDy == dy || otherDy == -dy) &&
                  otherRow >= end &&
                  otherRow + len <= dst.length) {
                if (effEnd != 0) {
                  _fillSolidRun(dst, dst4, dst64, otherRow, len, effEnd);
                }
                count -= 2;
              }
            }
          }
          continue;
        }
        final hx = math.sqrt(1.0 - dy2);
        final tA = (-hx - dx) / nia;
        final tB = (hx - dx) / nia;
        final tLo = tA < tB ? tA : tB;
        final tHi = tA > tB ? tA : tB;
        var jLeft = 0;
        var jRight = len;
        if (tLo > 2.0) {
          jLeft = tLo.floor() - 2;
          if (jLeft > len) jLeft = len;
        }
        if (tHi < len - 2.0) {
          jRight = tHi.ceil() + 2;
          if (jRight < jLeft) jRight = jLeft;
          if (jRight > len) jRight = len;
        }
        var hasHMirror = false;
        var jSum = 0, mid = 0, mEnd = 0;
        if (len >= 16 && jLeft < jRight) {
          final sumD = (-2.0 * dx) / nia;
          if (sumD.abs() < 1e9) {
            final js = sumD.round();
            final m = (js + 1) >> 1;
            final me = (js + 2) >> 1;
            if (js >= 0 &&
                m > jLeft &&
                me <= jRight &&
                js - jLeft < len &&
                js - jLeft >= jRight - 1 &&
                dx + js * nia == -dx &&
                dx + (js - 1) * nia == -(dx + nia)) {
              jRight = js - jLeft + 1;
              jSum = js;
              mid = m;
              mEnd = me;
              hasHMirror = true;
            }
          }
        }
        if (jLeft > 0) {
          while (jLeft > 0) {
            final dchk = dx + (jLeft - 1) * nia;
            if (dchk * dchk + dy2 >= 1.0) break;
            jLeft--;
            if (hasHMirror) {
              if (jSum - jLeft < len) {
                jRight = jSum - jLeft + 1;
              } else {
                hasHMirror = false;
              }
            }
          }
        }
        if (effEnd != 0 && (jLeft > 0 || jRight < len)) {
          if (!_isWeb && dst4 == null && dst64 == null) {
            final views = _dstViews(dst);
            dst4 = views.simd;
            dst64 = views.words;
          }
          if (jLeft > 0) _fillSolidRun(dst, dst4, dst64, row, jLeft, effEnd);
          if (jRight < len) {
            _fillSolidRun(dst, dst4, dst64, row + jRight, len - jRight, effEnd);
          }
        }

        var reflectMatched = false;
        var otherRow = 0;
        if (canReflect &&
            cov == 256 &&
            len >= 16 &&
            i + 2 < count &&
            wx >= dstOriginX &&
            wx - dstOriginX + len <= stride &&
            (i == 0 || ((data[i - 2] >>> 16) & 65535) < wy) &&
            ((data[i + 2] >>> 16) & 65535) > wy) {
          final other = data[count - 2];
          final otherY = (other >>> 16) & 65535;
          if (otherY > wy &&
              other & 65535 == wx &&
              data[count - 1] == w1 &&
              (count - 2 == i + 2 ||
                  ((data[count - 4] >>> 16) & 65535) < otherY)) {
            final otherDy = nid * (otherY + .5) + nity;
            final orow = (otherY - dstOriginY) * stride + wx - dstOriginX;
            if ((otherDy == dy || otherDy == -dy) &&
                orow >= end &&
                orow + len <= dst.length) {
              reflectMatched = true;
              otherRow = orow;
            }
          }
        }

        if (jLeft < jRight) {
          final dxCur = dx + jLeft * nia;
          final evalEnd = hasHMirror ? mEnd : jRight;
          final evalCount = evalEnd - jLeft;
          if (!modulateAlpha &&
              cov == 256 &&
              (opaque ??= _opaqueGradient(lut1024))) {
            _evalRadialAxisXUnchecked(
              dst,
              row + jLeft,
              evalCount,
              lut1024,
              dxCur,
              dy2,
              nia,
            );
            if (hasHMirror) {
              _copyReverseUnchecked(
                dst,
                row + (jSum - mid + 1),
                dst,
                row + jLeft,
                mid - jLeft,
              );
            }
            if (reflectMatched) {
              dst.setRange(otherRow, otherRow + len, dst, row);
              count -= 2;
            }
          } else if (!modulateAlpha &&
              cov == 256 &&
              (hasHMirror || reflectMatched) &&
              evalCount <= _gradHalfRow.length) {
            final buf = _gradHalfRow;
            _evalRadialAxisXUnchecked(
              buf,
              0,
              evalCount,
              lut1024,
              dxCur,
              dy2,
              nia,
            );
            _blendForwardUnchecked(dst, row + jLeft, buf, evalCount);
            final mirLen = hasHMirror ? mid - jLeft : 0;
            final mirDst = jSum - mid + 1;
            if (hasHMirror) {
              _blendReverseUnchecked(dst, row + mirDst, buf, mirLen);
            }
            if (reflectMatched) {
              if (effEnd != 0) {
                if (jLeft > 0) {
                  _fillSolidRun(dst, dst4, dst64, otherRow, jLeft, effEnd);
                }
                if (jRight < len) {
                  _fillSolidRun(
                    dst,
                    dst4,
                    dst64,
                    otherRow + jRight,
                    len - jRight,
                    effEnd,
                  );
                }
              }
              _blendForwardUnchecked(dst, otherRow + jLeft, buf, evalCount);
              if (hasHMirror) {
                _blendReverseUnchecked(dst, otherRow + mirDst, buf, mirLen);
              }
              count -= 2;
            }
          } else {
            _fillRadialGradientSpanUnchecked(
              dst,
              lut1024,
              row + jLeft,
              row + jRight,
              dxCur,
              dy,
              nia,
              0.0,
              cov,
              opacity255,
              modulateAlpha,
              cEndRaw,
              cEndOpaque,
            );
          }
        }
        continue;
      }

      // If one component stays outside the unit circle the entire run
      // samples the last stop. Never skip steps in a partially covered run.
      if (len >= 8 &&
          ((dy.abs() >= 1 && dy * nib >= 0) ||
              (dx.abs() >= 1 && dx * nia >= 0))) {
        final effEnd = cov == 256 ? cEndOp : scalePremul(cEndOp, cov);
        if (effEnd != 0) {
          if (!_isWeb && dst4 == null && dst64 == null) {
            final views = _dstViews(dst);
            dst4 = views.simd;
            dst64 = views.words;
          }
          _fillSolidRun(dst, dst4, dst64, row, len, effEnd);
        }
      } else {
        _fillRadialGradientSpanUnchecked(
          dst,
          lut1024,
          row,
          end,
          dx,
          dy,
          nia,
          nib,
          cov,
          opacity255,
          modulateAlpha,
          cEndRaw,
          cEndOpaque,
        );
      }
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _evalRadialAxisXUnchecked(
    Uint32List out,
    int outStart,
    int count,
    Uint32List lut1024,
    double dx,
    double dy2,
    double nia,
  ) {
    var p = outStart;
    final end = outStart + count;
    final simdEnd = end - 3;
    while (p < simdEnd) {
      final s0 = dx * dx + dy2;
      dx += nia;
      final s1 = dx * dx + dy2;
      dx += nia;
      final s2 = dx * dx + dy2;
      dx += nia;
      final s3 = dx * dx + dy2;
      dx += nia;
      final double t0, t1, t2, t3;
      if (!_isWeb) {
        final t4 = Float32x4(s0, s1, s2, s3).sqrt();
        t0 = t4.x;
        t1 = t4.y;
        t2 = t4.z;
        t3 = t4.w;
      } else {
        t0 = math.sqrt(s0);
        t1 = math.sqrt(s1);
        t2 = math.sqrt(s2);
        t3 = math.sqrt(s3);
      }
      out[p] = lut1024[!(t0 < 1.0) ? 1023 : (t0 * 1023.0 + 0.5).toInt()];
      out[p + 1] = lut1024[!(t1 < 1.0) ? 1023 : (t1 * 1023.0 + 0.5).toInt()];
      out[p + 2] = lut1024[!(t2 < 1.0) ? 1023 : (t2 * 1023.0 + 0.5).toInt()];
      out[p + 3] = lut1024[!(t3 < 1.0) ? 1023 : (t3 * 1023.0 + 0.5).toInt()];
      p += 4;
    }
    while (p < end) {
      final q = dx * dx + dy2;
      out[p] =
          lut1024[!(q < 1.0) ? 1023 : (math.sqrt(q) * 1023.0 + 0.5).toInt()];
      dx += nia;
      p++;
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _copyReverseUnchecked(
    Uint32List dst,
    int dstStart,
    Uint32List src,
    int srcStart,
    int count,
  ) {
    var d = dstStart;
    var s = srcStart + count - 1;
    final dEnd4 = dstStart + (count & ~3);
    while (d < dEnd4) {
      dst[d] = src[s];
      dst[d + 1] = src[s - 1];
      dst[d + 2] = src[s - 2];
      dst[d + 3] = src[s - 3];
      d += 4;
      s -= 4;
    }
    final dEnd = dstStart + count;
    while (d < dEnd) {
      dst[d++] = src[s--];
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _blendForwardUnchecked(
    Uint32List dst,
    int dstStart,
    Uint32List src,
    int count,
  ) {
    var d = dstStart;
    var s = 0;
    final sEnd4 = count & ~3;
    while (s < sEnd4) {
      final c0 = src[s], c1 = src[s + 1], c2 = src[s + 2], c3 = src[s + 3];
      if ((c0 | c1 | c2 | c3) != 0) {
        if ((c0 & c1 & c2 & c3) >= 0xFF000000) {
          dst[d] = c0;
          dst[d + 1] = c1;
          dst[d + 2] = c2;
          dst[d + 3] = c3;
        } else {
          dst[d] = blendSrcOver(c0, dst[d]);
          dst[d + 1] = blendSrcOver(c1, dst[d + 1]);
          dst[d + 2] = blendSrcOver(c2, dst[d + 2]);
          dst[d + 3] = blendSrcOver(c3, dst[d + 3]);
        }
      }
      d += 4;
      s += 4;
    }
    while (s < count) {
      final c = src[s++];
      if (c != 0) dst[d] = blendSrcOver(c, dst[d]);
      d++;
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _blendReverseUnchecked(
    Uint32List dst,
    int dstStart,
    Uint32List src,
    int count,
  ) {
    var d = dstStart;
    var s = count - 1;
    final dEnd4 = dstStart + (count & ~3);
    while (d < dEnd4) {
      final c0 = src[s], c1 = src[s - 1], c2 = src[s - 2], c3 = src[s - 3];
      if ((c0 | c1 | c2 | c3) != 0) {
        if ((c0 & c1 & c2 & c3) >= 0xFF000000) {
          dst[d] = c0;
          dst[d + 1] = c1;
          dst[d + 2] = c2;
          dst[d + 3] = c3;
        } else {
          dst[d] = blendSrcOver(c0, dst[d]);
          dst[d + 1] = blendSrcOver(c1, dst[d + 1]);
          dst[d + 2] = blendSrcOver(c2, dst[d + 2]);
          dst[d + 3] = blendSrcOver(c3, dst[d + 3]);
        }
      }
      d += 4;
      s -= 4;
    }
    final dEnd = dstStart + count;
    while (d < dEnd) {
      final c = src[s--];
      if (c != 0) dst[d] = blendSrcOver(c, dst[d]);
      d++;
    }
  }

  /// Dart SWAR focal radial gradient span filler (`focalRadius == 0`, clamp, SrcOver).
  static void fillFocalGradientSpans(
    Uint32List dst,
    int dstOriginX,
    int dstOriginY,
    int stride,
    RleSpans spans,
    Uint32List lut1024,
    int opacity255,
    double ia,
    double ib,
    double ic,
    double id,
    double itx,
    double ity,
    double cx,
    double cy,
    double radius,
    double focalX,
    double focalY,
  ) {
    if (opacity255 == 0 || spans.spanCount == 0 || lut1024.length < 1024) {
      return;
    }
    if (!(radius > 0.0) || !radius.isFinite) return;
    final fx = (focalX - cx) / radius;
    final fy = (focalY - cy) / radius;
    final k = 1.0 - fx * fx - fy * fy;
    if (!(k > 1e-12)) return;
    final invR = 1.0 / radius;
    final stepU = ia * invR;
    final stepV = ib * invR;
    final invK = 1.0 / k;
    final fullOpacity = opacity255 >= 255;
    final data = spans.data;
    final count = spans.spanCount * 2;
    for (var i = 0; i < count; i += 2) {
      final w0 = data[i], w1 = data[i + 1];
      final y = (w0 >>> 16) & 65535;
      final x = w0 & 0xFFFF;
      final len = w1 >>> 8;
      final cov = (w1 & 0xFF) + 1;
      final start = (y - dstOriginY) * stride + (x - dstOriginX);
      final end = start + len;
      if (start < 0 || end > dst.length) continue;
      final px = x + 0.5, py = y + 0.5;
      final u = (ia * px + ic * py + itx - focalX) * invR;
      final v = (ib * px + id * py + ity - focalY) * invR;
      _fillFocalGradientSpanUnchecked(
        dst,
        lut1024,
        start,
        end,
        u,
        v,
        stepU,
        stepV,
        fx,
        fy,
        k,
        invK,
        opacity255,
        cov,
        fullOpacity,
      );
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _fillFocalGradientSpanUnchecked(
    Uint32List dst,
    Uint32List lut1024,
    int start,
    int end,
    double u,
    double v,
    double stepU,
    double stepV,
    double fx,
    double fy,
    double k,
    double invK,
    int opacity255,
    int cov,
    bool fullOpacity,
  ) {
    final unscaled = fullOpacity && cov == 256;
    for (var p = start; p < end; p++, u += stepU, v += stepV) {
      final dot = u * fx + v * fy;
      final dist = u * u + v * v;
      final disc = dot * dot + k * dist;
      var t = 0.0;
      if (dist != 0.0 && disc >= 0.0) {
        final root = math.sqrt(disc);
        t = dot >= 0.0 ? (dot + root) * invK : dist / (root - dot);
      }
      final idx = !(t > 0.0)
          ? 0
          : (t >= 1.0 ? 1023 : (t * 1023.0 + 0.5).toInt());
      var c = lut1024[idx];
      if (!unscaled) {
        if (!fullOpacity) c = scalePremul255(c, opacity255);
        if (cov != 256) c = scalePremul(c, cov);
      }
      dst[p] = blendSrcOver(c, dst[p]);
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _fillRadialGradientSpanUnchecked(
    Uint32List dst,
    Uint32List lut1024,
    int row,
    int end,
    double dx,
    double dy,
    double nia,
    double nib,
    int cov,
    int opacity255,
    bool modulateAlpha,
    int cEndRaw,
    bool cEndOpaque,
  ) {
    var p = row;
    if (cov == 256 && !modulateAlpha) {
      final simdEnd = end - 3;
      while (p < simdEnd) {
        final s0 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        final s1 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        final s2 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        final s3 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        if (s0 >= 1.0 && s1 >= 1.0 && s2 >= 1.0 && s3 >= 1.0) {
          if (cEndOpaque) {
            dst[p] = cEndRaw;
            dst[p + 1] = cEndRaw;
            dst[p + 2] = cEndRaw;
            dst[p + 3] = cEndRaw;
          } else if (cEndRaw != 0) {
            dst[p] = blendSrcOver(cEndRaw, dst[p]);
            dst[p + 1] = blendSrcOver(cEndRaw, dst[p + 1]);
            dst[p + 2] = blendSrcOver(cEndRaw, dst[p + 2]);
            dst[p + 3] = blendSrcOver(cEndRaw, dst[p + 3]);
          }
          p += 4;
          continue;
        }
        final double t0, t1, t2, t3;
        if (!_isWeb) {
          final t4 = Float32x4(s0, s1, s2, s3).sqrt();
          t0 = t4.x;
          t1 = t4.y;
          t2 = t4.z;
          t3 = t4.w;
        } else {
          t0 = math.sqrt(s0);
          t1 = math.sqrt(s1);
          t2 = math.sqrt(s2);
          t3 = math.sqrt(s3);
        }
        final c0 = lut1024[!(t0 < 1.0) ? 1023 : (t0 * 1023.0 + 0.5).toInt()];
        final c1 = lut1024[!(t1 < 1.0) ? 1023 : (t1 * 1023.0 + 0.5).toInt()];
        final c2 = lut1024[!(t2 < 1.0) ? 1023 : (t2 * 1023.0 + 0.5).toInt()];
        final c3 = lut1024[!(t3 < 1.0) ? 1023 : (t3 * 1023.0 + 0.5).toInt()];
        if ((c0 & c1 & c2 & c3) >= 0xFF000000) {
          dst[p] = c0;
          dst[p + 1] = c1;
          dst[p + 2] = c2;
          dst[p + 3] = c3;
        } else {
          dst[p] = blendSrcOver(c0, dst[p]);
          dst[p + 1] = blendSrcOver(c1, dst[p + 1]);
          dst[p + 2] = blendSrcOver(c2, dst[p + 2]);
          dst[p + 3] = blendSrcOver(c3, dst[p + 3]);
        }
        p += 4;
      }
      while (p < end) {
        final q = dx * dx + dy * dy;
        final clamped = !(q < 1.0)
            ? 1023
            : (math.sqrt(q) * 1023.0 + 0.5).toInt();
        dst[p] = blendSrcOver(lut1024[clamped], dst[p]);
        dx += nia;
        dy += nib;
        p++;
      }
    } else {
      final simdEnd = end - 3;
      while (p < simdEnd) {
        final s0 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        final s1 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        final s2 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        final s3 = dx * dx + dy * dy;
        dx += nia;
        dy += nib;
        int c0, c1, c2, c3;
        if (s0 >= 1.0 && s1 >= 1.0 && s2 >= 1.0 && s3 >= 1.0) {
          c0 = c1 = c2 = c3 = cEndRaw;
        } else {
          final double t0, t1, t2, t3;
          if (!_isWeb) {
            final t4 = Float32x4(s0, s1, s2, s3).sqrt();
            t0 = t4.x;
            t1 = t4.y;
            t2 = t4.z;
            t3 = t4.w;
          } else {
            t0 = math.sqrt(s0);
            t1 = math.sqrt(s1);
            t2 = math.sqrt(s2);
            t3 = math.sqrt(s3);
          }
          c0 = lut1024[!(t0 < 1.0) ? 1023 : (t0 * 1023.0 + 0.5).toInt()];
          c1 = lut1024[!(t1 < 1.0) ? 1023 : (t1 * 1023.0 + 0.5).toInt()];
          c2 = lut1024[!(t2 < 1.0) ? 1023 : (t2 * 1023.0 + 0.5).toInt()];
          c3 = lut1024[!(t3 < 1.0) ? 1023 : (t3 * 1023.0 + 0.5).toInt()];
        }
        if (modulateAlpha) {
          c0 = scalePremul255(c0, opacity255);
          c1 = scalePremul255(c1, opacity255);
          c2 = scalePremul255(c2, opacity255);
          c3 = scalePremul255(c3, opacity255);
        }
        if (cov < 256) {
          c0 = scalePremul(c0, cov);
          c1 = scalePremul(c1, cov);
          c2 = scalePremul(c2, cov);
          c3 = scalePremul(c3, cov);
        }
        dst[p] = blendSrcOver(c0, dst[p]);
        dst[p + 1] = blendSrcOver(c1, dst[p + 1]);
        dst[p + 2] = blendSrcOver(c2, dst[p + 2]);
        dst[p + 3] = blendSrcOver(c3, dst[p + 3]);
        p += 4;
      }
      while (p < end) {
        final q = dx * dx + dy * dy;
        final clamped = !(q < 1.0)
            ? 1023
            : (math.sqrt(q) * 1023.0 + 0.5).toInt();
        var c = lut1024[clamped];
        if (modulateAlpha) c = scalePremul255(c, opacity255);
        if (cov < 256) c = scalePremul(c, cov);
        dst[p] = blendSrcOver(c, dst[p]);
        dx += nia;
        dy += nib;
        p++;
      }
    }
  }

  // Round x / 255 without integer division (0 <= x <= 255 * 255).
  @pragma('vm:prefer-inline')
  static int div255(int x) {
    final biased = x + 128;
    return (biased + (biased >> 8)) >> 8;
  }

  static int _blendChannel(int sc, int dc, int sa, int da, int mode) {
    // Keep the entire premultiplied result in a single numerator, so rounding
    // happens once. These are the blend equations in premultiplied form.
    final linear = sc * (255 - da) + dc * (255 - sa);
    final overlap = switch (mode) {
      1 => sc * dc,
      3 => 2 * dc <= da ? 2 * sc * dc : sa * da - 2 * (sa - sc) * (da - dc),
      4 => math.min(sc * da, dc * sa),
      5 => math.max(sc * da, dc * sa),
      8 => 2 * sc <= sa ? 2 * sc * dc : sa * da - 2 * (sa - sc) * (da - dc),
      10 => (sc * da - dc * sa).abs(),
      11 => sc * da + dc * sa - 2 * sc * dc,
      _ => sc * da,
    };
    return div255(linear + overlap);
  }

  static int blendPixel(int src, int dst, int mode) {
    if (src == 0) return dst;
    if (dst == 0) return src;

    final sa = src >>> 24, da = dst >>> 24;
    final sr = (src >>> 16) & 255, dr = (dst >>> 16) & 255;
    final sg = (src >>> 8) & 255, dg = (dst >>> 8) & 255;
    final sb = src & 255, db = dst & 255;

    if (mode == 16) {
      return (math.min(255, sa + da) << 24) |
          (math.min(255, sr + dr) << 16) |
          (math.min(255, sg + dg) << 8) |
          math.min(255, sb + db);
    }
    final a = sa + da - div255(sa * da);
    if (usesAdvancedBlend(mode)) {
      return _advancedBlend(sr, sg, sb, dr, dg, db, sa, da, a, mode);
    }
    if (mode == 2) {
      // Screen simplifies to s + d - s*d for premultiplied channels.
      return (a << 24) |
          ((sr + dr - div255(sr * dr)) << 16) |
          ((sg + dg - div255(sg * dg)) << 8) |
          (sb + db - div255(sb * db));
    }
    return (a << 24) |
        (_blendChannel(sr, dr, sa, da, mode) << 16) |
        (_blendChannel(sg, dg, sa, da, mode) << 8) |
        _blendChannel(sb, db, sa, da, mode);
  }

  // W3C Compositing and Blending Level 1, §10. The overlap color is
  // computed in straight RGB; the result is composed in premultiplied RGB.
  static bool usesAdvancedBlend(int mode) =>
      mode == 6 || mode == 7 || mode == 9 || (mode >= 12 && mode <= 15);

  static int _advancedBlend(
    int sr,
    int sg,
    int sb,
    int dr,
    int dg,
    int db,
    int sa,
    int da,
    int alpha,
    int mode,
  ) {
    final s = (sr / sa, sg / sa, sb / sa);
    final d = (dr / da, dg / da, db / da);
    final (r, g, b) = switch (mode) {
      12 => _setLum(_setSat(s, _sat(d)), _lum(d)),
      13 => _setLum(_setSat(d, _sat(s)), _lum(d)),
      14 => _setLum(s, _lum(d)),
      15 => _setLum(d, _lum(s)),
      _ => (
        _advancedChannel(d.$1, s.$1, mode),
        _advancedChannel(d.$2, s.$2, mode),
        _advancedChannel(d.$3, s.$3, mode),
      ),
    };
    int premul(int s, int d, double overlap) =>
        ((s * (255 - da) + d * (255 - sa) + sa * da * overlap) / 255)
            .round()
            .clamp(0, alpha);
    return (alpha << 24) |
        (premul(sr, dr, r) << 16) |
        (premul(sg, dg, g) << 8) |
        premul(sb, db, b);
  }

  static double _advancedChannel(double d, double s, int mode) {
    if (mode == 6) return d == 0 ? 0 : (s == 1 ? 1 : math.min(1, d / (1 - s)));
    if (mode == 7) {
      return d == 1 ? 1 : (s == 0 ? 0 : 1 - math.min(1, (1 - d) / s));
    }
    if (s <= .5) return d - (1 - 2 * s) * d * (1 - d);
    final curve = d <= .25 ? ((16 * d - 12) * d + 4) * d : math.sqrt(d);
    return d + (2 * s - 1) * (curve - d);
  }

  static double _lum((double, double, double) c) =>
      .3 * c.$1 + .59 * c.$2 + .11 * c.$3;

  static double _sat((double, double, double) c) =>
      math.max(c.$1, math.max(c.$2, c.$3)) -
      math.min(c.$1, math.min(c.$2, c.$3));

  static (double, double, double) _setSat(
    (double, double, double) c,
    double sat,
  ) {
    final low = math.min(c.$1, math.min(c.$2, c.$3));
    final span = _sat(c);
    if (span == 0) return (0, 0, 0);
    return (
      (c.$1 - low) * sat / span,
      (c.$2 - low) * sat / span,
      (c.$3 - low) * sat / span,
    );
  }

  static (double, double, double) _setLum(
    (double, double, double) c,
    double lum,
  ) {
    final delta = lum - _lum(c);
    final low = math.min(c.$1, math.min(c.$2, c.$3)) + delta;
    final high = math.max(c.$1, math.max(c.$2, c.$3)) + delta;
    double clip(double v) {
      v += delta;
      if (low < 0) v = lum + (v - lum) * lum / (lum - low);
      if (high > 1) v = lum + (v - lum) * (1 - lum) / (high - lum);
      return v;
    }

    return (clip(c.$1), clip(c.$2), clip(c.$3));
  }

  static int _blendMultiply(int src, int dst) {
    if (src == 0) return dst;
    if (dst == 0) return src;
    final sa = src >>> 24, da = dst >>> 24;
    final invSa = 255 - sa, invDa = 255 - da;
    final sr = (src >>> 16) & 255, dr = (dst >>> 16) & 255;
    final sg = (src >>> 8) & 255, dg = (dst >>> 8) & 255;
    final sb = src & 255, db = dst & 255;
    final a = sa + da - div255(sa * da);
    final r = div255(sr * invDa + dr * invSa + sr * dr);
    final g = div255(sg * invDa + dg * invSa + sg * dg);
    final b = div255(sb * invDa + db * invSa + sb * db);
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  static void blendSolidSpans(
    Uint32List dst,
    int originX,
    int originY,
    int stride,
    RleSpans spans,
    int color,
    int mode,
    NativePixelBuffer? nativeDst,
  ) {
    if (color == 0) return;
    if (nativeDst != null &&
        nativeBlendSolid(
          nativeDst,
          originX,
          originY,
          stride,
          spans.buffer,
          spans.spanCount,
          color,
          mode,
        )) {
      return;
    }
    final data = spans.data;
    final count = spans.spanCount * 2;
    var prevSrc = 0, prevDst = 0, result = 0;
    if (mode == 1) {
      for (var i = 0; i < count; i += 2) {
        final xy = data[i], run = data[i + 1];
        final src = scalePremul(color, (run & 255) + 1);
        if (src == 0) continue;
        final start =
            (((xy >>> 16) & 65535) - originY) * stride + (xy & 65535) - originX;
        final end = start + (run >>> 8);
        for (var p = start; p < end; p++) {
          final d = dst[p];
          if (src != prevSrc || d != prevDst) {
            prevSrc = src;
            prevDst = d;
            result = _blendMultiply(src, d);
          }
          dst[p] = result;
        }
      }
      return;
    }
    for (var i = 0; i < count; i += 2) {
      final xy = data[i], run = data[i + 1];
      final src = scalePremul(color, (run & 255) + 1);
      if (src == 0) continue;
      final start =
          (((xy >>> 16) & 65535) - originY) * stride + (xy & 65535) - originX;
      final end = start + (run >>> 8);
      for (var p = start; p < end; p++) {
        final d = dst[p];
        if (src != prevSrc || d != prevDst) {
          prevSrc = src;
          prevDst = d;
          result = blendPixel(src, d, mode);
        }
        dst[p] = result;
      }
    }
  }

  static void compositeBlended(
    Uint32List dst,
    int dstOriginX,
    int dstOriginY,
    int dstStride,
    Uint32List src,
    int srcOriginX,
    int srcOriginY,
    int srcStride,
    int w,
    int h,
    int blendMode, {
    int alpha = 255,
  }) {
    if (alpha <= 0) return;
    final hasAlpha = alpha < 255;
    var prevRaw = 0, prevScaled = 0;
    var prevSrc = 0, prevDst = 0, result = 0;
    var dstRow = dstOriginY * dstStride + dstOriginX;
    var srcRow = srcOriginY * srcStride + srcOriginX;
    for (var y = 0; y < h; y++, dstRow += dstStride, srcRow += srcStride) {
      for (var x = 0; x < w; x++) {
        var s = src[srcRow + x];
        if (s == 0) continue;
        if (hasAlpha) {
          if (s != prevRaw) {
            prevRaw = s;
            prevScaled = scalePremul255(s, alpha);
          }
          s = prevScaled;
          if (s == 0) continue;
        }
        final d = dst[dstRow + x];
        if (d == 0) {
          dst[dstRow + x] = s;
          continue;
        }
        if (blendMode == 0) {
          dst[dstRow + x] = blendSrcOver(s, d);
        } else {
          if (s != prevSrc || d != prevDst) {
            prevSrc = s;
            prevDst = d;
            result = blendMode == 1
                ? _blendMultiply(s, d)
                : blendPixel(s, d, blendMode);
          }
          dst[dstRow + x] = result;
        }
      }
    }
  }
}
