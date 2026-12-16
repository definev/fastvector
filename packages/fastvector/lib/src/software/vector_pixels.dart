import 'dart:math' as math;
import 'dart:typed_data';

import '../core/paint.dart';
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
int blendVectorPixel(int source, int destination, BlendMode2D mode) {
  return switch (mode) {
    BlendMode2D.srcOver => SwarBlender.blendSrcOver(source, destination),
    BlendMode2D.srcIn => SwarBlender.scalePremul255(source, destination >>> 24),
    BlendMode2D.dstIn => SwarBlender.scalePremul255(destination, source >>> 24),
    BlendMode2D.dstOut => SwarBlender.scalePremul255(
      destination,
      255 - (source >>> 24),
    ),
    BlendMode2D.modulate => _mulChannels(source, destination),
    BlendMode2D.xor =>
      SwarBlender.scalePremul255(source, 255 - (destination >>> 24)) +
          SwarBlender.scalePremul255(destination, 255 - (source >>> 24)),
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

int filterVectorPixel(int pixel, VectorColorFilter? filter) {
  switch (filter) {
    case null:
      return pixel;
    case VectorModeFilter(:final color, :final mode):
      return blendVectorPixel(premultiplyColor(color), pixel, mode);
    case VectorMatrixFilter(:final matrix):
      final a = pixel >>> 24;
      double straight(int shift) =>
          a == 0 ? 0 : math.min(255.0, ((pixel >>> shift) & 255) * 255.0 / a);
      final r = straight(16), g = straight(8), b = straight(0);
      int row(int i) {
        final v =
            r * matrix[i] +
            g * matrix[i + 1] +
            b * matrix[i + 2] +
            a * matrix[i + 3] +
            matrix[i + 4];
        return v.isNaN ? 0 : v.clamp(0.0, 255.0).round();
      }
      return SwarBlender.premulBgra(row(15), row(0), row(5), row(10));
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
  Uint32List Function(int) acquire,
) {
  final width = surface.width, height = surface.height;
  if (sigmaX == 0 && sigmaY == 0) return (0, 0, width, height);
  final pixels = surface.buffer.typedList;
  var left = width, right = 0, top = height, bottom = 0;
  for (var y = 0; y < height; y++) {
    final row = y * surface.rowStride;
    var x = 0;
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
  }
  if (right == 0) return null;
  // Keep the same normalization as a full-surface blur at cropped edges.
  final rx = blurRadius(sigmaX, rootWidth), ry = blurRadius(sigmaY, rootHeight);
  final x0 = math.max(0, left - rx), x1 = math.min(width, right + rx);
  final y0 = math.max(0, top - ry), y1 = math.min(height, bottom + ry);
  final scratchWidth = x1 - x0;
  final scratch = acquire(scratchWidth * (bottom - top));

  void pass(
    Uint32List source,
    Uint32List target,
    double sigma,
    bool horizontal,
  ) {
    // A zero sigma is an identity pass. Copy only the active rows between
    // the compact scratch and the (possibly padded) surface.
    if (sigma == 0) {
      for (var y = top; y < bottom; y++) {
        final i = y * surface.rowStride + x0;
        final j = (y - top) * scratchWidth;
        final start = horizontal ? j : i;
        target.setRange(
          start,
          start + scratchWidth,
          source,
          horizontal ? i : j,
        );
      }
      return;
    }
    final stride = horizontal ? 1 : scratchWidth;
    final radius = horizontal ? rx : ry;
    final weights = Float64List(radius + 1);
    weights[0] = 1.0;
    var sum = 1.0;
    for (var i = 1; i <= radius; i++) {
      final v = i / sigma;
      final weight = math.exp(-.5 * v * v);
      weights[i] = weight;
      sum += 2 * weight;
    }
    final endY = horizontal ? bottom : y1;
    for (var y = horizontal ? top : y0; y < endY; y++) {
      for (var x = x0; x < x1; x++) {
        final i = y * surface.rowStride + x;
        final j = (y - top) * scratchWidth + x - x0;
        final origin = horizontal ? i : j;
        var a = 0.0, r = 0.0, g = 0.0, b = 0.0;
        final lo = math.max(-radius, horizontal ? left - x : top - y);
        final hi = math.min(
          radius,
          horizontal ? right - x - 1 : bottom - y - 1,
        );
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

  pass(pixels, scratch, sigmaX, true);
  pass(scratch, pixels, sigmaY, false);
  return (x0, y0, x1, y1);
}
