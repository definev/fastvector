import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

DartVectorPath _rectPath(double x, double y, double w, double h) {
  return DartVectorPath()
    ..moveTo(x, y)
    ..lineTo(x + w, y)
    ..lineTo(x + w, y + h)
    ..lineTo(x, y + h)
    ..close();
}

DartVectorPath _openPolylinePath(List<(double, double)> pts) {
  final p = DartVectorPath()..moveTo(pts.first.$1, pts.first.$2);
  for (var i = 1; i < pts.length; i++) {
    p.lineTo(pts[i].$1, pts[i].$2);
  }
  return p;
}

(double, double) _centroid(Float64List pts) {
  var sx = 0.0, sy = 0.0;
  final n = pts.length ~/ 2;
  for (var i = 0; i < pts.length; i += 2) {
    sx += pts[i];
    sy += pts[i + 1];
  }
  return (sx / n, sy / n);
}

Uint8List _renderMorphPixels(
  FastSvgMorphPlan plan,
  double t, {
  int width = 64,
  int height = 64,
  FastSvgDrawContext context = const FastSvgDrawContext(),
  FastSvgMorphScratch? scratch,
}) {
  final surface = PixelBufferSurface(width, height);
  final backend = SoftwareVectorBackend();
  final canvas = backend.openCanvas(surface);
  try {
    plan.draw(
      canvas,
      t,
      viewport: Rect2D.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      context: context,
      scratch: scratch,
    );
    return surface.copyBgraBytes();
  } finally {
    canvas.dispose();
    backend.dispose();
    surface.dispose();
  }
}

Uint8List _renderScenePixels(
  FastSvgScene scene, {
  int width = 64,
  int height = 64,
  FastSvgDrawContext context = const FastSvgDrawContext(),
}) {
  final surface = PixelBufferSurface(width, height);
  try {
    final backend = SoftwareVectorBackend();
    final canvas = backend.openCanvas(surface);
    scene.draw(
      canvas,
      viewport: Rect2D.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      context: context,
    );
    return surface.copyBgraBytes();
  } finally {
    surface.dispose();
  }
}

int _countNonZeroPixels(Uint8List rgba) {
  var count = 0;
  for (var i = 3; i < rgba.length; i += 4) {
    if (rgba[i] > 0) count++;
  }
  return count;
}

void main() {
  group('MorphContour & resampling', () {
    test('preserves all 4 exact corners of a closed square', () {
      final path = _rectPath(0, 0, 10, 10);
      final contours = extractMorphContours(path);
      expect(contours, hasLength(1));
      expect(contours.single.isClosed, isTrue);

      final sampled = resampleMorphContour(contours.single, pointCount: 64);
      expect(sampled.length, 128);

      bool hasCorner(double x, double y) {
        for (var i = 0; i < sampled.length; i += 2) {
          if ((sampled[i] - x).abs() < 1e-6 &&
              (sampled[i + 1] - y).abs() < 1e-6) {
            return true;
          }
        }
        return false;
      }

      expect(hasCorner(0, 0), isTrue);
      expect(hasCorner(10, 0), isTrue);
      expect(hasCorner(10, 10), isTrue);
      expect(hasCorner(0, 10), isTrue);
    });

    test(
      'samples a line followed by a nonuniform collinear cubic by distance',
      () {
        final path = DartVectorPath()
          ..moveTo(0, 0)
          ..lineTo(12, 0)
          ..cubicTo(13, 0, 14, 0, 24, 0);
        final contour = extractMorphContours(path).single;
        final samples = resampleMorphContour(contour, pointCount: 9);
        for (var i = 0; i < 9; i++) {
          expect(samples[2 * i], closeTo(3.0 * i, 1e-8));
          expect(samples[2 * i + 1], 0);
        }
      },
    );

    test('handles contours with more sharp corners than pointCount', () {
      // 40-pointed star = 80 sharp corners, sampled with only 64 points.
      final path = DartVectorPath();
      const spikes = 40;
      for (var i = 0; i < spikes * 2; i++) {
        final angle = i * math.pi / spikes;
        final r = i.isEven ? 10.0 : 4.0;
        final x = 10 + r * math.cos(angle);
        final y = 10 + r * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();

      final contours = extractMorphContours(path);
      final sampled = resampleMorphContour(contours.single, pointCount: 64);
      expect(sampled.length, 128);
      expect(sampled.every((v) => v.isFinite), isTrue);
    });

    test('open contour resampling preserves exact start, end, and corners', () {
      final path = _openPolylinePath(const [(0, 0), (10, 0), (10, 10)]);
      final contours = extractMorphContours(path, forceClosed: false);
      expect(contours, hasLength(1));
      expect(contours.single.isClosed, isFalse);

      final sampled = resampleMorphContour(contours.single, pointCount: 33);
      expect(sampled.length, 66);
      // Exact start point
      expect(sampled[0], closeTo(0, 1e-9));
      expect(sampled[1], closeTo(0, 1e-9));
      // Exact midpoint corner (10, 0)
      expect(sampled[32], closeTo(10, 1e-6));
      expect(sampled[33], closeTo(0, 1e-6));
      // Exact end point
      expect(sampled[64], closeTo(10, 1e-9));
      expect(sampled[65], closeTo(10, 1e-9));
    });

    test('detects outer and hole topology for evenOdd and nonZero', () {
      final path = DartVectorPath()
        ..fillType = FillRule2D.evenOdd
        // Outer square (CW)
        ..moveTo(0, 0)
        ..lineTo(20, 0)
        ..lineTo(20, 20)
        ..lineTo(0, 20)
        ..close()
        // Inner hole (CCW)
        ..moveTo(5, 5)
        ..lineTo(5, 15)
        ..lineTo(15, 15)
        ..lineTo(15, 5)
        ..close();

      final contours = extractMorphContours(path);
      final shapeEvenOdd = sampleMorphContours(
        contours,
        pointCount: 64,
        fillRule: FillRule2D.evenOdd,
      );
      expect(shapeEvenOdd.contours, hasLength(2));
      expect(shapeEvenOdd.contours[0].isHole, isFalse);
      expect(shapeEvenOdd.contours[0].depth, 0);
      expect(shapeEvenOdd.contours[1].isHole, isTrue);
      expect(shapeEvenOdd.contours[1].depth, 1);
      expect(shapeEvenOdd.contours[1].parent, 0);

      final shapeNonZero = sampleMorphContours(
        contours,
        pointCount: 64,
        fillRule: FillRule2D.nonZero,
      );
      expect(shapeNonZero.contours[0].isHole, isFalse);
      expect(shapeNonZero.contours[1].isHole, isTrue);
    });
  });

  group('Hungarian assignment solver', () {
    test('finds exact global minimum on rectangular cost matrices', () {
      final matrix = <List<double>>[
        [10, 2, 8, 9],
        [9, 1, 7, 8],
        [4, 5, 3, 2],
      ];
      final assignment = solveMinCostAssignment(3, 4, (r, c) => matrix[r][c]);
      expect(assignment, hasLength(3));
      expect(assignment.toSet(), hasLength(3));
      final total =
          matrix[0][assignment[0]] +
          matrix[1][assignment[1]] +
          matrix[2][assignment[2]];
      // Optimal: row0->col2 (8) + row1->col1 (1) + row2->col3 (2) = 11
      // or row0->col1 (2) + row1->col2 (7) + row2->col3 (2) = 11
      expect(total, closeTo(11.0, 1e-9));
    });
  });

  group('MorphPathPlan', () {
    test(
      'stroke simplification adapts to output scale and preserves corners',
      () {
        final shape = sampledMorphShapeFromBuffers(
          [
            Float64List.fromList([0, 0, 1, .04, 2, 0, 2, 2, 3, 2, 4, 3]),
          ],
          isClosed: [false],
        );
        final plan = buildMorphPathPlan(shape, shape);
        DartVectorPath draw(double scale, double tolerance) {
          final path = DartVectorPath();
          plan.writeToPath(
            .5,
            path,
            transform: Affine2D(scale, 0, 0, scale, 0, 0),
            collinearTolerance: .03,
            strokeTolerance: tolerance,
          );
          return path;
        }

        final compact = draw(1, .05);
        expect(compact.verbCount, 5);
        expect(
          compact.coordsView,
          orderedEquals([0, 0, 2, 0, 2, 2, 3, 2, 4, 3]),
        );
        expect(draw(1, 0).verbCount, 6);
        expect(draw(4, .05).verbCount, 6);
      },
    );

    test('projected interpolation matches the full affine transform', () {
      final plan = MorphPathPlan.fromPaths(
        _rectPath(0, 0, 10, 20),
        _rectPath(2, 4, 25, 5),
      );
      final scratch = plan.allocateOutput();
      for (final xf in const [
        Affine2D(2, 0, 0, -3, 4, 8),
        Affine2D(1, 2, -.5, 1, 8, 4),
      ]) {
        for (final t in [-.1, .45, 1.1]) {
          final points = plan.interpolatedCopy(t).single;
          plan.interpolate(t, scratch, transform: xf);
          for (var i = 0; i < points.length; i += 2) {
            final p = xf.transformPoint(Offset2D(points[i], points[i + 1]));
            expect(scratch.single[i], p.dx);
            expect(scratch.single[i + 1], p.dy);
          }
        }
      }
    });

    test('interpolates exact endpoints and preserves rigid rotation', () {
      final horizontal = _rectPath(2, 8, 20, 4);
      final vertical = _rectPath(10, 0, 4, 20);
      final plan = MorphPathPlan.fromPaths(
        horizontal,
        vertical,
        pointCount: 64,
      );

      expect(plan.isOneToOne, isTrue);
      expect(plan.items, hasLength(1));
      // Optimal rotation should be ~ ±90° (π/2)
      expect(plan.items.single.theta.abs(), closeTo(math.pi / 2, 0.05));

      final mid = plan.interpolatedCopy(0.5).single;
      // Rigid rotation keeps points well separated from centroid (no collapse).
      final c = _centroid(mid);
      var maxDist = 0.0;
      for (var i = 0; i < mid.length; i += 2) {
        final dx = mid[i] - c.$1;
        final dy = mid[i + 1] - c.$2;
        final d = math.sqrt(dx * dx + dy * dy);
        if (d > maxDist) maxDist = d;
      }
      expect(maxDist, greaterThan(9.0));
    });

    test('morphs open stroked paths without closing them', () {
      // 3-bar hamburger -> 2-bar X
      final menu = DartVectorPath()
        ..moveTo(3, 6)
        ..lineTo(21, 6)
        ..moveTo(3, 12)
        ..lineTo(21, 12)
        ..moveTo(3, 18)
        ..lineTo(21, 18);
      final close = DartVectorPath()
        ..moveTo(6, 6)
        ..lineTo(18, 18)
        ..moveTo(18, 6)
        ..lineTo(6, 18);

      final plan = MorphPathPlan.fromPaths(
        menu,
        close,
        pointCount: 32,
        forceClosed: false,
      );
      expect(plan.items, hasLength(3));
      expect(plan.items.every((item) => !item.isClosed), isTrue);

      final target = DartVectorPath();
      final scratch = plan.allocateOutput();
      for (final t in const [-0.2, 0.0, 0.5, 1.0, 1.2]) {
        plan.writeToPath(t, target, scratch: scratch);
        expect(target.isEmpty, isFalse);
        expect(target.verbsView.contains(PathVerb.close), isFalse);
      }
    });

    test('cross-matches open and closed paths cleanly', () {
      final line = _openPolylinePath(const [(0, 12), (24, 12)]);
      final box = _rectPath(4, 4, 16, 16);
      final plan = MorphPathPlan.fromPaths(
        line,
        box,
        pointCount: 64,
        forceClosed: false,
      );
      expect(plan.isOneToOne, isTrue);
      final mid = plan.interpolatedCopy(0.5);
      expect(mid.single.every((v) => v.isFinite), isTrue);
    });

    test('snapshot preserves exact mid-flight geometry for interruption', () {
      final a = _rectPath(0, 0, 10, 10);
      final b = _rectPath(10, 10, 10, 10);
      final c = _rectPath(0, 10, 10, 10);

      final planAB = MorphPathPlan.fromPaths(a, b, pointCount: 64);
      final midAB = planAB.interpolatedCopy(0.5);
      final snap = planAB.snapshot(0.5);

      final shapeC = sampleMorphContours(
        extractMorphContours(c),
        pointCount: 64,
      );
      final planSnapC = buildMorphPathPlan(snap, shapeC);
      final startSnapC = planSnapC.interpolatedCopy(0.0);

      expect(startSnapC.length, midAB.length);
      final midCentroid = _centroid(midAB.single);
      final startCentroid = _centroid(startSnapC.single);
      expect(startCentroid.$1, closeTo(midCentroid.$1, 1e-6));
      expect(startCentroid.$2, closeTo(midCentroid.$2, 1e-6));
    });
  });

  group('FastSvgMorphPlan (multi-node SVG scene morphing)', () {
    const playSvg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        '<path id="main" d="M8 5v14l11-7z" fill="#FF3B30"/>'
        '</svg>';
    const pauseSvg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
        '<rect id="main" x="12" y="10" width="8" height="28" fill="#007AFF"/>'
        '<rect id="bar2" x="28" y="10" width="8" height="28" fill="#007AFF"/>'
        '</svg>';
    const stopSvg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        '<rect id="main" x="6" y="6" width="12" height="12" fill="#34C759"/>'
        '</svg>';

    test('straight strokes preserve the full snapshot on retarget', () {
      FastSvgScene line(String d) => FastSvgDocument.parse(
        '<svg viewBox="0 0 24 24"><path d="$d" stroke="black" fill="none"/></svg>',
      );
      final a = line('M2 2L20 2');
      final b = line('M3 4L20 18');
      final curve = line('M1 2Q12 23 22 2');
      final full = FastSvgMorphPlan(from: a, to: b, pointCount: 64);
      final short = FastSvgMorphPlan(from: a, to: b, pointCount: 2);
      final before = full.snapshot(.5);
      expect(
        _renderMorphPixels(full, .5),
        orderedEquals(_renderMorphPixels(short, .5)),
      );
      final after = full.snapshot(.5);
      expect(
        _renderMorphPixels(FastSvgMorphPlan.fromSnapshot(after, curve), .4),
        orderedEquals(
          _renderMorphPixels(FastSvgMorphPlan.fromSnapshot(before, curve), .4),
        ),
      );
    });

    test('reused scenes respect sampling changes and path edits', () {
      final from = FastSvgDocument.parse(playSvg);
      final to = FastSvgDocument.parse(stopSvg);
      FastSvgMorphPlan build(int? count) =>
          FastSvgMorphPlan(from: from, to: to, pointCount: count);
      final original = build(null);
      final pixels = _renderMorphPixels(original, .45);
      for (final count in [8, 8, 128, null]) {
        final reference = FastSvgMorphPlan.fromStrings(
          playSvg,
          stopSvg,
          pointCount: count,
        );
        expect(
          _renderMorphPixels(build(count), .45),
          orderedEquals(_renderMorphPixels(reference, .45)),
        );
      }
      from.geometries.single.reset();
      expect(
        _renderMorphPixels(build(null), .45),
        isNot(orderedEquals(pixels)),
      );
      expect(_renderMorphPixels(original, .45), orderedEquals(pixels));
    });

    test('repeated interruptions keep scratch rendering deterministic', () {
      final scenes = [
        for (final svg in [playSvg, pauseSvg, stopSvg])
          FastSvgDocument.parse(svg),
      ];
      var plan = FastSvgMorphPlan(from: scenes.first, to: scenes[1]);
      for (var i = 0; i < 300; i++) {
        final t = (i % 9 + 1) / 10;
        plan = FastSvgMorphPlan.fromSnapshot(
          plan.snapshot(t),
          scenes[(i + 2) % 3],
        );
        expect(plan.layerCount, inInclusiveRange(1, 2));
        if (i % 30 != 0) continue;
        final scratch = plan.createScratch();
        _renderMorphPixels(plan, 1.1, scratch: scratch);
        expect(
          _renderMorphPixels(plan, t, scratch: scratch),
          orderedEquals(_renderMorphPixels(plan, t)),
        );
      }
    });

    test(
      'renders exact original scenes at t=0 and t=1 and smooth midframes',
      () {
        final fromScene = FastSvgDocument.parse(playSvg);
        final toScene = FastSvgDocument.parse(pauseSvg);
        final plan = FastSvgMorphPlan(from: fromScene, to: toScene);
        final scratch = plan.createScratch();

        expect(plan.layerCount, 2);

        // Exact pixel identity at resting endpoints.
        final p0 = _renderMorphPixels(plan, 0.0, scratch: scratch);
        final expectedFrom = _renderScenePixels(fromScene);
        expect(p0, equals(expectedFrom));

        final p1 = _renderMorphPixels(plan, 1.0, scratch: scratch);
        final expectedTo = _renderScenePixels(toScene);
        expect(p1, equals(expectedTo));

        // Intermediate frames render visible antialiased content.
        final pMid = _renderMorphPixels(plan, 0.5, scratch: scratch);
        expect(_countNonZeroPixels(pMid), greaterThan(100));
        expect(pMid, isNot(equals(p0)));
        expect(pMid, isNot(equals(p1)));
      },
    );

    test('pairs shapes with matching #id even when geometrically far apart', () {
      const svgA =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
          '<rect id="alpha" x="0" y="0" width="20" height="20" fill="#FF0000"/>'
          '<rect id="beta" x="80" y="80" width="20" height="20" fill="#0000FF"/>'
          '</svg>';
      const svgB =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
          '<rect id="beta" x="0" y="0" width="20" height="20" fill="#0000FF"/>'
          '<rect id="alpha" x="80" y="80" width="20" height="20" fill="#FF0000"/>'
          '</svg>';

      final plan = FastSvgMorphPlan.fromStrings(svgA, svgB);
      expect(plan.layerCount, 2);
      // At t=0.5 both squares cross at the center (40..60, 40..60)!
      final midPixels = _renderMorphPixels(plan, 0.5, width: 100, height: 100);
      final centerOffset = (50 * 100 + 50) * 4;
      expect(midPixels[centerOffset + 3], greaterThan(0));
    });

    test('supports stroked open-path icons with currentColor', () {
      const menuStrokeSvg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="currentColor" stroke-width="2" '
          'stroke-linecap="round">'
          '<line x1="4" y1="6" x2="20" y2="6"/>'
          '<line x1="4" y1="12" x2="20" y2="12"/>'
          '<line x1="4" y1="18" x2="20" y2="18"/>'
          '</svg>';
      const closeStrokeSvg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="currentColor" stroke-width="2" '
          'stroke-linecap="round">'
          '<line x1="6" y1="6" x2="18" y2="18"/>'
          '<line x1="18" y1="6" x2="6" y2="18"/>'
          '</svg>';

      final plan = FastSvgMorphPlan.fromStrings(menuStrokeSvg, closeStrokeSvg);
      expect(plan.usesCurrentColor, isTrue);
      expect(plan.layerCount, 3);

      final redPixels = _renderMorphPixels(
        plan,
        0.5,
        context: const FastSvgDrawContext(currentColor: Color32(0xFFFF0000)),
      );
      expect(_countNonZeroPixels(redPixels), greaterThan(20));

      // Verify drawn BGRA pixels actually carry red channel from currentColor.
      var redHits = 0;
      for (var i = 0; i < redPixels.length; i += 4) {
        if (redPixels[i + 3] > 128 &&
            redPixels[i + 2] > 200 &&
            redPixels[i + 1] < 20) {
          redHits++;
        }
      }
      expect(redHits, greaterThan(10));
    });

    test('mid-flight snapshot retargets seamlessly to a third SVG', () {
      final sceneA = FastSvgDocument.parse(playSvg);
      final sceneB = FastSvgDocument.parse(pauseSvg);
      final sceneC = FastSvgDocument.parse(stopSvg);

      final planAB = FastSvgMorphPlan(from: sceneA, to: sceneB);
      final snap = planAB.snapshot(0.5);
      expect(snap.layerCount, 2);

      final planSnapC = FastSvgMorphPlan.fromSnapshot(snap, sceneC);
      final pixelsBeforeInterrupt = _renderMorphPixels(planAB, 0.5);
      final pixelsAtNewStart = _renderMorphPixels(planSnapC, 0.0);
      final pixelsAtNewEnd = _renderMorphPixels(planSnapC, 1.0);

      expect(_countNonZeroPixels(pixelsAtNewStart), greaterThan(50));
      expect(pixelsAtNewEnd, equals(_renderScenePixels(sceneC)));
      // Continuity: centroid/coverage should stay very close across the handoff.
      final beforeCount = _countNonZeroPixels(pixelsBeforeInterrupt);
      final afterCount = _countNonZeroPixels(pixelsAtNewStart);
      expect((beforeCount - afterCount).abs(), lessThan(beforeCount * 0.15));
    });

    test('handles empty SVG scenes gracefully without throwing', () {
      const emptySvg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"></svg>';
      final plan = FastSvgMorphPlan.fromStrings(emptySvg, playSvg);
      final pixelsMid = _renderMorphPixels(plan, 0.5);
      final pixelsEnd = _renderMorphPixels(plan, 1.0);
      expect(_countNonZeroPixels(pixelsMid), greaterThan(0));
      expect(_countNonZeroPixels(pixelsEnd), greaterThan(0));

      final bothEmpty = FastSvgMorphPlan.fromStrings(emptySvg, emptySvg);
      expect(bothEmpty.layerCount, 0);
      expect(_countNonZeroPixels(_renderMorphPixels(bothEmpty, 0.5)), 0);
    });

    test(
      'collapsing strokes shrink linearly without degenerate center artifacts',
      () {
        const menuSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
            'fill="none" stroke="#ffffff" stroke-width="2" '
            'stroke-linecap="round">'
            '<line x1="4" y1="6" x2="20" y2="6"/>'
            '<line x1="4" y1="12" x2="20" y2="12"/>'
            '<line x1="4" y1="18" x2="20" y2="18"/>'
            '</svg>';
        const closeSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
            'fill="none" stroke="#ffffff" stroke-width="2" '
            'stroke-linecap="round">'
            '<line x1="6" y1="6" x2="18" y2="18"/>'
            '<line x1="18" y1="6" x2="6" y2="18"/>'
            '</svg>';

        final plan = FastSvgMorphPlan.fromStrings(menuSvg, closeSvg);
        final spy = _SpyStrokeCanvas();
        const vp = Rect2D.fromLTWH(0, 0, 240, 240);

        // At t = 0.5, the collapsing bar should still be ~50% of its original
        // pixel length (linear shrink, not exponentially collapsed to a dot)
        // and collinear vertices should be simplified to a clean 2-verb line.
        plan.draw(spy, 0.5, viewport: vp);
        expect(spy.drawnPaths, hasLength(3));
        expect(spy.transformCalls, 0);
        for (final entry in spy.drawnPaths) {
          final b = entry.bounds;
          final span = math.sqrt(b.width * b.width + b.height * b.height);
          expect(span, greaterThan(40.0));
          expect(entry.verbCount, lessThanOrEqualTo(4));
        }

        // At overshoot t = 1.08, the vanished 3rd bar must NOT pop back out.
        spy.clear();
        plan.draw(spy, 1.08, viewport: vp);
        expect(spy.drawnPaths, hasLength(2));
      },
    );

    test(
      'splits multi-subpath stroke paths and rejects extreme open-to-closed mismatches',
      () {
        const sunSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
            '<circle id="orb" cx="12" cy="12" r="4.8" fill="#ffd575"/>'
            '<path id="accent1" d="M12 2.4 V5 M12 19 V21.6 M2.4 12 H5 M19 12 H21.6" '
            'stroke="#ff9e44" stroke-width="2" stroke-linecap="round"/>'
            '<path id="accent2" d="M5.2 5.2 L7 7 M17 17 L18.8 18.8 M18.8 5.2 L17 7 M7 17 L5.2 18.8" '
            'stroke="#ffd575" stroke-width="2" stroke-linecap="round"/>'
            '</svg>';
        const shieldSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none">'
            '<path d="M12 2.5 L20 5.5 V11.5 C20 16.5 16.5 20 12 21.5 C7.5 20 4 16.5 4 11.5 V5.5 Z" fill="#ffffff" fill-opacity="0.22"/>'
            '<path d="M12 2.5 L20 5.5 V11.5 C20 16.5 16.5 20 12 21.5 C7.5 20 4 16.5 4 11.5 V5.5 Z" stroke="#ffffff" stroke-width="1.8" stroke-linejoin="round"/>'
            '<path d="M8.5 12.2 L10.9 14.6 L15.8 9.5" stroke="#ffffff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
            '</svg>';

        final plan = FastSvgMorphPlan.fromStrings(sunSvg, shieldSvg);
        // Sun splits into 1 orb + 8 individual rays (9 layers).
        // Orb pairs with shield fill, 1 ray pairs with checkmark,
        // shield closed outline is rejected from pairing with a tiny open ray
        // and emerges cleanly -> 10 total layer pairs.
        expect(plan.layerCount, 10);

        // Verify all frames render cleanly with finite output.
        for (final t in const [0.0, 0.25, 0.5, 0.75, 1.0]) {
          expect(
            _countNonZeroPixels(_renderMorphPixels(plan, t)),
            greaterThan(50),
          );
        }
      },
    );

    test(
      'compactForDraw losslessly compacts closed polygons and polylines',
      () {
        final triangle = DartVectorPath()
          ..moveTo(12, 2)
          ..lineTo(22, 20)
          ..lineTo(2, 20)
          ..close();
        final square = _rectPath(4, 4, 16, 16);
        final plan = MorphPathPlan.fromPaths(triangle, square, pointCount: 64);
        final compact = plan.compactForDraw();
        expect(compact.items.single.source.length ~/ 2, lessThanOrEqualTo(10));
        expect(plan.items.single.source.length ~/ 2, 64);

        final pFull = DartVectorPath();
        final pCompact = DartVectorPath();
        for (final t in const [0.0, 0.25, 0.5, 0.75, 1.0]) {
          plan.writeToPath(t, pFull, collinearTolerance: 0.03);
          compact.writeToPath(t, pCompact, collinearTolerance: 0.03);
          expect(
            pCompact.getBounds().left,
            closeTo(pFull.getBounds().left, 1e-4),
          );
          expect(
            pCompact.getBounds().top,
            closeTo(pFull.getBounds().top, 1e-4),
          );
          expect(
            pCompact.getBounds().right,
            closeTo(pFull.getBounds().right, 1e-4),
          );
          expect(
            pCompact.getBounds().bottom,
            closeTo(pFull.getBounds().bottom, 1e-4),
          );
        }
      },
    );

    test('open-to-closed morph curls smoothly without an abrupt t=0.85 jump', () {
      const lineSvg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="round">'
          '<line x1="4" y1="12" x2="20" y2="12"/>'
          '</svg>';
      const circleSvg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="#ffffff" stroke-width="2">'
          '<circle cx="12" cy="12" r="7"/>'
          '</svg>';
      final plan = FastSvgMorphPlan.fromStrings(lineSvg, circleSvg);
      final before = _countNonZeroPixels(_renderMorphPixels(plan, 0.84));
      final after = _countNonZeroPixels(_renderMorphPixels(plan, 0.86));
      // Smooth continuous curling should not suddenly draw a long closing chord.
      expect((after - before).abs(), lessThan(before * 0.1));
    });

    test(
      'disjoint CW and CCW islands in one nonZero path do not invert mid-morph',
      () {
        const mixedSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
            '<path fill="#ffffff" d="M2 6 H10 V18 H2 Z M14 6 V18 H22 V6 Z"/>'
            '</svg>';
        const uniformSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
            '<path fill="#ffffff" d="M2 6 H10 V18 H2 Z M14 6 H22 V18 H14 Z"/>'
            '</svg>';
        final plan = FastSvgMorphPlan.fromStrings(mixedSvg, uniformSvg);
        final p0 = _countNonZeroPixels(_renderMorphPixels(plan, 0.0));
        final pMid = _countNonZeroPixels(_renderMorphPixels(plan, 0.5));
        // Both islands stay full area instead of twisting through a bowtie.
        expect(pMid, greaterThan((p0 * 0.9).round()));
      },
    );

    test('scene-level rigid alignment keeps rotating multi-layer arrow locked', () {
      const arrowRight =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="round">'
          '<line id="shaft" x1="5" y1="12" x2="19" y2="12"/>'
          '<path id="head" d="M13 6 L19 12 L13 18"/>'
          '</svg>';
      const arrowDown =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="round">'
          '<line id="shaft" x1="12" y1="5" x2="12" y2="19"/>'
          '<path id="head" d="M18 13 L12 19 L6 13"/>'
          '</svg>';
      final plan = FastSvgMorphPlan.fromStrings(arrowRight, arrowDown);
      // At t = 0.5 (45 deg rotation), the arrow tip orbits at radius 7 around
      // (12, 12) -> (12 + 7*cos(45°), 12 + 7*sin(45°)) = (16.95, 16.95).
      final pixels = _renderMorphPixels(plan, 0.5, width: 96, height: 96);
      // Sample around pixel (16.95/24*96, 16.95/24*96) = (68, 68).
      var hits = 0;
      for (var y = 66; y <= 70; y++) {
        for (var x = 66; x <= 70; x++) {
          if (pixels[(y * 96 + x) * 4 + 3] > 128) hits++;
        }
      }
      expect(hits, greaterThan(5));
    });

    test(
      'interpolates linear gradients smoothly instead of flattening to solid',
      () {
        const gradA =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">'
            '<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="0">'
            '<stop offset="0" stop-color="#ff0000"/>'
            '<stop offset="1" stop-color="#0000ff"/>'
            '</linearGradient></defs>'
            '<rect x="4" y="4" width="56" height="56" fill="url(#g)"/>'
            '</svg>';
        const gradB =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">'
            '<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="0">'
            '<stop offset="0" stop-color="#ffff00"/>'
            '<stop offset="1" stop-color="#00ffff"/>'
            '</linearGradient></defs>'
            '<rect x="4" y="4" width="56" height="56" fill="url(#g)"/>'
            '</svg>';
        final plan = FastSvgMorphPlan.fromStrings(gradA, gradB);
        final px = _renderMorphPixels(plan, 0.5, width: 64, height: 64);
        final leftOffset = (32 * 64 + 10) * 4;
        final rightOffset = (32 * 64 + 54) * 4;
        // Left side should be reddish/yellowish (high R, low B); right side
        // should be bluish/cyanish (high B, low R).
        expect(px[leftOffset + 2], greaterThan(180)); // R
        expect(px[leftOffset], lessThan(80)); // B
        expect(px[rightOffset], greaterThan(180)); // B
        expect(px[rightOffset + 2], lessThan(80)); // R
      },
    );

    test(
      'applies palette, idOverrides, group id inheritance, and round dots mid-morph',
      () {
        const svgA =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
            '<g id="badge"><rect x="2" y="2" width="20" height="20" fill="#ff0000"/></g>'
            '</svg>';
        const svgB =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
            '<g id="badge"><circle cx="12" cy="12" r="10" fill="#0000ff"/></g>'
            '</svg>';
        final plan = FastSvgMorphPlan.fromStrings(svgA, svgB);

        // Monochrome green palette overrides both endpoints at t = 0.5.
        final palPx = _renderMorphPixels(
          plan,
          0.5,
          context: const FastSvgDrawContext(
            palette: FastSvgPalette.monochrome(Color32(0xFF00FF00)),
          ),
        );
        final center = (32 * 64 + 32) * 4;
        expect(palPx[center + 1], greaterThan(230)); // G
        expect(palPx[center + 2], lessThan(20)); // R
        expect(palPx[center], lessThan(20)); // B

        // idOverrides matches the inherited <g id="badge">.
        final ovPx = _renderMorphPixels(
          plan,
          0.5,
          context: const FastSvgDrawContext(
            idOverrides: {
              'badge': FastSvgNodeOverride(fill: Color32(0xFF0000FF)),
            },
          ),
        );
        expect(ovPx[center], greaterThan(230)); // B
        expect(ovPx[center + 2], lessThan(20)); // R

        // Zero-length round-cap dot stays visible at t = 0.5.
        const dotSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
            'fill="none" stroke="#ffffff" stroke-width="4" stroke-linecap="round">'
            '<path d="M12 12 L12 12"/>'
            '</svg>';
        final dotPlan = FastSvgMorphPlan.fromStrings(dotSvg, dotSvg);
        expect(
          _countNonZeroPixels(_renderMorphPixels(dotPlan, 0.5)),
          greaterThan(10),
        );
      },
    );

    test(
      'directional velocity projection reverses sign when retargeting back to source',
      () {
        final sceneA = FastSvgDocument.parse(playSvg);
        final sceneB = FastSvgDocument.parse(stopSvg);
        final planAB = FastSvgMorphPlan(from: sceneA, to: sceneB);

        final snap = planAB.snapshot(0.5, velocity: 4.0);
        final reversePlan = FastSvgMorphPlan.fromSnapshot(snap, sceneA);
        final continuePlan = FastSvgMorphPlan.fromSnapshot(snap, sceneB);

        expect(reversePlan.projectedVelocity, lessThan(-2.0));
        expect(continuePlan.projectedVelocity, greaterThan(2.0));
      },
    );
  });
}

final class _SpyStrokeCanvas implements VectorCanvas {
  final List<({Rect2D bounds, int verbCount, double strokeWidth})> drawnPaths =
      [];
  int transformCalls = 0;

  void clear() {
    drawnPaths.clear();
    transformCalls = 0;
  }

  @override
  VectorBackendCapabilities get capabilities =>
      const VectorBackendCapabilities();

  @override
  VectorPathFactory get paths => const DartVectorPathFactory();

  @override
  void transform(Affine2D transform) {
    transformCalls++;
  }

  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) {
    final dp = path as DartVectorPath;
    drawnPaths.add((
      bounds: dp.getBounds(),
      verbCount: dp.verbCount,
      strokeWidth: paint.strokeWidth,
    ));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {}
}
