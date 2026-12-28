import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import 'morph_contour.dart';

// Corner-preserving arc-length resampling and filled topology analysis are
// adapted from Morphicons (MIT) and morphnext (MIT), extended to support both
// closed filled contours and open stroked contours.
const _cornerThreshold = math.pi / 8;
const _lengthEpsilon = 1e-12;
const _minimumOutlinePointCount = 64;
const _maximumOutlinePointCount = 2048;
const _samplesPerCubicSegment = 16;

const _gaussNodes = <double>[
  0.18343464249564978,
  0.525532409916329,
  0.7966664774136267,
  0.9602898564975363,
];
const _gaussWeights = <double>[
  0.362683783378362,
  0.31370664587788727,
  0.22238103445337448,
  0.10122853629037626,
];

/// Samples a single open or closed [MorphCubicContour] at [pointCount]
/// arc-length-uniform points while preserving sharp corners as anchors.
Float64List resampleMorphContour(
  MorphCubicContour contour, {
  int pointCount = 64,
}) {
  if (pointCount < 2) {
    throw ArgumentError.value(pointCount, 'pointCount', 'Must be at least 2');
  }

  final points = contour.points;
  final segmentCount = contour.segmentCount;
  final output = Float64List(2 * pointCount);
  final lengths = List<double>.filled(segmentCount, 0);
  var totalLength = 0.0;
  for (var segment = 0; segment < segmentCount; segment++) {
    final length = _segmentLength(points, segment);
    lengths[segment] = length;
    totalLength += length;
  }
  if (totalLength < _lengthEpsilon) {
    for (var i = 0; i < pointCount; i++) {
      output[2 * i] = points[0];
      output[2 * i + 1] = points[1];
    }
    return output;
  }

  if (contour.isClosed) {
    _resampleClosed(points, lengths, segmentCount, pointCount, output);
  } else {
    _resampleOpen(points, lengths, segmentCount, pointCount, output);
  }
  return output;
}

void _resampleClosed(
  Float64List points,
  List<double> lengths,
  int segmentCount,
  int pointCount,
  Float64List output,
) {
  final corners = _detectCorners(
    points,
    lengths,
    segmentCount,
    _cornerThreshold,
    closed: true,
    maxCorners: pointCount,
  );
  final anchors = corners.isEmpty ? <int>[0] : corners;

  final runs = <(int, int)>[
    for (var i = 0; i < anchors.length; i++)
      (
        anchors[i],
        i + 1 < anchors.length ? anchors[i + 1] : anchors.first + segmentCount,
      ),
  ];
  final runLengths = <double>[
    for (final (start, end) in runs)
      _sumWrapped(lengths, start, end, segmentCount),
  ];
  final counts = _apportionIntervals(runLengths, pointCount);

  final writeIndex = _sampleRuns(
    points,
    lengths,
    runs,
    runLengths,
    counts,
    output,
  );
  if (writeIndex != pointCount) {
    throw StateError('Sampler wrote $writeIndex of $pointCount points');
  }
}

int _sampleRuns(
  Float64List points,
  List<double> lengths,
  List<(int, int)> runs,
  List<double> runLengths,
  List<int> counts,
  Float64List output,
) {
  final segmentCount = lengths.length;
  var writeIndex = 0;
  for (var runIndex = 0; runIndex < runs.length; runIndex++) {
    final (start, end) = runs[runIndex];
    final intervalCount = counts[runIndex];
    final runLength = runLengths[runIndex];
    final pointOffset = 6 * (start % segmentCount);
    output[2 * writeIndex] = points[pointOffset];
    output[2 * writeIndex + 1] = points[pointOffset + 1];
    writeIndex++;

    var segment = start;
    var lastSegment = -1;
    var linear = false;
    var lastT = 0.0;
    var accumulated = 0.0;
    for (var interval = 1; interval < intervalCount; interval++) {
      final target = runLength * interval / intervalCount;
      while (segment < end - 1 &&
          accumulated + lengths[segment % segmentCount] < target) {
        accumulated += lengths[segment % segmentCount];
        segment++;
      }
      final wrappedSegment = segment % segmentCount;
      if (wrappedSegment != lastSegment) {
        lastSegment = wrappedSegment;
        linear = _isElevatedLine(points, wrappedSegment);
        lastT = 0.0;
      }
      final segmentLength = lengths[wrappedSegment];
      final distance = target - accumulated;
      final t = segmentLength <= _lengthEpsilon
          ? 0.0
          : linear
          ? (distance / segmentLength).clamp(0.0, 1.0)
          : _invertArcLength(
              points,
              wrappedSegment,
              distance,
              segmentLength,
              minT: lastT,
            );
      lastT = t;
      _writePoint(points, wrappedSegment, t, output, 2 * writeIndex);
      writeIndex++;
    }
  }
  return writeIndex;
}

void _resampleOpen(
  Float64List points,
  List<double> lengths,
  int segmentCount,
  int pointCount,
  Float64List output,
) {
  final totalIntervals = pointCount - 1;
  final interiorCorners = _detectCorners(
    points,
    lengths,
    segmentCount,
    _cornerThreshold,
    closed: false,
    maxCorners: math.max(0, totalIntervals - 1),
  );
  final anchors = <int>[0, ...interiorCorners, segmentCount];
  final runs = <(int, int)>[
    for (var i = 0; i + 1 < anchors.length; i++) (anchors[i], anchors[i + 1]),
  ];
  final runLengths = <double>[
    for (final (start, end) in runs) _sumRange(lengths, start, end),
  ];
  final counts = _apportionIntervals(runLengths, totalIntervals);

  var writeIndex = _sampleRuns(
    points,
    lengths,
    runs,
    runLengths,
    counts,
    output,
  );

  final endOffset = 6 * segmentCount;
  output[2 * writeIndex] = points[endOffset];
  output[2 * writeIndex + 1] = points[endOffset + 1];
  writeIndex++;

  if (writeIndex != pointCount) {
    throw StateError('Open sampler wrote $writeIndex of $pointCount points');
  }
}

/// Samples [contours] into a topology-normalized [MorphShape].
///
/// When [pointCount] is omitted, each contour receives a power-of-two sample
/// count scaled to its segment count (between 64 and 2048), enabling O(n log n)
/// FFT circular alignment on closed contours.
MorphShape sampleMorphContours(
  List<MorphCubicContour> contours, {
  int? pointCount,
  FillRule2D fillRule = FillRule2D.nonZero,
}) {
  if (contours.isEmpty) {
    return MorphShape(const <MorphSampledContour>[], fillRule: fillRule);
  }
  final counts = pointCount != null
      ? List<int>.filled(contours.length, pointCount)
      : <int>[for (final contour in contours) _adaptivePointCount(contour)];
  return sampleMorphContoursWithPointCounts(
    contours,
    pointCounts: counts,
    fillRule: fillRule,
  );
}

/// Samples each cubic contour with its own explicit point cardinality.
MorphShape sampleMorphContoursWithPointCounts(
  List<MorphCubicContour> contours, {
  required List<int> pointCounts,
  FillRule2D fillRule = FillRule2D.nonZero,
}) {
  if (pointCounts.length != contours.length) {
    throw ArgumentError.value(
      pointCounts.length,
      'pointCounts.length',
      'Must match contours.length',
    );
  }
  return sampledMorphShapeFromBuffers(
    <Float64List>[
      for (var i = 0; i < contours.length; i++)
        resampleMorphContour(contours[i], pointCount: pointCounts[i]),
    ],
    isClosed: <bool>[for (final contour in contours) contour.isClosed],
    fillRule: fillRule,
    exactContours: contours,
  );
}

int _adaptivePointCount(MorphCubicContour contour) {
  final required = contour.segmentCount * _samplesPerCubicSegment;
  var pointCount = _minimumOutlinePointCount;
  while (pointCount < required && pointCount < _maximumOutlinePointCount) {
    pointCount *= 2;
  }
  return pointCount;
}

/// Builds a topology-normalized [MorphShape] from already sampled point buffers
/// (used both by [sampleMorphContours] and by mid-flight animation snapshots).
MorphShape sampledMorphShapeFromBuffers(
  List<Float64List> pointBuffers, {
  required List<bool> isClosed,
  FillRule2D fillRule = FillRule2D.nonZero,
  List<MorphCubicContour>? exactContours,
}) {
  if (pointBuffers.length != isClosed.length) {
    throw ArgumentError(
      'pointBuffers.length (${pointBuffers.length}) must match '
      'isClosed.length (${isClosed.length})',
    );
  }
  if (exactContours != null && exactContours.length != pointBuffers.length) {
    throw const FormatException('Exact and sampled contour counts differ');
  }
  if (pointBuffers.isEmpty) {
    return MorphShape(const <MorphSampledContour>[], fillRule: fillRule);
  }

  // A single contour has no nesting or sorting. Preserve the same canonical
  // winding for sampled points and exact cubics under either fill rule.
  if (pointBuffers.length == 1) {
    final points = pointBuffers.single;
    if (points.length < 4 || points.length.isOdd) {
      throw const FormatException('Invalid sampled point buffer');
    }
    final closed = isClosed.single;
    final area = closed ? _signedPolygonArea(points) : 0.0;
    final reverse = area < 0;
    return MorphShape(
      [
        MorphSampledContour(
          reverse ? _reversedClosedBuffer(points) : points,
          isClosed: closed,
          signedArea: reverse ? -area : area,
          depth: 0,
          parent: null,
        ),
      ],
      exactContours: reverse && exactContours != null
          ? [_reversedCubicContour(exactContours.single)]
          : exactContours,
      fillRule: fillRule,
    );
  }

  final sampled = <Float64List>[];
  for (final points in pointBuffers) {
    if (points.length < 4 || points.length.isOdd) {
      throw const FormatException('Invalid sampled point buffer');
    }
    for (var i = 0; i < points.length; i++) {
      if (!points[i].isFinite) {
        throw const FormatException('Non-finite sampled point buffer');
      }
    }
    sampled.add(points); // MorphSampledContour copies on construction.
  }

  final closedIndices = <int>[];
  final openIndices = <int>[];
  for (var i = 0; i < sampled.length; i++) {
    if (isClosed[i]) {
      closedIndices.add(i);
    } else {
      openIndices.add(i);
    }
  }

  final resultContours = <MorphSampledContour>[];
  final resultExact = exactContours == null ? null : <MorphCubicContour>[];

  // Analyze filled topology strictly over closed contours.
  if (closedIndices.isNotEmpty) {
    final closedCount = closedIndices.length;
    final closedPoints = <Float64List>[
      for (final idx in closedIndices) sampled[idx],
    ];
    final closedExact = exactContours == null
        ? null
        : <MorphCubicContour>[
            for (final idx in closedIndices) exactContours[idx],
          ];
    final areas = <double>[
      for (final pts in closedPoints) _signedPolygonArea(pts),
    ];
    final minX = Float64List(closedCount);
    final minY = Float64List(closedCount);
    final maxX = Float64List(closedCount);
    final maxY = Float64List(closedCount);
    for (var i = 0; i < closedCount; i++) {
      final pts = closedPoints[i];
      var lx = double.infinity, ly = double.infinity;
      var rx = double.negativeInfinity, ry = double.negativeInfinity;
      for (var k = 0; k < pts.length; k += 2) {
        final x = pts[k], y = pts[k + 1];
        if (x < lx) lx = x;
        if (x > rx) rx = x;
        if (y < ly) ly = y;
        if (y > ry) ry = y;
      }
      minX[i] = lx;
      minY[i] = ly;
      maxX[i] = rx;
      maxY[i] = ry;
    }

    final parents = List<int?>.filled(closedCount, null);
    for (var child = 0; child < closedCount; child++) {
      int? parent;
      for (var candidate = 0; candidate < closedCount; candidate++) {
        if (candidate == child ||
            areas[candidate].abs() <= areas[child].abs()) {
          continue;
        }
        // Reject disjoint bounding boxes in O(1) before ray-casting.
        if (maxX[candidate] < minX[child] ||
            minX[candidate] > maxX[child] ||
            maxY[candidate] < minY[child] ||
            minY[candidate] > maxY[child]) {
          continue;
        }
        if (!_polygonContainsAnyVertex(
          closedPoints[candidate],
          closedPoints[child],
        )) {
          continue;
        }
        if (parent == null || areas[candidate].abs() < areas[parent].abs()) {
          parent = candidate;
        }
      }
      parents[child] = parent;
    }

    final depths = List<int>.filled(closedCount, -1);
    int depthOf(int index, Set<int> active) {
      final known = depths[index];
      if (known >= 0) return known;
      if (!active.add(index)) {
        throw const FormatException('Cyclic contour topology');
      }
      final parent = parents[index];
      final depth = parent == null ? 0 : depthOf(parent, active) + 1;
      active.remove(index);
      return depths[index] = depth;
    }

    for (var i = 0; i < closedCount; i++) {
      depthOf(i, <int>{});
    }

    final holes = List<bool>.filled(closedCount, false);
    if (fillRule == FillRule2D.evenOdd) {
      for (var i = 0; i < closedCount; i++) {
        holes[i] = depths[i].isOdd;
      }
    } else {
      final insideWindings = List<int?>.filled(closedCount, null);
      int insideWinding(int index) {
        final known = insideWindings[index];
        if (known != null) return known;
        final parent = parents[index];
        final outside = parent == null ? 0 : insideWinding(parent);
        final sign = areas[index] > _lengthEpsilon
            ? 1
            : areas[index] < -_lengthEpsilon
            ? -1
            : 0;
        final inside = outside + sign;
        holes[index] = outside != 0 && inside == 0;
        insideWindings[index] = inside;
        return inside;
      }

      for (var i = 0; i < closedCount; i++) {
        insideWinding(i);
      }
    }

    late final List<bool> reversed;
    if (fillRule == FillRule2D.nonZero) {
      // Canonicalize each spatially disjoint root tree independently so
      // unrelated CW/CCW islands in one nonZero path never morph inside-out
      // while overlapping root subpaths still preserve their relative winding.
      final rootOf = List<int>.filled(closedCount, 0);
      for (var i = 0; i < closedCount; i++) {
        var r = i;
        while (parents[r] != null) {
          r = parents[r]!;
        }
        rootOf[i] = r;
      }
      final roots = <int>[
        for (var i = 0; i < closedCount; i++)
          if (parents[i] == null) i,
      ];
      final rootReverse = List<bool>.filled(closedCount, false);
      final visited = List<bool>.filled(roots.length, false);
      for (var rIdx = 0; rIdx < roots.length; rIdx++) {
        if (visited[rIdx]) continue;
        visited[rIdx] = true;
        final component = <int>[rIdx];
        for (var head = 0; head < component.length; head++) {
          final a = roots[component[head]];
          for (var other = 0; other < roots.length; other++) {
            if (visited[other]) continue;
            final b = roots[other];
            if (maxX[a] >= minX[b] &&
                minX[a] <= maxX[b] &&
                maxY[a] >= minY[b] &&
                minY[a] <= maxY[b]) {
              visited[other] = true;
              component.add(other);
            }
          }
        }
        var reference = roots[component.first];
        for (var k = 1; k < component.length; k++) {
          final candidate = roots[component[k]];
          if (areas[candidate].abs() > areas[reference].abs()) {
            reference = candidate;
          }
        }
        final flip = areas[reference] < 0;
        for (final member in component) {
          rootReverse[roots[member]] = flip;
        }
      }
      reversed = List<bool>.generate(
        closedCount,
        (index) => rootReverse[rootOf[index]],
      );
    } else {
      reversed = List<bool>.generate(closedCount, (index) {
        final area = areas[index];
        return holes[index] ? area > 0 : area < 0;
      });
    }

    final canonicalSampled = <Float64List>[
      for (var i = 0; i < closedCount; i++)
        reversed[i] ? _reversedClosedBuffer(closedPoints[i]) : closedPoints[i],
    ];
    final canonicalAreas = <double>[
      for (var i = 0; i < closedCount; i++) reversed[i] ? -areas[i] : areas[i],
    ];
    final canonicalExact = closedExact == null
        ? null
        : <MorphCubicContour>[
            for (var i = 0; i < closedCount; i++)
              reversed[i]
                  ? _reversedCubicContour(closedExact[i])
                  : closedExact[i],
          ];

    final order = List<int>.generate(closedCount, (index) => index)
      ..sort((a, b) {
        var comparison = depths[a].compareTo(depths[b]);
        if (comparison != 0) return comparison;
        comparison = canonicalAreas[b].abs().compareTo(canonicalAreas[a].abs());
        if (comparison != 0) return comparison;
        return _comparePointBuffers(canonicalSampled[a], canonicalSampled[b]);
      });
    final remapped = List<int>.filled(closedCount, 0);
    for (var newIndex = 0; newIndex < closedCount; newIndex++) {
      remapped[order[newIndex]] = newIndex;
    }

    for (final oldIndex in order) {
      resultContours.add(
        MorphSampledContour(
          canonicalSampled[oldIndex],
          isClosed: true,
          signedArea: canonicalAreas[oldIndex],
          depth: depths[oldIndex],
          parent: parents[oldIndex] == null
              ? null
              : remapped[parents[oldIndex]!],
          isHole: holes[oldIndex],
        ),
      );
      if (canonicalExact != null) {
        resultExact!.add(canonicalExact[oldIndex]);
      }
    }
  }

  // Append open contours in deterministic length-descending order.
  if (openIndices.isNotEmpty) {
    final openLengths = <int, double>{
      for (final idx in openIndices) idx: _polylineLength(sampled[idx]),
    };
    openIndices.sort((a, b) {
      final cmp = openLengths[b]!.compareTo(openLengths[a]!);
      if (cmp != 0) return cmp;
      return _comparePointBuffers(sampled[a], sampled[b]);
    });
    for (final idx in openIndices) {
      resultContours.add(
        MorphSampledContour(
          sampled[idx],
          isClosed: false,
          signedArea: 0.0,
          depth: 0,
          parent: null,
          isHole: false,
        ),
      );
      if (exactContours != null) {
        resultExact!.add(exactContours[idx]);
      }
    }
  }

  return MorphShape(
    resultContours,
    exactContours: resultExact,
    fillRule: fillRule,
  );
}

Float64List _reversedClosedBuffer(Float64List points) {
  final pointCount = points.length ~/ 2;
  final reversed = Float64List(points.length)
    ..[0] = points[0]
    ..[1] = points[1];
  for (var point = 1; point < pointCount; point++) {
    final source = pointCount - point;
    reversed[2 * point] = points[2 * source];
    reversed[2 * point + 1] = points[2 * source + 1];
  }
  return reversed;
}

MorphCubicContour _reversedCubicContour(MorphCubicContour contour) {
  final source = contour.points;
  final reversed = Float64List(source.length)
    ..[0] = source[0]
    ..[1] = source[1];
  var target = 2;
  for (var segment = contour.segmentCount - 1; segment >= 0; segment--) {
    final offset = 6 * segment;
    reversed[target++] = source[offset + 4];
    reversed[target++] = source[offset + 5];
    reversed[target++] = source[offset + 2];
    reversed[target++] = source[offset + 3];
    reversed[target++] = source[offset];
    reversed[target++] = source[offset + 1];
  }
  return MorphCubicContour(reversed, isClosed: contour.isClosed);
}

double _speed(Float64List points, int segment, double t) {
  final offset = 6 * segment;
  final u = 1 - t;
  final c0 = 3 * u * u;
  final c1 = 6 * u * t;
  final c2 = 3 * t * t;
  final dx =
      c0 * (points[offset + 2] - points[offset]) +
      c1 * (points[offset + 4] - points[offset + 2]) +
      c2 * (points[offset + 6] - points[offset + 4]);
  final dy =
      c0 * (points[offset + 3] - points[offset + 1]) +
      c1 * (points[offset + 5] - points[offset + 3]) +
      c2 * (points[offset + 7] - points[offset + 5]);
  return math.sqrt(dx * dx + dy * dy);
}

double _segmentLength(Float64List points, int segment, [double end = 1]) {
  final half = end / 2;
  var sum = 0.0;
  for (var i = 0; i < _gaussNodes.length; i++) {
    sum +=
        _gaussWeights[i] *
        (_speed(points, segment, half + half * _gaussNodes[i]) +
            _speed(points, segment, half - half * _gaussNodes[i]));
  }
  return sum * half;
}

void _writePoint(
  Float64List points,
  int segment,
  double t,
  Float64List output,
  int outputOffset,
) {
  final offset = 6 * segment;
  final u = 1 - t;
  final b0 = u * u * u;
  final b1 = 3 * u * u * t;
  final b2 = 3 * u * t * t;
  final b3 = t * t * t;
  output[outputOffset] =
      b0 * points[offset] +
      b1 * points[offset + 2] +
      b2 * points[offset + 4] +
      b3 * points[offset + 6];
  output[outputOffset + 1] =
      b0 * points[offset + 1] +
      b1 * points[offset + 3] +
      b2 * points[offset + 5] +
      b3 * points[offset + 7];
}

(double, double)? _tangent(
  Float64List points,
  int segment, {
  required bool atEnd,
}) {
  final offset = 6 * segment;
  final base = atEnd ? offset + 6 : offset;
  final candidates = atEnd ? const <int>[4, 2, 0] : const <int>[2, 4, 6];
  for (final candidate in candidates) {
    final dx = atEnd
        ? points[base] - points[offset + candidate]
        : points[offset + candidate] - points[base];
    final dy = atEnd
        ? points[base + 1] - points[offset + candidate + 1]
        : points[offset + candidate + 1] - points[base + 1];
    if (dx * dx + dy * dy > 1e-18) {
      return (dx, dy);
    }
  }
  return null;
}

List<int> _detectCorners(
  Float64List points,
  List<double> lengths,
  int segmentCount,
  double threshold, {
  required bool closed,
  required int maxCorners,
}) {
  if (maxCorners <= 0) return const <int>[];
  final active = <int>[
    for (var segment = 0; segment < segmentCount; segment++)
      if (lengths[segment] > 1e-9) segment,
  ];
  if (active.length < 2) return const <int>[];

  final scored = <(int, double)>[];
  void testJoint(int previous, int next) {
    final incoming = _tangent(points, previous, atEnd: true);
    final outgoing = _tangent(points, next, atEnd: false);
    if (incoming == null || outgoing == null) return;
    final angle = math
        .atan2(
          incoming.$1 * outgoing.$2 - incoming.$2 * outgoing.$1,
          incoming.$1 * outgoing.$1 + incoming.$2 * outgoing.$2,
        )
        .abs();
    if (angle > threshold) {
      scored.add((next, angle));
    }
  }

  for (var i = 0; i + 1 < active.length; i++) {
    testJoint(active[i], active[i + 1]);
  }
  if (closed) {
    testJoint(active.last, active.first);
  }

  if (scored.length > maxCorners) {
    // Keep the sharpest corners so complex SVGs never fail resampling.
    scored.sort((a, b) {
      final cmp = b.$2.compareTo(a.$2);
      return cmp != 0 ? cmp : a.$1.compareTo(b.$1);
    });
    scored.length = maxCorners;
  }

  final indices = <int>[for (final entry in scored) entry.$1]..sort();
  return indices;
}

double _sumWrapped(List<double> values, int start, int end, int modulus) {
  var sum = 0.0;
  for (var i = start; i < end; i++) {
    sum += values[i % modulus];
  }
  return sum;
}

double _sumRange(List<double> values, int start, int end) {
  var sum = 0.0;
  for (var i = start; i < end; i++) {
    sum += values[i];
  }
  return sum;
}

List<int> _apportionIntervals(List<double> lengths, int intervalCount) {
  if (lengths.length > intervalCount) {
    throw StateError(
      '$intervalCount intervals cannot retain ${lengths.length} runs',
    );
  }
  final total = lengths.fold<double>(0, (sum, length) => sum + length);
  if (total <= _lengthEpsilon) {
    final base = intervalCount ~/ lengths.length;
    final rem = intervalCount % lengths.length;
    return <int>[
      for (var i = 0; i < lengths.length; i++) base + (i < rem ? 1 : 0),
    ];
  }
  final ideals = <double>[
    for (final length in lengths) intervalCount * length / total,
  ];
  final counts = <int>[for (final ideal in ideals) math.max(1, ideal.floor())];
  var remaining =
      intervalCount - counts.fold<int>(0, (sum, count) => sum + count);
  if (remaining > 0) {
    final order = List<int>.generate(lengths.length, (index) => index)
      ..sort((a, b) {
        final fractionA = ((ideals[a] - ideals[a].floor()) * 1e9).round();
        final fractionB = ((ideals[b] - ideals[b].floor()) * 1e9).round();
        final comparison = fractionB.compareTo(fractionA);
        return comparison == 0 ? a.compareTo(b) : comparison;
      });
    for (var i = 0; i < remaining; i++) {
      counts[order[i % order.length]]++;
    }
  }
  while (remaining < 0) {
    var largest = 0;
    for (var i = 1; i < counts.length; i++) {
      if (counts[i] > counts[largest]) largest = i;
    }
    if (counts[largest] <= 1) {
      throw StateError('Unable to apportion $intervalCount intervals');
    }
    counts[largest]--;
    remaining++;
  }
  return counts;
}

// Only cubics elevated from lines have these uniformly spaced controls.
// Collinearity alone does not imply constant speed. Allow a tiny relative
// tolerance so reversing a line contour does not fall off this fast path due
// to 1-ULP floating-point rounding.
bool _isElevatedLine(Float64List points, int segment) {
  final i = 6 * segment;
  final x = points[i], y = points[i + 1];
  final dx = points[i + 6] - x, dy = points[i + 7] - y;
  final tol = 1e-9 * (dx.abs() + dy.abs()) + 1e-12;
  return (points[i + 2] - (x + dx / 3)).abs() <= tol &&
      (points[i + 3] - (y + dy / 3)).abs() <= tol &&
      (points[i + 4] - (x + 2 * dx / 3)).abs() <= tol &&
      (points[i + 5] - (y + 2 * dy / 3)).abs() <= tol;
}

double _invertArcLength(
  Float64List points,
  int segment,
  double target,
  double segmentLength, {
  double minT = 0.0,
}) {
  if (target <= 0) return 0;
  if (target >= segmentLength) return 1;
  var lower = minT.clamp(0.0, 1.0);
  var upper = 1.0;
  var t = math.max(lower, target / segmentLength);
  if (t >= upper) t = 0.5 * (lower + upper);
  for (var iteration = 0; iteration < 12; iteration++) {
    final difference = _segmentLength(points, segment, t) - target;
    if (difference.abs() < 1e-10 * segmentLength + 1e-14) break;
    if (difference > 0) {
      upper = t;
    } else {
      lower = t;
    }
    final speed = _speed(points, segment, t);
    var next = speed > 1e-12 ? t - difference / speed : (lower + upper) / 2;
    if (!(next > lower && next < upper)) {
      next = (lower + upper) / 2;
    }
    t = next;
  }
  return t;
}

double _signedPolygonArea(Float64List points) {
  var twiceArea = 0.0;
  final pointCount = points.length ~/ 2;
  for (var i = 0; i < pointCount; i++) {
    final next = i + 1 == pointCount ? 0 : i + 1;
    twiceArea +=
        points[2 * i] * points[2 * next + 1] -
        points[2 * next] * points[2 * i + 1];
  }
  return twiceArea / 2;
}

double _polylineLength(Float64List points) {
  var length = 0.0;
  final pointCount = points.length ~/ 2;
  for (var i = 0; i + 1 < pointCount; i++) {
    final dx = points[2 * (i + 1)] - points[2 * i];
    final dy = points[2 * (i + 1) + 1] - points[2 * i + 1];
    length += math.sqrt(dx * dx + dy * dy);
  }
  return length;
}

/// Checks whether [outer] contains [inner] by testing vertex 0 first and
/// sampling a fallback vertex if vertex 0 touches the boundary.
bool _polygonContainsAnyVertex(Float64List outer, Float64List inner) {
  final x0 = inner[0];
  final y0 = inner[1];
  if (!_pointOnPolygonBoundary(outer, x0, y0)) {
    return _polygonContains(outer, x0, y0);
  }
  final count = inner.length ~/ 2;
  final step = math.max(1, count ~/ 8);
  for (var i = step; i < count; i += step) {
    final x = inner[2 * i];
    final y = inner[2 * i + 1];
    if (!_pointOnPolygonBoundary(outer, x, y)) {
      return _polygonContains(outer, x, y);
    }
  }
  return _polygonContains(outer, x0, y0);
}

bool _pointOnPolygonBoundary(Float64List polygon, double x, double y) {
  final pointCount = polygon.length ~/ 2;
  for (var i = 0, prev = pointCount - 1; i < pointCount; prev = i++) {
    if (_pointOnSegment(
      x,
      y,
      polygon[2 * prev],
      polygon[2 * prev + 1],
      polygon[2 * i],
      polygon[2 * i + 1],
    )) {
      return true;
    }
  }
  return false;
}

bool _polygonContains(Float64List polygon, double x, double y) {
  var inside = false;
  final pointCount = polygon.length ~/ 2;
  for (var i = 0, previous = pointCount - 1; i < pointCount; previous = i++) {
    final x0 = polygon[2 * previous];
    final y0 = polygon[2 * previous + 1];
    final x1 = polygon[2 * i];
    final y1 = polygon[2 * i + 1];
    if (_pointOnSegment(x, y, x0, y0, x1, y1)) return true;
    if ((y1 > y) != (y0 > y) && x < (x0 - x1) * (y - y1) / (y0 - y1) + x1) {
      inside = !inside;
    }
  }
  return inside;
}

bool _pointOnSegment(
  double x,
  double y,
  double x0,
  double y0,
  double x1,
  double y1,
) {
  final cross = (x - x0) * (y1 - y0) - (y - y0) * (x1 - x0);
  if (cross.abs() > 1e-12) return false;
  final dot = (x - x0) * (x - x1) + (y - y0) * (y - y1);
  return dot <= 1e-12;
}

int _comparePointBuffers(Float64List a, Float64List b) {
  final commonLength = math.min(a.length, b.length);
  for (var i = 0; i < commonLength; i++) {
    final comparison = a[i].compareTo(b[i]);
    if (comparison != 0) return comparison;
  }
  return a.length.compareTo(b.length);
}
