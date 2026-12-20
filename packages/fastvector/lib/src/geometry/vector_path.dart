import 'dart:math' as math;
import 'dart:typed_data';

import '../backend/vector_canvas.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import 'path_geometry.dart';
import 'polygon_boolean.dart';
import 'raster_geometry.dart';

/// Packed verb tags for [DartVectorPath].
abstract final class PathVerb {
  static const int moveTo = 0;
  static const int lineTo = 1;
  static const int quadTo = 2;
  static const int cubicTo = 3;
  static const int close = 4;
}

/// Creates backend-independent paths. Curves are retained in packed typed-data
/// arrays until a backend consumes them. Boolean operations and metrics use
/// flattened contours.
final class DartVectorPathFactory implements VectorPathFactory {
  const DartVectorPathFactory();

  @override
  DartVectorPath create() => DartVectorPath();

  @override
  DartVectorPath combine(PathOp2D op, VectorPath a, VectorPath b) {
    final lhs = _asDartPath(a);
    final rhs = _asDartPath(b);
    final result = PolyPath();
    final ok = PolygonBoolean.combine(
      op,
      lhs.flatten(),
      rhs.flatten(),
      result,
      PolygonBooleanScratch(),
      lhsFillRule: lhs.fillType,
      rhsFillRule: rhs.fillType,
    );
    if (!ok) throw StateError('Vector path operation exceeds geometry limits');
    return DartVectorPath()..appendPolyPath(result);
  }
}

DartVectorPath _asDartPath(VectorPath path) {
  if (path is DartVectorPath) return path;
  throw ArgumentError.value(path, 'path', 'Expected a DartVectorPath');
}

/// A compact, closure-free vector path backed by packed SoA typed arrays
/// ([Uint8List] verbs + [Float64List] coordinates).
///
/// Curves can be replayed onto any [VectorPath] backend, queried analytically
/// for tight bounding boxes ([getBounds]), hit-tested ([contains]), or
/// flattened to a [PolyPath].
final class DartVectorPath implements VectorPath {
  DartVectorPath({int initialVerbs = 16, int initialCoords = 32})
    : _verbs = Uint8List(math.max(1, initialVerbs)),
      _coords = Float64List(math.max(2, initialCoords));

  Uint8List _verbs;
  Float64List _coords;
  int _verbCount = 0;
  int _coordCount = 0;
  int _revision = 0;
  double _curX = 0, _curY = 0;
  double _startX = 0, _startY = 0;
  bool _hasCurrent = false;

  FillRule2D _fillType = FillRule2D.nonZero;

  // Revision-guarded cached local-space flattened polyline for CPU software
  // rendering. Lazily populated only when SoftwareVectorCanvas renders this
  // path, eliminating repeated recursive de Casteljau subdivision on static
  // geometries across frames.
  PolyPath? _cachedFlat;
  int _cachedFlatRevision = -1;
  double _cachedFlatTolerance = double.infinity;

  @override
  FillRule2D get fillType => _fillType;

  @override
  set fillType(FillRule2D value) {
    if (value == _fillType) return;
    _fillType = value;
    _revision++;
  }

  /// Monotonically increases whenever geometry or [fillType] changes.
  int get revision => _revision;

  int get verbCount => _verbCount;
  int get coordCount => _coordCount;
  bool get isEmpty => _verbCount == 0;

  /// A contour with only one straight segment has zero fill area.
  /// Some native canvases rasterize such fills as antialiased hairlines.
  /// A single curved segment can enclose area with its implicit closing edge.
  bool get canEncloseArea {
    var line = false;
    for (var i = 0; i < _verbCount; i++) {
      switch (_verbs[i]) {
        case PathVerb.moveTo || PathVerb.close:
          line = false;
        case PathVerb.lineTo:
          if (line) return true;
          line = true;
        default:
          return true;
      }
    }
    return false;
  }

  /// Read-only view of the active verb tags ([PathVerb]).
  Uint8List get verbsView => Uint8List.sublistView(_verbs, 0, _verbCount);

  /// Read-only view of the active coordinate stream.
  Float64List get coordsView =>
      Float64List.sublistView(_coords, 0, _coordCount);

  @override
  void reset() {
    _verbCount = 0;
    _coordCount = 0;
    _curX = _curY = _startX = _startY = 0;
    _hasCurrent = false;
    _fillType = FillRule2D.nonZero;
    _revision++;
  }

  void _ensureVerbs(int extra) {
    final needed = _verbCount + extra;
    if (needed <= _verbs.length) return;
    var next = _verbs.length;
    while (next < needed) {
      next *= 2;
    }
    final grown = Uint8List(next)..setRange(0, _verbCount, _verbs);
    _verbs = grown;
  }

  void _ensureCoords(int extra) {
    final needed = _coordCount + extra;
    if (needed <= _coords.length) return;
    var next = _coords.length;
    while (next < needed) {
      next *= 2;
    }
    final grown = Float64List(next)..setRange(0, _coordCount, _coords);
    _coords = grown;
  }

  /// Appends this geometry without changing [target]'s fill rule.
  void appendTo(VectorPath target, {Affine2D transform = Affine2D.identity}) {
    final isIdentity =
        identical(transform, Affine2D.identity) ||
        (transform.a == 1 &&
            transform.b == 0 &&
            transform.c == 0 &&
            transform.d == 1 &&
            transform.tx == 0 &&
            transform.ty == 0);
    final verbs = _verbs;
    final coords = _coords;
    var ci = 0;
    if (isIdentity) {
      for (var vi = 0; vi < _verbCount; vi++) {
        switch (verbs[vi]) {
          case PathVerb.moveTo:
            target.moveTo(coords[ci], coords[ci + 1]);
            ci += 2;
          case PathVerb.lineTo:
            target.lineTo(coords[ci], coords[ci + 1]);
            ci += 2;
          case PathVerb.quadTo:
            target.quadraticTo(
              coords[ci],
              coords[ci + 1],
              coords[ci + 2],
              coords[ci + 3],
            );
            ci += 4;
          case PathVerb.cubicTo:
            target.cubicTo(
              coords[ci],
              coords[ci + 1],
              coords[ci + 2],
              coords[ci + 3],
              coords[ci + 4],
              coords[ci + 5],
            );
            ci += 6;
          case PathVerb.close:
            target.close();
        }
      }
      return;
    }
    final a = transform.a, b = transform.b;
    final c = transform.c, d = transform.d;
    final tx = transform.tx, ty = transform.ty;
    for (var vi = 0; vi < _verbCount; vi++) {
      switch (verbs[vi]) {
        case PathVerb.moveTo:
          final x = coords[ci], y = coords[ci + 1];
          target.moveTo(a * x + c * y + tx, b * x + d * y + ty);
          ci += 2;
        case PathVerb.lineTo:
          final x = coords[ci], y = coords[ci + 1];
          target.lineTo(a * x + c * y + tx, b * x + d * y + ty);
          ci += 2;
        case PathVerb.quadTo:
          final x1 = coords[ci], y1 = coords[ci + 1];
          final x2 = coords[ci + 2], y2 = coords[ci + 3];
          target.quadraticTo(
            a * x1 + c * y1 + tx,
            b * x1 + d * y1 + ty,
            a * x2 + c * y2 + tx,
            b * x2 + d * y2 + ty,
          );
          ci += 4;
        case PathVerb.cubicTo:
          final x1 = coords[ci], y1 = coords[ci + 1];
          final x2 = coords[ci + 2], y2 = coords[ci + 3];
          final x3 = coords[ci + 4], y3 = coords[ci + 5];
          target.cubicTo(
            a * x1 + c * y1 + tx,
            b * x1 + d * y1 + ty,
            a * x2 + c * y2 + tx,
            b * x2 + d * y2 + ty,
            a * x3 + c * y3 + tx,
            b * x3 + d * y3 + ty,
          );
          ci += 6;
        case PathVerb.close:
          target.close();
      }
    }
  }

  /// Flattens in the destination coordinate system.
  PolyPath flatten({
    Affine2D transform = Affine2D.identity,
    double tolerance = .15,
  }) => PolylineSink().flatten(this, transform, tolerance: tolerance);

  /// Returns a cached local-space flattened [PolyPath] with error <= [tolerance].
  /// Automatically invalidated whenever this path is mutated ([revision]).
  PolyPath flattenCached({double tolerance = .25}) {
    final cached = _cachedFlat;
    if (cached != null &&
        _cachedFlatRevision == _revision &&
        _cachedFlatTolerance <= tolerance) {
      return cached;
    }
    // This buffer lives as long as the path. Start with one vertex per
    // coordinate pair, rounded to a power of two so doubling never retains
    // more than the default growth sequence, even on heavily curved paths.
    final pairs = _coordCount ~/ 2;
    final vertices = pairs >= PolyPath.defaultVertices
        ? PolyPath.defaultVertices
        : 1 << math.max(0, pairs - 1).bitLength;
    final flat = PolylineSink(
      initialVertices: vertices,
      initialContours: 1,
    ).flatten(this, Affine2D.identity, tolerance: tolerance);
    _cachedFlat = flat;
    _cachedFlatRevision = _revision;
    _cachedFlatTolerance = tolerance;
    return flat;
  }

  void appendPolyPath(PolyPath path) {
    for (var contour = 0; contour < path.contourCount; contour++) {
      final start = path.contourStart[contour];
      final end = path.contourEnd[contour];
      if (start == end) continue;
      moveTo(path.vx[start], path.vy[start]);
      for (var i = start + 1; i < end; i++) {
        lineTo(path.vx[i], path.vy[i]);
      }
      if (path.contourClosed[contour] != 0) close();
    }
  }

  @override
  void moveTo(double x, double y) {
    _ensureVerbs(1);
    _ensureCoords(2);
    _verbs[_verbCount++] = PathVerb.moveTo;
    _coords[_coordCount++] = x;
    _coords[_coordCount++] = y;
    _curX = _startX = x;
    _curY = _startY = y;
    _hasCurrent = true;
    _revision++;
  }

  @override
  void lineTo(double x, double y) {
    _ensureVerbs(1);
    _ensureCoords(2);
    _verbs[_verbCount++] = PathVerb.lineTo;
    _coords[_coordCount++] = x;
    _coords[_coordCount++] = y;
    if (!_hasCurrent) {
      _startX = _curX = 0;
      _startY = _curY = 0;
      _hasCurrent = true;
    }
    _curX = x;
    _curY = y;
    _revision++;
  }

  @override
  void quadraticTo(double x1, double y1, double x2, double y2) {
    _ensureVerbs(1);
    _ensureCoords(4);
    _verbs[_verbCount++] = PathVerb.quadTo;
    _coords[_coordCount++] = x1;
    _coords[_coordCount++] = y1;
    _coords[_coordCount++] = x2;
    _coords[_coordCount++] = y2;
    if (!_hasCurrent) {
      _startX = _curX = 0;
      _startY = _curY = 0;
      _hasCurrent = true;
    }
    _curX = x2;
    _curY = y2;
    _revision++;
  }

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    _ensureVerbs(1);
    _ensureCoords(6);
    _verbs[_verbCount++] = PathVerb.cubicTo;
    _coords[_coordCount++] = x1;
    _coords[_coordCount++] = y1;
    _coords[_coordCount++] = x2;
    _coords[_coordCount++] = y2;
    _coords[_coordCount++] = x3;
    _coords[_coordCount++] = y3;
    if (!_hasCurrent) {
      _startX = _curX = 0;
      _startY = _curY = 0;
      _hasCurrent = true;
    }
    _curX = x3;
    _curY = y3;
    _revision++;
  }

  @override
  void close() {
    _ensureVerbs(1);
    _verbs[_verbCount++] = PathVerb.close;
    if (_hasCurrent) {
      _curX = _startX;
      _curY = _startY;
    }
    _revision++;
  }

  @override
  void addRect(Rect2D rect) {
    moveTo(rect.left, rect.top);
    lineTo(rect.right, rect.top);
    lineTo(rect.right, rect.bottom);
    lineTo(rect.left, rect.bottom);
    close();
  }

  @override
  void arcTo(Rect2D rect, double start, double sweep, bool forceMoveTo) =>
      _emitArcTo(this, rect, start, sweep, forceMoveTo, !_hasCurrent);

  @override
  void arcToSvg(
    double rx,
    double ry,
    double xAxisRotationDegrees,
    bool largeArc,
    bool sweep,
    double x,
    double y,
  ) {
    if (!_hasCurrent) {
      moveTo(x, y);
      return;
    }
    emitSvgArcTo(
      this,
      _curX,
      _curY,
      rx,
      ry,
      xAxisRotationDegrees,
      largeArc,
      sweep,
      x,
      y,
    );
  }

  @override
  void addPath(VectorPath path, Offset2D offset, {Affine2D? transform}) {
    final source = _asDartPath(path);
    if (source._verbCount == 0) return;
    final local = (transform ?? Affine2D.identity).translateAfter(offset);
    if (identical(source, this)) {
      // Snapshot self before mutating.
      final snap =
          DartVectorPath(initialVerbs: _verbCount, initialCoords: _coordCount)
            .._verbs.setRange(0, _verbCount, _verbs)
            .._coords.setRange(0, _coordCount, _coords)
            .._verbCount = _verbCount
            .._coordCount = _coordCount;
      snap.appendTo(this, transform: local);
      return;
    }
    source.appendTo(this, transform: local);
  }

  /// Analytic tight bounding box including exact quadratic and cubic extrema.
  @override
  Rect2D getBounds() {
    if (_verbCount == 0) return Rect2D.zero;
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;

    void include(double x, double y) {
      if (!x.isFinite || !y.isFinite) return;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }

    void includeQuadExtrema(
      double x0,
      double y0,
      double x1,
      double y1,
      double x2,
      double y2,
    ) {
      final dx = (x0 - x1) + (x2 - x1);
      if (dx != 0) {
        final t = (x0 - x1) / dx;
        if (t > 0.0 && t < 1.0) {
          final mt = 1.0 - t;
          final x = mt * mt * x0 + 2.0 * mt * t * x1 + t * t * x2;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
        }
      }
      final dy = (y0 - y1) + (y2 - y1);
      if (dy != 0) {
        final t = (y0 - y1) / dy;
        if (t > 0.0 && t < 1.0) {
          final mt = 1.0 - t;
          final y = mt * mt * y0 + 2.0 * mt * t * y1 + t * t * y2;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }

    void includeCubicAxisExtrema(
      double p0,
      double p1,
      double p2,
      double p3,
      bool isX,
    ) {
      // Scale the derivative's control values before solving for its
      // roots. An absolute epsilon loses extrema when units are small.
      final d0 = p1 - p0, d1 = p2 - p1, d2 = p3 - p2;
      final scale = math.max(d0.abs(), math.max(d1.abs(), d2.abs()));
      if (scale == 0) return;
      final c = d0 / scale;
      final b = 2 * (d1 / scale - c);
      final a = c - 2 * (d1 / scale) + d2 / scale;

      void evalT(double t) {
        if (t <= 0.0 || t >= 1.0) return;
        final mt = 1.0 - t;
        final v =
            mt * mt * mt * p0 +
            3.0 * mt * mt * t * p1 +
            3.0 * mt * t * t * p2 +
            t * t * t * p3;
        if (!v.isFinite) return;
        if (isX) {
          if (v < minX) minX = v;
          if (v > maxX) maxX = v;
        } else {
          if (v < minY) minY = v;
          if (v > maxY) maxY = v;
        }
      }

      if (a == 0) {
        if (b != 0) evalT(-c / b);
        return;
      }
      final disc = b * b - 4.0 * a * c;
      if (disc < 0.0) return;
      final root = math.sqrt(disc);
      // Use the product of roots for the cancellation-prone root.
      final q = -0.5 * (b < 0 ? b - root : b + root);
      evalT(q / a);
      if (q != 0) evalT(c / q);
    }

    final verbs = _verbs;
    final coords = _coords;
    var ci = 0;
    var cx = 0.0, cy = 0.0;
    var sx = 0.0, sy = 0.0;
    var hasCur = false;

    for (var vi = 0; vi < _verbCount; vi++) {
      switch (verbs[vi]) {
        case PathVerb.moveTo:
          cx = sx = coords[ci];
          cy = sy = coords[ci + 1];
          ci += 2;
          hasCur = true;
          include(cx, cy);
        case PathVerb.lineTo:
          if (!hasCur) {
            include(0, 0);
            hasCur = true;
          }
          cx = coords[ci];
          cy = coords[ci + 1];
          ci += 2;
          include(cx, cy);
        case PathVerb.quadTo:
          if (!hasCur) {
            include(0, 0);
            hasCur = true;
          }
          final x1 = coords[ci], y1 = coords[ci + 1];
          final x2 = coords[ci + 2], y2 = coords[ci + 3];
          ci += 4;
          include(x2, y2);
          includeQuadExtrema(cx, cy, x1, y1, x2, y2);
          cx = x2;
          cy = y2;
        case PathVerb.cubicTo:
          if (!hasCur) {
            include(0, 0);
            hasCur = true;
          }
          final x1 = coords[ci], y1 = coords[ci + 1];
          final x2 = coords[ci + 2], y2 = coords[ci + 3];
          final x3 = coords[ci + 4], y3 = coords[ci + 5];
          ci += 6;
          include(x3, y3);
          includeCubicAxisExtrema(cx, x1, x2, x3, true);
          includeCubicAxisExtrema(cy, y1, y2, y3, false);
          cx = x3;
          cy = y3;
        case PathVerb.close:
          if (hasCur) {
            cx = sx;
            cy = sy;
          }
      }
    }
    if (!minX.isFinite || !minY.isFinite) return Rect2D.zero;
    return Rect2D.fromLTRB(minX, minY, maxX, maxY);
  }

  /// Point-in-path test respecting [fillType] (`nonZero` or `evenOdd`).
  @override
  bool contains(Offset2D point, {double tolerance = .05, FillRule2D? rule}) {
    if (_verbCount == 0 || !point.dx.isFinite || !point.dy.isFinite) {
      return false;
    }
    final bounds = getBounds();
    if (point.dx < bounds.left ||
        point.dx > bounds.right ||
        point.dy < bounds.top ||
        point.dy > bounds.bottom) {
      return false;
    }
    // Recenter in double precision before converting vertices to Float32.
    final poly = flatten(
      transform: Affine2D(1, 0, 0, 1, -point.dx, -point.dy),
      tolerance: tolerance,
    );
    var winding = 0;
    for (var k = 0; k < poly.contourCount; k++) {
      final start = poly.contourStart[k];
      final end = poly.contourEnd[k];
      if (end - start < 2) continue;
      // SVG / Canvas fill implicitly closes open contours for hit testing.
      var x0 = poly.vx[end - 1];
      var y0 = poly.vy[end - 1];
      for (var i = start; i < end; i++) {
        final x1 = poly.vx[i];
        final y1 = poly.vy[i];
        if (y0 <= 0) {
          if (y1 > 0) {
            final cross = x0 * y1 - x1 * y0;
            if (cross > 0) winding++;
          }
        } else {
          if (y1 <= 0) {
            final cross = x0 * y1 - x1 * y0;
            if (cross < 0) winding--;
          }
        }
        x0 = x1;
        y0 = y1;
      }
    }
    return (rule ?? _fillType) == FillRule2D.evenOdd
        ? (winding & 1) != 0
        : winding != 0;
  }

  @override
  Iterable<VectorPathMetric> computeMetrics() sync* {
    final poly = flatten(tolerance: .05);
    for (var contour = 0; contour < poly.contourCount; contour++) {
      final start = poly.contourStart[contour], end = poly.contourEnd[contour];
      if (end - start < 2) continue;
      final closed = poly.contourClosed[contour] != 0;
      final points = PolyPath(initialVertices: end - start, initialContours: 1)
        ..beginContour(closed);
      var length = 0.0;
      var prev = closed ? end - 1 : start;
      for (var i = start; i < end; i++) {
        final dx = poly.vx[i] - poly.vx[prev], dy = poly.vy[i] - poly.vy[prev];
        length += math.sqrt(dx * dx + dy * dy);
        points.addVertex(poly.vx[i], poly.vy[i]);
        prev = i;
      }
      points.endContour();
      if (length > 0) yield _PolylineMetric(points, length, closed);
    }
  }
}

final class _PolylineMetric implements VectorPathMetric {
  _PolylineMetric(this.points, this.length, this.isClosed);

  final PolyPath points;
  @override
  final double length;
  @override
  final bool isClosed;

  Float64List? _cumLengths;

  Float64List _cumulative() {
    final cached = _cumLengths;
    if (cached != null) return cached;
    final n = points.vertexCount;
    final segCount = isClosed ? n : n - 1;
    final cum = Float64List(segCount + 1);
    for (var s = 0; s < segCount; s++) {
      final i1 = (s + 1) % n;
      final dx = points.vx[i1] - points.vx[s];
      final dy = points.vy[i1] - points.vy[s];
      cum[s + 1] = cum[s] + math.sqrt(dx * dx + dy * dy);
    }
    return _cumLengths = cum;
  }

  @override
  VectorPath extractPath(double start, double end) {
    final part = PolyPath();
    extractTrimPoly(
      points,
      start.clamp(0, length),
      end.clamp(0, length),
      part,
      Float64Scratch(),
    );
    return DartVectorPath()..appendPolyPath(part);
  }

  @override
  VectorPathTangent? getTangentForOffset(double distance) {
    if (!distance.isFinite || points.vertexCount < 2) return null;
    final cum = _cumulative();
    final segCount = cum.length - 1;
    if (segCount <= 0) return null;
    final total = cum[segCount];
    if (total <= 0) return null;
    final d = distance.clamp(0.0, total);
    var lo = 0, hi = segCount - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (cum[mid + 1] < d) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final n = points.vertexCount;
    final i0 = lo;
    final i1 = (lo + 1) % n;
    final segLen = cum[lo + 1] - cum[lo];
    final x0 = points.vx[i0], y0 = points.vy[i0];
    final x1 = points.vx[i1], y1 = points.vy[i1];
    final dx = x1 - x0, dy = y1 - y0;
    final t = segLen <= 1e-12 ? 0.0 : ((d - cum[lo]) / segLen).clamp(0.0, 1.0);
    final px = x0 + dx * t;
    final py = y0 + dy * t;
    final invLen = segLen > 1e-12 ? 1.0 / segLen : 0.0;
    return VectorPathTangent(
      Offset2D(px, py),
      Offset2D(dx * invLen, dy * invLen),
    );
  }
}

/// Internal flattening destination. The result is borrowed until the next
/// synchronous draw. Public DartVectorPath.flatten uses a fresh sink.
final class PolylineSink implements VectorPath {
  double _flatnessSq = 0;
  PolylineSink({
    int initialVertices = PolyPath.defaultVertices,
    int initialContours = PolyPath.defaultContours,
  }) : output = PolyPath(
         initialVertices: initialVertices,
         initialContours: initialContours,
       );

  final PolyPath output;
  double _x = 0, _y = 0, _startX = 0, _startY = 0;
  bool _active = false;

  @override
  FillRule2D fillType = FillRule2D.nonZero;

  PolyPath flatten(
    DartVectorPath path,
    Affine2D transform, {
    double tolerance = .15,
  }) {
    reset();
    _flatnessSq = tolerance * tolerance;
    path.appendTo(this, transform: transform);
    output.endContour();
    return output;
  }

  PolyPath rectangle(Rect2D rect, Affine2D m) {
    reset();
    if (rect.isEmpty) return output;
    void corner(double x, double y) =>
        output.addVertex(m.a * x + m.c * y + m.tx, m.b * x + m.d * y + m.ty);
    output.beginContour(true);
    corner(rect.left, rect.top);
    corner(rect.right, rect.top);
    corner(rect.right, rect.bottom);
    corner(rect.left, rect.bottom);
    output.endContour();
    return output;
  }

  @override
  void moveTo(double x, double y) {
    output
      ..beginContour(false)
      ..addVertex(x, y);
    _x = _startX = x;
    _y = _startY = y;
    _active = true;
  }

  @override
  void lineTo(double x, double y) {
    if (!_active) moveTo(_x, _y);
    output.addVertex(x, y);
    _x = x;
    _y = y;
  }

  @override
  void quadraticTo(double x1, double y1, double x2, double y2) {
    if (!_active) moveTo(_x, _y);
    // Exact degree elevation from quadratic to cubic Bézier.
    final cx1 = _x + (2.0 / 3.0) * (x1 - _x);
    final cy1 = _y + (2.0 / 3.0) * (y1 - _y);
    final cx2 = x2 + (2.0 / 3.0) * (x1 - x2);
    final cy2 = y2 + (2.0 / 3.0) * (y1 - y2);
    output.addCubic(_x, _y, cx1, cy1, cx2, cy2, x2, y2, _flatnessSq);
    _x = x2;
    _y = y2;
  }

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    if (!_active) moveTo(_x, _y);
    output.addCubic(_x, _y, x1, y1, x2, y2, x3, y3, _flatnessSq);
    _x = x3;
    _y = y3;
  }

  @override
  void close() {
    if (!_active) return;
    output.contourClosed[output.contourCount] = 1;
    output.endContour();
    _x = _startX;
    _y = _startY;
    _active = false;
  }

  @override
  void addPath(VectorPath path, Offset2D offset, {Affine2D? transform}) =>
      _asDartPath(path).appendTo(
        this,
        transform: (transform ?? Affine2D.identity).translateAfter(offset),
      );

  @override
  void addRect(Rect2D rect) => (DartVectorPath()..addRect(rect)).appendTo(this);

  @override
  void arcTo(Rect2D rect, double start, double sweep, bool forceMoveTo) =>
      _emitArcTo(this, rect, start, sweep, forceMoveTo, !_active);

  @override
  void arcToSvg(
    double rx,
    double ry,
    double xAxisRotationDegrees,
    bool largeArc,
    bool sweep,
    double x,
    double y,
  ) {
    if (!_active) {
      moveTo(x, y);
      return;
    }
    emitSvgArcTo(
      this,
      _x,
      _y,
      rx,
      ry,
      xAxisRotationDegrees,
      largeArc,
      sweep,
      x,
      y,
    );
  }

  @override
  Rect2D getBounds() => throw UnsupportedError('Flattening sink');

  @override
  bool contains(Offset2D point) => throw UnsupportedError('Flattening sink');

  @override
  Iterable<VectorPathMetric> computeMetrics() =>
      throw UnsupportedError('Flattening sink');

  @override
  void reset() {
    output.clear();
    _active = false;
    _x = _y = 0;
  }
}

void _emitArcTo(
  VectorPath target,
  Rect2D rect,
  double start,
  double sweep,
  bool forceMoveTo,
  bool noCurrentPoint,
) {
  final rx = rect.width * .5, ry = rect.height * .5;
  final cx = rect.left + rx, cy = rect.top + ry;
  final x = cx + rx * math.cos(start), y = cy + ry * math.sin(start);
  if (forceMoveTo || noCurrentPoint) {
    target.moveTo(x, y);
  } else {
    target.lineTo(x, y);
  }
  if (!sweep.isFinite || sweep == 0) return;
  final angle = sweep.clamp(-2 * math.pi, 2 * math.pi);
  final count = (angle.abs() / (math.pi / 2)).ceil();
  final step = angle / count;
  final k = 4 / 3 * math.tan(step / 4);
  for (var i = 0; i < count; i++) {
    final a = start + i * step, b = a + step;
    final aCos = math.cos(a), aSin = math.sin(a);
    final bCos = math.cos(b), bSin = math.sin(b);
    target.cubicTo(
      cx + rx * (aCos - k * aSin),
      cy + ry * (aSin + k * aCos),
      cx + rx * (bCos + k * bSin),
      cy + ry * (bSin - k * bCos),
      cx + rx * bCos,
      cy + ry * bSin,
    );
  }
}

/// Converts an SVG endpoint-parameterized elliptical arc (`A`/`a`) from
/// `(x1, y1)` to `(x2, y2)` into cubic Bézier curves per W3C SVG 2 Appendix B.
void emitSvgArcTo(
  VectorPath target,
  double x1,
  double y1,
  double rxIn,
  double ryIn,
  double xAxisRotationDegrees,
  bool largeArc,
  bool sweep,
  double x2,
  double y2,
) {
  if (!x1.isFinite ||
      !y1.isFinite ||
      !x2.isFinite ||
      !y2.isFinite ||
      !rxIn.isFinite ||
      !ryIn.isFinite ||
      !xAxisRotationDegrees.isFinite) {
    return;
  }
  // B.2.5 Step 1: identical endpoints -> omit arc.
  if (x1 == x2 && y1 == y2) return;

  // B.2.5 Step 2: zero radius -> straight line.
  var rx = rxIn.abs();
  var ry = ryIn.abs();
  if (rx == 0.0 || ry == 0.0) {
    target.lineTo(x2, y2);
    return;
  }

  final phi = xAxisRotationDegrees * (math.pi / 180.0);
  final cosPhi = math.cos(phi);
  final sinPhi = math.sin(phi);

  // B.2.4 Step 1: compute (x1', y1').
  final dx2 = (x1 - x2) * 0.5;
  final dy2 = (y1 - y2) * 0.5;
  final x1p = cosPhi * dx2 + sinPhi * dy2;
  final y1p = -sinPhi * dx2 + cosPhi * dy2;

  // B.2.5 Step 3: ensure radii are large enough.
  // Measure the half chord in unit-circle space. Squaring the radii
  // first underflows on small arcs and overflows on very large arcs.
  final nx = x1p / rx, ny = y1p / ry;
  final scale = math.max(nx.abs(), ny.abs());
  if (!scale.isFinite || scale == 0) {
    target.lineTo(x2, y2);
    return;
  }
  final sx = nx / scale, sy = ny / scale;
  final norm = math.sqrt(sx * sx + sy * sy);
  final length = scale * norm;
  if (length > 1) {
    rx *= length;
    ry *= length;
  }
  if (!rx.isFinite || !ry.isFinite) {
    target.lineTo(x2, y2);
    return;
  }
  // The center lies on the perpendicular bisector. Corrected radii
  // imply a diameter, hence a center at the midpoint.
  final offset =
      (largeArc == sweep ? -1.0 : 1.0) *
      math.sqrt(math.max(0.0, 1.0 - length * length));
  final cxp = rx * (offset * sy / norm);
  final cyp = -ry * (offset * sx / norm);

  // B.2.4 Step 3: compute center (cx, cy).
  final cx = cosPhi * cxp - sinPhi * cyp + (x1 + x2) * 0.5;
  final cy = sinPhi * cxp + cosPhi * cyp + (y1 + y2) * 0.5;

  // B.2.4 Step 4: compute theta1 and dTheta.
  double vectorAngle(double ux, double uy, double vx, double vy) =>
      math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);

  final ux = (x1p - cxp) / rx;
  final uy = (y1p - cyp) / ry;
  final vx = (-x1p - cxp) / rx;
  final vy = (-y1p - cyp) / ry;
  final theta1 = vectorAngle(1.0, 0.0, ux, uy);
  var dTheta = vectorAngle(ux, uy, vx, vy);
  if (!sweep && dTheta > 0) {
    dTheta -= 2.0 * math.pi;
  } else if (sweep && dTheta < 0) {
    dTheta += 2.0 * math.pi;
  }

  final segments = math.max(1, (dTheta.abs() / (math.pi * 0.5)).ceil());
  final delta = dTheta / segments;
  final alpha = (4.0 / 3.0) * math.tan(delta * 0.25);

  double mapX(double ex, double ey) => cx + cosPhi * rx * ex - sinPhi * ry * ey;
  double mapY(double ex, double ey) => cy + sinPhi * rx * ex + cosPhi * ry * ey;

  var angle = theta1;
  var cosA = math.cos(angle);
  var sinA = math.sin(angle);
  for (var i = 0; i < segments; i++) {
    final nextAngle = angle + delta;
    final cosB = math.cos(nextAngle);
    final sinB = math.sin(nextAngle);

    final c1x = mapX(cosA - alpha * sinA, sinA + alpha * cosA);
    final c1y = mapY(cosA - alpha * sinA, sinA + alpha * cosA);
    final c2x = mapX(cosB + alpha * sinB, sinB - alpha * cosB);
    final c2y = mapY(cosB + alpha * sinB, sinB - alpha * cosB);
    final ex = i == segments - 1 ? x2 : mapX(cosB, sinB);
    final ey = i == segments - 1 ? y2 : mapY(cosB, sinB);

    target.cubicTo(c1x, c1y, c2x, c2y, ex, ey);

    angle = nextAngle;
    cosA = cosB;
    sinA = sinB;
  }
}
