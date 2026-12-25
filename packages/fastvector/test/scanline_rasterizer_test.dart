import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

PolyPath _rectPoly(double x0, double y0, double x1, double y1) {
  final p = PolyPath();
  p.beginContour(true);
  p.addVertex(x0, y0);
  p.addVertex(x1, y0);
  p.addVertex(x1, y1);
  p.addVertex(x0, y1);
  p.endContour();
  return p;
}

void main() {
  test(
    'SwarBlender.blendRunPacked64 matches scalar blendSrcOver bit-for-bit',
    () {
      final alphas = <int>[1, 2, 17, 63, 127, 128, 191, 253, 254];
      final dstSeeds = <int>[
        0x00000000,
        0x01010001,
        0x40201030,
        0x7F7F3F1F,
        0x80408020,
        0xC0906030,
        0xFF000000,
        0xFFFFFFFF,
        0xFF123456,
        0xFEFE7F01,
      ];
      for (final sa in alphas) {
        final src = SwarBlender.premulBgra(sa, 211, 137, 59);
        final ia = 255 - (src >>> 24);
        for (final start in const [0, 1, 2, 3]) {
          for (final len in const [1, 2, 3, 4, 5, 7, 8, 15, 16, 33]) {
            final actual = Uint32List(start + len + 4);
            final expected = Uint32List(start + len + 4);
            for (var i = 0; i < actual.length; i++) {
              final px = dstSeeds[(i * 7 + sa) % dstSeeds.length];
              actual[i] = px;
              expected[i] = px;
            }
            SwarBlender.blendRunPacked64(actual, start, start + len, src, ia);
            for (var p = start; p < start + len; p++) {
              expected[p] = SwarBlender.blendSrcOver(src, expected[p]);
            }
            expect(
              actual,
              orderedEquals(expected),
              reason: 'sa=$sa start=$start len=$len',
            );
          }
        }
      }
    },
  );

  test(
    'FtScanlineRasterizer._prepareDense dirty-slice clear leaves no stale bits',
    () {
      final reuse = FtScanlineRasterizer(256);
      final cases = <(PolyPath, int, int, int, int, int)>[
        (_rectPoly(10, 10, 240, 240), 0, 0, 256, 256, 0xFF224466),
        (PolyPath(), 0, 0, 256, 256, 0xFF112233),
        (_rectPoly(110, 110, 130, 130), 100, 100, 140, 140, 0x80AA5522),
        (_rectPoly(2, 2, 18, 250), 0, 0, 256, 256, 0xCC3399CC),
        (_rectPoly(200, 200, 254, 254), 192, 192, 256, 256, 0xFF00FF88),
        (_rectPoly(40, 50, 210, 190), 0, 0, 256, 256, 0x99EE7733),
      ];

      for (var i = 0; i < cases.length; i++) {
        final (poly, x0, y0, x1, y1, color) = cases[i];
        final actual = Uint32List(256 * 256);
        final expected = Uint32List(256 * 256);
        final fresh = FtScanlineRasterizer(256);
        final okA = reuse.rasterizePolyPathSolid(
          poly,
          false,
          x0,
          y0,
          x1,
          y1,
          actual,
          0,
          0,
          256,
          color,
        );
        final okB = fresh.rasterizePolyPathSolid(
          poly,
          false,
          x0,
          y0,
          x1,
          y1,
          expected,
          0,
          0,
          256,
          color,
        );
        expect(okA, okB, reason: 'case $i');
        expect(actual, orderedEquals(expected), reason: 'case $i pixels');

        final spansA = RleSpans();
        final spansB = RleSpans();
        reuse.rasterizePolyPath(poly, false, spansA, x0, y0, x1, y1);
        fresh.rasterizePolyPath(poly, false, spansB, x0, y0, x1, y1);
        expect(spansA.spanCount, spansB.spanCount, reason: 'case $i spans');
        expect(
          spansA.data.sublist(0, spansA.spanCount * 2),
          orderedEquals(spansB.data.sublist(0, spansB.spanCount * 2)),
          reason: 'case $i span words',
        );
        spansA.dispose();
        spansB.dispose();
      }

      // Simulate an aborted dense draw (RangeError on undersized dst) followed
      // by a sparse draw (> 262,144 cells) that overwrites _dirtyMinY/_dirtyMaxY,
      // then another dense draw: _prepareDense must clear stale dense bits cleanly.
      final tinyDst = Uint32List(4);
      expect(
        () => reuse.rasterizePolyPathSolid(
          _rectPoly(10, 10, 240, 240),
          false,
          0,
          0,
          256,
          256,
          tinyDst,
          0,
          0,
          256,
          0xFF112233,
        ),
        throwsRangeError,
      );
      final sparseSpans = RleSpans();
      reuse.rasterizePolyPath(
        _rectPoly(5, 5, 20, 20),
        false,
        sparseSpans,
        0,
        0,
        600,
        600, // 360,000 cells > _maxDenseCells -> forces sparse path
      );
      sparseSpans.dispose();

      final recovered = Uint32List(256 * 256);
      final freshDst = Uint32List(256 * 256);
      final fresh = FtScanlineRasterizer(256);
      reuse.rasterizePolyPathSolid(
        _rectPoly(180, 180, 210, 210),
        false,
        0,
        0,
        256,
        256,
        recovered,
        0,
        0,
        256,
        0xFF4488CC,
      );
      fresh.rasterizePolyPathSolid(
        _rectPoly(180, 180, 210, 210),
        false,
        0,
        0,
        256,
        256,
        freshDst,
        0,
        0,
        256,
        0xFF4488CC,
      );
      expect(recovered, orderedEquals(freshDst));
    },
  );
}
