import 'package:fastlottie_core/diagnostics.dart';
import 'package:fastlottie_core/fastlottie_core.dart' show FastLottieOptions;
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

import '../../../test/fixture_support.dart';

void main() {
  test('empty and disjoint layer ranges match full traversal on seeks', () {
    final document = fixture('static');
    final layer = document['layers'][0] as Map<String, dynamic>;
    // Alternate visible layers in painter order, leaving a gap at [10, 20).
    document['layers'] = [
      for (var i = 0; i < 24; i++)
        {
          ...layer,
          'ind': i + 1,
          'ip': i.isEven ? 0 : 20,
          'op': i.isEven ? 10 : 40,
          'ks': {
            ...layer['ks'] as Map<String, dynamic>,
            'p': {
              'a': 0,
              'k': [i * 9 - 100, i.isEven ? -60 : 60],
            },
          },
        },
    ];
    final scene = LottieScene.compile(document, const FastLottieOptions());
    final ws = RasterWorkspace(preferNative: false);
    final expected = NativePixelBuffer(64 * 64);
    final actual = NativePixelBuffer(64 * 64);
    addTearDown(scene.dispose);
    addTearDown(ws.dispose);
    addTearDown(expected.dispose);
    addTearDown(actual.dispose);
    for (final frame in [0.0, 10.0, 20.0, 39.5, 40.0, 60.0, 9.5, -1.0]) {
      debugRenderSceneSoftwareLegacyTree(scene, frame, expected, 64, 64, ws);
      renderSceneSoftware(scene, frame, actual, 64, 64, ws);
      expect(
        actual.typedList,
        orderedEquals(expected.typedList),
        reason: 'frame=$frame',
      );
      expect(
        actual.typedList.any((p) => p != 0),
        (frame >= 0 && frame < 10) || (frame >= 20 && frame < 40),
      );
    }
  });

  test(
    'visibility index keeps adjacent intervals and their layers distinct',
    () {
      final scene = LottieScene.fromBytes(
        repositoryFile(
          'test/fixtures/tgs/NotoEmoji/emoji_u1f32e.tgs',
        ).readAsBytesSync(),
      );
      final workspace = RasterWorkspace(preferNative: false);
      final expected = NativePixelBuffer(128 * 128);
      final actual = NativePixelBuffer(128 * 128);
      addTearDown(scene.dispose);
      addTearDown(workspace.dispose);
      addTearDown(expected.dispose);
      addTearDown(actual.dispose);

      for (final frame in [0.0, 17.9, 18.0, 22.0, 17.9]) {
        debugRenderSceneSoftwareLegacyTree(
          scene,
          frame,
          expected,
          128,
          128,
          workspace,
        );
        renderSceneSoftware(scene, frame, actual, 128, 128, workspace);
        expect(
          actual.typedList,
          orderedEquals(expected.typedList),
          reason: 'Frame $frame',
        );
      }
    },
  );

  test('adjacent doubles preserve the half-open lifetime of a layer', () {
    // The midpoint rounds to the exclusive end of this interval.
    const ip = 1.0000000000000002;
    const op = 1.0000000000000004;
    final scene = LottieScene.compile({
      'w': 8,
      'h': 8,
      'fr': 30,
      'ip': 0,
      'op': 10,
      'layers': [
        for (var i = 0; i < 24; i++)
          {
            'ty': 1,
            'ind': i,
            'sw': 8,
            'sh': 8,
            'sc': '#ff0000',
            'ks': <String, dynamic>{},
            'ip': ip,
            'op': op,
          },
      ],
    }, const FastLottieOptions());
    final ws = RasterWorkspace(preferNative: false);
    final pixels = NativePixelBuffer(64);
    addTearDown(scene.dispose);
    addTearDown(ws.dispose);
    addTearDown(pixels.dispose);
    for (final f in [op, ip, 1.0, ip, op]) {
      renderSceneSoftware(scene, f, pixels, 8, 8, ws);
      expect(pixels.typedList.first, f == ip ? 0xffff0000 : 0);
    }
  });

  test('fragmented and contiguous intervals preserve painter order', () {
    final scene = LottieScene.compile({
      'w': 16,
      'h': 16,
      'fr': 30,
      'ip': 0,
      'op': 120,
      'layers': [
        for (var i = 0; i < 96; i++)
          {
            'ty': 1,
            'ind': i,
            'sw': 3,
            'sh': 3,
            'sc': ['#ff0000', '#00ff00', '#0000ff'][i % 3],
            'ks': {
              'p': {
                'k': [i % 14, i ~/ 7],
              },
            },
            'ip': i.isEven ? -1 : 60 + i ~/ 2,
            'op': i.isEven ? 1 + i ~/ 2 : 120,
          },
      ],
    }, const FastLottieOptions());
    final ws = RasterWorkspace(preferNative: false);
    final expected = NativePixelBuffer(256);
    final actual = NativePixelBuffer(256);
    addTearDown(scene.dispose);
    addTearDown(ws.dispose);
    addTearDown(expected.dispose);
    addTearDown(actual.dispose);
    for (var i = 0; i <= 120; i++) {
      final f = ((i * 37) % 121).toDouble();
      debugRenderSceneSoftwareLegacyTree(scene, f, expected, 16, 16, ws);
      renderSceneSoftware(scene, f, actual, 16, 16, ws);
      expect(
        actual.typedList,
        orderedEquals(expected.typedList),
        reason: 'frame=$f',
      );
    }
  });
}
