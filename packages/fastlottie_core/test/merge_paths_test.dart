import 'dart:convert';
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:test/test.dart';

import '../../../test/merge_paths_fixtures.dart';
import '../../../test/path_fixtures.dart' show animated, constant;

LottieScene _compile(Map<String, dynamic> doc) {
  final scene = LottieScene.compile(doc, const FastLottieOptions());
  addTearDown(scene.dispose);
  return scene;
}

Uint8List _render(
  LottieScene scene,
  double frame, {
  required int pixelWidth,
  required int pixelHeight,
}) {
  final session = LottieSoftwareSession(
    scene,
    pixelWidth: pixelWidth,
    pixelHeight: pixelHeight,
  );
  try {
    session.renderFrame(frame);
    return session.copyBgraBytes();
  } finally {
    session.dispose();
  }
}

void main() {
  test('software booleans combine nested operands with their own winding', () {
    final right = rectShape(x: 130, y: 100, w: 100, h: 100)..['d'] = 3;
    final left = rectShape(x: 90, y: 100, w: 100, h: 100);
    for (final (mode, expected) in [
      (1, [255, 0, 255, 0]),
      (2, [255, 255, 255, 0]),
      (3, [255, 0, 0, 0]),
      (4, [0, 255, 0, 0]),
      (5, [255, 0, 255, 0]),
    ]) {
      final comp = _compile(
        mergeScene(
          items: [
            left,
            mergeOp(1),
            {
              'ty': 'gr',
              'it': [right],
            },
            mergeOp(mode),
          ],
        ),
      );
      for (final preferNative in [true, false]) {
        final session = LottieSoftwareSession(
          comp,
          pixelWidth: 256,
          pixelHeight: 256,
          preferNative: preferNative,
        );
        addTearDown(session.dispose);
        final pixels = session.renderFrame(0);
        expect(
          [
            for (final x in [60, 110, 160, 200]) pixels[100 * 256 + x] >>> 24,
          ],
          expected,
          reason: 'mode $mode, preferNative=$preferNative',
        );
      }
    }
  });

  test('software rasterizer renders merge paths accurately', () async {
    final json = mergeScene(
      items: [
        rectShape(x: 100, y: 100, w: 80, h: 80),
        circleShape(x: 100, y: 100, r: 25),
        mergeOp(3), // hole cut out
      ],
    );
    final comp = _compile(json);
    final swPixels = _render(comp, 0, pixelWidth: 256, pixelHeight: 256);
    var nonZero = 0;
    for (var i = 0; i < swPixels.length; i += 4) {
      if (swPixels[i + 3] > 0) nonZero++;
    }
    expect(nonZero, greaterThan(1000));
    expect(nonZero, lessThan(80 * 80)); // Hole is carved out!
  });

  test('animated shapes with merge paths in software rasterizer', () async {
    final json = mergeScene(
      items: [
        rectShape(x: 100, y: 100, w: 100, h: 100),
        {
          'ty': 'el',
          'p': animated([50.0, 100.0], [150.0, 100.0]),
          's': constant([50, 50]),
        },
        mergeOp(3),
      ],
    );
    final comp = _compile(json);
    final sw0 = _render(comp, 0, pixelWidth: 256, pixelHeight: 256);
    final sw30 = _render(comp, 30, pixelWidth: 256, pixelHeight: 256);
    expect(sw0, isNot(equals(sw30)));
  });

  test('hidden merge paths modifier (hd: true) acts as a no-op', () {
    final json = mergeScene(
      items: [
        rectShape(x: 128, y: 128, w: 60, h: 60),
        {...mergeOp(3), 'hd': true},
      ],
    );
    // Standard compiler
    final std = _compile(json);
    final stdPx = _render(std, 0, pixelWidth: 256, pixelHeight: 256);
    expect(stdPx[128 * 256 * 4 + 128 * 4 + 3], 255);

    // Streaming compiler path (via LottieScene.fromBytes)
    final streamed = LottieScene.fromBytes(
      utf8.encode(jsonEncode(json)),
      options: const FastLottieOptions(),
    );
    addTearDown(streamed.dispose);
    final streamPx = _render(streamed, 0, pixelWidth: 256, pixelHeight: 256);
    expect(streamPx[128 * 256 * 4 + 128 * 4 + 3], 255);
  });
}
