import 'dart:convert';
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';

void main() {
  final sampleJson = Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'v': '5.9.0',
        'fr': 30,
        'ip': 0,
        'op': 30,
        'w': 128,
        'h': 128,
        'layers': [
          {
            'ty': 4,
            'nm': 'Badge',
            'ip': 0,
            'op': 30,
            'st': 0,
            'ks': {
              'p': {
                'a': 0,
                'k': [64, 64],
              },
              'a': {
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
            'shapes': [
              {
                'ty': 'gr',
                'nm': 'Card',
                'it': [
                  {
                    'ty': 'rc',
                    'p': {
                      'a': 0,
                      'k': [0, 0],
                    },
                    's': {
                      'a': 0,
                      'k': [96, 96],
                    },
                    'r': {'a': 0, 'k': 20},
                  },
                  {
                    'ty': 'fl',
                    'c': {
                      'a': 0,
                      'k': [0.01, 0.39, 0.97, 1],
                    },
                    'o': {'a': 0, 'k': 100},
                  },
                  {
                    'ty': 'tr',
                    'p': {
                      'a': 0,
                      'k': [0, 0],
                    },
                    'a': {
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
      }),
    ),
  );

  final scene = LottieScene.fromBytes(
    sampleJson,
    options: const FastLottieOptions(indexProperties: true),
  );
  final recolored = scene.withStyle(
    FastLottieStyle(values: [LottieTarget.all().rgb(0x10B981)]),
  );
  final session = LottieSoftwareSession(
    recolored,
    pixelWidth: 128,
    pixelHeight: 128,
  );

  try {
    session.renderFrame(recolored.start);
    final bgra = session.copyBgraBytes();
    // ignore: avoid_print
    print('Rendered ${bgra.length} premultiplied BGRA bytes');
  } finally {
    session.dispose();
    recolored.dispose();
    scene.dispose();
  }
}
