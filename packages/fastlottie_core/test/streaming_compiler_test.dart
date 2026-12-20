import 'dart:convert';
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

import '../../../test/fixture_support.dart' show fixture;
import '../../../test/path_fixtures.dart' as paths;

void main() {
  const options = FastLottieOptions();
  test('opacity stack includes the root and all 64 nested groups', () {
    final transform = {'ty': 'tr', 'o': paths.animated(100, 0)};
    var shapes = <Map<String, dynamic>>[
      paths.rectangle(128, 128, 100, 100),
      paths.fill([1, 0, 0]),
      transform,
    ];
    for (var i = 0; i < 64; i++) {
      shapes = [
        {'ty': 'gr', 'it': shapes},
        transform,
      ];
    }
    final document = paths.scene(shapes);
    final backend = SoftwareVectorBackend(preferNative: false);
    final surface = PixelBufferSurface(32, 32);
    final canvas = backend.openCanvas(surface);
    addTearDown(backend.dispose);
    addTearDown(surface.dispose);
    addTearDown(canvas.dispose);
    for (final scene in [
      LottieScene.compile(document, options),
      LottieScene.compileBytes(utf8.encode(jsonEncode(document)), options),
    ]) {
      addTearDown(scene.dispose);
      final session = LottieSoftwareSession(
        scene,
        pixelWidth: 32,
        pixelHeight: 32,
        preferNative: false,
      );
      addTearDown(session.dispose);
      for (final frame in [0.0, 59.0, 0.0]) {
        final raster = session.renderFrame(frame);
        final pixels = surface.buffer.typedList..fillRange(0, 1024, 0);
        canvas
          ..save()
          ..transform(
            Affine2D(32 / scene.width, 0, 0, 32 / scene.height, 0, 0),
          );
        scene.draw(canvas, frame);
        canvas.restore();
        expect(raster.any((p) => p != 0), frame == 0);
        expect(pixels, orderedEquals(raster));
      }
    }
  });

  test('streamed keyframes keep explicit ends and quoted delimiters', () {
    final scene = fixture('icon');
    final layer = scene['layers'][0];
    layer['nm'] = 'group } ] "escaped" { [ \\ end';
    layer['ks']['p'] = {
      'a': 1,
      'k': [
        for (var i = 0; i < 80; i++)
          {
            't': i,
            's': [i, -i],
            if (i < 79) 'e': [i + 3, -i],
          },
      ],
    };
    final bytes = utf8.encode(const JsonEncoder.withIndent(' ').convert(scene));
    final reference = LottieScene.compile(scene, options);
    addTearDown(reference.dispose);
    final streamed = LottieScene.compileBytes(bytes, options);
    addTearDown(streamed.dispose);
    expect(streamed.contentKey, reference.contentKey);
  });

  test('nested skips match exact starts across block collisions', () {
    // The shapes array is too long to index. The nested items and their
    // properties can fall in the same block and must never share an end.
    final document = paths.scene([
      for (var i = 0; i < 48; i++) ...[
        {...paths.line(10.0 + i), 'nm': r'escaped " braces } ] [ \\ '},
        paths.stroke(),
      ],
    ]);
    final reference = LottieScene.compile(document, options);
    addTearDown(reference.dispose);
    final expected = reference.contentKey;
    final source = jsonEncode(document);
    expect(source.length, greaterThan(4096));
    for (var offset = 0; offset < 32; offset++) {
      final bytes = utf8.encode(' ${' ' * offset}$source');
      final actual = LottieScene.compileBytes(bytes, options);
      expect(actual.contentKey, expected, reason: 'offset=$offset');
      actual.dispose();
    }
  });

  test('invalid numbers in skipped containers fail validation', () {
    final prefix = ' ' * 4096;
    for (final number in ['01', '-01', '1.', '2e+', '-']) {
      final bytes = utf8.encode(
        '$prefix{"w":64,"h":64,"fr":30,"ip":0,"op":2,'
        '"layers":[],"meta":{"points":[[0,$number]]}}',
      );
      expect(
        () => LottieScene.compileBytes(bytes, options),
        throwsFormatException,
        reason: number,
      );
    }
  });

  test('Bezier columns can arrive in any order across scratch growth', () {
    final columns = {
      'v': [
        for (var i = 0; i < 90; i++) [i, i % 7],
      ],
      'i': [
        for (var i = 0; i < 90; i++) [-i, 1],
      ],
      'o': [
        for (var i = 0; i < 90; i++) [i, -1],
      ],
    };
    Map<String, dynamic> shape(String order) => {
      'c': true,
      for (final key in order.split('')) key: columns[key],
    };
    for (final order in ['vio', 'voi', 'ivo', 'iov', 'ovi', 'oiv']) {
      final document = paths.scene([
        {'ty': 'sh', 'ks': paths.constant(shape(order))},
        paths.stroke(),
      ]);
      final bytes = utf8.encode(jsonEncode(document));
      final ref = LottieScene.compile(document, options);
      final actual = LottieScene.compileBytes(bytes, options);
      addTearDown(ref.dispose);
      addTearDown(actual.dispose);
      expect(actual.contentKey, ref.contentKey, reason: order);
    }
  });

  test('closure changes stay local to their Bezier track', () {
    final line = paths.line(22);
    final open = line['ks']['k'] as Map<String, dynamic>;
    final closed = {...open, 'c': true};
    final scene = paths.scene([
      {
        'ty': 'sh',
        'ks': {
          'a': 1,
          'k': [
            {
              't': 0,
              's': [open],
              'e': [closed],
            },
            {
              't': 12,
              'h': 1,
              's': [closed],
            },
            {
              't': 20,
              's': [open],
            },
            {
              't': 30,
              's': [closed],
            },
          ],
        },
      },
      line,
      paths.stroke(),
    ]);
    final reference = LottieScene.compile(scene, options);
    addTearDown(reference.dispose);
    final streamed = LottieScene.compileBytes(
      utf8.encode(jsonEncode(scene)),
      options,
    );
    addTearDown(streamed.dispose);
    expect(streamed.contentKey, reference.contentKey);
  });

  test(
    'static prefixes are reused in either parent order and across branches',
    () {
      // Every ancestor contributes one pixel. Parenting affects positioning
      // even when the parent itself is outside its visibility interval.
      const count = 512;
      final layers = [
        for (var i = 0; i < count; i++)
          <String, dynamic>{
            'ty': 1,
            'ind': i,
            if (i > 0) 'parent': i - 1,
            'ip': i.isEven ? 0 : 1,
            'op': 2,
            'sw': 1,
            'sh': 1,
            'sc': '#ff0000',
            'ks': {
              'p': {
                'k': [1, 0],
              },
            },
          },
        <String, dynamic>{
          'ty': 1,
          'ind': count,
          'parent': 255,
          'sw': 1,
          'sh': 1,
          'sc': '#00ff00',
          'ks': {
            'p': {
              'k': [0, 1],
            },
          },
        },
      ];
      const width = count + 1;
      for (final order in [layers, layers.reversed.toList()]) {
        final scene = LottieScene.compile({
          'w': width,
          'h': 2,
          'fr': 30,
          'ip': 0,
          'op': 2,
          'layers': order,
        }, options);
        addTearDown(scene.dispose);
        final player = LottieSoftwareSession(
          scene,
          pixelWidth: width,
          pixelHeight: 2,
          preferNative: false,
        );
        addTearDown(player.dispose);
        for (final frame in [0.0, 1.0, 0.0]) {
          final pixels = player.renderFrame(frame);
          expect(pixels[0], 0);
          for (var i = 0; i < count; i++) {
            expect(pixels[i + 1], i.isEven || frame == 1 ? 0xffff0000 : 0);
          }
          expect(pixels[width + 256], 0xff00ff00);
        }
      }
    },
  );

  test('forward parent chains, shared ancestors and disjoint cycles', () {
    final scene = fixture('static');
    Map<String, dynamic> layer(int id, [int? parent]) => {
      'ind': id,
      'ty': 3,
      'parent': ?parent,
      'ks': <String, dynamic>{},
    };
    final layers = [
      for (var i = 0; i < 2048; i++) layer(i, i + 1),
      layer(2048),
      layer(2049, 900),
    ];
    scene['layers'] = layers;
    LottieScene fromBytes() =>
        LottieScene.compileBytes(utf8.encode(jsonEncode(scene)), options);
    LottieScene fromMap() => LottieScene.compile(scene, options);
    fromBytes().dispose();
    fromMap().dispose();
    for (final parent in [2050, 2051]) {
      layers.length = 2050;
      layers.addAll([layer(2050, parent), layer(2051, 2050)]);
      for (final compile in [fromMap, fromBytes]) {
        expect(
          compile,
          throwsA(
            isA<UnsupportedLottieException>().having(
              (e) => e.message,
              'message',
              contains('Cyclic parenting'),
            ),
          ),
        );
      }
    }
  });

  test(
    'deep animated parent chains survive warm forks, playback and seeks',
    () {
      const depth = 4096;
      final translation = {
        'p': {
          'a': 1,
          'k': [
            {
              't': 0,
              's': [0, 0],
            },
            {
              't': 10,
              's': [1 / 512, 0],
            },
          ],
        },
      };
      Map<String, dynamic> solid(int id, int y, int blend) => {
        'ind': id,
        'ty': 1,
        'parent': 1,
        'sw': 5,
        'sh': 5,
        'sc': '#ff0000',
        'bm': blend,
        'ks': {
          'p': {
            'k': [0, y],
          },
        },
      };
      final document = <String, dynamic>{
        'w': 32,
        'h': 32,
        'fr': 30,
        'ip': 0,
        'op': 60,
        'layers': [
          solid(0, 0, 0),
          solid(depth + 1, 8, 0),
          solid(depth + 2, 16, 1),
          solid(depth + 3, 24, 1),
          for (var i = 1; i <= depth; i++)
            {
              'ty': 3,
              'ind': i,
              if (i < depth) 'parent': i + 1,
              'ks': translation,
            },
        ],
      };
      final scene = LottieScene.compileBytes(
        utf8.encode(jsonEncode(document)),
        options,
      );
      addTearDown(scene.dispose);
      final warmed = scene.fork(warm: true);
      addTearDown(warmed.dispose);
      expect(warmed.isStatic, isFalse);
      final player = LottieSoftwareSession(
        scene,
        pixelWidth: 32,
        pixelHeight: 32,
      );
      addTearDown(player.dispose);
      final backend = SoftwareVectorBackend(preferNative: false);
      final surface = PixelBufferSurface(32, 32);
      final canvas = backend.openCanvas(surface);
      addTearDown(backend.dispose);
      addTearDown(surface.dispose);
      addTearDown(canvas.dispose);
      for (final (frame, x) in [(10.0, 8), (0.0, 0), (5.0, 4), (10.0, 8)]) {
        final raster = player.renderFrame(frame);
        final vector = surface.buffer.typedList..fillRange(0, 32 * 32, 0);
        warmed.draw(canvas, frame);
        for (final pixels in [raster, vector]) {
          for (var y = 0; y < 32; y += 8) {
            expect(
              pixels.indexWhere((p) => p != 0, y * 32),
              y * 32 + x,
              reason: 'frame=$frame y=$y',
            );
          }
        }
      }
    },
  );

  test('expressions survive unaligned slices and scan block boundaries', () {
    final scene = fixture('icon');
    scene['layers'][0]['ks']['o'] = {'k': 100, 'x': 'arbitraryScript()'};
    for (final key in ['"x"', r'"\u0078"']) {
      final bytes = utf8.encode(
        jsonEncode(scene).replaceFirst(
          '"x":"arbitraryScript()"',
          '$key \t:\n "arbitraryScript()"',
        ),
      );
      for (var padding = 0; padding < 32; padding++) {
        final data = Uint8List(bytes.length + 32)
          ..setRange(padding, padding + bytes.length, bytes);
        final input = Uint8List.sublistView(
          data,
          padding,
          padding + bytes.length,
        );
        expect(
          () => LottieScene.compileBytes(input, options),
          throwsA(
            isA<UnsupportedLottieException>().having(
              (e) => e.message,
              'message',
              contains('expression'),
            ),
          ),
          reason: 'key=$key offset=$padding',
        );
      }
    }
  });

  test(
    'truncated metadata and malformed nested values report format errors',
    () {
      for (final source in [
        '{"ddd":',
        '{"chars": ',
        '{"props":',
        '{"layers":[{"ks": [1,2}}]}',
        '{"w":64,"h":64,"fr":30,"ip":0,"op":2,"layers":[],"meta":{"x":[true false]}}',
      ]) {
        expect(
          () => LottieScene.compileBytes(utf8.encode(source), options),
          throwsFormatException,
        );
      }
    },
  );
}
