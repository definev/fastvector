import 'dart:math' as math;
import 'dart:typed_data';

import '../core/paint.dart';
import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import 'pixel_buffer_surface.dart';
import 'swar_blender.dart';

@pragma('vm:prefer-inline')
int premultiplyColor(Color32 color) {
  final argb = color.argb;
  return SwarBlender.premulBgra(
    argb >>> 24,
    (argb >>> 16) & 255,
    (argb >>> 8) & 255,
    argb & 255,
  );
}

int _mulChannels(int a, int b) {
  var result = 0;
  for (var shift = 0; shift <= 24; shift += 8) {
    result |=
        SwarBlender.div255(((a >>> shift) & 255) * ((b >>> shift) & 255)) <<
        shift;
  }
  return result;
}

@pragma('vm:prefer-inline')
int _addPremulSaturating(int a, int b) {
  final ca = (a >>> 24) + (b >>> 24);
  final cr = ((a >>> 16) & 255) + ((b >>> 16) & 255);
  final cg = ((a >>> 8) & 255) + ((b >>> 8) & 255);
  final cb = (a & 255) + (b & 255);
  return ((ca > 255 ? 255 : ca) << 24) |
      ((cr > 255 ? 255 : cr) << 16) |
      ((cg > 255 ? 255 : cg) << 8) |
      (cb > 255 ? 255 : cb);
}

@pragma('vm:prefer-inline')
int blendVectorPixel(int source, int destination, BlendMode2D mode) {
  return switch (mode) {
    BlendMode2D.srcOver => SwarBlender.blendSrcOver(source, destination),
    BlendMode2D.clear => 0,
    BlendMode2D.src => source,
    BlendMode2D.dst => destination,
    BlendMode2D.dstOver => SwarBlender.blendSrcOver(destination, source),
    BlendMode2D.srcIn => SwarBlender.scalePremul255(source, destination >>> 24),
    BlendMode2D.dstIn => SwarBlender.scalePremul255(destination, source >>> 24),
    BlendMode2D.srcOut => SwarBlender.scalePremul255(
      source,
      255 - (destination >>> 24),
    ),
    BlendMode2D.dstOut => SwarBlender.scalePremul255(
      destination,
      255 - (source >>> 24),
    ),
    BlendMode2D.srcATop => _addPremulSaturating(
      SwarBlender.scalePremul255(source, destination >>> 24),
      SwarBlender.scalePremul255(destination, 255 - (source >>> 24)),
    ),
    BlendMode2D.dstATop => _addPremulSaturating(
      SwarBlender.scalePremul255(destination, source >>> 24),
      SwarBlender.scalePremul255(source, 255 - (destination >>> 24)),
    ),
    BlendMode2D.modulate => _mulChannels(source, destination),
    BlendMode2D.xor => _addPremulSaturating(
      SwarBlender.scalePremul255(source, 255 - (destination >>> 24)),
      SwarBlender.scalePremul255(destination, 255 - (source >>> 24)),
    ),
    _ => SwarBlender.blendPixel(
      source,
      destination,
      mode.index - BlendMode2D.multiply.index + 1,
    ),
  };
}

/// Interpolates the complete blend result by geometric coverage.
@pragma('vm:prefer-inline')
int blendCovered(int source, int destination, BlendMode2D mode, int coverage) {
  if (coverage == 256) return blendVectorPixel(source, destination, mode);
  // Coverage can be folded into the source for source-over.
  if (mode == BlendMode2D.srcOver) {
    return SwarBlender.blendSrcOver(
      SwarBlender.scalePremul(source, coverage),
      destination,
    );
  }
  final result = blendVectorPixel(source, destination, mode);
  var pixel = 0;
  for (var shift = 0; shift <= 24; shift += 8) {
    final from = (destination >>> shift) & 255;
    final to = (result >>> shift) & 255;
    pixel |= ((from * (256 - coverage) + to * coverage + 128) >> 8) << shift;
  }
  return pixel;
}

@pragma('vm:prefer-inline')
int _clampRound255(double v) {
  if (v.isNaN || v <= 0.0) return 0;
  if (v >= 255.0) return 255;
  return v.round();
}

@pragma('vm:prefer-inline')
int filterVectorPixel(int pixel, VectorColorFilter? filter) {
  switch (filter) {
    case null:
      return pixel;
    case VectorModeFilter(:final color, :final mode):
      return blendVectorPixel(premultiplyColor(color), pixel, mode);
    case VectorMatrixFilter(:final matrix):
      final a = pixel >>> 24;
      final double r, g, b;
      if (a == 0) {
        if (matrix[4] == 0.0 &&
            matrix[9] == 0.0 &&
            matrix[14] == 0.0 &&
            matrix[19] == 0.0) {
          return 0;
        }
        r = 0.0;
        g = 0.0;
        b = 0.0;
      } else if (a == 255) {
        r = ((pixel >>> 16) & 255).toDouble();
        g = ((pixel >>> 8) & 255).toDouble();
        b = (pixel & 255).toDouble();
      } else {
        final inv = 255.0 / a;
        final rp = ((pixel >>> 16) & 255) * inv;
        final gp = ((pixel >>> 8) & 255) * inv;
        final bp = (pixel & 255) * inv;
        r = rp < 255.0 ? rp : 255.0;
        g = gp < 255.0 ? gp : 255.0;
        b = bp < 255.0 ? bp : 255.0;
      }
      final ad = a.toDouble();
      final outA = _clampRound255(
        r * matrix[15] +
            g * matrix[16] +
            b * matrix[17] +
            ad * matrix[18] +
            matrix[19],
      );
      if (outA == 0) return 0;
      final outR = _clampRound255(
        r * matrix[0] +
            g * matrix[1] +
            b * matrix[2] +
            ad * matrix[3] +
            matrix[4],
      );
      final outG = _clampRound255(
        r * matrix[5] +
            g * matrix[6] +
            b * matrix[7] +
            ad * matrix[8] +
            matrix[9],
      );
      final outB = _clampRound255(
        r * matrix[10] +
            g * matrix[11] +
            b * matrix[12] +
            ad * matrix[13] +
            matrix[14],
      );
      return SwarBlender.premulBgra(outA, outR, outG, outB);
  }
}

int blurRadius(double sigma, int limit) => (sigma * 3).clamp(0, limit).ceil();

// Separable Gaussian convolution in premultiplied color space. Locate the
// nontransparent support first, even when saveBlurLayer had no bounds.
// Only blur layers (source-over with no filter) may skip transparent output.
(int, int, int, int)? blurSurface(
  PixelBufferSurface surface,
  double sigmaX,
  double sigmaY,
  int rootWidth,
  int rootHeight,
  Uint32List Function(int) acquire, {
  bool preferNative = true,
}) {
  final out = Int32List(4);
  if (!blurSurfaceInto(
    surface,
    sigmaX,
    sigmaY,
    rootWidth,
    rootHeight,
    acquire,
    out,
    preferNative: preferNative,
  )) {
    return null;
  }
  return (out[0], out[1], out[2], out[3]);
}

/// Zero-allocation variant of [blurSurface] writing `[x0, y0, x1, y1]` into
/// [outRect]. Returns `true` if non-empty, `false` if all pixels are transparent.
bool blurSurfaceInto(
  PixelBufferSurface surface,
  double sigmaX,
  double sigmaY,
  int rootWidth,
  int rootHeight,
  Uint32List Function(int) acquire,
  Int32List outRect, {
  bool preferNative = true,
  Float64List? weightScratch,
}) {
  final width = surface.width, height = surface.height;
  if (sigmaX == 0 && sigmaY == 0) {
    outRect[0] = 0;
    outRect[1] = 0;
    outRect[2] = width;
    outRect[3] = height;
    return true;
  }
  if (preferNative) {
    final status = nativeBlurSurfaceInto(
      surface.buffer,
      width,
      height,
      surface.rowStride,
      sigmaX,
      sigmaY,
      rootWidth,
      rootHeight,
      outRect,
    );
    if (status >= 0) {
      return status > 0 && outRect[2] > outRect[0];
    }
  }
  final pixels = surface.buffer.typedList;
  var left = width, right = 0, top = height, bottom = 0;
  var alphaOnly = true;
  for (var y = 0; y < height; y++) {
    final row = y * surface.rowStride;
    var x = 0;
    // Check eight pixels per iteration on sparse layers, never including
    // row padding in the support. Finish the first nonempty block exactly.
    while (x <= width - 8) {
      final i = row + x;
      if ((pixels[i] |
              pixels[i + 1] |
              pixels[i + 2] |
              pixels[i + 3] |
              pixels[i + 4] |
              pixels[i + 5] |
              pixels[i + 6] |
              pixels[i + 7]) !=
          0) {
        break;
      }
      x += 8;
    }
    while (x < width && pixels[row + x] == 0) {
      x++;
    }
    if (x == width) continue;
    left = math.min(left, x);
    top = math.min(top, y);
    bottom = y + 1;
    var end = width;
    while (end > right && pixels[row + end - 1] == 0) {
      end--;
    }
    right = end;
    if (alphaOnly) {
      for (var i = row + x; i < row + end; i++) {
        if ((pixels[i] & 0xffffff) != 0) {
          alphaOnly = false;
          break;
        }
      }
    }
  }
  if (right == 0) return false;
  // Keep the same normalization as a full-surface blur at cropped edges.
  final rx = blurRadius(sigmaX, rootWidth), ry = blurRadius(sigmaY, rootHeight);
  final x0 = math.max(0, left - rx), x1 = math.min(width, right + rx);
  final y0 = math.max(0, top - ry), y1 = math.min(height, bottom + ry);
  final scratchWidth = x1 - x0;
  final scratch = acquire(scratchWidth * (bottom - top));
  final sameWeights = sigmaX == sigmaY && rx == ry;
  final maxR = math.max(rx, ry);
  final weights = (weightScratch != null && weightScratch.length > maxR)
      ? weightScratch
      : Float64List(maxR + 1);
  double sumX = 0.0;
  if (sigmaX != 0) {
    sumX = _fillGaussianWeights(weights, rx, sigmaX);
  }
  _blurPassDart(
    pixels,
    scratch,
    surface.rowStride,
    scratchWidth,
    x0,
    x1,
    y0,
    y1,
    left,
    right,
    top,
    bottom,
    rx,
    sigmaX,
    weights,
    sumX,
    alphaOnly,
    true,
  );
  double sumY = sumX;
  if (sigmaY != 0 && (!sameWeights || sigmaX == 0)) {
    sumY = _fillGaussianWeights(weights, ry, sigmaY);
  }
  _blurPassDart(
    scratch,
    pixels,
    surface.rowStride,
    scratchWidth,
    x0,
    x1,
    y0,
    y1,
    left,
    right,
    top,
    bottom,
    ry,
    sigmaY,
    weights,
    sumY,
    alphaOnly,
    false,
  );
  outRect[0] = x0;
  outRect[1] = y0;
  outRect[2] = x1;
  outRect[3] = y1;
  return true;
}

double _fillGaussianWeights(Float64List weights, int radius, double sigma) {
  weights[0] = 1.0;
  var sum = 1.0;
  for (var i = 1; i <= radius; i++) {
    final v = i / sigma;
    final weight = math.exp(-.5 * v * v);
    weights[i] = weight;
    sum += 2 * weight;
  }
  return sum;
}

void _blurPassDart(
  Uint32List source,
  Uint32List target,
  int rowStride,
  int scratchWidth,
  int x0,
  int x1,
  int y0,
  int y1,
  int left,
  int right,
  int top,
  int bottom,
  int radius,
  double sigma,
  Float64List weights,
  double sum,
  bool alphaOnly,
  bool horizontal,
) {
  // A zero sigma is an identity pass. Copy only the active rows between
  // the compact scratch and the (possibly padded) surface.
  if (sigma == 0) {
    for (var y = top; y < bottom; y++) {
      final i = y * rowStride + x0;
      final j = (y - top) * scratchWidth;
      final start = horizontal ? j : i;
      target.setRange(start, start + scratchWidth, source, horizontal ? i : j);
    }
    return;
  }
  final stride = horizontal ? 1 : scratchWidth;
  final endY = horizontal ? bottom : y1;
  final fullStart = horizontal ? left + radius : x0;
  final fullEnd = horizontal ? right - radius : x1;
  for (var y = horizontal ? top : y0; y < endY; y++) {
    final row = y * rowStride;
    final scratchRow = (y - top) * scratchWidth - x0;
    for (var x = x0; x < x1; x++) {
      final i = row + x;
      final j = scratchRow + x;
      final origin = horizontal ? i : j;
      final lo = math.max(-radius, horizontal ? left - x : top - y);
      final hi = math.min(radius, horizontal ? right - x - 1 : bottom - y - 1);
      // Four adjacent alpha samples can share weights when they have
      // identical support. Preserve the scalar order of additions.
      if (alphaOnly && x >= fullStart && x <= fullEnd - 4) {
        var pos = origin + lo * stride;
        var a0 = 0.0, a1 = 0.0, a2 = 0.0, a3 = 0.0;
        for (var offset = lo; offset <= hi; offset++) {
          final w = weights[offset.abs()];
          a0 += (source[pos] >>> 24) * w;
          a1 += (source[pos + 1] >>> 24) * w;
          a2 += (source[pos + 2] >>> 24) * w;
          a3 += (source[pos + 3] >>> 24) * w;
          pos += stride;
        }
        final dst = horizontal ? j : i;
        target[dst] = (a0 / sum).round() << 24;
        target[dst + 1] = (a1 / sum).round() << 24;
        target[dst + 2] = (a2 / sum).round() << 24;
        target[dst + 3] = (a3 / sum).round() << 24;
        x += 3;
        continue;
      }
      var a = 0.0, r = 0.0, g = 0.0, b = 0.0;
      if (alphaOnly) {
        for (var offset = lo; offset <= hi; offset++) {
          a +=
              (source[origin + offset * stride] >>> 24) * weights[offset.abs()];
        }
        target[horizontal ? j : i] = (a / sum).round() << 24;
        continue;
      }
      for (var offset = lo; offset <= hi; offset++) {
        final pixel = source[origin + offset * stride],
            weight = weights[offset.abs()];
        a += (pixel >>> 24) * weight;
        r += ((pixel >>> 16) & 255) * weight;
        g += ((pixel >>> 8) & 255) * weight;
        b += (pixel & 255) * weight;
      }
      target[horizontal ? j : i] =
          ((a / sum).round() << 24) |
          ((r / sum).round() << 16) |
          ((g / sum).round() << 8) |
          (b / sum).round();
    }
  }
}
