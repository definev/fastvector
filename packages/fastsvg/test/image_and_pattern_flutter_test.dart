import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';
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

Uint8List _makeQuadrantPngBytes() {
  const size = 4;
  final rgba = Uint8List(size * size * 4);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final o = (y * size + x) * 4;
      if (y < 2 && x < 2) {
        rgba.setRange(o, o + 4, [229, 57, 53, 255]);
      } else if (y < 2 && x >= 2) {
        rgba.setRange(o, o + 4, [67, 160, 71, 255]);
      } else if (y >= 2 && x < 2) {
        rgba.setRange(o, o + 4, [30, 136, 229, 255]);
      } else {
        rgba.setRange(o, o + 4, [253, 216, 53, 255]);
      }
    }
  }
  return _encodeRgbaPng(size, size, rgba);
}

Future<Uint32List> _renderFlutterScene(
  FastSvgScene scene,
  int width,
  int height, {
  FlutterVectorImageCache? imageCache,
}) async {
  final cache = imageCache ?? FlutterVectorImageCache();
  final resolved = <int, VectorImage>{};
  final handles = <FlutterVectorImageHandle>[];
  for (var i = 0; i < scene.images.length; i++) {
    final bytes = scene.images[i].encodedBytes;
    if (bytes == null) continue;
    final h = await cache.decodeGpu(bytes);
    if (h != null) {
      h.pin();
      handles.add(h);
      resolved[i] = h.vectorImage;
    }
  }

  final recorder = ui.PictureRecorder();
  final uiCanvas = ui.Canvas(recorder);
  final canvas = FlutterVectorCanvas(uiCanvas, imageCache: cache);
  scene.draw(
    canvas,
    viewport: Rect2D.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    context: FastSvgDrawContext(resolvedImages: resolved),
  );
  canvas.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final px = await FlutterPixelBridge.toPixelVectorImage(image);
    return Uint32List.fromList(px.premulBgraPixels);
  } finally {
    image.dispose();
    for (final h in handles) {
      h.unpin();
    }
    if (imageCache == null) cache.clear();
  }
}

Uint32List _renderCpuScene(FastSvgScene scene, int width, int height) {
  final backend = SoftwareVectorBackend(preferNative: true);
  final surface = PixelBufferSurface(width, height);
  final canvas = backend.openCanvas(surface);
  try {
    scene.draw(
      canvas,
      viewport: Rect2D.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    );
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
  test(
    'CPU and Flutter match on embedded <image> and Figma <pattern> fill',
    () async {
      final uri =
          'data:image/png;base64,${base64Encode(_makeQuadrantPngBytes())}';
      final svg =
          '''
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
     viewBox="0 0 64 32" width="64" height="32">
  <defs>
    <pattern id="figmaFill" patternContentUnits="objectBoundingBox" width="1" height="1">
      <use xlink:href="#img0" transform="scale(0.25)"/>
    </pattern>
    <image id="img0" width="4" height="4" xlink:href="$uri" image-rendering="pixelated"/>
  </defs>
  <image x="2" y="2" width="28" height="28" href="$uri" image-rendering="pixelated"/>
  <rect x="34" y="2" width="28" height="28" rx="6" fill="url(#figmaFill)"/>
</svg>''';

      final scene = FastSvgDocument.parse(svg);
      expect(scene.diagnostics, isEmpty);
      final cpu = _renderCpuScene(scene, 64, 32);
      final gpu = await _renderFlutterScene(scene, 64, 32);
      expect(_meanChannelDiff(cpu, gpu), lessThan(1.5));
    },
  );

  test('CPU and Flutter match on rotated vector <pattern> fill', () async {
    const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="48" height="48">
  <defs>
    <pattern id="dots" width="12" height="12" patternUnits="userSpaceOnUse"
             patternTransform="rotate(30)">
      <rect width="12" height="12" fill="#ECEFF1"/>
      <circle cx="6" cy="6" r="3" fill="#1E88E5"/>
    </pattern>
  </defs>
  <rect x="4" y="4" width="40" height="40" rx="8" fill="url(#dots)"/>
</svg>''';

    final scene = FastSvgDocument.parse(svg);
    expect(scene.diagnostics, isEmpty);
    final cpu = _renderCpuScene(scene, 48, 48);
    final gpu = await _renderFlutterScene(scene, 48, 48);
    expect(_meanChannelDiff(cpu, gpu), lessThan(2.5));
  });

  testWidgets(
    'FastSvg widget renders embedded PNG and external resolver in raster & vector modes',
    (tester) async {
      final pngBytes = _makeQuadrantPngBytes();
      final uri = 'data:image/png;base64,${base64Encode(pngBytes)}';
      final embeddedSvg =
          '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32">
  <image x="0" y="0" width="32" height="32" href="$uri"/>
</svg>''';
      const externalSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" width="32" height="32">
  <image x="0" y="0" width="32" height="32" href="asset://badge.png"/>
</svg>''';

      var rasterReady = false;
      var vectorReady = false;
      var externalReady = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              FastSvg.string(
                embeddedSvg,
                width: 32,
                height: 32,
                renderMode: FastSvgRenderMode.raster,
                onReady: () => rasterReady = true,
              ),
              FastSvg.string(
                embeddedSvg,
                width: 32,
                height: 32,
                renderMode: FastSvgRenderMode.vector,
                onReady: () => vectorReady = true,
              ),
              FastSvg.string(
                externalSvg,
                width: 32,
                height: 32,
                renderMode: FastSvgRenderMode.vector,
                compileOptions: const SvgCompileOptions(
                  allowExternalImageRefs: true,
                ),
                imageResolver: (href) =>
                    href == 'asset://badge.png' ? pngBytes : null,
                onReady: () => externalReady = true,
              ),
            ],
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      expect(rasterReady, isTrue);
      expect(vectorReady, isTrue);
      expect(externalReady, isTrue);
    },
  );
}
