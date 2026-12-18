import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

import 'adversarial_svg_test.dart' show pixels, scene;

// Each extra vertex is on a single horizontal edge of a
// contour wholly outside the viewport. Changing the count cannot change ink.
String _pad(String d, int count) {
  final tail = StringBuffer('M2 2H');
  for (var i = 0; i < count - 2; i++) {
    tail.write('${i + 3} ');
  }
  return '$d${tail}V3Z';
}

const _left = 'M0 0H.5V1H0Z';
const _rightReverse = 'M.5 0V1H1V0Z';
const _bow = 'M0 0L1 1H0L1 0Z';

void main() {
  test('one more offscreen vertex cannot change even-odd coverage', () {
    for (final count in [8191, 8192, 8193]) {
      final d = _pad('$_left$_left', count - 8);
      final body = '<path fill-rule="evenodd" d="$d"/>';
      final path = scene(body).geometries.single.flatten();
      expect(path.vertexCount, count);
      expect(pixels(body, w: 1, h: 1).single, 0, reason: '$count vertices');
    }
  });

  test('8192 visible edges cross at a single point', () {
    // 4096 disjoint bow ties in 32 columns. Each has two triangles of
    // base 1/256 and height 1/2. The total area is exactly 8 pixels.
    final d = StringBuffer();
    for (var i = 0; i < 8192; i += 2) {
      final a = i / 256, b = (i + 1) / 256;
      d.write('M$a 0L${32 - a} 1H${32 - b}L$b 0Z');
    }
    final body = '<path fill-rule="evenodd" d="$d"/>';
    expect(scene(body).geometries.single.flatten().vertexCount, 16384);
    final p = pixels(body, w: 32, h: 1);
    // At heights y and 1-y the strips are complementary inside the
    // wedge. For x <= 16 the combined height is x/32. Integrate each
    // column to get (x + 1/2)/32, then mirror the other half. All
    // coverages are below 128, so conversion to alpha leaves them intact.
    final half = [for (var x = 0; x < 16; x++) 8 * x + 4];
    expect(p.map((v) => v >>> 24), [...half, ...half.reversed]);
  });

  for (final native in [false, true]) {
    group('preferNative=$native', () {
      int alpha(String body) =>
          pixels(body, w: 1, h: 1, native: native).single >>> 24;

      test('2050 coincident half-pixels have zero parity', () {
        expect(alpha('<path fill-rule="evenodd" d="${_left * 2050}"/>'), 0);
      });
      test('2050 coincident half-pixels have half nonzero coverage', () {
        expect(alpha('<path d="${_left * 2050}"/>'), 128);
      });
      test('disjoint opposite winding covers the entire pixel', () {
        final d = _pad('$_left$_rightReverse', 8185);
        expect(alpha('<path d="$d"/>'), 255);
      });
      test('self-intersection within one pixel preserves both lobes', () {
        final d = _pad(_bow, 8189);
        expect(alpha('<path d="$d"/>'), 128);
      });
      test('asymmetric crossing at y = 1/3 splits unequal lobes', () {
        // Width is |1/2 - 3y/2|. The two triangles cover 1/12 + 1/3.
        final d = _pad('M0 0L1 1H0L.5 0Z', 8189);
        expect(alpha('<path d="$d"/>'), 107);
      });
      test('reflected gradient measures the union in device space', () {
        // The duplicated contour maps to [1/2, 7/2] x [1/4, 5/4].
        const rect = 'M0 0H1V1H0Z';
        final d = _pad('$rect$rect', 8185);
        final p = pixels(
          '<linearGradient id="g"><stop stop-color="red"/>'
          '<stop offset="1" stop-color="blue"/></linearGradient>'
          '<path transform="translate(3.5 .25) scale(-3 1)" fill="url(#g)" d="$d"/>',
          w: 4,
          h: 2,
          native: native,
        );
        expect(p.map((v) => v >>> 24), [96, 191, 191, 96, 32, 64, 64, 32]);
      });
      test('offscreen edges determine incoming winding across the clip', () {
        const outer = 'M-4 -5H5V6H-4Z';
        const hole = 'M.25 -1V2H.75V-1Z';
        final d = _pad('$outer$hole$hole', 8181);
        expect(alpha('<path d="$d"/>'), 255);
        expect(alpha('<path fill-rule="evenodd" d="$d"/>'), 255);
      });
      test('empty rows separate bands, gaps within a row do not', () {
        const bands = 'M0 0H1V.25H0ZM0 .5H1V.75H0ZM0 3H1V3.25H0Z';
        const d = '$bands${bands}M20000000 2h10v1Z';
        final p = pixels('<path d="$d"/>', w: 1, h: 4, native: native);
        expect(p.map((v) => v >>> 24), [128, 0, 0, 64]);
      });
      test('a clipped sliver at exactly 1.5 coverage units rounds up', () {
        // The edge crosses y=4 at x=1.875 and x=2 at y=3.90625.
        // In pixel (1,3) that gives (1/8)(3/32)/2 = 3/512.
        const d = 'M1.375 4.375L3.375 2.875V5ZM20000000 2h10v1Z';
        final p = pixels('<path d="$d"/>', w: 2, h: 4, native: native);
        expect(p.last >>> 24, 2);
      });
      test('one open contour with repeated turns closes implicitly', () {
        final d = 'M0 0${"H.5V1H0V0" * 2050}';
        expect(alpha('<path d="$d"/>'), 128);
      });
      test('expanded stroke contours share coverage', () {
        final d = 'M0 .5H1' * 2050;
        expect(
          alpha('<path d="$d" fill="none" stroke="black" stroke-width=".5"/>'),
          128,
        );
      });
      test('clip uses winding before the matte is multiplied', () {
        final d = _pad('$_left$_left', 8185);
        final body =
            '<clipPath id="c"><path clip-rule="evenodd" d="$d"/></clipPath>'
            '<rect width="1" height="1" clip-path="url(#c)"/>';
        expect(alpha(body), 0);
      });
      test('mask coverage and paint opacity each apply once', () {
        final d = _pad('$_left$_left', 8185);
        final body =
            '<mask id="m" mask-type="alpha"><path d="$d"/></mask>'
            '<rect width="1" height="1" fill-opacity=".5" mask="url(#m)"/>';
        expect(alpha(body), 64);
      });
      test('small input exhausts split budget in a single pixel', () {
        // 128 horizontal and 128 vertical stripes, each one subpixel
        // wide. Per axis exactly half is ink. The union is 3/4, XOR 1/2.
        final d = StringBuffer();
        for (var i = 0; i < 128; i++) {
          final a = i / 128, b = a + 1 / 256;
          d.write('M$a 0H${b}V1H${a}ZM0 ${a}H1V${b}H0Z');
        }
        final body = '<path d="$d"/>';
        final path = scene(body).geometries.single.flatten();
        expect(path.vertexCount, 1024);
        expect(
          PolygonBoolean.combine(
            PathOp2D.union,
            path,
            PolyPath(),
            PolyPath(),
            PolygonBooleanScratch(),
          ),
          isFalse,
        );
        expect(alpha(body), 191);
        expect(alpha('<path fill-rule="evenodd" d="$d"/>'), 128);
      });
      test('coordinate guard rejection still resolves winding', () {
        const d = '$_left${_left}M20000000 2h10v1Z';
        expect(alpha('<path d="$d"/>'), 128);
      });
    });
  }
}
