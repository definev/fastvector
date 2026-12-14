import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie/src/flutter/composition.dart'
    show CompositionPlayback;
import 'package:fastlottie/src/flutter/player.dart' show PlaybackSampling;
import 'package:fastlottie_core/fastlottie_core.dart' show RasterScene;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _animation(int width) => utf8.encode(
  jsonEncode({
    'fr': 30,
    'ip': 0,
    'op': 30,
    'w': width,
    'h': 32,
    'layers': [
      {
        'ty': 1,
        'ip': 4,
        'op': 25,
        'ks': <String, Object>{},
        'sw': 16,
        'sh': 16,
        'sc': '#00ff00',
      },
    ],
  }),
);

Uint8List _bundle({bool store = false}) {
  final archive = Archive()
    ..add(
      ArchiveFile.string(
        'manifest.json',
        '{"version":"2","animations":[{"id":"first"},{"id":"second"}]}',
      ),
    )
    ..add(ArchiveFile.bytes('a/first.json', _animation(32)))
    ..add(
      ArchiveFile.bytes('a/second.json', _animation(64))
        ..compression = store ? CompressionType.none : CompressionType.deflate,
    );
  return ZipEncoder().encodeBytes(archive);
}

class _Bundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    expect(key, 'status.lottie');
    final bytes = _bundle(store: true);
    return ByteData.sublistView(Uint8List.fromList([0, ...bytes]), 1);
  }
}

Future<FastLottieComposition> _loaded(WidgetTester tester) async {
  for (var i = 0; i < 100 && find.byType(FastLottie).evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  return tester.widget<FastLottie>(find.byType(FastLottie)).composition;
}

Uint8List _themedBundle({bool outline = false}) {
  final doc = {
    'fr': 30,
    'ip': 0,
    'op': 30,
    'w': 32,
    'h': 32,
    'layers': [
      {
        'ty': 4,
        'ks': <String, Object>{},
        'shapes': [
          {
            'ty': 'rc',
            'p': {
              'k': [8, 16],
            },
            's': {
              'k': [12, 12],
            },
          },
          {
            'ty': 'fl',
            'c': {
              'k': [1, 0, 0],
              'sid': 'primary',
            },
          },
          if (outline)
            {
              'ty': 'st',
              'w': {'k': 2},
              'c': {
                'sid': 'outline',
                'k': [1, 1, 1],
              },
            },
          {
            'ty': 'rd',
            'r': {'k': 6},
          },
          {
            'ty': 'rp',
            'c': {'k': 2},
            'tr': {
              'p': {
                'k': [16, 0],
              },
            },
          },
        ],
      },
    ],
  };
  final archive = Archive();
  void add(String name, Object value) =>
      archive.add(ArchiveFile.string(name, jsonEncode(value)));
  add('manifest.json', {
    'version': '2',
    'animations': [
      {'id': 'main'},
    ],
    'themes': [
      {'id': 'green'},
      {'id': 'pulse'},
    ],
  });
  add('a/main.json', doc);
  add('t/green.json', {
    'rules': [
      {
        'id': 'primary',
        'type': 'Color',
        'value': [0, 1, 0],
      },
    ],
  });
  add('t/pulse.json', {
    'rules': [
      {
        'id': 'primary',
        'type': 'Color',
        'keyframes': [
          {
            'frame': 0,
            'value': [0, 1, 0],
            'hold': true,
          },
          {
            'frame': 12,
            'value': [0, 0, 1],
          },
        ],
      },
    ],
  });
  return ZipEncoder().encodeBytes(archive);
}

Future<Uint8List> _draw(FastLottieComposition composition) async {
  final player = FastLottiePlayer(composition);
  try {
    return await _pixels(player);
  } finally {
    player.dispose();
  }
}

Future<Uint8List> _pixels(
  FastLottiePlayer player, [
  double progress = 0,
]) async {
  final recorder = ui.PictureRecorder();
  player.draw(Canvas(recorder), const Rect.fromLTWH(0, 0, 32, 32), progress);
  final picture = recorder.endRecording();
  final image = await picture.toImage(32, 32);
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(data!);
}

FastLottieStyle _style({String? theme, Map<String, Color>? colors}) =>
    FastLottieStyle(
      themeId: theme,
      values: [
        if (colors != null)
          for (final e in colors.entries)
            LottieTarget.slot(e.key).color(e.value),
      ],
    );
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const second = FastLottieOptions(animationId: 'second');
  const vector = FastLottieRenderMode.vector();
  test(
    'vector edits transfer playback state without sharing pictures or colors',
    () async {
      final zip = _themedBundle();
      final base = FastLottieComposition.fromBytes(zip)..prepareForPlayback();
      final green = base.withStyle(_style(theme: 'green'));
      final blue = green.withStyle(
        _style(colors: const {'primary': Color(0xff0000ff)}),
      );
      final shared = FastLottiePictureCache();
      addTearDown(shared.dispose);
      final mode = FastLottieRenderMode.vector(pictureCache: shared);
      final sibling = FastLottiePlayer(base);
      addTearDown(sibling.dispose);
      var player = FastLottiePlayer(base, mode: mode);
      addTearDown(() => player.dispose());
      final redPixels = await _pixels(player);
      expect(player.debugHasScene, isTrue);
      expect(await _pixels(sibling), redPixels);
      for (final target in [green, blue, blue.withStyle(), green]) {
        final next = FastLottiePlayer(target, mode: mode)
          ..inheritVectorScene(player);
        expect(player.debugHasScene, isFalse);
        expect(next.debugHasScene, isTrue);
        player.dispose();
        player = next;
        final reference = FastLottieComposition.fromBytes(
          zip,
          options: target.options,
        );
        expect(await _pixels(player), await _draw(reference));
        expect(target.contentKey, reference.contentKey);
        expect(await _pixels(sibling), redPixels);
        expect(await _draw(base), redPixels);
      }
      expect(shared.hits, greaterThan(0));
      player.dispose();
      final recycled = green.takeScene();
      expect(recycled.options, green.options);
      expect(recycled.contentKey, green.contentKey);
      recycled.dispose();
      expect(await _draw(base), redPixels);
    },
  );

  test('private vector cache waits one draw after each transfer', () async {
    final base = FastLottieComposition.fromBytes(_themedBundle());
    var current = base;
    var player = FastLottiePlayer(base);
    addTearDown(() => player.dispose());
    await _pixels(player);
    expect(player.cachedFrames, 1);
    for (final rgb in [0x123456, 0xabcdef, 0xff0000]) {
      current = current.withStyle(
        FastLottieStyle(values: [LottieTarget.slot('primary').rgb(rgb)]),
      );
      final next = FastLottiePlayer(current)..inheritVectorScene(player);
      player.dispose();
      player = next;
      expect(await _pixels(player), await _draw(current));
      expect(player.cachedFrames, 0);
      expect(player.cacheMisses, 1);
    }
    final cached = await _pixels(player);
    expect(player.cachedFrames, 1);
    expect(await _pixels(player), cached);
    expect(player.cacheHits, 1);
    player.clearCache();
    expect(player.cachedFrames, 0);
  });

  test(
    'root layer opacity and scale transfer private geometry across resets',
    () async {
      final zip = _themedBundle(outline: true);
      final base = FastLottieComposition.fromBytes(
        zip,
        options: const FastLottieOptions(indexProperties: true),
      )..prepareForPlayback();
      final layers = LottieTarget.path(['*']);
      final body = LottieTarget.slot('primary');
      final sibling = FastLottiePlayer(base);
      addTearDown(sibling.dispose);
      final original = await _pixels(sibling);
      var current = base;
      var player = FastLottiePlayer(base);
      addTearDown(() => player.dispose());
      expect(await _pixels(player), original);
      for (final style in [
        FastLottieStyle(values: [layers.opacity(0)]),
        FastLottieStyle(
          values: [layers.opacity(.5), layers.scaleBy(.7), body.rgb(255)],
        ),
        FastLottieStyle(themeId: 'green', values: [layers.scaleXY(.8, .6)]),
        FastLottieStyle(
          values: [
            layers.scaleBy(.5),
            layers.scaleBy(2),
            layers.multiplyOpacity(.75),
          ],
        ),
        FastLottieStyle.empty,
      ]) {
        current = current.withStyle(style);
        final next = FastLottiePlayer(current)..inheritVectorScene(player);
        expect(next.debugHasScene, isTrue);
        expect(player.debugHasScene, isFalse);
        player.dispose();
        player = next;
        final reference = FastLottieComposition.fromBytes(
          zip,
          options: current.options,
        );
        final expected = await _draw(reference);
        expect(await _pixels(player), expected);
        expect(await _draw(current), expected);
        expect(current.contentKey, reference.contentKey);
        expect(await _pixels(sibling), original);
      }
      expect(await _pixels(player), original);
      player.dispose();
      final recycled = current.takeScene();
      expect(recycled.contentKey, base.contentKey);
      recycled.dispose();
    },
  );

  test(
    'changing slot timing falls back and preserves held samples on seek',
    () async {
      final base = FastLottieComposition.fromBytes(
        _themedBundle(outline: true),
      );
      final pulse = base.withStyle(_style(theme: 'pulse'));
      final edited = pulse.withStyle(
        _style(theme: 'pulse', colors: const {'outline': Color(0xff123456)}),
      );
      final masked = edited.withStyle(
        _style(theme: 'pulse', colors: const {'primary': Color(0xffff0000)}),
      );
      final first = FastLottiePlayer(pulse);
      addTearDown(first.dispose);
      final original = await _pixels(first, .8);
      final second = FastLottiePlayer(edited)..inheritVectorScene(first);
      addTearDown(second.dispose);
      expect(second.debugHasScene, isTrue);
      final early = await _pixels(second, .1);
      final later = await _pixels(second, .8);
      const center = (16 * 32 + 8) * 4;
      expect(early.sublist(center, center + 4), [0, 255, 0, 255]);
      expect(later.sublist(center, center + 4), [0, 0, 255, 255]);
      expect(later, isNot(orderedEquals(original)));
      final reference = FastLottiePlayer(edited);
      addTearDown(reference.dispose);
      expect(later, await _pixels(reference, .8));
      final third = FastLottiePlayer(masked)..inheritVectorScene(second);
      addTearDown(third.dispose);
      expect(third.debugHasScene, isFalse);
      expect(second.debugHasScene, isTrue);
      expect(masked.isStatic, isTrue);
      expect(await _pixels(third, .8), await _draw(base));
      expect(await _pixels(second, .8), later);
      final restored = masked.withStyle(_style(theme: 'pulse'));
      expect(restored.isStatic, isFalse);
      expect(restored.canonicalFrame(24), 12);
      expect(restored.contentKey, pulse.contentKey);
      final other = FastLottiePlayer(
        FastLottieComposition.fromBytes(_themedBundle()),
      )..inheritVectorScene(third);
      addTearDown(other.dispose);
      expect(other.debugHasScene, isFalse);
    },
  );

  testWidgets('invalid theme reaches errorBuilder and recovers on rebuild', (
    tester,
  ) async {
    final zip = _themedBundle();
    Object? failure;
    Widget view(String? theme) => FastLottie.bytes(
      zip,
      mode: vector,
      animate: false,
      style: _style(theme: theme, colors: {'primary': const Color(0xff0000ff)}),
      errorBuilder: (_, error, retry) {
        failure = error;
        return const SizedBox.shrink();
      },
    );
    await tester.pumpWidget(view('missing'));
    for (var i = 0; i < 60 && failure == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(failure, isArgumentError);
    await tester.pumpWidget(view(null));
    expect(
      (await _loaded(tester)).options.style.values.single.samples.single,
      255,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('widget paints both copies on seek in vector and raster modes', (
    tester,
  ) async {
    final zip = _themedBundle();
    final progress = AnimationController(vsync: tester);
    final raster = FastLottieRasterCache(workerCount: 1, framesPerStrip: 1);
    addTearDown(progress.dispose);
    addTearDown(raster.dispose);
    final boundary = GlobalKey();
    for (final mode in [vector, FastLottieRenderMode.raster(cache: raster)]) {
      Future<void> paint({Color? color, bool faded = false}) =>
          tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(devicePixelRatio: 1),
              child: Center(
                child: RepaintBoundary(
                  key: boundary,
                  child: FastLottie.bytes(
                    zip,
                    width: 32,
                    height: 32,
                    mode: mode,
                    controller: progress,
                    options: FastLottieOptions(
                      indexProperties: true,
                      style: _style(theme: 'pulse'),
                    ),
                    style: FastLottieStyle(
                      values: [
                        if (color != null)
                          LottieTarget.slot('primary').color(color),
                        if (faded) LottieTarget.path(['*']).opacity(.4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
      await paint();
      final first = await _loaded(tester);
      expect(first.isStatic, isFalse);
      for (final (position, override, faded) in [
        (0.0, false, false),
        (0.75, false, false),
        (0.75, true, false),
        (0.75, true, true),
        (0.75, false, false),
        (0.1, false, false),
      ]) {
        await paint(
          faded: faded,
          color: override ? const Color(0xffff0000) : null,
        );
        final current = tester
            .widget<FastLottie>(find.byType(FastLottie))
            .composition;
        expect(first.sharesAnimationWith(current), isTrue);
        expect(current.isStatic, override);
        progress.value = position;
        await tester.pump();
        for (var i = 0; raster.pendingFrames > 0 && i < 200; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          // Inline web decoding and worker fallback can enqueue timers in
          // the widget binding's simulated clock.
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(raster.lastError, isNull);
        expect(
          raster.pendingFrames,
          0,
          reason:
              'progress=$position, '
              'workers=${raster.browserWorkers}, dispatches=${raster.workerDispatches}, '
              'active=${raster.debugInFlightCaptures}',
        );
        await tester.pump();
        final pixels = await tester.runAsync(() async {
          final view =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await view.toImage();
          final data = await image.toByteData();
          image.dispose();
          return Uint8List.sublistView(data!);
        });
        for (final x in [8, 24]) {
          final offset = (16 * 32 + x) * 4;
          expect(
            pixels!.sublist(offset, offset + 4),
            faded
                ? [102, 0, 0, 102]
                : override
                ? [255, 0, 0, 255]
                : position < 0.4
                ? [0, 255, 0, 255]
                : [0, 0, 255, 255],
            reason: 'mode=$mode progress=$position x=$x',
          );
        }
      }
    }
    expect(raster.workerDispatches, greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('style edits reuse network load and recover without refetch', (
    tester,
  ) async {
    final pending = Completer<Uint8List>();
    var requests = 0;
    Future<Uint8List> load(
      Uri uri, {
      Map<String, String>? headers,
      FastLottieCancelToken? cancelToken,
    }) {
      requests++;
      return pending.future;
    }

    Object? failure;
    Widget view(String theme, [Color? color]) => FastLottie.network(
      Uri.parse('https://example.org/status'),
      loader: load,
      mode: vector,
      options: FastLottieOptions(style: _style(theme: theme)),
      style: _style(colors: color == null ? null : {'primary': color}),
      errorBuilder: (_, error, retry) {
        failure = error;
        return const SizedBox();
      },
    );
    await tester.pumpWidget(view('green'));
    await tester.pumpWidget(view('pulse'));
    pending.complete(_themedBundle());
    await tester.pump();
    final pulse = await _loaded(tester);
    expect(pulse.options.style.themeId, 'pulse');
    expect(pulse.isStatic, isFalse);
    await tester.pumpWidget(view('green', const Color(0xff0000ff)));
    final blue = tester.widget<FastLottie>(find.byType(FastLottie)).composition;
    expect(blue.sharesAnimationWith(pulse), isTrue);
    expect(
      blue.options.style.values.single,
      LottieTarget.slot('primary').rgb(255),
    );
    expect(blue.isStatic, isTrue);
    await tester.pumpWidget(view('invalid'));
    expect(failure, isArgumentError);
    expect(find.byType(FastLottie), findsNothing);
    await tester.pumpWidget(view('pulse'));
    expect((await _loaded(tester)).contentKey, pulse.contentKey);
    expect(requests, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'theme and color changes reuse compilation and repaint rounded copies',
    (tester) async {
      final zip = _themedBundle();
      Future<FastLottieComposition> show({
        String? theme,
        Map<String, Color>? colors,
      }) async {
        await tester.pumpWidget(
          FastLottie.bytes(
            zip,
            mode: vector,
            animate: false,
            style: _style(colors: colors),
            options: FastLottieOptions(style: _style(theme: theme)),
          ),
        );
        return _loaded(tester);
      }

      final original = await show();
      final themed = await show(theme: 'green');
      expect(themed.contentKey, isNot(original.contentKey));
      final overrides = {'primary': const Color(0xff0000ff)};
      final custom = await show(theme: 'green', colors: overrides);
      expect(custom.contentKey, isNot(themed.contentKey));
      expect(custom.sharesAnimationWith(original), isTrue);
      expect(themed.sharesAnimationWith(original), isTrue);
      expect(custom.withStyle().contentKey, original.contentKey);
      expect(
        () => original.withStyle(
          _style(colors: const {'primary': Color(0x80ff0000)}),
        ),
        throwsArgumentError,
      );
      expect(
        await show(theme: 'green', colors: Map.of(overrides)),
        same(custom),
      );
      overrides['primary'] = const Color(0xffff0000);
      expect(
        (await show(theme: 'green', colors: overrides)).contentKey,
        original.contentKey,
      );
      for (final (comp, channel) in [(original, 0), (themed, 1), (custom, 2)]) {
        final rgba = (await tester.runAsync(() => _draw(comp)))!;
        for (final x in [8, 24]) {
          final offset = (16 * 32 + x) * 4;
          expect(rgba.sublist(offset, offset + 4), [
            for (var i = 0; i < 3; i++) i == channel ? 255 : 0,
            255,
          ]);
          expect(rgba[(10 * 32 + x - 6) * 4 + 3], 0);
        }
        if (kIsWeb) {
          expect(
            RasterScene.forWorker(
              comp.workerSource!,
              comp.options,
              comp.sceneTemplate.workerTheme,
              null,
            ).contentKey,
            comp.contentKey,
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  test(
    'asset, async and sync bytes select identical scenes and worker JSON',
    () async {
      final zip = _bundle();
      final json = _animation(64);
      final expected = FastLottieComposition.fromBytes(json);
      expect(DotLottieManifest.fromBytes(zip).animationIds, [
        'first',
        'second',
      ]);
      final compositions = [
        FastLottieComposition.fromBytes(zip, options: second),
        await FastLottieComposition.fromBytesAsync(
          zip,
          options: second,
          prepareForVector: true,
        ),
        await FastLottieComposition.loadAsset(
          'status.lottie',
          bundle: _Bundle(),
          options: second,
        ),
      ];
      zip.fillRange(0, zip.length, 0);
      for (final comp in compositions) {
        expect(comp.size, expected.size);
        expect(comp.duration, expected.duration);
        expect(comp.contentKey, expected.contentKey);
        if (kIsWeb) expect(comp.workerSource, json);
      }
    },
  );

  test(
    'vector playback matches raw JSON at the start, middle and end',
    () async {
      final selected = FastLottiePlayer(
        FastLottieComposition.fromBytes(_bundle(), options: second),
        mode: vector,
      );
      final reference = FastLottiePlayer(
        FastLottieComposition.fromBytes(_animation(64)),
        mode: vector,
      );
      addTearDown(selected.dispose);
      addTearDown(reference.dispose);
      Future<Uint8List> pixels(FastLottiePlayer player, double progress) async {
        final recorder = ui.PictureRecorder();
        player.draw(
          Canvas(recorder),
          const Rect.fromLTWH(0, 0, 64, 32),
          progress,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 32);
        final data = await image.toByteData();
        image.dispose();
        picture.dispose();
        return Uint8List.sublistView(data!);
      }

      for (final progress in [0.0, 0.5, 1.0]) {
        final frame = await pixels(selected, progress);
        expect(frame, orderedEquals(await pixels(reference, progress)));
        expect(frame.any((byte) => byte != 0), progress == 0.5);
      }
    },
  );

  testWidgets('asset and bytes reload when only the animation ID changes', (
    tester,
  ) async {
    final bundle = _Bundle();
    final zip = _bundle();
    for (final asset in [true, false]) {
      for (final options in [const FastLottieOptions(), second]) {
        await tester.pumpWidget(
          DefaultAssetBundle(
            bundle: bundle,
            child: asset
                ? FastLottie.asset(
                    'status.lottie',
                    options: options,
                    animate: false,
                    mode: vector,
                  )
                : FastLottie.bytes(
                    zip,
                    options: options,
                    animate: false,
                    mode: vector,
                  ),
          ),
        );
        expect((await _loaded(tester)).width, options == second ? 64 : 32);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'changing ID cancels pending network selection and allows retry',
    (tester) async {
      final pending = Completer<Uint8List>();
      FastLottieCancelToken? firstToken;
      final zip = _bundle();
      var calls = 0;
      Future<Uint8List> load(
        Uri uri, {
        Map<String, String>? headers,
        FastLottieCancelToken? cancelToken,
      }) async {
        calls++;
        if (calls == 1) {
          firstToken = cancelToken;
          return pending.future;
        }
        if (calls == 2) return Uint8List.fromList([0x50, 0x4b]);
        return zip;
      }

      VoidCallback? retry;
      Widget network(FastLottieOptions options) => FastLottie.network(
        Uri.parse('https://example.org/status'),
        loader: load,
        options: options,
        animate: false,
        mode: vector,
        errorBuilder: (_, error, callback) {
          expect(error, isFormatException);
          retry = callback;
          return const SizedBox();
        },
      );
      await tester.pumpWidget(network(const FastLottieOptions()));
      await tester.pumpWidget(network(second));
      expect(firstToken!.isCancelled, isTrue);
      for (var i = 0; i < 100 && retry == null; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      retry!();
      expect((await _loaded(tester)).width, 64);
      pending.complete(zip);
      await tester.pump();
      expect((await _loaded(tester)).width, 64);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
