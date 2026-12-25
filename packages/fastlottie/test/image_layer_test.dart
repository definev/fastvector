import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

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

Uint8List _quadrantPng(int size) {
  final rgba = Uint8List(size * size * 4);
  final half = size ~/ 2;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final off = (y * size + x) * 4;
      if (y < half && x < half) {
        rgba[off] = 230;
        rgba[off + 1] = 50;
        rgba[off + 2] = 50;
        rgba[off + 3] = 255;
      } else if (y < half && x >= half) {
        rgba[off] = 50;
        rgba[off + 1] = 190;
        rgba[off + 2] = 70;
        rgba[off + 3] = 255;
      } else if (y >= half && x < half) {
        rgba[off] = 40;
        rgba[off + 1] = 110;
        rgba[off + 2] = 230;
        rgba[off + 3] = 255;
      } else {
        rgba[off] = 240;
        rgba[off + 1] = 170;
        rgba[off + 2] = 20;
        rgba[off + 3] = 160;
      }
    }
  }
  return _encodeRgbaPng(size, size, rgba);
}

Uint8List _sampleImageLottieBytes() {
  final png = _quadrantPng(32);
  final doc = {
    'v': '5.12.2',
    'fr': 60,
    'ip': 0,
    'op': 60,
    'w': 128,
    'h': 128,
    'assets': [
      {
        'id': 'img_0',
        'w': 32,
        'h': 32,
        'u': '',
        'p': 'data:image/png;base64,${base64Encode(png)}',
        'e': 1,
      },
    ],
    'layers': [
      {
        'ind': 1,
        'ty': 2,
        'refId': 'img_0',
        'ip': 0,
        'op': 60,
        'ks': {
          'a': {
            'a': 0,
            'k': [16, 16],
          },
          'p': {
            'a': 1,
            'k': [
              {
                't': 0,
                's': [48, 48],
                'e': [80, 80],
              },
              {'t': 60},
            ],
          },
          's': {
            'a': 0,
            'k': [200, 200],
          },
          'r': {
            'a': 1,
            'k': [
              {
                't': 0,
                's': [0],
                'e': [90],
              },
              {'t': 60},
            ],
          },
          'o': {'a': 0, 'k': 85},
        },
      },
    ],
  };
  return Uint8List.fromList(utf8.encode(jsonEncode(doc)));
}

Future<Uint8List> _render(void Function(Canvas) draw, {int size = 128}) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'vector and software rendering match package:lottie for ty: 2 image layer',
    () async {
      final bytes = _sampleImageLottieBytes();
      final flComp = FastLottieComposition.fromBytes(bytes);
      expect(flComp.hasImages, isTrue);
      await flComp.prepareImages();

      final lottieComp = await MemoryLottie(bytes).load();
      final player = FastLottiePlayer(
        flComp,
        mode: const FastLottieRenderMode.vector(cache: FastLottieCache.none),
      );
      final ref = LottieDrawable(lottieComp, frameRate: FrameRate.max);
      final flScene = LottieScene.fromBytes(bytes);
      final sw = LottieSoftwareSession(
        flScene,
        pixelWidth: 128,
        pixelHeight: 128,
        preferNative: true,
      );
      addTearDown(() {
        player.dispose();
        sw.dispose();
        flScene.dispose();
      });

      const dest = Rect.fromLTWH(0, 0, 128, 128);
      for (final progress in [0.0, 0.25, 0.5, 0.75]) {
        final actual = await _render(
          (c) => player.draw(c, dest, progress, useFrameRate: false),
        );
        ref.setProgress(progress);
        final expected = await _render((c) => ref.draw(c, dest));

        var sum = 0;
        for (var i = 0; i < actual.length; i++) {
          sum += (actual[i] - expected[i]).abs();
        }
        final mae = sum / actual.length;
        expect(mae, lessThan(0.5), reason: 'Vector MAE at progress=$progress');

        // Verify software session renders matching content too.
        sw.renderFrame(progress * (flComp.endFrame - flComp.startFrame));
        final bgra = sw.copyBgraBytes();
        var swSum = 0;
        for (var i = 0; i < bgra.length; i += 4) {
          final b = bgra[i], g = bgra[i + 1], r = bgra[i + 2], a = bgra[i + 3];
          swSum +=
              (r - expected[i]).abs() +
              (g - expected[i + 1]).abs() +
              (b - expected[i + 2]).abs() +
              (a - expected[i + 3]).abs();
        }
        expect(
          swSum / bgra.length,
          lessThan(1.0),
          reason: 'Software MAE at progress=$progress',
        );
      }
    },
  );

  test(
    'vector picture cache never stores incomplete picture while GPU upload is pending',
    () async {
      FlutterVectorImageCache.instance.clear();
      final bytes = _sampleImageLottieBytes();
      final flComp = FastLottieComposition.fromBytes(bytes);
      final player = FastLottiePlayer(
        flComp,
        mode: const FastLottieRenderMode.vector(),
      );
      addTearDown(player.dispose);

      var notifications = 0;
      player.addListener(() => notifications++);

      // First draw before prepareImages triggers async GPU upload; picture must NOT be cached.
      final rec1 = ui.PictureRecorder();
      player.draw(Canvas(rec1), const Rect.fromLTWH(0, 0, 128, 128), 0.0);
      rec1.endRecording().dispose();
      expect(player.cachedFrames, 0);

      // Wait for upload completion notification.
      await flComp.prepareImages();
      await Future<void>.delayed(Duration.zero);
      expect(notifications, greaterThan(0));

      // Subsequent draw hits GPU cache and caches the complete picture.
      final rec2 = ui.PictureRecorder();
      player.draw(Canvas(rec2), const Rect.fromLTWH(0, 0, 128, 128), 0.0);
      rec2.endRecording().dispose();
      expect(player.cachedFrames, 1);
    },
  );

  test('prepareRaster preloads images before baking frames', () async {
    FlutterVectorImageCache.instance.clear();
    final bytes = _sampleImageLottieBytes();
    final flComp = FastLottieComposition.fromBytes(bytes);
    final player = FastLottiePlayer(
      flComp,
      mode: const FastLottieRenderMode.vector(),
    );
    addTearDown(player.dispose);

    await player.prepareRaster(width: 128, height: 128);
    final rgba = await _render(
      (c) => player.draw(c, const Rect.fromLTWH(0, 0, 128, 128), 0.0),
    );
    expect(rgba.any((b) => b != 0), isTrue);
  });
}
