import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie/src/flutter/composition.dart'
    show CompositionPlayback;
import 'package:fastlottie_core/src/platform/compile_pool_io.dart';
import 'package:fastlottie_core/src/platform/isolate_io.dart';
import 'package:fastlottie_core/src/worker/worker_pool.dart';
import 'package:fastlottie_core/workers.dart' show isNativeCancelSupported;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test/fixture_support.dart' show fixture;
import 'fastlottie_test.dart' show render;

int _exitCompileWorker(List<int> _, FastLottieOptions _, bool _) =>
    Isolate.exit();

int _compileByteCount(List<int> bytes, FastLottieOptions _, bool _) =>
    bytes.length;

void _crashRasterWorker(WorkerEndpoint endpoint) {
  endpoint.messages.listen((_) => throw StateError('Worker failure'));
}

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
  for (var i = 0; i < 200 && cache.pendingFrames > 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  expect(cache.pendingFrames, 0);
  expect(cache.lastError, isNull);
}

double _mae(Uint8List a, Uint8List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum / a.length;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'different pixels never alias textures and disabling deduplication skips no uploads',
    (tester) async {
      final composition = FastLottieComposition.fromJson(fixture('icon'));
      for (final deduplicate in [false, true]) {
        final cache = FastLottieRasterCache(
          framesPerStrip: 1,
          deduplicateImageUploads: deduplicate,
          workerCount: 1,
        );
        final player = FastLottiePlayer(
          composition,
          mode: FastLottieRenderMode.raster(cache: cache),
        );
        try {
          for (final frame in [0, 20, 40]) {
            _record(player, frame / 60);
            await _drain(tester, cache);
          }
          expect(cache.skippedImageUploads, 0);
        } finally {
          player.dispose();
          cache.dispose();
        }
      }
    },
  );

  testWidgets(
    'progressive in-flight seeks settle on the latest frame and resize',
    (tester) async {
      final cache = FastLottieRasterCache(
        progressiveFirstFrame: true,
        workerCount: 1,
        maximumInFlight: 1,
      );
      final composition = FastLottieComposition.fromJson(fixture('icon'));
      final player = FastLottiePlayer(
        composition,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        player.dispose();
        cache.dispose();
      });
      _record(player, 0);
      _record(player, .6);
      _record(player, .2);
      await _drain(tester, cache);
      var hits = cache.hits;
      _record(player, .2);
      expect(cache.hits, hits + 1);
      _record(player, .8, size: 96);
      await _drain(tester, cache);
      hits = cache.hits;
      _record(player, .8, size: 96);
      expect(cache.hits, hits + 1);
      expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
    },
  );

  testWidgets(
    'duplicate strips reuse textures via 64-bit fingerprints and honor opt-out',
    (tester) async {
      // Animated transform with equal values: distinct source indices, same pixels.
      final json = fixture('static');
      json['layers'][0]['ks']['r'] = {
        'a': 1,
        'k': [
          {
            't': 0,
            's': [0],
          },
          {
            't': 59,
            's': [0],
          },
        ],
      };
      final composition = FastLottieComposition.fromJson(json);
      expect(composition.isStatic, isFalse);

      final disabledCache = FastLottieRasterCache(
        framesPerStrip: 4,
        deduplicateImageUploads: false,
        workerCount: 1,
      );
      final disabledPlayer = FastLottiePlayer(
        composition,
        mode: FastLottieRenderMode.raster(cache: disabledCache),
      );
      try {
        _record(disabledPlayer, 0);
        await _drain(tester, disabledCache);
        for (final frame in [1, 4, 8, 12]) {
          _record(disabledPlayer, frame / 60);
          await _drain(tester, disabledCache);
        }
        expect(disabledCache.skippedImageUploads, 0);
      } finally {
        disabledPlayer.dispose();
        disabledCache.dispose();
      }

      final cache = FastLottieRasterCache(framesPerStrip: 4, workerCount: 1);
      final player = FastLottiePlayer(
        composition,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        player.dispose();
        cache.dispose();
      });
      _record(player, 0);
      await _drain(tester, cache);
      expect(cache.skippedImageUploads, 0);
      _record(player, 1 / 60);
      await _drain(tester, cache);
      expect(cache.skippedImageUploads, greaterThan(0));
      for (final frame in [4, 8, 12, 0, 8]) {
        _record(player, frame / 60);
        await _drain(tester, cache);
        final hits = cache.hits;
        _record(player, frame / 60);
        expect(cache.hits, hits + 1);
        expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
      }
      // A reused clone must still paint valid pixels after its original front
      // handle was queued for disposal.
      _record(player, 8 / 60);
      await _drain(tester, cache);
      final beforePixels = await tester.runAsync(
        () => render(
          (canvas) =>
              player.draw(canvas, const ui.Rect.fromLTWH(0, 0, 64, 64), 8 / 60),
          size: 64,
        ),
      );
      expect(beforePixels!.any((v) => v != 0), isTrue);
      cache.clear();
      _record(player, 8 / 60);
      await _drain(tester, cache);
      final freshPixels = await tester.runAsync(
        () => render(
          (canvas) =>
              player.draw(canvas, const ui.Rect.fromLTWH(0, 0, 64, 64), 8 / 60),
          size: 64,
        ),
      );
      expect(beforePixels, orderedEquals(freshPixels!));
      _record(player, 0);
      await _drain(tester, cache);
      player.dispose();
    },
  );

  testWidgets(
    'progressive startup renders one sample then resumes regular strips',
    (tester) async {
      final comp = FastLottieComposition.fromJson(fixture('icon')..['op'] = 10);
      final cache = FastLottieRasterCache(framesPerStrip: 4, workerCount: 1);
      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        player.dispose();
        cache.dispose();
      });

      // Starting in the middle of a strip must render the requested frame only.
      _record(player, .6);
      await _drain(tester, cache);
      expect(cache.vectorRasterizedFrames, 1);
      expect(cache.gpuBytes, greaterThan(0));
      expect(cache.gpuBytes, lessThan(64 * 64 * 4));
      final dispatches = cache.workerDispatches;
      _record(player, .6);
      await _drain(tester, cache);
      expect(cache.workerDispatches, dispatches);

      // Advancing fills the regular strip, reusing source frame 6 from LZ4.
      _record(player, .7);
      await _drain(tester, cache);
      final hits = cache.hits;
      _record(player, .7);
      expect(cache.hits, hits + 1);
      expect(cache.compressedCacheHits, greaterThan(0));
      expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
      // Reverse seek, loop wrap and another advance all settle on exact samples.
      for (final progress in [.0, .1, .9, .0, .6]) {
        _record(player, progress);
        await _drain(tester, cache);
        final before = cache.hits;
        _record(player, progress);
        expect(cache.hits, before + 1);
        await _drain(tester, cache);
      }
    },
  );

  testWidgets(
    'miniStrip (K=4) reduces IPC/uploads 4x, isolates slots with 1px gutters, swaps O(1) at boundaries, and matches vector output',
    (tester) async {
      final json = fixture('icon')
        ..['op'] = 10; // 10 frames -> 3 strips (4, 4, 2)
      final comp = FastLottieComposition.fromJson(json);
      final total = comp.frameCount;
      expect(total, 10);

      final cache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        workerCount: 2,
      );
      expect(cache.framesPerStrip, 4);
      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final vector = FastLottiePlayer(
        comp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(() {
        player.dispose();
        vector.dispose();
        cache.dispose();
      });

      // Draw frame 0 -> Strip 0 (4 frames: 0..3) rendered in a single IPC dispatch.
      _record(player, 0 / total, size: 64);
      expect(cache.debugWorkerDispatches, 1);
      await _drain(tester, cache);
      expect(cache.debugEntryFramesPerStrip(player), 4);
      // Tight union bbox strip is strictly smaller than uncropped 64 * 259 * 4.
      expect(cache.gpuBytes, greaterThan(0));
      expect(cache.gpuBytes, lessThan(64 * 259 * 4));
      expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
      expect(cache.vectorRasterizedFrames, 4);

      // Draw frame 1 -> intra-strip hit! Triggers lookahead prefetch for Strip 1 (4..7).
      final hitsBefore1 = cache.hits;
      _record(player, 1 / total, size: 64);
      expect(cache.hits, hitsBefore1 + 1);
      await _drain(tester, cache);
      expect(cache.debugWorkerDispatches, 2); // Strip 0 + Strip 1

      // Frames 2 and 3 inside Strip 0 hit directly with 0 extra worker IPC dispatches.
      _record(player, 2 / total, size: 64);
      _record(player, 3 / total, size: 64);
      expect(cache.debugWorkerDispatches, 2);
      expect(cache.hits, hitsBefore1 + 3);

      // Verify visual accuracy for slots inside Strip 0 BEFORE advancing to Strip 1.
      for (final f in [1, 3]) {
        final actual = await tester.runAsync(
          () => render(
            (c) =>
                player.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), f / total),
            size: 64,
          ),
        );
        final expected = await tester.runAsync(
          () => render(
            (c) =>
                vector.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), f / total),
            size: 64,
          ),
        );
        expect(_mae(actual!, expected!), lessThan(1.5));
      }

      // Frame 4 crosses strip boundary -> O(1) swap promotes Strip 1, prefetches Strip 2 (8..9).
      final swapsBefore = cache.bufferSwaps;
      _record(player, 4 / total, size: 64);
      expect(cache.bufferSwaps, swapsBefore + 1);
      await _drain(tester, cache);
      expect(cache.debugWorkerDispatches, 3); // Strip 2 prefetched

      // Verify slots inside Strip 1 (5, 7) and Strip 2 (8) match vector output.
      for (final f in [5, 7, 8]) {
        if (f == 8) {
          _record(player, 8 / total, size: 64);
          await _drain(tester, cache);
        }
        final actual = await tester.runAsync(
          () => render(
            (c) =>
                player.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), f / total),
            size: 64,
          ),
        );
        final expected = await tester.runAsync(
          () => render(
            (c) =>
                vector.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), f / total),
            size: 64,
          ),
        );
        expect(_mae(actual!, expected!), lessThan(1.5));
      }

      // Backward seek to frame 1 hits canonical cache, re-populates Strip 0, and renders accurately.
      _record(player, 1 / total, size: 64);
      await _drain(tester, cache);
      final actualSeek = await tester.runAsync(
        () => render(
          (c) =>
              player.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), 1 / total),
          size: 64,
        ),
      );
      final expectedSeek = await tester.runAsync(
        () => render(
          (c) =>
              vector.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), 1 / total),
          size: 64,
        ),
      );
      expect(_mae(actualSeek!, expectedSeek!), lessThan(1.5));
    },
  );

  testWidgets(
    'miniStrip 1px transparent gutter prevents bilinear FilterQuality.low texture bleeding when scaled',
    (tester) async {
      final json = fixture('many_shapes')..['op'] = 8;
      final comp = FastLottieComposition.fromJson(json);
      final total = comp.frameCount;

      final cache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        resolutionScale: .5,
        workerCount: 1,
      );
      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final vector = FastLottiePlayer(
        comp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(() {
        player.dispose();
        vector.dispose();
        cache.dispose();
      });

      // Warm Strip 0 (0..3) at 64x64 physical (128 logical * 0.5 resolutionScale).
      _record(player, 0 / total, size: 128);
      await _drain(tester, cache);

      for (final f in [0, 1, 2, 3]) {
        final actual = await tester.runAsync(
          () => render(
            (c) => player.draw(
              c,
              const ui.Rect.fromLTWH(0, 0, 128, 128),
              f / total,
            ),
            size: 128,
          ),
        );
        final recorder = ui.PictureRecorder();
        vector.draw(
          ui.Canvas(recorder),
          const ui.Rect.fromLTWH(0, 0, 64, 64),
          f / total,
        );
        final pic = recorder.endRecording();
        final img = (await tester.runAsync(() => pic.toImage(64, 64)))!;
        final expected = await tester.runAsync(
          () => render(
            (c) => c.drawImageRect(
              img,
              const ui.Rect.fromLTWH(0, 0, 64, 64),
              const ui.Rect.fromLTWH(0, 0, 128, 128),
              ui.Paint()..filterQuality = ui.FilterQuality.low,
            ),
            size: 128,
          ),
        );
        img.dispose();
        pic.dispose();
        expect(_mae(actual!, expected!), lessThan(1.5));
      }
    },
  );

  testWidgets(
    'short animation fitting within 1 strip uses 1 VRAM buffer and 0 swaps/IPC across loops',
    (tester) async {
      final json = fixture('icon')..['op'] = 4; // 4 frames <= framesPerStrip 4
      final comp = FastLottieComposition.fromJson(json);
      final cache = FastLottieRasterCache(framesPerStrip: 4, workerCount: 1);
      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        player.dispose();
        cache.dispose();
      });

      _record(player, 0, size: 48);
      await _drain(tester, cache);

      final stripBytes = 48 * (4 * 48 + 3) * 4;
      expect(cache.reservedBytes, stripBytes);
      expect(cache.gpuBytes, greaterThan(0));
      expect(cache.gpuBytes, lessThan(stripBytes));
      final dispatchesAfterWarm = cache.debugWorkerDispatches;

      // Loop 3 full cycles -> 0 swaps, 0 extra worker dispatches, 100% cache hits.
      for (var loop = 0; loop < 3; loop++) {
        for (var f = 0; f < comp.frameCount; f++) {
          _record(player, f / comp.frameCount, size: 48);
          await _drain(tester, cache);
        }
      }
      expect(cache.debugWorkerDispatches, dispatchesAfterWarm);
      expect(cache.bufferSwaps, 0);
    },
  );

  testWidgets(
    'adaptive miniStrip chooses K by resolution and shrinks K cleanly to fit tight VRAM budgets',
    (tester) async {
      final json = fixture('icon')..['op'] = 12;
      final comp = FastLottieComposition.fromJson(json);

      // Generous budget at 64x64 -> picks adaptive K = 4.
      final generous = FastLottieRasterCache(workerCount: 1);
      final p1 = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: generous),
      );
      _record(p1, 0, size: 64);
      expect(generous.debugEntryFramesPerStrip(p1), 4);
      await _drain(tester, generous);
      p1.dispose();
      generous.dispose();

      // Tight budget (enough for 2 strips of K=2, not K=4) -> scales down to K = 2 instead of rejecting.
      const single64 = 64 * 64 * 4;
      const twoStrip2Bytes = 64 * (2 * 64 + 1) * 4 * 2;
      final tight = FastLottieRasterCache(
        maximumBytes: twoStrip2Bytes + single64,
        workerCount: 1,
      );
      final p2 = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: tight),
      );
      _record(p2, 0, size: 64);
      expect(tight.debugEntryFramesPerStrip(p2), 2);
      await _drain(tester, tight);
      p2.dispose();
      tight.dispose();
    },
  );

  testWidgets(
    'miniStrip shares canonical .flcache slots with single-frame pingPong across sessions',
    (tester) async {
      final tempDir = Directory.systemTemp.createTempSync(
        'fastlottie_strip_disk_',
      );
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final json = fixture('icon')..['op'] = 8;
      final comp1 = FastLottieComposition.fromJson(json);

      // Session 1: Mini-Strip renders all 8 frames in 2 strips -> writes 8 slots to .flcache.
      final cache1 = FastLottieRasterCache(
        framesPerStrip: 4,
        diskCacheDirectory: tempDir.path,
        workerCount: 1,
      );
      final p1 = FastLottiePlayer(
        comp1,
        mode: FastLottieRenderMode.raster(cache: cache1),
      );
      for (var f = 0; f < comp1.frameCount; f++) {
        _record(p1, f / comp1.frameCount, size: 48);
        await _drain(tester, cache1);
      }
      expect(cache1.diskBytes, greaterThan(0));
      expect(cache1.debugRegisteredWorkerScenes, 1);
      p1.dispose();
      cache1.dispose();

      // Session 2: classic pingPong (K=1) reads from the same .flcache with 0 vector renders.
      final comp2 = FastLottieComposition.fromJson(json);
      final cache2 = FastLottieRasterCache(
        framesPerStrip: 1,
        diskCacheDirectory: tempDir.path,
        workerCount: 1,
      );
      final p2 = FastLottiePlayer(
        comp2,
        mode: FastLottieRenderMode.raster(cache: cache2),
      );
      addTearDown(() {
        p2.dispose();
        cache2.dispose();
      });

      for (var f = 0; f < comp2.frameCount; f++) {
        _record(p2, f / comp2.frameCount, size: 48);
        await _drain(tester, cache2);
      }
      expect(cache2.vectorRasterizedFrames, 0);
      expect(cache2.debugRegisteredWorkerScenes, 0);
      expect(
        cache2.compressedCacheHits,
        greaterThanOrEqualTo(comp2.frameCount),
      );
    },
  );

  testWidgets(
    'tight budget dynamically demotes active K=4 strips (both warm and in-flight) to fit concurrent working set',
    (tester) async {
      // 12 distinct 12+ frame clips at 32x32:
      // - At K=1 (ping-pong): 2 * 32*32*4 = 8 KiB per entry -> 12 entries = 96 KiB.
      // - At K=4 (mini-strip): 2 * 32*(4*32+3)*4 = 33,536 B -> only 3 fit in 104 KiB without demotion.
      const k1Weight = 32 * 32 * 4 * 2;
      const budget = k1Weight * 13;

      List<FastLottiePlayer> makePlayers(FastLottieRasterCache c) => [
        for (var i = 0; i < 12; i++)
          FastLottiePlayer(
            FastLottieComposition.fromJson(
              fixture('icon')
                ..['op'] = 12 + i
                ..['layers'][0]['shapes'][0]['it'][1]['c'] = {
                  'a': 0,
                  'k': [(i % 5) / 5.0, i / 12.0, 0.85, 1.0],
                },
            ),
            mode: FastLottieRenderMode.raster(cache: c),
          ),
      ];

      // Scenario A: Warm first 3 at K=4, then 9 more pinned players force warm demotion.
      final warmCache = FastLottieRasterCache(
        maximumBytes: budget,
        workerCount: 2,
      );
      final warmPlayers = makePlayers(warmCache);
      addTearDown(() {
        for (final p in warmPlayers) {
          p.dispose();
        }
        warmCache.dispose();
      });

      for (var i = 0; i < 3; i++) {
        _record(warmPlayers[i], 0, size: 32);
      }
      await _drain(tester, warmCache);
      for (var i = 0; i < 3; i++) {
        expect(warmCache.debugEntryFramesPerStrip(warmPlayers[i]), 4);
      }
      expect(warmCache.gpuBytes, lessThanOrEqualTo(warmCache.reservedBytes));
      expect(warmCache.reservedBytes, lessThanOrEqualTo(budget));

      for (var i = 3; i < 12; i++) {
        _record(warmPlayers[i], 0, size: 32);
        expect(warmCache.gpuBytes, lessThanOrEqualTo(warmCache.reservedBytes));
        expect(warmCache.reservedBytes, lessThanOrEqualTo(budget));
      }
      await _drain(tester, warmCache);
      expect(warmCache.lastError, isNull);
      expect(warmCache.entries, 12);
      expect(warmCache.gpuBytes, lessThanOrEqualTo(warmCache.reservedBytes));
      expect(warmCache.reservedBytes, lessThanOrEqualTo(budget));

      // Every player renders accurate pixels after demotion.
      for (var i = 0; i < 12; i++) {
        final p = warmPlayers[i];
        final frame = 1 / p.composition.frameCount;
        _record(p, frame, size: 32);
        await _drain(tester, warmCache);
        final vector = FastLottiePlayer(
          p.composition,
          mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
        );
        final actual = await tester.runAsync(
          () => render(
            (c) => p.draw(c, const ui.Rect.fromLTWH(0, 0, 32, 32), frame),
            size: 32,
          ),
        );
        final expected = await tester.runAsync(
          () => render(
            (c) => vector.draw(c, const ui.Rect.fromLTWH(0, 0, 32, 32), frame),
            size: 32,
          ),
        );
        vector.dispose();
        expect(_mae(actual!, expected!), lessThan(1.5));
      }

      // Scenario B: All 12 players burst synchronously in Frame 0 while strips are still in flight.
      final burstCache = FastLottieRasterCache(
        maximumBytes: budget,
        workerCount: 2,
      );
      final burstPlayers = makePlayers(burstCache);
      addTearDown(() {
        for (final p in burstPlayers) {
          p.dispose();
        }
        burstCache.dispose();
      });

      for (final p in burstPlayers) {
        _record(p, 0, size: 32);
        expect(
          burstCache.gpuBytes,
          lessThanOrEqualTo(burstCache.reservedBytes),
        );
        expect(burstCache.reservedBytes, lessThanOrEqualTo(budget));
      }
      await _drain(tester, burstCache);
      expect(burstCache.lastError, isNull);
      expect(burstCache.entries, 12);
      expect(burstCache.gpuBytes, lessThanOrEqualTo(burstCache.reservedBytes));
      expect(burstCache.reservedBytes, lessThanOrEqualTo(budget));
    },
  );

  testWidgets('demoting a partial front strip leaves room for the next strip', (
    tester,
  ) async {
    // One K=4 entry fits initially. Three pinned entries can fit only after
    // the first entry drops to K=2 and the others use K=1.
    const budget = 32 * (4 * 32 + 3) * 4 * 2;
    final cache = FastLottieRasterCache(maximumBytes: budget, workerCount: 1);
    final players = [
      for (final frames in [11, 12, 13])
        FastLottiePlayer(
          FastLottieComposition.fromJson(fixture('icon')..['op'] = frames),
          mode: FastLottieRenderMode.raster(cache: cache),
        ),
    ];
    addTearDown(() {
      for (final player in players) {
        player.dispose();
      }
      cache.dispose();
    });
    final first = players.first;

    // Warm the three-frame tail (8–10) before admitting the other clips.
    _record(first, 8 / 11, size: 32);
    await _drain(tester, cache);
    expect(cache.debugEntryFramesPerStrip(first), 4);

    for (final player in players.skip(1)) {
      _record(player, 0, size: 32);
    }
    await _drain(tester, cache);
    expect(cache.entries, 3);
    expect(cache.debugEntryFramesPerStrip(first), 2);

    // Advance each clip so both buffers are used.
    _record(first, 9 / 11, size: 32);
    for (final player in players.skip(1)) {
      _record(player, 1 / player.composition.frameCount, size: 32);
    }
    await _drain(tester, cache);
    expect(cache.gpuBytes, lessThanOrEqualTo(cache.reservedBytes));
    expect(cache.reservedBytes, lessThanOrEqualTo(budget));
  });

  testWidgets('FastLottie default pipeline uses adaptive strips', (
    tester,
  ) async {
    final comp = FastLottieComposition.fromJson(fixture('icon'));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FastLottie(composition: comp, width: 64, height: 64),
      ),
    );

    final shared = FastLottieRasterCache.debugSharedDefaultCache;
    expect(shared, isNotNull);
    expect(shared!.framesPerStrip, isNull);

    await tester.pump(const Duration(milliseconds: 16));
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    expect(FastLottieRasterCache.debugSharedDefaultCache, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'worker survives large-to-small resolution transitions, scene-limit eviction retry, and cache.clear()',
    (tester) async {
      // Render one large animation with dynamic gradient + trim/matte paths ('features' at 512x512),
      // then drive >64 distinct compositions on 1 worker so maxWorkerScenes (64) evicts and
      // re-registers cleanly via _repSceneMissing, plus >16 small 48x48 dispatches to exercise trimming.
      final cache = FastLottieRasterCache(
        maximumBytes: 64 * 1024 * 1024,
        workerCount: 1,
      );
      addTearDown(cache.dispose);

      final features = FastLottieComposition.fromJson(
        fixture('features')..['op'] = 12,
      );
      final largePlayer = FastLottiePlayer(
        features,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      _record(largePlayer, 0.25, size: 512);
      await _drain(tester, cache);
      largePlayer.dispose();

      final smallPlayers = <FastLottiePlayer>[];
      for (var i = 0; i < 70; i++) {
        final json = fixture('icon')
          ..['op'] = 8
          ..['layers'][0]['shapes'][0]['it'][1]['c'] = {
            'a': 0,
            'k': [(i % 10) / 10.0, ((i ~/ 10) % 10) / 10.0, 0.75, 1.0],
          };
        final p = FastLottiePlayer(
          FastLottieComposition.fromJson(json),
          mode: FastLottieRenderMode.raster(cache: cache),
        );
        smallPlayers.add(p);
        _record(p, 0.0, size: 48);
        await _drain(tester, cache);
      }
      addTearDown(() {
        for (final p in smallPlayers) {
          p.dispose();
        }
      });

      expect(cache.debugRegisteredWorkerScenes, lessThanOrEqualTo(64));

      // The first small player was evicted. Revisiting it must re-register
      // the scene and render without growing the host's registration table.
      _record(smallPlayers.first, 4 / 8, size: 48);
      await _drain(tester, cache);
      expect(cache.lastError, isNull);

      // Verify features accuracy matches vector after scratch shrinking & gradient reuse.
      final featuresCheck = FastLottiePlayer(
        features,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final vector = FastLottiePlayer(
        features,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(() {
        featuresCheck.dispose();
        vector.dispose();
      });

      _record(featuresCheck, 0.25, size: 48);
      await _drain(tester, cache);
      final actual = await tester.runAsync(
        () => render(
          (c) =>
              featuresCheck.draw(c, const ui.Rect.fromLTWH(0, 0, 48, 48), 0.25),
          size: 48,
        ),
      );
      final expected = await tester.runAsync(
        () => render(
          (c) => vector.draw(c, const ui.Rect.fromLTWH(0, 0, 48, 48), 0.25),
          size: 48,
        ),
      );
      expect(_mae(actual!, expected!), lessThan(1.5));

      // clear() triggers _opClearMem (clearing worker RAM, open files, scenes, scratch)
      // and subsequent draw cleanly re-registers and renders.
      cache.clear();
      _record(featuresCheck, 0.5, size: 48);
      await _drain(tester, cache);
      expect(cache.lastError, isNull);
      expect(cache.bytes, greaterThan(0));
    },
  );

  testWidgets(
    'failed entry stays isolated and is evicted after its last player leaves',
    (tester) async {
      final corrupt = FastLottieComposition.fromJson(fixture('icon'));

      // Budget fits one K=4 strip (33,536 B at 32x32) but cannot fit even a
      // K=1 second entry (8,192 B) without demoting the first entry.
      final cache = FastLottieRasterCache(
        maximumBytes: 35000,
        workerCount: 1,
        allowUiVectorFallback: false,
      )..debugFailContentKey = corrupt.contentKey;
      final failed = FastLottiePlayer(
        corrupt,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final sharedFailed = FastLottiePlayer(
        corrupt,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final healthy = FastLottiePlayer(
        FastLottieComposition.fromJson(fixture('morph')),
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      addTearDown(() {
        failed.dispose();
        sharedFailed.dispose();
        healthy.dispose();
        cache.dispose();
      });

      _record(failed, 0, size: 32);
      _record(sharedFailed, 0, size: 32);
      for (var i = 0; i < 200 && cache.pendingFrames > 0; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      expect(cache.pendingFrames, 0);
      expect(cache.lastError, isA<StateError>());
      // Failed entry immediately reclaims its reserved budget & GPU resources.
      expect(cache.debugEntryFramesPerStrip(failed), 1);
      expect(cache.reservedBytes, 0);
      final dispatchesBeforeDemote = cache.workerDispatches;

      // Healthy entry must still admit and render despite failed entry's lastError.
      _record(healthy, 0, size: 32);
      for (var i = 0; i < 200 && cache.pendingFrames > 0; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      expect(cache.pendingFrames, 0);
      expect(cache.debugEntryFramesPerStrip(failed), 1);
      expect(cache.debugEntryFramesPerStrip(healthy), 4);
      expect(cache.workerDispatches, dispatchesBeforeDemote + 1);
      expect(cache.bytes, greaterThan(0));

      failed.dispose();
      expect(cache.entries, 2);
      expect(cache.debugEntryFramesPerStrip(sharedFailed), 1);
      sharedFailed.dispose();
      expect(cache.entries, 1);
      expect(cache.debugUnpinnedEntries, 0);
      expect(cache.debugEntryFramesPerStrip(healthy), 4);

      // A one-frame poster can report an error after its player leaves.
      // Its entry should also be removed, even if it was already in the LRU.
      final lateFailure = FastLottiePlayer(
        corrupt,
        mode: FastLottieRenderMode.poster(cache: cache),
      );
      addTearDown(lateFailure.dispose);
      _record(lateFailure, 0, size: 16);
      expect(cache.entries, 2);
      lateFailure.dispose();
      expect(cache.debugUnpinnedEntries, 1);
      for (var i = 0; i < 200 && cache.pendingFrames > 0; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      expect(cache.pendingFrames, 0);
      expect(cache.entries, 1);
      expect(cache.debugUnpinnedEntries, 0);
    },
  );

  test(
    'isolate exit errors complete requests and compile pool recovers',
    () async {
      final worker = startWorkerHandle(_crashRasterWorker);
      addTearDown(worker.dispose);
      final workerError = expectLater(
        worker.messages,
        emitsInOrder([emitsError(isA<RemoteError>()), emitsDone]),
      );
      worker.send(true);
      await workerError.timeout(const Duration(seconds: 3));
      await expectLater(
        runInCompilePool(
          [],
          const FastLottieOptions(),
          false,
          _exitCompileWorker,
        ).timeout(const Duration(seconds: 3)),
        throwsStateError,
      );
      expect(
        await runInCompilePool(
          [1],
          const FastLottieOptions(),
          false,
          _compileByteCount,
        ),
        1,
      );
    },
  );

  test(
    'cancelling one strip preserves another strip with the same cache key',
    () async {
      if (!isNativeCancelSupported || !isIsolatePoolSupported) return;
      final composition = FastLottieComposition.fromJson(fixture('icon'));
      final pool = RasterWorkerPool<Completer<_StripReply>>(
        listener: _StripTestListener(),
        workerCount: 1,
        maximumCompressedMemoryBytes: 1024 * 1024,
        maximumDiskBytes: 0,
      );
      addTearDown(pool.dispose);
      const key = 'shared';
      final shard = pool.shardForKey(key);
      final cancelled = Completer<_StripReply>();
      final kept = Completer<_StripReply>();
      final cancellation = expectLater(
        cancelled.future,
        throwsA(isA<StateError>()),
      );
      for (final context in [cancelled, kept]) {
        pool.dispatchStrip(
          context: context,
          shard: shard,
          dispatchedGen: 0,
          scene: composition.sceneTemplate,
          sourceBytes: null,
          contentKey: composition.contentKey,
          entryKey: key,
          stripStart: 0,
          stripCount: 2,
          startFrame: composition.startFrame,
          frameStep: 1,
          width: 16,
          height: 16,
          totalFrames: composition.frameCount,
          poster: false,
        );
      }
      pool.cancelInFlight(cancelled);
      expect(
        (await kept.future.timeout(const Duration(seconds: 3))).bytes,
        isNotEmpty,
      );
      await cancellation.timeout(const Duration(seconds: 3));
    },
  );

  test(
    'worker strips clear only gutter rows without stale leaks and emit 64-bit fingerprints',
    () async {
      final comp = FastLottieComposition.fromJson(fixture('icon'));
      const w = 32, h = 24, stripCount = 4;
      final stripH = h * stripCount + (stripCount - 1);

      Future<_StripReply> runStrip(
        RasterWorkerPool<Completer<_StripReply>> pool,
        String entryKey,
        int count,
        int width,
        int height,
      ) {
        final done = Completer<_StripReply>();
        pool.dispatchStrip(
          context: done,
          shard: pool.shardForKey(entryKey),
          dispatchedGen: 0,
          scene: comp.sceneTemplate,
          sourceBytes: null,
          contentKey: comp.contentKey,
          entryKey: entryKey,
          stripStart: 0,
          stripCount: count,
          startFrame: comp.startFrame,
          frameStep: 1.0,
          width: width,
          height: height,
          totalFrames: comp.frameCount,
          poster: false,
        );
        return done.future;
      }

      final listener = _StripTestListener();
      final pool =
          RasterWorkerPool<
            Completer<
              ({
                Uint8List bytes,
                int fpHi,
                int fpLo,
                int stripWidth,
                int stripHeight,
                int cropX,
                int cropY,
                int cropW,
                int cropH,
                int uniqueCount,
                Uint8List? slotMap,
              })
            >
          >(
            listener: listener,
            workerCount: 1,
            maximumCompressedMemoryBytes: 4 * 1024 * 1024,
            maximumDiskBytes: 0,
            deduplicateImageUploads: true,
          );
      addTearDown(pool.dispose);

      // Dirty the worker's persistent pixel buffer with a larger opaque frame first.
      final dirty = await runStrip(pool, 'dirty_entry', 1, w, stripH);
      expect(dirty.bytes.any((b) => b != 0), isTrue);

      // Render a 4-frame strip cold, then warm from RAM cache.
      final cold = await runStrip(pool, 'strip_entry', stripCount, w, h);
      final warm = await runStrip(pool, 'strip_entry', stripCount, w, h);
      final croppedRowBytes = cold.cropW * 4;
      final expectedStripH =
          cold.uniqueCount * cold.cropH + (cold.uniqueCount - 1);
      expect(cold.stripWidth, cold.cropW);
      expect(cold.stripHeight, expectedStripH);
      expect(cold.cropW, lessThanOrEqualTo(w));
      expect(cold.cropH, lessThanOrEqualTo(h));
      expect(cold.bytes.length, croppedRowBytes * expectedStripH);
      expect(cold.bytes, orderedEquals(warm.bytes));
      expect(cold.fpHi != 0 || cold.fpLo != 0, isTrue);
      expect((warm.fpHi, warm.fpLo), (cold.fpHi, cold.fpLo));

      // Verify every 1px gutter row between unique slots is strictly transparent.
      for (var j = 1; j < cold.uniqueCount; j++) {
        final padStart = (j * (cold.cropH + 1) - 1) * croppedRowBytes;
        expect(
          cold.bytes.sublist(padStart, padStart + croppedRowBytes),
          everyElement(0),
        );
      }

      // Verify slot 0 pixels match the corresponding cropped region of a single-frame render.
      final single = await runStrip(pool, 'strip_entry', 1, w, h);
      final singleRowBytes = single.cropW * 4;
      final slot0 = cold.slotMap != null ? cold.slotMap![0] : 0;
      final slot0Base = slot0 * (cold.cropH + 1) * croppedRowBytes;
      for (var y = 0; y < single.cropH; y++) {
        final coldY = single.cropY + y - cold.cropY;
        final coldStart =
            slot0Base +
            coldY * croppedRowBytes +
            (single.cropX - cold.cropX) * 4;
        final singleStart = y * singleRowBytes;
        expect(
          cold.bytes.sublist(coldStart, coldStart + singleRowBytes),
          orderedEquals(
            single.bytes.sublist(singleStart, singleStart + singleRowBytes),
          ),
        );
      }

      // Disabling upload deduplication suppresses worker fingerprints completely.
      final disabledPool =
          RasterWorkerPool<
            Completer<
              ({
                Uint8List bytes,
                int fpHi,
                int fpLo,
                int stripWidth,
                int stripHeight,
                int cropX,
                int cropY,
                int cropW,
                int cropH,
                int uniqueCount,
                Uint8List? slotMap,
              })
            >
          >(
            listener: listener,
            workerCount: 1,
            maximumCompressedMemoryBytes: 4 * 1024 * 1024,
            maximumDiskBytes: 0,
            deduplicateImageUploads: false,
          );
      addTearDown(disabledPool.dispose);
      final noFp = await runStrip(disabledPool, 'no_fp', stripCount, w, h);
      expect((noFp.fpHi, noFp.fpLo), (0, 0));
      expect(noFp.bytes, orderedEquals(cold.bytes));
    },
  );

  testWidgets(
    'all-transparent strip allocates zero GPU textures and swaps cleanly with visible strips',
    (tester) async {
      // Frames 0..3 have opacity 0 (completely blank); frames 4..7 are visible.
      final json = fixture('static')..['op'] = 8;
      json['layers'][0]['op'] = 8;
      json['layers'][0]['ks']['o'] = {
        'a': 1,
        'k': [
          {
            't': 0,
            's': [0],
            'h': 1,
          },
          {
            't': 4,
            's': [100],
          },
        ],
      };
      final comp = FastLottieComposition.fromJson(json);
      final cache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      final player = FastLottiePlayer(
        comp,
        mode: FastLottieRenderMode.raster(cache: cache),
      );
      final vector = FastLottiePlayer(
        comp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(() {
        player.dispose();
        vector.dispose();
        cache.dispose();
      });

      await tester.runAsync(
        () => player.prewarmCache(destinationSize: const Size(64, 64)),
      );
      await _drain(tester, cache);
      expect(cache.gpuBytes, 0);
      expect(cache.isolateTransferBytes, 0);

      // Drawing blank frame 0 hits zero-texture buffer and yields all-zero pixels.
      final hitsBeforeBlank = cache.hits;
      final blankPx = await tester.runAsync(
        () => render(
          (c) => player.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), 0 / 8),
          size: 64,
        ),
      );
      expect(cache.hits, hitsBeforeBlank + 1);
      expect(blankPx!.every((b) => b == 0), isTrue);

      // Advance to visible strip (frames 4..7) -> allocates cropped GPU texture and matches vector.
      _record(player, 4 / 8, size: 64);
      await _drain(tester, cache);
      expect(cache.gpuBytes, greaterThan(0));
      final actualVis = await tester.runAsync(
        () => render(
          (c) => player.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), 5 / 8),
          size: 64,
        ),
      );
      final expectedVis = await tester.runAsync(
        () => render(
          (c) => vector.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), 5 / 8),
          size: 64,
        ),
      );
      expect(actualVis!.any((b) => b != 0), isTrue);
      expect(_mae(actualVis, expectedVis!), lessThan(1.5));

      // Seek back to blank strip 0..3 -> returns to zero GPU bytes and blank pixels.
      _record(player, 1 / 8, size: 64);
      await _drain(tester, cache);
      final blankAgain = await tester.runAsync(
        () => render(
          (c) => player.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), 1 / 8),
          size: 64,
        ),
      );
      expect(blankAgain!.every((b) => b == 0), isTrue);
    },
  );

  testWidgets(
    'cropped strips preserve BoxFit.cover alignment, exact slot compaction, and translated frames',
    (tester) async {
      // 1. BoxFit.cover + Alignment clipping across cropped strip bounds.
      final coverComp = FastLottieComposition.fromJson(
        fixture('icon')..['op'] = 8,
      );
      final coverCache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      final coverPlayer = FastLottiePlayer(
        coverComp,
        mode: FastLottieRenderMode.raster(cache: coverCache),
      );
      final coverVector = FastLottiePlayer(
        coverComp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(() {
        coverPlayer.dispose();
        coverVector.dispose();
        coverCache.dispose();
      });

      for (final alignment in [
        Alignment.topLeft,
        Alignment.center,
        Alignment.bottomRight,
      ]) {
        const dest = ui.Rect.fromLTWH(0, 0, 96, 48);
        final rec = ui.PictureRecorder();
        coverPlayer.draw(
          ui.Canvas(rec),
          dest,
          2 / 8,
          fit: BoxFit.cover,
          alignment: alignment,
        );
        rec.endRecording().dispose();
        await _drain(tester, coverCache);

        final actual = await tester.runAsync(
          () => render(
            (c) => coverPlayer.draw(
              c,
              dest,
              2 / 8,
              fit: BoxFit.cover,
              alignment: alignment,
            ),
            size: 96,
          ),
        );
        final expected = await tester.runAsync(
          () => render(
            (c) => coverVector.draw(
              c,
              dest,
              2 / 8,
              fit: BoxFit.cover,
              alignment: alignment,
            ),
            size: 96,
          ),
        );
        expect(_mae(actual!, expected!), lessThan(1.5));
      }

      // 2. Exact unique-slot compaction on hold-value animated strip (4 identical frames -> 1 slot).
      final holdJson = fixture('static')..['op'] = 8;
      holdJson['layers'][0]['op'] = 8;
      holdJson['layers'][0]['ks']['r'] = {
        'a': 1,
        'k': [
          {
            't': 0,
            's': [0],
          },
          {
            't': 7,
            's': [0],
          },
        ],
      };
      final holdComp = FastLottieComposition.fromJson(holdJson);
      final holdCache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        workerCount: 1,
      );
      final holdPlayer = FastLottiePlayer(
        holdComp,
        mode: FastLottieRenderMode.raster(cache: holdCache),
      );
      addTearDown(() {
        holdPlayer.dispose();
        holdCache.dispose();
      });
      _record(holdPlayer, 0, size: 64);
      await _drain(tester, holdCache);
      // 4 identical frames compact to 1 unique cropped slot (< 1 uncropped 64x64 frame).
      expect(holdCache.gpuBytes, greaterThan(0));
      expect(holdCache.gpuBytes, lessThan(64 * 64 * 4));

      // 3. Translating rigid shape never aliases previous cropX/cropY position.
      final moveJson = fixture('static')..['op'] = 8;
      moveJson['layers'][0]['op'] = 8;
      moveJson['layers'][0]['ks']['p'] = {
        'a': 1,
        'k': [
          {
            't': 0,
            's': [16, 32, 0],
            'h': 1,
          },
          {
            't': 4,
            's': [48, 32, 0],
          },
        ],
      };
      final moveComp = FastLottieComposition.fromJson(moveJson);
      final moveCache = FastLottieRasterCache(
        framesPerStrip: 4,
        progressiveFirstFrame: false,
        deduplicateImageUploads: true,
        workerCount: 1,
      );
      final movePlayer = FastLottiePlayer(
        moveComp,
        mode: FastLottieRenderMode.raster(cache: moveCache),
      );
      final moveVector = FastLottiePlayer(
        moveComp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      addTearDown(() {
        movePlayer.dispose();
        moveVector.dispose();
        moveCache.dispose();
      });

      for (final f in [0, 4]) {
        _record(movePlayer, f / 8, size: 64);
        await _drain(tester, moveCache);
        final actual = await tester.runAsync(
          () => render(
            (c) =>
                movePlayer.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), f / 8),
            size: 64,
          ),
        );
        final expected = await tester.runAsync(
          () => render(
            (c) =>
                moveVector.draw(c, const ui.Rect.fromLTWH(0, 0, 64, 64), f / 8),
            size: 64,
          ),
        );
        expect(_mae(actual!, expected!), lessThan(1.5));
      }
    },
  );
}

typedef _StripReply = ({
  Uint8List bytes,
  int fpHi,
  int fpLo,
  int stripWidth,
  int stripHeight,
  int cropX,
  int cropY,
  int cropW,
  int cropH,
  int uniqueCount,
  Uint8List? slotMap,
});

final class _StripTestListener
    implements RasterWorkerListener<Completer<_StripReply>> {
  @override
  void onStripReady(
    Completer<_StripReply> context,
    int dispatchedGen, {
    required String entryKey,
    required int stripStart,
    required int stripCount,
    required int stripWidth,
    required int stripHeight,
    required Uint8List bgraBytes,
    required bool vectorRendered,
    required int vectorCount,
    required bool compressedHit,
    required int compressedCount,
    required int entryDiskBytes,
    required int renderMicros,
    required int kernelCalls,
    required int geometryCopyBytes,
    required int transferBytes,
    required int fpHi,
    required int fpLo,
    required int cropX,
    required int cropY,
    required int cropW,
    required int cropH,
    required int uniqueCount,
    required Uint8List? slotMap,
  }) {
    if (!context.isCompleted) {
      context.complete((
        bytes: bgraBytes,
        fpHi: fpHi,
        fpLo: fpLo,
        stripWidth: stripWidth,
        stripHeight: stripHeight,
        cropX: cropX,
        cropY: cropY,
        cropW: cropW,
        cropH: cropH,
        uniqueCount: uniqueCount,
        slotMap: slotMap,
      ));
    }
  }

  @override
  void onStripError(Completer<_StripReply> context, Object error) {
    if (!context.isCompleted) context.completeError(error);
  }

  @override
  void onStripCancelled(Completer<_StripReply> context, int dispatchedGen) {
    if (!context.isCompleted) {
      context.completeError(StateError('Strip cancelled'));
    }
  }

  @override
  void onWorkerInterrupted(Completer<_StripReply> context, Object error) =>
      onStripError(context, error);
}
