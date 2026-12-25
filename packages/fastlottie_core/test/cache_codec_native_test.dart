import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fastlottie_core/src/cache/bitstream_cache.dart';
import 'package:fastlottie_core/src/cache/cache_codec_io.dart';
import 'package:fastlottie_core/src/cache/cache_codec_stub.dart' as stub;
import 'package:fastlottie_core/src/cache/lz4.dart';
import 'package:test/test.dart';

void main() {
  final table = Uint32List.fromList([
    for (var i = 0; i < 256; i++)
      (() {
        var crc = i;
        for (var bit = 0; bit < 8; bit++) {
          crc = (crc & 1) == 0 ? crc >>> 1 : (crc >>> 1) ^ 0xedb88320;
        }
        return crc;
      })(),
  ]);
  bool? decode(Uint8List src, Uint8List dst, int? crc) =>
      decodeCacheFrameNative(
        src,
        0,
        src.length,
        dst,
        dst.length,
        false,
        crc,
        table,
      );

  test(
    '64-bit frame fingerprints stay consistent across store, RAM, and disk',
    () {
      const width = 48, height = 48, totalFrames = 4;
      const frameBytes = width * height * 4;
      final rng = Random(30);
      final base = Uint8List.fromList(
        List.generate(frameBytes, (_) => rng.nextInt(256)),
      );
      final frames = List.generate(totalFrames, (i) {
        final copy = Uint8List.fromList(base);
        copy[i * 4] = i + 1;
        return copy;
      });

      final dir = Directory.systemTemp.createTempSync('fastlottie-fp-');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final store = BitstreamStore(
        diskCacheDirectory: dir.path,
        maximumRamBytes: 512 * 1024,
      );
      addTearDown(store.dispose);
      final scratch = Lz4Scratch();
      final storedFps = <(int, int)>[];
      for (var i = 0; i < totalFrames; i++) {
        final res = store.storeFrame(
          entryKey: 'fp_clip',
          width: width,
          height: height,
          totalFrames: totalFrames,
          poster: false,
          frameIndex: i,
          srcBgra: frames[i],
          scratch: scratch,
        );
        expect(res.fpHi != 0 || res.fpLo != 0, isTrue);
        storedFps.add((res.fpHi, res.fpLo));
      }
      expect(storedFps.toSet().length, totalFrames);

      // Order sensitivity when folding per-slot fingerprints into a strip.
      (int, int) foldStrip(List<(int, int)> slots) {
        var hi = 0x9E3779B9, lo = 0x85EBCA6B;
        for (final (sHi, sLo) in slots) {
          (hi, lo) = BitstreamStore.mixStripFingerprint(hi, lo, sHi, sLo);
        }
        return BitstreamStore.finalizeStripFingerprint(hi, lo, slots.length);
      }

      expect(
        foldStrip([storedFps[0], storedFps[1]]),
        isNot(foldStrip([storedFps[1], storedFps[0]])),
      );

      // RAM hits must match stored fingerprints.
      final dst = Uint8List(frameBytes);
      for (var i = 0; i < totalFrames; i++) {
        expect(
          store.tryReadFrame(
            entryKey: 'fp_clip',
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: false,
            frameIndex: i,
            dstBgra: dst,
          ),
          isTrue,
        );
        expect((store.lastFrameFpHi, store.lastFrameFpLo), storedFps[i]);
      }

      // Disk hits after clearing RAM must recompute identical 64-bit fingerprints.
      store.clearRam();
      for (var i = 0; i < totalFrames; i++) {
        expect(
          store.tryReadFrame(
            entryKey: 'fp_clip',
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: false,
            frameIndex: i,
            dstBgra: dst,
          ),
          isTrue,
        );
        expect((store.lastFrameFpHi, store.lastFrameFpLo), storedFps[i]);
      }

      // Disabling fingerprints suppresses computation cleanly.
      store.computeFingerprints = false;
      store.clearRam();
      expect(
        store.tryReadFrame(
          entryKey: 'fp_clip',
          width: width,
          height: height,
          totalFrames: totalFrames,
          poster: false,
          frameIndex: 0,
          dstBgra: dst,
        ),
        isTrue,
      );
      expect((store.lastFrameFpHi, store.lastFrameFpLo), (0, 0));
    },
  );

  test('native FLC1 encode preserves Dart payload and CRC', () {
    final rng = Random(609);
    final scratch = Lz4Scratch();
    final nativeDst = Uint8List(256 * 1024 + 9);
    for (final length in [
      ...List.generate(40, (i) => i + 1),
      270,
      525,
      4096,
      96 * 96 * 4,
      112 * 112 * 4,
      65535,
      65536,
      256 * 1024,
    ]) {
      for (final period in [1, 3, 4, 7, 257, length]) {
        final pattern = List.generate(period, (_) => rng.nextInt(256));
        final source = Uint8List(length + 3);
        final src = Uint8List.sublistView(source, 3);
        for (var i = 0; i < length; i++) {
          src[i] = pattern[i % period];
        }
        final dartDst = scratch.ensureOutputCapacity(length);
        final written = Lz4Codec.compressInto(
          src,
          length,
          dartDst,
          scratch.hashTable,
          abortAtLength: length,
        );
        final expectedLength = written < 0 ? length : written;
        final expected = expectedLength == length ? src : dartDst;
        nativeDst.fillRange(0, length + 9, 0xa5);
        final dst = Uint8List.sublistView(nativeDst, 5, 5 + length);
        final result = encodeCacheFrameNative(
          src,
          length,
          dst,
          scratch.hashTable,
          table,
        );
        expect(
          result?.length,
          expectedLength,
          reason: 'length=$length period=$period',
        );
        expect(result?.crc, BitstreamStore.crc31(expected, 0, expectedLength));
        if (expectedLength < length) {
          expect(
            dst.take(expectedLength),
            orderedEquals(expected.take(expectedLength)),
          );
        }
        expect(nativeDst.take(5), everyElement(0xa5));
        expect(nativeDst.skip(length + 5).take(4), everyElement(0xa5));
      }
    }
  });

  test('native encoder matches Dart on mixed data and reuses scratch safely', () {
    final rng = Random(6071);
    final scratch = Lz4Scratch();
    for (var iteration = 0; iteration < 180; iteration++) {
      final length = 1 + rng.nextInt(128 * 1024);
      final src = Uint8List(length);
      for (var i = 0; i < length; i++) {
        src[i] = i > 256 && rng.nextInt(5) != 0
            ? src[i - 1 - rng.nextInt(256)]
            : rng.nextInt(256);
      }
      // Repeat long stretches amid noise to exercise literal and match lengths.
      if (iteration.isEven && length > 2000) {
        for (var i = 1024; i < length; i++) {
          if (i % 4000 < 3000) src[i] = src[i - 1024];
        }
      }
      final dst = scratch.ensureOutputCapacity(length);
      final written = Lz4Codec.compressInto(
        src,
        length,
        dst,
        scratch.hashTable,
        abortAtLength: length,
      );
      final expectedLength = written < 0 ? length : written;
      final expected = Uint8List.fromList(
        (expectedLength == length ? src : dst).sublist(0, expectedLength),
      );
      final native = encodeCacheFrameNative(
        src,
        length,
        dst,
        scratch.hashTable,
        table,
      )!;
      expect(native.length, expectedLength, reason: 'iteration $iteration');
      expect(native.crc, BitstreamStore.crc31(expected, 0, expectedLength));
      if (native.length < length) {
        expect(dst.take(native.length), orderedEquals(expected));
        expect(Lz4Codec.decompress(dst.sublist(0, native.length), length), src);
      }
    }
  });

  test('native encode/decode supports 3x DPR (288x288) and 512x512 frames', () {
    final scratch = Lz4Scratch();
    for (final (w, h) in const [(288, 288), (512, 512)]) {
      final length = w * h * 4;
      final src = Uint8List(length);
      for (var i = 0; i < length; i++) {
        src[i] = (i & 255) ^ ((i >> 9) & 15);
      }
      final encodedBuf = Uint8List(length);
      final encoded = encodeCacheFrameNative(
        src,
        length,
        encodedBuf,
        scratch.hashTable,
        table,
      );
      expect(encoded, isNotNull, reason: '${w}x$h');
      final raw = encoded!.length == length;
      final payload = raw ? src : encodedBuf;
      final decoded = Uint8List(length);
      expect(
        decodeCacheFrameNative(
          payload,
          0,
          encoded.length,
          decoded,
          length,
          raw,
          encoded.crc,
          table,
        ),
        isTrue,
        reason: '${w}x$h decode',
      );
      expect(decoded, orderedEquals(src));
    }
  });

  test('native encode falls back above its leaf-call limit', () {
    final length = 1024 * 1024 + 4;
    final src = Uint8List(length)..fillRange(0, length, 0x37);
    final scratch = Lz4Scratch();
    expect(
      encodeCacheFrameNative(
        src,
        length,
        Uint8List(length),
        scratch.hashTable,
        table,
      ),
      isNull,
    );
    final stats = BitstreamReadStats();
    final store = BitstreamStore(
      maximumRamBytes: length,
      useNativeEncoder: true,
      readStats: stats,
    );
    addTearDown(store.dispose);
    store.storeFrame(
      entryKey: 'large',
      width: 1,
      height: length ~/ 4,
      totalFrames: 1,
      poster: false,
      frameIndex: 0,
      srcBgra: src,
      scratch: scratch,
    );
    final dst = Uint8List(length);
    expect(
      store.tryReadFrame(
        entryKey: 'large',
        width: 1,
        height: length ~/ 4,
        totalFrames: 1,
        poster: false,
        frameIndex: 0,
        dstBgra: dst,
      ),
      isTrue,
    );
    expect(dst, src);
    expect(stats.nativeEncodes, 0);
    expect(stats.dartEncodes, 1);
  });

  test('a frame stays readable after the preceding frame is evicted', () {
    const size = 96;
    const frameBytes = size * size * 4;
    final random = Random(53);
    final first = Uint8List.fromList(
      List.generate(frameBytes, (_) => random.nextInt(256)),
    );
    final next = Uint8List.fromList(first)..[0] ^= 0xff;
    final scratch = Lz4Scratch();
    final cache = BitstreamStore(maximumRamBytes: frameBytes + 16);
    addTearDown(cache.dispose);

    for (final (index, pixels) in [(0, first), (1, next)]) {
      cache.storeFrame(
        entryKey: 'animation',
        width: size,
        height: size,
        totalFrames: 8,
        poster: false,
        frameIndex: index,
        srcBgra: pixels,
        scratch: scratch,
      );
    }

    final output = Uint8List(frameBytes);
    bool read(int index) => cache.tryReadFrame(
      entryKey: 'animation',
      width: size,
      height: size,
      totalFrames: 8,
      poster: false,
      frameIndex: index,
      dstBgra: output,
    );

    expect(read(1), isTrue);
    expect(output, next);
    expect(read(0), isFalse);
    expect(cache.ramBytes, frameBytes);
  });

  test(
    'native FLC1 decode matches Dart for raw, LZ4, slices and overlap matches',
    () {
      final rng = Random(829);
      for (final length in [
        1,
        4,
        12,
        13,
        15,
        270,
        525,
        4096,
        96 * 96 * 4,
        112 * 112 * 4,
        65536,
      ]) {
        for (final period in [1, 3, 4, 7, 257, length]) {
          final pattern = List.generate(period, (_) => rng.nextInt(256));
          final expected = Uint8List.fromList([
            for (var i = 0; i < length; i++) pattern[i % period],
          ]);
          for (final raw in [false, true]) {
            final payload = raw ? expected : Lz4Codec.compress(expected);
            final source = Uint8List(payload.length + 13)
              ..setRange(7, 7 + payload.length, payload);
            final output = Uint8List(length + 10)
              ..fillRange(0, length + 10, 0xa5);
            final view = Uint8List.sublistView(output, 3, length + 3);
            expect(
              decodeCacheFrameNative(
                source,
                7,
                payload.length,
                view,
                length,
                raw,
                BitstreamStore.crc31(payload, 0, payload.length),
                table,
              ),
              isTrue,
              reason:
                  'native decoder must be available; length=$length period=$period',
            );
            expect(view, orderedEquals(expected));
            expect(output.take(3), everyElement(0xa5));
            expect(output.skip(length + 3), everyElement(0xa5));
          }
        }
      }
    },
  );

  test(
    'native decoder rejects corrupt CRC before writing and bounds malformed LZ4',
    () {
      final pixels = Uint8List(512)..fillRange(0, 512, 0x33);
      final valid = Lz4Codec.compress(pixels);
      final output = Uint8List(pixels.length)
        ..fillRange(0, pixels.length, 0xa5);
      expect(
        decode(valid, output, BitstreamStore.crc31(valid, 0, valid.length) ^ 1),
        isFalse,
      );
      expect(decode(valid, output, 0), isFalse);
      expect(output, everyElement(0xa5));
      expect(decode(valid, output, null), isTrue);
      expect(output, pixels);
      final rng = Random(1829);
      for (var i = 0; i < 2000; i++) {
        final data = i < valid.length
            ? Uint8List.sublistView(valid, 0, i)
            : Uint8List.fromList(
                List.generate(1 + rng.nextInt(80), (_) => rng.nextInt(256)),
              );
        final size = 1 + rng.nextInt(512);
        final guarded = Uint8List(size + 4)..fillRange(0, size + 4, 0xa5);
        final dst = Uint8List.sublistView(guarded, 2, size + 2);
        Uint8List? expected;
        try {
          expected = Lz4Codec.decompress(data, size);
        } on FormatException {
          // Compare rejection after computing a valid CRC for the malformed block.
        }
        for (final crc in [BitstreamStore.crc31(data, 0, data.length), null]) {
          expect(decode(data, dst, crc), expected != null);
          if (expected != null) expect(dst, orderedEquals(expected));
          expect(guarded.take(2), everyElement(0xa5));
          expect(guarded.skip(size + 2), everyElement(0xa5));
        }
      }
    },
  );

  test('file residency avoids repeat opens across a 25-asset working set', () {
    for (final limit in [16, 32]) {
      final directory = Directory.systemTemp.createTempSync('texture-cache-');
      final stats = BitstreamReadStats();
      final cache = BitstreamStore(
        diskCacheDirectory: directory.path,
        maximumRamBytes: 0,
        maximumOpenFiles: limit,
        useNativeDecoder: true,
        readStats: stats,
      );
      try {
        final scratch = Lz4Scratch();
        final source = Uint8List(16 * 16 * 4);
        for (var i = 0; i < 25; i++) {
          source.fillRange(0, source.length, i + 1);
          cache.storeFrame(
            entryKey: 'asset$i',
            width: 16,
            height: 16,
            totalFrames: 1,
            poster: false,
            frameIndex: 0,
            srcBgra: source,
            scratch: scratch,
          );
        }
        cache.closeOpenFiles();
        final target = Uint8List(source.length);
        for (var pass = 0; pass < 2; pass++) {
          final before = stats.fileOpens;
          for (var i = 0; i < 25; i++) {
            expect(
              cache.tryReadFrame(
                entryKey: 'asset$i',
                width: 16,
                height: 16,
                totalFrames: 1,
                poster: false,
                frameIndex: 0,
                dstBgra: target,
              ),
              isTrue,
            );
            expect(target, everyElement(i + 1));
          }
          expect(stats.fileOpens - before, pass == 0 || limit == 16 ? 25 : 0);
        }
        expect(stats.ramHits, 0);
        expect(stats.diskHits, 50);
        expect(stats.nativeDecodes, 50);
        expect(stats.dartDecodes, 0);
      } finally {
        cache.dispose();
        directory.deleteSync(recursive: true);
      }
    }
  });

  test(
    'native SIMD findNonZeroBboxU32, copyCroppedU32 and pixelsEqualU32 match Dart',
    () {
      for (final (w, h) in const [
        (1, 1),
        (3, 5),
        (17, 13),
        (32, 24),
        (65, 33),
        (128, 96),
      ]) {
        final count = w * h;
        const baseOff = 7;
        final buf = Uint32List(baseOff + count + 5);

        // 1. Completely transparent buffer.
        expect(findNonZeroBboxU32(buf, w, h, baseOff).isEmpty, isTrue);
        expect(stub.findNonZeroBboxU32(buf, w, h, baseOff).isEmpty, isTrue);

        // 2. Single pixel at each corner and center.
        for (final (px, py) in [
          (0, 0),
          (w - 1, 0),
          (0, h - 1),
          (w - 1, h - 1),
          (w ~/ 2, h ~/ 2),
        ]) {
          buf.fillRange(0, buf.length, 0);
          // Dirty outside the slice to ensure pixelOffset bounds are respected.
          buf[0] = 0xFFFFFFFF;
          buf[buf.length - 1] = 0xFFFFFFFF;
          buf[baseOff + py * w + px] = 0xFF112233;
          final nativeBbox = findNonZeroBboxU32(buf, w, h, baseOff);
          final dartBbox = stub.findNonZeroBboxU32(buf, w, h, baseOff);
          expect(nativeBbox, (
            isEmpty: false,
            minX: px,
            minY: py,
            maxX: px,
            maxY: py,
          ));
          expect(nativeBbox, dartBbox);
        }

        // 3. Random sparse pixels + copyCroppedU32 + pixelsEqualU32 parity.
        final rng = Random(w * 997 + h);
        buf.fillRange(0, buf.length, 0);
        for (var k = 0; k < 20; k++) {
          final rx = rng.nextInt(w);
          final ry = rng.nextInt(h);
          buf[baseOff + ry * w + rx] = 0xFF000000 | rng.nextInt(0xFFFFFF);
        }
        final nativeBbox = findNonZeroBboxU32(buf, w, h, baseOff);
        final dartBbox = stub.findNonZeroBboxU32(buf, w, h, baseOff);
        expect(nativeBbox, dartBbox);
        if (!nativeBbox.isEmpty) {
          final cw = nativeBbox.maxX - nativeBbox.minX + 1;
          final ch = nativeBbox.maxY - nativeBbox.minY + 1;
          final dstNative = Uint32List(cw * ch + 6)
            ..fillRange(0, cw * ch + 6, 0xA5A5A5A5);
          final dstDart = Uint32List(cw * ch + 6)
            ..fillRange(0, cw * ch + 6, 0xA5A5A5A5);
          copyCroppedU32(
            buf,
            baseOff,
            w,
            dstNative,
            3,
            cw,
            nativeBbox.minX,
            nativeBbox.minY,
            cw,
            ch,
          );
          stub.copyCroppedU32(
            buf,
            baseOff,
            w,
            dstDart,
            3,
            cw,
            nativeBbox.minX,
            nativeBbox.minY,
            cw,
            ch,
          );
          expect(dstNative, orderedEquals(dstDart));
          expect(pixelsEqualU32(dstNative, 3, dstDart, 3, cw * ch), isTrue);
          dstDart[3 + (cw * ch) ~/ 2] ^= 1;
          expect(pixelsEqualU32(dstNative, 3, dstDart, 3, cw * ch), isFalse);
        }
      }
    },
  );
}
