import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastlottie_core/playback.dart';
import 'package:test/test.dart';

import 'dotlottie_fixtures.dart';

Map<String, dynamic> prop(Object value) => {'a': 0, 'k': value};
Map<String, dynamic> rect([int x = 16, int size = 24]) => {
  'ty': 'rc',
  'p': prop([x, 16]),
  's': prop([size, size]),
};
Map<String, dynamic> fill([String? id]) => {
  'ty': 'fl',
  'c': {
    ...prop([1, 0, 0]),
    'sid': ?id,
  },
};
Map<String, dynamic> doc(List<Object> shapes) => {
  'fr': 30,
  'ip': 0,
  'op': 30,
  'w': 32,
  'h': 32,
  'layers': [
    {'ty': 4, 'ks': <String, dynamic>{}, 'shapes': shapes},
  ],
};
Uint8List bytes(Object data) => utf8.encode(jsonEncode(data));
Map<String, dynamic> colorRule(String id, List<num> value) => {
  'id': id,
  'type': 'Color',
  'value': value,
};

Uint8List themed({Object? rule}) => bundleBytes({
  'manifest.json': {
    'version': '2',
    'animations': [
      {
        'id': 'one',
        'initialTheme': 'blue',
        'themes': ['blue'],
      },
      {'id': 'two'},
    ],
    'themes': [
      {'id': 'blue'},
      {'id': 'green'},
      {'id': 'broken'},
    ],
  },
  for (final id in ['one', 'two']) 'a/$id.json': doc([rect(), fill('ink')]),
  't/blue.json': {
    'rules': [
      rule ?? colorRule('ink', [0, 0, 1, 1]),
    ],
  },
  't/green.json': {
    'rules': [
      {
        ...colorRule('ink', [0, 1, 0]),
        'animations': ['one'],
      },
      {
        'id': 'other',
        'type': 'Scalar',
        'animations': ['other'],
      },
    ],
  },
  't/broken.json': Uint8List(1),
});

LottieScene load(
  List<int> data, [
  FastLottieOptions options = const FastLottieOptions(),
]) {
  final result = LottieScene.fromBytes(data, options: options);
  addTearDown(result.dispose);
  return result;
}

LottieSoftwareSession session(LottieScene scene, {bool native = false}) {
  final result = LottieSoftwareSession(
    scene,
    pixelWidth: 32,
    pixelHeight: 32,
    preferNative: native,
  );
  addTearDown(result.dispose);
  return result;
}

int pixel(LottieScene scene, [int x = 16, int y = 16]) =>
    session(scene).renderFrame(0)[y * 32 + x];

FastLottieStyle palette(Map<String, int> values) => FastLottieStyle(
  values: [
    for (final e in values.entries) LottieTarget.slot(e.key).rgb(e.value),
  ],
);
void main() {
  test(
    'live styles reuse compilation and isolate animated slot cursors',
    () async {
      final zip = themed(
        rule: {
          'id': 'ink',
          'type': 'Color',
          'keyframes': [
            {
              'frame': 0,
              'value': [1, 0, 0],
              'hold': true,
            },
            {
              'frame': 10,
              'value': [0, 0, 1],
            },
          ],
        },
      );
      final base = await LottieScene.fromBytesAsync(zip);
      addTearDown(base.dispose);
      final reference = load(
        zip,
        FastLottieOptions(style: FastLottieStyle(themeId: 'green')),
      );
      zip.fillRange(0, zip.length, 0);
      final green = base.withStyle(FastLottieStyle(themeId: 'green'));
      final custom = green.withStyle(palette({'ink': 0x192838}));
      final reset = custom.withStyle();
      for (final scene in [green, custom, reset]) {
        addTearDown(scene.dispose);
        expect(scene.sharesAnimationWith(base), isTrue);
      }
      expect(base.sharesAnimationWith(reference), isFalse);
      expect(green.withStyle(FastLottieStyle(themeId: 'green')), same(green));
      expect(green.contentKey, reference.contentKey);
      expect(green.isStatic, isTrue);
      expect(custom.isStatic, isTrue);
      expect(pixel(custom), 0xff192838);
      expect(pixel(green), 0xff00ff00);
      expect(reset.contentKey, base.contentKey);
      expect(reset.isStatic, isFalse);
      expect(reset.canonicalSourceFrame(9, 30), 0);
      expect(reset.canonicalSourceFrame(12, 30), 10);
      final a = session(base), b = session(reset);
      for (final frame in [0.0, 11.0, 4.0, 18.0]) {
        expect(a.renderFrame(frame)[528], frame < 10 ? 0xffff0000 : 0xff0000ff);
        expect(
          b.renderFrame(20 - frame)[528],
          frame > 10 ? 0xffff0000 : 0xff0000ff,
        );
      }
      expect(
        () => reset.withStyle(FastLottieStyle(themeId: 'broken')),
        throwsFormatException,
      );
      expect(
        () => reset.withStyle(FastLottieStyle(themeId: 'missing')),
        throwsArgumentError,
      );
      expect(pixel(green), 0xff00ff00);
    },
  );

  test('reset restores independent defaults for multiple uses of one sid', () {
    final raw = bytes(
      doc([
        for (final x in [8, 24])
          {
            'ty': 'gr',
            'it': [
              rect(x, 10),
              {
                'ty': 'fl',
                'c': {
                  'sid': 'ink',
                  ...prop(x == 8 ? [1, 0, 0] : [0, 1, 0]),
                },
              },
            ],
          },
      ]),
    );
    final blue = load(raw, FastLottieOptions(style: palette({'ink': 255})));
    final reset = blue.withStyle();
    addTearDown(reset.dispose);
    expect(pixel(blue, 8), 0xff0000ff);
    expect(pixel(blue, 24), 0xff0000ff);
    expect(pixel(reset, 8), 0xffff0000);
    expect(pixel(reset, 24), 0xff00ff00);
    expect(reset.contentKey, load(raw).contentKey);
    final playback = blue.styledTemplate().reuseVectorFork(blue.fork())!;
    addTearDown(playback.dispose);
    expect(pixel(playback, 8), 0xffff0000);
    expect(pixel(playback, 24), 0xff00ff00);
    expect(playback.contentKey, reset.contentKey);
    expect(pixel(blue, 8), 0xff0000ff);
  });

  test(
    'v2 initialTheme, animation-scoped rules, application overrides and keys',
    () async {
      final zip = themed();
      final manifest = DotLottieManifest.fromBytes(zip);
      expect(manifest.themeIds, ['blue', 'green', 'broken']);
      expect(manifest.initialThemes, {'one': 'blue'});
      expect(manifest.themeIdsFor('one'), manifest.themeIds);
      expect(manifest.themeIdsFor('two'), ['green', 'broken']);
      expect(() => manifest.themeIdsFor('missing'), throwsArgumentError);
      expect(
        () => load(
          zip,
          FastLottieOptions(
            animationId: 'two',
            style: FastLottieStyle(themeId: 'blue'),
          ),
        ),
        throwsArgumentError,
      );
      expect(() => manifest.themeIds.clear(), throwsUnsupportedError);
      final blue = load(zip);
      expect(pixel(blue), 0xff0000ff);
      final green = load(
        zip,
        FastLottieOptions(style: FastLottieStyle(themeId: 'green')),
      );
      expect(pixel(green), 0xff00ff00);
      expect(
        pixel(
          load(
            zip,
            FastLottieOptions(
              animationId: 'two',
              style: FastLottieStyle(themeId: 'green'),
            ),
          ),
        ),
        0xffff0000,
      );
      expect(blue.contentKey, isNot(green.contentKey));
      final raw = {'ink': 0xff0000};
      final app = FastLottieOptions(style: palette(raw));
      raw.clear();
      expect(app, FastLottieOptions(style: palette({'ink': 0xff0000})));
      final red = await LottieScene.fromBytesAsync(zip, options: app);
      addTearDown(red.dispose);
      expect(pixel(red), 0xffff0000);
      expect(red.contentKey, load(bytes(doc([rect(), fill()]))).contentKey);
      final fork = red.fork();
      addTearDown(fork.dispose);
      expect(fork.needsVectorWorker, isTrue);
      expect(blue.contentKey, load(decodeLottieBytes(zip)).contentKey);
      expect(
        () => load(
          zip,
          FastLottieOptions(style: FastLottieStyle(themeId: 'unknown')),
        ),
        throwsArgumentError,
      );
      expect(
        () => load(
          zip,
          FastLottieOptions(style: FastLottieStyle(themeId: 'broken')),
        ),
        throwsFormatException,
      );
      expect(() => palette({'ink': -1}), throwsRangeError);
    },
  );

  test('animated theme plays like authored color keyframes across seeks', () {
    final easeIn = {'x': 0.7, 'y': 0.2};
    final easeOut = {'x': 0.4, 'y': 0.1};
    final zip = themed(
      rule: {
        'type': 'Color',
        'id': 'ink',
        'keyframes': [
          {
            'frame': 0,
            'value': [0, 0, 1],
            'hold': true,
          },
          {
            'frame': 5,
            'value': [1, 0, 0],
            'inTangent': easeIn,
            'outTangent': easeOut,
          },
          {
            'frame': 20,
            'value': [0, 1, 0],
          },
        ],
      },
    );
    final expected = load(
      bytes(
        doc([
          rect(),
          {
            'ty': 'fl',
            'c': {
              'a': 1,
              'k': [
                {
                  't': 0,
                  's': [0, 0, 1],
                  'h': 1,
                },
                {
                  't': 5,
                  's': [1, 0, 0],
                  'i': easeIn,
                  'o': easeOut,
                },
                {
                  't': 20,
                  's': [0, 1, 0],
                },
              ],
            },
          },
        ]),
      ),
    );
    final scene = load(zip);
    expect(scene.isStatic, isFalse);
    expect(scene.contentKey, expected.contentKey);
    final actual = session(scene), reference = session(expected);
    for (final frame in [0.0, 4.0, 5.0, 12.5, 21.0, 3.0]) {
      expect(
        actual.renderFrame(frame),
        orderedEquals(reference.renderFrame(frame)),
      );
    }
    final overridden = load(
      zip,
      FastLottieOptions(style: palette({'ink': 0x123456})),
    );
    expect(overridden.isStatic, isTrue);
    expect(pixel(overridden), 0xff123456);
  });

  test('invalid and unsupported theme rules never silently change artwork', () {
    for (final rule in [
      colorRule('ink', [1, 2, 0]),
      colorRule('ink', [1, 0]),
      colorRule('ink', [1, 0, 0, 0.5]),
      {'id': 'ink', 'type': 'Scalar', 'value': 0.2},
      {'id': 'ink', 'type': 'Color', 'expression': 'value'},
      {'id': 'ink', 'type': 'Color', 'keyframes': []},
      {
        'id': 'ink',
        'type': 'Color',
        'keyframes': [
          {
            'frame': 2,
            'value': [1, 1, 0],
          },
          {
            'frame': 2,
            'value': [0, 1, 0],
          },
        ],
      },
    ]) {
      expect(() => load(themed(rule: rule)), throwsFormatException);
    }
    expect(
      () => decodeLottieBytes(
        themed(),
        maximumBytes: bytes(doc([rect(), fill('ink')])).length,
      ),
      throwsFormatException,
    );
  });

  test(
    'root slots reach precomps, nested groups and strokes in map, JSON and TGS',
    () {
      for (final id in ['ink', 'nm', 'ix', 'k', 'a', 'np', 'cix']) {
        final inner = doc([
          {
            'ty': 'gr',
            'it': [
              rect(),
              fill(id),
              {...fill(id), 'ty': 'st', 'w': prop(4)},
            ],
          },
        ]);
        final data = {
          ...doc([]),
          'layers': [
            {
              'ty': 0,
              'refId': 'comp',
              'ks': <String, dynamic>{},
              'w': 32,
              'h': 32,
            },
          ],
          'assets': [
            {'id': 'comp', 'layers': inner['layers']},
          ],
          'slots': {
            id: {
              'p': prop([0, 1, 0]),
            },
          },
        };
        final original = jsonEncode(data);
        final map = LottieScene.compile(data, const FastLottieOptions());
        addTearDown(map.dispose);
        expect(jsonEncode(data), original);
        final raw = bytes(data);
        for (final scene in [
          map,
          load(raw),
          load(const GZipEncoder().encode(raw)),
        ]) {
          expect(scene.contentKey, map.contentKey);
          expect(pixel(scene), 0xff00ff00);
          expect(pixel(scene, 3, 16), 0xff00ff00);
          final blue = scene.withStyle(palette({id: 255}));
          addTearDown(blue.dispose);
          expect(pixel(blue), 0xff0000ff);
          expect(pixel(blue, 3, 16), 0xff0000ff);
          expect(blue.withStyle().contentKey, scene.contentKey);
          final template = scene.styledTemplate(palette({id: 255}));
          final playback = template.reuseVectorFork(scene.fork())!;
          addTearDown(template.dispose);
          addTearDown(playback.dispose);
          expect(template.reuseVectorFork(scene), isNull);
          expect(playback.contentKey, blue.contentKey);
          expect(template.workerScene.contentKey, blue.contentKey);
          expect(pixel(playback, 3, 16), 0xff0000ff);
          expect(pixel(scene, 3, 16), 0xff00ff00);
        }
      }
    },
  );

  test(
    'animated slot defaults, sid fallback, diagnostics and canonical frames',
    () {
      final d = doc([rect(), fill('ink')]);
      expect(pixel(load(bytes(d))), 0xffff0000);
      d['slots'] = {
        'ink': {
          'p': {
            'a': 1,
            'k': [
              {
                't': 0,
                's': [0, 1, 0],
                'h': 1,
              },
              {
                't': 10,
                's': [0, 0, 1],
              },
            ],
          },
        },
      };
      final s = load(bytes(d));
      final r = session(s);
      expect(s.isStatic, isFalse);
      for (final t in [0, 9, 10, 25, 3]) {
        expect(
          r.renderFrame(t.toDouble())[528],
          t < 10 ? 0xff00ff00 : 0xff0000ff,
        );
      }
      expect(s.canonicalSourceFrame(9, 30), 0);
      expect(s.canonicalSourceFrame(10, 30), 10);
      d['slots'] = {
        'ink': {
          'p': prop([0]),
        },
      };
      expect(
        () => load(bytes(d)),
        throwsA(
          isA<UnsupportedLottieException>().having(
            (e) => e.jsonPath,
            'path',
            r'$.slots.ink.p.k',
          ),
        ),
      );
      expect(() => load(bytes(doc([rect(), fill('')]))), throwsFormatException);
    },
  );

  test(
    'round corners modify earlier nested paints and respect animated radius on seeks',
    () {
      final d = doc([
        {
          'ty': 'gr',
          'it': [rect(), fill()],
        },
        {
          'ty': 'rd',
          'r': {
            'a': 1,
            'k': [
              {
                't': 0,
                's': [0],
                'h': 1,
              },
              {
                't': 10,
                's': [100],
              },
            ],
          },
        },
      ]);
      final s = load(bytes(d));
      expect(s.isStatic, isFalse);
      expect(s.canonicalSourceFrame(10, 30), 10);
      expect(
        s.contentKey,
        isNot(load(bytes(doc([rect(), fill()]))).contentKey),
      );
      for (final native in [true, false]) {
        final r = session(s, native: native);
        for (final t in [0, 10, 14, 4]) {
          final pixels = r.renderFrame(t.toDouble());
          expect(pixels[5 * 32 + 5], t < 10 ? 0xffff0000 : 0);
          expect(pixels[528], 0xffff0000);
        }
      }
    },
  );

  test('rounded Bezier, rectangle and polygon produce equivalent shapes', () {
    final corners = [
      [28, 4],
      [28, 28],
      [4, 28],
      [4, 4],
    ];
    final zeros = List.filled(4, [0, 0]);
    final path = {
      'ty': 'sh',
      'ks': prop({'v': corners, 'i': zeros, 'o': zeros, 'c': true}),
    };
    final square = {
      'ty': 'sr',
      'sy': 2,
      'pt': prop(4),
      'p': prop([16, 16]),
      'r': prop(45),
      'or': prop(12 * 1.41421356237),
    };
    List<int> frame(Object shape) => session(
      load(
        bytes(
          doc([
            shape,
            fill(),
            {'ty': 'rd', 'r': prop(9)},
          ]),
        ),
      ),
    ).renderFrame(0);
    final reference = frame(rect());
    expect(frame(path), orderedEquals(reference));
    expect(frame(square), orderedEquals(reference));
    expect(reference[5 * 32 + 5], 0);
    expect(reference[528], 0xffff0000);
  });

  test('repeater copies painted groups with offset, ordering and opacity', () {
    Map<String, dynamic> repeated(int mode, int count) => doc([
      rect(14, 6),
      fill(),
      {
        'ty': 'rp',
        'c': prop(count),
        'o': prop(-1),
        'm': mode,
        'tr': {
          'p': prop([9, 0]),
          'so': prop(100),
          'eo': prop(0),
        },
      },
    ]);
    for (final mode in [1, 2]) {
      final s = load(bytes(repeated(mode, 3)));
      final pixels = session(s).renderFrame(0);
      expect([
        for (final x in [5, 14, 23]) pixels[512 + x] >>> 24,
      ], mode == 1 ? [255, 128, 0] : [0, 128, 255]);
    }
    expect(pixel(load(bytes(repeated(1, 0))), 5, 16), 0);
    expect(() => load(bytes(repeated(1, 257))), throwsFormatException);
    expect(() => load(bytes(repeated(3, 2))), throwsFormatException);
  });

  test('overlapping repeater copies swap paint order', () {
    Map<String, dynamic> block(int x, List<int> color) => {
      'ty': 'gr',
      'it': [
        rect(x, 6),
        {...fill(), 'c': prop(color)},
      ],
    };
    for (final mode in [1, 2]) {
      final s = load(
        bytes(
          doc([
            block(8, [1, 0, 0]),
            block(16, [0, 0, 1]),
            {
              'ty': 'rp',
              'c': prop(2),
              'm': mode,
              'tr': {
                'p': prop([8, 0]),
              },
            },
          ]),
        ),
      );
      expect(pixel(s), mode == 1 ? 0xff0000ff : 0xffff0000);
    }
  });

  test(
    'morph with animated zero radius restores the unrounded contour on seek',
    () {
      Map<String, dynamic> path(int x) => {
        'v': [
          [x, 2],
          [x + 6, 2],
          [x + 6, 8],
          [x, 8],
        ],
        'i': List.filled(4, [0, 0]),
        'o': List.filled(4, [0, 0]),
        'c': true,
      };
      Map<String, dynamic> keys(Object a, Object b) => {
        'a': 1,
        'k': [
          {
            't': 0,
            's': [a],
            'h': 1,
          },
          {
            't': 10,
            's': [b],
          },
        ],
      };
      final s = session(
        load(
          bytes(
            doc([
              {'ty': 'sh', 'ks': keys(path(2), path(16))},
              fill(),
              {'ty': 'rd', 'r': keys(0, 2)},
            ]),
          ),
        ),
      );
      for (final frame in [0.0, 10.0, 0.0]) {
        final pixels = s.renderFrame(frame);
        expect(pixels[5 * 32 + 5], frame == 0 ? 0xffff0000 : 0);
        expect(pixels[5 * 32 + 19], frame == 0 ? 0 : 0xffff0000);
      }
    },
  );

  test('repeater rotates around anchor before non-uniform scale', () {
    final scene = load(
      bytes(
        doc([
          rect(22, 4),
          fill(),
          {
            'ty': 'rp',
            'c': prop(2),
            'tr': {
              'a': prop([16, 16]),
              'r': prop(90),
              's': prop([200, 100]),
            },
          },
        ]),
      ),
    );
    final pixels = session(scene).renderFrame(0);
    expect(pixels[16 * 32 + 22], 0xffff0000);
    expect(pixels[22 * 32 + 16], 0xffff0000);
    expect(pixels[28 * 32 + 16], 0);
  });

  test('nested repeater expansion is bounded before rendering', () {
    final repeat = {'ty': 'rp', 'c': prop(256), 'tr': <String, dynamic>{}};
    final nested = doc([
      {
        'ty': 'gr',
        'it': [rect(), fill(), repeat],
      },
      repeat,
    ]);
    expect(
      () => load(bytes(nested)),
      throwsA(
        isA<UnsupportedLottieException>().having(
          (e) => e.message,
          'message',
          contains('command budget'),
        ),
      ),
    );
  });

  test(
    'solid layer hex color supports #rgb and #rrggbb and rejects malformed sc cleanly',
    () {
      Map<String, dynamic> solidDoc(String sc) => {
        'fr': 30,
        'ip': 0,
        'op': 30,
        'w': 32,
        'h': 32,
        'layers': [
          {'ty': 1, 'sw': 32, 'sh': 32, 'sc': sc, 'ks': <String, dynamic>{}},
        ],
      };

      final whiteScene = load(bytes(solidDoc('#fff')));
      expect(pixel(whiteScene), 0xffffffff);

      final pinkScene = load(bytes(solidDoc('#ff00aa')));
      expect(pixel(pinkScene), 0xffff00aa);

      for (final bad in ['#', '#12', '#12345678', '#zzzzzz', '#+12345']) {
        expect(
          () => load(bytes(solidDoc(bad))),
          throwsA(
            isA<UnsupportedLottieException>().having(
              (e) => e.message,
              'message',
              contains('Invalid solid color'),
            ),
          ),
        );
      }
    },
  );

  test(
    'RasterWorkerPool routes surfaceJob errors to onSurfaceError instead of onStripError',
    () async {
      final scene = load(bytes(doc([rect(), fill()])));
      final listener = _RecordingWorkerListener();
      Object? surfaceError;
      final pool = RasterWorkerPool<String>(
        listener: listener,
        maximumCompressedMemoryBytes: 1024 * 1024,
        maximumDiskBytes: 0,
        workerCount: 1,
        onSurfaceError: (ctx, error, {required interrupted}) {
          surfaceError = error;
        },
      );
      addTearDown(pool.dispose);
      pool.debugFailContentKey = 'fail-surface';
      pool.dispatchSurfaceFrame(
        context: 'entry-1',
        shard: 0,
        dispatchedGen: 1,
        scene: scene,
        sourceBytes: null,
        contentKey: 'fail-surface',
        entryKey: 'entry-1',
        frameIndex: 0,
        startFrame: 0,
        frameStep: 1,
        width: 32,
        height: 32,
        totalFrames: 1,
        poster: true,
        surfaceHandle: 1,
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(surfaceError, isA<StateError>());
      expect(listener.stripErrors, 0);
    },
  );
}

final class _RecordingWorkerListener implements RasterWorkerListener<String> {
  int stripErrors = 0;

  @override
  void onStripCancelled(String context, int dispatchedGen) {}

  @override
  void onStripError(String context, Object error) {
    stripErrors++;
  }

  @override
  void onStripReady(
    String context,
    int dispatchedGen, {
    required String entryKey,
    required int stripStart,
    required int stripCount,
    required int stripWidth,
    required int stripHeight,
    required Uint8List bgraBytes,
    required bool vectorRendered,
    required int vectorCount,
    required bool compressedHit,
    required int compressedCount,
    required int entryDiskBytes,
    required int renderMicros,
    required int kernelCalls,
    required int geometryCopyBytes,
    required int transferBytes,
    required int fpHi,
    required int fpLo,
    required int cropX,
    required int cropY,
    required int cropW,
    required int cropH,
    required int uniqueCount,
    required Uint8List? slotMap,
  }) {}

  @override
  void onWorkerInterrupted(String context, Object error) {}
}
