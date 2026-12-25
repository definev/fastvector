import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fastlottie_core/src/cache/bitstream_cache.dart';
import 'package:fastlottie_core/src/cache/cache_codec_io.dart';
import 'package:fastlottie_core/src/cache/flq.dart';
import 'package:fastlottie_core/src/cache/lz4.dart';
import 'package:fastlottie_core/src/cache/rle32.dart';
import 'package:test/test.dart';

void main() {
  test(
    'C SIMD FLR32 encode/decode/fingerprint matches Dart Rle32Codec bit-for-bit',
    () {
      final rng = Random(2026);
      for (final (fullW, fullH) in const [
        (1, 1),
        (3, 5),
        (17, 13),
        (53, 45),
        (128, 96),
        (288, 288),
        (512, 512),
      ]) {
        final fullPx = fullW * fullH;
        const srcBase = 5;
        final src = Uint32List(srcBase + fullPx + 5);

        for (final mode in const ['zero_and_solid', 'mixed_runs', 'noise']) {
          src.fillRange(0, src.length, 0);
          final cropX = fullW > 4 ? 2 : 0;
          final cropY = fullH > 4 ? 1 : 0;
          final cropW = fullW > 4 ? fullW - 3 : fullW;
          final cropH = fullH > 4 ? fullH - 2 : fullH;
          final cropPx = cropW * cropH;

          for (var y = 0; y < cropH; y++) {
            final row = srcBase + (cropY + y) * fullW + cropX;
            for (var x = 0; x < cropW; x++) {
              if (mode == 'zero_and_solid') {
                src[row + x] = (x + y) % 11 < 6
                    ? 0
                    : (y.isEven ? 0xFF112233 : 0xCC445566);
              } else if (mode == 'mixed_runs') {
                if (x < cropW ~/ 3) {
                  src[row + x] = 0;
                } else if (x < (cropW * 2) ~/ 3) {
                  src[row + x] = 0xFFAA00BB;
                } else {
                  src[row + x] = 0xFF000000 | rng.nextInt(0xFFFFFF);
                }
              } else {
                // High-entropy noise exercises incompressible raw fallback.
                src[row + x] = 0xFF000000 | rng.nextInt(0xFFFFFF);
              }
            }
          }

          final nativeDst = Uint32List(cropPx);
          final dartDst = Uint32List(cropPx);

          final nativeEnc = encodeRle32CroppedNative(
            src,
            srcBase,
            fullW,
            fullW,
            fullH,
            cropX,
            cropY,
            cropW,
            cropH,
            nativeDst,
            cropPx,
            computeFp: true,
          );
          expect(nativeEnc, isNotNull, reason: '${fullW}x$fullH $mode');
          final dartEnc = Rle32Codec.encodeCropped(
            src,
            srcBase,
            fullW,
            fullW,
            fullH,
            cropX,
            cropY,
            cropW,
            cropH,
            dartDst,
            cropPx,
            computeFp: true,
          );
          expect(nativeEnc!.writtenWords, dartEnc.writtenWords);
          expect(
            (nativeEnc.fpHi, nativeEnc.fpLo),
            (dartEnc.fpHi, dartEnc.fpLo),
          );

          // Standalone fingerprint must match fused encode fingerprint identically.
          final standaloneNativeFp = fingerprintCroppedU32Native(
            src,
            srcBase,
            fullW,
            fullW,
            fullH,
            cropX,
            cropY,
            cropW,
            cropH,
          );
          final standaloneDartFp = Rle32Codec.fingerprintCropped(
            src,
            srcBase,
            fullW,
            fullW,
            fullH,
            cropX,
            cropY,
            cropW,
            cropH,
          );
          expect(standaloneNativeFp, (dartEnc.fpHi, dartEnc.fpLo));
          expect(standaloneDartFp, (dartEnc.fpHi, dartEnc.fpLo));

          if (dartEnc.writtenWords > 0) {
            expect(
              nativeDst.sublist(0, nativeEnc.writtenWords),
              orderedEquals(dartDst.sublist(0, dartEnc.writtenWords)),
            );

            // 1. Contiguous decode parity.
            final outNative = Uint32List(cropPx + 6)
              ..fillRange(0, cropPx + 6, 0xA5A5A5A5);
            final outDart = Uint32List(cropPx + 6)
              ..fillRange(0, cropPx + 6, 0xA5A5A5A5);
            expect(
              decodeRle32StridedNative(
                nativeDst,
                nativeEnc.writtenWords,
                outNative,
                3,
                cropW,
                0,
                0,
                cropW,
                cropH,
              ),
              isTrue,
            );
            expect(
              Rle32Codec.decodeStrided(
                dartDst,
                dartEnc.writtenWords,
                outDart,
                3,
                cropW,
                0,
                0,
                cropW,
                cropH,
              ),
              isTrue,
            );
            expect(outNative, orderedEquals(outDart));
            expect(outNative.take(3), everyElement(0xA5A5A5A5));
            expect(outNative.skip(cropPx + 3), everyElement(0xA5A5A5A5));
            for (var y = 0; y < cropH; y++) {
              for (var x = 0; x < cropW; x++) {
                expect(
                  outNative[3 + y * cropW + x],
                  src[srcBase + (cropY + y) * fullW + cropX + x],
                );
              }
            }

            // 2. Strided sub-rect decode into larger union buffer with sentinel margins.
            final stride = cropW + 7;
            final unionH = cropH + 5;
            const dstX = 3;
            const dstY = 2;
            const dstBase = 4;
            const sentinel = 0xDEADBEEF;
            final stridedNative = Uint32List(dstBase + stride * unionH + 4)
              ..fillRange(0, dstBase + stride * unionH + 4, sentinel);
            final stridedDart = Uint32List(dstBase + stride * unionH + 4)
              ..fillRange(0, dstBase + stride * unionH + 4, sentinel);
            expect(
              decodeRle32StridedNative(
                nativeDst,
                nativeEnc.writtenWords,
                stridedNative,
                dstBase,
                stride,
                dstX,
                dstY,
                cropW,
                cropH,
              ),
              isTrue,
            );
            expect(
              Rle32Codec.decodeStrided(
                dartDst,
                dartEnc.writtenWords,
                stridedDart,
                dstBase,
                stride,
                dstX,
                dstY,
                cropW,
                cropH,
              ),
              isTrue,
            );
            expect(stridedNative, orderedEquals(stridedDart));
            for (var y = 0; y < unionH; y++) {
              for (var x = 0; x < stride; x++) {
                final actual = stridedNative[dstBase + y * stride + x];
                if (x >= dstX &&
                    x < dstX + cropW &&
                    y >= dstY &&
                    y < dstY + cropH) {
                  expect(
                    actual,
                    src[srcBase +
                        (cropY + y - dstY) * fullW +
                        cropX +
                        x -
                        dstX],
                  );
                } else {
                  expect(actual, sentinel);
                }
              }
            }
          }
        }
      }
    },
  );

  test(
    'FLR32 native and Dart decoders reject malformed/truncated streams safely',
    () {
      const w = 16, h = 12;
      const total = w * h;
      final malformed = <Uint32List>[
        Uint32List.fromList([0]), // zero count
        Uint32List.fromList([0xC0000001]), // invalid op 3
        Uint32List.fromList([total + 1]), // overflow zero run
        Uint32List.fromList([Rle32Codec.tagRepeat | 4]), // missing pixel word
        Uint32List.fromList([
          Rle32Codec.tagLiteral | 5,
          1,
          2,
        ]), // truncated literals
        Uint32List.fromList([total - 1]), // under-produced stream
        Uint32List.fromList([total, 1]), // trailing word
      ];
      for (final stream in malformed) {
        final guardedNative = Uint32List(total + 8)
          ..fillRange(0, total + 8, 0x5A5A5A5A);
        final guardedDart = Uint32List(total + 8)
          ..fillRange(0, total + 8, 0x5A5A5A5A);
        expect(
          decodeRle32StridedNative(
            stream,
            stream.length,
            guardedNative,
            4,
            w,
            0,
            0,
            w,
            h,
          ),
          isFalse,
        );
        expect(
          Rle32Codec.decodeStrided(
            stream,
            stream.length,
            guardedDart,
            4,
            w,
            0,
            0,
            w,
            h,
          ),
          isFalse,
        );
        expect(guardedNative.take(4), everyElement(0x5A5A5A5A));
        expect(guardedNative.skip(total + 4), everyElement(0x5A5A5A5A));
        expect(guardedDart.take(4), everyElement(0x5A5A5A5A));
        expect(guardedDart.skip(total + 4), everyElement(0x5A5A5A5A));
      }
    },
  );

  test(
    'BitstreamStore Cropped FLR32 RAM matches .flcache v3 disk hits and preserves canonical fingerprints',
    () {
      const w = 64, h = 64, totalFrames = 3;
      final frames = List<Uint32List>.generate(totalFrames, (i) {
        final buf = Uint32List(w * h);
        if (i == 0) {
          // Frame 0: completely empty (0 bytes in L1 RAM).
          return buf;
        }
        // Frame 1 & 2: small solid+edge rectangle centered in 64x64.
        for (var y = 18; y < 44; y++) {
          for (var x = 20; x < 48; x++) {
            buf[y * w + x] = x == 20 ? (0x80102030 + i) : (0xFF336699 + i * 16);
          }
        }
        return buf;
      });

      final dir = Directory.systemTemp.createTempSync('fastlottie_flr32_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final store = BitstreamStore(
        diskCacheDirectory: dir.path,
        maximumRamBytes: 1024 * 1024,
      );
      addTearDown(store.dispose);
      final scratch = Lz4Scratch();

      final fps = <(int, int)>[];
      for (var i = 0; i < totalFrames; i++) {
        final res = store.storeFrameU32(
          entryKey: 'flr32_clip',
          width: w,
          height: h,
          totalFrames: totalFrames,
          poster: false,
          frameIndex: i,
          srcPixels: frames[i],
          scratch: scratch,
        );
        fps.add((res.fpHi, res.fpLo));
        if (i == 0) {
          expect(res.compressedBytes, 0);
        } else {
          expect(res.compressedBytes, lessThan(28 * 26 * 4));
        }
      }

      // 1. RAM peek & strided decode match source pixels.
      final out = Uint32List(w * h);
      for (var i = 0; i < totalFrames; i++) {
        final ref = store.peekRamFrame('flr32_clip', i);
        expect(ref, isNotNull);
        expect((ref!.fpHi, ref.fpLo), fps[i]);
        out.fillRange(0, out.length, 0xCAFEBABE);
        expect(
          store.tryReadFrameU32(
            entryKey: 'flr32_clip',
            width: w,
            height: h,
            totalFrames: totalFrames,
            poster: false,
            frameIndex: i,
            dstPixels: out,
          ),
          isTrue,
        );
        expect(out, orderedEquals(frames[i]));
        expect((store.lastFrameFpHi, store.lastFrameFpLo), fps[i]);
      }

      // 2. Clear RAM -> disk .flcache v3 hit promotes back to Cropped FLR32 with
      //    identical canonical 64-bit fingerprints and pixels!
      store.clearRam();
      expect(store.ramBytes, 0);
      for (var i = 0; i < totalFrames; i++) {
        out.fillRange(0, out.length, 0x12345678);
        expect(
          store.tryReadFrameU32(
            entryKey: 'flr32_clip',
            width: w,
            height: h,
            totalFrames: totalFrames,
            poster: false,
            frameIndex: i,
            dstPixels: out,
          ),
          isTrue,
        );
        expect(out, orderedEquals(frames[i]));
        expect((store.lastFrameFpHi, store.lastFrameFpLo), fps[i]);
        expect(store.peekRamFrame('flr32_clip', i), isNotNull);
      }
    },
  );

  test(
    'FLR32 decodeStridedToBytes matches decodeStrided with and without skipZeroRuns',
    () {
      const fullW = 64, fullH = 48;
      const cropX = 7, cropY = 5, cropW = 41, cropH = 29;
      final src = Uint32List(fullW * fullH);
      for (var y = cropY; y < cropY + cropH; y++) {
        for (var x = cropX; x < cropX + cropW; x++) {
          final dx = x - cropX;
          final dy = y - cropY;
          if ((dy % 5) == 0 && dx > 4 && dx < cropW - 4) {
            src[y * fullW + x] = 0; // long zero run spanning edges
          } else if (dx >= 10 && dx < 32) {
            src[y * fullW + x] = 0xFF112233 + dy * 7; // long repeat run (>8 px)
          } else {
            src[y * fullW + x] = 0x80000000 | ((x * 37) << 16) | (y * 13);
          }
        }
      }
      final encoded = Uint32List(cropW * cropH);
      final res = Rle32Codec.encodeCropped(
        src,
        0,
        fullW,
        fullW,
        fullH,
        cropX,
        cropY,
        cropW,
        cropH,
        encoded,
        encoded.length,
        computeFp: false,
      );
      expect(res.writtenWords, greaterThan(0));

      // Strided sub-rect with preZeroTotal + skipZeroRuns.
      final dstBytes = Uint8List(fullW * fullH * 4)
        ..fillRange(0, fullW * fullH * 4, 0xCC);
      expect(
        Rle32Codec.decodeStridedToBytes(
          encoded,
          res.writtenWords,
          dstBytes,
          0,
          fullW,
          cropX,
          cropY,
          cropW,
          cropH,
          totalDstBytes: dstBytes.length,
          preZeroTotal: true,
          skipZeroRuns: true,
        ),
        isTrue,
      );
      expect(dstBytes, orderedEquals(Uint8List.sublistView(src)));

      // Contiguous sub-rect without skipZeroRuns.
      final dstContig = Uint8List(cropW * cropH * 4)
        ..fillRange(0, cropW * cropH * 4, 0xAA);
      expect(
        Rle32Codec.decodeStridedToBytes(
          encoded,
          res.writtenWords,
          dstContig,
          0,
          cropW,
          0,
          0,
          cropW,
          cropH,
        ),
        isTrue,
      );
      final expectedContig = Uint32List(cropW * cropH);
      expect(
        Rle32Codec.decodeStrided(
          encoded,
          res.writtenWords,
          expectedContig,
          0,
          cropW,
          0,
          0,
          cropW,
          cropH,
        ),
        isTrue,
      );
      expect(dstContig, orderedEquals(Uint8List.sublistView(expectedContig)));
    },
  );

  test(
    'C SIMD FLQ encode/decode/fingerprint matches Dart FlqCodec bit-for-bit',
    () {
      final rng = Random(777);
      for (final (fullW, fullH) in const [
        (1, 1),
        (3, 5),
        (17, 13),
        (64, 48),
        (128, 128),
        (288, 288),
      ]) {
        final fullPx = fullW * fullH;
        const srcBase = 3;
        final src = Uint32List(srcBase + fullPx + 3);
        final cropX = fullW > 4 ? 2 : 0;
        final cropY = fullH > 4 ? 1 : 0;
        final cropW = fullW > 6 ? fullW - 4 : fullW;
        final cropH = fullH > 6 ? fullH - 3 : fullH;
        final cropBytes = cropW * cropH * 4;

        for (final mode in const [
          'gradient_and_prevrow',
          'runs_and_edges',
          'noise',
        ]) {
          src.fillRange(0, src.length, 0);
          for (var y = 0; y < cropH; y++) {
            final rowOff = srcBase + (cropY + y) * fullW + cropX;
            for (var x = 0; x < cropW; x++) {
              if (mode == 'gradient_and_prevrow') {
                if (y > 2 &&
                    y < cropH - 2 &&
                    x > 2 &&
                    x < cropW - 2 &&
                    (y & 1) == 1) {
                  src[rowOff + x] =
                      src[rowOff - fullW + x]; // vertical prev-row match
                } else if (x < cropW ~/ 4) {
                  src[rowOff + x] = 0; // transparent run
                } else {
                  final r = (x * 2 + y) & 0xFF;
                  final g = (y * 3 + x) & 0xFF;
                  final b = (x + y * 2) & 0xFF;
                  src[rowOff + x] = 0xFF000000 | (r << 16) | (g << 8) | b;
                }
              } else if (mode == 'runs_and_edges') {
                if (x == 0 || x == cropW - 1) {
                  src[rowOff + x] = 0x80204060 + (y & 7);
                } else if (x < cropW ~/ 2) {
                  src[rowOff + x] = 0xFF336699;
                } else {
                  src[rowOff + x] = 0;
                }
              } else {
                src[rowOff + x] = rng.nextInt(0x100000000);
              }
            }
          }

          final nativeDst = Uint8List(cropBytes);
          final dartDst = Uint8List(cropBytes);
          final nativeRes = encodeFlqCroppedNative(
            src,
            srcBase,
            fullW,
            fullW,
            fullH,
            cropX,
            cropY,
            cropW,
            cropH,
            nativeDst,
            cropBytes,
            computeFp: true,
          )!;
          final dartRes = FlqCodec.encodeCropped(
            src,
            srcBase,
            fullW,
            fullW,
            fullH,
            cropX,
            cropY,
            cropW,
            cropH,
            dartDst,
            cropBytes,
            computeFp: true,
          );
          expect(nativeRes.writtenBytes, dartRes.writtenBytes);
          expect(nativeRes.fpHi, dartRes.fpHi);
          expect(nativeRes.fpLo, dartRes.fpLo);

          if (nativeRes.writtenBytes > 0) {
            expect(
              nativeDst.sublist(0, nativeRes.writtenBytes),
              orderedEquals(dartDst.sublist(0, dartRes.writtenBytes)),
            );
            final outStride = cropW + 9;
            final outH = cropH + 7;
            const outBase = 5;
            const dstX = 4;
            const dstY = 3;
            final outNative = Uint32List(outBase + outStride * outH + 5);
            final outDart = Uint32List(outBase + outStride * outH + 5);
            expect(
              decodeFlqStridedNative(
                nativeDst,
                nativeRes.writtenBytes,
                outNative,
                outBase,
                outStride,
                dstX,
                dstY,
                cropW,
                cropH,
                skipZeroRuns: true,
              ),
              isTrue,
            );
            expect(
              FlqCodec.decodeStrided(
                dartDst,
                dartRes.writtenBytes,
                outDart,
                outBase,
                outStride,
                dstX,
                dstY,
                cropW,
                cropH,
                skipZeroRuns: true,
              ),
              isTrue,
            );
            expect(outNative, orderedEquals(outDart));
            for (var y = 0; y < cropH; y++) {
              for (var x = 0; x < cropW; x++) {
                final expected = src[srcBase + (cropY + y) * fullW + cropX + x];
                expect(
                  outNative[outBase + (dstY + y) * outStride + dstX + x],
                  expected,
                );
              }
            }
          }
        }
      }
    },
  );

  test(
    'FLQ native and Dart decoders reject malformed/truncated streams safely',
    () {
      const w = 16, h = 12;
      const total = w * h;
      final malformed = <Uint8List>[
        Uint8List.fromList([0xE0]), // PREV_ROW on row 0 (produced < cropW)
        Uint8List.fromList([0xFE, 1, 2]), // truncated RGB
        Uint8List.fromList([0xFF, 1, 2, 3]), // truncated RGBA
        Uint8List.fromList([0x80]), // truncated LUMA
        Uint8List.fromList([0xDE]), // truncated RUN u8
        Uint8List.fromList([0xDF, 1]), // truncated RUN u16
        Uint8List.fromList([0xDF, 0xFF, 0x00]), // run overflow > total
        Uint8List.fromList([0xFC]), // truncated ZERO u8
        Uint8List.fromList([0xF0]), // under-produced stream (1 px < total)
      ];
      for (final stream in malformed) {
        final guardedNative = Uint32List(total + 8)
          ..fillRange(0, total + 8, 0x5A5A5A5A);
        final guardedDart = Uint32List(total + 8)
          ..fillRange(0, total + 8, 0x5A5A5A5A);
        expect(
          decodeFlqStridedNative(
            stream,
            stream.length,
            guardedNative,
            4,
            w,
            0,
            0,
            w,
            h,
          ),
          isFalse,
        );
        expect(
          FlqCodec.decodeStrided(
            stream,
            stream.length,
            guardedDart,
            4,
            w,
            0,
            0,
            w,
            h,
          ),
          isFalse,
        );
        expect(guardedNative.take(4), everyElement(0x5A5A5A5A));
        expect(guardedNative.skip(total + 4), everyElement(0x5A5A5A5A));
        expect(guardedDart.take(4), everyElement(0x5A5A5A5A));
        expect(guardedDart.skip(total + 4), everyElement(0x5A5A5A5A));
      }
    },
  );
}
