part of '../renderer/raster_core.dart';

/// Local-space round corners. Both targets consume the same six-float
/// vertices (position, relative incoming tangent, relative outgoing tangent).
final class _RoundedGeometry extends _Geometry {
  _RoundedGeometry(this.input, this.radius);
  final _Geometry input;
  final Track radius;

  @override
  bool get isStatic => input.isStatic && radius.isStatic;

  // The new handles stay within the original vertex/control hull.
  @override
  Rect2D computeBounds(double frame) => input.computeBounds(frame);

  @override
  bool computeBoundsInto(double frame, Float64List out4) =>
      input.computeBoundsInto(frame, out4);

  Float32List? _raw, _rounded;
  Float32List? _sample;
  VectorPath? _ownPath;
  double _frame = double.nan;
  bool _closed = true, _reverse = false;

  Float32List _vertices(double frame) {
    if (_sample != null && (isStatic || _frame == frame)) return _sample!;
    _frame = frame;
    final shape = input;
    final Float32List source;
    if (shape is _BezierGeometry) {
      source = shape.track.at(frame);
      _closed = shape.closed;
      _reverse = shape.reverse;
    } else if (shape is _Primitive) {
      final center = shape.position.at(frame), size = shape.size.at(frame);
      final x = center[0], y = center[1], w = size[0] / 2, h = size[1] / 2;
      source = _raw ??= Float32List(24);
      source[0] = source[6] = x + w;
      source[12] = source[18] = x - w;
      source[1] = source[19] = y - h;
      source[7] = source[13] = y + h;
      _reverse = shape.reverse;
    } else {
      source = _starVertices(shape as _PolyStarGeometry, frame);
    }
    final r = radius.scalar(frame);
    if (r <= 0 || source.length < 12) {
      // Track.at lends its buffer only until the next sample. A bounds query
      // can evaluate another frame without going through _vertices.
      if (shape is _BezierGeometry && !shape.track.isStatic) {
        _sample = null;
        return source;
      }
      return _sample = source;
    }
    if (_rounded == null || _rounded!.length < source.length * 2) {
      _rounded = Float32List(source.length * 2);
    }
    final out = _rounded!;
    var n = 0;
    for (var i = 0; i < source.length; i += 6) {
      final first = i == 0, last = i + 6 == source.length;
      if ((!_closed && (first || last)) ||
          source[i + 2] != 0 ||
          source[i + 3] != 0 ||
          source[i + 4] != 0 ||
          source[i + 5] != 0) {
        out.setRange(n, n + 6, source, i);
        n += 6;
        continue;
      }
      final x = source[i], y = source[i + 1];
      for (var side = 0; side < 2; side++) {
        final j = side == 0
            ? (first ? source.length - 6 : i - 6)
            : (last ? 0 : i + 6);
        final dx = source[j] - x, dy = source[j + 1] - y;
        final length = math.sqrt(dx * dx + dy * dy);
        final fraction = length == 0 ? 0.0 : math.min(0.5, r / length);
        final ox = dx * fraction, oy = dy * fraction;
        out[n] = x + ox;
        out[n + 1] = y + oy;
        out[n + 2] = out[n + 3] = out[n + 4] = out[n + 5] = 0;
        final tangent = n + (side == 0 ? 4 : 2);
        out[tangent] = -ox * 0.5519;
        out[tangent + 1] = -oy * 0.5519;
        n += 6;
      }
    }
    return _sample = n == out.length ? out : Float32List.sublistView(out, 0, n);
  }

  Float32List _starVertices(_PolyStarGeometry star, double frame) {
    final count = star.points.scalar(frame).clamp(1.0, 1024.0);
    final vertices = star.isStar ? count.ceil() * 2 : count.floor();
    if (_raw == null || _raw!.length < (vertices + 1) * 6) {
      _raw = Float32List((vertices + 1) * 6);
    }
    final out = _raw!;
    var n = 0;
    void vertex(double x, double y) {
      out[n] = x;
      out[n + 1] = y;
      out[n + 2] = out[n + 3] = out[n + 4] = out[n + 5] = 0;
      n += 6;
    }

    star._generatePolyStar(frame, vertex, vertex, (
      x1,
      y1,
      x2,
      y2,
      x,
      y,
      px,
      py,
    ) {
      out[n - 2] = x1 - px;
      out[n - 1] = y1 - py;
      vertex(x, y);
      out[n - 4] = x2 - x;
      out[n - 3] = y2 - y;
    }, () {});
    // The generator explicitly emits the closing segment.
    n -= 6;
    out[2] = out[n + 2];
    out[3] = out[n + 3];
    return Float32List.sublistView(out, 0, n);
  }

  bool _alreadyRounded(double frame) =>
      input is _Primitive && (input as _Primitive).radius.scalar(frame) > 0;

  @override
  VectorPath buildVectorPath(double frame, VectorPathFactory paths) {
    if (_alreadyRounded(frame)) return input.vectorPath(frame, paths);
    final points = _vertices(frame);
    return _contour(
      points,
      _closed,
      reverse: _reverse,
      target: _ownPath ??= paths.create(),
    );
  }

  void flatten(double frame, double flatnessSq, PolyPath out) {
    if (_alreadyRounded(frame)) {
      _flattenLeaf(input, frame, flatnessSq, out);
      return;
    }
    final points = _vertices(frame);
    flattenBezierContour(
      points,
      points.length ~/ 6,
      _closed,
      _closed,
      _reverse,
      flatnessSq,
      out,
      useNativeBezier: _useNativeBezier,
    );
  }
}
