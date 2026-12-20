import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

const _w = 43, _h = 37, _stride = 49;
const _guard = 0xffff00ff;
final _red = VectorPaint()..color = const Color32(0xffff0000);

Uint32List _render(bool native, VectorDraw draw) {
  final backend = SoftwareVectorBackend(preferNative: native);
  final surface = PixelBufferSurface(_w, _h, rowStride: _stride);
  final canvas = backend.openCanvas(surface);
  try {
    final pixels = surface.buffer.typedList;
    for (var i = _w; i < pixels.length; i += _stride) {
      pixels.fillRange(i, i + _stride - _w, _guard);
    }
    draw(canvas);
    for (var i = _w; i < pixels.length; i += _stride) {
      expect(pixels.getRange(i, i + _stride - _w), everyElement(_guard));
    }
    return Uint32List.fromList(pixels);
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}

// Independent discrete Gaussian response of one red pixel, including
// rounding between horizontal and vertical passes and transparent borders.
int _impulse(int d, double sigma, int value, int limit) {
  if (sigma == 0) return d == 0 ? value : 0;
  final r = math.min(limit, (3 * sigma).ceil());
  if (d.abs() > r) return 0;
  double weight(int i) => math.exp(-.5 * i * i / (sigma * sigma));
  var sum = 1.0;
  for (var i = 1; i <= r; i++) {
    sum += 2 * weight(i);
  }
  return (value * weight(d) / sum).round();
}

void main() {
  test('alpha blur matches RGBA across halos, padding and scalar tails', () {
    final backend = SoftwareVectorBackend(preferNative: false);
    final alpha = PixelBufferSurface(_w, _h, rowStride: _stride);
    final rgba = PixelBufferSurface(_w, _h, rowStride: _stride);
    final canvas = backend.openCanvas(alpha);
    addTearDown(backend.dispose);
    addTearDown(alpha.dispose);
    addTearDown(rgba.dispose);
    addTearDown(canvas.dispose);
    final mask = alpha.buffer.typedList, color = rgba.buffer.typedList;
    for (final (sx, sy) in [
      (1.2, 1.2),
      (1.1, 1.3),
      (0.0, 2.0),
      (2.0, 0.0),
      (16.0, 3.0),
    ]) {
      for (var y = 0; y < _h; y++) {
        for (var x = 0; x < _stride; x++) {
          final i = y * _stride + x;
          final a = x < 3 || x > 37 || y < 5 || y > 23 ? 0 : i % 256;
          mask[i] = x < _w ? a << 24 : _guard;
          color[i] = x < _w ? a * 0x01010101 : _guard;
        }
      }
      expect(
        canvas.blurScratchSurface(alpha, sx, sy),
        canvas.blurScratchSurface(rgba, sx, sy),
      );
      for (var i = 0; i < mask.length; i++) {
        expect(mask[i], i % _stride < _w ? color[i] & 0xff000000 : _guard);
      }
    }
  });

  for (final native in [false, true]) {
    group('native=$native', () {
      test(
        'nested cropped layers preserve transformed gradients and clips',
        () {
          Uint32List render(bool bounded) => _render(native, (c) {
            c.save();
            c.clipRect(const Rect2D.fromLTWH(8.5, 5.5, 25, 22));
            c.transform(const Affine2D(0, 1, -1, 0, 36, 4));
            c.saveLayer(
              bounded ? const Rect2D.fromLTWH(1, 2, 24, 27) : null,
              VectorPaint()..color = const Color32(0x9fffffff),
            );
            c.clipRect(const Rect2D.fromLTWH(4.25, 6, 17, 16.5));
            c.clipRect(const Rect2D.fromLTWH(2, 8.25, 20, 16));
            c.saveLayer(
              bounded ? const Rect2D.fromLTWH(3, 7, 20, 17) : null,
              VectorPaint(),
            );
            c.drawRect(
              const Rect2D.fromLTWH(2, 5, 22, 20),
              VectorPaint()
                ..shader = VectorGradient.linear(
                  Offset2D.zero,
                  const Offset2D(20, 12),
                  [const Color32(0xffff0000), const Color32(0xff0000ff)],
                  [0, 1],
                ),
            );
            c.restore();
            c.restore();
            c.restore();
            c.drawRect(const Rect2D.fromLTWH(0, 0, 1, 1), _red);
          });
          final actual = render(true);
          expect(actual, orderedEquals(render(false)));
          expect(actual.first, 0xffff0000);
          expect(actual[14 * _stride + 20], isNonZero);
          expect(actual[6 * _stride + 10], 0);
        },
      );

      test('empty and reused layers never leak stale pixels', () {
        const box = Rect2D.fromLTWH(5, 8, 9, 6);
        final pixels = _render(native, (c) {
          c.saveLayer(box, VectorPaint());
          c.drawRect(box, _red);
          c.restore();
          c.saveLayer(const Rect2D.fromLTWH(25, 18, 9, 6), VectorPaint());
          c.drawRect(const Rect2D.fromLTWH(26, 19, 1, 1), _red);
          c.restore();
          c.saveLayer(Rect2D.zero, VectorPaint());
          c.drawRect(box, _red);
          c.restore();
          c.save();
          c.clipRect(Rect2D.zero);
          c.saveBlurLayer(null, 2, 2);
          c.drawRect(box, _red);
          c.restore();
          c.restore();
        });
        expect(pixels.where((p) => p == 0xffff0000), hasLength(55));
        expect(pixels[19 * _stride + 26], 0xffff0000);
        expect(pixels[19 * _stride + 27], 0);
      });

      test('transparent pixels in a dstIn layer still clear the parent', () {
        final pixels = _render(native, (c) {
          c.drawRect(const Rect2D.fromLTWH(0, 0, 40, 30), _red);
          c.saveLayer(
            const Rect2D.fromLTWH(6, 7, 9, 8),
            VectorPaint()..blendMode = BlendMode2D.dstIn,
          );
          c.drawRect(const Rect2D.fromLTWH(8, 9, 3, 2), _red);
          c.restore();
        });
        expect(pixels[7 * _stride + 6], 0);
        expect(pixels[9 * _stride + 8], 0xffff0000);
        expect(pixels[9 * _stride + 15], 0xffff0000);
      });

      test(
        'bounded blur includes halo and preserves kernel weights at edges',
        () {
          for (final (cx, cy, sx, sy) in [
            (16, 14, 1.0, 1.5),
            (0, 0, 1.5, 0.0),
            (0, 0, 16.0, 0.0),
            (42, 36, 0.0, 2.0),
            (8, 2, .8, 1.0),
            (20, 20, 0.0, 0.0),
          ]) {
            final box = Rect2D.fromLTWH(cx.toDouble(), cy.toDouble(), 1, 1);
            Uint32List render(Rect2D? bounds) => _render(native, (c) {
              c.applyBlur(bounds, sx, sy, (layer) => layer.drawRect(box, _red));
            });
            final actual = render(box);
            expect(actual, orderedEquals(render(null)));
            for (var y = 0; y < _h; y++) {
              for (var x = 0; x < _w; x++) {
                final v = _impulse(
                  y - cy,
                  sy,
                  _impulse(x - cx, sx, 255, _w),
                  _h,
                );
                expect(
                  actual[y * _stride + x],
                  v * 0x1010000,
                  reason: '($x,$y) from ($cx,$cy)',
                );
              }
            }
          }
        },
      );

      test('reused blur scratch excludes previous rows and columns', () {
        const large = Rect2D.fromLTWH(2, 2, 15, 12);
        const small = Rect2D.fromLTWH(28, 21, 6, 5);
        Uint32List render(bool warm) => _render(native, (c) {
          if (warm) {
            c.applyBlur(large, 2, 2, (l) => l.drawRect(large, _red));
          }
          c.applyBlur(small, 1, 1, (l) {
            l.drawRect(const Rect2D.fromLTWH(28, 21, 2, 1), _red);
            l.drawRect(const Rect2D.fromLTWH(32, 25, 2, 1), _red);
          });
        });
        final warm = render(true), fresh = render(false);
        expect(
          warm.skip(20 * _stride),
          orderedEquals(fresh.skip(20 * _stride)),
        );
        expect(warm[21 * _stride + 28], isNonZero);
        expect(warm[25 * _stride + 33], isNonZero);
      });

      test('nested blur reads beyond a parent layer and its clip', () {
        const window = Rect2D.fromLTWH(12, 6, 9, 9);
        for (final box in const [
          Rect2D.fromLTWH(11, 10, 1, 1),
          Rect2D.fromLTWH(21, 15, 1, 1),
        ]) {
          Uint32List render(Rect2D? parent, Rect2D? blur) =>
              _render(native, (c) {
                c.clipRect(window);
                c.saveLayer(parent, VectorPaint());
                c.applyBlur(blur, 1, 1, (l) => l.drawRect(box, _red));
                c.restore();
              });
          final expected = render(null, null);
          expect(expected.where((p) => p != _guard && p != 0), isNotEmpty);
          expect(render(window, null), orderedEquals(expected));
          expect(render(window, box), orderedEquals(expected));
        }
      });
    });
  }
}
