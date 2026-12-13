import 'package:archive/archive.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastlottie_core/playback.dart';
import 'package:test/test.dart';

import 'vector_features_test.dart'
    show bytes, doc, fill, load, pixel, prop, rect, session, themed;

const indexed = FastLottieOptions(indexProperties: true);
Map<String, dynamic> named({
  Map<String, dynamic>? transform,
  Map<String, dynamic>? paint,
}) {
  final data = doc([
    {
      'ty': 'gr',
      'nm': 'Icon',
      'it': [
        rect(16, 12),
        {'nm': 'Ink', ...?paint, if (paint == null) ...fill()},
      ],
    },
  ]);
  data['layers'][0]['nm'] = 'Badge';
  if (transform != null) data['layers'][0]['ks'] = transform;
  return data;
}

void main() {
  final ink = LottieTarget.path(['**', 'Ink']);
  final badge = LottieTarget.path(['Badge']);
  final group = LottieTarget.path(['Badge', '*']);
  final blue = FastLottieStyle(values: [ink.rgb(255)]);
  test('defaults have no index or path metadata, including playback forks', () {
    final raw = bytes(named());
    final base = load(raw);
    final fork = base.fork();
    addTearDown(fork.dispose);
    for (final scene in [base, fork]) {
      expect(scene.bindings, isEmpty);
      expect(scene.needsVectorWorker, isFalse);
      expect(scene.options.style, same(FastLottieStyle.empty));
      expect(scene.withStyle(), same(scene));
      expect(() => scene.withStyle(blue), throwsStateError);
    }
    final other = load(raw, indexed);
    expect(other.contentKey, base.contentKey);
    expect(
      other.bindings
          .where((b) => b.property == LottieProperty.color)
          .single
          .path,
      ['Badge', 'Icon', 'Ink'],
    );
    expect(other.workerScene.bindings, isEmpty);
    expect(other.withStyle(blue).reuseVectorFork(fork), isNull);
  });

  test(
    'JSON and TGS follow original RGB, path, merge order and reset',
    () async {
      final raw = bytes(named());
      final palette = FastLottieStyle(
        values: [LottieTarget.originalRgb(0xff0000).rgb(0x00ff00)],
      );
      for (final source in [raw, const GZipEncoder().encode(raw)]) {
        final original = await LottieScene.fromBytesAsync(
          source,
          options: indexed,
        );
        addTearDown(original.dispose);
        expect(pixel(original), 0xffff0000);
        final green = original.withStyle(palette);
        final changed = green.withStyle(palette.merge(blue));
        expect(pixel(changed), 0xff0000ff);
        expect(pixel(green), 0xff00ff00);
        expect(pixel(original), 0xffff0000);
        expect(changed.withStyle().contentKey, original.contentKey);
        expect(
          changed.contentKey,
          load(source, FastLottieOptions(style: blue)).contentKey,
        );
        expect(
          changed.withStyle(blue).withStyle(palette).contentKey,
          green.contentKey,
        );
        expect(changed.sharesAnimationWith(original), isTrue);
      }
    },
  );

  test('layer and group transforms, opacity, and stroke width match authored tracks', () {
    final stroke = {
      'ty': 'st',
      'c': prop([1, 0, 0]),
      'w': prop(2),
      'o': prop(80),
    };
    final raw = bytes(named(paint: stroke));
    final style = FastLottieStyle(
      values: [
        ink.strokeWidth(4),
        ink.multiplyOpacity(.5),
        badge.positionXY(4, 2),
        badge.translateXY(1, 1),
        badge.rotation(20),
        badge.rotateBy(-10),
        badge.scaleXY(.4, .5),
        badge.scaleBy(2),
      ],
    );
    final base = load(raw, indexed);
    final edited = base.withStyle(style);
    final expected = load(
      bytes(
        named(
          paint: {...stroke, 'w': prop(4), 'o': prop(40)},
          transform: {
            'p': prop([5, 3]),
            'r': prop(10),
            's': prop([80, 100]),
          },
        ),
      ),
    );
    expect(edited.contentKey, expected.contentKey);
    expect(session(edited).renderFrame(0), session(expected).renderFrame(0));
    expect(
      pixel(base.withStyle(FastLottieStyle(values: [group.opacity(0)])), 10),
      0,
    );
    expect(pixel(base, 10), isNot(0));
  });

  test(
    'scalar slot defaults and live edits work with color themes and reset',
    () {
      final data =
          named(
              paint: {
                ...fill('ink'),
                'o': {...prop(100), 'sid': 'alpha'},
              },
            )
            ..['slots'] = {
              'alpha': {'p': prop(50)},
            };
      final scene = load(bytes(data), indexed);
      expect(pixel(scene) >>> 24, closeTo(128, 1));
      final alpha = LottieTarget.slot('alpha');
      final style = FastLottieStyle(values: [alpha.opacity(.25)]);
      expect(pixel(scene.withStyle(style)) >>> 24, closeTo(64, 1));
      final bundle = load(themed(), indexed);
      final custom = bundle.withStyle(
        FastLottieStyle(
          themeId: 'green',
          values: [
            LottieTarget.slot('ink').rgb(0xff0000),
            LottieTarget.path(['*']).opacity(.5),
          ],
        ),
      );
      expect(pixel(custom) >>> 24, closeTo(128, 1));
      expect(pixel(custom) & 255, 0);
      expect(
        pixel(custom.withStyle(FastLottieStyle(themeId: 'green'))),
        0xff00ff00,
      );
      expect(custom.withStyle().contentKey, bundle.contentKey);
    },
  );

  test('gradient overrides keep stop offsets and alpha', () {
    Map<String, dynamic> gradient(List<int> rgb) => {
      'ty': 'gf',
      't': 1,
      's': prop([0, 0]),
      'e': prop([32, 0]),
      'g': {
        'p': 2,
        'k': prop([0, ...rgb, 1, 0, 1, 0, 0, .2, 1, 1]),
      },
    };
    final original = load(bytes(named(paint: gradient([1, 0, 0]))), indexed);
    final expected = load(bytes(named(paint: gradient([0, 0, 1]))));
    final edited = original.withStyle(
      FastLottieStyle(
        values: [
          ink.gradientRgb([255, 0xff00]),
        ],
      ),
    );
    expect(edited.contentKey, expected.contentKey);
    expect(session(edited).renderFrame(0), session(expected).renderFrame(0));
    expect(
      () => original.withStyle(
        FastLottieStyle(
          values: [
            ink.gradientRgb([255]),
          ],
        ),
      ),
      throwsArgumentError,
    );
  });

  test('held and interpolated replacements survive reverse seeks and relative edits', () {
    final raw = bytes(named());
    final base = load(raw, indexed);
    final style = FastLottieStyle(
      values: [
        ink.opacityKeyframes([
          (frame: 0, value: 0, hold: false),
          (frame: 10, value: 1, hold: true),
          (frame: 20, value: 0, hold: false),
        ]),
        ink.multiplyOpacity(.8),
        badge.positionXYKeyframes([
          (frame: 0, value: (0, 0), hold: false),
          (frame: 10, value: (4, 0), hold: false),
        ]),
        badge.translateXY(1, 0),
        ink.rgbKeyframes([
          (frame: 0, value: 0xff0000, hold: false),
          (frame: 10, value: 255, hold: false),
        ]),
      ],
    );
    final changed = base.withStyle(style);
    expect(changed.isStatic, isFalse);
    expect(changed.canonicalSourceFrame(17, 30), 10);
    final player = session(changed);
    for (final t in [0, 5, 10, 17, 21, 5, 10]) {
      final pixels = player.renderFrame(t.toDouble());
      final center = pixels[528];
      expect(
        center >>> 24,
        closeTo(
          t >= 20
              ? 0
              : t >= 10
              ? 204
              : t * 20.4,
          1,
        ),
      );
      if (t == 5) expect((center >> 16) & 255, center & 255);
      if (t == 10) expect(pixels[16 * 32 + 26], 0xcc0000cc);
    }
    expect(changed.withStyle().isStatic, isTrue);
    expect(pixel(base), 0xffff0000);
  });

  test('repeated precomps share data but bind paths by instance', () {
    final data = doc([])
      ..['assets'] = [
        {'id': 'icon', 'layers': named()['layers']},
      ]
      ..['layers'] = [
        for (final (name, x) in [('Left', -8), ('Right', 8)])
          {
            'nm': name,
            'ty': 0,
            'refId': 'icon',
            'ks': {
              'p': prop([x, 0]),
            },
          },
      ];
    final base = load(bytes(data), indexed);
    final target = LottieTarget.path(['Right', '**', 'Ink']);
    final changed = base.withStyle(FastLottieStyle(values: [target.rgb(255)]));
    expect(pixel(changed, 8), 0xffff0000);
    expect(pixel(changed, 24), 0xff0000ff);
    expect(pixel(base, 24), 0xffff0000);
    expect(changed.withStyle().contentKey, base.contentKey);
  });

  test('immutable selector snapshots, ranges and invalid keyframes', () {
    final path = ['Badge'];
    final target = LottieTarget.path(path);
    path.clear();
    expect(target, badge);
    expect(() => target.names.clear(), throwsUnsupportedError);
    expect(() => target.opacity(1.1), throwsRangeError);
    expect(() => target.rotation(double.nan), throwsArgumentError);
    expect(() => target.strokeWidth(-1), throwsRangeError);
    expect(() => target.opacityKeyframes([]), throwsArgumentError);
    expect(
      () => target.rotationKeyframes([
        (frame: 1, value: 2, hold: false),
        (frame: 1, value: 3, hold: false),
      ]),
      throwsArgumentError,
    );
    expect(
      () => LottieTarget.originalRgb(255).rotation(5),
      throwsArgumentError,
    );
  });
}
