import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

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

PixelVectorImage _makeTestPattern({int size = 8}) {
  final pixels = Uint32List(size * size);
  final half = size ~/ 2;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (y < half && x < half) {
        pixels[y * size + x] = 0xFFE53935; // red
      } else if (y < half && x >= half) {
        pixels[y * size + x] = 0xFF43A047; // green
      } else if (y >= half && x < half) {
        pixels[y * size + x] = 0xFF1E88E5; // blue
      } else {
        pixels[y * size + x] = 0x80806000; // 50% premul amber
      }
    }
  }
  return PixelVectorImage.fromPremultipliedBgra(size, size, pixels);
}

Future<Uint32List> _renderFlutter(
  int width,
  int height,
  void Function(VectorCanvas canvas) draw, {
  FlutterVectorImageCache? cache,
}) async {
  final recorder = ui.PictureRecorder();
  final uiCanvas = ui.Canvas(recorder);
  final canvas = FlutterVectorCanvas(uiCanvas, imageCache: cache);
  draw(canvas);
  canvas.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final px = await FlutterPixelBridge.toPixelVectorImage(image);
    return Uint32List.fromList(px.premulBgraPixels);
  } finally {
    image.dispose();
  }
}

Uint32List _renderCpu(
  int width,
  int height,
  void Function(VectorCanvas canvas) draw,
) {
  final backend = SoftwareVectorBackend(preferNative: true);
  final surface = PixelBufferSurface(width, height);
  final canvas = backend.openCanvas(surface);
  try {
    draw(canvas);
    return Uint32List.fromList(surface.buffer.typedList);
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}

double _meanChannelDiff(Uint32List a, Uint32List b) {
  var total = 0;
  for (var i = 0; i < a.length; i++) {
    final pa = a[i], pb = b[i];
    for (var shift = 0; shift <= 24; shift += 8) {
      total += (((pa >>> shift) & 255) - ((pb >>> shift) & 255)).abs();
    }
  }
  return total / (a.length * 4);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FlutterPixelBridge round-trips PixelVectorImage losslessly', () async {
    final original = _makeTestPattern(size: 8);
    final uiImg = await FlutterPixelBridge.fromPixelVectorImage(original);
    try {
      final roundTrip = await FlutterPixelBridge.toPixelVectorImage(uiImg);
      expect(roundTrip.width, 8);
      expect(roundTrip.height, 8);
      expect(roundTrip.isOpaque, isFalse);
      expect(
        _meanChannelDiff(original.premulBgraPixels, roundTrip.premulBgraPixels),
        lessThan(0.01),
      );
    } finally {
      uiImg.dispose();
    }
  });

  test(
    'FlutterPlatformImageDecoder decodes PNG and enforces budgets',
    () async {
      const decoder = FlutterPlatformImageDecoder();
      final rgba = Uint8List.fromList([
        255,
        0,
        0,
        255,
        0,
        255,
        0,
        255,
        0,
        0,
        255,
        255,
        255,
        255,
        0,
        128,
      ]);
      final pngBytes = _encodeRgbaPng(2, 2, rgba);

      final gpuImg = await decoder.decode(pngBytes);
      expect(gpuImg, isNotNull);
      expect(gpuImg!.width, 2);
      expect(gpuImg.height, 2);
      final cpuPx = await gpuImg.toPixelVectorImage();
      expect(cpuPx.premulBgraPixels[0], 0xFFFF0000);
      expect(cpuPx.premulBgraPixels[1], 0xFF00FF00);
      expect(cpuPx.premulBgraPixels[2], 0xFF0000FF);
      expect(cpuPx.premulBgraPixels[3] >>> 24, 128);
      gpuImg.dispose();

      expect(
        await decoder.decode(
          pngBytes,
          options: const ImageDecodeOptions(maxDimension: 1),
        ),
        isNull,
      );
      expect(
        await decoder.decode(
          pngBytes,
          options: const ImageDecodeOptions(maxPixels: 3),
        ),
        isNull,
      );
    },
  );

  test(
    'FlutterVectorImageCache deduplicates uploads and respects pin/unpin LRU',
    () async {
      final cache = FlutterVectorImageCache(
        maxGpuBytes: 512,
        maxPixelBytes: 512,
      );
      final a = _makeTestPattern(size: 8); // 256 bytes
      final b = _makeTestPattern(size: 8); // 256 bytes
      final c = _makeTestPattern(size: 8); // 256 bytes (triggers eviction)

      // Concurrent prepareGpu deduplicates into a single handle.
      final pair = await Future.wait([
        cache.prepareGpu(a),
        cache.prepareGpu(a),
      ]);
      expect(identical(pair[0], pair[1]), isTrue);

      final handleA = pair[0];
      handleA.pin(); // Protect A from eviction.

      final handleB = await cache.prepareGpu(b);
      expect(cache.currentGpuBytes, 512);

      final handleC = await cache.prepareGpu(c);
      expect(handleA.isDisposed, isFalse);
      expect(cache.lookupGpu(a), isNotNull); // Pinned A survived!
      expect(cache.lookupGpu(b), isNull); // Unpinned B was evicted!
      expect(handleB.isDisposed, isTrue);
      expect(handleC.isDisposed, isFalse);

      handleA.unpin();
      cache.clear();
      expect(cache.gpuEntryCount, 0);
      expect(cache.currentGpuBytes, 0);
    },
  );

  test(
    'CPU and Flutter match on drawImageRect (1:1, scaled, cropped, rotated)',
    () async {
      const w = 48, h = 48;
      final img = _makeTestPattern(size: 8);
      final cache = FlutterVectorImageCache();
      await cache.prepareGpu(img);

      void draw(VectorCanvas c) {
        c.drawRect(
          const Rect2D.fromLTWH(0, 0, 48, 48),
          VectorPaint()..color = const Color32(0xFF263238),
        );
        // 1:1 blit
        c.drawImage(img, const Offset2D(2, 2), VectorPaint());
        // Scaled nearest blit
        c.drawImageRect(
          img,
          const Rect2D.fromLTWH(0, 0, 8, 8),
          const Rect2D.fromLTWH(14, 2, 16, 16),
          VectorPaint()..filterQuality = FilterQuality2D.none,
        );
        // Sub-rect crop (bottom-left blue quadrant) with opacity
        c.drawImageRect(
          img,
          const Rect2D.fromLTWH(0, 4, 4, 4),
          const Rect2D.fromLTWH(34, 4, 10, 10),
          VectorPaint()
            ..color = const Color32(0xAAFFFFFF)
            ..filterQuality = FilterQuality2D.none,
        );
        // Rotated + clipped
        c.save();
        c.clipRect(const Rect2D.fromLTWH(4, 22, 40, 22));
        c.translate(24, 33);
        final ca = math.cos(math.pi / 6), sa = math.sin(math.pi / 6);
        c.transform(Affine2D(ca, sa, -sa, ca, 0, 0));
        c.drawImageRect(
          img,
          const Rect2D.fromLTWH(0, 0, 8, 8),
          const Rect2D.fromLTWH(-10, -10, 20, 20),
          VectorPaint()..filterQuality = FilterQuality2D.low,
        );
        c.restore();
      }

      final cpu = _renderCpu(w, h, draw);
      final gpu = await _renderFlutter(w, h, draw, cache: cache);
      cache.clear();
      expect(_meanChannelDiff(cpu, gpu), lessThan(2.5));
    },
  );

  test(
    'CPU and Flutter match on VectorImageShader repeat/mirror/clamp/decal',
    () async {
      const w = 32, h = 32;
      final img = _makeTestPattern(size: 8);
      final cache = FlutterVectorImageCache();
      await cache.prepareGpu(img);

      for (final mode in TileMode2D.values) {
        void draw(VectorCanvas c) {
          final paint = VectorPaint()
            ..shader = VectorImageShader(
              img,
              tileX: mode,
              tileY: mode,
              filterQuality: FilterQuality2D.none,
              transform: const Affine2D(1, 0, 0, 1, 8, 8),
            );
          c.drawRect(const Rect2D.fromLTWH(0, 0, 32, 32), paint);
        }

        final cpu = _renderCpu(w, h, draw);
        final gpu = await _renderFlutter(w, h, draw, cache: cache);
        expect(
          _meanChannelDiff(cpu, gpu),
          lessThan(1.0),
          reason: 'Parity diff too high for TileMode2D.$mode',
        );
      }
      cache.clear();
    },
  );

  test(
    'FlutterVectorCanvas triggers onImagePending on cache miss and draws after upload',
    () async {
      final img = _makeTestPattern(size: 4);
      final cache = FlutterVectorImageCache();
      VectorImage? pending;

      final recorder = ui.PictureRecorder();
      final canvas = FlutterVectorCanvas(
        ui.Canvas(recorder),
        imageCache: cache,
        onImagePending: (i) => pending = i,
      );
      canvas.drawImage(img, Offset2D.zero, VectorPaint());
      canvas.dispose();
      recorder.endRecording().dispose();

      // Wait for async upload triggered by the miss.
      await cache.prepareGpu(img);
      expect(identical(pending, img), isTrue);

      final pixels = await _renderFlutter(
        4,
        4,
        (c) => c.drawImage(img, Offset2D.zero, VectorPaint()),
        cache: cache,
      );
      expect(pixels[0], 0xFFE53935);
      cache.clear();
    },
  );

  test(
    'FlutterVectorImageCache.prepareGpu rejects on clear instead of hanging',
    () async {
      final img = _makeTestPattern(size: 4);
      final cache = FlutterVectorImageCache();
      final future = cache.prepareGpu(img);
      cache.clear();
      await expectLater(future, throwsStateError);
    },
  );

  test(
    'FlutterVectorCanvas.renderOffscreenImage skips cache when image is pending',
    () async {
      final img = _makeTestPattern(size: 4);
      final cache = FlutterVectorImageCache();
      const key = 'pending-offscreen-test';

      final recorder = ui.PictureRecorder();
      final canvas = FlutterVectorCanvas(
        ui.Canvas(recorder),
        imageCache: cache,
      );
      canvas.renderOffscreenImage(
        4,
        4,
        (c) => c.drawImage(img, Offset2D.zero, VectorPaint()),
        cacheKey: key,
      );
      expect(canvas.hadPendingImage, isTrue);
      expect(cache.lookupByKey(key), isNull);
      canvas.dispose();
      recorder.endRecording().dispose();

      await cache.prepareGpu(img);
      final recorder2 = ui.PictureRecorder();
      final canvas2 = FlutterVectorCanvas(
        ui.Canvas(recorder2),
        imageCache: cache,
      );
      canvas2.renderOffscreenImage(
        4,
        4,
        (c) => c.drawImage(img, Offset2D.zero, VectorPaint()),
        cacheKey: key,
      );
      expect(canvas2.hadPendingImage, isFalse);
      expect(cache.lookupByKey(key), isNotNull);
      canvas2.dispose();
      recorder2.endRecording().dispose();
      cache.clear();
    },
  );

  test(
    'FlutterVectorImageCache decodeGpu/decodePixels recover after throwing decoder',
    () async {
      final png = _encodeRgbaPng(
        2,
        2,
        Uint8List.fromList([
          255,
          0,
          0,
          255,
          0,
          255,
          0,
          255,
          0,
          0,
          255,
          255,
          255,
          255,
          255,
          255,
        ]),
      );
      final decoder = _FlakyDecoder();
      final cache = FlutterVectorImageCache(decoder: decoder);
      addTearDown(cache.clear);

      await expectLater(cache.decodeGpu(png), throwsStateError);
      final gpuHandle = await cache.decodeGpu(png);
      expect(gpuHandle, isNotNull);
      expect(gpuHandle!.width, 2);

      decoder.failNextPixel = true;
      await expectLater(cache.decodePixels(png), throwsStateError);
      final px = await cache.decodePixels(png);
      expect(px, isNotNull);
      expect(px!.width, 2);
    },
  );

  test(
    'FlutterVectorCanvas.renderOffscreenImage ends recorder cleanly if draw throws',
    () {
      final recorder = ui.PictureRecorder();
      final canvas = FlutterVectorCanvas(ui.Canvas(recorder));
      expect(
        () => canvas.renderOffscreenImage(
          8,
          8,
          (_) => throw StateError('draw boom'),
        ),
        throwsStateError,
      );
      canvas.dispose();
      recorder.endRecording().dispose();
    },
  );

  test(
    'drawing FlutterVectorImage refreshes LRU position so active textures survive eviction',
    () async {
      final imgA = _makeTestPattern(size: 8);
      final imgB = _makeTestPattern(size: 8);
      final imgC = _makeTestPattern(size: 8);
      // Budget fits 2 images (2 * 8*8*4 = 512 bytes), so inserting a 3rd evicts LRU.
      final cache = FlutterVectorImageCache(maxGpuBytes: 512);
      addTearDown(cache.clear);

      final hA = await cache.prepareGpu(imgA);
      final hB = await cache.prepareGpu(imgB);
      expect(hA.isDisposed, isFalse);
      expect(hB.isDisposed, isFalse);

      // Draw hA.vectorImage via FlutterVectorCanvas -> must promote A to MRU.
      final rec = ui.PictureRecorder();
      final canvas = FlutterVectorCanvas(ui.Canvas(rec), imageCache: cache);
      canvas.drawImage(hA.vectorImage, Offset2D.zero, VectorPaint());
      canvas.dispose();
      rec.endRecording().dispose();

      // Inserting C must evict idle B, NOT actively drawn A.
      final hC = await cache.prepareGpu(imgC);
      expect(hA.isDisposed, isFalse);
      expect(hB.isDisposed, isTrue);
      expect(hC.isDisposed, isFalse);

      // Drawing disposed B must report a pending/missed image rather than silently caching.
      hB.vectorImage.dispose();
      final rec2 = ui.PictureRecorder();
      final canvas2 = FlutterVectorCanvas(ui.Canvas(rec2), imageCache: cache);
      canvas2.drawImage(hB.vectorImage, Offset2D.zero, VectorPaint());
      expect(canvas2.hadPendingImage, isTrue);
      canvas2.dispose();
      rec2.endRecording().dispose();
    },
  );
}

final class _FlakyDecoder extends FlutterPlatformImageDecoder {
  int _gpuCalls = 0;
  bool failNextPixel = false;

  @override
  Future<FlutterVectorImage?> decode(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) async {
    if (_gpuCalls++ == 0) {
      throw StateError('Transient decode failure');
    }
    return super.decode(bytes, options: options);
  }

  @override
  Future<PixelVectorImage?> decodeToPixels(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) async {
    if (failNextPixel) {
      failNextPixel = false;
      throw StateError('Transient pixel decode failure');
    }
    return super.decodeToPixels(bytes, options: options);
  }
}
