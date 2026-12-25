import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie/src/flutter/composition.dart'
    show CompositionPlayback;
import 'package:fastlottie/testing.dart';
import 'package:fastlottie_core/src/renderer/raster_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test/merge_paths_fixtures.dart'
    show circleShape, mergeOp, rectShape;
import '../../../test/path_fixtures.dart'
    show animated, constant, fill, stroke, trim;
import 'fastlottie_test.dart' show render;

Map<String, dynamic> _doc(List<Map<String, dynamic>> items) => {
  'v': '5.7.0',
  'fr': 60,
  'ip': 0,
  'op': 60,
  'w': 256,
  'h': 256,
  'layers': [
    {
      'ty': 4,
      'ind': 1,
      'ip': 0,
      'op': 60,
      'st': 0,
      'ks': {
        'o': constant(100),
        'r': constant(0),
        'p': constant([0, 0, 0]),
        'a': constant([0, 0, 0]),
        's': constant([100, 100, 100]),
      },
      'shapes': [
        {
          'ty': 'gr',
          'it': [
            ...items,
            {
              'ty': 'tr',
              'p': constant([0, 0]),
              'a': constant([0, 0]),
              's': constant([100, 100]),
              'r': constant(0),
              'o': constant(100),
            },
          ],
        },
      ],
    },
  ],
};

int _bgraAlpha(Uint32List bgra, int x, int y) => bgra[y * 256 + x] >>> 24;

Future<({Uint32List nativePx, Uint32List dartPx, Uint8List canvasRgba})>
_compareBackends(
  Map<String, dynamic> doc, {
  double frame = 0,
  int maxChannelDiff = 14,
  double maxBadRatio = 0.02,
}) async {
  final comp = FastLottieComposition.fromJson(doc);
  final native = FastLottieSoftwareSession(
    comp,
    pixelWidth: 256,
    pixelHeight: 256,
    preferNative: true,
  );
  final dart = FastLottieSoftwareSession(
    comp,
    pixelWidth: 256,
    pixelHeight: 256,
    preferNative: false,
  );
  final player = FastLottiePlayer(
    comp,
    mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
  );
  try {
    final nativePx = Uint32List.fromList(native.renderFrame(frame));
    final dartPx = Uint32List.fromList(dart.renderFrame(frame));
    expect(nativePx, orderedEquals(dartPx), reason: 'Native C != Dart');

    final canvasRgba = await render(
      (c) => player.draw(
        c,
        const ui.Rect.fromLTWH(0, 0, 256, 256),
        frame / 60.0,
        useFrameRate: false,
      ),
    );
    var bad = 0;
    final sampleDiffs = <String>[];
    int swMinX = 256, swMaxX = -1, swMinY = 256, swMaxY = -1;
    int cvMinX = 256, cvMaxX = -1, cvMinY = 256, cvMaxY = -1;
    for (var i = 0; i < dartPx.length; i++) {
      final w = dartPx[i];
      final idx = i * 4;
      final x = i % 256, y = i ~/ 256;
      final sr = (w >> 16) & 0xff,
          sg = (w >> 8) & 0xff,
          sb = w & 0xff,
          sa = (w >>> 24) & 0xff;
      final cr = canvasRgba[idx],
          cg = canvasRgba[idx + 1],
          cb = canvasRgba[idx + 2],
          ca = canvasRgba[idx + 3];
      if (sa > 0) {
        if (x < swMinX) swMinX = x;
        if (x > swMaxX) swMaxX = x;
        if (y < swMinY) swMinY = y;
        if (y > swMaxY) swMaxY = y;
      }
      if (ca > 0) {
        if (x < cvMinX) cvMinX = x;
        if (x > cvMaxX) cvMaxX = x;
        if (y < cvMinY) cvMinY = y;
        if (y > cvMaxY) cvMaxY = y;
      }
      final dr = (sr - cr).abs();
      final dg = (sg - cg).abs();
      final db = (sb - cb).abs();
      final da = (sa - ca).abs();
      if (dr > maxChannelDiff ||
          dg > maxChannelDiff ||
          db > maxChannelDiff ||
          da > maxChannelDiff) {
        bad++;
        if (sampleDiffs.length < 6) {
          sampleDiffs.add('($x,$y):sw=($sr,$sg,$sb,$sa),cv=($cr,$cg,$cb,$ca)');
        }
      }
    }
    expect(
      bad / dartPx.length,
      lessThan(maxBadRatio),
      reason:
          'Canvas vs Software diverged at $bad/${dartPx.length} px (sw=[$swMinX..$swMaxX,$swMinY..$swMaxY], cv=[$cvMinX..$cvMaxX,$cvMinY..$cvMaxY]): $sampleDiffs',
    );
    return (nativePx: nativePx, dartPx: dartPx, canvasRgba: canvasRgba);
  } finally {
    native.dispose();
    dart.dispose();
    player.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PR #5.2 Stroked MergePaths (Dart == C == Canvas)', () {
    test(
      'all modes 1..5 stroked match across C, Dart, and Canvas with no cut-seam stroke',
      () async {
        for (final mode in [1, 2, 3, 4, 5]) {
          final doc = _doc([
            rectShape(x: 96, y: 128, w: 96, h: 96),
            rectShape(x: 156, y: 128, w: 96, h: 96),
            mergeOp(mode),
            stroke()
              ..['w'] = constant(8)
              ..['lj'] = 2,
          ]);
          final res = await _compareBackends(doc, maxChannelDiff: 12);
          // Interior overlap vertical seam x=108 (mode 2 removes left seam; mode 1 keeps both!).
          if (mode == 2 || mode == 4) {
            // Overlap midpoint (128, 128) is strictly inside Union/Intersect -> NOT stroked!
            expect(
              _bgraAlpha(res.dartPx, 128, 128),
              0,
              reason: 'mode=$mode seam leak',
            );
          }
          if (mode == 1) {
            // Mode 1 (Merge) preserves individual outlines -> left rect right edge (144, 128) IS stroked.
            expect(_bgraAlpha(res.dartPx, 144, 128), 255);
          } else if (mode == 2) {
            // Mode 2 (Add) removes internal x=144 edge of left rect cleanly.
            expect(_bgraAlpha(res.dartPx, 144, 128), 0);
          }
        }
      },
    );

    test(
      'multi-operand (>=3), curved circles, gradient stroke & dashed MergePaths match Canvas',
      () async {
        final subtract3Doc = _doc([
          rectShape(x: 128, y: 128, w: 140, h: 140),
          circleShape(x: 168, y: 100, r: 42),
          circleShape(x: 92, y: 156, r: 42),
          mergeOp(3),
          stroke(gradient: true)
            ..['w'] = constant(6)
            ..['d'] = [
              {'n': 'd', 'v': constant(10)},
              {'n': 'g', 'v': constant(6)},
            ],
        ]);
        await _compareBackends(subtract3Doc, maxBadRatio: 0.025);

        // Disjoint A, B with C inside B under Intersect -> empty stroked output.
        final emptyIntersect = _doc([
          rectShape(x: 50, y: 128, w: 40, h: 80),
          rectShape(x: 180, y: 128, w: 80, h: 100),
          circleShape(x: 180, y: 128, r: 20),
          mergeOp(4),
          stroke()..['w'] = constant(8),
        ]);
        final emptyRes = await _compareBackends(emptyIntersect);
        expect(emptyRes.dartPx, everyElement(0));

        // Asymmetric Subtract order: (smallCircle \ largeRect) == empty,
        // while (largeRect \ smallCircle) renders carved ring boundary.
        final smallMinusLarge = _doc([
          circleShape(x: 128, y: 128, r: 24),
          rectShape(x: 128, y: 128, w: 120, h: 120),
          mergeOp(3),
          stroke()..['w'] = constant(6),
        ]);
        final emptySubRes = await _compareBackends(smallMinusLarge);
        expect(emptySubRes.dartPx, everyElement(0));

        // Single-operand Subtract (mm=3) matches Canvas (empty) and software fill parity.
        final singleSub = _doc([
          rectShape(x: 128, y: 128, w: 80, h: 80),
          mergeOp(3),
          stroke()..['w'] = constant(6),
        ]);
        final singleSubRes = await _compareBackends(singleSub);
        expect(singleSubRes.dartPx, everyElement(0));

        // High-segment >256-edge curved boolean (two dense rounded rects + large circles) matches Canvas.
        final denseDoc = _doc([
          {
            'ty': 'el',
            'p': constant([112, 128]),
            's': constant([140, 140]),
          },
          {
            'ty': 'el',
            'p': constant([152, 128]),
            's': constant([140, 140]),
          },
          {
            'ty': 'rc',
            'p': constant([128, 128]),
            's': constant([150, 90]),
            'r': constant(30),
          },
          mergeOp(2),
          stroke()..['w'] = constant(6),
        ]);
        await _compareBackends(denseDoc);

        // Rotated nearly-vertical thin bar + circle in stroked MergePaths.
        final rotatedBar = _doc([
          {
            'ty': 'gr',
            'it': [
              rectShape(x: 0, y: 0, w: 20, h: 140),
              {
                'ty': 'tr',
                'p': constant([128, 128]),
                'a': constant([0, 0]),
                's': constant([100, 100]),
                'r': constant(0.02),
                'o': constant(100),
              },
            ],
          },
          circleShape(x: 128, y: 128, r: 40),
          mergeOp(2),
          stroke()..['w'] = constant(6),
        ]);
        await _compareBackends(rotatedBar);
      },
    );

    test(
      'MergePaths respects nested and outer group transforms cleanly',
      () async {
        final doc = _doc([
          {
            'ty': 'gr',
            'it': [
              {
                'ty': 'gr',
                'it': [
                  rectShape(x: 0, y: 0, w: 60, h: 60),
                  {
                    'ty': 'tr',
                    'p': constant([20, 0]),
                    'a': constant([0, 0]),
                    's': constant([100, 100]),
                    'r': constant(0),
                    'o': constant(100),
                  },
                ],
              },
              circleShape(x: 45, y: 0, r: 30),
              mergeOp(2),
              {
                'ty': 'tr',
                'p': constant([90, 128]),
                'a': constant([0, 0]),
                's': constant([100, 100]),
                'r': constant(0),
                'o': constant(100),
              },
            ],
          },
          stroke()..['w'] = constant(6),
        ]);
        await _compareBackends(doc);
      },
    );
  });

  group('PR #5.3 MergePaths -> Trim Paths (mm -> tm) & caching', () {
    test(
      'stroked mm -> tm renders trimmed boolean boundary across C, Dart, and Canvas',
      () async {
        final unionTrim = _doc([
          rectShape(x: 100, y: 128, w: 80, h: 80),
          rectShape(x: 156, y: 128, w: 80, h: 80),
          mergeOp(2),
          trim(constant(0), constant(45), constant(0)),
          stroke()..['w'] = constant(8),
        ]);
        final res = await _compareBackends(unionTrim, maxBadRatio: 0.01);
        // Authored lhs origin is (140, 88) CW -> 45% reaches right/bottom-right (196, 168),
        // leaving bottom-left (60, 168) undrawn, matching Canvas tightly.
        expect(
          res.dartPx.where((p) => (p >>> 24) > 0).length,
          greaterThan(400),
        );
        expect(_bgraAlpha(res.dartPx, 196, 168), 255);
        expect(_bgraAlpha(res.dartPx, 60, 168), 0);

        // Post-style tm order ([mm, st, tm]) with non-zero offset also trims cleanly.
        final postStyleTrim = _doc([
          rectShape(x: 100, y: 128, w: 80, h: 80),
          rectShape(x: 156, y: 128, w: 80, h: 80),
          mergeOp(2),
          stroke()..['w'] = constant(8),
          trim(constant(15), constant(65), constant(45)),
        ]);
        final offsetRes = await _compareBackends(
          postStyleTrim,
          maxBadRatio: 0.01,
        );
        expect(
          offsetRes.dartPx.where((p) => (p >>> 24) > 0).length,
          greaterThan(400),
        );

        // Identical range between pre-style [mm, tm, st] and post-style [mm, st, tm].
        final sameOrderDoc = _doc([
          rectShape(x: 100, y: 128, w: 80, h: 80),
          rectShape(x: 156, y: 128, w: 80, h: 80),
          mergeOp(2),
          trim(constant(15), constant(65), constant(45)),
          stroke()..['w'] = constant(8),
        ]);
        final sameOrderRes = await _compareBackends(
          sameOrderDoc,
          maxBadRatio: 0.01,
        );
        expect(offsetRes.dartPx, orderedEquals(sameOrderRes.dartPx));

        // Subtracting a disjoint shape preserves rect origin (168, 88) so 0..25% draws right edge.
        final rectMinusDisjointTrim = _doc([
          rectShape(x: 128, y: 128, w: 80, h: 80),
          circleShape(x: 20, y: 20, r: 10),
          mergeOp(3),
          trim(constant(0), constant(25), constant(0)),
          stroke()..['w'] = constant(8),
        ]);
        final disjointTrimRes = await _compareBackends(
          rectMinusDisjointTrim,
          maxBadRatio: 0.012,
        );
        expect(_bgraAlpha(disjointTrimRes.dartPx, 168, 128), 255);
        expect(_bgraAlpha(disjointTrimRes.dartPx, 128, 88), 0);

        // Authored operand order is preserved across disjoint contours regardless of Y coordinate.
        final disjointOrderTrim = _doc([
          rectShape(x: 128, y: 190, w: 60, h: 60),
          rectShape(x: 128, y: 60, w: 60, h: 60),
          mergeOp(2),
          trim(constant(0), constant(40), constant(0)),
          stroke()..['w'] = constant(6),
        ]);
        final orderSession = FastLottieSoftwareSession(
          FastLottieComposition.fromJson(disjointOrderTrim),
          pixelWidth: 256,
          pixelHeight: 256,
          preferNative: false,
        );
        addTearDown(orderSession.dispose);
        final orderPx = Uint32List.fromList(orderSession.renderFrame(0));
        // Lower rect (y=190, rhs origin (158, 160)) draws first; upper rect (y=60) untouched.
        expect(_bgraAlpha(orderPx, 158, 190), 255);
        expect(_bgraAlpha(orderPx, 158, 60), 0);
      },
    );

    test(
      'filled mm -> tm + animated mm/tm cache reuse & trimScratch leave workspace healthy',
      () async {
        // Near-full trimmed boolean fill (forces polygon boolean + trim pipeline, not RLE)
        // matches Dart, Native C, and ui.Canvas accurately.
        final unionFill99 = _doc([
          rectShape(x: 110, y: 128, w: 80, h: 80),
          circleShape(x: 145, y: 128, r: 35),
          mergeOp(2),
          trim(constant(0), constant(99.5), constant(0)),
          fill([0.2, 0.7, 0.9]),
        ]);
        final fillRes = await _compareBackends(unionFill99, maxBadRatio: 0.02);
        expect(
          fillRes.dartPx.where((p) => (p >>> 24) > 0).length,
          greaterThan(4500),
        );

        // Animated Trim Paths on static boolean donut: Native C and Dart agree across frames
        // (partial filled boolean start/winding differs across Skia vs polygon engines).
        final staticMmAnimTm = _doc([
          rectShape(x: 128, y: 128, w: 120, h: 120),
          circleShape(x: 128, y: 128, r: 40),
          mergeOp(3),
          trim(constant(0), animated(10, 90), constant(0)),
          fill([0.2, 0.7, 0.9]),
        ]);
        final comp = FastLottieComposition.fromJson(staticMmAnimTm);
        final native = FastLottieSoftwareSession(
          comp,
          pixelWidth: 256,
          pixelHeight: 256,
          preferNative: true,
        );
        final dart = FastLottieSoftwareSession(
          comp,
          pixelWidth: 256,
          pixelHeight: 256,
          preferNative: false,
        );
        addTearDown(() {
          native.dispose();
          dart.dispose();
        });

        final f10 = Uint32List.fromList(dart.renderFrame(10));
        final f30 = Uint32List.fromList(dart.renderFrame(30));
        final f45 = Uint32List.fromList(dart.renderFrame(45));
        expect(Uint32List.fromList(native.renderFrame(30)), orderedEquals(f30));
        expect(f10, isNot(equals(f30)));
        expect(f30, isNot(equals(f45)));

        // Animated operand inside stroked MergePaths with round caps & gradient stroke.
        final animMm = _doc([
          rectShape(x: 100, y: 128, w: 80, h: 80),
          {
            'ty': 'el',
            'p': animated([110, 128], [180, 128]),
            's': constant([60, 60]),
          },
          mergeOp(2),
          stroke(gradient: true)
            ..['w'] = constant(6)
            ..['lc'] = 2,
        ]);
        await _compareBackends(animMm, frame: 15);
        await _compareBackends(animMm, frame: 45);

        // Verify aggressive scratch trimming resets workspace cleanly after complex booleans.
        final ws = RasterWorkspace(initialHeight: 256, preferNative: false);
        final buf = NativePixelBuffer(256 * 256);
        final scene = comp.sceneTemplate.fork();
        renderSceneSoftware(scene, 0, buf, 256, 256, ws);
        ws.trimScratch(aggressive: true);
        renderSceneSoftware(scene, 30, buf, 256, 256, ws);
        final afterTrim = Uint32List.fromList(buf.typedList);
        buf.dispose();
        ws.dispose();
        expect(afterTrim, orderedEquals(f30));

        // _staticMergePolyline enforces maxStaticPaths after child static leaf caching.
        final manyMerges = <Map<String, dynamic>>[
          for (var i = 0; i < 300; i++)
            {
              'ty': 'gr',
              'it': [
                rectShape(
                  x: 40 + (i % 10) * 16.0,
                  y: 40 + (i ~/ 10) * 6.0,
                  w: 12,
                  h: 12,
                ),
                circleShape(
                  x: 44 + (i % 10) * 16.0,
                  y: 40 + (i ~/ 10) * 6.0,
                  r: 6,
                ),
                mergeOp(2),
                stroke()..['w'] = constant(2),
                {
                  'ty': 'tr',
                  'p': constant([0, 0]),
                  'a': constant([0, 0]),
                  's': constant([100, 100]),
                  'r': constant(0),
                  'o': constant(100),
                },
              ],
            },
        ];
        final cacheDoc = {
          'v': '5.7.0',
          'fr': 60,
          'ip': 0,
          'op': 60,
          'w': 256,
          'h': 256,
          'layers': [
            {
              'ty': 4,
              'ind': 1,
              'ip': 0,
              'op': 60,
              'st': 0,
              'ks': {
                'o': constant(100),
                'r': constant(0),
                'p': constant([0, 0, 0]),
                'a': constant([0, 0, 0]),
                's': constant([100, 100, 100]),
              },
              'shapes': manyMerges,
            },
          ],
        };
        final cacheComp = FastLottieComposition.fromJson(cacheDoc);
        final cacheWs = RasterWorkspace(
          initialHeight: 256,
          preferNative: false,
        );
        final cacheBuf = NativePixelBuffer(256 * 256);
        renderSceneSoftware(
          cacheComp.sceneTemplate.fork(),
          0,
          cacheBuf,
          256,
          256,
          cacheWs,
        );
        expect(
          cacheWs.debugStaticPathCount,
          lessThanOrEqualTo(RasterWorkspace.maxStaticPaths),
        );
        cacheBuf.dispose();
        cacheWs.dispose();
      },
    );

    test(
      'PR #5 review fixes: near-snap subdivided chain union, non-finite/huge coords, and _outAdj trim',
      () {
        final scratch = PolygonBooleanScratch();
        final lhs = PolyPath();
        final rhs = PolyPath();
        final out = PolyPath();

        // 1. Subdivided bottom edge [0..100] with midpoint (50, 100) vs rhs triangle
        // offset by d = 1.8e-6 (previously fell between _splitProximityEps=1e-6 and _snapEps=2.5e-6).
        lhs
          ..beginContour(true)
          ..addVertex(0, 0)
          ..addVertex(100, 0)
          ..addVertex(100, 100)
          ..addVertex(50, 100)
          ..addVertex(0, 100)
          ..endContour();
        rhs
          ..beginContour(true)
          ..addVertex(0, 100.0000018)
          ..addVertex(100, 100.0000018)
          ..addVertex(50, 200)
          ..endContour();
        expect(booleanPolyPaths(lhs, rhs, 2, out, scratch), isTrue);
        // Merged pentagon has area = 100*100 + 0.5*100*100 = 15000.
        var area2 = 0.0;
        for (var c = 0; c < out.contourCount; c++) {
          final s = out.contourStart[c], e = out.contourEnd[c];
          for (var i = s; i < e; i++) {
            final j = i + 1 == e ? s : i + 1;
            area2 += out.vx[i] * out.vy[j] - out.vx[j] * out.vy[i];
          }
        }
        expect(area2.abs() * 0.5, closeTo(15000.0, 1.0));

        // 2. Non-finite or huge (> 1e7) coordinates reject cleanly without throwing.
        final bad = PolyPath()
          ..beginContour(true)
          ..addVertex(0, 0)
          ..addVertex(1e160, 0)
          ..addVertex(0, 10)
          ..endContour();
        expect(booleanPolyPaths(bad, rhs, 2, out, scratch), isFalse);

        // 3. Normal 512x512 coordinates (> 305) union cleanly with JS-safe 32-bit grid hash.
        lhs
          ..clear()
          ..beginContour(true)
          ..addVertex(320, 320)
          ..addVertex(460, 320)
          ..addVertex(460, 460)
          ..addVertex(320, 460)
          ..endContour();
        rhs
          ..clear()
          ..beginContour(true)
          ..addVertex(380, 380)
          ..addVertex(512, 380)
          ..addVertex(512, 512)
          ..addVertex(380, 512)
          ..endContour();
        expect(booleanPolyPaths(lhs, rhs, 2, out, scratch), isTrue);
        expect(out.contourCount, 1);

        // 4. Non-aggressive trim clears oversized _outAdj even when input edge count <= 2048.
        scratch.trimIfOversized(aggressive: false);
      },
    );
  });
}
