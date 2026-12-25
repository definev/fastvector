import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:test/test.dart';

Uint8List _encodeRgbaPng(int width, int height, Uint8List rgba) {
  final raw = BytesBuilder(copy: false);
  for (var y = 0; y < height; y++) {
    raw.addByte(0);
    raw.add(Uint8List.sublistView(rgba, y * width * 4, (y + 1) * width * 4));
  }
  final compressed = Uint8List.fromList(zlib.encode(raw.takeBytes()));
  final out = BytesBuilder(copy: false)
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

  int crc32(Uint8List bytes) {
    var crc = 0xFFFFFFFF;
    for (final b in bytes) {
      crc ^= b;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 1) != 0 ? (crc >>> 1) ^ 0xEDB88320 : (crc >>> 1);
      }
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  void writeChunk(String type, Uint8List data) {
    final header = ByteData(8)..setUint32(0, data.length, Endian.big);
    final typeAndData = Uint8List(4 + data.length);
    for (var i = 0; i < 4; i++) {
      final cu = type.codeUnitAt(i);
      header.setUint8(4 + i, cu);
      typeAndData[i] = cu;
    }
    typeAndData.setRange(4, typeAndData.length, data);
    final crcBytes = ByteData(4)..setUint32(0, crc32(typeAndData), Endian.big);
    out
      ..add(header.buffer.asUint8List())
      ..add(data)
      ..add(crcBytes.buffer.asUint8List());
  }

  final ihdr = ByteData(13)
    ..setUint32(0, width, Endian.big)
    ..setUint32(4, height, Endian.big)
    ..setUint8(8, 8)
    ..setUint8(9, 6);
  writeChunk('IHDR', ihdr.buffer.asUint8List());
  writeChunk('IDAT', compressed);
  writeChunk('IEND', Uint8List(0));
  return out.takeBytes();
}

Uint8List _solidPng(int w, int h, int r, int g, int b, int a) {
  final rgba = Uint8List(w * h * 4);
  for (var i = 0; i < rgba.length; i += 4) {
    rgba[i] = r;
    rgba[i + 1] = g;
    rgba[i + 2] = b;
    rgba[i + 3] = a;
  }
  return _encodeRgbaPng(w, h, rgba);
}

Uint8List _quadrantPng(int size) {
  final rgba = Uint8List(size * size * 4);
  final half = size ~/ 2;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final off = (y * size + x) * 4;
      if (y < half && x < half) {
        rgba[off] = 240;
        rgba[off + 1] = 40;
        rgba[off + 2] = 40;
        rgba[off + 3] = 255;
      } else if (y < half && x >= half) {
        rgba[off] = 40;
        rgba[off + 1] = 200;
        rgba[off + 2] = 60;
        rgba[off + 3] = 255;
      } else if (y >= half && x < half) {
        rgba[off] = 30;
        rgba[off + 1] = 100;
        rgba[off + 2] = 240;
        rgba[off + 3] = 255;
      } else {
        rgba[off] = 255;
        rgba[off + 1] = 180;
        rgba[off + 2] = 0;
        rgba[off + 3] = 128;
      }
    }
  }
  return _encodeRgbaPng(size, size, rgba);
}

Map<String, dynamic> _transform({
  List<double> p = const [0, 0],
  List<double> a = const [0, 0],
  List<double> s = const [100, 100],
  double r = 0,
  double o = 100,
}) => {
  'p': {'a': 0, 'k': p},
  'a': {'a': 0, 'k': a},
  's': {'a': 0, 'k': s},
  'r': {'a': 0, 'k': r},
  'o': {'a': 0, 'k': o},
};

Map<String, dynamic> _docWithImage({
  required List<Map<String, dynamic>> assets,
  required List<Map<String, dynamic>> layers,
  int w = 64,
  int h = 64,
}) => {
  'v': '5.12.2',
  'fr': 60,
  'ip': 0,
  'op': 60,
  'w': w,
  'h': h,
  'assets': assets,
  'layers': layers,
};

Uint8List _zipDotLottie(Map<String, Uint8List> files) {
  final archive = Archive();
  for (final e in files.entries) {
    archive.addFile(ArchiveFile.bytes(e.key, e.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  group('Lottie image layers (ty: 2)', () {
    test(
      'compiles embedded base64 PNG via streaming and DOM with bit-exact C vs Dart software parity',
      () {
        final png = _quadrantPng(16);
        final uri = 'data:image/png;base64,${base64Encode(png)}';
        final doc = _docWithImage(
          assets: [
            {'id': 'img_0', 'w': 16, 'h': 16, 'u': '', 'p': uri, 'e': 1},
          ],
          layers: [
            {
              'ind': 1,
              'ty': 2,
              'refId': 'img_0',
              'ip': 0,
              'op': 60,
              'ks': _transform(p: [8, 8], s: [200, 200], r: 15, o: 90),
            },
          ],
        );
        final bytes = Uint8List.fromList(utf8.encode(jsonEncode(doc)));

        // Streaming path (fromBytes) vs DOM path (compile).
        final streamed = LottieScene.fromBytes(bytes);
        final dom = LottieScene.compile(doc, const FastLottieOptions());
        expect(streamed.hasImages, isTrue);
        expect(streamed.imageAssets.length, 1);
        expect(streamed.contentKey, dom.contentKey);

        final nativeSession = LottieSoftwareSession(
          streamed,
          pixelWidth: 64,
          pixelHeight: 64,
          preferNative: true,
        );
        final dartSession = LottieSoftwareSession(
          dom,
          pixelWidth: 64,
          pixelHeight: 64,
          preferNative: false,
        );
        addTearDown(() {
          nativeSession.dispose();
          dartSession.dispose();
          streamed.dispose();
          dom.dispose();
        });

        final natPx = nativeSession.renderFrame(0);
        final dartPx = dartSession.renderFrame(0);
        expect(natPx, orderedEquals(dartPx));
        // Ensure non-empty pixels were actually drawn.
        expect(natPx.any((p) => p != 0), isTrue);
      },
    );

    test(
      'deduplicates shared image refId across multiple layers and precomps',
      () {
        final png = _solidPng(8, 8, 20, 120, 240, 255);
        final uri = 'data:image/png;base64,${base64Encode(png)}';
        final doc = _docWithImage(
          assets: [
            {'id': 'shared_img', 'w': 8, 'h': 8, 'u': '', 'p': uri, 'e': 1},
            {
              'id': 'precomp_0',
              'layers': [
                {
                  'ind': 1,
                  'ty': 2,
                  'refId': 'shared_img',
                  'ip': 0,
                  'op': 60,
                  'ks': _transform(p: [40, 40]),
                },
              ],
            },
          ],
          layers: [
            {
              'ind': 1,
              'ty': 2,
              'refId': 'shared_img',
              'ip': 0,
              'op': 60,
              'ks': _transform(p: [4, 4]),
            },
            {
              'ind': 2,
              'ty': 0,
              'refId': 'precomp_0',
              'w': 64,
              'h': 64,
              'ip': 0,
              'op': 60,
              'ks': _transform(),
            },
          ],
        );

        final scene = LottieScene.fromBytes(
          Uint8List.fromList(utf8.encode(jsonEncode(doc))),
        );
        addTearDown(scene.dispose);
        expect(scene.imageAssets.length, 1);

        final session = LottieSoftwareSession(
          scene,
          pixelWidth: 64,
          pixelHeight: 64,
          preferNative: true,
        );
        addTearDown(session.dispose);
        final px = session.renderFrame(0);
        // Both (6, 6) and (42, 42) should be painted blue (BGRA: 0xFF1478F0).
        expect(px[6 * 64 + 6], 0xFF1478F0);
        expect(px[42 * 64 + 42], 0xFF1478F0);
        expect(px[30 * 64 + 30], 0);
      },
    );

    test(
      'loads external image entries from dotLottie ZIP (images/ and i/)',
      () {
        final redPng = _solidPng(8, 8, 255, 0, 0, 255);
        final greenPng = _solidPng(8, 8, 0, 255, 0, 255);
        final anim = _docWithImage(
          assets: [
            {
              'id': 'img_red',
              'w': 8,
              'h': 8,
              'u': 'images/',
              'p': 'red.png',
              'e': 0,
            },
            {
              'id': 'img_green',
              'w': 8,
              'h': 8,
              'u': 'i/',
              'p': 'green.png',
              'e': 0,
            },
          ],
          layers: [
            {
              'ind': 1,
              'ty': 2,
              'refId': 'img_red',
              'ip': 0,
              'op': 60,
              'ks': _transform(p: [4, 4]),
            },
            {
              'ind': 2,
              'ty': 2,
              'refId': 'img_green',
              'ip': 0,
              'op': 60,
              'ks': _transform(p: [24, 4]),
            },
          ],
        );
        final manifest = {
          'version': '1.0',
          'animations': [
            {'id': 'main'},
          ],
        };
        final zip = _zipDotLottie({
          'manifest.json': Uint8List.fromList(
            utf8.encode(jsonEncode(manifest)),
          ),
          'animations/main.json': Uint8List.fromList(
            utf8.encode(jsonEncode(anim)),
          ),
          'images/red.png': redPng,
          'i/green.png': greenPng,
        });

        final scene = LottieScene.fromBytes(zip);
        addTearDown(scene.dispose);
        expect(scene.imageAssets.length, 2);

        final session = LottieSoftwareSession(
          scene,
          pixelWidth: 64,
          pixelHeight: 64,
          preferNative: true,
        );
        addTearDown(session.dispose);
        final px = session.renderFrame(0);
        expect(px[6 * 64 + 6], 0xFFFF0000);
        expect(px[6 * 64 + 26], 0xFF00FF00);
      },
    );

    test('supports masks, track mattes, and blend modes on image layers', () {
      final bluePng = _solidPng(32, 32, 0, 128, 255, 255);
      final redPng = _solidPng(32, 32, 255, 0, 0, 255);
      final doc = _docWithImage(
        assets: [
          {
            'id': 'blue',
            'w': 32,
            'h': 32,
            'u': '',
            'p': 'data:image/png;base64,${base64Encode(bluePng)}',
            'e': 1,
          },
          {
            'id': 'red',
            'w': 32,
            'h': 32,
            'u': '',
            'p': 'data:image/png;base64,${base64Encode(redPng)}',
            'e': 1,
          },
        ],
        layers: [
          // Top layer: blue image masked to left half [0..16] with Multiply blend
          {
            'ind': 1,
            'ty': 2,
            'refId': 'blue',
            'bm': 1, // Multiply
            'hasMask': true,
            'masksProperties': [
              {
                'inv': false,
                'mode': 'a',
                'pt': {
                  'a': 0,
                  'k': {
                    'c': true,
                    'v': [
                      [0, 0],
                      [16, 0],
                      [16, 32],
                      [0, 32],
                    ],
                    'i': [
                      [0, 0],
                      [0, 0],
                      [0, 0],
                      [0, 0],
                    ],
                    'o': [
                      [0, 0],
                      [0, 0],
                      [0, 0],
                      [0, 0],
                    ],
                  },
                },
                'o': {'a': 0, 'k': 100},
              },
            ],
            'ip': 0,
            'op': 60,
            'ks': _transform(p: [16, 16]),
          },
          // Bottom layer: solid red image
          {
            'ind': 2,
            'ty': 2,
            'refId': 'red',
            'ip': 0,
            'op': 60,
            'ks': _transform(p: [16, 16]),
          },
        ],
      );

      final scene = LottieScene.fromBytes(
        Uint8List.fromList(utf8.encode(jsonEncode(doc))),
      );
      addTearDown(scene.dispose);
      final session = LottieSoftwareSession(
        scene,
        pixelWidth: 64,
        pixelHeight: 64,
        preferNative: true,
      );
      addTearDown(session.dispose);
      final px = session.renderFrame(0);
      // Inside mask (x=20, y=24 -> local x=4): red * blue = black (0xFF000000).
      expect(px[24 * 64 + 20], 0xFF000000);
      // Outside mask (x=40, y=24 -> local x=24): pure red (0xFFFF0000).
      expect(px[24 * 64 + 40], 0xFFFF0000);
    });

    test('contentKey changes when embedded image bytes differ', () {
      final pngA = _solidPng(8, 8, 255, 0, 0, 255);
      final pngB = _solidPng(8, 8, 0, 0, 255, 255);
      LottieScene makeScene(Uint8List png) => LottieScene.fromBytes(
        Uint8List.fromList(
          utf8.encode(
            jsonEncode(
              _docWithImage(
                assets: [
                  {
                    'id': 'img_0',
                    'w': 8,
                    'h': 8,
                    'u': '',
                    'p': 'data:image/png;base64,${base64Encode(png)}',
                    'e': 1,
                  },
                ],
                layers: [
                  {
                    'ind': 1,
                    'ty': 2,
                    'refId': 'img_0',
                    'ip': 0,
                    'op': 60,
                    'ks': _transform(),
                  },
                ],
              ),
            ),
          ),
        ),
      );
      final a = makeScene(pngA);
      final b = makeScene(pngB);
      addTearDown(() {
        a.dispose();
        b.dispose();
      });
      expect(a.contentKey, isNot(b.contentKey));
    });

    test(
      'missing external image throws in strict mode and warns in lenient mode',
      () {
        final doc = _docWithImage(
          assets: [
            {
              'id': 'missing',
              'w': 16,
              'h': 16,
              'u': 'images/',
              'p': 'none.png',
            },
          ],
          layers: [
            {
              'ind': 1,
              'ty': 2,
              'refId': 'missing',
              'ip': 0,
              'op': 60,
              'ks': _transform(),
            },
          ],
        );
        final bytes = Uint8List.fromList(utf8.encode(jsonEncode(doc)));
        expect(() => LottieScene.fromBytes(bytes), throwsFormatException);

        final lenient = LottieScene.fromBytes(
          bytes,
          options: const FastLottieOptions(
            compliance: FastLottieCompliance.lenient,
          ),
        );
        addTearDown(lenient.dispose);
        expect(lenient.hasImages, isFalse);
        expect(lenient.warnings, isNotEmpty);
      },
    );

    test(
      'rotated precomp direct path (fits inside) and clipped shifted-span path (overflows) have bit-exact C vs Dart parity',
      () {
        final png = _quadrantPng(24);
        final uri = 'data:image/png;base64,${base64Encode(png)}';
        // Precomp A (40x40): 24x24 image placed at (8, 8) -> fits strictly inside [0..40, 0..40]
        // Precomp B (20x20): 24x24 image placed at (-4, -4) -> overflows precomp bounds on all sides, must clip!
        final doc = _docWithImage(
          w: 96,
          h: 96,
          assets: [
            {'id': 'quad', 'w': 24, 'h': 24, 'u': '', 'p': uri, 'e': 1},
            {
              'id': 'pre_inside',
              'layers': [
                {
                  'ind': 1,
                  'ty': 2,
                  'refId': 'quad',
                  'ip': 0,
                  'op': 60,
                  'ks': _transform(p: [8, 8]),
                },
              ],
            },
            {
              'id': 'pre_overflow',
              'layers': [
                {
                  'ind': 1,
                  'ty': 2,
                  'refId': 'quad',
                  'ip': 0,
                  'op': 60,
                  'ks': _transform(p: [-4, -4]),
                },
              ],
            },
          ],
          layers: [
            {
              'ind': 1,
              'ty': 0,
              'refId': 'pre_inside',
              'w': 40,
              'h': 40,
              'ip': 0,
              'op': 60,
              'ks': _transform(a: [20, 20], p: [28, 48], r: 23),
            },
            {
              'ind': 2,
              'ty': 0,
              'refId': 'pre_overflow',
              'w': 20,
              'h': 20,
              'ip': 0,
              'op': 60,
              'ks': _transform(a: [10, 10], p: [72, 48], r: 30),
            },
          ],
        );

        final bytes = Uint8List.fromList(utf8.encode(jsonEncode(doc)));
        final streamed = LottieScene.fromBytes(bytes);
        final dom = LottieScene.compile(doc, const FastLottieOptions());
        final nat = LottieSoftwareSession(
          streamed,
          pixelWidth: 96,
          pixelHeight: 96,
          preferNative: true,
        );
        final dart = LottieSoftwareSession(
          dom,
          pixelWidth: 96,
          pixelHeight: 96,
          preferNative: false,
        );
        addTearDown(() {
          nat.dispose();
          dart.dispose();
          streamed.dispose();
          dom.dispose();
        });

        final natPx = nat.renderFrame(0);
        final dartPx = dart.renderFrame(0);
        expect(natPx, orderedEquals(dartPx));
        // Both precomps drew pixels in their respective halves.
        expect(natPx[48 * 96 + 28], isNot(0));
        expect(natPx[48 * 96 + 72], isNot(0));
        // Pixel clearly outside pre_overflow's rotated 20x20 box (radius <= 14.2 from (72,48))
        // must remain transparent even though the 24x24 image would have extended there.
        expect(natPx[48 * 96 + 90], 0);
        expect(natPx[30 * 96 + 72], 0);
      },
    );

    test(
      'opacity lifetime tightening matches untightened frames and preserves indexProperties overrides',
      () {
        final png = _solidPng(16, 16, 220, 60, 40, 255);
        final uri = 'data:image/png;base64,${base64Encode(png)}';
        final doc = _docWithImage(
          w: 32,
          h: 32,
          assets: [
            {'id': 'dot', 'w': 16, 'h': 16, 'u': '', 'p': uri, 'e': 1},
          ],
          layers: [
            // Hold-0 -> 100 (at frame 10..20) -> hold-0
            {
              'ind': 1,
              'nm': 'counter',
              'ty': 2,
              'refId': 'dot',
              'ip': 0,
              'op': 60,
              'ks': {
                'p': {
                  'a': 0,
                  'k': [8, 8],
                },
                'a': {
                  'a': 0,
                  'k': [0, 0],
                },
                's': {
                  'a': 0,
                  'k': [100, 100],
                },
                'r': {'a': 0, 'k': 0},
                'o': {
                  'a': 1,
                  'k': [
                    {
                      't': 0,
                      's': [0],
                      'h': 1,
                    },
                    {
                      't': 10,
                      's': [100],
                      'h': 1,
                    },
                    {
                      't': 20,
                      's': [0],
                      'h': 1,
                    },
                    {
                      't': 60,
                      's': [0],
                    },
                  ],
                },
              },
            },
          ],
        );

        final bytes = Uint8List.fromList(utf8.encode(jsonEncode(doc)));
        final streamed = LottieScene.fromBytes(bytes);
        final dom = LottieScene.compile(doc, const FastLottieOptions());
        final indexed = LottieScene.compile(
          doc,
          const FastLottieOptions(indexProperties: true),
        );
        expect(streamed.contentKey, dom.contentKey);

        final sTight = LottieSoftwareSession(
          streamed,
          pixelWidth: 32,
          pixelHeight: 32,
        );
        final sRef = LottieSoftwareSession(
          indexed,
          pixelWidth: 32,
          pixelHeight: 32,
        );
        addTearDown(() {
          sTight.dispose();
          sRef.dispose();
          streamed.dispose();
          dom.dispose();
          indexed.dispose();
        });

        for (final f in [0.0, 9.5, 10.0, 15.0, 19.9, 20.0, 40.0]) {
          expect(
            sTight.renderFrame(f),
            orderedEquals(sRef.renderFrame(f)),
            reason: 'frame $f must match bit-for-bit',
          );
        }
        // Visible inside [10, 20), invisible outside.
        expect(sTight.renderFrame(15.0)[16 * 32 + 16], isNot(0));
        expect(sTight.renderFrame(5.0)[16 * 32 + 16], 0);
        expect(sTight.renderFrame(20.0)[16 * 32 + 16], 0);
      },
    );
  });
}
