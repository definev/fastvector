import 'dart:math' as math;

import '../backend/vector_canvas.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import 'path_geometry.dart';
import 'polygon_boolean.dart';
import 'raster_geometry.dart';

/// Creates backend-independent paths. Curves are retained until a backend
/// consumes them. Boolean operations and metrics use flattened contours.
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

typedef _PathCommand = void Function(VectorPath, Affine2D);

/// A path whose commands can be appended to any vector backend's path.
final class DartVectorPath implements VectorPath {
  final _commands = <_PathCommand>[];

  @override
  FillRule2D fillType = FillRule2D.nonZero;

  @override
  void reset() {
    _commands.clear();
    fillType = FillRule2D.nonZero;
  }

  /// Appends this geometry without changing [target]'s fill rule.
  void appendTo(VectorPath target, {Affine2D transform = Affine2D.identity}) {
    for (final command in _commands) {
      command(target, transform);
    }
  }

  /// Flattens in the destination coordinate system.
  PolyPath flatten({
    Affine2D transform = Affine2D.identity,
    double tolerance = .15,
  }) => PolylineSink().flatten(this, transform, tolerance: tolerance);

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
  void moveTo(double x, double y) => _commands.add(
    (path, m) =>
        path.moveTo(m.a * x + m.c * y + m.tx, m.b * x + m.d * y + m.ty),
  );

  @override
  void lineTo(double x, double y) => _commands.add(
    (path, m) =>
        path.lineTo(m.a * x + m.c * y + m.tx, m.b * x + m.d * y + m.ty),
  );

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => _commands.add(
    (path, m) => path.cubicTo(
      m.a * x1 + m.c * y1 + m.tx,
      m.b * x1 + m.d * y1 + m.ty,
      m.a * x2 + m.c * y2 + m.tx,
      m.b * x2 + m.d * y2 + m.ty,
      m.a * x3 + m.c * y3 + m.tx,
      m.b * x3 + m.d * y3 + m.ty,
    ),
  );

  @override
  void close() => _commands.add((path, _) => path.close());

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
      _emitArcTo(this, rect, start, sweep, forceMoveTo, _commands.isEmpty);

  @override
  void addPath(VectorPath path, Offset2D offset, {Affine2D? transform}) {
    final commands = List<_PathCommand>.of(_asDartPath(path)._commands);
    final local = (transform ?? Affine2D.identity).translateAfter(offset);
    _commands.add((target, parent) {
      final matrix = parent * local;
      for (final command in commands) {
        command(target, matrix);
      }
    });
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
}

/// Internal flattening destination. The result is borrowed until the next
/// synchronous draw. Public DartVectorPath.flatten uses a fresh sink.
final class PolylineSink implements VectorPath {
  double _flatnessSq = 0;
  final output = PolyPath();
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
