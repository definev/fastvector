import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import 'morph_contour.dart';
import 'morph_resample.dart';

// Correspondence, FFT circular alignment, and polar interpolation are adapted
// from Morphicons (MIT) and morphnext (MIT), extended with open-contour
// alignment and an exact O(n^2 m) Hungarian assignment solver.
const _rotationTieBreak = 0.05;
const _globalResidualThreshold = 5e-3;
const _energyEpsilon = 1e-12;
const _minimumScale = 1e-6;
const _minimumFftAlignmentPointCount = 32;
const _alignmentScoreTolerance = 1e-7;
const _minimumStableSimilarityScale = 0.05;
const _maximumDegenerateSimilarityResidual = 0.95;

final Expando<_CachedAlignmentSpectrum> _alignmentSpectrumCache =
    Expando<_CachedAlignmentSpectrum>('fastsvg morph alignment spectrum');

/// Solves the minimum-cost rectangular linear assignment problem for
/// `smallCount <= largeCount` in exact `O(smallCount^2 * largeCount)` time
/// using the Kuhn–Munkres / Hungarian shortest-augmenting-path algorithm.
///
/// Returns a list `assignment` of length `smallCount` where `assignment[i]` is
/// the distinct index in `0 ..< largeCount` assigned to `i`.
List<int> solveMinCostAssignment(
  int smallCount,
  int largeCount,
  double Function(int small, int large) cost,
) {
  if (smallCount < 0 || smallCount > largeCount) {
    throw ArgumentError("Expected 0 <= rows <= columns");
  }

  if (smallCount == 0) return const <int>[];
  final n = smallCount;
  final m = largeCount;
  final u = Float64List(n + 1);
  final v = Float64List(m + 1);
  final p = Int32List(m + 1);
  final way = Int32List(m + 1);

  for (var i = 1; i <= n; i++) {
    p[0] = i;
    var j0 = 0;
    final minv = Float64List(m + 1)..fillRange(0, m + 1, double.infinity);
    final used = Uint8List(m + 1);
    do {
      used[j0] = 1;
      final i0 = p[j0];
      var delta = double.infinity;
      var j1 = 0;
      for (var j = 1; j <= m; j++) {
        if (used[j] != 0) continue;
        final cur = cost(i0 - 1, j - 1) - u[i0] - v[j];
        if (!cur.isFinite) {
          throw ArgumentError("Assignment costs must be finite");
        }
        if (cur < minv[j]) {
          minv[j] = cur;
          way[j] = j0;
        }
        if (minv[j] < delta) {
          delta = minv[j];
          j1 = j;
        }
      }
      for (var j = 0; j <= m; j++) {
        if (used[j] != 0) {
          u[p[j]] += delta;
          v[j] -= delta;
        } else {
          minv[j] -= delta;
        }
      }
      j0 = j1;
    } while (p[j0] != 0);

    do {
      final j1 = way[j0];
      p[j0] = p[j1];
      j0 = j1;
    } while (j0 != 0);
  }

  final assignment = List<int>.filled(n, 0);
  for (var j = 1; j <= m; j++) {
    if (p[j] > 0) {
      assignment[p[j] - 1] = j - 1;
    }
  }
  return assignment;
}

/// One aligned contour pair inside a [MorphPathPlan].
final class MorphPathPlanItem {
  MorphPathPlanItem({
    required this.source,
    required this.sourceCentered,
    required this.targetInSourceFrame,
    required this.orientedTarget,
    required this.sourceCentroid,
    required this.targetCentroid,
    required this.theta,
    required this.logScale,
    required this.residual,
    required this.isClosed,
    required this.sourceClosed,
    required this.sourceCollapsed,
    required this.targetCollapsed,
  });

  /// Source points after correspondence selection.
  final Float64List source;

  /// Source points centered on [sourceCentroid].
  final Float64List sourceCentered;

  /// Target points transformed back into the source similarity frame.
  final Float64List targetInSourceFrame;

  /// Target points after orientation and circular-offset alignment.
  final Float64List orientedTarget;

  /// Source point-cloud centroid.
  final (double, double) sourceCentroid;

  /// Target point-cloud centroid.
  final (double, double) targetCentroid;

  /// Optimal source-to-target rotation in radians.
  double theta;

  /// Natural logarithm of the optimal positive scale.
  double logScale;

  /// Normalized Procrustes residual.
  double residual;

  /// Whether the target contour is a closed loop.
  final bool isClosed;

  /// Whether the source contour was originally a closed loop.
  final bool sourceClosed;

  /// Whether the source was synthesized as a collapsed point contour.
  final bool sourceCollapsed;

  /// Whether the target was synthesized as a collapsed point contour.
  final bool targetCollapsed;

  /// Offset from the global source centroid for rigid block transport.
  (double, double)? blockOffset;

  /// Linear correction that makes rigid block transport exact at `t = 1`.
  (double, double)? blockDrift;
}

/// A reusable, allocation-free vector morph plan between two [MorphShape]s
/// (supporting both closed filled paths and open stroked paths).
final class MorphPathPlan {
  MorphPathPlan(
    List<MorphPathPlanItem> items, {
    this.fillRule = FillRule2D.nonZero,
  }) : items = List<MorphPathPlanItem>.unmodifiable(items) {
    if (items.isEmpty) {
      throw const FormatException('A morph plan needs at least one contour');
    }
  }

  /// Plans a morph directly between two [DartVectorPath] geometries.
  factory MorphPathPlan.fromPaths(
    DartVectorPath from,
    DartVectorPath to, {
    Affine2D fromTransform = Affine2D.identity,
    Affine2D toTransform = Affine2D.identity,
    int? pointCount,
    bool forceClosed = false,
  }) {
    final fromContours = extractMorphContours(
      from,
      transform: fromTransform,
      forceClosed: forceClosed,
    );
    final toContours = extractMorphContours(
      to,
      transform: toTransform,
      forceClosed: forceClosed,
    );
    final fromShape = sampleMorphContours(
      fromContours,
      pointCount: pointCount,
      fillRule: from.fillType,
    );
    final toShape = sampleMorphContours(
      toContours,
      pointCount: pointCount,
      fillRule: to.fillType,
    );
    return buildMorphPathPlan(fromShape, toShape);
  }

  /// Aligned contour pairs.
  final List<MorphPathPlanItem> items;

  /// Effective fill rule for drawing closed contours of this morph.
  final FillRule2D fillRule;

  /// Whether every contour paired one-to-one with no collapsing/emerging parts.
  bool get isOneToOne =>
      items.every((item) => !item.sourceCollapsed && !item.targetCollapsed);

  /// Allocates one correctly sized output buffer per contour pair for
  /// allocation-free [interpolate] calls.
  List<Float64List> allocateOutput() => <Float64List>[
    for (final item in items) Float64List(item.source.length),
  ];

  /// Interpolates at [t] (`0` = source, `1` = target; overshoots within
  /// `[-0.25, 1.25]` for spring physics) into caller-owned [output] buffers.
  /// Optional [transform] projects the points into destination coordinates.
  void interpolate(
    double t,
    List<Float64List> output, {
    Affine2D transform = Affine2D.identity,
  }) {
    if (!t.isFinite) {
      throw ArgumentError.value(t, 't', 'Must be finite');
    }
    if (output.length != items.length) {
      throw ArgumentError.value(output.length, 'output.length');
    }
    final boundedT = t.clamp(-0.25, 1.25).toDouble();
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final points = output[index];
      if (points.length != item.source.length) {
        throw ArgumentError.value(points.length, 'output[$index].length');
      }
      _interpolateItem(item, boundedT, points, transform);
    }
  }

  /// Returns newly allocated interpolated point buffers at [t].
  List<Float64List> interpolatedCopy(double t) {
    final output = allocateOutput();
    interpolate(t, output);
    return output;
  }

  /// Writes the interpolated geometry at [t] directly into [target], resetting
  /// [target] first.
  ///
  /// Interpolation and simplification are fused in a single pass with zero
  /// per-frame allocations (even when [scratch] is omitted).
  ///
  /// Returns `true` if at least one non-empty contour was emitted.
  ///
  /// When [transform] is supplied, interpolated vertices are mapped directly
  /// into destination coordinates before being added to [target] (avoiding
  /// large CTM scales on small normalized paths that can trigger GPU stroke
  /// tessellation artifacts). Consecutive vertices closer than
  /// [minSegmentLength] in output space are deduplicated, near-collinear
  /// interior vertices within [collinearTolerance] are simplified, and
  /// collapsed contours below [minTotalLength] are omitted when
  /// [skipCollapsedDegenerate] is `true`.
  /// With positive [collinearTolerance], [strokeTolerance] optionally removes
  /// isolated shallow joins within that extra distance in output coordinates.
  /// Intended for round strokes without a fill.
  /// When [preserveDegeneratePoints] is `true`, non-collapsed zero-length
  /// contours (such as round-cap SVG dots) emit a degenerate zero-length
  /// segment so round/square line caps remain visible throughout the morph.
  bool writeToPath(
    double t,
    VectorPath target, {
    List<Float64List>? scratch,
    FillRule2D? fillRule,
    Affine2D transform = Affine2D.identity,
    double minSegmentLength = 0.0,
    double collinearTolerance = 0.0,
    double strokeTolerance = 0.0,
    double minTotalLength = 0.0,
    bool skipCollapsedDegenerate = false,
    bool preserveDegeneratePoints = false,
  }) {
    if (!t.isFinite) {
      throw ArgumentError.value(t, 't', 'Must be finite');
    }
    final boundedT = t.clamp(-0.25, 1.25).toDouble();
    target
      ..reset()
      ..fillType = fillRule ?? this.fillRule;

    final minSegSq = minSegmentLength * minSegmentLength;
    final colTolSq = collinearTolerance * collinearTolerance;
    final strokeTolSq = strokeTolerance * strokeTolerance;
    final hasShear = transform.b != 0 || transform.c != 0;
    final xfA = transform.a, xfB = transform.b;
    final xfC = transform.c, xfD = transform.d;
    final xfTx = transform.tx, xfTy = transform.ty;
    var emittedAnyContour = false;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final src = item.sourceCentered;
      final dst = item.targetInSourceFrame;
      final len = src.length;
      if (len < 4) continue;

      final effectiveT = (item.sourceCollapsed || item.targetCollapsed)
          ? boundedT.clamp(0.0, 1.0).toDouble()
          : boundedT;
      final scale = _scaleAt(item.logScale, effectiveT);
      final angle = item.theta * effectiveT;
      final cosine = math.cos(angle) * scale;
      final sine = math.sin(angle) * scale;
      final double centerX;
      final double centerY;
      if (item.blockOffset case final offset?) {
        final drift = item.blockDrift!;
        centerX =
            item.sourceCentroid.$1 +
            drift.$1 * effectiveT +
            (offset.$1 * cosine - offset.$2 * sine - offset.$1);
        centerY =
            item.sourceCentroid.$2 +
            drift.$2 * effectiveT +
            (offset.$1 * sine + offset.$2 * cosine - offset.$2);
      } else {
        centerX =
            item.sourceCentroid.$1 +
            (item.targetCentroid.$1 - item.sourceCentroid.$1) * effectiveT;
        centerY =
            item.sourceCentroid.$2 +
            (item.targetCentroid.$2 - item.sourceCentroid.$2) * effectiveT;
      }

      // Compute vertex 0 in destination coordinates.
      final lx0 = src[0] + (dst[0] - src[0]) * effectiveT;
      final ly0 = src[1] + (dst[1] - src[1]) * effectiveT;
      final u0 = centerX + lx0 * cosine - ly0 * sine;
      final v0 = centerY + lx0 * sine + ly0 * cosine;
      final startX = hasShear ? xfA * u0 + xfC * v0 + xfTx : xfA * u0 + xfTx;
      final startY = hasShear ? xfB * u0 + xfD * v0 + xfTy : xfD * v0 + xfTy;

      // Measure total contour length in output space so degenerate collapsed
      // strokes are never submitted to the rasterizer.
      if (skipCollapsedDegenerate &&
          (item.sourceCollapsed || item.targetCollapsed) &&
          minTotalLength > 0) {
        var total = 0.0;
        var prevX = startX;
        var prevY = startY;
        for (var k = 2; k < len; k += 2) {
          final lx = src[k] + (dst[k] - src[k]) * effectiveT;
          final ly = src[k + 1] + (dst[k + 1] - src[k + 1]) * effectiveT;
          final u = centerX + lx * cosine - ly * sine;
          final v = centerY + lx * sine + ly * cosine;
          final x = hasShear ? xfA * u + xfC * v + xfTx : xfA * u + xfTx;
          final y = hasShear ? xfB * u + xfD * v + xfTy : xfD * v + xfTy;
          final dx = x - prevX;
          final dy = y - prevY;
          total += math.sqrt(dx * dx + dy * dy);
          prevX = x;
          prevY = y;
          if (total >= minTotalLength) break;
        }
        if (total < minTotalLength) continue;
      }

      // Emit deduplicated, optionally collinear-simplified segments without
      // emitting a lone moveTo when all points collapse to one spot.
      var started = false;
      var anchorX = startX;
      var anchorY = startY;
      var hasPending = false;
      var pendingX = startX;
      var pendingY = startY;
      var lastX = startX;
      var lastY = startY;
      var buffered = false;

      for (var k = 2; k < len; k += 2) {
        final lx = src[k] + (dst[k] - src[k]) * effectiveT;
        final ly = src[k + 1] + (dst[k + 1] - src[k + 1]) * effectiveT;
        final u = centerX + lx * cosine - ly * sine;
        final v = centerY + lx * sine + ly * cosine;
        final x = hasShear ? xfA * u + xfC * v + xfTx : xfA * u + xfTx;
        final y = hasShear ? xfB * u + xfD * v + xfTy : xfD * v + xfTy;
        final isLast = k + 2 == len;

        final refX = hasPending ? pendingX : anchorX;
        final refY = hasPending ? pendingY : anchorY;
        final dx = x - refX;
        final dy = y - refY;
        final distSq = dx * dx + dy * dy;
        if (minSegSq > 0 &&
            distSq < minSegSq &&
            !(isLast && !item.isClosed && distSq > 1e-12)) {
          continue;
        }

        if (collinearTolerance <= 0) {
          if (!started) {
            target.moveTo(startX, startY);
            started = true;
          }
          target.lineTo(x, y);
          anchorX = x;
          anchorY = y;
          continue;
        }

        if (!hasPending) {
          pendingX = x;
          pendingY = y;
          hasPending = true;
          continue;
        }

        // Test whether `pending` lies monotonically within `collinearTolerance`
        // of the chord `anchor -> (x, y)`.
        final chordX = x - anchorX;
        final chordY = y - anchorY;
        final chordLenSq = chordX * chordX + chordY * chordY;
        final px = pendingX - anchorX;
        final py = pendingY - anchorY;
        final dot = px * chordX + py * chordY;
        final cross = px * chordY - py * chordX;
        final isMonotonic = dot >= 0 && dot <= chordLenSq;
        final isCollinear =
            chordLenSq > 1e-12 &&
            isMonotonic &&
            (cross * cross) <= colTolSq * chordLenSq;

        if (!isCollinear) {
          if (!started) {
            target.moveTo(startX, startY);
            started = true;
          }
          if (strokeTolerance > 0) {
            // Test alternating vertices after simplification. Dropping
            // consecutive samples would allow chord error to accumulate.
            if (buffered) {
              final ux = anchorX - lastX, uy = anchorY - lastY;
              final vx = pendingX - anchorX, vy = pendingY - anchorY;
              final turn = ux * vy - uy * vx;
              final forward = ux * vx + uy * vy;
              final cx = ux + vx, cy = uy + vy;
              if (forward <= 0 ||
                  turn.abs() > 0.25 * forward ||
                  turn * turn > strokeTolSq * (cx * cx + cy * cy)) {
                target.lineTo(anchorX, anchorY);
              }
              target.lineTo(pendingX, pendingY);
              lastX = pendingX;
              lastY = pendingY;
            }
            buffered = !buffered;
          } else {
            target.lineTo(pendingX, pendingY);
          }
          anchorX = pendingX;
          anchorY = pendingY;
        }
        pendingX = x;
        pendingY = y;
      }

      if (buffered) target.lineTo(anchorX, anchorY);
      if (hasPending) {
        final dx = pendingX - anchorX;
        final dy = pendingY - anchorY;
        if (dx * dx + dy * dy > 1e-12) {
          if (!started) {
            target.moveTo(startX, startY);
            started = true;
          }
          target.lineTo(pendingX, pendingY);
        }
      }

      if (!started &&
          preserveDegeneratePoints &&
          !(skipCollapsedDegenerate &&
              (item.sourceCollapsed || item.targetCollapsed))) {
        target
          ..moveTo(startX, startY)
          ..lineTo(startX, startY);
        started = true;
      }

      if (started) {
        // Closed <-> closed contours stay closed throughout. Open <-> closed
        // contours sample the closed endpoint as an inclusive 0..1 loop so the
        // curve curls seamlessly into/out of a loop; seal the seam join once
        // the endpoints meet at t >= 0.999.
        final shouldClose = item.isClosed && (item.sourceClosed || t >= 0.999);
        if (shouldClose) {
          target.close();
        }
        emittedAnyContour = true;
      }
    }
    return emittedAnyContour;
  }

  /// Freezes an intermediate frame as a new topology-aware [MorphShape] so an
  /// active transition can be interrupted and retargeted seamlessly.
  MorphShape snapshot(double t) => sampledMorphShapeFromBuffers(
    interpolatedCopy(t),
    isClosed: <bool>[
      for (final item in items)
        item.isClosed && (item.sourceClosed || t >= 0.999),
    ],
    fillRule: fillRule,
  );

  /// Returns a draw-optimized copy of this plan with interior vertices that
  /// remain strictly collinear at matching affine parameter across both
  /// endpoints removed losslessly.
  ///
  /// The original plan should still be retained for [snapshot] so retargets
  /// keep full sampling density.
  MorphPathPlan compactForDraw() {
    List<MorphPathPlanItem>? compacted;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final reduced = _compactItemLinearRuns(item);
      if (!identical(reduced, item)) {
        compacted ??= List<MorphPathPlanItem>.of(items);
        compacted[i] = reduced;
      }
    }
    if (compacted == null) return this;
    return MorphPathPlan(compacted, fillRule: fillRule);
  }
}

/// Builds a topology-aware [MorphPathPlan] between [source] and [target].
MorphPathPlan buildMorphPathPlan(MorphShape source, MorphShape target) {
  _validateShapes(source, target);
  final pairs = _matchContours(source, target);
  final items = <MorphPathPlanItem>[];
  for (final (sourceIndex, targetIndex) in pairs) {
    final sourceCollapsed = sourceIndex == null;
    final targetCollapsed = targetIndex == null;
    final pointCount = _pairPointCount(
      source,
      target,
      sourceIndex,
      targetIndex,
    );
    final pointLength = 2 * pointCount;

    final sourceClosed = sourceCollapsed
        ? target.contours[targetIndex!].isClosed
        : source.contours[sourceIndex].isClosed;
    final targetClosed = targetCollapsed
        ? source.contours[sourceIndex!].isClosed
        : target.contours[targetIndex].isClosed;
    final alignAsClosed = sourceClosed && targetClosed;
    final emitClosed = targetClosed;

    final sourcePoints = sourceCollapsed
        ? _collapsedPoints(
            pointLength,
            _collapsePoint(target.contours[targetIndex!], target, source),
          )
        : _pointsAtCardinality(source, sourceIndex, pointCount);
    final targetPoints = targetCollapsed
        ? _collapsedPoints(
            pointLength,
            _collapsePoint(source.contours[sourceIndex!], source, target),
          )
        : _pointsAtCardinality(target, targetIndex, pointCount);

    final _Alignment alignment;
    if (alignAsClosed) {
      alignment = _alignClosedPair(
        sourcePoints,
        targetPoints,
        allowTargetReversal: target.fillRule == FillRule2D.evenOdd,
      );
    } else if (sourceClosed != targetClosed) {
      alignment = _alignOpenClosedPair(
        sourcePoints,
        targetPoints,
        sourceIsClosed: sourceClosed,
      );
    } else {
      alignment = _alignOpenPair(sourcePoints, targetPoints);
    }

    items.add(
      _createItem(
        alignment,
        isClosed: emitClosed,
        sourceClosed: sourceClosed,
        sourceCollapsed: sourceCollapsed,
        targetCollapsed: targetCollapsed,
      ),
    );
  }
  if (items.length > 1 &&
      items.every((item) => !item.sourceCollapsed && !item.targetCollapsed)) {
    applyMorphGlobalAlignment(items);
  }
  return MorphPathPlan(items, fillRule: target.fillRule);
}

void _validateShapes(MorphShape source, MorphShape target) {
  if (source.contours.isEmpty || target.contours.isEmpty) {
    throw const FormatException('Cannot morph an empty shape');
  }
  for (final shape in <MorphShape>[source, target]) {
    if (shape.exactContours case final exact?
        when exact.length != shape.contours.length) {
      throw const FormatException('Exact and sampled contour counts differ');
    }
    for (final contour in shape.contours) {
      if (contour.points.length < 4 || contour.points.length.isOdd) {
        throw const FormatException('Invalid morph point cardinality');
      }
      for (var i = 0; i < contour.points.length; i++) {
        if (!contour.points[i].isFinite) {
          throw const FormatException('Non-finite morph point coordinate');
        }
      }
    }
  }
}

int _pairPointCount(
  MorphShape source,
  MorphShape target,
  int? sourceIndex,
  int? targetIndex,
) {
  final sourceCount = sourceIndex == null
      ? 0
      : source.contours[sourceIndex].points.length ~/ 2;
  final targetCount = targetIndex == null
      ? 0
      : target.contours[targetIndex].points.length ~/ 2;
  return math.max(sourceCount, targetCount);
}

Float64List _pointsAtCardinality(
  MorphShape shape,
  int contourIndex,
  int pointCount,
) {
  final contour = shape.contours[contourIndex];
  final points = contour.points;
  final currentCount = points.length ~/ 2;
  if (currentCount == pointCount) return points;
  if (shape.exactContours case final exact?) {
    return resampleMorphContour(exact[contourIndex], pointCount: pointCount);
  }
  if (contour.isClosed && pointCount % currentCount == 0) {
    return _subdivideClosedPolygon(points, pointCount ~/ currentCount);
  }
  return _resamplePolyline(points, pointCount, closed: contour.isClosed);
}

Float64List _subdivideClosedPolygon(Float64List source, int factor) {
  final sourceCount = source.length ~/ 2;
  final output = Float64List(source.length * factor);
  var outputPoint = 0;
  for (var point = 0; point < sourceCount; point++) {
    final next = point + 1 == sourceCount ? 0 : point + 1;
    final x = source[2 * point];
    final y = source[2 * point + 1];
    final dx = source[2 * next] - x;
    final dy = source[2 * next + 1] - y;
    for (var step = 0; step < factor; step++) {
      final t = step / factor;
      output[2 * outputPoint] = x + dx * t;
      output[2 * outputPoint + 1] = y + dy * t;
      outputPoint++;
    }
  }
  return output;
}

Float64List _resamplePolyline(
  Float64List source,
  int targetCount, {
  required bool closed,
}) {
  final sourceCount = source.length ~/ 2;
  final edgeCount = closed ? sourceCount : sourceCount - 1;
  final cumulative = Float64List(edgeCount + 1);
  var total = 0.0;
  for (var i = 0; i < edgeCount; i++) {
    final next = (i + 1) % sourceCount;
    final dx = source[2 * next] - source[2 * i];
    final dy = source[2 * next + 1] - source[2 * i + 1];
    total += math.sqrt(dx * dx + dy * dy);
    cumulative[i + 1] = total;
  }
  final output = Float64List(2 * targetCount);
  if (total <= _energyEpsilon) {
    for (var i = 0; i < targetCount; i++) {
      output[2 * i] = source[0];
      output[2 * i + 1] = source[1];
    }
    return output;
  }
  final divisor = closed ? targetCount : targetCount - 1;
  var edge = 0;
  for (var i = 0; i < targetCount; i++) {
    if (!closed && i == targetCount - 1) {
      output[2 * i] = source[2 * (sourceCount - 1)];
      output[2 * i + 1] = source[2 * (sourceCount - 1) + 1];
      continue;
    }
    final dist = total * i / divisor;
    while (edge + 1 < edgeCount && cumulative[edge + 1] < dist) {
      edge++;
    }
    final edgeStart = cumulative[edge];
    final edgeLen = cumulative[edge + 1] - edgeStart;
    final localT = edgeLen > _energyEpsilon ? (dist - edgeStart) / edgeLen : 0;
    final next = (edge + 1) % sourceCount;
    output[2 * i] =
        source[2 * edge] + (source[2 * next] - source[2 * edge]) * localT;
    output[2 * i + 1] =
        source[2 * edge + 1] +
        (source[2 * next + 1] - source[2 * edge + 1]) * localT;
  }
  return output;
}

List<(int?, int?)> _matchContours(MorphShape source, MorphShape target) {
  if (source.contours.length == 1 &&
      target.contours.length == 1 &&
      !source.contours.single.isHole &&
      !target.contours.single.isHole) {
    return const [(0, 0)];
  }
  final sourceClosedOuter = <int>[];
  final sourceClosedHole = <int>[];
  final sourceOpen = <int>[];
  for (var i = 0; i < source.contours.length; i++) {
    final c = source.contours[i];
    if (!c.isClosed) {
      sourceOpen.add(i);
    } else if (c.isHole) {
      sourceClosedHole.add(i);
    } else {
      sourceClosedOuter.add(i);
    }
  }

  final targetClosedOuter = <int>[];
  final targetClosedHole = <int>[];
  final targetOpen = <int>[];
  for (var i = 0; i < target.contours.length; i++) {
    final c = target.contours[i];
    if (!c.isClosed) {
      targetOpen.add(i);
    } else if (c.isHole) {
      targetClosedHole.add(i);
    } else {
      targetClosedOuter.add(i);
    }
  }

  // If one side has only open contours and the other has only closed outer
  // contours (e.g., morphing an open stroked curve into a closed ring),
  // cross-match them directly instead of collapsing everything.
  if (sourceClosedOuter.isEmpty &&
      sourceClosedHole.isEmpty &&
      targetOpen.isEmpty &&
      targetClosedOuter.isNotEmpty) {
    return <(int?, int?)>[
      ..._matchRole(source, target, sourceOpen, targetClosedOuter),
      for (final hole in targetClosedHole) (null, hole),
    ];
  }
  if (targetClosedOuter.isEmpty &&
      targetClosedHole.isEmpty &&
      sourceOpen.isEmpty &&
      sourceClosedOuter.isNotEmpty) {
    return <(int?, int?)>[
      ..._matchRole(source, target, sourceClosedOuter, targetOpen),
      for (final hole in sourceClosedHole) (hole, null),
    ];
  }

  return <(int?, int?)>[
    ..._matchRole(source, target, sourceClosedOuter, targetClosedOuter),
    ..._matchRole(source, target, sourceClosedHole, targetClosedHole),
    ..._matchRole(source, target, sourceOpen, targetOpen),
  ];
}

List<(int?, int?)> _matchRole(
  MorphShape source,
  MorphShape target,
  List<int> sourceIndices,
  List<int> targetIndices,
) {
  if (sourceIndices.isEmpty) {
    return <(int?, int?)>[
      for (final targetIndex in targetIndices) (null, targetIndex),
    ];
  }
  if (targetIndices.isEmpty) {
    return <(int?, int?)>[
      for (final sourceIndex in sourceIndices) (sourceIndex, null),
    ];
  }
  if (sourceIndices.length == 1 && targetIndices.length == 1) {
    return <(int?, int?)>[(sourceIndices.single, targetIndices.single)];
  }

  // Bound the dense assignment matrix and worst-case cubic work.
  if (sourceIndices.length * targetIndices.length > 65536) {
    return [
      for (
        var i = 0;
        i < math.max(sourceIndices.length, targetIndices.length);
        i++
      )
        (
          i < sourceIndices.length ? sourceIndices[i] : null,
          i < targetIndices.length ? targetIndices[i] : null,
        ),
    ];
  }
  final sourceScale = _characteristicScale(source, sourceIndices);
  final targetScale = _characteristicScale(target, targetIndices);
  final sourceMetrics = <_ContourMetrics>[
    for (final index in sourceIndices)
      _contourMetrics(source, index, sourceScale),
  ];
  final targetMetrics = <_ContourMetrics>[
    for (final index in targetIndices)
      _contourMetrics(target, index, targetScale),
  ];

  final costs = <Float64List>[
    for (final sm in sourceMetrics)
      Float64List.fromList(<double>[
        for (final tm in targetMetrics) _contourCost(sm, tm),
      ]),
  ];
  double cost(int s, int t) => costs[s][t];

  if (sourceIndices.length <= targetIndices.length) {
    final assignment = solveMinCostAssignment(
      sourceIndices.length,
      targetIndices.length,
      cost,
    );
    final usedTargets = assignment.toSet();
    return <(int?, int?)>[
      for (var s = 0; s < sourceIndices.length; s++)
        (sourceIndices[s], targetIndices[assignment[s]]),
      for (var t = 0; t < targetIndices.length; t++)
        if (!usedTargets.contains(t)) (null, targetIndices[t]),
    ];
  }

  final assignment = solveMinCostAssignment(
    targetIndices.length,
    sourceIndices.length,
    (t, s) => cost(s, t),
  );
  final targetBySource = <int, int>{
    for (var t = 0; t < targetIndices.length; t++) assignment[t]: t,
  };
  return <(int?, int?)>[
    for (var s = 0; s < sourceIndices.length; s++)
      targetBySource.containsKey(s)
          ? (sourceIndices[s], targetIndices[targetBySource[s]!])
          : (sourceIndices[s], null),
  ];
}

double _characteristicScale(MorphShape shape, List<int> indices) {
  var maxArea = 0.0;
  var maxLen = 0.0;
  for (final index in indices) {
    final c = shape.contours[index];
    final a = c.signedArea.abs();
    if (a > maxArea) maxArea = a;
    final len = _contourLength(c.points, closed: c.isClosed);
    if (len > maxLen) maxLen = len;
  }
  if (maxArea > _energyEpsilon) return math.sqrt(maxArea);
  return maxLen > _energyEpsilon ? maxLen : 1.0;
}

typedef _ContourMetrics = ({
  (double, double) centroid,
  double length,
  double area,
  int depth,
  (double, double)? parentCentroid,
});

_ContourMetrics _contourMetrics(
  MorphShape shape,
  int index,
  double lengthScale,
) {
  final contour = shape.contours[index];
  final areaScale = lengthScale * lengthScale;
  return (
    centroid: _centroid(contour.points),
    length:
        _contourLength(contour.points, closed: contour.isClosed) / lengthScale,
    area: contour.signedArea.abs() / areaScale,
    depth: contour.depth,
    parentCentroid: contour.parent == null
        ? null
        : _centroid(shape.contours[contour.parent!].points),
  );
}

double _contourCost(_ContourMetrics source, _ContourMetrics target) {
  final centroidCost = _distance(source.centroid, target.centroid);
  final lengthCost = (source.length - target.length).abs();
  final areaCost = (source.area - target.area).abs();
  final depthCost = (source.depth - target.depth).abs();
  var parentCost = 0.0;
  if ((source.parentCentroid == null) != (target.parentCentroid == null)) {
    parentCost = 2;
  } else if (source.parentCentroid != null) {
    parentCost = _distance(source.parentCentroid!, target.parentCentroid!);
  }
  return centroidCost +
      0.35 * lengthCost +
      0.5 * areaCost +
      0.75 * depthCost +
      0.25 * parentCost;
}

(double, double) _collapsePoint(
  MorphSampledContour actual,
  MorphShape actualShape,
  MorphShape otherShape,
) {
  final actualReference = actual.parent == null
      ? actual
      : actualShape.contours[actual.parent!];
  final candidates = <MorphSampledContour>[
    for (final contour in otherShape.contours)
      if (contour.isClosed == actualReference.isClosed &&
          contour.isHole == actualReference.isHole)
        contour,
  ];
  if (candidates.isEmpty) {
    return _shapeCentroid(otherShape);
  }
  final referenceCentroid = _centroid(actualReference.points);
  candidates.sort(
    (a, b) => _distance(
      _centroid(a.points),
      referenceCentroid,
    ).compareTo(_distance(_centroid(b.points), referenceCentroid)),
  );
  return _centroid(candidates.first.points);
}

(double, double) _shapeCentroid(MorphShape shape) {
  var x = 0.0;
  var y = 0.0;
  for (final contour in shape.contours) {
    final center = _centroid(contour.points);
    x += center.$1;
    y += center.$2;
  }
  return (x / shape.contours.length, y / shape.contours.length);
}

Float64List _collapsedPoints(int length, (double, double) point) {
  final output = Float64List(length);
  for (var i = 0; i < length; i += 2) {
    output[i] = point.$1;
    output[i + 1] = point.$2;
  }
  return output;
}

_Alignment _alignOpenPair(Float64List source, Float64List target) {
  final sourceCentroid = _centroid(source);
  final targetCentroid = _centroid(target);
  final sourceEnergy = _pointEnergy(source, sourceCentroid);
  final targetEnergy = _pointEnergy(target, targetCentroid);
  if (sourceEnergy <= _energyEpsilon || targetEnergy <= _energyEpsilon) {
    return _Alignment(
      source: source,
      target: Float64List.fromList(target),
      sourceCentroid: sourceCentroid,
      targetCentroid: targetCentroid,
      similarity: const _Similarity(theta: 0, scale: 1, residual: 0),
      isDegenerateEndpoint: true,
    );
  }
  final forwardSim = _procrustesShifted(
    source,
    target,
    sourceCentroid,
    targetCentroid,
    reversed: false,
    offset: 0,
  );
  final reversedSim = _procrustesShifted(
    source,
    target,
    sourceCentroid,
    targetCentroid,
    reversed: true,
    offset: 0,
  );
  final useReversed =
      _alignmentScore(reversedSim) < _alignmentScore(forwardSim);
  return _Alignment(
    source: source,
    target: _orientedPoints(target, reversed: useReversed, offset: 0),
    sourceCentroid: sourceCentroid,
    targetCentroid: targetCentroid,
    similarity: useReversed ? reversedSim : forwardSim,
  );
}

_Alignment _alignOpenClosedPair(
  Float64List source,
  Float64List target, {
  required bool sourceIsClosed,
}) {
  final open = sourceIsClosed ? target : source;
  final closed = sourceIsClosed ? source : target;
  final openCentroid = _centroid(open);
  final closedCentroid = _centroid(closed);
  final openEnergy = _pointEnergy(open, openCentroid);
  final closedEnergy = _pointEnergy(closed, closedCentroid);
  if (openEnergy <= _energyEpsilon || closedEnergy <= _energyEpsilon) {
    final opened = _openClosedLoop(closed);
    return _Alignment(
      source: sourceIsClosed ? opened : source,
      target: sourceIsClosed ? Float64List.fromList(target) : opened,
      sourceCentroid: sourceIsClosed ? _centroid(opened) : openCentroid,
      targetCentroid: sourceIsClosed ? openCentroid : _centroid(opened),
      similarity: const _Similarity(theta: 0, scale: 1, residual: 0),
      isDegenerateEndpoint: true,
    );
  }

  final pointCount = open.length ~/ 2;
  var bestScore = double.infinity;
  var bestOffset = 0;
  var bestReversed = false;
  final useFft =
      pointCount >= _minimumFftAlignmentPointCount && _isPowerOfTwo(pointCount);

  for (final reversed in const <bool>[false, true]) {
    final shortlist = useFft
        ? _alignmentShortlist(
            _fftAlignmentScores(
              open,
              closed,
              openCentroid,
              closedCentroid,
              openEnergy,
              closedEnergy,
              reversed: reversed,
            ),
          )
        : null;
    for (var offset = 0; offset < pointCount; offset++) {
      if (shortlist != null && shortlist[offset] == 0) continue;
      final similarity = _procrustesShifted(
        open,
        closed,
        openCentroid,
        closedCentroid,
        reversed: reversed,
        offset: offset,
        precomputedSourceEnergy: openEnergy,
        precomputedTargetEnergy: closedEnergy,
      );
      final score = _alignmentScore(similarity);
      if (score < bestScore) {
        bestScore = score;
        bestOffset = offset;
        bestReversed = reversed;
      }
    }
  }

  final rotatedClosed = _orientedPoints(
    closed,
    reversed: bestReversed,
    offset: bestOffset,
  );
  final openedClosed = _openClosedLoop(rotatedClosed);
  final effectiveSource = sourceIsClosed ? openedClosed : source;
  final effectiveTarget = sourceIsClosed ? target : openedClosed;
  final srcCentroid = _centroid(effectiveSource);
  final dstCentroid = _centroid(effectiveTarget);
  final similarity = _procrustesShifted(
    effectiveSource,
    effectiveTarget,
    srcCentroid,
    dstCentroid,
    reversed: false,
    offset: 0,
  );
  return _Alignment(
    source: effectiveSource,
    target: Float64List.fromList(effectiveTarget),
    sourceCentroid: srcCentroid,
    targetCentroid: dstCentroid,
    similarity: similarity,
  );
}

/// Converts a closed loop of `N` vertices into an open `N`-vertex polyline
/// spanning the full perimeter `0..1` inclusive so `result[N-1] == result[0]`.
Float64List _openClosedLoop(Float64List closed) {
  final n = closed.length ~/ 2;
  if (n < 2) return Float64List.fromList(closed);
  final cumulative = Float64List(n + 1);
  var total = 0.0;
  for (var i = 0; i < n; i++) {
    final next = i + 1 == n ? 0 : i + 1;
    final dx = closed[2 * next] - closed[2 * i];
    final dy = closed[2 * next + 1] - closed[2 * i + 1];
    total += math.sqrt(dx * dx + dy * dy);
    cumulative[i + 1] = total;
  }
  final output = Float64List(closed.length);
  if (total <= _energyEpsilon) {
    for (var i = 0; i < n; i++) {
      output[2 * i] = closed[0];
      output[2 * i + 1] = closed[1];
    }
    return output;
  }
  final divisor = n - 1;
  var edge = 0;
  output[0] = closed[0];
  output[1] = closed[1];
  for (var i = 1; i < divisor; i++) {
    final dist = total * i / divisor;
    while (edge + 1 < n && cumulative[edge + 1] < dist) {
      edge++;
    }
    final edgeStart = cumulative[edge];
    final edgeLen = cumulative[edge + 1] - edgeStart;
    final localT = edgeLen > _energyEpsilon ? (dist - edgeStart) / edgeLen : 0;
    final next = edge + 1 == n ? 0 : edge + 1;
    output[2 * i] =
        closed[2 * edge] + (closed[2 * next] - closed[2 * edge]) * localT;
    output[2 * i + 1] =
        closed[2 * edge + 1] +
        (closed[2 * next + 1] - closed[2 * edge + 1]) * localT;
  }
  output[2 * divisor] = closed[0];
  output[2 * divisor + 1] = closed[1];
  return output;
}

_Alignment _alignClosedPair(
  Float64List source,
  Float64List target, {
  required bool allowTargetReversal,
}) {
  final sourceCentroid = _centroid(source);
  final targetCentroid = _centroid(target);
  final pointCount = source.length ~/ 2;
  final sourceEnergy = _pointEnergy(source, sourceCentroid);
  final targetEnergy = _pointEnergy(target, targetCentroid);
  if (sourceEnergy <= _energyEpsilon || targetEnergy <= _energyEpsilon) {
    return _Alignment(
      source: source,
      target: Float64List.fromList(target),
      sourceCentroid: sourceCentroid,
      targetCentroid: targetCentroid,
      similarity: const _Similarity(theta: 0, scale: 1, residual: 0),
      isDegenerateEndpoint: true,
    );
  }
  final reversed =
      allowTargetReversal &&
      _signedPolygonArea(source) * _signedPolygonArea(target) < 0;
  final shortlist =
      pointCount >= _minimumFftAlignmentPointCount && _isPowerOfTwo(pointCount)
      ? _alignmentShortlist(
          _fftAlignmentScores(
            source,
            target,
            sourceCentroid,
            targetCentroid,
            sourceEnergy,
            targetEnergy,
            reversed: reversed,
          ),
        )
      : null;
  var bestScore = double.infinity;
  var bestOffset = 0;
  var bestSimilarity = const _Similarity(theta: 0, scale: 1, residual: 0);
  for (var offset = 0; offset < pointCount; offset++) {
    if (shortlist != null && shortlist[offset] == 0) continue;
    final similarity = _procrustesShifted(
      source,
      target,
      sourceCentroid,
      targetCentroid,
      reversed: reversed,
      offset: offset,
      precomputedSourceEnergy: sourceEnergy,
      precomputedTargetEnergy: targetEnergy,
    );
    final score = _alignmentScore(similarity);
    if (score < bestScore) {
      bestScore = score;
      bestOffset = offset;
      bestSimilarity = similarity;
    }
  }
  return _Alignment(
    source: source,
    target: _orientedPoints(target, reversed: reversed, offset: bestOffset),
    sourceCentroid: sourceCentroid,
    targetCentroid: targetCentroid,
    similarity: bestSimilarity,
  );
}

Float64List _fftAlignmentScores(
  Float64List source,
  Float64List target,
  (double, double) sourceCentroid,
  (double, double) targetCentroid,
  double sourceEnergy,
  double targetEnergy, {
  required bool reversed,
}) {
  final pointCount = source.length ~/ 2;
  final sourceSpectrum = _alignmentSpectrum(source, sourceCentroid);
  final targetSpectrum = _alignmentSpectrum(target, targetCentroid);
  final correlation = Float64List(2 * pointCount);
  final scores = Float64List(pointCount);
  final targetTransform = reversed
      ? targetSpectrum.reversed
      : targetSpectrum.forward;
  for (var frequency = 0; frequency < pointCount; frequency++) {
    final index = 2 * frequency;
    final sr = sourceSpectrum.forward[index];
    final si = sourceSpectrum.forward[index + 1];
    final tr = targetTransform[index];
    final ti = targetTransform[index + 1];
    correlation[index] = sr * tr + si * ti;
    correlation[index + 1] = sr * ti - si * tr;
  }
  _fft(correlation, inverse: true);
  for (var offset = 0; offset < pointCount; offset++) {
    final index = 2 * offset;
    scores[offset] = _alignmentScore(
      _similarityFromCorrelation(
        correlation[index],
        correlation[index + 1],
        sourceEnergy,
        targetEnergy,
      ),
    );
  }
  return scores;
}

_CachedAlignmentSpectrum _alignmentSpectrum(
  Float64List points,
  (double, double) centroid,
) {
  final existing = _alignmentSpectrumCache[points];
  if (existing != null && _sameCoordinates(existing.points, points)) {
    return existing;
  }
  final spectrum = _CachedAlignmentSpectrum(points, centroid);
  _alignmentSpectrumCache[points] = spectrum;
  return spectrum;
}

bool _sameCoordinates(Float64List first, Float64List second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

Float64List _createPointSpectrum(
  Float64List points,
  (double, double) centroid, {
  required bool reversed,
}) {
  final pointCount = points.length ~/ 2;
  final spectrum = Float64List(points.length);
  for (var point = 0; point < pointCount; point++) {
    final sourcePoint = reversed ? pointCount - 1 - point : point;
    final index = 2 * point;
    final sourceIndex = 2 * sourcePoint;
    spectrum[index] = points[sourceIndex] - centroid.$1;
    spectrum[index + 1] = points[sourceIndex + 1] - centroid.$2;
  }
  _fft(spectrum, inverse: false);
  return spectrum;
}

Uint8List _alignmentShortlist(Float64List scores) {
  var bestScore = double.infinity;
  for (final score in scores) {
    if (score < bestScore) bestScore = score;
  }
  final selected = Uint8List(scores.length);
  for (var index = 0; index < scores.length; index++) {
    if (scores[index] <= bestScore + _alignmentScoreTolerance) {
      selected[index] = 1;
    }
  }
  return selected;
}

bool _isPowerOfTwo(int value) => value > 0 && (value & (value - 1)) == 0;

void _fft(Float64List values, {required bool inverse}) {
  final pointCount = values.length ~/ 2;
  for (var point = 1, reversed = 0; point < pointCount; point++) {
    var bit = pointCount >> 1;
    for (; (reversed & bit) != 0; bit >>= 1) {
      reversed ^= bit;
    }
    reversed ^= bit;
    if (point >= reversed) continue;
    final pi = 2 * point;
    final ri = 2 * reversed;
    final real = values[pi];
    final imag = values[pi + 1];
    values[pi] = values[ri];
    values[pi + 1] = values[ri + 1];
    values[ri] = real;
    values[ri + 1] = imag;
  }

  for (var length = 2; length <= pointCount; length <<= 1) {
    final angle = (inverse ? 2 : -2) * math.pi / length;
    final stepReal = math.cos(angle);
    final stepImag = math.sin(angle);
    final half = length >> 1;
    for (var start = 0; start < pointCount; start += length) {
      var twReal = 1.0;
      var twImag = 0.0;
      for (var offset = 0; offset < half; offset++) {
        final evenIdx = 2 * (start + offset);
        final oddIdx = 2 * (start + offset + half);
        final oddReal = values[oddIdx] * twReal - values[oddIdx + 1] * twImag;
        final oddImag = values[oddIdx] * twImag + values[oddIdx + 1] * twReal;
        final evenReal = values[evenIdx];
        final evenImag = values[evenIdx + 1];
        values[evenIdx] = evenReal + oddReal;
        values[evenIdx + 1] = evenImag + oddImag;
        values[oddIdx] = evenReal - oddReal;
        values[oddIdx + 1] = evenImag - oddImag;
        final nextTwReal = twReal * stepReal - twImag * stepImag;
        twImag = twReal * stepImag + twImag * stepReal;
        twReal = nextTwReal;
      }
    }
  }

  if (!inverse) return;
  for (var index = 0; index < values.length; index++) {
    values[index] /= pointCount;
  }
}

MorphPathPlanItem _createItem(
  _Alignment alignment, {
  required bool isClosed,
  required bool sourceClosed,
  required bool sourceCollapsed,
  required bool targetCollapsed,
}) {
  final pointCount = alignment.source.length ~/ 2;
  final sourceCentered = Float64List(alignment.source.length);
  final targetInSourceFrame = Float64List(alignment.target.length);
  final orientedTarget = Float64List.fromList(alignment.target);
  final similarity = alignment.similarity;
  final effectiveSourceCollapsed =
      sourceCollapsed ||
      (alignment.isDegenerateEndpoint &&
          _pointEnergy(alignment.source, alignment.sourceCentroid) <=
              _energyEpsilon);
  final effectiveTargetCollapsed =
      targetCollapsed ||
      (alignment.isDegenerateEndpoint &&
          _pointEnergy(alignment.target, alignment.targetCentroid) <=
              _energyEpsilon);
  final useSimilarity =
      !effectiveSourceCollapsed &&
      !effectiveTargetCollapsed &&
      (similarity.scale >= _minimumStableSimilarityScale ||
          similarity.residual <= _maximumDegenerateSimilarityResidual);
  final theta = useSimilarity ? similarity.theta : 0.0;
  final scale = useSimilarity ? similarity.scale : 1.0;
  final inverseCosine = math.cos(-theta);
  final inverseSine = math.sin(-theta);
  for (var i = 0; i < pointCount; i++) {
    sourceCentered[2 * i] =
        alignment.source[2 * i] - alignment.sourceCentroid.$1;
    sourceCentered[2 * i + 1] =
        alignment.source[2 * i + 1] - alignment.sourceCentroid.$2;
    final targetX = alignment.target[2 * i] - alignment.targetCentroid.$1;
    final targetY = alignment.target[2 * i + 1] - alignment.targetCentroid.$2;
    targetInSourceFrame[2 * i] =
        (targetX * inverseCosine - targetY * inverseSine) / scale;
    targetInSourceFrame[2 * i + 1] =
        (targetX * inverseSine + targetY * inverseCosine) / scale;
  }
  return MorphPathPlanItem(
    source: Float64List.fromList(alignment.source),
    sourceCentered: sourceCentered,
    targetInSourceFrame: targetInSourceFrame,
    orientedTarget: orientedTarget,
    sourceCentroid: alignment.sourceCentroid,
    targetCentroid: alignment.targetCentroid,
    theta: theta,
    logScale: math.log(scale),
    residual: similarity.residual,
    isClosed: isClosed,
    sourceClosed: sourceClosed,
    sourceCollapsed: effectiveSourceCollapsed,
    targetCollapsed: effectiveTargetCollapsed,
  );
}

/// Detects whether [items] undergo a coherent global rigid similarity
/// transform (rotation + uniform scale + translation) and locks their
/// trajectories together so multi-contour paths and multi-layer icons rotate
/// without detaching along straight chords.
void applyMorphGlobalAlignment(List<MorphPathPlanItem> items) {
  var sourceCenterX = 0.0;
  var sourceCenterY = 0.0;
  var targetCenterX = 0.0;
  var targetCenterY = 0.0;
  for (final item in items) {
    sourceCenterX += item.sourceCentroid.$1;
    sourceCenterY += item.sourceCentroid.$2;
    targetCenterX += item.targetCentroid.$1;
    targetCenterY += item.targetCentroid.$2;
  }
  final sourceCentroid = (
    sourceCenterX / items.length,
    sourceCenterY / items.length,
  );
  final targetCentroid = (
    targetCenterX / items.length,
    targetCenterY / items.length,
  );
  var dot = 0.0;
  var cross = 0.0;
  var sourceEnergy = 0.0;
  var targetEnergy = 0.0;
  for (final item in items) {
    final pointCount = item.source.length ~/ 2;
    final pointWeight = 1 / pointCount;
    for (var index = 0; index < item.source.length; index += 2) {
      final sx = item.source[index] - sourceCentroid.$1;
      final sy = item.source[index + 1] - sourceCentroid.$2;
      final tx = item.orientedTarget[index] - targetCentroid.$1;
      final ty = item.orientedTarget[index + 1] - targetCentroid.$2;
      dot += pointWeight * (sx * tx + sy * ty);
      cross += pointWeight * (sx * ty - sy * tx);
      sourceEnergy += pointWeight * (sx * sx + sy * sy);
      targetEnergy += pointWeight * (tx * tx + ty * ty);
    }
  }
  final global = _similarityFromCorrelation(
    dot,
    cross,
    sourceEnergy,
    targetEnergy,
  );
  if (global.residual >= _globalResidualThreshold) return;

  final inverseCosine = math.cos(-global.theta);
  final inverseSine = math.sin(-global.theta);
  final cosine = math.cos(global.theta);
  final sine = math.sin(global.theta);
  for (final item in items) {
    var squaredError = 0.0;
    var itemTargetEnergy = 0.0;
    for (var i = 0; i < item.source.length; i += 2) {
      final tx = item.orientedTarget[i] - item.targetCentroid.$1;
      final ty = item.orientedTarget[i + 1] - item.targetCentroid.$2;
      item.targetInSourceFrame[i] =
          (tx * inverseCosine - ty * inverseSine) / global.scale;
      item.targetInSourceFrame[i + 1] =
          (tx * inverseSine + ty * inverseCosine) / global.scale;
      final errX =
          global.scale *
              (cosine * item.sourceCentered[i] -
                  sine * item.sourceCentered[i + 1]) -
          tx;
      final errY =
          global.scale *
              (sine * item.sourceCentered[i] +
                  cosine * item.sourceCentered[i + 1]) -
          ty;
      squaredError += errX * errX + errY * errY;
      itemTargetEnergy += tx * tx + ty * ty;
    }
    item.theta = global.theta;
    item.logScale = math.log(global.scale);
    item.residual = itemTargetEnergy > _energyEpsilon
        ? math.sqrt(squaredError / itemTargetEnergy)
        : 0;
    final offsetX = item.sourceCentroid.$1 - sourceCentroid.$1;
    final offsetY = item.sourceCentroid.$2 - sourceCentroid.$2;
    final scaledCosine = math.cos(item.theta) * math.exp(item.logScale);
    final scaledSine = math.sin(item.theta) * math.exp(item.logScale);
    final rotatedX = offsetX * scaledCosine - offsetY * scaledSine - offsetX;
    final rotatedY = offsetX * scaledSine + offsetY * scaledCosine - offsetY;
    item.blockOffset = (offsetX, offsetY);
    item.blockDrift = (
      item.targetCentroid.$1 - item.sourceCentroid.$1 - rotatedX,
      item.targetCentroid.$2 - item.sourceCentroid.$2 - rotatedY,
    );
  }
}

void _interpolateItem(
  MorphPathPlanItem item,
  double t,
  Float64List output,
  Affine2D transform,
) {
  // Clamp overshoot for collapsing/emerging contours so a vanished contour
  // never inverts and pops back out past its endpoint.
  final effectiveT = (item.sourceCollapsed || item.targetCollapsed)
      ? t.clamp(0.0, 1.0).toDouble()
      : t;
  final scale = _scaleAt(item.logScale, effectiveT);
  final angle = item.theta * effectiveT;
  final cosine = math.cos(angle) * scale;
  final sine = math.sin(angle) * scale;
  late final double centerX;
  late final double centerY;
  if (item.blockOffset case final offset?) {
    final drift = item.blockDrift!;
    centerX =
        item.sourceCentroid.$1 +
        drift.$1 * effectiveT +
        (offset.$1 * cosine - offset.$2 * sine - offset.$1);
    centerY =
        item.sourceCentroid.$2 +
        drift.$2 * effectiveT +
        (offset.$1 * sine + offset.$2 * cosine - offset.$2);
  } else {
    centerX =
        item.sourceCentroid.$1 +
        (item.targetCentroid.$1 - item.sourceCentroid.$1) * effectiveT;
    centerY =
        item.sourceCentroid.$2 +
        (item.targetCentroid.$2 - item.sourceCentroid.$2) * effectiveT;
  }
  // SVG viewports normally have no shear. Fuse projection into interpolation
  // so simplification only reads projected coordinates, even for short strokes.
  final src = item.sourceCentered, dst = item.targetInSourceFrame;
  if (transform.b != 0 || transform.c != 0) {
    for (var i = 0; i < output.length; i += 2) {
      final x = src[i] + (dst[i] - src[i]) * effectiveT;
      final y = src[i + 1] + (dst[i + 1] - src[i + 1]) * effectiveT;
      final u = centerX + x * cosine - y * sine;
      final v = centerY + x * sine + y * cosine;
      output[i] = transform.a * u + transform.c * v + transform.tx;
      output[i + 1] = transform.b * u + transform.d * v + transform.ty;
    }
    return;
  }
  final a = transform.a, d = transform.d;
  final tx = transform.tx, ty = transform.ty;
  for (var i = 0; i < output.length; i += 2) {
    final x = src[i] + (dst[i] - src[i]) * effectiveT;
    final y = src[i + 1] + (dst[i + 1] - src[i + 1]) * effectiveT;
    output[i] = a * (centerX + x * cosine - y * sine) + tx;
    output[i + 1] = d * (centerY + x * sine + y * cosine) + ty;
  }
}

double _scaleAt(double logScale, double t) {
  final geometric = math.exp(logScale * t);
  if (t >= 0 && t <= 1) return geometric;
  final end = math.exp(logScale);
  if (geometric <= math.max(1.0, end)) return geometric;
  return 1 + (end - 1) * t;
}

_Similarity _procrustesShifted(
  Float64List source,
  Float64List target,
  (double, double) sourceCentroid,
  (double, double) targetCentroid, {
  required bool reversed,
  required int offset,
  double? precomputedSourceEnergy,
  double? precomputedTargetEnergy,
}) {
  var xx = 0.0;
  var xy = 0.0;
  var yx = 0.0;
  var yy = 0.0;
  final hasEnergy =
      precomputedSourceEnergy != null && precomputedTargetEnergy != null;
  var sourceEnergy = precomputedSourceEnergy ?? 0.0;
  var targetEnergy = precomputedTargetEnergy ?? 0.0;
  final pointCount = source.length ~/ 2;
  var targetPoint = reversed ? pointCount - 1 - offset : offset;
  if (hasEnergy) {
    for (var sourcePoint = 0; sourcePoint < pointCount; sourcePoint++) {
      final si = 2 * sourcePoint;
      final ti = 2 * targetPoint;
      final sx = source[si] - sourceCentroid.$1;
      final sy = source[si + 1] - sourceCentroid.$2;
      final tx = target[ti] - targetCentroid.$1;
      final ty = target[ti + 1] - targetCentroid.$2;
      xx += sx * tx;
      xy += sx * ty;
      yx += sy * tx;
      yy += sy * ty;
      if (reversed) {
        targetPoint = targetPoint == 0 ? pointCount - 1 : targetPoint - 1;
      } else {
        targetPoint = targetPoint + 1 == pointCount ? 0 : targetPoint + 1;
      }
    }
  } else {
    for (var sourcePoint = 0; sourcePoint < pointCount; sourcePoint++) {
      final si = 2 * sourcePoint;
      final ti = 2 * targetPoint;
      final sx = source[si] - sourceCentroid.$1;
      final sy = source[si + 1] - sourceCentroid.$2;
      final tx = target[ti] - targetCentroid.$1;
      final ty = target[ti + 1] - targetCentroid.$2;
      xx += sx * tx;
      xy += sx * ty;
      yx += sy * tx;
      yy += sy * ty;
      sourceEnergy += sx * sx + sy * sy;
      targetEnergy += tx * tx + ty * ty;
      if (reversed) {
        targetPoint = targetPoint == 0 ? pointCount - 1 : targetPoint - 1;
      } else {
        targetPoint = targetPoint + 1 == pointCount ? 0 : targetPoint + 1;
      }
    }
  }
  return _similarityFromCorrelation(
    xx + yy,
    xy - yx,
    sourceEnergy,
    targetEnergy,
  );
}

_Similarity _similarityFromCorrelation(
  double dot,
  double cross,
  double sourceEnergy,
  double targetEnergy,
) {
  final theta = math.atan2(cross, dot);
  final numerator = math.cos(theta) * dot + math.sin(theta) * cross;
  var scale = sourceEnergy > _energyEpsilon ? numerator / sourceEnergy : 1.0;
  if (!(scale > _minimumScale)) scale = _minimumScale;
  final squaredResidual = math.max(
    0.0,
    scale * scale * sourceEnergy - 2 * scale * numerator + targetEnergy,
  );
  final residual = targetEnergy > _energyEpsilon
      ? math.sqrt(squaredResidual / targetEnergy)
      : 0.0;
  return _Similarity(theta: theta, scale: scale, residual: residual);
}

double _alignmentScore(_Similarity similarity) =>
    similarity.residual + _rotationTieBreak * similarity.theta.abs() / math.pi;

double _pointEnergy(Float64List points, (double, double) centroid) {
  var energy = 0.0;
  for (var index = 0; index < points.length; index += 2) {
    final x = points[index] - centroid.$1;
    final y = points[index + 1] - centroid.$2;
    energy += x * x + y * y;
  }
  return energy;
}

(double, double) _centroid(Float64List points) {
  var x = 0.0;
  var y = 0.0;
  for (var i = 0; i < points.length; i += 2) {
    x += points[i];
    y += points[i + 1];
  }
  final count = points.length ~/ 2;
  return (x / count, y / count);
}

double _contourLength(Float64List points, {required bool closed}) {
  var length = 0.0;
  final pointCount = points.length ~/ 2;
  final limit = closed ? pointCount : pointCount - 1;
  for (var i = 0; i < limit; i++) {
    final next = i + 1 == pointCount ? 0 : i + 1;
    final dx = points[2 * next] - points[2 * i];
    final dy = points[2 * next + 1] - points[2 * i + 1];
    length += math.sqrt(dx * dx + dy * dy);
  }
  return length;
}

double _signedPolygonArea(Float64List points) {
  var twiceArea = 0.0;
  final pointCount = points.length ~/ 2;
  for (var point = 0; point < pointCount; point++) {
    final next = point + 1 == pointCount ? 0 : point + 1;
    twiceArea +=
        points[2 * point] * points[2 * next + 1] -
        points[2 * next] * points[2 * point + 1];
  }
  return twiceArea / 2;
}

double _distance((double, double) a, (double, double) b) {
  final dx = a.$1 - b.$1;
  final dy = a.$2 - b.$2;
  return math.sqrt(dx * dx + dy * dy);
}

Float64List _orientedPoints(
  Float64List points, {
  required bool reversed,
  required int offset,
}) {
  final pointCount = points.length ~/ 2;
  final output = Float64List(points.length);
  var sourcePoint = reversed ? pointCount - 1 - offset : offset;
  for (var targetPoint = 0; targetPoint < pointCount; targetPoint++) {
    output[2 * targetPoint] = points[2 * sourcePoint];
    output[2 * targetPoint + 1] = points[2 * sourcePoint + 1];
    if (reversed) {
      sourcePoint = sourcePoint == 0 ? pointCount - 1 : sourcePoint - 1;
    } else {
      sourcePoint = sourcePoint + 1 == pointCount ? 0 : sourcePoint + 1;
    }
  }
  return output;
}

final class _CachedAlignmentSpectrum {
  _CachedAlignmentSpectrum(Float64List points, this.centroid)
    : points = Float64List.fromList(points),
      forward = _createPointSpectrum(points, centroid, reversed: false);

  final Float64List points;
  final (double, double) centroid;
  final Float64List forward;
  Float64List? _reversed;

  Float64List get reversed =>
      _reversed ??= _createPointSpectrum(points, centroid, reversed: true);
}

final class _Alignment {
  const _Alignment({
    required this.source,
    required this.target,
    required this.sourceCentroid,
    required this.targetCentroid,
    required this.similarity,
    this.isDegenerateEndpoint = false,
  });

  final Float64List source;
  final Float64List target;
  final (double, double) sourceCentroid;
  final (double, double) targetCentroid;
  final _Similarity similarity;
  final bool isDegenerateEndpoint;
}

final class _Similarity {
  const _Similarity({
    required this.theta,
    required this.scale,
    required this.residual,
  });

  final double theta;
  final double scale;
  final double residual;
}

const _compactionEpsilonSq = 1e-18;

bool _collinearParamMatch(
  Float64List a,
  Float64List b,
  int i0,
  int i1,
  int i2,
) {
  final ax0 = a[i0], ay0 = a[i0 + 1];
  final adx = a[i2] - ax0, ady = a[i2 + 1] - ay0;
  final alenSq = adx * adx + ady * ady;

  final bx0 = b[i0], by0 = b[i0 + 1];
  final bdx = b[i2] - bx0, bdy = b[i2 + 1] - by0;
  final blenSq = bdx * bdx + bdy * bdy;

  final double u;
  if (alenSq > 1e-18) {
    final apx = a[i1] - ax0, apy = a[i1 + 1] - ay0;
    u = (apx * adx + apy * ady) / alenSq;
    if (u < 0.0 || u > 1.0) return false;
    final ex = a[i1] - (ax0 + u * adx);
    final ey = a[i1 + 1] - (ay0 + u * ady);
    if (ex * ex + ey * ey > _compactionEpsilonSq) return false;
  } else {
    final ex = a[i1] - ax0, ey = a[i1 + 1] - ay0;
    if (ex * ex + ey * ey > _compactionEpsilonSq) return false;
    if (blenSq > 1e-18) {
      final bpx = b[i1] - bx0, bpy = b[i1 + 1] - by0;
      u = (bpx * bdx + bpy * bdy) / blenSq;
      if (u < 0.0 || u > 1.0) return false;
    } else {
      u = 0.5;
    }
  }

  final bx = b[i1] - (bx0 + u * bdx);
  final by = b[i1 + 1] - (by0 + u * bdy);
  return bx * bx + by * by <= _compactionEpsilonSq;
}

MorphPathPlanItem _compactItemLinearRuns(MorphPathPlanItem item) {
  final src = item.sourceCentered;
  final dst = item.targetInSourceFrame;
  final n = src.length ~/ 2;
  final minKeep = (item.isClosed && item.sourceClosed) ? 3 : 2;
  if (n <= minKeep) return item;

  final kept = <int>[0];
  var anchor = 0;
  var cand = 1;
  while (cand < n - 1) {
    final next = cand + 1;
    var ok = true;
    for (var m = anchor + 1; m <= cand; m++) {
      if (!_collinearParamMatch(src, dst, 2 * anchor, 2 * m, 2 * next)) {
        ok = false;
        break;
      }
    }
    if (!ok) {
      kept.add(cand);
      anchor = cand;
    }
    cand = next;
  }

  // For closed loops, also check if the trailing run anchor..n-1 lies
  // collinearly on the closing edge anchor -> 0.
  var keepLast = true;
  if (item.isClosed && item.sourceClosed && kept.length >= 3) {
    var closingCollinear = true;
    for (var m = anchor + 1; m < n; m++) {
      if (!_collinearParamMatch(src, dst, 2 * anchor, 2 * m, 0)) {
        closingCollinear = false;
        break;
      }
    }
    if (closingCollinear) {
      keepLast = false;
    }
  }
  if (keepLast) {
    kept.add(n - 1);
  }
  if (kept.length >= n || kept.length < minKeep) return item;

  Float64List gather(Float64List full) {
    final out = Float64List(kept.length * 2);
    for (var i = 0; i < kept.length; i++) {
      final k = kept[i] * 2;
      out[2 * i] = full[k];
      out[2 * i + 1] = full[k + 1];
    }
    return out;
  }

  return MorphPathPlanItem(
      source: gather(item.source),
      sourceCentered: gather(src),
      targetInSourceFrame: gather(dst),
      orientedTarget: gather(item.orientedTarget),
      sourceCentroid: item.sourceCentroid,
      targetCentroid: item.targetCentroid,
      theta: item.theta,
      logScale: item.logScale,
      residual: item.residual,
      isClosed: item.isClosed,
      sourceClosed: item.sourceClosed,
      sourceCollapsed: item.sourceCollapsed,
      targetCollapsed: item.targetCollapsed,
    )
    ..blockOffset = item.blockOffset
    ..blockDrift = item.blockDrift;
}
