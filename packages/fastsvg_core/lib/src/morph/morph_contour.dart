import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

/// A single open or closed cubic Bézier contour packed as one start point
/// followed by cubic segments in `[p0x, p0y, c1x, c1y, c2x, c2y, p1x, p1y, ...]`
/// order.
///
/// Straight lines and quadratic curves are elevated losslessly to cubics so the
/// resampling and morphing pipeline operates on a single uniform representation.
final class MorphCubicContour {
  MorphCubicContour(Float64List points, {required this.isClosed})
    : points = Float64List.fromList(points) {
    if (points.length < 8 || (points.length - 2) % 6 != 0) {
      throw const FormatException('Invalid packed cubic contour');
    }
    for (var i = 0; i < points.length; i++) {
      if (!points[i].isFinite) {
        throw const FormatException('Non-finite cubic contour');
      }
    }
  }

  MorphCubicContour._owned(this.points, {required this.isClosed});

  /// Packed coordinates in `[p0, c1, c2, p1, ...]` order.
  final Float64List points;

  /// Whether this contour forms a closed loop (`Z` / filled subpath) or an open
  /// stroke path.
  final bool isClosed;

  /// Number of cubic segments in this contour.
  int get segmentCount => (points.length - 2) ~/ 6;
}

/// Builds one open or closed [MorphCubicContour] without allocating temporary
/// point objects.
final class MorphContourBuilder {
  final List<double> _points = <double>[];
  bool _finished = false;

  double get _x => _points[_points.length - 2];
  double get _y => _points[_points.length - 1];

  /// Whether at least one segment has been added to this contour.
  bool get hasSegments => _points.length >= 8;

  /// Starts the contour at (`x`, `y`).
  void moveTo(double x, double y) {
    if (_finished || _points.isNotEmpty) {
      throw StateError('A contour has exactly one moveTo');
    }
    _points
      ..add(x)
      ..add(y);
  }

  /// Adds a straight segment represented exactly as a cubic Bézier curve.
  void lineTo(double x, double y) {
    _requireActive();
    final x0 = _x;
    final y0 = _y;
    cubicTo(
      x0 + (x - x0) / 3,
      y0 + (y - y0) / 3,
      x0 + 2 * (x - x0) / 3,
      y0 + 2 * (y - y0) / 3,
      x,
      y,
    );
  }

  /// Elevates a quadratic Bézier segment exactly to a cubic Bézier curve.
  void quadraticTo(double controlX, double controlY, double x, double y) {
    _requireActive();
    final x0 = _x;
    final y0 = _y;
    cubicTo(
      x0 + 2 * (controlX - x0) / 3,
      y0 + 2 * (controlY - y0) / 3,
      x + 2 * (controlX - x) / 3,
      y + 2 * (controlY - y) / 3,
      x,
      y,
    );
  }

  /// Adds a cubic Bézier segment.
  void cubicTo(
    double control1X,
    double control1Y,
    double control2X,
    double control2Y,
    double x,
    double y,
  ) {
    _requireActive();
    _points
      ..add(control1X)
      ..add(control1Y)
      ..add(control2X)
      ..add(control2Y)
      ..add(x)
      ..add(y);
  }

  /// Closes the contour back to its start point if needed and returns it.
  MorphCubicContour close() => finish(closed: true);

  /// Finalizes and returns the contour as either closed or open.
  MorphCubicContour finish({bool closed = false}) {
    _requireActive();
    if (_points.length < 8) {
      throw const FormatException('A contour needs at least one segment');
    }
    if (closed) {
      final startX = _points[0];
      final startY = _points[1];
      final dx = _x - startX;
      final dy = _y - startY;
      final distSq = dx * dx + dy * dy;
      if (distSq > 1e-24) {
        lineTo(startX, startY);
      } else if (distSq > 0) {
        _points[_points.length - 2] = startX;
        _points[_points.length - 1] = startY;
      }
    }
    final packed = Float64List(_points.length);
    for (var i = 0; i < _points.length; i++) {
      final v = _points[i];
      if (!v.isFinite) {
        throw const FormatException('Non-finite cubic contour');
      }
      packed[i] = v;
    }
    _finished = true;
    return MorphCubicContour._owned(packed, isClosed: closed);
  }

  void _requireActive() {
    if (_finished) {
      throw StateError('Contour is already finished');
    }
    if (_points.isEmpty) {
      throw const FormatException('Contour has no start point');
    }
  }
}

/// Extracts all non-empty subpaths from [path] as [MorphCubicContour]s,
/// optionally baking [transform] directly into the coordinates.
///
/// When [forceClosed] is `true` (appropriate for filled-only shapes), every
/// subpath is closed back to its initial point even if the SVG path omitted `Z`.
/// When [forceClosed] is `false`, only subpaths terminated with `PathVerb.close`
/// are marked [MorphCubicContour.isClosed].
List<MorphCubicContour> extractMorphContours(
  DartVectorPath path, {
  Affine2D transform = Affine2D.identity,
  bool forceClosed = false,
}) {
  final verbs = path.verbsView;
  final coords = path.coordsView;
  if (verbs.isEmpty) return const <MorphCubicContour>[];

  final isIdentity =
      identical(transform, Affine2D.identity) ||
      (transform.a == 1 &&
          transform.b == 0 &&
          transform.c == 0 &&
          transform.d == 1 &&
          transform.tx == 0 &&
          transform.ty == 0);
  final a = transform.a, b = transform.b;
  final c = transform.c, d = transform.d;
  final tx = transform.tx, ty = transform.ty;

  double mapX(double x, double y) => isIdentity ? x : a * x + c * y + tx;
  double mapY(double x, double y) => isIdentity ? y : b * x + d * y + ty;

  final contours = <MorphCubicContour>[];
  MorphContourBuilder? builder;
  var ci = 0;
  var originX = mapX(0, 0), originY = mapY(0, 0);
  MorphContourBuilder start() =>
      MorphContourBuilder()..moveTo(originX, originY);

  void flush({required bool closed}) {
    final current = builder;
    builder = null;
    if (current != null && current.hasSegments) {
      contours.add(current.finish(closed: closed || forceClosed));
    }
  }

  for (var vi = 0; vi < verbs.length; vi++) {
    switch (verbs[vi]) {
      case PathVerb.moveTo:
        flush(closed: false);
        final x = coords[ci];
        final y = coords[ci + 1];
        ci += 2;
        originX = mapX(x, y);
        originY = mapY(x, y);
        builder = start();
      case PathVerb.lineTo:
        final x = coords[ci];
        final y = coords[ci + 1];
        ci += 2;
        final mx = mapX(x, y);
        final my = mapY(x, y);
        builder ??= start();
        builder!.lineTo(mx, my);
      case PathVerb.quadTo:
        final x1 = coords[ci];
        final y1 = coords[ci + 1];
        final x2 = coords[ci + 2];
        final y2 = coords[ci + 3];
        ci += 4;
        builder ??= start();
        builder!.quadraticTo(
          mapX(x1, y1),
          mapY(x1, y1),
          mapX(x2, y2),
          mapY(x2, y2),
        );
      case PathVerb.cubicTo:
        final x1 = coords[ci];
        final y1 = coords[ci + 1];
        final x2 = coords[ci + 2];
        final y2 = coords[ci + 3];
        final x3 = coords[ci + 4];
        final y3 = coords[ci + 5];
        ci += 6;
        builder ??= start();
        builder!.cubicTo(
          mapX(x1, y1),
          mapY(x1, y1),
          mapX(x2, y2),
          mapY(x2, y2),
          mapX(x3, y3),
          mapY(x3, y3),
        );
      case PathVerb.close:
        flush(closed: true);
    }
  }
  flush(closed: false);
  return contours;
}

/// A fixed-cardinality sampled contour carrying open/closed state and
/// filled-shape topology metadata.
final class MorphSampledContour {
  MorphSampledContour(
    Float64List points, {
    required this.isClosed,
    required this.signedArea,
    required this.depth,
    required this.parent,
    bool? isHole,
  }) : points = Float64List.fromList(points),
       _isHole = isClosed ? (isHole ?? depth.isOdd) : false {
    if (points.length < 4 || points.length.isOdd) {
      throw const FormatException('Invalid sampled contour');
    }
    for (var i = 0; i < points.length; i++) {
      if (!points[i].isFinite) {
        throw const FormatException('Non-finite sampled contour');
      }
    }
    if (!signedArea.isFinite) {
      throw const FormatException('Non-finite contour area');
    }
    if (depth < 0) {
      throw const FormatException('Negative contour depth');
    }
  }

  /// Interleaved `x, y` coordinates.
  final Float64List points;

  /// Number of sampled 2D points.
  int get pointCount => points.length ~/ 2;

  /// Whether this contour is a closed loop (`true`) or an open curve (`false`).
  final bool isClosed;

  /// Signed polygon area in shape coordinates (`0.0` for open contours).
  final double signedArea;

  /// Nesting depth within containing closed contours (`0` for top-level / open).
  final int depth;

  /// Index of the nearest containing contour in the parent [MorphShape], if any.
  final int? parent;

  final bool _isHole;

  /// Whether this closed contour cuts a hole out of its parent.
  bool get isHole => _isHole;
}

/// A topology-normalized collection of sampled contours forming one morphable
/// vector shape.
final class MorphShape {
  MorphShape(
    List<MorphSampledContour> contours, {
    List<MorphCubicContour>? exactContours,
    this.fillRule = FillRule2D.nonZero,
  }) : contours = List<MorphSampledContour>.unmodifiable(contours),
       exactContours = exactContours == null
           ? null
           : List<MorphCubicContour>.unmodifiable(exactContours);

  /// Contours in deterministic topology order.
  final List<MorphSampledContour> contours;

  /// Original cubic contours when sampled from exact vector geometry.
  final List<MorphCubicContour>? exactContours;

  /// Fill rule used to classify closed holes and render this shape.
  final FillRule2D fillRule;

  /// Whether this shape contains no contours.
  bool get isEmpty => contours.isEmpty;

  /// Tight axis-aligned bounding box of all sampled points, or [Rect2D.zero] if
  /// empty.
  Rect2D get bounds {
    if (contours.isEmpty) return Rect2D.zero;
    var left = double.infinity;
    var top = double.infinity;
    var right = double.negativeInfinity;
    var bottom = double.negativeInfinity;
    for (final contour in contours) {
      final p = contour.points;
      for (var i = 0; i < p.length; i += 2) {
        final x = p[i];
        final y = p[i + 1];
        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
      }
    }
    return Rect2D.fromLTRB(left, top, right, bottom);
  }
}
