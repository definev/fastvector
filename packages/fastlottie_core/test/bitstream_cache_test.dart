import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fastlottie_core/src/cache/bitstream_cache.dart';
import 'package:fastlottie_core/src/cache/lz4.dart';
import 'package:fastlottie_core/workers.dart';
import 'package:test/test.dart';

void main() {
  const width = 53, height = 45, totalFrames = 4;

  List<Uint8List> makeFrames({required bool sparse}) {
    final rng = Random(42);
    final base = Uint8List.fromList(
      List.generate(width * height * 4, (_) => rng.nextInt(256)),
    );
    return List.generate(totalFrames, (i) {
      if (!sparse) {
        return Uint8List.fromList(
          List.generate(base.length, (_) => rng.nextInt(256)),
        );
      }
      final result = Uint8List.fromList(base);
      result[i * 4] = i;
      result[result.length - 4] = 100 + i;
      return result;
    });
  }

  void storeFrames(
    BitstreamStore store,
    List<Uint8List> frames, [
    List<int>? indices,
  ]) {
    final scratch = Lz4Scratch();
    for (final i in indices ?? [0, 1, 2, 3]) {
      store.storeFrame(
        entryKey: 'clip',
        width: width,
        height: height,
        totalFrames: totalFrames,
        poster: false,
        frameIndex: i,
        srcBgra: frames[i],
        scratch: scratch,
      );
    }
  }

  bool read(BitstreamStore store, int frame, Uint8List dst) =>
      store.tryReadFrame(
        entryKey: 'clip',
        width: width,
        height: height,
        totalFrames: totalFrames,
        poster: false,
        frameIndex: frame,
        dstBgra: dst,
      );

  test('RAM LRU stores, seeks, and respects budget and eviction', () {
    final store = BitstreamStore(maximumRamBytes: 512 * 1024);
    addTearDown(store.dispose);
    final frames = makeFrames(sparse: true);
    storeFrames(store, frames);
    expect(store.ramBytes, greaterThan(0));
    expect(store.hasAllFrames('clip', totalFrames), isTrue);

    final dst = Uint8List(frames.first.length);
    for (final f in [0, 1, 3, 3, 2, 0]) {
      expect(read(store, f, dst), isTrue);
      expect(dst, frames[f]);
    }

    store.evictEntryRam('clip');
    expect(store.ramBytes, 0);
    expect(store.hasAllFrames('clip', totalFrames), isFalse);

    storeFrames(store, makeFrames(sparse: false));
    store.maximumRamBytes = 0;
    expect(store.ramBytes, 0);
    expect(read(store, 0, dst), isFalse);
  });

  test('disk index over budget still allows RAM playback', () {
    final dir = Directory.systemTemp.createTempSync('fastlottie_index_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = BitstreamStore(
      diskCacheDirectory: dir.path,
      maximumDiskBytes: 4096,
    );
    addTearDown(store.dispose);
    final scratch = Lz4Scratch();
    final pixels = Uint8List(16 * 16 * 4);
    for (final frames in [256, 0x7fffffffffffffff]) {
      final key = formatBitstreamEntryKey('poster', 16, 16, frames);
      final result = store.storeFrame(
        entryKey: key,
        width: 16,
        height: 16,
        totalFrames: frames,
        poster: true,
        frameIndex: 0,
        srcBgra: pixels,
        scratch: scratch,
      );
      expect(result.entryDiskBytes, 0);
      expect(
        store.tryReadFrame(
          entryKey: key,
          width: 16,
          height: 16,
          totalFrames: frames,
          poster: true,
          frameIndex: 0,
          dstBgra: Uint8List(pixels.length),
        ),
        isTrue,
      );
    }
    expect(dir.listSync(), isEmpty);
  });

  test('an out-of-range disk offset resets the corrupt cache file cleanly', () {
    final dir = Directory.systemTemp.createTempSync('fastlottie_offset_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final pixels = Uint8List(16 * 16 * 4);
    const key = 'offset';
    final scratch = Lz4Scratch();
    final writer = BitstreamStore(diskCacheDirectory: dir.path);
    try {
      for (var frame = 0; frame < 2; frame++) {
        writer.storeFrame(
          entryKey: key,
          width: 16,
          height: 16,
          totalFrames: 2,
          poster: false,
          frameIndex: frame,
          srcBgra: pixels,
          scratch: scratch,
        );
      }
    } finally {
      writer.dispose();
    }
    final file = File('${dir.path}/$key.flcache');
    final bytes = file.readAsBytesSync();
    ByteData.sublistView(
      bytes,
    ).setUint64(BitstreamStore.headerSize, 0x7fffffffffffffff, Endian.little);
    file.writeAsBytesSync(bytes);

    final reader = BitstreamStore(diskCacheDirectory: dir.path);
    addTearDown(reader.dispose);
    bool readFrame(int index) => reader.tryReadFrame(
      entryKey: key,
      width: 16,
      height: 16,
      totalFrames: 2,
      poster: false,
      frameIndex: index,
      dstBgra: Uint8List(pixels.length),
    );
    expect(readFrame(1), isFalse);
    expect(readFrame(0), isFalse);
    expect(reader.recoveredCorruptions, 1);
    expect(file.existsSync(), isFalse);
  });

  test('BitstreamStore shares .flcache across poster and animation modes', () {
    final tempDir = Directory.systemTemp.createTempSync('fastlottie_poster_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });
    final frames = makeFrames(sparse: false);
    final scratch = Lz4Scratch();
    final key = formatBitstreamEntryKey(
      'shared_key',
      width,
      height,
      totalFrames,
    );

    final store1 = BitstreamStore(diskCacheDirectory: tempDir.path);
    store1.storeFrame(
      entryKey: key,
      width: width,
      height: height,
      totalFrames: totalFrames,
      poster: true,
      frameIndex: 0,
      srcBgra: frames[0],
      scratch: scratch,
    );
    store1.dispose();

    final store2 = BitstreamStore(diskCacheDirectory: tempDir.path);
    addTearDown(store2.dispose);
    final dst = Uint8List(width * height * 4);
    expect(
      store2.tryReadFrame(
        entryKey: key,
        width: width,
        height: height,
        totalFrames: totalFrames,
        poster: false,
        frameIndex: 0,
        dstBgra: dst,
      ),
      isTrue,
    );
    expect(dst, frames[0]);
    expect(store2.recoveredCorruptions, 0);
  });

  test(
    'two BitstreamStore handles sharing a directory do not overwrite appended frames',
    () {
      final dir = Directory.systemTemp.createTempSync('fastlottie_dual_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      const entryKey = 'shared_clip';
      const w = 16, h = 16, framesCount = 3;
      Uint8List makeFrame(int seed) => Uint8List.fromList(
        List.generate(w * h * 4, (i) => (seed * 37 + i * 13) & 0xFF),
      );
      final f0 = makeFrame(1);
      final f1 = makeFrame(2);
      final f2 = makeFrame(3);
      final scratch = Lz4Scratch();

      final storeA = BitstreamStore(diskCacheDirectory: dir.path);
      final storeB = BitstreamStore(diskCacheDirectory: dir.path);
      try {
        // Store A writes frame 0.
        storeA.storeFrame(
          entryKey: entryKey,
          width: w,
          height: h,
          totalFrames: framesCount,
          poster: false,
          frameIndex: 0,
          srcBgra: f0,
          scratch: scratch,
        );
        // Store B opens the same .flcache handle while frame 0 is the only slot.
        final tmp = Uint8List(w * h * 4);
        expect(
          storeB.tryReadFrame(
            entryKey: entryKey,
            width: w,
            height: h,
            totalFrames: framesCount,
            poster: false,
            frameIndex: 0,
            dstBgra: tmp,
          ),
          isTrue,
        );
        // Store A appends frame 1, then Store B appends frame 2.
        storeA.storeFrame(
          entryKey: entryKey,
          width: w,
          height: h,
          totalFrames: framesCount,
          poster: false,
          frameIndex: 1,
          srcBgra: f1,
          scratch: scratch,
        );
        storeB.storeFrame(
          entryKey: entryKey,
          width: w,
          height: h,
          totalFrames: framesCount,
          poster: false,
          frameIndex: 2,
          srcBgra: f2,
          scratch: scratch,
        );
      } finally {
        storeA.dispose();
        storeB.dispose();
      }

      // Reopen on a clean store and verify all 3 frames survived intact.
      final storeC = BitstreamStore(diskCacheDirectory: dir.path);
      addTearDown(storeC.dispose);
      final expected = [f0, f1, f2];
      for (var i = 0; i < framesCount; i++) {
        final out = Uint8List(w * h * 4);
        expect(
          storeC.tryReadFrame(
            entryKey: entryKey,
            width: w,
            height: h,
            totalFrames: framesCount,
            poster: false,
            frameIndex: i,
            dstBgra: out,
          ),
          isTrue,
          reason: 'frame $i must remain readable after concurrent appends',
        );
        expect(out, expected[i]);
      }
      expect(storeC.recoveredCorruptions, 0);
      expect(storeC.hasAllFrames(entryKey, framesCount), isTrue);
    },
  );

  test(
    'rasterVersion invalidates stale pixels independently of storage format version',
    () {
      final dir = Directory.systemTemp.createTempSync('fastlottie_rver_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      const entryKey = 'rver_clip';
      const w = 16, h = 16;
      final oldPixels = Uint8List(w * h * 4)..fillRange(0, w * h * 4, 0xAA);
      final newPixels = Uint8List(w * h * 4)..fillRange(0, w * h * 4, 0x55);
      final scratch = Lz4Scratch();

      final oldStore = BitstreamStore(
        diskCacheDirectory: dir.path,
        rasterVersion: 1,
      );
      oldStore.storeFrame(
        entryKey: entryKey,
        width: w,
        height: h,
        totalFrames: 2,
        poster: false,
        frameIndex: 0,
        srcBgra: oldPixels,
        scratch: scratch,
      );
      oldStore.dispose();

      // Reading with a newer rasterVersion must miss and cleanly delete the
      // stale file without incrementing recoveredCorruptions.
      final newStore = BitstreamStore(
        diskCacheDirectory: dir.path,
        rasterVersion: 2,
      );
      addTearDown(newStore.dispose);
      final out = Uint8List(w * h * 4);
      expect(
        newStore.tryReadFrame(
          entryKey: entryKey,
          width: w,
          height: h,
          totalFrames: 2,
          poster: false,
          frameIndex: 0,
          dstBgra: out,
        ),
        isFalse,
      );
      expect(newStore.recoveredCorruptions, 0);

      // Rewriting under rasterVersion: 2 succeeds and persists cleanly.
      newStore.storeFrame(
        entryKey: entryKey,
        width: w,
        height: h,
        totalFrames: 2,
        poster: false,
        frameIndex: 0,
        srcBgra: newPixels,
        scratch: scratch,
      );
      final reader = BitstreamStore(
        diskCacheDirectory: dir.path,
        rasterVersion: 2,
      );
      addTearDown(reader.dispose);
      expect(
        reader.tryReadFrame(
          entryKey: entryKey,
          width: w,
          height: h,
          totalFrames: 2,
          poster: false,
          frameIndex: 0,
          dstBgra: out,
        ),
        isTrue,
      );
      expect(out, newPixels);
      expect(reader.recoveredCorruptions, 0);
    },
  );

  test(
    'loop-preserving RAM eviction prevents Belady LRU thrashing when concurrent loops exceed budget and reclaims stale loops',
    () {
      // 4 distinct 8-frame animations with incompressible frames (~9.5 KB/frame
      // -> ~76 KB per full loop). Budget = 180 KB fits 2 full loops, NOT 4.
      const w = 53, h = 45, framesPerLoop = 8;
      final rng = Random(7);
      final clips = <String, List<Uint8List>>{};
      for (final name in ['clip_a', 'clip_b', 'clip_c', 'clip_d']) {
        clips[name] = List.generate(
          framesPerLoop,
          (_) => Uint8List.fromList(
            List.generate(w * h * 4, (_) => rng.nextInt(256)),
          ),
        );
      }

      final store = BitstreamStore(maximumRamBytes: 180 * 1024);
      addTearDown(store.dispose);
      final scratch = Lz4Scratch();
      final out = Uint8List(w * h * 4);

      // Interleave all 4 loops concurrently across 3 full cycles.
      // Under pure LRU, all 4 thrash to ~0% hit rate; under loop-preserving
      // eviction, 2 loops stay 100% resident (~50% total hit rate on cycles 2-3).
      var cycleHits = 0;
      var cycleLookups = 0;
      for (var cycle = 0; cycle < 3; cycle++) {
        for (var f = 0; f < framesPerLoop; f++) {
          for (final entry in clips.entries) {
            final hit = store.tryReadFrame(
              entryKey: entry.key,
              width: w,
              height: h,
              totalFrames: framesPerLoop,
              poster: false,
              frameIndex: f,
              dstBgra: out,
            );
            if (cycle >= 1) {
              cycleLookups++;
              if (hit) cycleHits++;
            }
            if (!hit) {
              store.storeFrame(
                entryKey: entry.key,
                width: w,
                height: h,
                totalFrames: framesPerLoop,
                poster: false,
                frameIndex: f,
                srcBgra: entry.value[f],
                scratch: scratch,
              );
            }
          }
        }
      }
      expect(store.ramBytes, lessThanOrEqualTo(store.maximumRamBytes));
      final completedClips = clips.keys
          .where((k) => store.hasAllFrames(k, framesPerLoop))
          .length;
      expect(completedClips, greaterThanOrEqualTo(2));
      expect(cycleHits / cycleLookups, greaterThanOrEqualTo(0.45));

      // Now simulate scrolling past clips a..d (they go cold) to a brand-new
      // clip_e: once cold, clip_e reclaims RAM and warms 100% completely.
      final clipE = List.generate(
        framesPerLoop,
        (_) => Uint8List.fromList(
          List.generate(w * h * 4, (_) => rng.nextInt(256)),
        ),
      );
      for (var cycle = 0; cycle < 8; cycle++) {
        for (var f = 0; f < framesPerLoop; f++) {
          if (!store.tryReadFrame(
            entryKey: 'clip_e',
            width: w,
            height: h,
            totalFrames: framesPerLoop,
            poster: false,
            frameIndex: f,
            dstBgra: out,
          )) {
            store.storeFrame(
              entryKey: 'clip_e',
              width: w,
              height: h,
              totalFrames: framesPerLoop,
              poster: false,
              frameIndex: f,
              srcBgra: clipE[f],
              scratch: scratch,
            );
          }
        }
      }
      expect(store.hasAllFrames('clip_e', framesPerLoop), isTrue);
    },
  );

  test(
    'shared native C compressed cache stores, decodes bit-exact, enforces loop-preserving budget, and frees cleanly',
    () {
      if (!isSharedNativeCacheSupported) return;
      final cacheId = sharedNativeCacheCreate(256 * 1024);
      expect(cacheId, isNonZero);
      addTearDown(() => sharedNativeCacheDestroy(cacheId));

      const w = 48, h = 48, total = 6;
      final frames = List.generate(total, (f) {
        final buf = Uint32List(w * h);
        // Draw a moving solid+gradient patch so FLQ/RLE32 exercise bbox cropping.
        for (var y = 8 + f; y < 32 + f; y++) {
          for (var x = 6 + f; x < 30 + f; x++) {
            buf[y * w + x] =
                0xFF000000 |
                (((x * 7 + f * 13) & 0xFF) << 16) |
                ((y * 5) << 8) |
                0x40;
          }
        }
        return buf;
      });

      final meta6 = Uint32List(6);
      for (var f = 0; f < total; f++) {
        expect(
          sharedNativeCacheStoreFromU32(
            cacheId,
            'native_clip',
            f,
            total,
            frames[f],
            w,
            h,
            outMeta6: meta6,
          ),
          isTrue,
        );
      }
      expect(sharedNativeCacheRamBytes(cacheId), greaterThan(0));
      expect(
        sharedNativeCacheHasAllFrames(cacheId, 'native_clip', total),
        isTrue,
      );

      final decoded = Uint32List(w * h);
      for (var f = 0; f < total; f++) {
        decoded.fillRange(0, decoded.length, 0);
        expect(
          sharedNativeCacheDecodeToU32(
            cacheId,
            'native_clip',
            f,
            decoded,
            0,
            w,
            0,
            0,
            skipZeroRuns: true,
          ),
          isTrue,
        );
        expect(decoded, orderedEquals(frames[f]));
      }

      // Empty frame round-trip.
      final blank = Uint32List(w * h);
      expect(
        sharedNativeCacheStoreFromU32(cacheId, 'blank_clip', 0, 1, blank, w, h),
        isTrue,
      );
      final meta7 = Int32List(7);
      expect(
        sharedNativeCachePeekMeta(cacheId, 'blank_clip', 0, meta7),
        isTrue,
      );
      expect(meta7[0], 0); // FL_CODEC_EMPTY

      sharedNativeCacheEvictEntry(cacheId, 'native_clip');
      expect(
        sharedNativeCacheHasAllFrames(cacheId, 'native_clip', total),
        isFalse,
      );
      sharedNativeCacheClear(cacheId);
      expect(sharedNativeCacheRamBytes(cacheId), 0);
    },
  );
}
