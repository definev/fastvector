import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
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

String _makeQuadrantPngDataUri() {
  // 4x4 RGBA: TL=red, TR=green, BL=blue, BR=yellow
  const size = 4;
  final rgba = Uint8List(size * size * 4);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final o = (y * size + x) * 4;
      if (y < 2 && x < 2) {
        rgba.setRange(o, o + 4, [255, 0, 0, 255]);
      } else if (y < 2 && x >= 2) {
        rgba.setRange(o, o + 4, [0, 255, 0, 255]);
      } else if (y >= 2 && x < 2) {
        rgba.setRange(o, o + 4, [0, 0, 255, 255]);
      } else {
        rgba.setRange(o, o + 4, [255, 255, 0, 255]);
      }
    }
  }
  final b64 = base64Encode(_encodeRgbaPng(size, size, rgba));
  return 'data:image/png;base64,$b64';
}

Uint32List _renderCpu(
  FastSvgScene scene,
  int w,
  int h, {
  FastSvgDrawContext context = const FastSvgDrawContext(),
}) {
  final backend = SoftwareVectorBackend(preferNative: true);
  final surface = PixelBufferSurface(w, h);
  final canvas = backend.openCanvas(surface);
  try {
    scene.draw(
      canvas,
      viewport: Rect2D.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      context: context,
    );
    return Uint32List.fromList(surface.buffer.typedList);
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}

void main() {
  group('<image> support', () {
    test('decodes base64 from the href offset and accepts wrapped data', () {
      final uri = _makeQuadrantPngDataUri();
      final start = uri.indexOf(',') + 1;
      final expected = base64Decode(uri.substring(start));
      for (final gap in ['', ' \r\n\t', '\u00a0', '\u2003']) {
        final href = uri.replaceRange(start + 5, start + 5, gap);
        final doc = FastSvgDocument.parse(
          '<svg width="4" height="4">'
          '<image width="4" height="4" href="$href"/></svg>',
        );
        expect(doc.diagnostics, isEmpty);
        expect(doc.images.single.encodedBytes, orderedEquals(expected));
      }
    });

    test(
      'renders embedded PNG with preserveAspectRatio meet, slice, and none',
      () {
        final uri = _makeQuadrantPngDataUri();
        final svg =
            '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 20" width="40" height="20">
  <image x="0" y="0" width="20" height="10" href="$uri"
         preserveAspectRatio="xMidYMid meet" image-rendering="pixelated"/>
  <image x="20" y="0" width="20" height="10" href="$uri"
         preserveAspectRatio="none" image-rendering="pixelated"/>
  <image x="0" y="10" width="20" height="10" href="$uri"
         preserveAspectRatio="xMidYMid slice" image-rendering="pixelated"/>
</svg>''';

        final scene = FastSvgDocument.parse(svg);
        expect(scene.diagnostics, isEmpty);
        expect(scene.images.length, 1); // deduplicated!
        expect(scene.hasRasterImages, isTrue);

        final px = _renderCpu(scene, 40, 20);
        // 1. meet: 4x4 centered inside 20x10 -> occupies x=[5..15), y=[0..10)
        expect(px[2 * 40 + 2], 0); // left letterbox empty
        expect(px[2 * 40 + 7], 0xFFFF0000); // red TL
        expect(px[2 * 40 + 12], 0xFF00FF00); // green TR

        // 2. none: fills entire [20..40) x [0..10)
        expect(px[2 * 40 + 22], 0xFFFF0000); // red TL
        expect(px[2 * 40 + 37], 0xFF00FF00); // green TR
        expect(px[8 * 40 + 22], 0xFF0000FF); // blue BL
        expect(px[8 * 40 + 37], 0xFFFFFF00); // yellow BR

        // 3. slice: 4x4 scaled to 20x20 centered in [0..20) x [10..20) -> y cropped
        expect(px[11 * 40 + 2], 0xFFFF0000); // red cropped top
        expect(px[18 * 40 + 17], 0xFFFFFF00); // yellow cropped bottom
      },
    );

    test(
      'renders embedded data:image/svg+xml recursively with currentColor',
      () {
        const innerSvg =
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
            '<rect width="10" height="10" fill="currentColor"/></svg>';
        final b64 = base64Encode(utf8.encode(innerSvg));
        final outerSvg =
            '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
  <image x="4" y="4" width="12" height="12" href="data:image/svg+xml;base64,$b64"/>
</svg>''';

        final scene = FastSvgDocument.parse(outerSvg);
        expect(scene.diagnostics, isEmpty);
        expect(scene.images.single.embeddedScene, isNotNull);
        expect(scene.usesCurrentColor, isTrue);

        final px = _renderCpu(
          scene,
          20,
          20,
          context: const FastSvgDrawContext(currentColor: Color32(0xFF00BCD4)),
        );
        expect(px[10 * 20 + 10], 0xFF00BCD4);
        expect(px[0], 0);
      },
    );

    test(
      'blocks external image URLs by default and allows with opt-in + resolver',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16">
  <image x="0" y="0" width="16" height="16" href="https://example.com/a.png"/>
</svg>''';

        final blocked = FastSvgDocument.parse(svg);
        expect(
          blocked.diagnostics.map((d) => d.code),
          contains(SvgDiagnosticCode.externalRefBlocked),
        );
        expect(blocked.images, isEmpty);

        final allowed = FastSvgDocument.parse(
          svg,
          options: const SvgCompileOptions(allowExternalImageRefs: true),
        );
        expect(allowed.diagnostics, isEmpty);
        expect(allowed.hasExternalImages, isTrue);

        final custom = PixelVectorImage.fromPremultipliedBgra(
          2,
          2,
          Uint32List.fromList([0xFF9C27B0, 0xFF9C27B0, 0xFF9C27B0, 0xFF9C27B0]),
        );
        final px = _renderCpu(
          allowed,
          16,
          16,
          context: FastSvgDrawContext(resolvedImages: {0: custom}),
        );
        expect(px[8 * 16 + 8], 0xFF9C27B0);
      },
    );

    test('enforces maxImageBytes security limit', () {
      final uri = _makeQuadrantPngDataUri();
      final svg =
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
          '<image width="10" height="10" href="$uri"/></svg>';
      final scene = FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(limits: SvgLimits(maxImageBytes: 16)),
      );
      expect(
        scene.diagnostics.map((d) => d.code),
        contains(SvgDiagnosticCode.resourceLimitExceeded),
      );
      expect(scene.images, isEmpty);
    });
  });

  group('<pattern> support', () {
    test('tiles userSpaceOnUse vector pattern across fill and stroke', () {
      const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <defs>
    <pattern id="checker" width="8" height="8" patternUnits="userSpaceOnUse">
      <rect x="0" y="0" width="4" height="4" fill="#FF0000"/>
      <rect x="4" y="4" width="4" height="4" fill="#0000FF"/>
    </pattern>
  </defs>
  <rect x="0" y="0" width="32" height="32" fill="url(#checker)"/>
</svg>''';
      final scene = FastSvgDocument.parse(svg);
      expect(scene.diagnostics, isEmpty);
      expect(scene.patterns.length, 1);

      final px = _renderCpu(scene, 32, 32);
      // Tile (0,0) red at (2,2), blue at (6,6); Tile (2,2) repeats at (18,18) & (22,22).
      expect(px[2 * 32 + 2], 0xFFFF0000);
      expect(px[6 * 32 + 6], 0xFF0000FF);
      expect(px[18 * 32 + 18], 0xFFFF0000);
      expect(px[22 * 32 + 22], 0xFF0000FF);
      expect(px[2 * 32 + 6], 0); // transparent quadrant of tile
    });

    test(
      'supports Figma Image Fill fast-path (<pattern> + <use href="#img">)',
      () {
        final uri = _makeQuadrantPngDataUri();
        // Exact structure Figma exports for an image fill on a rounded rectangle.
        final svg =
            '''
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
     viewBox="0 0 40 40" width="40" height="40">
  <defs>
    <pattern id="pattern0" patternContentUnits="objectBoundingBox" width="1" height="1">
      <use xlink:href="#image0" transform="scale(0.25)"/>
    </pattern>
    <image id="image0" width="4" height="4" xlink:href="$uri" image-rendering="pixelated"/>
  </defs>
  <rect x="4" y="4" width="32" height="32" rx="6" fill="url(#pattern0)"/>
</svg>''';

        final scene = FastSvgDocument.parse(svg);
        expect(scene.diagnostics, isEmpty);
        expect(scene.patterns.length, 1);
        expect(scene.patterns.first.directImage, isNotNull); // Figma fast-path!

        final px = _renderCpu(scene, 40, 40);
        expect(px[0], 0); // outside rect
        expect(px[10 * 40 + 10], 0xFFFF0000); // TL red
        expect(px[10 * 40 + 30], 0xFF00FF00); // TR green
        expect(px[30 * 40 + 10], 0xFF0000FF); // BL blue
        expect(px[30 * 40 + 30], 0xFFFFFF00); // BR yellow
      },
    );

    test('supports pattern href inheritance and detects cycles', () {
      const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
  <defs>
    <pattern id="base" width="10" height="10" patternUnits="userSpaceOnUse">
      <rect width="10" height="10" fill="#00AA00"/>
    </pattern>
    <pattern id="derived" href="#base" patternTransform="translate(2, 2)"/>
    <pattern id="cycA" href="#cycB" width="5" height="5"/>
    <pattern id="cycB" href="#cycA" width="5" height="5"/>
  </defs>
  <rect width="20" height="20" fill="url(#derived)"/>
  <rect width="4" height="4" fill="url(#cycA)"/>
</svg>''';

      final scene = FastSvgDocument.parse(svg);
      expect(
        scene.diagnostics.map((d) => d.code),
        contains(SvgDiagnosticCode.cycleDetected),
      );
      final px = _renderCpu(scene, 20, 20);
      expect(px[10 * 20 + 10], 0xFF00AA00);
    });
  });
}
