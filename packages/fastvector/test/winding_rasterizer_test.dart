import 'dart:math';

import 'package:fastvector/fastvector.dart';
import 'package:fastvector/src/software/winding_rasterizer.dart';
import 'package:test/test.dart';

// Independent, deliberately slow reference for small integer-grid inputs.
// Split a pixel at *all* pairwise intersections and column crossings. In
// each band every interval has linear width, so its midpoint is its mean.
// Classify intervals by ray casting against the original directed edges.
typedef _Line = ({double m, double b, double top, double bottom, int sign});

double _area(PolyPath path, int x, int y, bool evenOdd) {
  final cuts = <double>{y.toDouble(), y + 1.0};
  final lines = <_Line>[];
  for (var k = 0; k < path.contourCount; k++) {
    final s = path.contourStart[k], e = path.contourEnd[k];
    for (var i = s; i < e; i++) {
      final j = i + 1 == e ? s : i + 1;
      final ax = path.vx[i], ay = path.vy[i];
      final bx = path.vx[j], by = path.vy[j];
      final top = max(y.toDouble(), min(ay, by));
      final bottom = min(y + 1.0, max(ay, by));
      if (top >= bottom) continue;
      final m = (bx - ax) / (by - ay), b = ax - m * ay;
      cuts.addAll([top, bottom]);
      if (m != 0) {
        for (final side in [x, x + 1]) {
          final t = (side - b) / m;
          if (top < t && t < bottom) cuts.add(t);
        }
      }
      for (final l in lines) {
        if (l.m == m) continue;
        final t = (b - l.b) / (l.m - m);
        if (top < t && t < bottom && l.top < t && t < l.bottom) cuts.add(t);
      }
      lines.add((m: m, b: b, top: top, bottom: bottom, sign: ay < by ? 1 : -1));
    }
  }
  final rows = cuts.toList()..sort();
  var area = 0.0;
  for (var i = 1; i < rows.length; i++) {
    final t = (rows[i - 1] + rows[i]) / 2;
    final crossings = [
      for (final l in lines)
        if (l.top < t && t < l.bottom) (l.m * t + l.b, l.sign),
    ];
    final cols = [
      x.toDouble(),
      x + 1.0,
      for (final (u, _) in crossings)
        if (x < u && u < x + 1) u,
    ]..sort();
    for (var j = 1; j < cols.length; j++) {
      final mid = (cols[j - 1] + cols[j]) / 2;
      var w = 0;
      for (final (u, sign) in crossings) {
        if (u > mid) w += sign;
      }
      if (evenOdd ? w.isOdd : w != 0) {
        area += (cols[j] - cols[j - 1]) * (rows[i] - rows[i - 1]);
      }
    }
  }
  return area;
}

void main() {
  test('crossing sweep agrees with all-pairs area on a clipped grid', () {
    final rng = Random(823);
    final spans = RleSpans(initialSpans: 0);
    addTearDown(spans.dispose);
    for (var trial = 0; trial < 5000; trial++) {
      final path = PolyPath();
      final count = 1 + rng.nextInt(3);
      for (var k = 0; k < count; k++) {
        path.beginContour(k.isEven);
        for (var i = 0; i < 7; i++) {
          path.addVertex(rng.nextInt(48) / 8, rng.nextInt(48) / 8);
        }
        path.endContour();
      }
      for (final evenOdd in [true, false]) {
        rasterizeWinding(path, evenOdd, spans, 1, 2, 4, 4);
        final actual = List.filled(6, 0);
        for (var i = 0; i < spans.spanCount * 2; i += 2) {
          final x = spans.data[i] & 65535, y = spans.data[i] >>> 16;
          final len = spans.data[i + 1] >>> 8;
          final cov = (spans.data[i + 1] & 255) + 1;
          expect(x, greaterThanOrEqualTo(1));
          expect(x + len, lessThanOrEqualTo(4));
          final start = (y - 2) * 3 + x - 1;
          actual.fillRange(start, start + len, cov);
        }
        for (var i = 0; i < actual.length; i++) {
          final area = _area(path, 1 + i % 3, 2 + i ~/ 3, evenOdd);
          expect(
            actual[i],
            (area * 256 + 1e-10).round(),
            reason: 'trial=$trial evenOdd=$evenOdd pixel=$i area=$area',
          );
        }
      }
    }
  });
}
