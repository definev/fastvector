import 'dart:math' as math;
import 'dart:typed_data';

import '../core/image.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import 'scanline_rasterizer.dart';
import 'swar_blender.dart';
import 'vector_pixels.dart';

/// Pure-Dart SWAR image sampler supporting all 4 [TileMode2D]s, nearest,
/// bilinear, mipmap (`medium`), and trilinear (`high`) filtering over
/// premultiplied BGRA8888 [PixelVectorImage]s.
final class SoftwareImageSampler {
  SoftwareImageSampler(
    this.image, {
    required this.tileX,
    required this.tileY,
    required this.filterQuality,
    required Affine2D deviceToImage,
  }) : _baseScale = _computeMinificationScale(deviceToImage) {
    if (filterQuality == FilterQuality2D.high && _baseScale < 1.0) {
      final (m0, m1, f) = image.trilinearLevelsForScale(_baseScale);
      _mip0 = m0;
      _mip1 = m1;
      _trilinearWeight = (f * 256.0).round().clamp(0, 256);
    } else if (filterQuality == FilterQuality2D.medium && _baseScale < 0.5) {
      _mip0 = image.mipLevelForScale(_baseScale);
      _mip1 = _mip0;
      _trilinearWeight = 0;
    } else {
      _mip0 = image;
      _mip1 = image;
      _trilinearWeight = 0;
    }
    _scaleX0 = _mip0.width / image.width;
    _scaleY0 = _mip0.height / image.height;
    _scaleX1 = _mip1.width / image.width;
    _scaleY1 = _mip1.height / image.height;
  }

  final PixelVectorImage image;
  final TileMode2D tileX;
  final TileMode2D tileY;
  final FilterQuality2D filterQuality;
  final double _baseScale;

  late final PixelVectorImage _mip0;
  late final PixelVectorImage _mip1;
  late final int _trilinearWeight;
  late final double _scaleX0;
  late final double _scaleY0;
  late final double _scaleX1;
  late final double _scaleY1;

  /// The primary mipmap level selected for the current transform scale.
  PixelVectorImage get primaryMip => _mip0;

  /// Whether this sampler can use the single-level C11 SIMD span kernel.
  bool get supportsSingleMipSpans => _trilinearWeight == 0;

  /// Adjusted inverse affine mapping device coordinates to [primaryMip] texels.
  Affine2D mipInverse(Affine2D deviceToImage) {
    if (identical(_mip0, image)) return deviceToImage;
    return Affine2D(
      deviceToImage.a * _scaleX0,
      deviceToImage.b * _scaleY0,
      deviceToImage.c * _scaleX0,
      deviceToImage.d * _scaleY0,
      deviceToImage.tx * _scaleX0,
      deviceToImage.ty * _scaleY0,
    );
  }

  static double _computeMinificationScale(Affine2D inv) {
    final sx = math.sqrt(inv.a * inv.a + inv.b * inv.b);
    final sy = math.sqrt(inv.c * inv.c + inv.d * inv.d);
    final maxStep = sx > sy ? sx : sy;
    if (!(maxStep > 0) || !maxStep.isFinite) return 1.0;
    return 1.0 / maxStep;
  }

  /// Samples premultiplied BGRA8888 at continuous base-image coordinates `(u, v)`.
  @pragma('vm:prefer-inline')
  int sample(double u, double v) {
    final s0 = _sampleMip(_mip0, u * _scaleX0, v * _scaleY0);
    if (_trilinearWeight == 0) return s0;
    final s1 = _sampleMip(_mip1, u * _scaleX1, v * _scaleY1);
    return _lerpPremul256(s0, s1, _trilinearWeight);
  }

  int _sampleMip(PixelVectorImage mip, double u, double v) {
    final w = mip.width;
    final h = mip.height;
    final stride = mip.rowStride;
    final pixels = mip.premulBgraPixels;

    if (filterQuality == FilterQuality2D.none) {
      final ix = _tileIndex(u.floor(), w, tileX);
      if (ix < 0) return 0;
      final iy = _tileIndex(v.floor(), h, tileY);
      if (iy < 0) return 0;
      return pixels[iy * stride + ix];
    }

    final fu = u - 0.5;
    final fv = v - 0.5;
    final x0 = fu.floor();
    final y0 = fv.floor();
    final fx = ((fu - x0) * 256.0).round().clamp(0, 256);
    final fy = ((fv - y0) * 256.0).round().clamp(0, 256);

    final ix0 = _tileIndex(x0, w, tileX);
    final ix1 = _tileIndex(x0 + 1, w, tileX);
    final iy0 = _tileIndex(y0, h, tileY);
    final iy1 = _tileIndex(y0 + 1, h, tileY);

    final int p00 = (ix0 < 0 || iy0 < 0) ? 0 : pixels[iy0 * stride + ix0];
    final int p10 = (ix1 < 0 || iy0 < 0) ? 0 : pixels[iy0 * stride + ix1];
    final int p01 = (ix0 < 0 || iy1 < 0) ? 0 : pixels[iy1 * stride + ix0];
    final int p11 = (ix1 < 0 || iy1 < 0) ? 0 : pixels[iy1 * stride + ix1];

    final top = _lerpPremul256(p00, p10, fx);
    final bot = _lerpPremul256(p01, p11, fx);
    return _lerpPremul256(top, bot, fy);
  }

  /// Pure-Dart RLE span fill for `srcOver` without colorFilter.
  void fillSpansSrcOver(
    Uint32List dst,
    int dstStride,
    RleSpans spans,
    Affine2D deviceToImage,
    int opacity,
  ) {
    if (opacity == 0 || spans.spanCount == 0) return;
    final words = spans.data;
    final a = deviceToImage.a;
    final b = deviceToImage.b;
    final c = deviceToImage.c;
    final d = deviceToImage.d;
    final tx = deviceToImage.tx;
    final ty = deviceToImage.ty;

    for (var i = 0; i < spans.spanCount * 2; i += 2) {
      final xy = words[i];
      final run = words[i + 1];
      final y = (xy >>> 16) & 65535;
      final x = xy & 65535;
      final len = run >>> 8;
      final coverage = (run & 255) + 1;
      final row = y * dstStride;
      final py = y + 0.5;
      var u = a * (x + 0.5) + c * py + tx;
      var v = b * (x + 0.5) + d * py + ty;
      final end = x + len;

      if (coverage == 256 && opacity == 255) {
        for (var col = x; col < end; col++) {
          final s = sample(u, v);
          if (s != 0) {
            final sa = s >>> 24;
            dst[row + col] = sa == 255
                ? s
                : SwarBlender.blendSrcOver(s, dst[row + col]);
          }
          u += a;
          v += b;
        }
      } else {
        final alphaScale = (opacity * coverage + 128) >> 8;
        if (alphaScale == 0) continue;
        for (var col = x; col < end; col++) {
          final raw = sample(u, v);
          if (raw != 0) {
            final s = alphaScale == 255
                ? raw
                : SwarBlender.scalePremul255(raw, alphaScale);
            if (s != 0) {
              dst[row + col] = SwarBlender.blendSrcOver(s, dst[row + col]);
            }
          }
          u += a;
          v += b;
        }
      }
    }
  }

  /// Fast-path axis-aligned scaled blit (no rotation/skew, rectangular clip).
  static void blitAxisAligned({
    required Uint32List dst,
    required int dstStride,
    required int clipX0,
    required int clipY0,
    required int clipX1,
    required int clipY1,
    required PixelVectorImage image,
    required double srcLeft,
    required double srcTop,
    required double srcWidth,
    required double srcHeight,
    required double dstLeft,
    required double dstTop,
    required double dstWidth,
    required double dstHeight,
    required FilterQuality2D filterQuality,
    required int opacity,
    required BlendMode2D mode,
    required VectorColorFilter? filter,
  }) {
    if (opacity == 0 ||
        srcWidth <= 0 ||
        srcHeight <= 0 ||
        dstWidth <= 0 ||
        dstHeight <= 0) {
      return;
    }
    final x0 = math.max(clipX0, dstLeft.floor());
    final y0 = math.max(clipY0, dstTop.floor());
    final x1 = math.min(clipX1, (dstLeft + dstWidth).ceil());
    final y1 = math.min(clipY1, (dstTop + dstHeight).ceil());
    if (x0 >= x1 || y0 >= y1) return;

    final scaleX = dstWidth / srcWidth;
    final scaleY = dstHeight / srcHeight;
    final minScale = scaleX < scaleY ? scaleX : scaleY;

    // Select mip level when minifying on medium quality.
    final PixelVectorImage srcImg;
    final double mipSx;
    final double mipSy;
    if (filterQuality == FilterQuality2D.medium && minScale < 0.5) {
      srcImg = image.mipLevelForScale(minScale);
      mipSx = srcImg.width / image.width;
      mipSy = srcImg.height / image.height;
    } else {
      srcImg = image;
      mipSx = 1.0;
      mipSy = 1.0;
    }

    final sLeft = srcLeft * mipSx;
    final sTop = srcTop * mipSy;
    final sWidth = srcWidth * mipSx;
    final sHeight = srcHeight * mipSy;
    final du = sWidth / dstWidth;
    final dv = sHeight / dstHeight;

    final sp = srcImg.premulBgraPixels;
    final sw = srcImg.width;
    final sh = srcImg.height;
    final ss = srcImg.rowStride;

    final minU = sLeft.floor().clamp(0, sw - 1);
    final maxU = ((sLeft + sWidth).ceil() - 1).clamp(minU, sw - 1);
    final minV = sTop.floor().clamp(0, sh - 1);
    final maxV = ((sTop + sHeight).ceil() - 1).clamp(minV, sh - 1);

    final nearest = filterQuality == FilterQuality2D.none;
    final simpleSrcOver = mode == BlendMode2D.srcOver && filter == null;

    for (var y = y0; y < y1; y++) {
      final dstCenterY = y + 0.5;
      if (dstCenterY < dstTop || dstCenterY >= dstTop + dstHeight) continue;
      final v = sTop + (dstCenterY - dstTop) * dv;
      final dRow = y * dstStride;

      if (nearest) {
        final iy = v.floor().clamp(minV, maxV);
        final sRow = iy * ss;
        var u = sLeft + (x0 + 0.5 - dstLeft) * du;
        for (var x = x0; x < x1; x++) {
          final dstCenterX = x + 0.5;
          if (dstCenterX >= dstLeft && dstCenterX < dstLeft + dstWidth) {
            final ix = u.floor().clamp(minU, maxU);
            final raw = sp[sRow + ix];
            _writePixel(
              dst,
              dRow + x,
              raw,
              opacity,
              mode,
              filter,
              simpleSrcOver,
            );
          }
          u += du;
        }
      } else {
        final fv = v - 0.5;
        final y0i = fv.floor();
        final fy = ((fv - y0i) * 256.0).round().clamp(0, 256);
        final iy0 = y0i.clamp(minV, maxV);
        final iy1 = (y0i + 1).clamp(minV, maxV);
        final sRow0 = iy0 * ss;
        final sRow1 = iy1 * ss;
        var u = sLeft + (x0 + 0.5 - dstLeft) * du;
        for (var x = x0; x < x1; x++) {
          final dstCenterX = x + 0.5;
          if (dstCenterX >= dstLeft && dstCenterX < dstLeft + dstWidth) {
            final fu = u - 0.5;
            final x0i = fu.floor();
            final fx = ((fu - x0i) * 256.0).round().clamp(0, 256);
            final ix0 = x0i.clamp(minU, maxU);
            final ix1 = (x0i + 1).clamp(minU, maxU);
            final top = _lerpPremul256(sp[sRow0 + ix0], sp[sRow0 + ix1], fx);
            final bot = _lerpPremul256(sp[sRow1 + ix0], sp[sRow1 + ix1], fx);
            final raw = _lerpPremul256(top, bot, fy);
            _writePixel(
              dst,
              dRow + x,
              raw,
              opacity,
              mode,
              filter,
              simpleSrcOver,
            );
          }
          u += du;
        }
      }
    }
  }

  @pragma('vm:prefer-inline')
  static void _writePixel(
    Uint32List dst,
    int index,
    int raw,
    int opacity,
    BlendMode2D mode,
    VectorColorFilter? filter,
    bool simpleSrcOver,
  ) {
    if (simpleSrcOver) {
      if (raw == 0) return;
      final s = opacity == 255 ? raw : SwarBlender.scalePremul255(raw, opacity);
      if (s == 0) return;
      final sa = s >>> 24;
      dst[index] = sa == 255 ? s : SwarBlender.blendSrcOver(s, dst[index]);
      return;
    }
    final filtered = filter == null ? raw : filterVectorPixel(raw, filter);
    final s = opacity == 255
        ? filtered
        : SwarBlender.scalePremul255(filtered, opacity);
    dst[index] = blendVectorPixel(s, dst[index], mode);
  }

  @pragma('vm:prefer-inline')
  static int _tileIndex(int i, int size, TileMode2D mode) {
    switch (mode) {
      case TileMode2D.clamp:
        if (i < 0) return 0;
        if (i >= size) return size - 1;
        return i;
      case TileMode2D.repeat:
        return i % size;
      case TileMode2D.mirror:
        final period = size << 1;
        final p = i % period;
        return p < size ? p : (period - 1 - p);
      case TileMode2D.decal:
        return (i < 0 || i >= size) ? -1 : i;
    }
  }

  /// Exact SWAR linear interpolation between two premultiplied BGRA8888 pixels
  /// with weight `t` in `[0, 256]`.
  @pragma('vm:prefer-inline')
  static int _lerpPremul256(int a, int b, int t) {
    if (t <= 0 || a == b) return a;
    if (t >= 256) return b;
    final inv = 256 - t;
    final rb =
        ((a & 0x00FF00FF) * inv + (b & 0x00FF00FF) * t + 0x00800080) >> 8;
    final ag =
        (((a >>> 8) & 0x00FF00FF) * inv +
            ((b >>> 8) & 0x00FF00FF) * t +
            0x00800080) >>
        8;
    return (rb & 0x00FF00FF) | ((ag & 0x00FF00FF) << 8);
  }
}
