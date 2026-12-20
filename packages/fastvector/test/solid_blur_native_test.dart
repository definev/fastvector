@TestOn('vm')
library;

import 'dart:typed_data';

import 'package:fastvector/kernels.dart';
import 'package:test/test.dart';

void main() {
  test('opaque edge blending matches spans for every coverage', () {
    final workspace = NativeCoverageWorkspace.tryCreate()!;
    final spans = NativeSpansBuffer(64);
    addTearDown(workspace.dispose);
    addTearDown(spans.dispose);
    final starts = Int32List(1);
    final ends = Int32List.fromList([4]);
    final y = Float32List.fromList([0, 0, 1, 1]);
    for (final width in [17, 79]) {
      final direct = NativePixelBuffer(width);
      final reference = NativePixelBuffer(width);
      addTearDown(direct.dispose);
      addTearDown(reference.dispose);
      for (var i = 0; i <= 256; i++) {
        final x = Float32List.fromList([
          i / 256,
          width - i / 256,
          width - i / 256,
          i / 256,
        ]);
        for (final bg in [0, 0x81402107, 0xffffffff]) {
          int render(NativePixelBuffer dst, NativeSpansBuffer? out) {
            dst.typedList.fillRange(0, width, bg);
            return workspace.rasterSolid(
              x,
              y,
              starts,
              ends,
              4,
              1,
              false,
              0,
              0,
              width,
              1,
              out,
              dst,
              0,
              0,
              width,
              0xfffe1281,
            );
          }

          expect(render(direct, null), 0);
          expect(render(reference, spans), greaterThan(0));
          expect(
            direct.typedList,
            orderedEquals(reference.typedList),
            reason: 'width=$width offset=$i bg=$bg',
          );
        }
      }
    }
  });

  test('native blur respects odd row sizes, sparse tails and padding', () {
    const width = 93, height = 81, stride = 99;
    final pixels = NativePixelBuffer(stride * height);
    addTearDown(pixels.dispose);
    final data = pixels.typedList;
    const guard = 0xffabcdef;
    for (final (sx, sy) in [
      (0.0, 3.0),
      (3.0, 0.0),
      (3.0, 3.0),
      (1.0, 3.0),
      (3.0, 1.0),
      (1.0, 1.0),
    ]) {
      for (final color in [0xff000000, 0xff008080]) {
        data.fillRange(0, data.length, 0);
        for (var y = 0; y < height; y++) {
          data.fillRange(y * stride + width, (y + 1) * stride, guard);
        }
        (int, int, int, int)? blur() => nativeBlurSurface(
          pixels,
          width,
          height,
          stride,
          sx,
          sy,
          width,
          height,
        );
        expect(blur(), (0, 0, 0, 0));
        // First establish the widest row, then put the only RGB values
        // on narrower rows. Both axes exceed the box filter threshold.
        data[10 * stride + 16] = data[10 * stride + 82] = 0xff000000;
        for (var y = 20; y < 71; y++) {
          data.fillRange(y * stride + 24, y * stride + 76, color);
        }
        final rx = (3 * sx).ceil(), ry = (3 * sy).ceil();
        expect(blur(), (16 - rx, 10 - ry, 83 + rx, 71 + ry));
        expect(data[44 * stride + 50], color);
        for (var y = 0; y < height; y++) {
          expect(
            data.getRange(y * stride + width, (y + 1) * stride),
            everyElement(guard),
          );
        }
      }
    }
  });
}
