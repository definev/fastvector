import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:test/test.dart';

import '../../../test/fixture_support.dart' show bytes, fixture, repositoryFile;

void main() {
  test('repeated Noto precomps retain the animated parent on every fork', () {
    for (final (name, indices) in [
      ('1f3ce_fe0f', [1, 2]),
      ('1f608', [1]),
      ('1f972', [13]),
    ]) {
      final scene = LottieScene.fromBytes(
        repositoryFile(
          'test/fixtures/tgs/NotoEmoji/emoji_u$name.tgs',
        ).readAsBytesSync(),
      );
      final fork = scene.fork();
      addTearDown(scene.dispose);
      addTearDown(fork.dispose);
      final count = (scene.end - scene.start).ceil();
      for (final i in indices) {
        expect(scene.canonicalSourceFrame(i, count), isNot(0), reason: name);
        expect(
          fork.canonicalSourceFrame(i, count),
          scene.canonicalSourceFrame(i, count),
        );
      }
    }
  });

  test('animated gradient colors and cache key match across Map and bytes', () {
    final tgs = repositoryFile(
      'benchmark/fixtures/tgs/tg_topics_1.tgs',
    ).readAsBytesSync();
    final json = utf8.decode(decodeLottieBytes(tgs));
    final fromMap = LottieScene.compile(
      jsonDecode(json) as Map<String, dynamic>,
      const FastLottieOptions(),
    );
    final fromTgs = LottieScene.fromBytes(tgs);
    // An escaped key routes compilation through the packed JSON reader.
    final fromEscapedJson = LottieScene.fromBytes(
      utf8.encode(json.replaceFirst('"fr":', r'"\u0066r":')),
    );
    addTearDown(fromMap.dispose);
    addTearDown(fromTgs.dispose);
    addTearDown(fromEscapedJson.dispose);

    final reference = LottieSoftwareSession(
      fromMap,
      pixelWidth: 128,
      pixelHeight: 128,
      preferNative: false,
    );
    addTearDown(reference.dispose);
    for (final scene in [fromTgs, fromEscapedJson]) {
      expect(scene.contentKey, fromMap.contentKey);
      final candidate = LottieSoftwareSession(
        scene,
        pixelWidth: 128,
        pixelHeight: 128,
        preferNative: false,
      );
      addTearDown(candidate.dispose);
      for (final frame in [0.0, 20.0, 36.0, 90.5, 125.0, 142.0, 179.0, 0.0]) {
        final expected = reference.renderFrame(frame);
        expect(
          candidate.renderFrame(frame),
          orderedEquals(expected),
          reason: 'frame $frame',
        );
      }
    }
  });

  test(
    'gzip is detected by magic, verified, and bounded before JSON parsing',
    () {
      final raw = bytes(fixture('icon'));
      final compressed = const GZipEncoder().encode(raw);
      expect(decodeLottieBytes(compressed), raw);
      final scene = LottieScene.fromBytes(compressed);
      addTearDown(scene.dispose);
      expect((scene.width, scene.height), (256, 256));
      expect(
        () => decodeLottieBytes(compressed, maximumBytes: raw.length - 1),
        throwsException,
      );
      expect(
        () => decodeLottieBytes(raw, maximumBytes: raw.length - 1),
        throwsFormatException,
      );
      final corrupt = compressed.toList();
      corrupt[corrupt.length - 8] ^=
          1; // Damage gzip CRC, leaving its JSON intact.
      expect(() => decodeLottieBytes(corrupt), throwsException);
      expect(
        () => decodeLottieBytes(compressed.sublist(0, 10)),
        throwsException,
      );
      expect(
        () => decodeLottieBytes(compressed.sublist(0, compressed.length - 5)),
        throwsException,
      );
    },
  );
  test('multi-member RFC 1952 gzip payloads fail fast on native', () {
    final raw = bytes(fixture('icon'));
    final split = raw.length ~/ 2;
    final multiMember = <int>[
      ...const GZipEncoder().encode(raw.sublist(0, split)),
      ...const GZipEncoder().encode(raw.sublist(split)),
    ];
    expect(() => decodeLottieBytes(multiMember), throwsFormatException);
  });
  test('background compilation preserves unsupported-op JSON paths', () async {
    final raw = fixture('icon');
    raw['layers'][0]['shapes'].add({'ty': 'zz'});
    await expectLater(
      LottieScene.fromBytesAsync(bytes(raw)),
      throwsA(
        isA<UnsupportedLottieException>().having(
          (e) => e.jsonPath,
          'path',
          contains('.ty'),
        ),
      ),
    );
  });
}
