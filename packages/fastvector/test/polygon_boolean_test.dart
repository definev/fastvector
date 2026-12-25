import 'dart:math' as math;

import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

PolyPath _rectPoly(
  double x0,
  double y0,
  double x1,
  double y1, {
  bool ccw = false,
}) {
  final p = PolyPath();
  p.beginContour(true);
  if (!ccw) {
    p.addVertex(x0, y0);
    p.addVertex(x1, y0);
    p.addVertex(x1, y1);
    p.addVertex(x0, y1);
  } else {
    p.addVertex(x0, y0);
    p.addVertex(x0, y1);
    p.addVertex(x1, y1);
    p.addVertex(x1, y0);
  }
  p.endContour();
  return p;
}

double _signedArea(PolyPath poly, int contourIndex) {
  final s = poly.contourStart[contourIndex];
  final e = poly.contourEnd[contourIndex];
  final len = e - s;
  var area = 0.0;
  for (var i = 0; i < len; i++) {
    final i0 = s + i;
    final i1 = s + ((i + 1) % len);
    area += poly.vx[i0] * poly.vy[i1] - poly.vx[i1] * poly.vy[i0];
  }
  return area * 0.5;
}

void main() {
  group('PR #5.1 PolygonBoolean kernel unit & topology checks', () {
    test(
      'collinear shared edge merges cleanly across Add/Subtract/Intersect/XOR',
      () {
        final scratch = PolygonBooleanScratch();
        final left = _rectPoly(20, 40, 100, 140);
        final right = _rectPoly(100, 40, 180, 140);
        final out = PolyPath();

        // Union of flush adjacent rects collapses collinear seam into 1 4-vertex rect [20..180].
        expect(booleanPolyPaths(left, right, 2, out, scratch), isTrue);
        expect(out.contourCount, 1);
        expect(out.vertexCount, 4);
        expect(_signedArea(out, 0), closeTo(160 * 100, 1e-3));

        // Intersect of flush adjacent rects is zero-area empty.
        expect(booleanPolyPaths(left, right, 4, out, scratch), isTrue);
        expect(out.contourCount, 0);

        // Subtract leaves left unchanged (no sliver along x=100).
        expect(booleanPolyPaths(left, right, 3, out, scratch), isTrue);
        expect(out.contourCount, 1);
        expect(_signedArea(out, 0), closeTo(80 * 100, 1e-3));

        // XOR of flush adjacent rects removes shared seam just like Union.
        expect(booleanPolyPaths(left, right, 5, out, scratch), isTrue);
        expect(out.contourCount, 1);
        expect(_signedArea(out, 0), closeTo(160 * 100, 1e-3));
      },
    );

    test('pinch-touching corners emit two simple non-crossing contours', () {
      final scratch = PolygonBooleanScratch();
      final a = _rectPoly(20, 20, 100, 100);
      final b = _rectPoly(100, 100, 180, 180);
      final out = PolyPath();

      expect(booleanPolyPaths(a, b, 2, out, scratch), isTrue);
      expect(out.contourCount, 2);
      expect(_signedArea(out, 0), closeTo(6400, 1e-3));
      expect(_signedArea(out, 1), closeTo(6400, 1e-3));
    });

    test(
      'nested hole and island normalize winding consistently (outer CW, hole CCW)',
      () {
        final scratch = PolygonBooleanScratch();
        final outer = _rectPoly(20, 20, 220, 220);
        final hole = _rectPoly(60, 60, 180, 180);
        final island = _rectPoly(90, 90, 150, 150, ccw: true);
        final donut = PolyPath();
        final out = PolyPath();

        expect(booleanPolyPaths(outer, hole, 3, donut, scratch), isTrue);
        expect(donut.contourCount, 2);
        final a0 = _signedArea(donut, 0);
        final a1 = _signedArea(donut, 1);
        // Outer positive area in Y-down, hole negative area -> sum == donut ring area.
        expect(a0 + a1, closeTo(200 * 200 - 120 * 120, 1e-3));
        expect(a0 * a1, lessThan(0));

        expect(booleanPolyPaths(donut, island, 2, out, scratch), isTrue);
        expect(out.contourCount, 3);
        var totalArea = 0.0;
        for (var i = 0; i < out.contourCount; i++) {
          totalArea += _signedArea(out, i);
        }
        expect(totalArea, closeTo(200 * 200 - 120 * 120 + 60 * 60, 1e-3));
      },
    );

    test(
      'self-intersecting bowtie resolves cleanly and huge input respects budget cap',
      () {
        final scratch = PolygonBooleanScratch();
        final bowtie = PolyPath()
          ..beginContour(true)
          ..addVertex(20, 20)
          ..addVertex(120, 120)
          ..addVertex(120, 20)
          ..addVertex(20, 120)
          ..endContour();
        final out = PolyPath();
        expect(booleanPolyPaths(bowtie, PolyPath(), 2, out, scratch), isTrue);
        expect(out.contourCount, 2);

        // Exceed maxInputSegments -> safe false return without crashing.
        final huge = PolyPath()..beginContour(true);
        for (var i = 0; i < PolygonBooleanScratch.maxInputSegments + 10; i++) {
          huge.addVertex(i * 0.1, i.isEven ? 10 : 50);
        }
        huge.endContour();
        expect(booleanPolyPaths(huge, PolyPath(), 2, out, scratch), isFalse);

        // Exceed maxSubSegments intersection budget on dense orthogonal grid -> safe false return.
        final gridA = PolyPath();
        final gridB = PolyPath();
        for (var i = 0; i < 200; i++) {
          final y0 = 10.0 + i * 2.0;
          gridA
            ..beginContour(true)
            ..addVertex(10, y0)
            ..addVertex(410, y0)
            ..addVertex(410, y0 + 1.0)
            ..addVertex(10, y0 + 1.0)
            ..endContour();
          final x0 = 10.0 + i * 2.0;
          gridB
            ..beginContour(true)
            ..addVertex(x0, 10)
            ..addVertex(x0 + 1.0, 10)
            ..addVertex(x0 + 1.0, 410)
            ..addVertex(x0, 410)
            ..endContour();
        }
        expect(booleanPolyPaths(gridA, gridB, 4, out, scratch), isFalse);
        scratch.trimIfOversized(aggressive: true);
      },
    );

    test(
      'asymmetric Subtract and sequential 3-operand Intersect lock operand order',
      () {
        final scratch = PolygonBooleanScratch();
        final a = _rectPoly(20, 20, 120, 120); // area = 10000, [20..120]
        final b = _rectPoly(60, 20, 160, 120); // overlaps [60..120]
        final c = _rectPoly(80, 40, 140, 100); // strictly inside b

        // Left-associative ((a \ b) \ c) != a \ (b \ c):
        final tmp = PolyPath();
        final leftAssoc = PolyPath();
        expect(booleanPolyPaths(a, b, 3, tmp, scratch), isTrue);
        expect(booleanPolyPaths(tmp, c, 3, leftAssoc, scratch), isTrue);
        expect(_signedArea(leftAssoc, 0), closeTo(40 * 100, 1e-3));

        // Reversed order b \ a != a \ b:
        final bMinusA = PolyPath();
        expect(booleanPolyPaths(b, a, 3, bMinusA, scratch), isTrue);
        expect(_signedArea(bMinusA, 0), closeTo(40 * 100, 1e-3));
        expect(bMinusA.vx[0], closeTo(120, 1e-3)); // [120..160] vs [20..60]
        expect(leftAssoc.vx[0], closeTo(20, 1e-3));

        // Disjoint d, e with f inside e under left-associative (d ∩ e) ∩ f -> empty:
        final d = _rectPoly(10, 10, 50, 50);
        final e = _rectPoly(100, 10, 180, 90);
        final f = _rectPoly(120, 30, 160, 70);
        expect(booleanPolyPaths(d, e, 4, tmp, scratch), isTrue);
        expect(booleanPolyPaths(tmp, f, 4, leftAssoc, scratch), isTrue);
        expect(leftAssoc.contourCount, 0);
      },
    );

    test('edge buffer growth past 256 preserves all _order indices', () {
      final scratch = PolygonBooleanScratch();
      PolyPath makeNgon(double cx, double cy, double r, int n) {
        final p = PolyPath()..beginContour(true);
        for (var i = 0; i < n; i++) {
          final theta = (2 * math.pi * i) / n;
          p.addVertex(cx + r * math.cos(theta), cy + r * math.sin(theta));
        }
        p.endContour();
        return p;
      }

      // 180 + 180 = 360 edges > initial 256 buffer capacity -> triggers _ensureEdgeCapacity(512).
      final a = makeNgon(110, 128, 60, 180);
      final b = makeNgon(150, 128, 60, 180);
      final out = PolyPath();
      expect(booleanPolyPaths(a, b, 2, out, scratch), isTrue);
      expect(out.contourCount, 1);
      final unionArea = _signedArea(out, 0);

      expect(booleanPolyPaths(a, b, 4, out, scratch), isTrue);
      expect(out.contourCount, 1);
      final interArea = _signedArea(out, 0);

      final rectAreaA =
          math.pi * 60 * 60 * 0.999; // regular 180-gon ~ circle area
      expect(unionArea, greaterThan(rectAreaA * 1.4));
      expect(interArea, greaterThan(rectAreaA * 0.4));
      expect(unionArea + interArea, closeTo(2 * math.pi * 60 * 60, 40.0));
    });

    test('nearly vertical edges (both upward & downward) classify accurately', () {
      final scratch = PolygonBooleanScratch();
      // Nearly-vertical parallelogram slanted slightly right-upward (dx=1e-4, dy=-80 => signYe = -1)
      // and slanted slightly right-downward (dx=1e-4, dy=+80) crossed by a wide horizontal bar.
      final nearVert = PolyPath()
        ..beginContour(true)
        ..addVertex(100.0, 20.0)
        ..addVertex(100.0001, 120.0)
        ..addVertex(140.0001, 120.0)
        ..addVertex(140.0, 20.0)
        ..endContour();
      final crossBar = PolyPath()
        ..beginContour(true)
        ..addVertex(60.0, 50.0)
        ..addVertex(180.0, 50.0)
        ..addVertex(180.0, 90.0)
        ..addVertex(60.0, 90.0)
        ..endContour();
      final out = PolyPath();

      // Intersect -> exact [100..140] x [50..90] box (area 1600).
      expect(booleanPolyPaths(nearVert, crossBar, 4, out, scratch), isTrue);
      expect(out.contourCount, 1);
      expect(_signedArea(out, 0), closeTo(40 * 40, 1e-1));

      // Subtract vertical from horizontal -> 2 clean left/right bars (each area 40*40 = 1600).
      expect(booleanPolyPaths(crossBar, nearVert, 3, out, scratch), isTrue);
      expect(out.contourCount, 2);
      expect(_signedArea(out, 0) + _signedArea(out, 1), closeTo(3200, 1e-1));

      // Slanted upward vertical edge (bottom-left (100, 120) -> top-right (100.0002, 20)).
      final ccwNearVert = PolyPath()
        ..beginContour(true)
        ..addVertex(100.0, 120.0)
        ..addVertex(100.0002, 20.0)
        ..addVertex(140.0002, 20.0)
        ..addVertex(140.0, 120.0)
        ..endContour();
      expect(booleanPolyPaths(ccwNearVert, crossBar, 2, out, scratch), isTrue);
      expect(out.contourCount, 1);
      expect(_signedArea(out, 0), closeTo(40 * 100 + 80 * 40, 1e-1));
    });

    test('shallow X-crossing between nearly parallel edges splits cleanly', () {
      final scratch = PolygonBooleanScratch();
      // Top edge of a spans (0, 100)->(1000, 100); bottom edge of b crosses it at (500, 100)
      // with slope 2e-7 (crossSin ~ 2e-7 <= 1e-6) and endpoint distance ~ 1e-4 >> proxEps (1e-6).
      final a = PolyPath()
        ..beginContour(true)
        ..addVertex(0, 100.0)
        ..addVertex(1000, 100.0)
        ..addVertex(1000, 110.0)
        ..addVertex(0, 110.0)
        ..endContour();
      final b = PolyPath()
        ..beginContour(true)
        ..addVertex(0, 99.9999)
        ..addVertex(1000, 100.0001)
        ..addVertex(1000, 120.0)
        ..addVertex(0, 120.0)
        ..endContour();
      final out = PolyPath();

      // Intersect of a and b has 4 corners (500,100), (1000,100.0001), (1000,110), (0,110), (0,100)
      // Wait: for x in [0..500], a top edge (100) < b top edge (99.9999 + ... -> b is HIGHER on [0..500]!).
      // Actually [0..500]: b y in [99.9999..120], a y in [100..110] -> a inside b (height 10).
      // [500..1000]: a y in [100..110], b top edge dips below 100..100.0001 -> ~1000 * 10 = 10000 area!
      expect(booleanPolyPaths(a, b, 4, out, scratch), isTrue);
      expect(out.contourCount, 1);
      expect(_signedArea(out, 0), closeTo(10000, 0.1));

      // Subtract (b \ a) covers [110..120] strip (~10000) + tiny left wedge; must stay valid single loop.
      expect(booleanPolyPaths(b, a, 3, out, scratch), isTrue);
      expect(out.contourCount, greaterThanOrEqualTo(1));
      var sumArea = 0.0;
      for (var i = 0; i < out.contourCount; i++) {
        sumArea += _signedArea(out, i);
      }
      expect(sumArea, closeTo(10000, 0.2));
    });
  });
}
