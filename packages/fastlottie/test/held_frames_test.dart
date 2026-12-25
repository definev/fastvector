import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test/fixture_support.dart' show fixture, repositoryFile;
import 'fastlottie_test.dart' show render;
import 'raster_cache_test.dart' show record;

FastLottieComposition _held() {
  final doc = fixture('static')
    ..['ip'] = 2.5
    ..['op'] = 12.5;
  doc['layers'][0]['ks']['p'] = {
    'a': 1,
    'k': [
      {
        't': 2.5,
        's': [-32, 0],
        'h': 1,
      },
      {
        't': 6.5,
        's': [0, 0],
        'h': 1,
      },
      {
        't': 10.5,
        's': [32, 0],
      },
    ],
  };
  return FastLottieComposition.fromJson(doc);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fractional loops budget only reachable quantized samples', () async {
    const dest = Rect.fromLTWH(0, 0, 32, 32);
    const bytesPerImage = 32 * 32 * 4;
    for (final (span, poses) in [(0.5, 1), (10.5, 2), (11.0, 3)]) {
      final doc = fixture('static')..['op'] = span;
      doc['layers'][0]['ks']['p'] = {
        'a': 1,
        'k': [
          for (final t in [0, 5, 10])
            {
              't': t,
              's': [t * 8, 0],
              'h': 1,
            },
        ],
      };
      final comp = FastLottieComposition.fromJson(doc);
      expect(comp.frameCount, span.ceil());
      final player = FastLottiePlayer(comp);
      final raw = FastLottiePlayer(
        comp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(player.dispose);
      addTearDown(raw.dispose);
      await player.prepareRaster(
        width: 32,
        height: 32,
        maximumBytes: poses * bytesPerImage,
      );
      expect(player.rasterBytes, poses * bytesPerImage);
      for (final p in [0.0, .45, .5, .95, 1.0, .1]) {
        final actual = await render((c) => player.draw(c, dest, p), size: 32);
        final expected = await render((c) => raw.draw(c, dest, p), size: 32);
        expect(
          actual,
          orderedEquals(expected),
          reason: 'span=$span progress=$p',
        );
      }
    }
  });

  test('ten source samples fit a three-picture local or shared cache', () {
    final comp = _held();
    expect(comp.frameCount, 10);
    expect(comp.isStatic, isFalse);
    for (final cache in [null, FastLottiePictureCache()]) {
      if (cache != null) addTearDown(cache.dispose);
      final mode = FastLottieRenderMode.vector(
        pictureCache: cache,
        cache: const FastLottieCache(maximumFrames: 3),
      );
      final player = FastLottiePlayer(comp, mode: mode);
      addTearDown(player.dispose);
      for (final i in [3, 6, 9, 0, 1, 2, 4, 5, 7, 8]) {
        record(player, i / 10);
      }
      expect(player.cachedFrames, 3);
      expect(player.cacheHits, 7);
      expect(player.cacheMisses, 3);
      if (cache != null) {
        final second = FastLottiePlayer(_held(), mode: mode);
        addTearDown(second.dispose);
        record(second, .5);
        expect(second.cacheHits, 1);
        expect(second.debugHasScene, isFalse);
        expect(cache.cachedFrames, 3);
      }
    }
  });

  test(
    'prepared raster allocates once per hold and survives failed resize',
    () async {
      final comp = _held();
      final player = FastLottiePlayer(comp);
      final raw = FastLottiePlayer(
        comp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(player.dispose);
      addTearDown(raw.dispose);
      const budget = 3 * 64 * 64 * 4;
      await player.prepareRaster(width: 64, height: 64, maximumBytes: budget);
      expect(player.rasterBytes, budget);
      expect(player.rasterSize, const Size(64, 64));
      await expectLater(
        player.prepareRaster(width: 64, height: 64, maximumBytes: budget - 1),
        throwsArgumentError,
      );
      for (final i in [0, 3, 4, 7, 8, 10, 1, 9, 0]) {
        final actual = await render(
          (c) => player.draw(c, const Rect.fromLTWH(0, 0, 64, 64), i / 10),
          size: 64,
        );
        final expected = await render(
          (c) => raw.draw(c, const Rect.fromLTWH(0, 0, 64, 64), i / 10),
          size: 64,
        );
        expect(actual, orderedEquals(expected), reason: 'sample $i');
      }
      await player.prepareRaster(
        width: 128,
        height: 128,
        maximumBytes: budget,
        fitBudget: true,
      );
      expect(player.rasterSize, const Size(64, 64));
      expect(player.rasterBytes, budget);
      player.clearCache();
      expect(player.rasterBytes, 0);
      record(player, .8);
      record(player, .9);
      expect(player.cachedFrames, 1);
    },
  );

  test('NotoEmoji 1f47e replays 64 frames from four images', () async {
    final comp = FastLottieComposition.fromBytes(
      repositoryFile(
        'test/fixtures/tgs/NotoEmoji/emoji_u1f47e.tgs',
      ).readAsBytesSync(),
    );
    final player = FastLottiePlayer(comp);
    final raw = FastLottiePlayer(
      comp,
      mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
    );
    addTearDown(player.dispose);
    addTearDown(raw.dispose);
    expect(comp.frameCount, 64);
    for (var i = 0; i < comp.frameCount; i++) {
      record(player, i / comp.frameCount);
    }
    expect(player.cachedFrames, 4);
    expect(player.cacheHits, 60);
    const budget = 4 * 64 * 64 * 4;
    await player.prepareRaster(width: 64, height: 64, maximumBytes: budget);
    expect(player.rasterBytes, budget);
    for (var i = 0; i < comp.frameCount; i++) {
      final progress = i / comp.frameCount;
      const dest = Rect.fromLTWH(0, 0, 64, 64);
      final actual = await render(
        (c) => player.draw(c, dest, progress),
        size: 64,
      );
      final expected = await render(
        (c) => raw.draw(c, dest, progress),
        size: 64,
      );
      expect(actual, orderedEquals(expected), reason: 'sample $i');
    }
  });

  testWidgets('vector holds skip repaint until a transition or seek', (
    tester,
  ) async {
    final player = FastLottiePlayer(_held());
    final controller = AnimationController(vsync: tester);
    addTearDown(player.dispose);
    addTearDown(controller.dispose);
    Widget view(bool quantize) => Directionality(
      textDirection: TextDirection.ltr,
      child: FastLottieView(
        player: player,
        progress: controller,
        useFrameRate: quantize,
      ),
    );
    await tester.pumpWidget(view(true));
    int draws() => player.cacheMisses + player.cacheHits;
    final before = draws();
    for (final p in [.1, .2, .3]) {
      controller.value = p;
      await tester.pump();
    }
    expect(draws(), before);
    controller.value = .4;
    await tester.pump();
    expect(draws(), before + 1);
    controller.value = .2;
    await tester.pump();
    expect(draws(), before + 2);
    expect(player.cacheHits, 1);
    await tester.pumpWidget(view(false));
    final subframe = draws();
    controller.value = .21;
    await tester.pump();
    expect(draws(), subframe + 1);
    expect(player.cachedFrames, 2);
    await tester.pumpWidget(const SizedBox());
  });
}
