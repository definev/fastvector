import 'dart:math' as math;
import 'dart:typed_data';

import '../core/paint.dart';
import 'swar_blender.dart';

final _gradientLuts = Expando<Uint32List>();

/// Samples a gradient's immutable stops into premultiplied BGRA8888.
Uint32List buildGradientLut(VectorGradient gradient) =>
    Uint32List.fromList(_gradientLut(gradient));

Uint32List _gradientLut(VectorGradient gradient) =>
    _gradientLuts[gradient] ??= _buildGradientLut(gradient);

Uint32List _buildGradientLut(VectorGradient gradient) {
  final stops = gradient.stops;
  final colors = gradient.colors;
  final lut = Uint32List(1024);
  var left = 0;
  for (var i = 0; i < lut.length; i++) {
    final t = i / (lut.length - 1);
    while (left < stops.length - 1 && stops[left + 1] <= t) {
      left++;
    }
    final right = math.min(left + 1, stops.length - 1);
    final a = colors[left].argb;
    final b = colors[right].argb;
    final fraction = right == left || stops[right] == stops[left]
        ? 0.0
        : ((t - stops[left]) / (stops[right] - stops[left])).clamp(0.0, 1.0);
    int channel(int shift) {
      final from = (a >>> shift) & 255;
      final to = (b >>> shift) & 255;
      return (from + (to - from) * fraction).round();
    }

    lut[i] = SwarBlender.premulBgra(
      channel(24),
      channel(16),
      channel(8),
      channel(0),
    );
  }
  return lut;
}

/// Samples in the gradient's local coordinates.
final class SoftwareGradientSampler {
  SoftwareGradientSampler(this.gradient)
    : _lut = _gradientLut(gradient),
      _dx = (gradient.end?.dx ?? gradient.start.dx) - gradient.start.dx,
      _dy = (gradient.end?.dy ?? gradient.start.dy) - gradient.start.dy;

  final VectorGradient gradient;
  final Uint32List _lut;
  // Shared with the backend only. Public buildGradientLut returns a copy.
  Uint32List get lut => _lut;

  bool get supportsSpans {
    if (gradient.tileMode != TileMode2D.clamp || gradient.focal != null) {
      return false;
    }
    // Incremental span evaluation and SIMD square roots can round a sample
    // to an adjacent LUT entry. Require at least 255 LUT intervals per
    // transition so a straight 8-bit channel changes by at most one step.
    final stops = gradient.stops;
    for (var i = 1; i < stops.length; i++) {
      if (stops[i] - stops[i - 1] < 255 / 1023) return false;
    }
    final radius = gradient.radius;
    if (radius == null) {
      final lengthSq = _dx * _dx + _dy * _dy;
      return lengthSq > 1e-12 && lengthSq.isFinite;
    }
    // Avoid kernel radius clamping or loss of precision in the endpoint.
    final x = gradient.start.dx;
    return radius >= .001 &&
        (radius * radius).isFinite &&
        ((x + radius) - x - radius).abs() <= radius * 1e-12;
  }

  final double _dx, _dy;

  @pragma('vm:prefer-inline')
  int sample(double x, double y) {
    final start = gradient.start;
    double t;
    final radius = gradient.radius;
    if (radius == null) {
      final lengthSquared = _dx * _dx + _dy * _dy;
      t = lengthSquared == 0 || !lengthSquared.isFinite
          ? 0
          : ((x - start.dx) * _dx + (y - start.dy) * _dy) / lengthSquared;
    } else {
      final focus = gradient.focal;
      if (focus == null || focus.dx == start.dx && focus.dy == start.dy) {
        final u = x - start.dx, v = y - start.dy;
        t = math.sqrt(u * u + v * v) / radius;
      } else {
        final fx = (focus.dx - start.dx) / radius;
        final fy = (focus.dy - start.dy) / radius;
        final u = (x - focus.dx) / radius, v = (y - focus.dy) / radius;
        final dot = u * fx + v * fy;
        final k = 1 - fx * fx - fy * fy;
        final distance = u * u + v * v;
        final disc = dot * dot + k * distance;
        if (!(disc >= 0.0)) return 0;
        if (k > 1e-12) {
          final root = math.sqrt(disc);
          t = distance == 0
              ? 0.0
              : (dot >= 0 ? (dot + root) / k : distance / (root - dot));
        } else if (k < -1e-12) {
          if (distance == 0) {
            t = 0.0;
          } else if (dot >= 0) {
            return 0;
          } else {
            // Larger (front-most) positive root of (-k)*t^2 + 2*dot*t + dist = 0.
            t = (dot - math.sqrt(disc)) / k;
          }
        } else {
          if (distance == 0) {
            t = 0.0;
          } else if (dot < 0) {
            t = -distance / (2.0 * dot);
          } else {
            return 0;
          }
        }
      }
    }
    if (t.isNaN) return 0;
    final normalized = switch (gradient.tileMode) {
      TileMode2D.clamp => t.clamp(0.0, 1.0),
      TileMode2D.repeat => t.isFinite ? t % 1.0 : 1.0,
      TileMode2D.mirror => t.isFinite ? 1.0 - ((t % 2.0) - 1.0).abs() : 1.0,
      TileMode2D.decal => t >= 0 && t <= 1 ? t : -1.0,
    };
    return normalized < 0 ? 0 : _lut[(normalized * 1023).round()];
  }
}
