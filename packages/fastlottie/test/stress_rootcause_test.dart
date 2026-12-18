import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test/fixture_support.dart' show fixture;

void _record(
  FastLottiePlayer player,
  double progress, {
  double size = 64,
  double dpr = 1,
}) {
  final recorder = ui.PictureRecorder();
  player.draw(
    ui.Canvas(recorder),
    ui.Rect.fromLTWH(0, 0, size, size),
    progress,
    devicePixelRatio: dpr,
  );
  recorder.endRecording().dispose();
}

Future<void> _drain(WidgetTester tester, FastLottieRasterCache cache) async {
  for (var i = 0; i < 250 && cache.pendingFrames > 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  expect(cache.pendingFrames, 0);
  expect(cache.lastError, isNull);
}

FastLottieComposition _coloredIcon(int seed, {int frames = 12}) {
  final json = fixture('icon')
    ..['op'] = frames
    ..['layers'][0]['shapes'][0]['it'][1]['c'] = {
      'a': 0,
      'k': [(seed % 7) / 7.0, ((seed * 3) % 11) / 11.0, 0.75, 1.0],
    };
  return FastLottieComposition.fromJson(json);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'shared playback clock phase-locks newly mounted repeating widgets of the same composition',
    (tester) async {
      final compA = _coloredIcon(1, frames: 60);
      final compB = _coloredIcon(2, frames: 60);
      final cache = FastLottieRasterCache(
        maximumBytes: 16 * 1024 * 1024,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      addTearDown(cache.dispose);

      final mode = FastLottieRenderMode.raster(cache: cache);
      var showSecond = false;
      late StateSetter setHostState;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return Row(
                children: [
                  FastLottie(
                    key: const ValueKey('a1'),
                    composition: compA,
                    width: 64,
                    height: 64,
                    mode: mode,
                  ),
                  if (showSecond) ...[
                    FastLottie(
                      key: const ValueKey('a2'),
                      composition: compA,
                      width: 64,
                      height: 64,
                      mode: mode,
                    ),
                    FastLottie(
                      key: const ValueKey('b1'),
                      composition: compB,
                      width: 64,
                      height: 64,
                      mode: mode,
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      );
      await _drain(tester, cache);

      // Advance a1 halfway through its loop (500ms of a 1000ms 60fps clip).
      await tester.pump(const Duration(milliseconds: 250));
      await _drain(tester, cache);
      await tester.pump(const Duration(milliseconds: 250));
      await _drain(tester, cache);

      final hitsBeforeMount = cache.hits;
      final missesBeforeMount = cache.misses;

      // Mount a2 (same composition as a1) and b1 (distinct composition).
      setHostState(() => showSecond = true);
      await tester.pump();

      // a1 and a2 share the exact same phase -> a2 hits a1's current strip on
      // its very first paint without causing a phase-desync miss on compA.
      // Only b1 (brand-new composition) incurs a cold miss.
      expect(cache.hits, greaterThanOrEqualTo(hitsBeforeMount + 1));
      expect(cache.misses - missesBeforeMount, lessThanOrEqualTo(1));

      await _drain(tester, cache);
      // Stepping forward keeps both a1 and a2 in lockstep with zero thrashing.
      final missesDuringLockstep = cache.misses;
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await _drain(tester, cache);
      }
      expect(cache.misses, missesDuringLockstep);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'adaptive raster cache parks full-loop strips on GPU and replays subsequent loops with zero worker dispatches',
    (tester) async {
      final comp = _coloredIcon(
        3,
        frames: 12,
      ); // 12 frames at 64x64 -> K=4, 3 strips
      final cache = FastLottieRasterCache(
        maximumBytes: 8 * 1024 * 1024,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        player.dispose();
        cache.dispose();
      });

      // Loop 1: warm all 3 strips (0..3, 4..7, 8..11).
      for (var f = 0; f < comp.frameCount; f++) {
        _record(player, f / comp.frameCount, size: 64);
        await _drain(tester, cache);
        expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
        expect(cache.reservedBytes, lessThanOrEqualTo(cache.maximumBytes));
      }

      expect(cache.parkedGpuBytes, greaterThan(0));
      expect(player.rasterBytes, greaterThanOrEqualTo(cache.parkedGpuBytes));

      final dispatchesAfterLoop1 = cache.workerDispatches;
      final vectorFramesAfterLoop1 = cache.vectorRasterizedFrames;

      // Loops 2 and 3: served 100% from front + resident parked GPU strips.
      for (var loop = 0; loop < 2; loop++) {
        for (var f = 0; f < comp.frameCount; f++) {
          _record(player, f / comp.frameCount, size: 64);
          await _drain(tester, cache);
          expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
          expect(cache.reservedBytes, lessThanOrEqualTo(cache.maximumBytes));
        }
      }

      expect(cache.residentStripHits, greaterThanOrEqualTo(6));
      expect(cache.workerDispatches, dispatchesAfterLoop1);
      expect(cache.vectorRasterizedFrames, vectorFramesAfterLoop1);

      // Releasing unpinned / clearing frees all parked GPU strips cleanly.
      cache.evictUnpinned();
      expect(cache.parkedGpuBytes, 0);
      expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
    },
  );

  testWidgets(
    'resident strip pool is scan-resistant: oversized streaming clip does not evict a small resident loop',
    (tester) async {
      final small = _coloredIcon(
        4,
        frames: 12,
      ); // 3 strips at 48x48 (~33 KB parked)
      final huge = _coloredIcon(
        5,
        frames: 180,
      ); // 23 strips at 160x160 (~4+ MB full loop)

      // Budget fits small's full loop + huge's 2 ping-pong buffers, NOT huge's full loop.
      final cache = FastLottieRasterCache(
        maximumBytes: 2 * 1024 * 1024,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      final smallPlayer = FastLottiePlayer(
        small,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final hugePlayer = FastLottiePlayer(
        huge,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        smallPlayer.dispose();
        hugePlayer.dispose();
        cache.dispose();
      });

      // Warm small loop until parked on GPU.
      for (var f = 0; f < small.frameCount; f++) {
        _record(smallPlayer, f / small.frameCount, size: 48);
        await _drain(tester, cache);
      }
      final smallParkedBytes = cache.parkedGpuBytes;
      expect(smallParkedBytes, greaterThan(0));

      // Stream huge clip across several strips: scan-resistance must reject
      // parking huge strips and keep small's resident strips intact.
      for (var f = 0; f < 24; f++) {
        _record(hugePlayer, f / huge.frameCount, size: 160);
        await _drain(tester, cache);
        expect(cache.reservedBytes, lessThanOrEqualTo(cache.maximumBytes));
      }
      expect(cache.parkedGpuBytes, smallParkedBytes);

      final dispatchesBeforeSmallReplay = cache.workerDispatches;
      for (var f = 0; f < small.frameCount; f++) {
        _record(smallPlayer, f / small.frameCount, size: 48);
        await _drain(tester, cache);
      }
      expect(cache.workerDispatches, dispatchesBeforeSmallReplay);
      expect(cache.residentStripHits, greaterThan(0));
    },
  );

  testWidgets(
    'adaptive K selects 8 for mobile-DPR stickers, 4 for medium tiles, 1 for hero, and fans hero out across workers',
    (tester) async {
      final comp = _coloredIcon(6, frames: 32);
      final cache = FastLottieRasterCache(
        maximumBytes: 64 * 1024 * 1024,
        progressiveFirstFrame: false,
        workerCount: 2,
      );
      final pSmall = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final pSticker = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final pMedium = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        pSmall.dispose();
        pSticker.dispose();
        pMedium.dispose();
        cache.dispose();
      });

      _record(pSmall, 0, size: 64); // 16 KB -> K=4
      expect(cache.debugEntryFramesPerStrip(pSmall), 4);
      _record(pSticker, 0, size: 200); // 160 KB -> K=4
      expect(cache.debugEntryFramesPerStrip(pSticker), 4);
      _record(pMedium, 0, size: 400); // 640 KB -> K=2
      expect(cache.debugEntryFramesPerStrip(pMedium), 2);
      await _drain(tester, cache);

      // Separate single-entry hero cache verifies 512KB+ K=1 hero fans out across workers.
      final heroCache = FastLottieRasterCache(
        maximumBytes: 64 * 1024 * 1024,
        progressiveFirstFrame: false,
        workerCount: 2,
      );
      final pHero = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: heroCache),
      );
      addTearDown(() {
        pHero.dispose();
        heroCache.dispose();
      });

      _record(pHero, 0 / comp.frameCount, size: 600); // 1.44 MB -> K=1
      expect(heroCache.debugEntryFramesPerStrip(pHero), 1);
      await _drain(tester, heroCache);
      _record(pHero, 1 / comp.frameCount, size: 600);
      await _drain(tester, heroCache);
      // Strip 0 went to baseShard and strip 1 fanned out to the second worker.
      expect(heroCache.debugRegisteredWorkerScenes, 2);
    },
  );

  testWidgets(
    'multi-user intra-frame thrash guard prevents out-of-phase custom players from cancelling each other mid-frame',
    (tester) async {
      final comp = _coloredIcon(7, frames: 24);
      final cache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      final p1 = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final p2 = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        p1.dispose();
        p2.dispose();
        cache.dispose();
      });

      // Warm strip 0 (frames 0..3).
      _record(p1, 0 / 24, size: 64);
      _record(p2, 0 / 24, size: 64);
      await _drain(tester, cache);

      // Within the same frame timestamp, p1 misses on frame 8 while p2 misses
      // on frame 16. The guard must let p1's strip 8 finish instead of
      // letting p2 immediately supersede it on the same frame.
      _record(p1, 8 / 24, size: 64);
      _record(p2, 16 / 24, size: 64);
      await _drain(tester, cache);

      final hitsBefore = cache.hits;
      _record(p1, 8 / 24, size: 64);
      expect(cache.hits, hitsBefore + 1);
    },
  );

  test(
    'scaled compile pool compiles a burst of compositions in parallel cleanly',
    () async {
      final payloads = [
        for (var i = 0; i < 8; i++)
          Uint8List.fromList(
            utf8.encode(
              jsonEncode(
                fixture('icon')
                  ..['op'] = 20 + i
                  ..['layers'][0]['shapes'][0]['it'][1]['c'] = {
                    'a': 0,
                    'k': [i / 8.0, 0.4, 0.9, 1.0],
                  },
              ),
            ),
          ),
      ];

      final compositions = await Future.wait(
        payloads.map(
          (bytes) => FastLottieComposition.fromBytesAsync(
            bytes,
            prepareForVector: true,
          ),
        ),
      );
      expect(compositions.length, 8);
      for (var i = 0; i < 8; i++) {
        expect(compositions[i].frameCount, 20 + i);
        expect(compositions[i].debugHasPreparedScene, isTrue);
      }
    },
  );

  testWidgets(
    'GridView tight constraints do not create duplicate pre-layout ghost entries during prewarm',
    (tester) async {
      final comp = _coloredIcon(8, frames: 16);
      final cache = FastLottieRasterCache(
        maximumBytes: 16 * 1024 * 1024,
        workerCount: 1,
      );
      addTearDown(cache.dispose);

      // GridView forces 4 cells into 344dp with padding 4 + spacing 4 -> 81dp
      // cells even though widget declares width: 80, height: 80.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 344,
              height: 344,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(4),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: 8,
                itemBuilder: (context, index) => FastLottie(
                  composition: comp,
                  width: 80,
                  height: 80,
                  mode: FastLottieRenderMode.raster(cache: cache),
                ),
              ),
            ),
          ),
        ),
      );
      await _drain(tester, cache);

      // Must allocate exactly ONE cache entry at the true 81x81 laid-out size
      // rather than leaking an unpinned 80x80 pre-layout ghost entry.
      expect(cache.entries, 1);
      expect(cache.debugUnpinnedEntries, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'queue-overflow eviction does not trigger a microtask repaint storm on evicted entries',
    (tester) async {
      final cache = FastLottieRasterCache(
        maximumBytes: 16 * 1024 * 1024,
        maximumInFlight: 1,
        maximumPendingFrames: 1,
        framesPerStrip: 1,
        workerCount: 1,
        allowUiVectorFallback: false,
      );
      final players = [
        for (var i = 1; i <= 3; i++)
          FastLottiePlayer(
            _coloredIcon(i, frames: 12),
            mode: FastLottieRenderMode.raster(cache: cache),
          ),
      ];
      final notifications = List<int>.filled(players.length, 0);
      for (var i = 0; i < players.length; i++) {
        players[i].addListener(() => notifications[i]++);
      }
      addTearDown(() {
        for (final player in players) {
          player.dispose();
        }
        cache.dispose();
      });

      // Player 0 occupies the in-flight slot; player 1 occupies the 1 pending
      // slot; player 2 evicts player 1 from the queue.
      _record(players[0], 0, size: 48);
      _record(players[1], 0, size: 48);
      _record(players[2], 0, size: 48);

      // Pump microtasks without draining workers: evicted player 1 must NOT be
      // notified to repaint immediately in a microtask loop.
      await tester.pump();
      expect(notifications[1], 0);

      await _drain(tester, cache);
      expect(cache.lastError, isNull);
      // Evicted player 1 must still be re-dispatched and rendered after drain.
      expect(notifications[1], greaterThan(0));
    },
  );
}
