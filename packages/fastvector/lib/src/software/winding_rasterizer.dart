import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import '../geometry/raster_geometry.dart';
import 'scanline_rasterizer.dart';

/// Scan convert an unresolved outline directly to coverage. In particular,
/// the number of intersections is not a storage requirement. Scratch is
/// proportional to the input edges and one clipped row, plus the output RLE.
void rasterizeWinding(
  PolyPath path,
  bool evenOdd,
  RleSpans out,
  int x0,
  int y0,
  int x1,
  int y1,
) {
  out.clear();
  if (x0 >= x1 || y0 >= y1) return;

  // Canonicalize before merging. Opposite traversals of exactly the same
  // segment cancel, and a repeated contour costs only one set of crossings.
  final weights = <(double, double, double, double), int>{};
  for (var k = 0; k < path.contourCount; k++) {
    final start = path.contourStart[k], end = path.contourEnd[k];
    if (end - start < 3) continue;
    // Include the closing edge even for open subpaths.
    var ax = _snap(path.vx[end - 1]), ay = _snap(path.vy[end - 1]);
    for (var i = start; i < end; i++) {
      final bx = _snap(path.vx[i]), by = _snap(path.vy[i]);
      // Sweep left to right. Crossings beyond the right clip cannot
      // contribute. Project edges entirely to the left onto the boundary
      // to keep their incoming winding without sorting their intersections.
      if (ay != by &&
          math.max(ay, by) > y0 &&
          math.min(ay, by) < y1 &&
          math.min(ax, bx) < x1) {
        final down = ay < by;
        final outside = math.max(ax, bx) <= x0;
        final u = outside ? x0.toDouble() : ax;
        final v = outside ? x0.toDouble() : bx;
        final key = down ? (u, ay, v, by) : (v, by, u, ay);
        weights[key] = (weights[key] ?? 0) + (down ? 1 : -1);
      }
      ax = bx;
      ay = by;
    }
  }
  final edges = <_Edge>[];
  weights.forEach((key, weight) {
    if (evenOdd ? weight.isOdd : weight != 0) {
      edges.add(_Edge(key.$1, key.$2, key.$3, key.$4, weight));
    }
  });
  if (edges.isEmpty) return;
  edges.sort((a, b) => a.y0.compareTo(b.y0));

  final row = _Row(x0, x1);
  final active = <_Edge>[];
  var next = 0;
  var pendingRow = -1;
  var y = math.max(y0.toDouble(), edges.first.y0);
  while (y < y1) {
    active.removeWhere((e) => e.y1 <= y);
    while (next < edges.length && edges[next].y0 <= y) {
      active.add(edges[next++]);
    }
    if (active.isEmpty) {
      if (next == edges.length) break;
      y = edges[next].y0;
      continue;
    }

    // Between vertices the active set is constant. Break at row boundaries
    // too, so all pieces contributing to a pixel round together exactly once.
    final pixelY = y.floor();
    if (pixelY != pendingRow) {
      if (pendingRow >= 0) row.emit(out, pendingRow);
      pendingRow = pixelY;
    }
    var bottom = pixelY + 1.0;
    if (next < edges.length) bottom = math.min(bottom, edges[next].y0);
    for (final edge in active) {
      bottom = math.min(bottom, edge.y1);
    }
    row.integrate(active, evenOdd, y, bottom);
    y = bottom;
  }
  if (pendingRow >= 0) row.emit(out, pendingRow);
}

// Use the same 24.8 device grid as the regular scan converter. Keep
// intersections in double precision until the final coverage conversion.
double _snap(double v) => v.isFinite ? (v * 256).roundToDouble() / 256 : 0;

final class _Edge {
  _Edge(this.x0, this.y0, this.x1, this.y1, this.weight);

  final double x0, y0, x1, y1;
  final int weight;
  double at(double y) => y == y1 ? x1 : x0 + (x1 - x0) * ((y - y0) / (y1 - y0));

  double topX = 0, bottomX = 0;
  double since = 0;
  int before = 0;

  static int compare(_Edge a, _Edge b) {
    if (a.topX != b.topX) return a.topX.compareTo(b.topX);
    return a.bottomX.compareTo(b.bottomX);
  }
}

final class _Row {
  _Row(this.left, this.right) : delta = Float64List(right - left + 1);

  final int left, right;
  final Float64List delta;

  void integrate(List<_Edge> edges, bool evenOdd, double top, double bottom) {
    for (final e in edges) {
      e.topX = e.at(top);
      e.bottomX = e.at(bottom);
      e.since = top;
    }
    edges.sort(_Edge.compare);
    var winding = 0;
    var ordered = true;
    var last = double.negativeInfinity;
    for (final e in edges) {
      e.before = winding;
      winding += e.weight;
      if (e.bottomX < last) ordered = false;
      last = e.bottomX;
    }
    if (!ordered) _crossings(edges, evenOdd, top, bottom);
    for (final e in edges) {
      _finish(e, evenOdd, bottom);
    }
  }

  // Only neighbors can exchange order next. Store at most one pending
  // crossing per gap. Only the edges exchanging order at an event need
  // their incoming winding recomputed.
  void _crossings(List<_Edge> edges, bool evenOdd, double top, double bottom) {
    final times = Float64List(edges.length)
      ..fillRange(0, edges.length, double.infinity);
    final pending = SplayTreeSet<int>((i, j) {
      final cmp = times[i].compareTo(times[j]);
      return cmp != 0 ? cmp : i.compareTo(j);
    });

    void schedule(int i) {
      if (i < 0 || i + 1 >= edges.length) return;
      if (times[i].isFinite) pending.remove(i);
      final a = edges[i], b = edges[i + 1];
      final end = a.bottomX - b.bottomX;
      if (end <= 0) {
        times[i] = double.infinity;
        return;
      }
      final start = b.topX - a.topX;
      times[i] = top + (bottom - top) * (start / (start + end));
      pending.add(i);
    }

    for (var i = 0; i + 1 < edges.length; i++) {
      schedule(i);
    }
    var y = top;
    while (pending.isNotEmpty) {
      final i = pending.first;
      // A fan of n edges through one point has n(n-1)/2 inversions.
      // Reverse a whole run of simultaneous adjacent crossings at once.
      // Every scheduled pair is strictly inverted at the bottom.
      var end = i + 1;
      while (end + 1 < edges.length && times[end] == times[i]) {
        end++;
      }
      y = math.max(y, times[i]);
      var winding = edges[i].before;
      for (var a = i, b = end; a < b; a++, b--) {
        final tmp = edges[a];
        edges[a] = edges[b];
        edges[b] = tmp;
      }
      for (var j = i; j <= end; j++) {
        final e = edges[j];
        _finish(e, evenOdd, y);
        e.before = winding;
        winding += e.weight;
        schedule(j);
      }
      schedule(i - 1);
    }
  }

  // A boundary contributes the area to its right only when crossing it
  // toggles inside/outside. Enter adds that area and exit subtracts it.
  void _finish(_Edge e, bool evenOdd, double y) {
    final start = e.since;
    e.since = y;
    if (start >= y) return;
    final before = e.before, after = before + e.weight;
    final inside = evenOdd ? before.isOdd : before != 0;
    if (inside == (evenOdd ? after.isOdd : after != 0)) return;
    final height = inside ? start - y : y - start;
    final a = e.at(start), b = e.at(y);
    final lo = math.min(a, b), hi = math.max(a, b);
    if (lo >= right) return;
    if (hi <= left) {
      delta[0] += height;
      return;
    }

    // Average clamp(x + 1 - edgeX, 0, 1) along the linear boundary.
    // Only columns cut by the edge need individual work. A difference
    // array carries the constant contribution across the rest of the row.
    var x = math.max(left, lo.floor());
    var previous = 0.0;
    while (x < right && x < hi) {
      final l = math.max(lo, x.toDouble()), r = math.min(hi, x + 1.0);
      final area = lo == hi
          ? height * (x + 1 - lo)
          : height *
                (math.max(0.0, x - lo) + (r - l) * (x + 1 - (l + r) / 2)) /
                (hi - lo);
      delta[x - left] += area - previous;
      previous = area;
      x++;
    }
    delta[x - left] += height - previous;
  }

  void emit(RleSpans out, int y) {
    var area = 0.0;
    for (var x = left; x < right; x++) {
      area += delta[x - left];
      // Interpolated endpoints can put exact half steps a few ulps below
      // the tie. Allow 1e-12 of a pixel before rounding to 1/256.
      final coverage = ((area + 1e-12) * 256).round();
      if (coverage > 0) out.addSpan(y, x, 1, coverage);
    }
    delta.fillRange(0, delta.length, 0);
  }
}
