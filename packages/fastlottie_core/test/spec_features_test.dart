import 'dart:convert';
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:test/test.dart';

Map<String, dynamic> _ks({
  Object p = const [0, 0],
  Object a = const [0, 0],
  Object s = const [100, 100],
  Object r = 0,
  Object o = 100,
}) => {
  'p': p is Map ? p : {'a': 0, 'k': p},
  'a': a is Map ? a : {'a': 0, 'k': a},
  's': s is Map ? s : {'a': 0, 'k': s},
  'r': r is Map ? r : {'a': 0, 'k': r},
  'o': o is Map ? o : {'a': 0, 'k': o},
};

Map<String, dynamic> _rectShape(
  double w,
  double h,
  List<double> rgb, {
  List<double> pos = const [0, 0],
  List<Map<String, dynamic>> extra = const [],
}) => {
  'ty': 'gr',
  'it': [
    {
      'ty': 'rc',
      'p': {'a': 0, 'k': pos},
      's': {
        'a': 0,
        'k': [w, h],
      },
      'r': {'a': 0, 'k': 0},
    },
    ...extra,
    {
      'ty': 'fl',
      'c': {'a': 0, 'k': rgb},
      'o': {'a': 0, 'k': 100},
      'r': 1,
    },
    {'ty': 'tr', ..._ks()},
  ],
};

Map<String, dynamic> _doc(
  List<Map<String, dynamic>> layers, {
  int w = 64,
  int h = 64,
  int op = 60,
  List<Map<String, dynamic>>? markers,
}) => {
  'v': '5.12.2',
  'fr': 60,
  'ip': 0,
  'op': op,
  'w': w,
  'h': h,
  'markers': ?markers,
  'layers': layers,
};

Uint32List _render(
  Map<String, dynamic> doc, {
  double frame = 0,
  int w = 64,
  int h = 64,
  bool preferNative = true,
}) {
  final scene = LottieScene.fromBytes(
    Uint8List.fromList(utf8.encode(jsonEncode(doc))),
  );
  final session = LottieSoftwareSession(
    scene,
    pixelWidth: w,
    pixelHeight: h,
    preferNative: preferNative,
  );
  try {
    return Uint32List.fromList(session.renderFrame(frame));
  } finally {
    session.dispose();
    scene.dispose();
  }
}

void main() {
  group('Arbitrary track matte (tp)', () {
    test('links non-adjacent hidden matte source shared by two layers', () {
      // Layer 10 (hidden matte at x=0..32) masks both layer 1 (red) and layer 2 (blue)
      // even though layer 99 sits between them.
      final doc = _doc([
        {
          'ind': 1,
          'ty': 4,
          'tt': 1,
          'tp': 10,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [32, 16]),
          'shapes': [
            _rectShape(64, 16, [1, 0, 0]),
          ],
        },
        {
          'ind': 99,
          'ty': 4,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [50, 56]),
          'shapes': [
            _rectShape(8, 8, [0, 1, 0]),
          ],
        },
        {
          'ind': 2,
          'ty': 4,
          'tt': 1,
          'tp': 10,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [32, 40]),
          'shapes': [
            _rectShape(64, 16, [0, 0, 1]),
          ],
        },
        {
          'ind': 10,
          'ty': 4,
          'hd': true,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [16, 32]),
          'shapes': [
            _rectShape(32, 64, [1, 1, 1]),
          ],
        },
      ]);

      final px = _render(doc);
      // Red layer visible on left (x=10, y=16), clipped on right (x=50, y=16).
      expect(px[16 * 64 + 10], 0xFFFF0000);
      expect(px[16 * 64 + 50], 0);
      // Blue layer visible on left (x=10, y=40), clipped on right (x=50, y=40).
      expect(px[40 * 64 + 10], 0xFF0000FF);
      expect(px[40 * 64 + 50], 0);
      // Hidden matte source itself is not drawn at (x=10, y=56).
      expect(px[56 * 64 + 10], 0);
      // Unrelated green layer draws normally at (x=50, y=56).
      expect(px[56 * 64 + 50], 0xFF00FF00);
    });

    test('rejects missing or self-referencing tp target', () {
      final missing = _doc([
        {
          'ind': 1,
          'ty': 4,
          'tt': 1,
          'tp': 77,
          'ip': 0,
          'op': 60,
          'ks': _ks(),
          'shapes': [
            _rectShape(10, 10, [1, 0, 0]),
          ],
        },
      ]);
      expect(
        () => LottieScene.compile(missing, const FastLottieOptions()),
        throwsFormatException,
      );

      final selfRef = _doc([
        {
          'ind': 5,
          'ty': 4,
          'tt': 1,
          'tp': 5,
          'ip': 0,
          'op': 60,
          'ks': _ks(),
          'shapes': [
            _rectShape(10, 10, [1, 0, 0]),
          ],
        },
      ]);
      expect(
        () => LottieScene.compile(selfRef, const FastLottieOptions()),
        throwsFormatException,
      );
    });
  });

  group('Auto-Orient along path (ao: 1)', () {
    test('rotates elongated bar to align with vertical motion tangent', () {
      // Horizontal bar 24x4 moving straight DOWN from (32, 10) to (32, 54).
      // With ao: 1, tangent is +90 deg -> bar becomes vertical (4x24) centered at (32, 32).
      final doc = _doc([
        {
          'ind': 1,
          'ty': 4,
          'ao': 1,
          'ip': 0,
          'op': 60,
          'ks': _ks(
            p: {
              'a': 1,
              'k': [
                {
                  't': 0,
                  's': [32, 10],
                  'e': [32, 54],
                },
                {
                  't': 60,
                  's': [32, 54],
                },
              ],
            },
          ),
          'shapes': [
            _rectShape(24, 4, [1, 0, 0]),
          ],
        },
      ]);

      final nat = _render(doc, frame: 30, preferNative: true);
      final dart = _render(doc, frame: 30, preferNative: false);
      expect(nat, orderedEquals(dart));
      // Vertically oriented at center (32, 32): painted at (32, 24) and (32, 40),
      // NOT painted horizontally at (22, 32) or (42, 32).
      expect(nat[24 * 64 + 32], 0xFFFF0000);
      expect(nat[40 * 64 + 32], 0xFFFF0000);
      expect(nat[32 * 64 + 22], 0);
      expect(nat[32 * 64 + 42], 0);
    });
  });

  group('Gaussian Blur (ef.ty: 29) and Drop Shadow (ef.ty: 25 & sy.ty: 1)', () {
    test('Gaussian Blur expands soft halo outside sharp rect bounds with C vs Dart parity', () {
      final doc = _doc([
        {
          'ind': 1,
          'ty': 4,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [32, 32]),
          'ef': [
            {
              'ty': 29,
              'nm': 'Gaussian Blur',
              'mn': 'ADBE Gaussian Blur 2',
              'en': 1,
              'ef': [
                {
                  'ty': 0,
                  'nm': 'Blurriness',
                  'mn': 'ADBE Gaussian Blur 2-0001',
                  'v': {'a': 0, 'k': 8},
                },
                {
                  'ty': 7,
                  'nm': 'Blur Dimensions',
                  'mn': 'ADBE Gaussian Blur 2-0002',
                  'v': {'a': 0, 'k': 1},
                },
              ],
            },
          ],
          'shapes': [
            _rectShape(16, 16, [1, 0, 0]),
          ],
        },
      ]);

      final nat = _render(doc, preferNative: true);
      final dart = _render(doc, preferNative: false);
      // Native SIMD blur and Dart blur match within 1 LSB.
      var maxDiff = 0;
      for (var i = 0; i < nat.length; i++) {
        for (var sh = 0; sh < 32; sh += 8) {
          final d = (((nat[i] >>> sh) & 0xFF) - ((dart[i] >>> sh) & 0xFF))
              .abs();
          if (d > maxDiff) maxDiff = d;
        }
      }
      expect(maxDiff, lessThanOrEqualTo(1));
      // Center is red; halo pixel 3px outside [24..40] (at x=43, y=32) has partial alpha.
      expect(nat[32 * 64 + 32] >>> 24, greaterThan(180));
      final haloAlpha = nat[32 * 64 + 43] >>> 24;
      expect(haloAlpha, greaterThan(5));
      expect(haloAlpha, lessThan(200));
    });

    test('Drop Shadow effect (ef.ty: 25) and layer style (sy.ty: 1) cast offset shadow behind content', () {
      // 16x16 white square at (24, 24) with blue drop shadow 10px right (direction=90 deg).
      final docEf = _doc([
        {
          'ind': 1,
          'ty': 4,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [24, 24]),
          'ef': [
            {
              'ty': 25,
              'nm': 'Drop Shadow',
              'mn': 'ADBE Drop Shadow',
              'en': 1,
              'ef': [
                {
                  'ty': 2,
                  'nm': 'Shadow Color',
                  'v': {
                    'a': 0,
                    'k': [0, 0, 1],
                  },
                },
                {
                  'ty': 0,
                  'nm': 'Opacity',
                  'v': {'a': 0, 'k': 255},
                },
                {
                  'ty': 0,
                  'nm': 'Direction',
                  'v': {'a': 0, 'k': 90},
                },
                {
                  'ty': 0,
                  'nm': 'Distance',
                  'v': {'a': 0, 'k': 10},
                },
                {
                  'ty': 0,
                  'nm': 'Softness',
                  'v': {'a': 0, 'k': 0},
                },
              ],
            },
          ],
          'shapes': [
            _rectShape(16, 16, [1, 1, 1]),
          ],
        },
      ]);

      final pxEf = _render(docEf);
      // Foreground white square at (24, 24).
      expect(pxEf[24 * 64 + 24], 0xFFFFFFFF);
      // Blue shadow shifted +10px right -> at (36, 24), outside white square [16..32].
      expect(pxEf[24 * 64 + 36], 0xFF0000FF);
      // Left side (12, 24) remains empty.
      expect(pxEf[24 * 64 + 12], 0);

      // Layer style sy.ty: 1 (angle=180 deg -> dx = -cos(180)*10 = +10, dy = 0).
      final docSy = _doc([
        {
          'ind': 1,
          'ty': 4,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [24, 24]),
          'sy': [
            {
              'ty': 1,
              'c': {
                'a': 0,
                'k': [0, 1, 0],
              },
              'o': {'a': 0, 'k': 100},
              'a': {'a': 0, 'k': 180},
              'd': {'a': 0, 'k': 10},
              's': {'a': 0, 'k': 0},
            },
          ],
          'shapes': [
            _rectShape(16, 16, [1, 1, 1]),
          ],
        },
      ]);
      final pxSy = _render(docSy);
      expect(pxSy[24 * 64 + 24], 0xFFFFFFFF);
      expect(pxSy[24 * 64 + 36], 0xFF00FF00);
    });
  });

  group('Animated Repeater (rp)', () {
    test('animates copy count and fractional offset across frames', () {
      // 8x8 red square repeated horizontally by +12px per copy, copies animating 1 -> 4.
      final doc = _doc([
        {
          'ind': 1,
          'ty': 4,
          'ip': 0,
          'op': 60,
          'ks': _ks(p: [10, 32]),
          'shapes': [
            {
              'ty': 'gr',
              'it': [
                {
                  'ty': 'rc',
                  'p': {
                    'a': 0,
                    'k': [0, 0],
                  },
                  's': {
                    'a': 0,
                    'k': [8, 8],
                  },
                  'r': {'a': 0, 'k': 0},
                },
                {
                  'ty': 'fl',
                  'c': {
                    'a': 0,
                    'k': [1, 0, 0],
                  },
                  'o': {'a': 0, 'k': 100},
                  'r': 1,
                },
                {
                  'ty': 'rp',
                  'm': 1,
                  'c': {
                    'a': 1,
                    'k': [
                      {
                        't': 0,
                        's': [1],
                        'e': [4],
                      },
                      {
                        't': 60,
                        's': [4],
                      },
                    ],
                  },
                  'o': {'a': 0, 'k': 0.5}, // fractional offset -> +6px shift
                  'tr': {
                    'a': {
                      'a': 0,
                      'k': [0, 0],
                    },
                    'p': {
                      'a': 0,
                      'k': [12, 0],
                    },
                    's': {
                      'a': 0,
                      'k': [100, 100],
                    },
                    'r': {'a': 0, 'k': 0},
                    'so': {'a': 0, 'k': 100},
                    'eo': {'a': 0, 'k': 100},
                  },
                },
                {'ty': 'tr', ..._ks()},
              ],
            },
          ],
        },
      ]);

      // Frame 0: 1 copy at x = 10 + 0.5*12 = 16.
      final f0 = _render(doc, frame: 0);
      expect(f0[32 * 64 + 16], 0xFFFF0000);
      expect(f0[32 * 64 + 28], 0);
      expect(f0[32 * 64 + 52], 0);

      // Frame 60 (evaluated at 59.9): 4 copies at x = 16, 28, 40, 52.
      final fEnd = _render(doc, frame: 59.9);
      expect(fEnd[32 * 64 + 16], 0xFFFF0000);
      expect(fEnd[32 * 64 + 28], 0xFFFF0000);
      expect(fEnd[32 * 64 + 40], 0xFFFF0000);
      expect(fEnd[32 * 64 + 52], 0xFFFF0000);
    });
  });

  group('Offset Path (op)', () {
    test(
      'expands and shrinks rectangles, ellipses, and custom Bezier polygons',
      () {
        // 16x16 square at (32, 32) expanded by +8 -> becomes 32x32 ([16..48]).
        final rectExpand = _doc([
          {
            'ind': 1,
            'ty': 4,
            'ip': 0,
            'op': 60,
            'ks': _ks(p: [32, 32]),
            'shapes': [
              _rectShape(
                16,
                16,
                [0, 1, 0],
                extra: [
                  {
                    'ty': 'op',
                    'a': {'a': 0, 'k': 8},
                    'lj': 1,
                    'ml': {'a': 0, 'k': 4},
                  },
                ],
              ),
            ],
          },
        ]);
        final pxExp = _render(rectExpand);
        // Original square stopped at x=40; expanded reaches x=48 -> x=45 must be green, x=52 empty.
        expect(pxExp[32 * 64 + 45], 0xFF00FF00);
        expect(pxExp[32 * 64 + 52], 0);

        // Bezier square 20x20 ([22..42]) shrunk by -4 -> [26..38].
        final bezShrink = _doc([
          {
            'ind': 1,
            'ty': 4,
            'ip': 0,
            'op': 60,
            'ks': _ks(),
            'shapes': [
              {
                'ty': 'gr',
                'it': [
                  {
                    'ty': 'sh',
                    'ks': {
                      'a': 0,
                      'k': {
                        'c': true,
                        'v': [
                          [22, 22],
                          [42, 22],
                          [42, 42],
                          [22, 42],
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
                  },
                  {
                    'ty': 'op',
                    'a': {'a': 0, 'k': -4},
                    'lj': 1,
                    'ml': {'a': 0, 'k': 4},
                  },
                  {
                    'ty': 'fl',
                    'c': {
                      'a': 0,
                      'k': [0, 0, 1],
                    },
                    'o': {'a': 0, 'k': 100},
                    'r': 1,
                  },
                  {'ty': 'tr', ..._ks()},
                ],
              },
            ],
          },
        ]);
        final pxShr = _render(bezShrink);
        expect(pxShr[32 * 64 + 32], 0xFF0000FF);
        expect(pxShr[32 * 64 + 24], 0);
        expect(pxShr[32 * 64 + 40], 0);
      },
    );
  });

  group('Timeline Markers (markers)', () {
    test('parses markers identically in streaming and DOM compilers and preserves across fork', () {
      final doc = _doc(
        [
          {
            'ind': 1,
            'ty': 4,
            'ip': 0,
            'op': 120,
            'ks': _ks(p: [32, 32]),
            'shapes': [
              _rectShape(16, 16, [1, 0, 0]),
            ],
          },
        ],
        op: 120,
        markers: [
          {'cm': 'intro\r\n', 'tm': 0, 'dr': 30},
          {'cm': 'loop', 'tm': 30, 'dr': 60},
          {'cm': 'outro', 'tm': 90, 'dr': 30},
        ],
      );
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(doc)));
      final streamed = LottieScene.fromBytes(bytes);
      final dom = LottieScene.compile(doc, const FastLottieOptions());
      final forked = streamed.fork();
      addTearDown(() {
        streamed.dispose();
        dom.dispose();
        forked.dispose();
      });

      expect(streamed.markers.length, 3);
      expect(streamed.markers, orderedEquals(dom.markers));
      expect(forked.markers, orderedEquals(streamed.markers));

      // Trims AE trailing \r\n when looking up by clean name.
      final intro = streamed.marker('intro');
      expect(intro, isNotNull);
      expect(intro!.startFrame, 0.0);
      expect(intro.endFrame, 30.0);

      final loopRange = streamed.markerProgressRange('loop');
      expect(loopRange, isNotNull);
      expect(loopRange!.start, closeTo(0.25, 1e-6));
      expect(loopRange.end, closeTo(0.75, 1e-6));
      expect(streamed.marker('missing'), isNull);
    });
  });
}
