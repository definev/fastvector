import 'dart:math' as math;
import 'dart:typed_data';

import '../core/paint.dart';
import 'swar_blender.dart';

final _gradientSamplers = Expando<SoftwareGradientSampler>();

/// Samples a gradient's immutable stops into premultiplied BGRA8888.
Uint32List buildGradientLut(VectorGradient gradient) =>
    Uint32List.fromList(SoftwareGradientSampler(gradient).lut);

Uint32List _buildGradientLut(VectorGradient gradient) {
  final stops = gradient.stops;
  final lut = Uint32List(1024);
  var left = 0;
  for (var i = 0; i < lut.length; i++) {
    final t = i / (lut.length - 1);
    while (left < stops.length - 1 && stops[left + 1] <= t) {
      left++;
    }
    lut[i] = _interpolate(gradient, left, t);
  }
  return lut;
}

int _interpolate(VectorGradient gradient, int left, double t) {
  final stops = gradient.stops;
  final colors = gradient.colors;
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

  return SwarBlender.premulBgra(
    channel(24),
    channel(16),
    channel(8),
    channel(0),
  );
}

/// Samples in the gradient's local coordinates.
final class SoftwareGradientSampler {
  factory SoftwareGradientSampler(VectorGradient gradient) =>
      _gradientSamplers[gradient] ??= SoftwareGradientSampler._(gradient);

  SoftwareGradientSampler._(this.gradient)
    : _lut = _buildGradientLut(gradient),
      _dx = (gradient.end?.dx ?? gradient.start.dx) - gradient.start.dx,
      _dy = (gradient.end?.dy ?? gradient.start.dy) - gradient.start.dy;

  final VectorGradient gradient;
  final Uint32List _lut;
  // Shared with the backend only. Public buildGradientLut returns a copy.
  Uint32List get lut => _lut;

  late final bool _needsExactStops = _checkStopSpacing();

  bool _checkStopSpacing() {
    // Incremental span evaluation and SIMD square roots can round a sample
    // to an adjacent LUT entry. Allow smooth multi-stop gradients (such as
    // 5-stop SVG ribbons) as long as every stop interval changes by at most
    // one 8-bit channel step per LUT entry, rejecting hard/steep stops.
    final stops = gradient.stops;
    final colors = gradient.colors;
    for (var i = 1; i < stops.length; i++) {
      final span = stops[i] - stops[i - 1];
      final a = colors[i - 1].argb;
      final b = colors[i].argb;
      final maxDelta = math.max(
        math.max(
          ((a >>> 24) - (b >>> 24)).abs(),
          (((a >>> 16) & 255) - ((b >>> 16) & 255)).abs(),
        ),
        math.max(
          (((a >>> 8) & 255) - ((b >>> 8) & 255)).abs(),
          ((a & 255) - (b & 255)).abs(),
        ),
      );
      if (span <= 0.0) {
        if (maxDelta > 0) return true;
      } else if (maxDelta > span * 1023.0) {
        return true;
      }
    }
    return false;
  }

  late final bool supportsSpans = _computeSupportsSpans();

  bool _computeSupportsSpans() {
    if (gradient.tileMode != TileMode2D.clamp ||
        gradient.focal != null ||
        gradient.focalRadius > 0.0) {
      return false;
    }
    if (_needsExactStops) return false;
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

  /// Whether this focal radial gradient can run on the fast focal span kernel
  /// (clamp tile mode, zero focalRadius, smooth stops, focal point strictly
  /// inside the circle).
  late final bool supportsFocalSpans = _computeSupportsFocalSpans();

  bool _computeSupportsFocalSpans() {
    if (gradient.tileMode != TileMode2D.clamp ||
        gradient.focal == null ||
        gradient.focalRadius > 0.0 ||
        _needsExactStops) {
      return false;
    }
    final radius = gradient.radius;
    if (radius == null || !(radius >= .001) || !(radius * radius).isFinite) {
      return false;
    }
    final focus = gradient.focal!;
    final fx = (focus.dx - gradient.start.dx) / radius;
    final fy = (focus.dy - gradient.start.dy) / radius;
    return 1.0 - fx * fx - fy * fy > 1e-12;
  }

  /// Whether every stop color in [gradient] has alpha 255.
  late final bool isOpaque = _computeIsOpaque();

  bool _computeIsOpaque() {
    final colors = gradient.colors;
    for (var i = 0; i < colors.length; i++) {
      if ((colors[i].argb >>> 24) != 255) return false;
    }
    return true;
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
      final r0 = gradient.focalRadius;
      if (r0 > 0.0) {
        // Two-circle radial gradient (SVG 2 `fr`, Skia conical gradient).
        final fx = focus?.dx ?? start.dx;
        final fy = focus?.dy ?? start.dy;
        final cdx = start.dx - fx;
        final cdy = start.dy - fy;
        final dr = radius - r0;
        final px = x - fx;
        final py = y - fy;
        final a = cdx * cdx + cdy * cdy - dr * dr;
        final b = px * cdx + py * cdy + r0 * dr;
        final c = px * px + py * py - r0 * r0;
        if (a.abs() < 1e-12) {
          if (b.abs() < 1e-12) return 0;
          t = c / (2.0 * b);
          if (r0 + t * dr < 0.0) return 0;
        } else {
          final disc = b * b - a * c;
          if (!(disc >= 0.0)) return 0;
          final root = math.sqrt(disc);
          // Candidate roots: choose the largest t with non-negative radius.
          final t1 = (b + root) / a;
          final t2 = (b - root) / a;
          final hi = t1 > t2 ? t1 : t2;
          final lo = t1 > t2 ? t2 : t1;
          if (r0 + hi * dr >= 0.0) {
            t = hi;
          } else if (r0 + lo * dr >= 0.0) {
            t = lo;
          } else {
            return 0;
          }
        }
      } else if (focus == null ||
          focus.dx == start.dx && focus.dy == start.dy) {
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
    if (normalized < 0) return 0;
    if (!_needsExactStops) return _lut[(normalized * 1023).round()];
    // Upper bound makes the final stop at a discontinuity win on equality.
    final stops = gradient.stops;
    var lo = 0, hi = stops.length;
    while (lo < hi) {
      final mid = (lo + hi) >>> 1;
      if (stops[mid] <= normalized) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return _interpolate(gradient, math.max(0, lo - 1), normalized);
  }
}
