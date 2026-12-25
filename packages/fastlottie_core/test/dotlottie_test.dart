import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastlottie_core/src/dotlottie/decoder.dart'
    show readDotLottieAnimation;
import 'package:test/test.dart';

import 'dotlottie_fixtures.dart';

void main() {
  final raw = utf8.encode(jsonEncode(animation(32)));
  const second = FastLottieOptions(animationId: 'second');

  test('JSON and TGS ignore the selector and preserve their byte limits', () {
    expect(decodeLottieBytes(raw, animationId: 'unused'), same(raw));
    final gzip = const GZipEncoder().encode(raw);
    expect(decodeLottieBytes(gzip, animationId: 'unused'), raw);
    expect(() => decodeLottieBytes(gzip, maximumBytes: 1), throwsException);
    expect(
      () => decodeLottieBytes(raw, maximumBytes: 1),
      throwsFormatException,
    );
  });

  for (final store in [true, false]) {
    test('manifest order wins over file order, store=$store', () {
      final bytes = twoAnimations(store: store);
      final manifest = DotLottieManifest.fromBytes(bytes);
      expect(manifest.animationIds, ['first', 'second']);
      expect(() => manifest.animationIds.clear(), throwsUnsupportedError);
      expect(manifest.defaultAnimationId, 'first');
      expect(decodeLottieBytes(bytes.toList(), maximumBytes: raw.length), raw);
      expect(
        () => decodeLottieBytes(bytes, maximumBytes: raw.length - 1),
        throwsFormatException,
      );
      final result = decodeLottieBytes(bytes);
      bytes.fillRange(0, bytes.length, 0);
      expect(result, raw);
    });
  }

  for (final version in ['1', '1.0', '2', '2.0']) {
    test('v$version honors manifest default and explicit override', () {
      final v1 = version.startsWith('1');
      final dir = v1 ? 'animations' : 'a';
      final bytes = bundleBytes({
        'manifest.json': {
          'version': version,
          'animations': [
            {'id': 'first'},
            {'id': 'Other icon'},
          ],
          if (v1)
            'activeAnimationId': 'Other icon'
          else
            'initial': {'animation': 'Other icon'},
        },
        '$dir/first.json': raw,
        '$dir/Other icon.json': animation(64),
      });
      expect(
        DotLottieManifest.fromBytes(bytes).defaultAnimationId,
        'Other icon',
      );
      final scene = LottieScene.fromBytes(bytes);
      addTearDown(scene.dispose);
      expect(scene.width, 64);
      expect(decodeLottieBytes(bytes, animationId: 'first'), raw);
      expect(
        () => decodeLottieBytes(bytes, animationId: 'other icon'),
        throwsArgumentError,
      );
    });
  }

  test('empty expression metadata does not hide a literal color', () {
    for (final expression in [null, '', 'value']) {
      final zip = bundleBytes({
        'manifest.json': {
          'version': '2',
          'animations': [
            {'id': 'a', 'initialTheme': 'red'},
          ],
          'themes': [
            {'id': 'red'},
          ],
        },
        'a/a.json': raw,
        't/red.json': {
          'rules': [
            {
              'id': 'ink',
              'type': 'Color',
              'expression': expression,
              'value': [1, 0, 0],
            },
          ],
        },
      });
      if (expression == 'value') {
        expect(
          () => decodeLottieBytes(zip),
          throwsA(isA<UnsupportedLottieException>()),
        );
      } else {
        final doc = jsonDecode(utf8.decode(decodeLottieBytes(zip)));
        expect(doc['slots']['ink']['p']['k'], [1, 0, 0]);
      }
    }
  });

  test('JSON and retained themes share a budget, selected theme first', () {
    final theme = utf8.encode('{"rules":[]}');
    final zip = bundleBytes({
      'manifest.json': {
        'version': '2',
        'animations': [
          {'id': 'a', 'initialTheme': 'second'},
        ],
        'themes': [
          {'id': 'first'},
          {'id': 'second'},
        ],
      },
      'a/a.json': raw,
      't/first.json': theme,
      't/second.json': theme,
    }, store: true);
    final limit = raw.length + theme.length;
    final (_, initial) = readDotLottieAnimation(zip, null, limit);
    expect(initial.properties('second'), isEmpty);
    expect(() => initial.properties('first'), throwsFormatException);
    final (_, explicit) = readDotLottieAnimation(
      zip,
      null,
      limit,
      themeId: 'first',
    );
    expect(explicit.properties('first'), isEmpty);
    expect(() => explicit.properties('second'), throwsFormatException);
    final (json, none) = readDotLottieAnimation(zip, null, limit - 1);
    expect(json, raw);
    expect(() => none.properties('second'), throwsFormatException);
  });

  test('state machine start requires explicit animation selection', () {
    final bytes = bundleBytes({
      'manifest.json': {
        'version': '2',
        'animations': [
          {'id': 'first'},
        ],
        'initial': {'stateMachine': 'interactive'},
      },
      'a/first.json': raw,
    });
    expect(DotLottieManifest.fromBytes(bytes).defaultAnimationId, isNull);
    expect(
      () => decodeLottieBytes(bytes),
      throwsA(isA<UnsupportedLottieException>()),
    );
    expect(decodeLottieBytes(bytes, animationId: 'first'), raw);
  });

  test(
    'headless async selection preserves scene identity and pixels',
    () async {
      final zip = twoAnimations();
      final scene = await LottieScene.fromBytesAsync(zip, options: second);
      final reference = LottieScene.fromBytes(
        utf8.encode(jsonEncode(animation(64))),
      );
      final first = LottieScene.fromBytes(zip);
      for (final s in [scene, first, reference]) {
        addTearDown(s.dispose);
      }
      expect(scene.contentKey, reference.contentKey);
      expect(first.contentKey, isNot(scene.contentKey));
      LottieSoftwareSession session(LottieScene scene) {
        final result = LottieSoftwareSession(
          scene,
          pixelWidth: 64,
          pixelHeight: 32,
          preferNative: false,
        );
        addTearDown(result.dispose);
        return result;
      }

      final actual = session(scene);
      final expected = session(reference);
      for (final frame in [0.0, 15.0, 29.0]) {
        expect(
          actual.renderFrame(frame),
          orderedEquals(expected.renderFrame(frame)),
        );
        expect(actual.pixels.any((p) => p != 0), frame == 15);
      }
      await expectLater(
        LottieScene.fromBytesAsync(
          zip,
          options: const FastLottieOptions(animationId: 'bad'),
        ),
        throwsArgumentError,
      );
    },
  );

  final manifest = {
    'version': '2',
    'animations': [
      {'id': 'ok'},
    ],
  };

  group('large dotLottie entries', () {
    const boundary = 2 * 1024 * 1024;
    // A valid animation with enough incompressible input to span multiple
    // native input chunks, followed by highly compressible whitespace.
    final random = Random(42);
    final name = String.fromCharCodes(
      List.generate(128 * 1024, (_) => 65 + random.nextInt(26)),
    );
    final prefix = jsonEncode({...animation(32), 'nm': name});
    final large = utf8.encode(prefix.padRight(boundary + 17));
    Uint8List pack(Uint8List bytes, {bool store = false}) => bundleBytes({
      'a/ok.json': bytes,
      'manifest.json': manifest,
    }, store: store);

    test('decodes at and above the threshold with an exact budget', () {
      for (final size in [boundary, boundary + 1, large.length]) {
        final source = Uint8List.sublistView(large, 0, size);
        final zip = pack(source);
        expect(zip.length, greaterThan(64 * 1024));
        final input = Uint8List(zip.length + 7)..setAll(7, zip);
        final view = Uint8List.sublistView(input, 7);
        final json = decodeLottieBytes(view, maximumBytes: size);
        expect(json.length, size);
        expect(getCrc32(json), getCrc32(source));
        if (const bool.fromEnvironment('dart.library.io')) {
          expect(json.buffer.lengthInBytes, size);
        }
        expect(
          () => decodeLottieBytes(view, maximumBytes: size - 1),
          throwsFormatException,
        );
      }
    });

    test('scene path owns the result for both stored and deflated data', () {
      for (final store in [false, true]) {
        final zip = pack(large, store: store);
        final (json, _) = readDotLottieAnimation(zip, null, large.length);
        zip.fillRange(0, zip.length, 0);
        expect(getCrc32(json), getCrc32(large));
      }
    });

    test('rejects bad CRCs, forged lengths and broken deflate streams', () {
      final zip = pack(large);
      final directory = ZipDirectory()..read(InputMemoryStream(zip));
      final central = directory.centralDirectoryOffset;
      final header = directory.fileHeaders.first;
      final local = header.localHeaderOffset;
      final payload =
          header.file!.getRawContent().offsetInBytes - zip.offsetInBytes;
      expect(header.compressionMethod, ZipFile.zipCompressionDeflate);
      expect(header.generalPurposeBitFlag & 8, 0);
      for (final change in <void Function(ByteData)>[
        (b) => b.setUint32(central + 16, 0, Endian.little),
        (b) => b.setUint32(local + 14, 0, Endian.little),
        (b) {
          b.setUint32(central + 16, 0, Endian.little);
          b.setUint32(local + 14, 0, Endian.little);
        },
        for (final delta in [-1, 1])
          (b) => b.setUint32(central + 24, large.length + delta, Endian.little),
        (b) => b.setUint32(
          central + 20,
          header.compressedSize ~/ 2,
          Endian.little,
        ),
        (b) => b.setUint8(payload, 0xff),
      ]) {
        final damaged = Uint8List.fromList(zip);
        change(ByteData.sublistView(damaged));
        expect(() => decodeLottieBytes(damaged), throwsFormatException);
      }
    });
  });

  test('rejects invalid manifests, unsafe entries and missing JSON', () {
    for (final data in <Object>[
      [0xff],
      utf8.encode('{'),
      [],
      {},
      {...manifest, 'version': '3'},
      {...manifest, 'animations': []},
      {
        ...manifest,
        'animations': [
          {'id': 'ok'},
          {'id': 'ok'},
        ],
      },
      {
        ...manifest,
        'animations': [
          {'id': '../ok'},
        ],
      },
      {
        ...manifest,
        'initial': {'animation': 'missing'},
      },
      Uint8List(256 * 1024 + 1),
    ]) {
      final zip = bundleBytes({'manifest.json': data, 'a/ok.json': raw});
      expect(() => decodeLottieBytes(zip), throwsFormatException);
    }
    for (final path in ['../x', '/x', 'a/./x', 'a//x', 'C:/x']) {
      final zip = bundleBytes({
        'manifest.json': manifest,
        'a/ok.json': raw,
        path: raw,
      });
      expect(() => decodeLottieBytes(zip), throwsFormatException, reason: path);
    }
    for (final zip in [
      [0x50, 0x4b],
      bundleBytes({'a/ok.json': raw}),
      bundleBytes({'manifest.json': manifest, 'a/other.json': raw}),
      bundleBytes({
        'manifest.json': manifest,
        'a/ok.json': raw,
        for (var i = 0; i < 1023; i++) 'i/$i': <int>[],
      }),
    ]) {
      expect(() => decodeLottieBytes(zip), throwsFormatException);
    }
  });

  test(
    'verifies only selected entry CRC, bounds output and rejects aliases',
    () {
      final zip = bundleBytes({
        'manifest.json': manifest,
        'a/ok.json': raw,
        'a/no.json': raw,
      });
      final directory = ZipDirectory()..read(InputMemoryStream(zip));
      final offset = directory.centralDirectoryOffset;
      final data = ByteData.sublistView(zip);
      int next(int at) =>
          at +
          46 +
          [
            28,
            30,
            32,
          ].fold<int>(0, (n, i) => n + data.getUint16(at + i, Endian.little));
      final selected = next(offset);
      final unused = next(selected);
      // Damage the central-directory CRC of an unused entry.
      zip[unused + 16] ^= 1;
      expect(decodeLottieBytes(zip), raw);
      for (final change in <void Function(Uint8List)>[
        // ZipEncoder normalizes backslashes, so edit the directory directly.
        (b) => b[unused + 46 + 1] = 0x5c,
        (b) => b[offset + 16] ^= 1,
        (b) => b[selected + 16] ^= 1,
        (b) => b[selected + 8] |= 1,
        (b) => b[selected + 10] = 12,
        (b) => b[selected + 41] = 0xa0,
        (b) =>
            ByteData.sublistView(b).setUint32(selected + 24, 1, Endian.little),
        (b) => b.setAll(unused + 46, 'a/ok.json'.codeUnits),
      ]) {
        final corrupted = Uint8List.fromList(zip);
        change(corrupted);
        expect(() => decodeLottieBytes(corrupted), throwsFormatException);
      }
    },
  );

  test(
    'unused images are skipped, selected image layers without refId keep diagnostics',
    () {
      final bytes = bundleBytes({
        'manifest.json': {
          'version': '2',
          'animations': [
            {'id': 'ok'},
            {'id': 'image'},
          ],
        },
        'a/ok.json': raw,
        'a/image.json': animation(32, type: 2),
        'i/img.png': Uint8List(8192),
      });
      expect(decodeLottieBytes(bytes, maximumBytes: raw.length), raw);
      for (final compliance in FastLottieCompliance.values) {
        expect(
          () => LottieScene.fromBytes(
            bytes,
            options: FastLottieOptions(
              animationId: 'image',
              compliance: compliance,
            ),
          ),
          throwsA(
            isA<UnsupportedLottieException>().having(
              (e) => e.jsonPath,
              'path',
              r'$.layers[0].refId',
            ),
          ),
        );
      }
    },
  );
}
