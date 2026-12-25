import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test/path_fixtures.dart' show animated, constant, fill;
import 'fastlottie_test.dart' show render;
import 'tgs_fixtures.dart';

Map<String, dynamic> solidLayer({
  required int index,
  required List<double> color,
  required int bm,
  int width = 256,
  int height = 256,
  double opacity = 100,
}) => {
  'ind': index,
  'ty': 1,
  'ip': 0,
  'op': 60,
  'st': 0,
  'bm': bm,
  'sw': width,
  'sh': height,
  'sc':
      '#${((color[0] * 255).round().toRadixString(16).padLeft(2, '0'))}${((color[1] * 255).round().toRadixString(16).padLeft(2, '0'))}${((color[2] * 255).round().toRadixString(16).padLeft(2, '0'))}',
  'ks': {
    'o': constant(opacity),
    'r': constant(0),
    'p': constant([width / 2, height / 2, 0]),
    'a': constant([width / 2, height / 2, 0]),
    's': constant([100, 100, 100]),
  },
};

Map<String, dynamic> shapeLayer({
  required int index,
  required int bm,
  required List<double> color,
  required double x,
  required double y,
  required double w,
  required double h,
}) => {
  'ind': index,
  'ty': 4,
  'ip': 0,
  'op': 60,
  'st': 0,
  'bm': bm,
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
        {
          'ty': 'rc',
          'p': constant([x, y]),
          's': constant([w, h]),
          'r': constant(0),
        },
        fill(color),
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
};

Map<String, dynamic> blendScene({
  required List<Map<String, dynamic>> layers,
  int width = 256,
  int height = 256,
}) => {
  'v': '5.5.2',
  'fr': 60,
  'ip': 0,
  'op': 60,
  'w': width,
  'h': height,
  'layers': layers,
};

void main() {
  test('Multiply blend mode (bm=1) darkens overlapping region', () async {
    final json = blendScene(
      layers: [
        // Top layer: Multiply green on red
        shapeLayer(
          index: 1,
          bm: 1,
          color: [0, 1, 0],
          x: 128,
          y: 128,
          w: 128,
          h: 128,
        ),
        // Base layer: solid Red
        shapeLayer(
          index: 2,
          bm: 0,
          color: [1, 0, 0],
          x: 128,
          y: 128,
          w: 256,
          h: 256,
        ),
      ],
    );
    final comp = FastLottieComposition.fromJson(json);
    final p = FastLottiePlayer(
      comp,
      mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
    );
    final pixels = await render(
      (c) => p.draw(c, const ui.Rect.fromLTWH(0, 0, 256, 256), 0),
    );
    // Green (0, 255, 0) multiplied with Red (255, 0, 0) gives Black (0, 0, 0)!
    // Inside the 128x128 center:
    final centerIdx = (128 * 256 + 128) * 4;
    final r = pixels[centerIdx];
    final g = pixels[centerIdx + 1];
    final b = pixels[centerIdx + 2];
    final a = pixels[centerIdx + 3];
    expect(r, lessThan(10));
    expect(g, lessThan(10));
    expect(b, lessThan(10));
    expect(a, 255);
  });

  test('Screen blend mode (bm=2) brightens overlapping region', () async {
    final json = blendScene(
      layers: [
        shapeLayer(
          index: 1,
          bm: 2,
          color: [0, 1, 0],
          x: 128,
          y: 128,
          w: 128,
          h: 128,
        ),
        shapeLayer(
          index: 2,
          bm: 0,
          color: [1, 0, 0],
          x: 128,
          y: 128,
          w: 256,
          h: 256,
        ),
      ],
    );
    final comp = FastLottieComposition.fromJson(json);
    final p = FastLottiePlayer(
      comp,
      mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
    );
    final pixels = await render(
      (c) => p.draw(c, const ui.Rect.fromLTWH(0, 0, 256, 256), 0),
    );
    // Screen of Red and Green gives Yellow (255, 255, 0)!
    final centerIdx = (128 * 256 + 128) * 4;
    final r = pixels[centerIdx];
    final g = pixels[centerIdx + 1];
    final b = pixels[centerIdx + 2];
    expect(r, greaterThan(240));
    expect(g, greaterThan(240));
    expect(b, lessThan(10));
  });

  test('Difference blend mode (bm=10) subtracts colors', () async {
    final json = blendScene(
      layers: [
        shapeLayer(
          index: 1,
          bm: 10,
          color: [1, 1, 1], // White
          x: 128,
          y: 128,
          w: 128,
          h: 128,
        ),
        shapeLayer(
          index: 2,
          bm: 0,
          color: [1, 0, 0], // Red
          x: 128,
          y: 128,
          w: 256,
          h: 256,
        ),
      ],
    );
    final comp = FastLottieComposition.fromJson(json);
    final p = FastLottiePlayer(
      comp,
      mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
    );
    final pixels = await render(
      (c) => p.draw(c, const ui.Rect.fromLTWH(0, 0, 256, 256), 0),
    );
    // Difference between White (255, 255, 255) and Red (255, 0, 0) gives Cyan (0, 255, 255)!
    final centerIdx = (128 * 256 + 128) * 4;
    final r = pixels[centerIdx];
    final g = pixels[centerIdx + 1];
    final b = pixels[centerIdx + 2];
    expect(r, lessThan(10));
    expect(g, greaterThan(240));
    expect(b, greaterThan(240));
  });

  test('Software rasterizer renders blend modes accurately', () async {
    final json = blendScene(
      layers: [
        shapeLayer(
          index: 1,
          bm: 2, // Screen: Red + Green = Yellow
          color: [0, 1, 0],
          x: 128,
          y: 128,
          w: 128,
          h: 128,
        ),
        shapeLayer(
          index: 2,
          bm: 0,
          color: [1, 0, 0],
          x: 128,
          y: 128,
          w: 256,
          h: 256,
        ),
      ],
    );
    final comp = FastLottieComposition.fromJson(json);
    final swPixels = debugRenderSoftwareFrame(
      comp,
      0,
      pixelWidth: 256,
      pixelHeight: 256,
    );
    // BGRA format: byte 0 is B, byte 1 is G, byte 2 is R, byte 3 is A
    final centerIdx = (128 * 256 + 128) * 4;
    final b = swPixels[centerIdx];
    final g = swPixels[centerIdx + 1];
    final r = swPixels[centerIdx + 2];
    final a = swPixels[centerIdx + 3];
    expect(r, greaterThan(240));
    expect(g, greaterThan(240));
    expect(b, lessThan(10));
    expect(a, 255);
  });

  test(
    'software blend channels and alpha match Canvas for translucent layers',
    () async {
      for (var mode = 1; mode <= 16; mode++) {
        final comp = FastLottieComposition.fromJson(
          blendScene(
            layers: [
              solidLayer(
                index: 1,
                color: [0.9, 0.3, 0.1],
                bm: mode,
                width: 128,
                height: 128,
                opacity: 61,
              ),
              solidLayer(
                index: 2,
                color: [0.1, 0.4, 0.8],
                bm: 0,
                width: 256,
                height: 128,
                opacity: 73,
              ),
            ],
          ),
        );
        final player = FastLottiePlayer(
          comp,
          mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
        );
        addTearDown(player.dispose);
        final vector = await render(
          (canvas) =>
              player.draw(canvas, const ui.Rect.fromLTWH(0, 0, 256, 256), 0),
        );
        final session = FastLottieSoftwareSession(
          comp,
          pixelWidth: 256,
          pixelHeight: 256,
        );
        addTearDown(session.dispose);
        final pixels = session.renderFrame(0);
        final i = 64 * 256 + 64;
        final pixel = pixels[i];
        for (final (channel, shift) in [(0, 16), (1, 8), (2, 0), (3, 24)]) {
          expect(
            (pixel >>> shift) & 255,
            closeTo(vector[4 * i + channel], 2),
            reason: 'blend mode $mode, channel $channel',
          );
        }
      }
    },
  );

  test('native blending matches Dart for sparse spans and gradient layers', () {
    for (final gradientType in [0, 1, 2]) {
      final gradient = gradientType != 0;
      for (var mode = 0; mode <= 16; mode++) {
        final top = shapeLayer(
          index: 1,
          bm: mode,
          color: [0.1, 0.8, 0.4],
          x: 53.5,
          y: 64.3,
          w: 45,
          h: 55,
        );
        final items = top['shapes'][0]['it'] as List<Map<String, dynamic>>;
        items.insert(0, {
          'ty': 'el',
          'p': constant([167, 181]),
          's': constant([33, 37]),
        });
        items[2] = gradient
            ? {
                'ty': 'gf',
                'o': constant(61),
                'g': {
                  'p': 2,
                  'k': constant([0, 1, 0, 0, 1, 0, 0.6, 1, 0, .28, 1, .82]),
                },
                's': constant([31, 24]),
                'e': animated([168, 181], [92, 212]),
                't': gradientType,
              }
            : (fill([0.1, 0.8, 0.4])..['o'] = constant(61));
        final comp = FastLottieComposition.fromJson(
          blendScene(
            layers: [
              top,
              solidLayer(index: 2, color: [0.9, 0.2, 0.4], bm: 0, opacity: 73),
            ],
          ),
        );
        final native = FastLottieSoftwareSession(
          comp,
          pixelWidth: 253,
          pixelHeight: 211,
        );
        final dart = FastLottieSoftwareSession(
          comp,
          pixelWidth: 253,
          pixelHeight: 211,
          preferNative: false,
        );
        try {
          for (final frame in [0.0, 29.5, 59.0, 0.0]) {
            final expected = dart.renderFrame(frame);
            expect(
              native.renderFrame(frame),
              orderedEquals(expected),
              reason: 'mode=$mode, gradient=$gradientType, frame=$frame',
            );
          }
          expect(native.scratchPixelBytes, 0);
          if (gradient && mode != 0) {
            expect(dart.scratchPixelBytes, greaterThan(0));
          }
        } finally {
          native.dispose();
          dart.dispose();
        }
      }
    }
  }, skip: !isSimdSupported);

  test(
    'All newly supported TGS stickers with blend modes compile and render',
    () async {
      final bmStickers = [
        '$tgsCorpusPath/NotoEmoji/emoji_u1f389.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f393.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3c1.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3f3_fe0f.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3f4.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f426_200d_1f525.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u26ce.tgs',
      ];
      for (final path in bmStickers) {
        final file = File(path);
        final bytes = file.readAsBytesSync();
        final comp = FastLottieComposition.fromBytes(bytes);
        final player = FastLottiePlayer(
          comp,
          mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
        );
        final pixels = await render(
          (canvas) =>
              player.draw(canvas, const ui.Rect.fromLTWH(0, 0, 256, 256), 0.5),
        );
        expect(pixels.length, 256 * 256 * 4);
        player.dispose();

        // Also render in software rasterizer:
        final swPixels = debugRenderSoftwareFrame(
          comp,
          0,
          pixelWidth: 256,
          pixelHeight: 256,
        );
        expect(swPixels.length, 256 * 256 * 4);
      }
    },
  );

  test(
    'Direct vector mode isolates non-normal blend modes over opaque backgrounds',
    () async {
      const rect = ui.Rect.fromLTWH(0, 0, 256, 256);

      Future<List<int>> compositeTransparentOverWhite(
        void Function(ui.Canvas) draw,
      ) async {
        final recorder = ui.PictureRecorder();
        draw(ui.Canvas(recorder));
        final picture = recorder.endRecording();
        final image = await picture.toImage(256, 256);
        picture.dispose();
        try {
          return await render((canvas) {
            canvas.drawRect(
              rect,
              ui.Paint()..color = const ui.Color(0xFFFFFFFF),
            );
            canvas.drawImage(image, ui.Offset.zero, ui.Paint());
          });
        } finally {
          image.dispose();
        }
      }

      Future<List<int>> drawOverWhite(void Function(ui.Canvas) draw) => render((
        canvas,
      ) {
        canvas.drawRect(rect, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
        draw(canvas);
      });

      // Party Popper (emoji_u1f389.tgs) has a bottom layer with bm: 10
      // (difference); without composition-level saveLayer isolation, drawing
      // onto an opaque white card inverts the golden cone to bright blue.
      final bmStickers = [
        '$tgsCorpusPath/NotoEmoji/emoji_u1f389.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f393.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3c1.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3f3_fe0f.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3f4.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f426_200d_1f525.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u26ce.tgs',
      ];

      final sharedPictures = FastLottiePictureCache(
        maximumCommands: 1 << 28,
        bypassOversizedLoops: false,
      );
      addTearDown(sharedPictures.dispose);

      for (final path in bmStickers) {
        final comp = FastLottieComposition.fromBytes(
          File(path).readAsBytesSync(),
        );
        final uncached = FastLottiePlayer(
          comp,
          mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
        );
        final cached = FastLottiePlayer(
          comp,
          mode: FastLottieRenderMode.vector(
            cache: FastLottieCache.unbounded,
            pictureCache: sharedPictures,
          ),
        );
        addTearDown(() {
          uncached.dispose();
          cached.dispose();
        });

        for (final progress in [0.0, 0.5]) {
          final expected = await compositeTransparentOverWhite(
            (c) => uncached.draw(c, rect, progress, useFrameRate: false),
          );
          final actualUncached = await drawOverWhite(
            (c) => uncached.draw(c, rect, progress, useFrameRate: false),
          );
          // Warm pictureCache first, then verify cached replay too.
          await drawOverWhite(
            (c) => cached.draw(c, rect, progress, useFrameRate: false),
          );
          final actualCached = await drawOverWhite(
            (c) => cached.draw(c, rect, progress, useFrameRate: false),
          );

          var badUncached = 0;
          var badCached = 0;
          for (var i = 0; i < expected.length; i += 4) {
            for (var c = 0; c < 3; c++) {
              if ((actualUncached[i + c] - expected[i + c]).abs() > 8) {
                badUncached++;
                break;
              }
            }
            for (var c = 0; c < 3; c++) {
              if ((actualCached[i + c] - expected[i + c]).abs() > 8) {
                badCached++;
                break;
              }
            }
          }
          expect(
            badUncached,
            0,
            reason: '$path at p=$progress leaked blend mode to white canvas',
          );
          expect(
            badCached,
            0,
            reason:
                '$path at p=$progress leaked cached picture blend mode to white canvas',
          );

          if (path.endsWith('emoji_u1f389.tgs') && progress == 0.0) {
            var warmConePixels = 0;
            var invertedBluePixels = 0;
            for (var i = 0; i < actualUncached.length; i += 4) {
              final r = actualUncached[i];
              final g = actualUncached[i + 1];
              final b = actualUncached[i + 2];
              if (r > 220 && g > 150 && b < 40) warmConePixels++;
              if (b > 220 && r < 40 && g < 100) invertedBluePixels++;
            }
            expect(warmConePixels, greaterThan(5000));
            expect(invertedBluePixels, 0);
          }
        }
      }

      // Synthetic single-layer difference composition (no tgs dependency).
      final synthetic = FastLottieComposition.fromJson({
        'v': '5.5.0',
        'fr': 60,
        'ip': 0,
        'op': 60,
        'w': 256,
        'h': 256,
        'layers': [
          shapeLayer(
            index: 1,
            bm: 10,
            color: [1.0, 0.75, 0.0],
            x: 128,
            y: 128,
            w: 128,
            h: 128,
          ),
        ],
      });
      final player = FastLottiePlayer(
        synthetic,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(player.dispose);
      final expected = await compositeTransparentOverWhite(
        (c) => player.draw(c, rect, 0, useFrameRate: false),
      );
      final actual = await drawOverWhite(
        (c) => player.draw(c, rect, 0, useFrameRate: false),
      );
      for (var i = 0; i < expected.length; i += 4) {
        expect((actual[i] - expected[i]).abs(), lessThanOrEqualTo(4));
        expect((actual[i + 1] - expected[i + 1]).abs(), lessThanOrEqualTo(4));
        expect((actual[i + 2] - expected[i + 2]).abs(), lessThanOrEqualTo(4));
      }
    },
  );

  test(
    'Matte layer with non-normal blendMode renders consistently across frames',
    () async {
      const rect = ui.Rect.fromLTWH(0, 0, 256, 256);
      final matteLayer = shapeLayer(
        index: 1,
        bm: 0,
        color: [1.0, 1.0, 1.0],
        x: 128,
        y: 128,
        w: 80,
        h: 80,
      )..['td'] = 1;
      final blendedMaskedLayer = shapeLayer(
        index: 2,
        bm: 10, // difference
        color: [1.0, 0.0, 0.0],
        x: 128,
        y: 128,
        w: 160,
        h: 160,
      )..['tt'] = 1;
      final backdropLayer = shapeLayer(
        index: 3,
        bm: 0,
        color: [0.0, 1.0, 0.0],
        x: 128,
        y: 128,
        w: 200,
        h: 200,
      );

      final comp = FastLottieComposition.fromJson({
        'v': '5.5.0',
        'fr': 60,
        'ip': 0,
        'op': 60,
        'w': 256,
        'h': 256,
        'layers': [matteLayer, blendedMaskedLayer, backdropLayer],
      });
      final player = FastLottiePlayer(
        comp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(player.dispose);

      Future<List<int>> drawWhite(double progress) => render((canvas) {
        canvas.drawRect(rect, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
        player.draw(canvas, rect, progress, useFrameRate: false);
      });

      final f0First = await drawWhite(0.0);
      final f15 = await drawWhite(0.25);
      final f0Repeat = await drawWhite(0.0);

      // Frame 0 and subsequent frames must stay identical (no contentPaint mutation).
      expect(f15, f0First);
      expect(f0Repeat, f0First);

      // Inside matte: red difference green = yellow (255, 255, 0).
      final center = (128 * 256 + 128) * 4;
      expect(f0First[center], 255);
      expect(f0First[center + 1], 255);
      expect(f0First[center + 2], 0);
      expect(f0First[center + 3], 255);

      // Outside matte inside green backdrop: pure green (0, 255, 0).
      final outer = (128 * 256 + 60) * 4;
      expect(f0First[outer], 0);
      expect(f0First[outer + 1], 255);
      expect(f0First[outer + 2], 0);
      expect(f0First[outer + 3], 255);

      // Software rasterizer agrees on center & outer pixels.
      final sw = debugRenderSoftwareFrame(
        comp,
        0,
        pixelWidth: 256,
        pixelHeight: 256,
      );
      // BGRA on little-endian macOS -> B=0, G=255, R=255, A=255 at center.
      expect(sw[center + 3], 255);
      expect(sw[center + 1], 255);
      expect(sw[center + 2], 255);
      expect(sw[center], 0);
    },
  );

  test(
    'Precomp with non-normal child blend mode isolates identically on Canvas and Tier B across angles, opacity, mask, and matte',
    () async {
      const rect = ui.Rect.fromLTWH(0, 0, 256, 256);

      Future<void> expectCanvasAndSoftwareAgree(
        Map<String, dynamic> doc, {
        required List<(int x, int y)> points,
        int tolerance = 4,
        String? label,
      }) async {
        final comp = FastLottieComposition.fromJson(doc);
        final player = FastLottiePlayer(
          comp,
          mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
        );
        addTearDown(player.dispose);
        final canvasRgba = await render(
          (c) => player.draw(c, rect, 0, useFrameRate: false),
        );
        for (final useNative in [false, true]) {
          final session = FastLottieSoftwareSession(
            comp,
            pixelWidth: 256,
            pixelHeight: 256,
            preferNative: useNative,
          );
          final Uint8List swBgra;
          try {
            session.renderFrame(0);
            swBgra = Uint8List.fromList(Uint8List.sublistView(session.pixels));
          } finally {
            session.dispose();
          }
          for (final (x, y) in points) {
            final idx = (y * 256 + x) * 4;
            final cr = canvasRgba[idx];
            final cg = canvasRgba[idx + 1];
            final cb = canvasRgba[idx + 2];
            final ca = canvasRgba[idx + 3];
            final sb = swBgra[idx];
            final sg = swBgra[idx + 1];
            final sr = swBgra[idx + 2];
            final sa = swBgra[idx + 3];
            // Unpremultiply SW BGRA to straight RGBA for direct parity checks.
            final (ur, ug, ub) = sa == 0
                ? (0, 0, 0)
                : (
                    (sr * 255 / sa).round().clamp(0, 255),
                    (sg * 255 / sa).round().clamp(0, 255),
                    (sb * 255 / sa).round().clamp(0, 255),
                  );
            expect(
              (ur - cr).abs(),
              lessThanOrEqualTo(tolerance),
              reason: '$label native=$useNative ($x,$y) R: sw=$ur canvas=$cr',
            );
            expect(
              (ug - cg).abs(),
              lessThanOrEqualTo(tolerance),
              reason: '$label native=$useNative ($x,$y) G: sw=$ug canvas=$cg',
            );
            expect(
              (ub - cb).abs(),
              lessThanOrEqualTo(tolerance),
              reason: '$label native=$useNative ($x,$y) B: sw=$ub canvas=$cb',
            );
            expect(
              (sa - ca).abs(),
              lessThanOrEqualTo(tolerance),
              reason: '$label native=$useNative ($x,$y) A: sw=$sa canvas=$ca',
            );
          }
        }
      }

      Map<String, dynamic> precompDoc({
        required double angle,
        double precompOpacity = 100,
        List<Map<String, dynamic>>? childLayers,
        int matteType = 0,
        bool includeMatteSource = false,
        List<Map<String, dynamic>>? masks,
      }) => {
        'v': '5.5.0',
        'fr': 60,
        'ip': 0,
        'op': 60,
        'w': 256,
        'h': 256,
        'assets': [
          {
            'id': 'child',
            'layers':
                childLayers ??
                [
                  shapeLayer(
                    index: 1,
                    bm: 10, // Difference
                    color: [1, 0, 0],
                    x: 128,
                    y: 128,
                    w: 160,
                    h: 160,
                  ),
                ],
          },
        ],
        'layers': [
          if (includeMatteSource)
            shapeLayer(
              index: 10,
              bm: 0,
              color: [1, 1, 1],
              x: 128,
              y: 128,
              w: 80,
              h: 80,
            )..['td'] = 1,
          {
            'ind': 1,
            'ty': 0,
            'refId': 'child',
            'w': 256,
            'h': 256,
            'ip': 0,
            'op': 60,
            'st': 0,
            'bm': 0,
            if (matteType != 0) 'tt': matteType,
            if (masks != null) 'hasMask': true,
            'masksProperties': ?masks,
            'ks': {
              'o': constant(precompOpacity),
              'r': constant(angle),
              'p': constant([128, 128, 0]),
              'a': constant([128, 128, 0]),
              's': constant([100, 100, 100]),
            },
          },
          shapeLayer(
            index: 2,
            bm: 0,
            color: [0, 1, 0],
            x: 128,
            y: 128,
            w: 256,
            h: 256,
          ),
        ],
      };

      // 1. Both 0 deg and 1 deg isolate the red Difference child from the green
      // parent backdrop -> pure red (255, 0, 0) at center on both renderers.
      for (final angle in [0.0, 1.0]) {
        final doc = precompDoc(angle: angle);
        await expectCanvasAndSoftwareAgree(
          doc,
          points: const [(128, 128), (20, 20)],
          label: 'isolated precomp angle=$angle',
        );
        final sw = debugRenderSoftwareFrame(
          FastLottieComposition.fromJson(doc),
          0,
          pixelWidth: 256,
          pixelHeight: 256,
        );
        final center = (128 * 256 + 128) * 4;
        expect(sw[center + 2], 255, reason: 'angle=$angle red channel');
        expect(sw[center + 1], 0, reason: 'angle=$angle green channel');
        expect(sw[center], 0, reason: 'angle=$angle blue channel');
      }

      // 2. Precomp opacity (50%) applies to the isolated precomp as a unit
      // (blue bottom + red Difference top = magenta inside precomp, then 50%
      // SrcOver green parent), matching Canvas at both 0 deg and 1 deg.
      for (final angle in [0.0, 1.0]) {
        final doc = precompDoc(
          angle: angle,
          precompOpacity: 50,
          childLayers: [
            shapeLayer(
              index: 1,
              bm: 10, // Difference over blue child -> magenta
              color: [1, 0, 0],
              x: 128,
              y: 128,
              w: 160,
              h: 160,
            ),
            shapeLayer(
              index: 2,
              bm: 0,
              color: [0, 0, 1],
              x: 128,
              y: 128,
              w: 160,
              h: 160,
            ),
          ],
        );
        await expectCanvasAndSoftwareAgree(
          doc,
          points: const [(128, 128), (20, 20)],
          label: 'isolated precomp opacity=50 angle=$angle',
        );
      }

      // 3. Precomp with alpha/luma mattes (dstIn & dstOut) at 0 deg and 1 deg.
      for (final matteType in [1, 2, 3]) {
        for (final angle in [0.0, 1.0]) {
          final doc = precompDoc(
            angle: angle,
            matteType: matteType,
            includeMatteSource: true,
          );
          await expectCanvasAndSoftwareAgree(
            doc,
            points: const [(128, 128), (70, 128), (20, 20)],
            label: 'isolated precomp matte=$matteType angle=$angle',
          );
        }
      }

      // 4. Precomp with additive mask at 0 deg and 1 deg.
      final rectMask = [
        {
          'inv': false,
          'mode': 'a',
          'o': constant(100),
          'pt': {
            'a': 0,
            'k': {
              'c': true,
              'v': [
                [88, 88],
                [168, 88],
                [168, 168],
                [88, 168],
              ],
              'i': [
                [0, 0],
                [0, 0],
                [0, 0],
                [0, 0],
              ],
              'o': [
                [0, 0],
                [0, 0],
                [0, 0],
                [0, 0],
              ],
            },
          },
        },
      ];
      for (final angle in [0.0, 1.0]) {
        await expectCanvasAndSoftwareAgree(
          precompDoc(angle: angle, masks: rectMask),
          points: const [(128, 128), (70, 128), (20, 20)],
          label: 'isolated precomp mask angle=$angle',
        );
      }

      // 5. Real NotoEmoji stickers with precomp blend modes match Canvas vs SW.
      for (final path in [
        '$tgsCorpusPath/NotoEmoji/emoji_u1f3c1.tgs',
        '$tgsCorpusPath/NotoEmoji/emoji_u1f393.tgs',
      ]) {
        final comp = FastLottieComposition.fromBytes(
          File(path).readAsBytesSync(),
        );
        final player = FastLottiePlayer(
          comp,
          mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
        );
        addTearDown(player.dispose);
        final canvasRgba = await render(
          (c) => player.draw(c, rect, 0, useFrameRate: false),
        );
        final swBgra = debugRenderSoftwareFrame(
          comp,
          0,
          pixelWidth: 256,
          pixelHeight: 256,
        );
        var channelDiffSum = 0;
        for (var i = 0; i < canvasRgba.length; i += 4) {
          final sa = swBgra[i + 3];
          final (ur, ug, ub) = sa == 0
              ? (0, 0, 0)
              : (
                  (swBgra[i + 2] * 255 / sa).round().clamp(0, 255),
                  (swBgra[i + 1] * 255 / sa).round().clamp(0, 255),
                  (swBgra[i] * 255 / sa).round().clamp(0, 255),
                );
          channelDiffSum +=
              (ur - canvasRgba[i]).abs() +
              (ug - canvasRgba[i + 1]).abs() +
              (ub - canvasRgba[i + 2]).abs() +
              (sa - canvasRgba[i + 3]).abs();
        }
        final mae = channelDiffSum / canvasRgba.length;
        expect(mae, lessThan(1.5), reason: '$path Canvas vs Tier B MAE=$mae');
      }
    },
  );
}
