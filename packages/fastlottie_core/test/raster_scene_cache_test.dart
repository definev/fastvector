import 'dart:typed_data';

import 'package:fastlottie_core/src/renderer/raster_core.dart';
import 'package:fastlottie_core/src/scene/options.dart';
import 'package:fastvector/src/platform/simd_stub.dart'
    if (dart.library.ffi) 'package:fastvector/src/platform/simd_io.dart'
    if (dart.library.js_interop) 'package:fastvector/src/platform/simd_wasm.dart';
import 'package:test/test.dart';

import '../../../test/mask_fixtures.dart';
import '../../../test/path_fixtures.dart'
    show animated, constant, line, scene, stroke, trim;

void main() {
  for (final preferNative in [false, true]) {
    test(
      'nested mask spans survive scratch reuse and trim (native=$preferNative)',
      () {
        final document = solidSceneWithMask(
          masks: [maskObject(pt: constant(maskPathRect(64, 0, 128, 256)))],
        );
        document['assets'] = [
          {'id': 'masked', 'layers': document['layers']},
        ];
        document['layers'] = [
          {
            'ty': 0,
            'refId': 'masked',
            'ind': 1,
            'ip': 0,
            'op': 60,
            'w': 256,
            'h': 256,
            'ks': <String, dynamic>{},
            'hasMask': true,
            'masksProperties': [
              maskObject(pt: constant(maskPathRect(0, 64, 256, 128))),
            ],
          },
        ];
        final scene = RasterScene.compile(document, const FastLottieOptions());
        final workspace = RasterWorkspace(
          preferNative: preferNative,
          retainCoverage: false,
          temporalTiles: false,
        );
        final pixels = NativePixelBuffer(32 * 32);
        addTearDown(scene.dispose);
        addTearDown(workspace.dispose);
        addTearDown(pixels.dispose);
        for (final aggressive in [false, true, false]) {
          renderSceneSoftware(scene, 0, pixels, 32, 32, workspace);
          expect(pixels.typedList[16 * 32 + 16], 0xffff0000);
          expect(pixels.typedList.where((p) => p != 0).length, 16 * 16);
          workspace.trimScratch(aggressive: aggressive);
        }
      },
    );

    for (final precomp in [false, true]) {
      test('scene caches: native=$preferNative precomp=$precomp', () {
        final document = scene([
          {
            'ty': 'gr',
            'it': [line(48), stroke(gradient: true)],
          },
          {
            'ty': 'gr',
            'it': [
              line(128),
              line(192),
              stroke(),
              trim(constant(0), animated(40, 90), constant(0), mode: 2),
            ],
          },
        ]);
        if (precomp) {
          final layers = document['layers'];
          document['assets'] = [
            {'id': 'child', 'layers': layers},
          ];
          document['layers'] = [
            {
              'ty': 0,
              'refId': 'child',
              'ind': 1,
              'ip': 0,
              'op': 60,
              'w': 256,
              'h': 256,
            },
          ];
        }
        final first = RasterScene.compile(document, const FastLottieOptions());
        final second = first.fork();
        // Tile draws use a separate temporal cache and can bypass retained RLE.
        final workspace = RasterWorkspace(
          preferNative: preferNative,
          temporalTiles: false,
        );
        final pixels = NativePixelBuffer(128 * 128);
        addTearDown(workspace.dispose);
        addTearDown(pixels.dispose);

        void render(RasterScene scene, double frame) =>
            renderSceneSoftware(scene, frame, pixels, 128, 128, workspace);

        render(first, 29);
        final one = workspace.retainedCacheEntries;
        final coverageBytes = workspace.retainedCoverageBytes;
        expect(one.coverage, greaterThan(0));
        expect(one.paths, greaterThan(0));
        expect(one.trimMetrics, greaterThan(0));
        expect(one.gradientLuts, greaterThan(0));

        render(second, 29);
        final expected = Uint32List.fromList(pixels.typedList);
        expect(workspace.retainedCacheEntries, (
          coverage: one.coverage * 2,
          paths: one.paths * 2,
          trimMetrics: one.trimMetrics * 2,
          gradientLuts: one.gradientLuts * 2,
        ));

        workspace.releaseScene(first);
        expect(workspace.retainedCacheEntries, one);
        expect(workspace.retainedCoverageBytes, coverageBytes);
        render(second, 29);
        expect(pixels.typedList, expected);

        // A newly registered instance can restore its own cache independently.
        final replacement = first.fork();
        render(replacement, 29);
        expect(pixels.typedList, expected);
        workspace.releaseScene(second);
        expect(workspace.retainedCacheEntries, one);
        workspace.releaseScene(replacement);
        workspace.releaseScene(replacement);
        expect(workspace.retainedCoverageBytes, 0);
        expect(workspace.retainedCacheEntries, (
          coverage: 0,
          paths: 0,
          trimMetrics: 0,
          gradientLuts: 0,
        ));
        render(replacement, 29);
        expect(pixels.typedList, expected);
        expect(workspace.retainedCacheEntries, one);
        workspace.resetCaches();
        expect(workspace.retainedCoverageBytes, 0);
        expect(workspace.retainedCacheEntries, (
          coverage: 0,
          paths: 0,
          trimMetrics: 0,
          gradientLuts: 0,
        ));
      });
    }
  }

  test('loop coverage cache is opt-in, budgeted, accounted, and released', () {
    final document = scene([
      {
        'ty': 'gr',
        'it': [
          line(128),
          line(192),
          stroke(),
          trim(constant(0), animated(20, 90), constant(0), mode: 2),
        ],
      },
    ]);
    final first = RasterScene.compile(document, const FastLottieOptions());
    final second = first.fork();

    final defaultWs = RasterWorkspace(preferNative: false);
    final loopWs = RasterWorkspace(
      preferNative: false,
      retainLoopCoverage: true,
      loopCoverageByteBudget: 64 * 1024,
    );
    final defaultPixels = NativePixelBuffer(128 * 128);
    final loopPixels = NativePixelBuffer(128 * 128);
    addTearDown(defaultWs.dispose);
    addTearDown(loopWs.dispose);
    addTearDown(defaultPixels.dispose);
    addTearDown(loopPixels.dispose);

    // Default workspace keeps animated loop coverage disabled (0 bytes).
    for (var f = 0; f < 6; f++) {
      renderSceneSoftware(
        first,
        f.toDouble(),
        defaultPixels,
        128,
        128,
        defaultWs,
      );
    }
    expect(defaultWs.retainedLoopCoverageBytes, 0);
    expect(defaultWs.retainedLoopCoverageEntries, 0);

    // Opt-in loop coverage caches animated frames, counts bytes, and matches pixels.
    for (var f = 0; f < 6; f++) {
      renderSceneSoftware(first, f.toDouble(), loopPixels, 128, 128, loopWs);
    }
    expect(loopWs.retainedLoopCoverageEntries, greaterThan(0));
    expect(loopWs.retainedLoopCoverageBytes, greaterThan(0));
    expect(loopWs.retainedLoopCoverageBytes, lessThanOrEqualTo(64 * 1024));
    expect(
      loopWs.retainedCoverageBytes,
      greaterThanOrEqualTo(loopWs.retainedLoopCoverageBytes),
    );

    // Replay hits loop cache and matches uncached reference pixels.
    renderSceneSoftware(first, 3, defaultPixels, 128, 128, defaultWs);
    renderSceneSoftware(first, 3, loopPixels, 128, 128, loopWs);
    expect(loopPixels.typedList, defaultPixels.typedList);

    // Per-scene release removes only that scene's loop entries.
    renderSceneSoftware(second, 3, loopPixels, 128, 128, loopWs);
    final bothBytes = loopWs.retainedLoopCoverageBytes;
    loopWs.releaseScene(first);
    expect(loopWs.retainedLoopCoverageBytes, lessThan(bothBytes));
    expect(loopWs.retainedLoopCoverageBytes, greaterThan(0));

    loopWs.releaseScene(second);
    expect(loopWs.retainedLoopCoverageBytes, 0);
    expect(loopWs.retainedLoopCoverageEntries, 0);
    expect(loopWs.retainedCoverageBytes, 0);
  });
}
