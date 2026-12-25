import 'dart:convert';
import 'dart:typed_data';

import 'package:fastlottie_core/src/cache/bitstream_cache.dart';
import 'package:fastlottie_core/src/cache/lz4.dart';
import 'package:fastlottie_core/src/renderer/raster_core.dart';
import 'package:fastlottie_core/src/scene/options.dart';
import 'package:fastvector/src/platform/simd_stub.dart'
    if (dart.library.ffi) 'package:fastvector/src/platform/simd_io.dart'
    if (dart.library.js_interop) 'package:fastvector/src/platform/simd_wasm.dart'
    show NativePixelBuffer;
import 'package:test/test.dart';

import '../../../test/fixture_support.dart' show repositoryFile;

int _fnv32(Uint32List data) {
  var h = 0x811C9DC5;
  for (var i = 0; i < data.length; i++) {
    h = ((h ^ data[i]) * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

void main() {
  group('PR #6 Web/Wasm correctness & parity', () {
    test(
      'In-place MergePaths edge sorting is deterministic across 40+ overlapping rects',
      () {
        // Builds a stroked MergePaths (Union) with 24 overlapping rects (96 edges),
        // exercising introsort recursion + insertion sort + tie-breaking on equal ax.
        final shapes = <Map<String, dynamic>>[];
        for (var i = 0; i < 24; i++) {
          final col = i % 4;
          final row = i ~/ 4;
          shapes.add({
            'ty': 'rc',
            'p': {
              'a': 0,
              'k': [40.0 + col * 18.0, 30.0 + row * 16.0],
            },
            's': {
              'a': 0,
              'k': [30.0, 26.0],
            },
            'r': {'a': 0, 'k': 0},
          });
        }
        shapes.add({'ty': 'mm', 'mm': 2}); // Union
        shapes.add({
          'ty': 'st',
          'c': {
            'a': 0,
            'k': [0.1, 0.7, 0.9, 1.0],
          },
          'o': {'a': 0, 'k': 100},
          'w': {'a': 0, 'k': 3},
        });
        final doc = <String, dynamic>{
          'v': '5.7.0',
          'fr': 30,
          'ip': 0,
          'op': 10,
          'w': 160,
          'h': 160,
          'layers': <Map<String, dynamic>>[
            <String, dynamic>{
              'ty': 4,
              'ind': 1,
              'ip': 0,
              'op': 10,
              'st': 0,
              'ks': <String, dynamic>{},
              'shapes': <Map<String, dynamic>>[
                <String, dynamic>{'ty': 'gr', 'it': shapes},
              ],
            },
          ],
        };
        final scene = RasterScene.compile(doc, const FastLottieOptions());
        final ws = RasterWorkspace(initialHeight: 160, preferNative: false);
        final bufA = NativePixelBuffer(160 * 160);
        final bufB = NativePixelBuffer(160 * 160);
        renderSceneSoftware(scene, 0, bufA, 160, 160, ws);
        renderSceneSoftware(scene, 0, bufB, 160, 160, ws);
        expect(bufA.typedList.any((px) => px != 0), isTrue);
        expect(bufA.typedList, orderedEquals(bufB.typedList));
        bufA.dispose();
        bufB.dispose();
        ws.dispose();
      },
    );

    test(
      'Lz4Codec roundtrip, boundary lengths, abort cutoff, and shrinkWasmScratch',
      () {
        final scratch = Lz4Scratch();
        final lengths = <int>[
          0,
          1,
          4,
          5,
          11,
          12,
          13,
          15,
          16,
          17,
          31,
          32,
          33,
          64,
          128,
          4096,
          65536,
        ];
        for (final len in lengths) {
          final input = Uint8List(len);
          for (var i = 0; i < len; i++) {
            // Mix repeating 4-byte pixels, 1-byte runs, and varying bytes.
            if (i < len ~/ 3) {
              input[i] = (i & 3) == 3 ? 0xFF : (i & 3) * 40;
            } else if (i < (len * 2) ~/ 3) {
              input[i] = 0x5A;
            } else {
              input[i] = (i * 31 + 17) & 0xFF;
            }
          }
          final comp = Lz4Codec.compress(input, scratch: scratch);
          final dec = Lz4Codec.decompress(comp, len);
          expect(dec, orderedEquals(input), reason: 'len=$len');
        }

        // Abort cutoff returns -1 when incompressible exceeds limit.
        final noisy = Uint8List(512);
        var x = 0x12345678;
        for (var i = 0; i < noisy.length; i++) {
          x = (x * 1664525 + 1013904223) & 0xFFFFFFFF;
          noisy[i] = (x >>> 16) & 0xFF;
        }
        final out = Uint8List(Lz4Codec.maxCompressedLength(noisy.length));
        final aborted = Lz4Codec.compressInto(
          noisy,
          noisy.length,
          out,
          scratch.hashTable,
          abortAtLength: 64,
        );
        expect(aborted, -1);

        scratch.shrinkScratch();
        Lz4Codec.shrinkWasmScratch();
      },
    );

    test(
      'Fork warm, Track unroll4, and BitstreamStore keep exact pixel parity',
      () {
        for (final name in const [
          'icon.json',
          'features.json',
          'many_shapes.json',
          'morph.json',
        ]) {
          final bytes = repositoryFile('test/fixtures/$name').readAsBytesSync();
          final simdScene = RasterScene.compileBytes(
            bytes,
            const FastLottieOptions(useSimd: true),
          );
          final scalarScene = RasterScene.compileBytes(
            bytes,
            const FastLottieOptions(useSimd: false),
          );
          final restored = simdScene.fork(warm: true);

          const w = 128, h = 128;
          final ws1 = RasterWorkspace(initialHeight: h, preferNative: false);
          final ws2 = RasterWorkspace(initialHeight: h, preferNative: false);
          final px1 = NativePixelBuffer(w * h);
          final px2 = NativePixelBuffer(w * h);
          final midFrame = (simdScene.start + simdScene.end) * 0.5;
          renderSceneSoftware(restored, midFrame, px1, w, h, ws1);
          renderSceneSoftware(scalarScene, midFrame, px2, w, h, ws2);
          expect(
            _fnv32(px1.typedList),
            _fnv32(px2.typedList),
            reason: '$name snapshot vs scalar parity',
          );

          // Exercise BitstreamStore roundtrip.
          final store = BitstreamStore(maximumRamBytes: 4 * 1024 * 1024);
          final lz4 = Lz4Scratch();
          final rawBytes = Uint8List.fromList(
            Uint8List.sublistView(px1.typedList),
          );
          for (var f = 0; f < 4; f++) {
            store.storeFrame(
              entryKey: name,
              width: w,
              height: h,
              totalFrames: 4,
              poster: false,
              frameIndex: f,
              srcBgra: rawBytes,
              scratch: lz4,
            );
          }
          final decoded = Uint8List(w * h * 4);
          expect(
            store.tryReadFrame(
              entryKey: name,
              width: w,
              height: h,
              totalFrames: 4,
              poster: false,
              frameIndex: 2,
              dstBgra: decoded,
            ),
            isTrue,
          );
          expect(
            decoded,
            orderedEquals(rawBytes),
            reason: '$name bitstream cache',
          );
          store.shrinkScratch();
          store.dispose();
          px1.dispose();
          px2.dispose();
          ws1.dispose();
          ws2.dispose();
        }
      },
    );

    test('contentKey is deterministic for compiled JSON', () {
      final raw = utf8.encode(
        repositoryFile('test/fixtures/morph.json').readAsStringSync(),
      );
      final a = RasterScene.compileBytes(
        Uint8List.fromList(raw),
        const FastLottieOptions(),
      );
      final b = RasterScene.compileBytes(
        Uint8List.fromList(raw),
        const FastLottieOptions(),
      );
      expect(a.contentKey, b.contentKey);
      expect(a.contentKey.isNotEmpty, isTrue);
    });
  });
}
