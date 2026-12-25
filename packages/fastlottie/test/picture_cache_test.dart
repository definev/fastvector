import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test/fixture_support.dart' show fixture;
import 'raster_cache_test.dart' show distinctIcon, record;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'FastLottiePictureCache shares recorded pictures across players without constructing a second scene',
    () {
      final comp = FastLottieComposition.fromJson(fixture('icon'));
      final cache = FastLottiePictureCache(maximumCompositions: 4);
      addTearDown(cache.dispose);

      final first = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.vector(
          cache: FastLottieCache.unbounded,
          pictureCache: cache,
        ),
      );
      record(first, 0.0);
      expect(first.debugHasScene, isTrue);
      expect(first.cacheMisses, 1);
      expect(cache.misses, 1);
      expect(cache.cachedFrames, 1);
      first.dispose();
      // Disposing a vector player recycles its scene for future misses.
      expect(comp.debugHasPreparedScene, isTrue);
      expect(cache.entries, 1);
      expect(cache.cachedFrames, 1);

      final second = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.vector(
          cache: FastLottieCache.unbounded,
          pictureCache: cache,
        ),
      );
      addTearDown(second.dispose);
      record(second, 0.0);
      expect(second.cacheHits, 1);
      expect(cache.hits, 1);
      // Warm picture hit never even forks or takes the scene.
      expect(second.debugHasScene, isFalse);
      expect(comp.debugHasPreparedScene, isTrue);
    },
  );

  test(
    'FastLottiePictureCache evicts oldest unpinned compositions while preserving active players',
    () {
      final c1 = distinctIcon(1);
      final c2 = distinctIcon(2);
      final c3 = distinctIcon(3);
      final c4 = distinctIcon(4);
      final cache = FastLottiePictureCache(maximumCompositions: 2);
      addTearDown(cache.dispose);

      final p1 = FastLottiePlayer(
        c1,
        mode: FastLottieRenderMode.vector(
          cache: FastLottieCache.unbounded,
          pictureCache: cache,
        ),
      );
      final p2 = FastLottiePlayer(
        c2,
        mode: FastLottieRenderMode.vector(
          cache: FastLottieCache.unbounded,
          pictureCache: cache,
        ),
      );
      record(p1, 0.0);
      record(p2, 0.0);
      expect(cache.entries, 2);

      // Release p1 so c1 becomes the oldest unpinned entry; keep p2 pinned.
      p1.dispose();

      final p3 = FastLottiePlayer(
        c3,
        mode: FastLottieRenderMode.vector(
          cache: FastLottieCache.unbounded,
          pictureCache: cache,
        ),
      );
      record(p3, 0.0);
      // Pinned players do not starve the unpinned warm LRU (1 unpinned <= 2).
      expect(cache.entries, 3);
      p3.dispose();
      expect(cache.entries, 3); // 1 pinned (c2) + 2 unpinned (c1, c3).

      final p4 = FastLottiePlayer(
        c4,
        mode: FastLottieRenderMode.vector(
          cache: FastLottieCache.unbounded,
          pictureCache: cache,
        ),
      );
      record(p4, 0.0);
      p4.dispose();
      // 3rd unpinned composition evicts oldest unpinned (c1): 1 pinned + 2 unpinned.
      expect(cache.entries, 3);

      cache.evictUnpinned();
      // Only pinned p2 remains.
      expect(cache.entries, 1);
      expect(cache.cachedFrames, 1);

      cache.clear();
      expect(cache.cachedFrames, 0);
      p2.dispose();
      expect(cache.entries, 0);
    },
  );

  testWidgets('FastLottie widget forwards pictureCache to its vector player', (
    tester,
  ) async {
    final comp = FastLottieComposition.fromJson(fixture('icon'));
    final cache = FastLottiePictureCache(maximumCompositions: 4);
    addTearDown(cache.dispose);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: FastLottie(
            composition: comp,
            width: 64,
            height: 64,
            animate: false,
            mode: FastLottieRenderMode.vector(
              cache: FastLottieCache.unbounded,
              pictureCache: cache,
            ),
          ),
        ),
      ),
    );
    expect(cache.misses, 1);
    expect(cache.cachedFrames, 1);

    // Unmount and remount a fresh widget for the same composition.
    await tester.pumpWidget(const SizedBox.shrink());
    expect(cache.entries, 1);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: FastLottie(
            composition: comp,
            width: 64,
            height: 64,
            animate: false,
            mode: FastLottieRenderMode.vector(
              cache: FastLottieCache.unbounded,
              pictureCache: cache,
            ),
          ),
        ),
      ),
    );
    expect(cache.hits, greaterThanOrEqualTo(1));
    expect(cache.misses, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test(
    'FastLottiePictureCache shares a bounded active picture across simultaneous players even when loop exceeds maximumFrames',
    () {
      // icon has 60 frames > maximumFrames: 2, so full-loop caching is bypassed
      // (`!loopFits`), yet simultaneous players share an active 1-2 frame window.
      final comp = FastLottieComposition.fromJson(fixture('icon'));
      final cache = FastLottiePictureCache(maximumCompositions: 4);
      addTearDown(cache.dispose);

      final mode = FastLottieRenderMode.vector(
        cache: const FastLottieCache(maximumFrames: 2),
        pictureCache: cache,
      );
      final players = [
        for (var i = 0; i < 4; i++) FastLottiePlayer(comp, mode: mode),
      ];
      addTearDown(() {
        for (final p in players) {
          p.dispose();
        }
      });

      // Frame 0: first draw registers user 0; user 1 sees sharedUsers (2+) and
      // records once; users 2 and 3 hit cache without constructing a scene.
      for (final p in players) {
        record(p, 0.0);
      }
      expect(cache.cachedFrames, lessThanOrEqualTo(2));
      expect(cache.hits, greaterThanOrEqualTo(2));
      expect(players[2].debugHasScene, isFalse);
      expect(players[3].debugHasScene, isFalse);

      // Advance across 10 frames: each frame is recorded once and shared by the
      // remaining 3 simultaneous players, while cachedFrames stays <= 2.
      final hitsBefore = cache.hits;
      final missesBefore = cache.misses;
      for (var f = 1; f <= 10; f++) {
        for (final p in players) {
          record(p, f / 60);
        }
        expect(cache.cachedFrames, lessThanOrEqualTo(2));
      }
      expect(cache.misses - missesBefore, 10);
      expect(cache.hits - hitsBefore, 30);
      expect(players[2].debugHasScene, isFalse);
      expect(players[3].debugHasScene, isFalse);
    },
  );

  test(
    'FastLottiePictureCache deduplicates repeated single-user draws on oversized low-fps loops without bloating',
    () {
      final json = fixture('icon')..['fr'] = 30;
      final comp = FastLottieComposition.fromJson(json);
      final cache = FastLottiePictureCache(maximumCompositions: 4);
      addTearDown(cache.dispose);

      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.vector(
          cache: const FastLottieCache(maximumFrames: 2),
          pictureCache: cache,
        ),
      );
      addTearDown(player.dispose);

      // Draw 1: direct draw (no PictureRecorder overhead on single advancing frame).
      record(player, 0.0);
      expect(cache.cachedFrames, 0);
      expect(cache.hits, 0);

      // Draw 2 of same frame on 30fps clip: records into 1-frame active slot.
      record(player, 0.0);
      expect(cache.cachedFrames, 1);

      // Draw 3 of same frame: hits shared active slot.
      record(player, 0.0);
      expect(cache.hits, 1);
      expect(cache.cachedFrames, 1);
    },
  );
}
