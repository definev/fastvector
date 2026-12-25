import 'package:fastlottie_core/decoding.dart';
import 'package:fastlottie_core/src/renderer/raster_core.dart';
import 'package:fastlottie_core/src/scene/options.dart';
import 'package:fastvector/src/platform/simd_stub.dart'
    if (dart.library.ffi) 'package:fastvector/src/platform/simd_io.dart';
import 'package:test/test.dart';

import '../../../test/fixture_support.dart' show fixture, repositoryFile;
import '../../../test/path_fixtures.dart' show matteScene;
import 'fused_fill_test.dart' show morphFill;

void main() {
  test(
    'Default Bit-Exact Back-to-Front Temporal Engine matches direct FLDense across aligned and odd sizes',
    () {
      if (!isSimdSupported) return;
      final scenes = [
        (
          name: 'morph_fill',
          scene: RasterScene.compile(morphFill(), const FastLottieOptions()),
          frames: [0.0, 12.0, 30.0, 58.0],
        ),
        (
          name: 'morph_stroke',
          scene: RasterScene.compile(
            morphFill(stroked: true),
            const FastLottieOptions(),
          ),
          frames: [0.0, 15.0, 40.0],
        ),
        (
          name: 'matte',
          scene: RasterScene.compile(matteScene(1), const FastLottieOptions()),
          frames: [0.0, 10.0],
        ),
        (
          name: 'features',
          scene: RasterScene.compile(
            fixture('features'),
            const FastLottieOptions(),
          ),
          frames: [0.0, 5.0, 15.0],
        ),
      ];

      try {
        for (final dims in const [(128, 128), (127, 105), (131, 93)]) {
          final w = dims.$1;
          final h = dims.$2;
          final refPix = NativePixelBuffer(w * h);
          final tilePix = NativePixelBuffer(w * h);
          final refWs = RasterWorkspace(
            initialHeight: h,
            preferNative: true,
            retainCoverage: false,
            temporalTiles: false,
          );
          final tileWs = RasterWorkspace(
            initialHeight: h,
            preferNative: true,
            retainCoverage: false,
          );
          try {
            expect(tileWs.temporalTiles, isTrue);
            for (final item in scenes) {
              for (final f in item.frames) {
                renderSceneSoftware(item.scene, f, refPix, w, h, refWs);
                renderSceneSoftware(item.scene, f, tilePix, w, h, tileWs);
                expect(
                  tilePix.typedList,
                  orderedEquals(refPix.typedList),
                  reason: '${item.name} ${w}x$h frame=$f mismatch',
                );
              }
            }
          } finally {
            refWs.dispose();
            tileWs.dispose();
            refPix.dispose();
            tilePix.dispose();
          }
        }
      } finally {
        for (final item in scenes) {
          item.scene.dispose();
        }
      }
    },
  );

  test(
    'Bit-Exact Dirty-Tile Temporal matches direct FLDense across consecutive frames, scene switches, poisoned buffers, and resizes',
    () {
      if (!isSimdSupported) return;
      final sceneA = RasterScene.compile(
        morphFill(),
        const FastLottieOptions(),
      );
      final sceneB = RasterScene.compile(
        morphFill(stroked: true),
        const FastLottieOptions(),
      );
      final sceneM = RasterScene.compile(
        matteScene(1),
        const FastLottieOptions(),
      );

      try {
        for (final reuseDst in [false, true]) {
          final tempWs = RasterWorkspace(
            initialHeight: 128,
            preferNative: true,
            retainCoverage: false,
            temporalTiles: true,
            temporalReuseDst: reuseDst,
          );
          final freshWs = RasterWorkspace(
            initialHeight: 128,
            preferNative: true,
            retainCoverage: false,
            temporalTiles: false,
          );
          try {
            for (final dims in const [(128, 128), (127, 105)]) {
              final w = dims.$1;
              final h = dims.$2;
              final tempPix = NativePixelBuffer(w * h);
              final freshPix = NativePixelBuffer(w * h);
              try {
                for (final scene in [sceneA, sceneB, sceneM, sceneA]) {
                  for (var f = 0; f < 10; f++) {
                    if (!reuseDst) {
                      // Poison dst with non-zero garbage when temporalReuseDst=false
                      // to verify prev_fb copy restores clean tiles accurately.
                      tempPix.typedList.fillRange(0, w * h, 0xDEADBEEF);
                    }
                    renderSceneSoftware(
                      scene,
                      f.toDouble(),
                      freshPix,
                      w,
                      h,
                      freshWs,
                    );
                    renderSceneSoftware(
                      scene,
                      f.toDouble(),
                      tempPix,
                      w,
                      h,
                      tempWs,
                    );
                    expect(
                      tempPix.typedList,
                      orderedEquals(freshPix.typedList),
                      reason: 'reuseDst=$reuseDst ${w}x$h frame=$f mismatch',
                    );
                  }
                }
              } finally {
                tempPix.dispose();
                freshPix.dispose();
              }
            }
          } finally {
            tempWs.dispose();
            freshWs.dispose();
          }
        }
      } finally {
        sceneA.dispose();
        sceneB.dispose();
        sceneM.dispose();
      }
    },
  );

  test(
    'Bit-Exact FL_CMD_GRADIENT matches direct FLDense across TGS gradient fixtures, partial dirty tiles, and trimScratch',
    () {
      if (!isSimdSupported) return;
      final tgsPaths = [
        'benchmark/fixtures/tgs/tg_cherry_2.tgs',
        'benchmark/fixtures/tgs/tg_hot_2.tgs',
        'benchmark/fixtures/tgs/tg_topics_1.tgs',
        'benchmark/fixtures/tgs/tg_topics_2.tgs',
      ];
      final scenes = <({String name, RasterScene scene})>[];
      for (final path in tgsPaths) {
        final f = repositoryFile(path);
        if (!f.existsSync()) continue;
        final raw = decodeLottieBytes(f.readAsBytesSync());
        scenes.add((
          name: path.split('/').last,
          scene: RasterScene.compileBytes(raw, const FastLottieOptions()),
        ));
      }
      expect(scenes, isNotEmpty);

      try {
        for (final reuseDst in [false, true]) {
          final tempWs = RasterWorkspace(
            initialHeight: 256,
            preferNative: true,
            retainCoverage: false,
            temporalTiles: true,
            temporalReuseDst: reuseDst,
          );
          final freshWs = RasterWorkspace(
            initialHeight: 256,
            preferNative: true,
            retainCoverage: false,
            temporalTiles: false,
          );
          try {
            for (final item in scenes) {
              for (final dims in const [(128, 128), (127, 105), (256, 256)]) {
                final w = dims.$1;
                final h = dims.$2;
                final tempPix = NativePixelBuffer(w * h);
                final freshPix = NativePixelBuffer(w * h);
                try {
                  for (var f = 0; f < 10; f++) {
                    if (!reuseDst) {
                      tempPix.typedList.fillRange(0, w * h, 0xDEADBEEF);
                    }
                    renderSceneSoftware(
                      item.scene,
                      f.toDouble(),
                      freshPix,
                      w,
                      h,
                      freshWs,
                    );
                    renderSceneSoftware(
                      item.scene,
                      f.toDouble(),
                      tempPix,
                      w,
                      h,
                      tempWs,
                    );
                    expect(
                      tempPix.typedList,
                      orderedEquals(freshPix.typedList),
                      reason:
                          '${item.name} reuseDst=$reuseDst ${w}x$h frame=$f mismatch',
                    );
                  }
                } finally {
                  tempPix.dispose();
                  freshPix.dispose();
                }
              }
            }
            // Exercise non-aggressive and aggressive tile engine trimming after a 512x512 draw.
            final bigPix = NativePixelBuffer(512 * 512);
            final bigRef = NativePixelBuffer(512 * 512);
            try {
              renderSceneSoftware(
                scenes.first.scene,
                0.0,
                bigPix,
                512,
                512,
                tempWs,
              );
              tempWs.trimScratch(aggressive: false);
              renderSceneSoftware(
                scenes.first.scene,
                1.0,
                bigRef,
                512,
                512,
                freshWs,
              );
              renderSceneSoftware(
                scenes.first.scene,
                1.0,
                bigPix,
                512,
                512,
                tempWs,
              );
              expect(bigPix.typedList, orderedEquals(bigRef.typedList));
              tempWs.trimScratch(aggressive: true);
              renderSceneSoftware(
                scenes.first.scene,
                2.0,
                bigRef,
                512,
                512,
                freshWs,
              );
              renderSceneSoftware(
                scenes.first.scene,
                2.0,
                bigPix,
                512,
                512,
                tempWs,
              );
              expect(bigPix.typedList, orderedEquals(bigRef.typedList));

              // Verify releaseScene invalidates borrowed static gradient LUT pointers
              // even when another scene rendered most recently.
              if (scenes.length >= 2) {
                renderSceneSoftware(
                  scenes[0].scene,
                  0.0,
                  bigPix,
                  512,
                  512,
                  tempWs,
                );
                renderSceneSoftware(
                  scenes[1].scene,
                  0.0,
                  bigPix,
                  512,
                  512,
                  tempWs,
                );
                tempWs.releaseScene(scenes[0].scene);
                renderSceneSoftware(
                  scenes[0].scene,
                  1.0,
                  bigRef,
                  512,
                  512,
                  freshWs,
                );
                renderSceneSoftware(
                  scenes[0].scene,
                  1.0,
                  bigPix,
                  512,
                  512,
                  tempWs,
                );
                expect(bigPix.typedList, orderedEquals(bigRef.typedList));
              }
            } finally {
              bigPix.dispose();
              bigRef.dispose();
            }
          } finally {
            tempWs.dispose();
            freshWs.dispose();
          }
        }
      } finally {
        for (final item in scenes) {
          item.scene.dispose();
        }
      }
    },
  );
}
