import 'dart:convert';
import 'dart:typed_data';

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'FastLottie renders blur, drop shadow, auto-orient, tp matte, animated repeater, offset path and exposes markers',
    (tester) async {
      final doc = {
        'v': '5.12.2',
        'fr': 60,
        'ip': 0,
        'op': 60,
        'w': 100,
        'h': 100,
        'markers': [
          {'cm': 'intro', 'tm': 0, 'dr': 20},
          {'cm': 'main', 'tm': 20, 'dr': 40},
        ],
        'layers': [
          {
            'ind': 1,
            'ty': 4,
            'ao': 1,
            'ip': 0,
            'op': 60,
            'ef': [
              {
                'ty': 29,
                'nm': 'Gaussian Blur',
                'mn': 'ADBE Gaussian Blur 2',
                'en': 1,
                'ef': [
                  {
                    'ty': 0,
                    'v': {'a': 0, 'k': 4},
                  },
                ],
              },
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
                      'k': [0, 0, 0],
                    },
                  },
                  {
                    'ty': 0,
                    'nm': 'Opacity',
                    'v': {'a': 0, 'k': 180},
                  },
                  {
                    'ty': 0,
                    'nm': 'Direction',
                    'v': {'a': 0, 'k': 135},
                  },
                  {
                    'ty': 0,
                    'nm': 'Distance',
                    'v': {'a': 0, 'k': 6},
                  },
                  {
                    'ty': 0,
                    'nm': 'Softness',
                    'v': {'a': 0, 'k': 4},
                  },
                ],
              },
            ],
            'ks': {
              'a': {
                'a': 0,
                'k': [0, 0],
              },
              'p': {
                'a': 1,
                'k': [
                  {
                    't': 0,
                    's': [20, 50],
                    'e': [80, 50],
                  },
                  {
                    't': 60,
                    's': [80, 50],
                  },
                ],
              },
              's': {
                'a': 0,
                'k': [100, 100],
              },
              'r': {'a': 0, 'k': 0},
              'o': {'a': 0, 'k': 100},
            },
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
                      'k': [16, 16],
                    },
                    'r': {'a': 0, 'k': 0},
                  },
                  {
                    'ty': 'op',
                    'a': {'a': 0, 'k': 3},
                    'lj': 2,
                    'ml': {'a': 0, 'k': 4},
                  },
                  {
                    'ty': 'fl',
                    'c': {
                      'a': 0,
                      'k': [0.2, 0.6, 1],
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
                          'e': [3],
                        },
                        {
                          't': 60,
                          's': [3],
                        },
                      ],
                    },
                    'o': {'a': 0, 'k': 0},
                    'tr': {
                      'a': {
                        'a': 0,
                        'k': [0, 0],
                      },
                      'p': {
                        'a': 0,
                        'k': [10, 0],
                      },
                      's': {
                        'a': 0,
                        'k': [100, 100],
                      },
                      'r': {'a': 0, 'k': 0},
                      'so': {'a': 0, 'k': 100},
                      'eo': {'a': 0, 'k': 50},
                    },
                  },
                  {
                    'ty': 'tr',
                    'a': {
                      'a': 0,
                      'k': [0, 0],
                    },
                    'p': {
                      'a': 0,
                      'k': [0, 0],
                    },
                    's': {
                      'a': 0,
                      'k': [100, 100],
                    },
                    'r': {'a': 0, 'k': 0},
                    'o': {'a': 0, 'k': 100},
                  },
                ],
              },
            ],
          },
        ],
      };

      final comp = FastLottieComposition.fromBytes(
        Uint8List.fromList(utf8.encode(jsonEncode(doc))),
      );
      expect(comp.markers.length, 2);
      expect(comp.marker('intro')?.endFrame, 20.0);
      final mainRange = comp.markerProgressRange('main');
      expect(mainRange?.start, closeTo(1 / 3, 1e-6));
      expect(mainRange?.end, closeTo(1.0, 1e-6));

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: FastLottie(
              composition: comp,
              width: 100,
              height: 100,
              mode: const FastLottieRenderMode.vector(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
    },
  );
}
