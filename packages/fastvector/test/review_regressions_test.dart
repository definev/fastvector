import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';
import 'package:fastvector/kernels.dart';
import 'package:fastvector/src/geometry/vector_path.dart' show PolylineSink;
import 'package:fastvector/src/software/gradient_lut.dart';
import 'package:fastvector/src/software/vector_pixels.dart';
import 'package:test/test.dart';

void main() {
  group('Geometry & path regressions', () {
    test('flattenBezierContour applies transform when reverse is true', () {
      // Triangle in local space: (0,0), (10,0), (0,10) with zero tangents.
      final pts = Float32List.fromList([
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        0,
        0,
        0,
        0,
      ]);
      final forward = PolyPath();
      final reversed = PolyPath();
      const transform = (2.0, 0.0, 0.0, 2.0, 100.0, 50.0);

      flattenBezierContour(
        pts,
        3,
        true,
        true,
        false,
        0.0625,
        forward,
        transform: transform,
        useNativeBezier: false,
      );
      flattenBezierContour(
        pts,
        3,
        true,
        true,
        true,
        0.0625,
        reversed,
        transform: transform,
        useNativeBezier: false,
      );

      expect(reversed.vertexCount, 3);
      for (var i = 0; i < reversed.vertexCount; i++) {
        expect(reversed.vx[i], greaterThanOrEqualTo(100.0));
        expect(reversed.vy[i], greaterThanOrEqualTo(50.0));
      }
      // Reversed closed contour starts at vertex 0 -> (100, 50), then 2 -> (100, 70), then 1 -> (120, 50).
      expect(reversed.vx.sublist(0, 3), [100.0, 100.0, 120.0]);
      expect(reversed.vy.sublist(0, 3), [50.0, 70.0, 50.0]);
    });

    test('PolylineSink.arcTo respects forceMoveTo == false', () {
      final sink = PolylineSink();
      sink.moveTo(0, 0);
      sink.arcTo(const Rect2D.fromLTWH(10, 0, 10, 10), 0, math.pi / 2, false);
      sink.close();
      expect(sink.output.contourCount, 1);
      expect(sink.output.vx[0], 0.0);
      expect(sink.output.vy[0], 0.0);
    });

    test(
      'dashPolyPath handles empty pattern, non-finite offset, and tiny intervals',
      () {
        final src = PolyPath()
          ..beginContour(false)
          ..addVertex(0, 0)
          ..addVertex(100, 0)
          ..endContour();
        final dst = PolyPath();
        final scratch = Float64Scratch();

        // Empty values with positive cycle must not throw RangeError.
        dashPolyPath(src, Float64List(0), 10.0, 0.0, dst, scratch);
        expect(dst.contourCount, 0);

        // Non-finite offset must not throw or hang.
        dashPolyPath(
          src,
          Float64List.fromList([5.0, 5.0]),
          10.0,
          double.nan,
          dst,
          scratch,
        );
        expect(dst.contourCount, 0);

        // Tiny intervals where distance + remaining == distance must terminate.
        dashPolyPath(
          src,
          Float64List.fromList([1e-16, 1e-16]),
          2e-16,
          0.0,
          dst,
          scratch,
        );
        // Should terminate cleanly without hanging.

        // Negative tiny offset where (-1e-20) % cycle == cycle must not extrapolate backward.
        dst.clear();
        dashPolyPath(
          src,
          Float64List.fromList([3.0, 7.0]),
          10.0 + 1e-15,
          -1e-20,
          dst,
          scratch,
        );
        for (var i = 0; i < dst.vertexCount; i++) {
          expect(dst.vx[i], greaterThanOrEqualTo(0.0));
        }
      },
    );

    test('PolygonBoolean handles shallow crossing edges cleanly', () {
      // Two overlapping rectangles whose top edges cross at a very shallow angle
      // (y=0 vs y=5e-6.. -5e-6 over x=0..100).
      final a = PolyPath()
        ..beginContour(true)
        ..addVertex(0, 0)
        ..addVertex(100, 0)
        ..addVertex(100, 10)
        ..addVertex(0, 10)
        ..endContour();
      final b = PolyPath()
        ..beginContour(true)
        ..addVertex(0, 5e-6)
        ..addVertex(100, -5e-6)
        ..addVertex(100, 15)
        ..addVertex(0, 15)
        ..endContour();
      final out = PolyPath();
      final scratch = PolygonBooleanScratch();
      final ok = booleanPolyPaths(a, b, 2, out, scratch); // union
      expect(ok, isTrue);
      expect(out.contourCount, greaterThan(0));
    });

    test(
      'PolygonBoolean handles chain of micro-segments without breaking contour',
      () {
        // Build a square where the top edge has 100 micro-steps of 5e-8 each
        // (dx^2 + dy^2 = 2.5e-15 <= 1e-14, total span = 5e-6 > _snapEps 2.5e-6).
        final a = PolyPath()..beginContour(true);
        a.addVertex(0, 0);
        for (var i = 1; i <= 100; i++) {
          // Bypass addVertex L1 dedup via appendTransformed-like direct vertices
          // or alternate slightly so L1 > 1e-7 while L2^2 <= 1e-14:
          // (6e-8, 6e-8) has L1 = 1.2e-7 > 1e-7, L2^2 = 7.2e-15 <= 1e-14!
          a.addVertex(i * 6e-8, (i.isOdd ? 6e-8 : 0.0));
        }
        a
          ..addVertex(10, 0)
          ..addVertex(10, 10)
          ..addVertex(0, 10)
          ..endContour();
        final b = PolyPath()
          ..beginContour(true)
          ..addVertex(5, 5)
          ..addVertex(15, 5)
          ..addVertex(15, 15)
          ..addVertex(5, 15)
          ..endContour();
        final out = PolyPath();
        final scratch = PolygonBooleanScratch();
        final ok = booleanPolyPaths(a, b, 2, out, scratch); // union
        expect(ok, isTrue);
        expect(out.contourCount, greaterThan(0));
      },
    );
  });

  group('Scanline rasterizer & RleSpans regressions', () {
    test(
      'sparse rasterizer handles negative clipY0 and clears stale _rowHead after trim',
      () {
        final r = FtScanlineRasterizer(16);
        final poly = PolyPath()
          ..beginContour(true)
          ..addVertex(2, -4)
          ..addVertex(8, -4)
          ..addVertex(8, 4)
          ..addVertex(2, 4)
          ..endContour();
        final spans = RleSpans();
        addTearDown(spans.dispose);

        // clipY0 < 0 forces sparse path; must not throw RangeError on _rowHead[ey].
        r.rasterizePolyPath(poly, false, spans, 0, -6, 12, 12);
        expect(spans.spanCount, greaterThan(0));
        expect(spans.minY, greaterThanOrEqualTo(0));

        // Un-swept begin/lineTo followed by trimIfOversized must not leave stale _rowHead.
        r.begin(0, 0, 16, 16);
        r.moveTo(1, 1);
        r.lineTo(1, 10);
        r.trimIfOversized(aggressive: false);

        spans.clear();
        r.begin(0, 0, 16, 16);
        r.moveTo(5, 2);
        r.lineTo(5, 4);
        r.lineTo(7, 4);
        r.lineTo(7, 2);
        r.lineTo(5, 2);
        r.sweep(false, spans);
        expect(spans.spanCount, 2);
        expect(spans.minX, 5);
        expect(spans.maxX, 7);
      },
    );

    test(
      'FtScanlineRasterizer.rasterizePolyPathSolid rejects invalid stride/x-bounds',
      () {
        final r = FtScanlineRasterizer(16);
        final poly = PolyPath()
          ..beginContour(true)
          ..addVertex(0, 0)
          ..addVertex(10, 0)
          ..addVertex(10, 5)
          ..addVertex(0, 5)
          ..endContour();
        final dst = Uint32List(80);
        // Negative stride where firstIdx >= 0 and lastEndIdx <= dst.length!
        expect(
          () => r.rasterizePolyPathSolid(
            poly,
            false,
            0,
            0,
            10,
            5,
            dst,
            0,
            10,
            -10,
            0xFFFF0000,
          ),
          throwsRangeError,
        );
        // x0 < dstOriginX where firstIdx >= 0 (cross-row wraparound).
        expect(
          () => r.rasterizePolyPathSolid(
            poly,
            false,
            0,
            1,
            10,
            5,
            dst,
            5,
            0,
            16,
            0xFFFF0000,
          ),
          throwsRangeError,
        );
      },
    );

    test('RleSpans.scaleCoverage updates bounding box and clamps opacity', () {
      final spans = RleSpans();
      final probe = RleSpans();
      addTearDown(() {
        spans.dispose();
        probe.dispose();
      });
      probe.addSpan(5, 10, 4, 256);

      // Opacity = 1 drops coverage=10 to 0: spanCount becomes 0, bbox must clear!
      spans.addSpan(5, 10, 4, 10);
      spans.scaleCoverage(1);
      expect(spans.spanCount, 0);
      expect(spans.overlaps(probe), isFalse);

      // Opacity < 0 must clear cleanly, not corrupt packed len.
      spans.addSpan(5, 10, 4, 128);
      spans.scaleCoverage(-5);
      expect(spans.spanCount, 0);

      // Opacity > 256 must clamp, not corrupt packed len.
      spans.addSpan(5, 10, 4, 128);
      spans.scaleCoverage(300);
      expect(spans.spanCount, 1);
      expect(spans.data[1] >>> 8, 4);
      expect((spans.data[1] & 255) + 1, 128);
    });
  });

  group('Compositing, gradient & software backend regressions', () {
    test('compositeMatteDart rejects negative dstColOffset safely', () {
      final target = Uint32List(160);
      final layer = Uint32List(16 * 2)..fillRange(0, 32, 0xFFFF0000);
      final matte = Uint32List(16 * 2)..fillRange(0, 32, 0xFFFFFFFF);
      // dstOriginX = 4, bx0 = 0 => dstColOffset = -4 (aligned to 4!),
      // by0 = 1, dstOriginY = 0, dstStride = 16 => firstDst = 12 >= 0!
      // Previously entered SIMD unchecked and wrote to target[0x3FFFFFFFFFFFFFFF].
      compositeMatteDart(
        target,
        4,
        0,
        16,
        layer,
        matte,
        16,
        2,
        0,
        1,
        false,
        false,
        0,
      );
      expect(target, everyElement(0));
    });

    test(
      'compositing span decoders mask y >= 32768 without sign extension',
      () {
        const y = 32768;
        final clip = RleSpans();
        addTearDown(clip.dispose);
        clip.addSpan(y, 0, 2, 256);

        // 1. compositeMatteWithClipMaskDart
        final target = Uint32List(2);
        final layer = Uint32List.fromList([0xFFFF0000, 0xFFFF0000]);
        final matte = Uint32List.fromList([0xFFFFFFFF, 0xFFFFFFFF]);
        compositeMatteWithClipMaskDart(
          target,
          0,
          y,
          2,
          layer,
          matte,
          2,
          1,
          0,
          y,
          false,
          false,
          0,
          clip,
        );
        expect(target, [0xFFFF0000, 0xFFFF0000]);

        // 2. compositeInnerShadow
        final shadowDst = Uint32List(2);
        compositeInnerShadow(
          0xFF000000,
          255,
          0,
          layer,
          0,
          y,
          2,
          (0, y, 2, y + 1),
          shadowDst,
          0,
          y,
          2,
          (0, y, 2, y + 1),
          0,
          0,
          0,
          0,
          false,
          true,
          clip,
        );
        expect(shadowDst, [0xFFFF0000, 0xFFFF0000]);

        // 3. fillFocalGradientSpans
        final gradDst = Uint32List(2);
        final lut = Uint32List(1024)..fillRange(0, 1024, 0xFF00FF00);
        fillFocalGradientSpans(
          gradDst,
          0,
          y,
          2,
          clip,
          lut,
          255,
          0,
          (1, 0, 0, 1, 0, 0),
          1,
          y.toDouble(),
          10,
          (0.2, 0.0),
        );
        expect(gradDst, [0xFF00FF00, 0xFF00FF00]);
      },
    );

    test('compositeInnerShadow respects inPlace: true with clipMask', () {
      final clip = RleSpans();
      addTearDown(clip.dispose);
      clip.addSpan(0, 0, 4, 256);

      final srcA = Uint32List.fromList([
        0x80800000,
        0x80800000,
        0x80800000,
        0x80800000,
      ]);
      final outRef = Uint32List(4);
      compositeInnerShadow(
        0xFF000000,
        255,
        0,
        srcA,
        0,
        0,
        4,
        (0, 0, 4, 1),
        outRef,
        0,
        0,
        4,
        (0, 0, 4, 1),
        1,
        0,
        0,
        0,
        false,
        false,
        clip,
      );

      final inPlaceBuf = Uint32List.fromList(srcA);
      compositeInnerShadow(
        0xFF000000,
        255,
        0,
        inPlaceBuf,
        0,
        0,
        4,
        (0, 0, 4, 1),
        inPlaceBuf,
        0,
        0,
        4,
        (0, 0, 4, 1),
        1,
        0,
        0,
        0,
        true,
        false,
        clip,
      );
      expect(inPlaceBuf, orderedEquals(outRef));
    });

    test('SoftwareGradientSampler handles focal outside radius and huge endpoints', () {
      // Focal at (20, 0) outside circle center (0, 0), radius 10 => k = 1 - 4 = -3.
      final focalOutside = VectorGradient.radial(
        Offset2D.zero,
        10,
        const [Color32(0xFF000000), Color32(0xFFFFFFFF)],
        const [0.0, 1.0],
        focal: const Offset2D(20, 0),
      );
      final sampler = SoftwareGradientSampler(focalOutside);
      // Point at (20, 100) is strictly outside the cone => must be transparent (0).
      expect(sampler.sample(20, 100), 0);
      // Point at (30, 0) is behind the focus (dot > 0, no t >= 0 root) => transparent (0).
      expect(sampler.sample(30, 0), 0);
      // Point at (10, 0) is on the circle boundary t=1 => white (0xFFFFFFFF).
      expect(sampler.sample(10, 0), 0xFFFFFFFF);

      // Huge linear gradient endpoints where lengthSquared overflows to infinity.
      final hugeLinear = VectorGradient.linear(
        Offset2D.zero,
        const Offset2D(1e200, 1e200),
        const [Color32(0xFF000000), Color32(0xFFFFFFFF)],
        const [0.0, 1.0],
      );
      final hugeSampler = SoftwareGradientSampler(hugeLinear);
      expect(() => hugeSampler.sample(1, 1), returnsNormally);
    });

    test(
      'filterVectorPixel and SoftwareVectorCanvas handle extreme/NaN inputs without throwing',
      () {
        final hugeMatrix = VectorMatrixFilter([
          1e308,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
        expect(filterVectorPixel(0xFFFFFFFF, hugeMatrix), 0xFFFFFFFF);

        final backend = SoftwareVectorBackend(preferNative: false);
        final surface = PixelBufferSurface(16, 16);
        final canvas = backend.openCanvas(surface);
        addTearDown(() {
          canvas.dispose();
          surface.dispose();
          backend.dispose();
        });

        expect(
          () => canvas.drawRect(
            const Rect2D.fromLTWH(0, 0, 10, 10),
            VectorPaint()
              ..style = VectorStyle.stroke
              ..strokeWidth = double.nan,
          ),
          returnsNormally,
        );
        expect(
          () => canvas.drawRoundedRect(
            const Rect2D.fromLTWH(0, 0, 10, 10),
            double.nan,
            VectorPaint(),
          ),
          returnsNormally,
        );
        expect(() {
          canvas.saveLayer(
            const Rect2D.fromLTRB(double.nan, 0, 10, 10),
            VectorPaint(),
          );
          canvas.restore();
        }, returnsNormally);
      },
    );

    test('PixelBufferSurface rejects overflowing rowStride', () {
      expect(
        () => PixelBufferSurface(1, 1000, rowStride: 3000000),
        throwsArgumentError,
      );
    });

    test(
      'SoftwareVectorWorkspace.dispose prevents zombie native re-allocation',
      () {
        final ws = SoftwareVectorWorkspace(preferNative: true);
        ws.dispose();
        expect(ws.nativeCoverage, isNull);
        expect(ws.tileEngine, isNull);
      },
    );

    test('RasterProfiler does not eagerly allocate NativeTileEngine', () {
      final ws = SoftwareVectorWorkspace(preferNative: true);
      final dst = NativePixelBuffer(16 * 16);
      addTearDown(() {
        ws.dispose();
        dst.dispose();
      });
      final profiler = RasterProfiler();
      profiler.beginFrame(ws, dst, 16, 16, 16);
      expect(ws.activeTileEngine, isNull);
      profiler.endFrame(ws, dst, 16, 16, 16, 100);
      expect(ws.activeTileEngine, isNull);
    });
  });

  group('Native FFI & C kernel regressions', () {
    test(
      'NativePixelBuffer and NativeSpansBuffer dispose invalidates typedList and blocks UAF',
      () {
        final px = NativePixelBuffer(8);
        px.dispose();
        px.dispose(); // idempotent
        expect(px.typedList, isEmpty);
        expect(() => px.reallocate(16, 4), throwsStateError);
        expect(() => px.slice(0, 4), throwsStateError);

        final sp = NativeSpansBuffer(8);
        sp.dispose();
        sp.dispose(); // idempotent
        expect(sp.typedList, isEmpty);
        expect(() => sp.reallocate(16, 4), throwsStateError);
      },
    );

    test(
      'NativeCoverageWorkspace and NativeTileEngine dispose are idempotent',
      () {
        final cov = NativeCoverageWorkspace.tryCreate();
        if (cov == null) return;
        final tile = NativeTileEngine.tryCreate(cov);
        if (tile != null) {
          tile.dispose();
          tile.dispose(); // must not double-free
        }
        cov.dispose();
        cov.dispose(); // must not double-free
      },
    );

    test(
      'NativeCoverageWorkspace.raster handles zero-length spans and invalid contour indices',
      () {
        final cov = NativeCoverageWorkspace.tryCreate();
        if (cov == null) return;
        addTearDown(cov.dispose);

        final vx = Float32List.fromList([1, 5, 5, 1]);
        final vy = Float32List.fromList([1, 1, 5, 5]);
        final s = Int32List.fromList([0]);
        final e = Int32List.fromList([4]);

        final zeroSpans = NativeSpansBuffer(0);
        addTearDown(zeroSpans.dispose);
        // Must not infinite-loop on 0 * 2 == 0!
        final n = cov.raster(vx, vy, s, e, 4, 1, false, 0, 0, 8, 8, zeroSpans);
        expect(n, anyOf(equals(-2), greaterThan(0)));

        // Malformed contour end > nv must return -2, not read OOB in fallback.
        final badE = Int32List.fromList([999999]);
        final spans = NativeSpansBuffer(16);
        addTearDown(spans.dispose);
        expect(cov.raster(vx, vy, s, badE, 4, 1, false, 0, 0, 8, 8, spans), -2);
      },
    );

    test('nativeGradientSpans clamps opacity > 255 and <= 0 consistently', () {
      if (!isNativeGradientSupported) return;
      final dst = NativePixelBuffer(16);
      final spans = NativeSpansBuffer(4);
      final lut = NativePixelBuffer(1024);
      addTearDown(() {
        dst.dispose();
        spans.dispose();
        lut.dispose();
      });
      lut.typedList.fillRange(0, 1024, 0xFF336699);
      spans.typedList[0] = 0; // y=0, x=0
      spans.typedList[1] = (4 << 8) | 255; // len=4, cov=256

      // opacity = 256 previously truncated to 0 in NEON (rendering transparent!).
      final ok = nativeGradientSpans(
        dst,
        0,
        0,
        4,
        spans,
        1,
        lut,
        256,
        0,
        false,
        1,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        4,
        0,
      );
      expect(ok, isTrue);
      expect(dst.typedList.sublist(0, 4), everyElement(0xFF336699));

      // Negative opacity must be transparent (no-op), not wrap to huge uint32.
      dst.typedList.fillRange(0, 16, 0);
      final okNeg = nativeGradientSpans(
        dst,
        0,
        0,
        4,
        spans,
        1,
        lut,
        -1,
        0,
        false,
        1,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        4,
        0,
      );
      expect(okNeg, isTrue);
      expect(dst.typedList.sublist(0, 4), everyElement(0));
    });

    test(
      'NativeTileEngine mid-frame flush + final flush does not crash next frame',
      () {
        final cov = NativeCoverageWorkspace.tryCreate();
        if (cov == null) return;
        final tile = NativeTileEngine.tryCreate(cov);
        if (tile == null) {
          cov.dispose();
          return;
        }
        addTearDown(() {
          tile.dispose();
          cov.dispose();
        });

        final dst = NativePixelBuffer(16 * 16);
        addTearDown(dst.dispose);
        final vx = Float32List.fromList([2, 10, 10, 2]);
        final vy = Float32List.fromList([2, 2, 10, 10]);
        final s = Int32List.fromList([0]);
        final e = Int32List.fromList([4]);

        // Frame 1: mid-frame flush with 0 prior commands, then push + final flush.
        tile.beginFrame(16, 16, temporalMode: true, dstHasPrev: false);
        tile.flush(dst, 0, 0, 16, loadBackdrop: false, isFinal: false);
        tile.pushPoly(vx, vy, s, e, 4, 1, 0, 0, 16, 16, false, 0xFFFF0000);
        tile.flush(dst, 0, 0, 16, loadBackdrop: true, isFinal: true);

        // Frame 2: previously dereferenced NULL prev_sigs!
        tile.beginFrame(16, 16, temporalMode: true, dstHasPrev: false);
        tile.pushPoly(vx, vy, s, e, 4, 1, 0, 0, 16, 16, false, 0xFF00FF00);
        tile.flush(dst, 0, 0, 16, loadBackdrop: false, isFinal: true);
        expect(dst.typedList[4 * 16 + 4], 0xFF00FF00);
      },
    );

    test(
      'NativeTileEngine.flush rejects undersized dst or positive origin safely',
      () {
        final cov = NativeCoverageWorkspace.tryCreate();
        if (cov == null) return;
        final tile = NativeTileEngine.tryCreate(cov);
        if (tile == null) {
          cov.dispose();
          return;
        }
        addTearDown(() {
          tile.dispose();
          cov.dispose();
        });

        final small = NativePixelBuffer(8);
        addTearDown(small.dispose);
        tile.beginFrame(16, 16, temporalMode: false, dstHasPrev: false);
        // Undersized dst must be rejected without overflowing heap.
        tile.flush(small, 0, 0, 16, loadBackdrop: false, isFinal: true);
        // Positive origin must be rejected without underflowing heap.
        final full = NativePixelBuffer(16 * 16);
        addTearDown(full.dispose);
        tile.beginFrame(16, 16, temporalMode: false, dstHasPrev: false);
        tile.flush(full, 4, 0, 16, loadBackdrop: false, isFinal: true);
      },
    );

    test(
      'NativeCoverageWorkspace handles wide offscreen edge (x < -32768) without 32-bit overflow',
      () {
        final cov = NativeCoverageWorkspace.tryCreate();
        if (cov == null) return;
        addTearDown(cov.dispose);

        // Edge from (-40000, 0) to (1.5, 1) has span=2 (1-0+1 < 3) on row 0,
        // triggering (((ex1 + 1) << 8) - x1) * delta signed 32-bit overflow in C!
        final poly = PolyPath()
          ..beginContour(true)
          ..addVertex(-40000, 0)
          ..addVertex(1.5, 1)
          ..addVertex(1.5, 8)
          ..addVertex(-40000, 8)
          ..endContour();
        final dartBackend = SoftwareVectorBackend(preferNative: false);
        final nativeBackend = SoftwareVectorBackend(preferNative: true);
        final sDart = PixelBufferSurface(16, 8);
        final sNative = PixelBufferSurface(16, 8);
        addTearDown(() {
          dartBackend.dispose();
          nativeBackend.dispose();
          sDart.dispose();
          sNative.dispose();
        });
        final paint = VectorPaint()..color = const Color32(0xFFFF0000);
        dartBackend.drawPolyPath(sDart, poly, paint);
        nativeBackend.drawPolyPath(sNative, poly, paint);
        expect(sNative.buffer.typedList, orderedEquals(sDart.buffer.typedList));
      },
    );

    test('NativeTileEngine rejects out-of-bounds contour indices safely', () {
      final cov = NativeCoverageWorkspace.tryCreate();
      if (cov == null) return;
      final tile = NativeTileEngine.tryCreate(cov);
      if (tile == null) {
        cov.dispose();
        return;
      }
      addTearDown(() {
        tile.dispose();
        cov.dispose();
      });

      final vx = Float32List.fromList([0, 8, 8, 0]);
      final vy = Float32List.fromList([0, 0, 8, 8]);
      final badStarts = [
        Int32List.fromList([-1]),
        Int32List.fromList([2]),
        Int32List.fromList([0]),
      ];
      final badEnds = [
        Int32List.fromList([4]),
        Int32List.fromList([1]),
        Int32List.fromList([99]),
      ];
      final closed = Uint8List.fromList([1]);
      final scratch = Float64List(32);
      final outX = Float32List(64);
      final outY = Float32List(64);
      final outS = Int32List(16);
      final outE = Int32List(16);
      final lut = NativePixelBuffer(1024);
      addTearDown(lut.dispose);
      lut.typedList.fillRange(0, 1024, 0xFFFF0000);

      tile.beginFrame(16, 16, temporalMode: false, dstHasPrev: false);
      for (var i = 0; i < badStarts.length; i++) {
        final s = badStarts[i];
        final e = badEnds[i];
        expect(
          tile.pushPoly(vx, vy, s, e, 4, 1, 0, 0, 16, 16, false, 0xFFFF0000),
          -2,
        );
        expect(
          tile.pushPolyXform(
            vx,
            vy,
            s,
            e,
            4,
            1,
            1,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            16,
            16,
            false,
            0xFFFF0000,
            0,
          ),
          -2,
        );
        expect(
          tile.pushStroke(
            vx,
            vy,
            4,
            s,
            e,
            closed,
            1,
            1.0,
            0,
            0,
            4.0,
            0.25,
            scratch,
            outX,
            outY,
            64,
            outS,
            outE,
            16,
            1,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            16,
            16,
            0xFFFF0000,
          ),
          -2,
        );
        expect(
          tile.pushGradient(
            vx,
            vy,
            s,
            e,
            4,
            1,
            0,
            0,
            16,
            16,
            false,
            lut,
            true,
            255,
            false,
            1,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            16,
            0,
          ),
          -2,
        );
      }
    });

    test(
      'SoftwareVectorCanvas clamps out-of-bounds compositeSurfaces, compositeScratchSurface, and drawImageRect src',
      () {
        for (final preferNative in [false, true]) {
          final backend = SoftwareVectorBackend(preferNative: preferNative);
          final dst = PixelBufferSurface(10, 10);
          final src = PixelBufferSurface(6, 6);
          addTearDown(() {
            backend.dispose();
            dst.dispose();
            src.dispose();
          });
          src.buffer.typedList.fillRange(
            0,
            src.buffer.typedList.length,
            0xFF00FF00,
          );
          final canvas = backend.openCanvas(dst);
          addTearDown(canvas.dispose);

          // Must not throw RangeError on negative or overflowing destination origins.
          canvas.compositeScratchSurface(src, -3, -2);
          expect(dst.buffer.typedList[0], 0xFF00FF00);
          expect(dst.buffer.typedList[3 * 10 + 2], 0xFF00FF00);
          expect(dst.buffer.typedList[4 * 10 + 3], 0);

          dst.buffer.typedList.fillRange(0, dst.buffer.typedList.length, 0);
          canvas.compositeSurfaces(dst, 7, 8, src, 0, 0, 6, 6, opacity: 300);
          expect(dst.buffer.typedList[8 * 10 + 7], 0xFF00FF00);
          expect(dst.buffer.typedList[9 * 10 + 9], 0xFF00FF00);

          // Out-of-bounds src (-10..10 on 10x10 image) must map the valid [0..10]
          // slice only to the right half of dst [5..10), not stretch across [0..10).
          dst.buffer.typedList.fillRange(0, dst.buffer.typedList.length, 0);
          final imgPx = Uint32List(10 * 10)..fillRange(0, 100, 0xFFFF0000);
          final img = PixelVectorImage.fromPremultipliedBgra(10, 10, imgPx);
          canvas.drawImageRect(
            img,
            const Rect2D.fromLTRB(-10, 0, 10, 10),
            const Rect2D.fromLTRB(0, 0, 10, 10),
            VectorPaint(),
          );
          expect(dst.buffer.typedList[5 * 10 + 2], 0);
          expect(dst.buffer.typedList[5 * 10 + 7], 0xFFFF0000);
        }
      },
    );
  });
}
