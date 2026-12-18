import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';
import 'package:fastvector/src/software/gradient_lut.dart';
import 'package:test/test.dart';

void main() {
  group('DartVectorPath packed SoA', () {
    test(
      'stores verbs and coordinates without closures and tracks revision',
      () {
        final path = DartVectorPath();
        expect(path.isEmpty, isTrue);
        expect(path.revision, 0);

        path
          ..moveTo(1, 2)
          ..lineTo(10, 2)
          ..quadraticTo(15, 5, 10, 12)
          ..cubicTo(8, 15, 4, 15, 1, 12)
          ..close();

        expect(path.isEmpty, isFalse);
        expect(path.verbCount, 5);
        expect(path.coordCount, 2 + 2 + 4 + 6);
        expect(
          path.verbsView,
          orderedEquals([
            PathVerb.moveTo,
            PathVerb.lineTo,
            PathVerb.quadTo,
            PathVerb.cubicTo,
            PathVerb.close,
          ]),
        );
        final revBefore = path.revision;
        path.fillType = FillRule2D.evenOdd;
        expect(path.revision, greaterThan(revBefore));

        // Self-addPath snapshots safely without infinite growth.
        path.addPath(path, const Offset2D(20, 0));
        expect(path.verbCount, 10);

        path.reset();
        expect(path.isEmpty, isTrue);
        expect(path.getBounds().isEmpty, isTrue);
      },
    );

    test(
      'getBounds computes exact analytic extrema for quad and cubic curves',
      () {
        // Quadratic curve from (0,0) -> control (50,100) -> (100,0):
        // peak y occurs at t = 0.5 => y = 50 (not 100!).
        final quad = DartVectorPath()
          ..moveTo(0, 0)
          ..quadraticTo(50, 100, 100, 0);
        final qb = quad.getBounds();
        expect(qb.left, closeTo(0, 1e-9));
        expect(qb.right, closeTo(100, 1e-9));
        expect(qb.top, closeTo(0, 1e-9));
        expect(qb.bottom, closeTo(50, 1e-9));

        // Cubic S-curve from (0,0) with controls (0,100) and (100,-100) to (100,0):
        // B_y(t) = 3*(1-t)^2*t*100 - 3*(1-t)*t^2*100 = 300*t*(1-t)*(1-2t)
        // Derivative zero at t = (3 +/- sqrt(3))/6 => |y_max| = 100 / (2*sqrt(3)) ≈ 28.867513.
        final cubic = DartVectorPath()
          ..moveTo(0, 0)
          ..cubicTo(0, 100, 100, -100, 100, 0);
        final cb = cubic.getBounds();
        final expectedPeak = 100.0 / (2.0 * math.sqrt(3.0));
        expect(cb.left, closeTo(0, 1e-9));
        expect(cb.right, closeTo(100, 1e-9));
        expect(cb.top, closeTo(-expectedPeak, 1e-6));
        expect(cb.bottom, closeTo(expectedPeak, 1e-6));
      },
    );

    test(
      'arcToSvg handles rotated ellipse, scaling, degenerate radii, and flags',
      () {
        // Semicircle from (10, 50) to (90, 50) with rx=40, ry=40.
        // In SVG Y-down coordinates: sweep=true (clockwise) arcs over the top (y=10),
        // sweep=false (counter-clockwise) arcs under the bottom (y=90).
        final topArc = DartVectorPath()
          ..moveTo(10, 50)
          ..arcToSvg(40, 40, 0, false, true, 90, 50);
        final topBounds = topArc.getBounds();
        expect(topBounds.top, closeTo(10, 0.2));
        expect(topBounds.bottom, closeTo(50, 0.2));

        final bottomArc = DartVectorPath()
          ..moveTo(10, 50)
          ..arcToSvg(40, 40, 0, false, false, 90, 50);
        final bottomBounds = bottomArc.getBounds();
        expect(bottomBounds.top, closeTo(50, 0.2));
        expect(bottomBounds.bottom, closeTo(90, 0.2));

        // Undersized radii (rx=10, ry=5 for distance 80) must auto-scale per SVG spec.
        final scaledArc = DartVectorPath()
          ..moveTo(0, 0)
          ..arcToSvg(10, 5, 30, true, true, 80, 0);
        expect(scaledArc.verbCount, greaterThan(1));
        expect(scaledArc.getBounds().width, greaterThanOrEqualTo(79.5));

        // Zero radius falls back to lineTo.
        final lineArc = DartVectorPath()
          ..moveTo(0, 0)
          ..arcToSvg(0, 20, 45, false, true, 50, 25);
        expect(
          lineArc.verbsView,
          orderedEquals([PathVerb.moveTo, PathVerb.lineTo]),
        );
      },
    );

    test('contains respects nonZero and evenOdd fill rules', () {
      DartVectorPath donut(FillRule2D rule) {
        final p = DartVectorPath()..fillType = rule;
        // Both squares wound clockwise.
        p.addRect(const Rect2D.fromLTWH(0, 0, 100, 100));
        p.addRect(const Rect2D.fromLTWH(25, 25, 50, 50));
        return p;
      }

      final nz = donut(FillRule2D.nonZero);
      final eo = donut(FillRule2D.evenOdd);
      expect(nz.contains(const Offset2D(10, 10)), isTrue);
      expect(eo.contains(const Offset2D(10, 10)), isTrue);
      expect(nz.contains(const Offset2D(50, 50)), isTrue);
      expect(eo.contains(const Offset2D(50, 50)), isFalse);
      expect(eo.contains(const Offset2D(150, 50)), isFalse);
    });

    test(
      'VectorPathMetric.getTangentForOffset returns position and unit tangent',
      () {
        final path = DartVectorPath()
          ..moveTo(0, 0)
          ..lineTo(100, 0)
          ..lineTo(100, 100);
        final metric = path.computeMetrics().single;
        expect(metric.length, closeTo(200, 1e-3));

        final mid1 = metric.getTangentForOffset(50)!;
        expect(mid1.position.dx, closeTo(50, 1e-3));
        expect(mid1.position.dy, closeTo(0, 1e-3));
        expect(mid1.vector.dx, closeTo(1, 1e-3));
        expect(mid1.vector.dy, closeTo(0, 1e-3));

        final mid2 = metric.getTangentForOffset(150)!;
        expect(mid2.position.dx, closeTo(100, 1e-3));
        expect(mid2.position.dy, closeTo(50, 1e-3));
        expect(mid2.vector.dx, closeTo(0, 1e-3));
        expect(mid2.vector.dy, closeTo(1, 1e-3));
      },
    );
  });

  group('VectorGradient transform, multi-stop SIMD, and focalRadius', () {
    test(
      'doc/logo.svg 5-stop blue-ribbon gradient qualifies for span fast path',
      () {
        final logoBlue = VectorGradient.linear(
          const Offset2D(695, 55),
          const Offset2D(275, 635),
          const [
            Color32(0xFF1FE0F4),
            Color32(0xFF1ACBF0),
            Color32(0xFF1294EC),
            Color32(0xFF0673F6),
            Color32(0xFF0364F7),
          ],
          const [0.0, 0.28, 0.58, 0.86, 1.0],
        );
        expect(SoftwareGradientSampler(logoBlue).supportsSpans, isTrue);

        // Hard step stops must still fall back to scalar semantics.
        final hardStop = VectorGradient.linear(
          Offset2D.zero,
          const Offset2D(100, 0),
          const [Color32(0xFFFF0000), Color32(0xFF0000FF), Color32(0xFF00FF00)],
          const [0.0, 0.5, 0.5],
        );
        expect(SoftwareGradientSampler(hardStop).supportsSpans, isFalse);
      },
    );

    for (final native in [false, true]) {
      test('gradientTransform matches scalar reference (native=$native)', () {
        final backend = SoftwareVectorBackend(preferNative: native);
        addTearDown(backend.dispose);

        Uint32List render(VectorGradient gradient, {bool reference = false}) {
          final surface = PixelBufferSurface(48, 32);
          final canvas = backend.openCanvas(surface);
          try {
            final paint = VectorPaint()..shader = gradient;
            if (reference) {
              paint.colorFilter = const VectorColorFilter.mode(
                Color32(0),
                BlendMode2D.dstOut,
              );
            }
            canvas.drawRect(const Rect2D.fromLTWH(0, 0, 48, 32), paint);
            return Uint32List.fromList(surface.buffer.typedList);
          } finally {
            canvas.dispose();
            surface.dispose();
          }
        }

        // 4:1 non-square objectBoundingBox + slight rotation.
        final bboxTransform = const Affine2D(40, 4, -2, 10, 4, 8);
        final linear = VectorGradient.linear(
          Offset2D.zero,
          const Offset2D(1, 0),
          const [Color32(0xFF1FE0F4), Color32(0xFF1294EC), Color32(0xFF0364F7)],
          const [0.0, 0.5, 1.0],
          transform: bboxTransform,
        );
        final radial = VectorGradient.radial(
          const Offset2D(0.5, 0.5),
          0.5,
          const [Color32(0xFFFCD514), Color32(0xFFF0AE04), Color32(0xFFDE9302)],
          const [0.0, 0.6, 1.0],
          transform: bboxTransform,
        );

        expect(render(linear), orderedEquals(render(linear, reference: true)));
        final actualRad = render(radial);
        final refRad = render(radial, reference: true);
        var maxRadDiff = 0;
        for (var i = 0; i < actualRad.length; i++) {
          for (var shift = 0; shift <= 24; shift += 8) {
            final d =
                (((actualRad[i] >>> shift) & 255) -
                        ((refRad[i] >>> shift) & 255))
                    .abs();
            if (d > maxRadDiff) maxRadDiff = d;
          }
        }
        expect(maxRadDiff, lessThanOrEqualTo(1));

        // Singular gradient transform paints nothing safely.
        final singular = VectorGradient.linear(
          Offset2D.zero,
          const Offset2D(1, 0),
          const [Color32(0xFFFF0000), Color32(0xFF0000FF)],
          const [0.0, 1.0],
          transform: const Affine2D(0, 0, 0, 0, 0, 0),
        );
        expect(render(singular), everyElement(0));
      });
    }

    test('radial gradient focalRadius (fr) paints inner solid core and smooth ring', () {
      final gradient = VectorGradient.radial(
        const Offset2D(20, 20),
        16,
        const [Color32(0xFFFF0000), Color32(0xFF0000FF)],
        const [0.0, 1.0],
        focal: const Offset2D(20, 20),
        focalRadius: 6,
      );
      final sampler = SoftwareGradientSampler(gradient);
      expect(sampler.supportsSpans, isFalse);

      // Inside r0 = 6 => clamped to stop 0 (red).
      final inside = sampler.sample(20, 20);
      expect((inside >>> 16) & 255, 255);
      expect(inside & 255, 0);

      // Halfway between r0=6 and r1=16 (at r=11) => t = 0.5 (~purple).
      final mid = sampler.sample(31, 20);
      expect((mid >>> 16) & 255, inInclusiveRange(125, 130));
      expect(mid & 255, inInclusiveRange(125, 130));

      // Outside r1 = 16 => clamped to stop 1 (blue).
      final outside = sampler.sample(38, 20);
      expect((outside >>> 16) & 255, 0);
      expect(outside & 255, 255);
    });
  });

  group('SVG dash zero-length dots', () {
    test('dashPolyPath emits 6 dot contours for M 2 4 H 22 with [0, 4]', () {
      final line = PolyPath()
        ..beginContour(false)
        ..addVertex(2, 4)
        ..addVertex(22, 4)
        ..endContour();
      final scratch = Float64Scratch();
      final legacy = PolyPath();
      dashPolyPath(line, Float64List.fromList([0, 4]), 4, 0, legacy, scratch);
      expect(legacy.contourCount, 0);

      final svgDashed = PolyPath();
      dashPolyPath(
        line,
        Float64List.fromList([0, 4]),
        4,
        0,
        svgDashed,
        scratch,
        emitZeroLengthDots: true,
      );
      expect(svgDashed.contourCount, 6);
      final xs = [
        for (var i = 0; i < 6; i++) svgDashed.vx[svgDashed.contourStart[i]],
      ];
      expect(xs, orderedEquals([2.0, 6.0, 10.0, 14.0, 18.0, 22.0]));

      // Rendering those 6 dot contours with round cap produces 6 distinct ink clusters.
      final backend = SoftwareVectorBackend(preferNative: false);
      addTearDown(backend.dispose);
      final surface = PixelBufferSurface(24, 8);
      addTearDown(surface.dispose);
      final canvas = backend.openCanvas(surface);
      addTearDown(canvas.dispose);
      canvas.drawPolyPath(
        svgDashed,
        VectorPaint()
          ..style = VectorStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap2D.round
          ..color = const Color32(0xFF000000),
      );
      final row4 = surface.buffer.typedList.sublist(4 * 24, 5 * 24);
      var clusters = 0;
      var inCluster = false;
      for (final px in row4) {
        if ((px >>> 24) > 0) {
          if (!inCluster) clusters++;
          inCluster = true;
        } else {
          inCluster = false;
        }
      }
      expect(clusters, 6);
    });
  });

  group('MatteMode2D.svgLuminance (BT.709) & Porter-Duff BlendMode2D', () {
    test(
      'svgLuminance uses BT.709 weights while luma keeps BT.601 for Lottie',
      () {
        final backend = SoftwareVectorBackend(preferNative: false);
        addTearDown(backend.dispose);

        int sampleAlpha(Color32 maskColor, MatteMode2D mode) {
          final surface = PixelBufferSurface(16, 16);
          final canvas = backend.openCanvas(surface);
          try {
            const rect = Rect2D.fromLTWH(0, 0, 16, 16);
            canvas.compositeMatte(
              rect,
              mode: mode,
              content: (c) => c.drawRect(
                rect,
                VectorPaint()..color = const Color32(0xFF000000),
              ),
              matte: (c) => c.drawRect(rect, VectorPaint()..color = maskColor),
            );
            return surface.buffer.typedList[8 * 16 + 8] >>> 24;
          } finally {
            canvas.dispose();
            surface.dispose();
          }
        }

        // BT.601 (Lottie): 76, 150, 29
        expect(sampleAlpha(const Color32(0xFFFF0000), MatteMode2D.luma), 76);
        expect(sampleAlpha(const Color32(0xFF00FF00), MatteMode2D.luma), 150);
        expect(sampleAlpha(const Color32(0xFF0000FF), MatteMode2D.luma), 29);

        // BT.709 (SVG / rsvg-convert): 54, 182..183, 18
        expect(
          sampleAlpha(const Color32(0xFFFF0000), MatteMode2D.svgLuminance),
          54,
        );
        expect(
          sampleAlpha(const Color32(0xFF00FF00), MatteMode2D.svgLuminance),
          inInclusiveRange(182, 183),
        );
        expect(
          sampleAlpha(const Color32(0xFF0000FF), MatteMode2D.svgLuminance),
          18,
        );
      },
    );

    test(
      'Porter-Duff modes (srcOut, dstOver, srcATop, dstATop, clear, src, dst)',
      () {
        final backend = SoftwareVectorBackend(preferNative: false);
        addTearDown(backend.dispose);

        int blendCenter(BlendMode2D mode) {
          final surface = PixelBufferSurface(16, 16);
          final canvas = backend.openCanvas(surface);
          try {
            // Destination: opaque blue on left half (0..12)
            canvas.drawRect(
              const Rect2D.fromLTWH(0, 0, 12, 16),
              VectorPaint()..color = const Color32(0xFF0000FF),
            );
            // Source: opaque red on right half (4..16), overlapping at x=8
            canvas.drawRect(
              const Rect2D.fromLTWH(4, 0, 12, 16),
              VectorPaint()
                ..color = const Color32(0xFFFF0000)
                ..blendMode = mode,
            );
            return surface.buffer.typedList[8 * 16 + 8];
          } finally {
            canvas.dispose();
            surface.dispose();
          }
        }

        // Overlap pixel (x=8): dst=opaque blue (0xFF0000FF), src=opaque red (0xFFFF0000)
        expect(blendCenter(BlendMode2D.clear), 0);
        expect(blendCenter(BlendMode2D.src), 0xFFFF0000);
        expect(blendCenter(BlendMode2D.dst), 0xFF0000FF);
        expect(blendCenter(BlendMode2D.dstOver), 0xFF0000FF);
        expect(blendCenter(BlendMode2D.srcOut), 0); // masked out by opaque dst!
        expect(blendCenter(BlendMode2D.srcATop), 0xFFFF0000);
        expect(blendCenter(BlendMode2D.dstATop), 0xFF0000FF);
      },
    );
  });

  test('drawRoundedRect supports independent rx and ry', () {
    final backend = SoftwareVectorBackend(preferNative: false);
    addTearDown(backend.dispose);

    Uint32List draw(double rx, double? ry) {
      final surface = PixelBufferSurface(32, 32);
      final canvas = backend.openCanvas(surface);
      try {
        canvas.drawRoundedRect(
          const Rect2D.fromLTWH(2, 2, 28, 28),
          rx,
          VectorPaint()..color = const Color32(0xFF000000),
          radiusY: ry,
        );
        return Uint32List.fromList(surface.buffer.typedList);
      } finally {
        canvas.dispose();
        surface.dispose();
      }
    }

    expect(draw(12, 3), isNot(orderedEquals(draw(12, 12))));
  });
}
