import 'dart:math' as math;
import 'dart:typed_data';

import 'scanline_rasterizer.dart';
import 'swar_blender.dart';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');

void compositeMatteWithClipMaskDart(
  Uint32List target,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  Uint32List layerBuf,
  Uint32List matteBuf,
  int bw,
  int bh,
  int bx0,
  int by0,
  bool isDstOut,
  bool isLuma,
  int bm,
  RleSpans clipMask,
) {
  final bx1 = bx0 + bw;
  final by1 = by0 + bh;
  final data = clipMask.data;
  final count = clipMask.spanCount * 2;
  for (var i = 0; i < count; i += 2) {
    final w0 = data[i];
    final y = (w0 >>> 16) & 0xFFFF;
    if (y < by0) continue;
    if (y >= by1) break;
    final w1 = data[i + 1];
    final sx = w0 & 0xFFFF;
    final len = w1 >>> 8;
    final xStart = sx < bx0 ? bx0 : sx;
    final xEnd = sx + len > bx1 ? bx1 : sx + len;
    if (xStart >= xEnd) continue;
    final cov = (w1 & 0xFF) + 1;
    final srcRow = (y - by0) * bw - bx0;
    final dstRow = (y - dstOriginY) * dstStride - dstOriginX;
    for (var x = xStart; x < xEnd; x++) {
      final tPx = layerBuf[srcRow + x];
      if (tPx == 0) continue;
      final mPx = matteBuf[srcRow + x];
      final int factor;
      if (!isLuma) {
        final mAlpha = mPx >>> 24;
        factor = isDstOut ? (255 - mAlpha) : mAlpha;
      } else {
        final r = (mPx >>> 16) & 0xFF;
        final g = (mPx >>> 8) & 0xFF;
        final b = mPx & 0xFF;
        final rawLum = (19595 * r + 38470 * g + 7471 * b + 32768) >>> 16;
        final lum = rawLum > 255 ? 255 : rawLum;
        factor = isDstOut ? (255 - lum) : lum;
      }
      if (factor == 0) continue;
      var masked = factor == 255
          ? tPx
          : SwarBlender.scalePremul255(tPx, factor);
      if (cov != 256) masked = SwarBlender.scalePremul(masked, cov);
      if (masked == 0) continue;
      final d = dstRow + x;
      target[d] = bm == 0
          ? SwarBlender.blendSrcOver(masked, target[d])
          : SwarBlender.blendPixel(masked, target[d], bm);
    }
  }
}

void compositeMatteDart(
  Uint32List target,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  Uint32List layerBuf,
  Uint32List matteBuf,
  int bw,
  int bh,
  int bx0,
  int by0,
  bool isDstOut,
  bool isLuma,
  int bm,
) {
  if (bw <= 0 || bh <= 0) return;
  final dstColOffset = bx0 - dstOriginX;
  final firstDst = (by0 - dstOriginY) * dstStride + dstColOffset;
  final lastDstEnd =
      (by0 + bh - 1 - dstOriginY) * dstStride + dstColOffset + bw;
  final srcCount = bw * bh;
  if (dstStride <= 0 ||
      by0 < dstOriginY ||
      dstColOffset < 0 ||
      dstColOffset + bw > dstStride ||
      firstDst < 0 ||
      lastDstEnd > target.length ||
      srcCount > layerBuf.length ||
      srcCount > matteBuf.length) {
    return;
  }
  if (!isLuma && bm == 0) {
    final canSimd =
        !_isWeb &&
        bw >= 16 &&
        (bw & 3) == 0 &&
        (dstStride & 3) == 0 &&
        (dstColOffset & 3) == 0 &&
        (target.offsetInBytes & 7) == 0 &&
        (layerBuf.offsetInBytes & 7) == 0 &&
        (matteBuf.offsetInBytes & 7) == 0;
    if (!isDstOut) {
      if (canSimd) {
        _compositeMatteAlphaDstInSimdUnchecked(
          target,
          target.buffer.asUint64List(target.offsetInBytes, target.length >>> 1),
          dstOriginY,
          dstStride,
          dstColOffset,
          layerBuf,
          layerBuf.buffer.asUint64List(layerBuf.offsetInBytes, srcCount >>> 1),
          matteBuf,
          matteBuf.buffer.asUint64List(matteBuf.offsetInBytes, srcCount >>> 1),
          bw,
          bh,
          by0,
        );
        return;
      }
      _compositeMatteAlphaDstInUnchecked(
        target,
        dstOriginY,
        dstStride,
        dstColOffset,
        layerBuf,
        matteBuf,
        bw,
        bh,
        by0,
      );
      return;
    }
    if (canSimd) {
      _compositeMatteAlphaDstOutSimdUnchecked(
        target,
        target.buffer.asUint64List(target.offsetInBytes, target.length >>> 1),
        dstOriginY,
        dstStride,
        dstColOffset,
        layerBuf,
        layerBuf.buffer.asUint64List(layerBuf.offsetInBytes, srcCount >>> 1),
        matteBuf,
        matteBuf.buffer.asUint64List(matteBuf.offsetInBytes, srcCount >>> 1),
        bw,
        bh,
        by0,
      );
      return;
    }
    _compositeMatteAlphaDstOutUnchecked(
      target,
      dstOriginY,
      dstStride,
      dstColOffset,
      layerBuf,
      matteBuf,
      bw,
      bh,
      by0,
    );
    return;
  }

  for (var row = 0; row < bh; row++) {
    final srcRow = row * bw;
    final dstRow = (by0 + row - dstOriginY) * dstStride + dstColOffset;
    for (var col = 0; col < bw; col++) {
      final tPx = layerBuf[srcRow + col];
      if (tPx == 0) continue;
      final mPx = matteBuf[srcRow + col];
      final int factor;
      if (!isLuma) {
        final mAlpha = mPx >>> 24;
        factor = isDstOut ? (255 - mAlpha) : mAlpha;
      } else {
        // Matte pixels are already premultiplied (r = R_straight * mAlpha / 255),
        // so BT.601 luminance directly on premultiplied RGB equals
        // mAlpha * luma_straight, preserving subpixel anti-aliasing and opacity.
        final r = (mPx >>> 16) & 0xFF;
        final g = (mPx >>> 8) & 0xFF;
        final b = mPx & 0xFF;
        final rawLum = (19595 * r + 38470 * g + 7471 * b + 32768) >>> 16;
        final lum = rawLum > 255 ? 255 : rawLum;
        factor = isDstOut ? (255 - lum) : lum;
      }
      if (factor == 0) continue;
      final masked = factor == 255
          ? tPx
          : SwarBlender.scalePremul255(tPx, factor);
      final i = dstRow + col;
      target[i] = bm == 0
          ? SwarBlender.blendSrcOver(masked, target[i])
          : SwarBlender.blendPixel(masked, target[i], bm);
    }
  }
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
void _compositeMatteAlphaDstInSimdUnchecked(
  Uint32List target,
  Uint64List target64,
  int dstOriginY,
  int dstStride,
  int dstColOffset,
  Uint32List layerBuf,
  Uint64List layer64,
  Uint32List matteBuf,
  Uint64List matte64,
  int bw,
  int bh,
  int by0,
) {
  const alphaMask64 = (0xFF000000 << 32) | 0xFF000000;
  final bw2 = bw >>> 1;
  final dstStride2 = dstStride >>> 1;
  final dstCol2 = dstColOffset >>> 1;
  for (var row = 0; row < bh; row++) {
    final sRow2 = row * bw2;
    final dRow2 = (by0 + row - dstOriginY) * dstStride2 + dstCol2;
    for (var q = 0; q < bw2; q += 2) {
      final sIdx = sRow2 + q;
      final t0 = layer64[sIdx];
      final t1 = layer64[sIdx + 1];
      if ((t0 | t1) == 0) continue;
      final ma0 = matte64[sIdx] & alphaMask64;
      final ma1 = matte64[sIdx + 1] & alphaMask64;
      if ((ma0 | ma1) == 0) continue;
      final dIdx = dRow2 + q;
      if ((ma0 & ma1) == alphaMask64 &&
          ((t0 & t1) & alphaMask64) == alphaMask64) {
        target64[dIdx] = t0;
        target64[dIdx + 1] = t1;
        continue;
      }
      final s = sIdx << 1;
      final d = dIdx << 1;
      for (var k = 0; k < 4; k++) {
        final t = layerBuf[s + k];
        if (t == 0) continue;
        final m = matteBuf[s + k] >>> 24;
        if (m == 0) continue;
        final masked = m == 255 ? t : SwarBlender.scalePremul255(t, m);
        target[d + k] = SwarBlender.blendSrcOver(masked, target[d + k]);
      }
    }
  }
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
void _compositeMatteAlphaDstOutSimdUnchecked(
  Uint32List target,
  Uint64List target64,
  int dstOriginY,
  int dstStride,
  int dstColOffset,
  Uint32List layerBuf,
  Uint64List layer64,
  Uint32List matteBuf,
  Uint64List matte64,
  int bw,
  int bh,
  int by0,
) {
  const alphaMask64 = (0xFF000000 << 32) | 0xFF000000;
  final bw2 = bw >>> 1;
  final dstStride2 = dstStride >>> 1;
  final dstCol2 = dstColOffset >>> 1;
  for (var row = 0; row < bh; row++) {
    final sRow2 = row * bw2;
    final dRow2 = (by0 + row - dstOriginY) * dstStride2 + dstCol2;
    for (var q = 0; q < bw2; q += 2) {
      final sIdx = sRow2 + q;
      final t0 = layer64[sIdx];
      final t1 = layer64[sIdx + 1];
      if ((t0 | t1) == 0) continue;
      final ma0 = matte64[sIdx] & alphaMask64;
      final ma1 = matte64[sIdx + 1] & alphaMask64;
      if ((ma0 & ma1) == alphaMask64) continue;
      final dIdx = dRow2 + q;
      if ((ma0 | ma1) == 0 && ((t0 & t1) & alphaMask64) == alphaMask64) {
        target64[dIdx] = t0;
        target64[dIdx + 1] = t1;
        continue;
      }
      final s = sIdx << 1;
      final d = dIdx << 1;
      for (var k = 0; k < 4; k++) {
        final t = layerBuf[s + k];
        if (t == 0) continue;
        final f = 255 - (matteBuf[s + k] >>> 24);
        if (f == 0) continue;
        final masked = f == 255 ? t : SwarBlender.scalePremul255(t, f);
        target[d + k] = SwarBlender.blendSrcOver(masked, target[d + k]);
      }
    }
  }
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
void _compositeMatteAlphaDstInUnchecked(
  Uint32List target,
  int dstOriginY,
  int dstStride,
  int dstColOffset,
  Uint32List layerBuf,
  Uint32List matteBuf,
  int bw,
  int bh,
  int by0,
) {
  // Alpha dstIn + normal SrcOver (most common matte path).
  final colEnd4 = bw - 3;
  for (var row = 0; row < bh; row++) {
    final srcRow = row * bw;
    final dstRow = (by0 + row - dstOriginY) * dstStride + dstColOffset;
    var col = 0;
    while (col < colEnd4) {
      final s = srcRow + col;
      final t0 = layerBuf[s];
      final t1 = layerBuf[s + 1];
      final t2 = layerBuf[s + 2];
      final t3 = layerBuf[s + 3];
      if (((t0 | t1) | (t2 | t3)) == 0) {
        col += 4;
        continue;
      }
      final mp0 = matteBuf[s];
      final mp1 = matteBuf[s + 1];
      final mp2 = matteBuf[s + 2];
      final mp3 = matteBuf[s + 3];
      if ((((mp0 | mp1) | (mp2 | mp3)) & 0xFF000000) == 0) {
        col += 4;
        continue;
      }
      final d = dstRow + col;
      if (((mp0 & mp1) & (mp2 & mp3)) >= 0xFF000000) {
        if (((t0 & t1) & (t2 & t3)) >= 0xFF000000) {
          target[d] = t0;
          target[d + 1] = t1;
          target[d + 2] = t2;
          target[d + 3] = t3;
        } else {
          if (t0 != 0) target[d] = SwarBlender.blendSrcOver(t0, target[d]);
          if (t1 != 0) {
            target[d + 1] = SwarBlender.blendSrcOver(t1, target[d + 1]);
          }
          if (t2 != 0) {
            target[d + 2] = SwarBlender.blendSrcOver(t2, target[d + 2]);
          }
          if (t3 != 0) {
            target[d + 3] = SwarBlender.blendSrcOver(t3, target[d + 3]);
          }
        }
        col += 4;
        continue;
      }
      final m0 = mp0 >>> 24;
      if (t0 != 0 && m0 != 0) {
        final masked = m0 == 255 ? t0 : SwarBlender.scalePremul255(t0, m0);
        target[d] = SwarBlender.blendSrcOver(masked, target[d]);
      }
      final m1 = mp1 >>> 24;
      if (t1 != 0 && m1 != 0) {
        final masked = m1 == 255 ? t1 : SwarBlender.scalePremul255(t1, m1);
        target[d + 1] = SwarBlender.blendSrcOver(masked, target[d + 1]);
      }
      final m2 = mp2 >>> 24;
      if (t2 != 0 && m2 != 0) {
        final masked = m2 == 255 ? t2 : SwarBlender.scalePremul255(t2, m2);
        target[d + 2] = SwarBlender.blendSrcOver(masked, target[d + 2]);
      }
      final m3 = mp3 >>> 24;
      if (t3 != 0 && m3 != 0) {
        final masked = m3 == 255 ? t3 : SwarBlender.scalePremul255(t3, m3);
        target[d + 3] = SwarBlender.blendSrcOver(masked, target[d + 3]);
      }
      col += 4;
    }
    while (col < bw) {
      final tPx = layerBuf[srcRow + col];
      if (tPx != 0) {
        final mAlpha = matteBuf[srcRow + col] >>> 24;
        if (mAlpha != 0) {
          final masked = mAlpha == 255
              ? tPx
              : SwarBlender.scalePremul255(tPx, mAlpha);
          final i = dstRow + col;
          target[i] = SwarBlender.blendSrcOver(masked, target[i]);
        }
      }
      col++;
    }
  }
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
void _compositeMatteAlphaDstOutUnchecked(
  Uint32List target,
  int dstOriginY,
  int dstStride,
  int dstColOffset,
  Uint32List layerBuf,
  Uint32List matteBuf,
  int bw,
  int bh,
  int by0,
) {
  // Alpha dstOut (inverted) + normal SrcOver.
  final colEnd4 = bw - 3;
  for (var row = 0; row < bh; row++) {
    final srcRow = row * bw;
    final dstRow = (by0 + row - dstOriginY) * dstStride + dstColOffset;
    var col = 0;
    while (col < colEnd4) {
      final s = srcRow + col;
      final t0 = layerBuf[s];
      final t1 = layerBuf[s + 1];
      final t2 = layerBuf[s + 2];
      final t3 = layerBuf[s + 3];
      if (((t0 | t1) | (t2 | t3)) == 0) {
        col += 4;
        continue;
      }
      final mp0 = matteBuf[s];
      final mp1 = matteBuf[s + 1];
      final mp2 = matteBuf[s + 2];
      final mp3 = matteBuf[s + 3];
      if (((mp0 & mp1) & (mp2 & mp3)) >= 0xFF000000) {
        col += 4;
        continue;
      }
      final d = dstRow + col;
      if ((((mp0 | mp1) | (mp2 | mp3)) & 0xFF000000) == 0) {
        if (((t0 & t1) & (t2 & t3)) >= 0xFF000000) {
          target[d] = t0;
          target[d + 1] = t1;
          target[d + 2] = t2;
          target[d + 3] = t3;
        } else {
          if (t0 != 0) target[d] = SwarBlender.blendSrcOver(t0, target[d]);
          if (t1 != 0) {
            target[d + 1] = SwarBlender.blendSrcOver(t1, target[d + 1]);
          }
          if (t2 != 0) {
            target[d + 2] = SwarBlender.blendSrcOver(t2, target[d + 2]);
          }
          if (t3 != 0) {
            target[d + 3] = SwarBlender.blendSrcOver(t3, target[d + 3]);
          }
        }
        col += 4;
        continue;
      }
      final f0 = 255 - (mp0 >>> 24);
      if (t0 != 0 && f0 != 0) {
        final masked = f0 == 255 ? t0 : SwarBlender.scalePremul255(t0, f0);
        target[d] = SwarBlender.blendSrcOver(masked, target[d]);
      }
      final f1 = 255 - (mp1 >>> 24);
      if (t1 != 0 && f1 != 0) {
        final masked = f1 == 255 ? t1 : SwarBlender.scalePremul255(t1, f1);
        target[d + 1] = SwarBlender.blendSrcOver(masked, target[d + 1]);
      }
      final f2 = 255 - (mp2 >>> 24);
      if (t2 != 0 && f2 != 0) {
        final masked = f2 == 255 ? t2 : SwarBlender.scalePremul255(t2, f2);
        target[d + 2] = SwarBlender.blendSrcOver(masked, target[d + 2]);
      }
      final f3 = 255 - (mp3 >>> 24);
      if (t3 != 0 && f3 != 0) {
        final masked = f3 == 255 ? t3 : SwarBlender.scalePremul255(t3, f3);
        target[d + 3] = SwarBlender.blendSrcOver(masked, target[d + 3]);
      }
      col += 4;
    }
    while (col < bw) {
      final tPx = layerBuf[srcRow + col];
      if (tPx != 0) {
        final factor = 255 - (matteBuf[srcRow + col] >>> 24);
        if (factor != 0) {
          final masked = factor == 255
              ? tPx
              : SwarBlender.scalePremul255(tPx, factor);
          final i = dstRow + col;
          target[i] = SwarBlender.blendSrcOver(masked, target[i]);
        }
      }
      col++;
    }
  }
}

void compositeInnerShadow(
  int shadowArgb,
  int opacity,
  int blendMode,
  Uint32List src,
  int sx,
  int sy,
  int srcStride,
  (int, int, int, int) samples,
  Uint32List dst,
  int dx,
  int dy,
  int dstStride,
  (int, int, int, int) output,
  int stepX,
  int stepY,
  int wx,
  int wy,
  bool inPlace,
  bool skipTint, [
  RleSpans? clipMask,
]) {
  final (sx0, sy0, sx1, sy1) = samples;
  final (x0, y0, x1, y1) = output;
  final div255 = SwarBlender.div255;
  final strength = shadowArgb >>> 24;
  final r = div255((255 - ((shadowArgb >>> 16) & 255)) * strength);
  final g = div255((255 - ((shadowArgb >>> 8) & 255)) * strength);
  final b = div255((255 - (shadowArgb & 255)) * strength);

  int tintPixel(int p, int x, int? i0, int? i1) {
    if (skipTint) return p;
    final xA = x + stepX, xB = xA + 1;
    final validA = xA >= sx0 && xA < sx1;
    final validB = xB >= sx0 && xB < sx1;
    final a00 = i0 != null && validA ? src[i0 + xA] >>> 24 : 0;
    final a01 = i0 != null && validB ? src[i0 + xB] >>> 24 : 0;
    final a10 = i1 != null && validA ? src[i1 + xA] >>> 24 : 0;
    final a11 = i1 != null && validB ? src[i1 + xB] >>> 24 : 0;
    final edge =
        255 -
        (a00 & a01 & a10 & a11 == 255
            ? 255
            : (((a00 * (256 - wx) + a01 * wx) * (256 - wy) +
                      (a10 * (256 - wx) + a11 * wx) * wy +
                      32768) >>>
                  16));
    if (edge == 0) return p;
    return (p & 0xff000000) |
        (div255(((p >>> 16) & 255) * (255 - div255(r * edge))) << 16) |
        (div255(((p >>> 8) & 255) * (255 - div255(g * edge))) << 8) |
        div255((p & 255) * (255 - div255(b * edge)));
  }

  if (clipMask != null) {
    final data = clipMask.data;
    final count = clipMask.spanCount * 2;
    if (inPlace) {
      // Pass 1: tint RGB in-place while preserving original alpha for neighbor lookups.
      for (var sIdx = 0; sIdx < count; sIdx += 2) {
        final w0 = data[sIdx];
        final y = (w0 >>> 16) & 0xFFFF;
        if (y < y0) continue;
        if (y >= y1) break;
        final w1 = data[sIdx + 1];
        final cx = w0 & 0xFFFF;
        final len = w1 >>> 8;
        final xStart = cx < x0 ? x0 : cx;
        final xEnd = cx + len > x1 ? x1 : cx + len;
        if (xStart >= xEnd) continue;
        final row0 = y + stepY;
        final row1 = row0 + 1;
        final i0 = row0 >= sy0 && row0 < sy1
            ? (row0 - sy) * srcStride - sx
            : null;
        final i1 = row1 >= sy0 && row1 < sy1
            ? (row1 - sy) * srcStride - sx
            : null;
        final srcRow = (y - sy) * srcStride - sx;
        final dstRow = (y - dy) * dstStride - dx;
        for (var x = xStart; x < xEnd; x++) {
          final p = src[srcRow + x];
          if (p == 0) continue;
          dst[dstRow + x] = tintPixel(p, x, i0, i1);
        }
      }
      // Pass 2: apply layer opacity and clip coverage after all alpha reads finish.
      for (var sIdx = 0; sIdx < count; sIdx += 2) {
        final w0 = data[sIdx];
        final y = (w0 >>> 16) & 0xFFFF;
        if (y < y0) continue;
        if (y >= y1) break;
        final w1 = data[sIdx + 1];
        final cov = (w1 & 0xFF) + 1;
        if (opacity == 255 && cov == 256) continue;
        final cx = w0 & 0xFFFF;
        final len = w1 >>> 8;
        final xStart = cx < x0 ? x0 : cx;
        final xEnd = cx + len > x1 ? x1 : cx + len;
        if (xStart >= xEnd) continue;
        final dstRow = (y - dy) * dstStride - dx;
        for (var x = xStart; x < xEnd; x++) {
          var p = dst[dstRow + x];
          if (p == 0) continue;
          if (opacity != 255) p = SwarBlender.scalePremul255(p, opacity);
          if (cov != 256) p = SwarBlender.scalePremul(p, cov);
          dst[dstRow + x] = p;
        }
      }
      return;
    }
    for (var sIdx = 0; sIdx < count; sIdx += 2) {
      final w0 = data[sIdx];
      final y = (w0 >>> 16) & 0xFFFF;
      if (y < y0) continue;
      if (y >= y1) break;
      final w1 = data[sIdx + 1];
      final cx = w0 & 0xFFFF;
      final len = w1 >>> 8;
      final xStart = cx < x0 ? x0 : cx;
      final xEnd = cx + len > x1 ? x1 : cx + len;
      if (xStart >= xEnd) continue;
      final cov = (w1 & 0xFF) + 1;
      final row0 = y + stepY;
      final row1 = row0 + 1;
      final i0 = row0 >= sy0 && row0 < sy1
          ? (row0 - sy) * srcStride - sx
          : null;
      final i1 = row1 >= sy0 && row1 < sy1
          ? (row1 - sy) * srcStride - sx
          : null;
      final srcRow = (y - sy) * srcStride - sx;
      final dstRow = (y - dy) * dstStride - dx;
      for (var x = xStart; x < xEnd; x++) {
        var p = src[srcRow + x];
        if (p == 0) continue;
        p = tintPixel(p, x, i0, i1);
        if (opacity != 255) p = SwarBlender.scalePremul255(p, opacity);
        if (cov != 256) p = SwarBlender.scalePremul(p, cov);
        if (p == 0) continue;
        final i = dstRow + x;
        dst[i] = blendMode == 0
            ? SwarBlender.blendSrcOver(p, dst[i])
            : SwarBlender.blendPixel(p, dst[i], blendMode);
      }
    }
    return;
  }

  // An in-place pass needs the original sample alpha. RGB writes preserve it;
  // apply layer opacity only after all samples have been read.
  for (var y = y0; y < y1; y++) {
    final row0 = y + stepY;
    final row1 = row0 + 1;
    final i0 = row0 >= sy0 && row0 < sy1 ? (row0 - sy) * srcStride - sx : null;
    final i1 = row1 >= sy0 && row1 < sy1 ? (row1 - sy) * srcStride - sx : null;
    final srcRow = (y - sy) * srcStride - sx;
    final dstRow = (y - dy) * dstStride - dx;
    for (var x = x0; x < x1; x++) {
      var p = src[srcRow + x];
      if (p == 0) continue;
      p = tintPixel(p, x, i0, i1);
      final i = dstRow + x;
      if (inPlace) {
        dst[i] = p;
      } else {
        if (opacity != 255) p = SwarBlender.scalePremul255(p, opacity);
        dst[i] = blendMode == 0
            ? SwarBlender.blendSrcOver(p, dst[i])
            : SwarBlender.blendPixel(p, dst[i], blendMode);
      }
    }
  }
  if (inPlace && opacity != 255) {
    for (var y = y0; y < y1; y++) {
      final row = (y - dy) * dstStride - dx;
      for (var x = x0; x < x1; x++) {
        dst[row + x] = SwarBlender.scalePremul255(dst[row + x], opacity);
      }
    }
  }
}

void fillFocalGradientSpans(
  Uint32List dst,
  int ox,
  int oy,
  int stride,
  RleSpans spans,
  Uint32List lut,
  int opacity,
  int blendMode,
  (double, double, double, double, double, double) inverse,
  double cx,
  double cy,
  double radius,
  (double, double) focus,
) {
  final (ia, ib, ic, id, itx, ity) = inverse;
  final (fx, fy) = focus;
  final k = 1 - fx * fx - fy * fy;
  if (!(k > 1e-12) || !(radius > 0.0) || !radius.isFinite) return;
  final stepX = ia / radius, stepY = ib / radius;
  final data = spans.data;
  for (var i = 0; i < spans.spanCount * 2; i += 2) {
    final xy = data[i], run = data[i + 1];
    final x = xy & 65535, y = (xy >>> 16) & 65535;
    final cov = (run & 255) + 1;
    var dx = (ia * (x + .5) + ic * (y + .5) + itx - cx) / radius - fx;
    var dy = (ib * (x + .5) + id * (y + .5) + ity - cy) / radius - fy;
    final start = (y - oy) * stride + x - ox;
    final end = start + (run >>> 8);
    for (var p = start; p < end; p++, dx += stepX, dy += stepY) {
      // Solve |focus + (pixel - focus) / t| = 1 for the positive t.
      final dot = dx * fx + dy * fy;
      final disc = dot * dot + k * (dx * dx + dy * dy);
      final root = disc > 0.0 ? math.sqrt(disc) : 0.0;
      final t = (dot + root) / k;
      final idx = !(t > 0.0)
          ? 0
          : (t >= 1.0 ? 1023 : (t * 1023.0 + .5).toInt());
      var color = lut[idx];
      if (opacity != 255) color = SwarBlender.scalePremul255(color, opacity);
      if (cov != 256) color = SwarBlender.scalePremul(color, cov);
      dst[p] = blendMode == 0
          ? SwarBlender.blendSrcOver(color, dst[p])
          : SwarBlender.blendPixel(color, dst[p], blendMode);
    }
  }
}
