import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

/// Encodes straight-alpha RGBA bytes into a valid RFC 2083 PNG using dart:io zlib.
Uint8List _encodeRgbaPng(int width, int height, Uint8List rgba) {
  final raw = BytesBuilder(copy: false);
  for (var y = 0; y < height; y++) {
    raw.addByte(0); // filter type None
    raw.add(Uint8List.sublistView(rgba, y * width * 4, (y + 1) * width * 4));
  }
  final compressed = Uint8List.fromList(zlib.encode(raw.takeBytes()));

  final out = BytesBuilder(copy: false);
  out.add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

  void writeChunk(String type, Uint8List data) {
    final header = ByteData(8);
    header.setUint32(0, data.length, Endian.big);
    for (var i = 0; i < 4; i++) {
      header.setUint8(4 + i, type.codeUnitAt(i));
    }
    final typeAndData = Uint8List(4 + data.length);
    for (var i = 0; i < 4; i++) {
      typeAndData[i] = type.codeUnitAt(i);
    }
    typeAndData.setRange(4, typeAndData.length, data);
    final crc = _crc32(typeAndData);
    final crcBytes = ByteData(4)..setUint32(0, crc, Endian.big);
    out.add(header.buffer.asUint8List());
    out.add(data);
    out.add(crcBytes.buffer.asUint8List());
  }

  final ihdr = ByteData(13)
    ..setUint32(0, width, Endian.big)
    ..setUint32(4, height, Endian.big)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, 6) // RGBA
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);
  writeChunk('IHDR', ihdr.buffer.asUint8List());
  writeChunk('IDAT', compressed);
  writeChunk('IEND', Uint8List(0));
  return out.takeBytes();
}

int _crc32(Uint8List bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc ^= b;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >>> 1) ^ 0xEDB88320 : (crc >>> 1);
    }
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

/// Encodes opaque 24-bit BGR BMP bytes.
Uint8List _encodeRgbBmp(int width, int height, Uint8List rgb) {
  final rowStride = ((width * 3 + 3) ~/ 4) * 4;
  final imgSize = rowStride * height;
  final fileSize = 54 + imgSize;
  final out = Uint8List(fileSize);
  final bd = ByteData.sublistView(out);
  out[0] = 0x42; // 'B'
  out[1] = 0x4D; // 'M'
  bd.setUint32(2, fileSize, Endian.little);
  bd.setUint32(10, 54, Endian.little);
  bd.setUint32(14, 40, Endian.little);
  bd.setInt32(18, width, Endian.little);
  bd.setInt32(22, -height, Endian.little); // top-down
  bd.setUint16(26, 1, Endian.little);
  bd.setUint16(28, 24, Endian.little);
  bd.setUint32(34, imgSize, Endian.little);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final s = (y * width + x) * 3;
      final d = 54 + y * rowStride + x * 3;
      out[d] = rgb[s + 2]; // B
      out[d + 1] = rgb[s + 1]; // G
      out[d + 2] = rgb[s]; // R
    }
  }
  return out;
}

PixelVectorImage _makeQuadrantImage({int size = 4}) {
  final pixels = Uint32List(size * size);
  final half = size ~/ 2;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final int c;
      if (y < half && x < half) {
        c = 0xFFFF0000; // opaque red
      } else if (y < half && x >= half) {
        c = 0xFF00FF00; // opaque green
      } else if (y >= half && x < half) {
        c = 0xFF0000FF; // opaque blue
      } else {
        c = 0x80808000; // 50% translucent yellow (premultiplied)
      }
      pixels[y * size + x] = c;
    }
  }
  return PixelVectorImage.fromPremultipliedBgra(size, size, pixels);
}

Uint32List _render(
  int w,
  int h,
  void Function(VectorCanvas canvas) draw, {
  required bool preferNative,
}) {
  final backend = SoftwareVectorBackend(preferNative: preferNative);
  final surface = PixelBufferSurface(w, h);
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

int _maxChannelDiff(Uint32List a, Uint32List b) {
  var maxDiff = 0;
  for (var i = 0; i < a.length; i++) {
    final pa = a[i], pb = b[i];
    for (var shift = 0; shift <= 24; shift += 8) {
      final d = (((pa >>> shift) & 255) - ((pb >>> shift) & 255)).abs();
      if (d > maxDiff) maxDiff = d;
    }
  }
  return maxDiff;
}

void main() {
  group('PixelVectorImage & mipmaps', () {
    test('fromStraightRgba premultiplies and swizzles to BGRA8888', () {
      final rgba = Uint8List.fromList([
        200, 100, 50, 255, // opaque
        200, 100, 50, 128, // ~50% alpha
        255, 255, 255, 0, // fully transparent
        10, 20, 30, 255, // opaque
      ]);
      final img = PixelVectorImage.fromStraightRgba(2, 2, rgba);
      expect(img.width, 2);
      expect(img.height, 2);
      expect(img.isOpaque, isFalse);
      expect(img.byteSize, 16);
      expect(img.premulBgraPixels[0], 0xFFC86432);
      expect(img.premulBgraPixels[1] >>> 24, 128);
      expect((img.premulBgraPixels[1] >>> 16) & 255, (200 * 128 + 127) ~/ 255);
      expect(img.premulBgraPixels[2], 0);
      expect(img.premulBgraPixels[3], 0xFF0A141E);
    });

    test('lazy mipmap chain averages checkerboard smoothly', () {
      const size = 16;
      final pixels = Uint32List(size * size);
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          pixels[y * size + x] = ((x + y) & 1) == 0 ? 0xFFFFFFFF : 0xFF000000;
        }
      }
      final img = PixelVectorImage.fromPremultipliedBgra(size, size, pixels);
      expect(img.isOpaque, isTrue);
      expect(img.mipLevelCount, 5); // 16 -> 8 -> 4 -> 2 -> 1
      final mip1 = img.mipLevel(1);
      expect(mip1.width, 8);
      expect(mip1.height, 8);
      // Average of 2 white + 2 black pixels = 128 gray.
      expect(mip1.premulBgraPixels[0], 0xFF808080);
      expect(img.mipLevelForScale(0.25).width, 4);
    });
  });

  group('VectorImageDecoder.sniff & NativeVectorImageDecoder', () {
    test('sniffs PNG, JPEG, WebP, GIF, BMP, SVG, and unknown headers', () {
      expect(
        VectorImageDecoder.sniff(
          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        ),
        EncodedImageFormat.png,
      );
      expect(
        VectorImageDecoder.sniff(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0])),
        EncodedImageFormat.jpeg,
      );
      expect(
        VectorImageDecoder.sniff(
          Uint8List.fromList('RIFF\x00\x00\x00\x00WEBP'.codeUnits),
        ),
        EncodedImageFormat.webp,
      );
      expect(
        VectorImageDecoder.sniff(Uint8List.fromList('GIF89a'.codeUnits)),
        EncodedImageFormat.gif,
      );
      expect(
        VectorImageDecoder.sniff(Uint8List.fromList('BM\x00\x00'.codeUnits)),
        EncodedImageFormat.bmp,
      );
      expect(
        VectorImageDecoder.sniff(
          Uint8List.fromList(
            '  <svg xmlns="http://www.w3.org/2000/svg"/>'.codeUnits,
          ),
        ),
        EncodedImageFormat.svg,
      );
      expect(
        VectorImageDecoder.sniff(Uint8List.fromList([1, 2, 3, 4])),
        EncodedImageFormat.unknown,
      );
    });

    test('NativeVectorImageDecoder decodes PNG with alpha and BMP opaque', () {
      const decoder = NativeVectorImageDecoder();
      if (!decoder.isSupported) return;

      final rgba = Uint8List.fromList([
        255, 0, 0, 255, // red opaque
        0, 255, 0, 128, // green 50%
        0, 0, 255, 255, // blue opaque
        255, 255, 255, 0, // transparent
      ]);
      final pngBytes = _encodeRgbaPng(2, 2, rgba);
      final decodedPng = decoder.decode(pngBytes);
      expect(decodedPng, isNotNull);
      expect(decodedPng!.width, 2);
      expect(decodedPng.height, 2);
      expect(decodedPng.isOpaque, isFalse);
      expect(decodedPng.premulBgraPixels[0], 0xFFFF0000);
      expect(decodedPng.premulBgraPixels[1], 0x80008000);
      expect(decodedPng.premulBgraPixels[2], 0xFF0000FF);
      expect(decodedPng.premulBgraPixels[3], 0x00000000);

      // Enforces maxDimension & maxPixels budgets BEFORE decoding.
      expect(
        decoder.decode(
          pngBytes,
          options: const ImageDecodeOptions(maxDimension: 1),
        ),
        isNull,
      );
      expect(
        decoder.decode(
          pngBytes,
          options: const ImageDecodeOptions(maxPixels: 3),
        ),
        isNull,
      );

      // Opaque 24-bit BMP (exercises NEON 16-pixel RGB->BGRA swizzle on ARM64).
      const bmpW = 20, bmpH = 2;
      final rgb = Uint8List(bmpW * bmpH * 3);
      for (var i = 0; i < bmpW * bmpH; i++) {
        rgb[i * 3] = (i * 7) & 255;
        rgb[i * 3 + 1] = (i * 13) & 255;
        rgb[i * 3 + 2] = (i * 19) & 255;
      }
      final bmpBytes = _encodeRgbBmp(bmpW, bmpH, rgb);
      final decodedBmp = decoder.decode(bmpBytes);
      expect(decodedBmp, isNotNull);
      expect(decodedBmp!.width, bmpW);
      expect(decodedBmp.height, bmpH);
      expect(decodedBmp.isOpaque, isTrue);
      for (var i = 0; i < bmpW * bmpH; i++) {
        final expected =
            0xFF000000 |
            (rgb[i * 3] << 16) |
            (rgb[i * 3 + 1] << 8) |
            rgb[i * 3 + 2];
        expect(decodedBmp.premulBgraPixels[i], expected);
      }
    });
  });

  group('SoftwareVectorCanvas drawImageRect & VectorImageShader', () {
    test(
      '1:1 blit, sub-rect crop, opacity, and blend mode match native vs Dart',
      () {
        final img = _makeQuadrantImage(size: 8);
        void draw(VectorCanvas c) {
          c.drawRect(
            const Rect2D.fromLTWH(0, 0, 24, 24),
            VectorPaint()..color = const Color32(0xFF406080),
          );
          // 1:1 full blit
          c.drawImage(img, const Offset2D(2, 2), VectorPaint());
          // Sub-rect crop (green top-right quadrant only) with 50% opacity
          c.drawImageRect(
            img,
            const Rect2D.fromLTWH(4, 0, 4, 4),
            const Rect2D.fromLTWH(14, 4, 4, 4),
            VectorPaint()..color = const Color32(0x80FFFFFF),
          );
          // BlendMode.multiply 1:1 blit
          c.drawImageRect(
            img,
            const Rect2D.fromLTWH(0, 0, 8, 8),
            const Rect2D.fromLTWH(12, 12, 8, 8),
            VectorPaint()..blendMode = BlendMode2D.multiply,
          );
        }

        final nativePx = _render(24, 24, draw, preferNative: true);
        final dartPx = _render(24, 24, draw, preferNative: false);
        expect(_maxChannelDiff(nativePx, dartPx), lessThanOrEqualTo(1));

        // Verify exact opaque red pixel at (2, 2) and green blended over bg at (15, 5).
        expect(nativePx[2 * 24 + 2], 0xFFFF0000);
        final greenBlend = nativePx[5 * 24 + 15];
        expect((greenBlend >>> 8) & 255, greaterThan(150));
      },
    );

    test(
      'rotated drawImageRect with clipPath matches C11 SIMD vs Dart SWAR',
      () {
        final img = _makeQuadrantImage(size: 8);
        void draw(VectorCanvas c) {
          c.save();
          final clip = c.paths.create()
            ..arcTo(
              const Rect2D.fromLTWH(4, 4, 40, 40),
              0,
              math.pi * 1.999,
              true,
            )
            ..close();
          c.clipPath(clip);
          c.translate(24, 24);
          final ca = math.cos(0.55), sa = math.sin(0.55);
          c.transform(Affine2D(ca, sa, -sa, ca, 0, 0));
          c.drawImageRect(
            img,
            const Rect2D.fromLTWH(0, 0, 8, 8),
            const Rect2D.fromLTWH(-14, -14, 28, 28),
            VectorPaint()..filterQuality = FilterQuality2D.low,
          );
          c.restore();
        }

        final nativePx = _render(48, 48, draw, preferNative: true);
        final dartPx = _render(48, 48, draw, preferNative: false);
        expect(_maxChannelDiff(nativePx, dartPx), lessThanOrEqualTo(1));
        // Corners outside circular clip must stay transparent.
        expect(nativePx[0], 0);
        expect(nativePx[47 * 48 + 47], 0);
      },
    );

    test(
      'VectorImageShader supports all 4 TileMode2Ds and matches native vs Dart',
      () {
        final img = _makeQuadrantImage(size: 4);
        for (final tileMode in TileMode2D.values) {
          for (final quality in [FilterQuality2D.none, FilterQuality2D.low]) {
            void draw(VectorCanvas c) {
              final paint = VectorPaint()
                ..color = const Color32(0xCCFFFFFF)
                ..shader = VectorImageShader(
                  img,
                  tileX: tileMode,
                  tileY: tileMode,
                  filterQuality: quality,
                  transform: const Affine2D(1.5, 0.25, -0.25, 1.5, 10, 10),
                );
              c.drawRect(const Rect2D.fromLTWH(0, 0, 32, 32), paint);
            }

            final nativePx = _render(32, 32, draw, preferNative: true);
            final dartPx = _render(32, 32, draw, preferNative: false);
            expect(
              _maxChannelDiff(nativePx, dartPx),
              lessThanOrEqualTo(1),
              reason: 'Mismatch for tileMode=$tileMode quality=$quality',
            );

            if (tileMode == TileMode2D.decal) {
              // Far corner outside [10..16] should be completely transparent.
              expect(nativePx[0], 0);
            } else {
              // Non-decal modes fill the entire rect.
              expect(nativePx[0] >>> 24, greaterThan(0));
            }
          }
        }
      },
    );

    test(
      'VectorCommandRecorder.portable replays drawImageRect and VectorImageShader',
      () {
        final img = _makeQuadrantImage(size: 4);
        final rec = VectorCommandRecorder.portable();
        rec.drawImage(img, const Offset2D(2, 2), VectorPaint());
        rec.drawRect(
          const Rect2D.fromLTWH(10, 2, 12, 12),
          VectorPaint()
            ..shader = VectorImageShader(
              img,
              tileX: TileMode2D.repeat,
              tileY: TileMode2D.repeat,
              filterQuality: FilterQuality2D.none,
            ),
        );

        final direct = _render(
          24,
          16,
          (c) => rec.replay(c),
          preferNative: true,
        );
        expect(direct[2 * 24 + 2], 0xFFFF0000);
        expect(
          direct[2 * 24 + 12],
          0xFF0000FF,
        ); // (12%4=0, 2%4=2) -> blue quadrant
        expect(
          direct[4 * 24 + 12],
          0xFFFF0000,
        ); // (12%4=0, 4%4=0) -> repeated red tile!
        rec.dispose();
      },
    );

    test('extreme image shader scale does not overflow native sampling', () {
      final img = _makeQuadrantImage(size: 4);
      final px = _render(16, 16, (c) {
        c.drawRect(
          const Rect2D.fromLTWH(0, 0, 16, 16),
          VectorPaint()
            ..shader = VectorImageShader(
              img,
              tileX: TileMode2D.repeat,
              tileY: TileMode2D.mirror,
              transform: const Affine2D(1e-12, 0, 0, 1e-12, 0, 0),
            ),
        );
      }, preferNative: true);
      expect(px.length, 256);
    });

    test('renderOffscreenImage unwinds stack and clips cleanly on throw', () {
      final backend = SoftwareVectorBackend();
      final surface = PixelBufferSurface(16, 16);
      final canvas = backend.openCanvas(surface);
      try {
        expect(
          () => canvas.renderOffscreenImage(8, 8, (c) {
            c.saveLayer(const Rect2D.fromLTWH(0, 0, 8, 8), VectorPaint());
            c.clipRect(const Rect2D.fromLTWH(1, 1, 4, 4));
            throw StateError('boom');
          }),
          throwsStateError,
        );
        // Outer canvas must still draw cleanly after inner throw.
        canvas.drawRect(
          const Rect2D.fromLTWH(0, 0, 16, 16),
          VectorPaint()..color = const Color32(0xFF00FF00),
        );
        expect(surface.buffer.typedList[0], 0xFF00FF00);
      } finally {
        canvas.dispose();
        surface.dispose();
        backend.dispose();
      }
    });
  });
}
