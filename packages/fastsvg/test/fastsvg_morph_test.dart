import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _menuSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
    'fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">'
    '<line x1="4" y1="6" x2="20" y2="6"/>'
    '<line x1="4" y1="12" x2="20" y2="12"/>'
    '<line x1="4" y1="18" x2="20" y2="18"/>'
    '</svg>';

const _closeSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
    'fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">'
    '<line x1="6" y1="6" x2="18" y2="18"/>'
    '<line x1="18" y1="6" x2="6" y2="18"/>'
    '</svg>';

const _playSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
    '<path d="M8 5v14l11-7z" fill="#FF3B30"/>'
    '</svg>';

const _pauseSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
    '<rect x="6" y="5" width="4" height="14" fill="#007AFF"/>'
    '<rect x="14" y="5" width="4" height="14" fill="#007AFF"/>'
    '</svg>';

void main() {
  group('FastSvgMorph (controlled)', () {
    testWidgets('renders and updates smoothly with AnimationController', (
      tester,
    ) async {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: IconTheme(
              data: const IconThemeData(color: Color(0xFF112233)),
              child: FastSvgMorph.strings(
                from: _menuSvg,
                to: _closeSvg,
                progress: controller,
                width: 48,
                height: 48,
                semanticsLabel: 'Menu toggle',
              ),
            ),
          ),
        ),
      );

      expect(find.byType(FastSvgMorph), findsOneWidget);
      expect(tester.getSize(find.byType(FastSvgMorph)), const Size(48, 48));
      expect(find.bySemanticsLabel('Menu toggle'), findsOneWidget);

      controller.value = 0.25;
      await tester.pump();
      controller.value = 0.5;
      await tester.pump();
      controller.value = 1.0;
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports precomputed FastSvgMorphPlan and RTL mirroring', (
      tester,
    ) async {
      final plan = FastSvgMorphPlan.fromStrings(_playSvg, _pauseSvg);
      final progress = AlwaysStoppedAnimation<double>(0.5);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: FastSvgMorph.plan(
              plan: plan,
              progress: progress,
              width: 64,
              height: 64,
              matchTextDirection: true,
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(FastSvgMorph)), const Size(64, 64));
      expect(tester.takeException(), isNull);
    });
  });

  group('AnimatedFastSvg (implicit & interruptible)', () {
    testWidgets('animates on scene change and invokes onEnd when settled', (
      tester,
    ) async {
      var endCount = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedFastSvg.string(
              _playSvg,
              width: 48,
              height: 48,
              spring: FastSvgMorphSprings.snappy,
              onEnd: () => endCount++,
            ),
          ),
        ),
      );
      expect(endCount, 0);

      // Retarget to pause SVG.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedFastSvg.string(
              _pauseSvg,
              width: 48,
              height: 48,
              spring: FastSvgMorphSprings.snappy,
              onEnd: () => endCount++,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(endCount, 0);

      await tester.pumpAndSettle();
      expect(endCount, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('handles mid-flight interruption cleanly without jumping', (
      tester,
    ) async {
      var endCount = 0;
      final sA = FastSvgDocument.parse(_playSvg);
      final sB = FastSvgDocument.parse(_pauseSvg);
      final sC = FastSvgDocument.parse(_closeSvg);

      Widget buildFor(FastSvgScene scene) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: AnimatedFastSvg.scene(
            scene,
            width: 48,
            height: 48,
            spring: FastSvgMorphSprings.bouncy,
            currentColor: const Color(0xFF000000),
            onEnd: () => endCount++,
          ),
        ),
      );

      await tester.pumpWidget(buildFor(sA));
      await tester.pumpWidget(buildFor(sB));
      await tester.pump(const Duration(milliseconds: 60));
      expect(endCount, 0);

      // Interrupt mid-flight and redirect to sC.
      await tester.pumpWidget(buildFor(sC));
      await tester.pump(const Duration(milliseconds: 40));
      // Interrupt a second time back to sA.
      await tester.pumpWidget(buildFor(sA));

      await tester.pumpAndSettle();
      expect(endCount, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('respects MediaQuery.disableAnimations by snapping cleanly', (
      tester,
    ) async {
      var endCount = 0;

      Widget buildFor(String svg) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedFastSvg.string(
              svg,
              width: 48,
              height: 48,
              onEnd: () => endCount++,
            ),
          ),
        ),
      );

      await tester.pumpWidget(buildFor(_menuSvg));
      await tester.pumpWidget(buildFor(_closeSvg));
      await tester.pump();
      expect(endCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnimatedFastSvg.asset auto-morphs when assetName changes', (
      tester,
    ) async {
      final bundle = _MapAssetBundle({
        'assets/play.svg': _playSvg,
        'assets/pause.svg': _pauseSvg,
      });
      final cache = FastSvgSceneCache();
      var endCount = 0;

      Widget buildFor(String asset) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: AnimatedFastSvg.asset(
            asset,
            bundle: bundle,
            sceneCache: cache,
            width: 48,
            height: 48,
            placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
            onEnd: () => endCount++,
          ),
        ),
      );

      await tester.pumpWidget(buildFor('assets/play.svg'));
      expect(find.byKey(const Key('loading')), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byKey(const Key('loading')), findsNothing);
      expect(endCount, 0);

      // Switch asset -> keeps showing previous scene while loading, then morphs.
      await tester.pumpWidget(buildFor('assets/pause.svg'));
      expect(find.byKey(const Key('loading')), findsNothing);
      await tester.pumpAndSettle();
      expect(endCount, 1);

      // Switching back hits FastSvgSceneCache synchronously and morphs again.
      await tester.pumpWidget(buildFor('assets/play.svg'));
      await tester.pumpAndSettle();
      expect(endCount, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnimatedFastSvg.file auto-morphs between local files', (
      tester,
    ) async {
      final dir = Directory.systemTemp.createTempSync('fastsvg_morph_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final f1 = File('${dir.path}/play.svg')..writeAsStringSync(_playSvg);
      final f2 = File('${dir.path}/pause.svg')..writeAsStringSync(_pauseSvg);
      final cache = FastSvgSceneCache();
      var endCount = 0;

      Widget buildFor(File file) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: AnimatedFastSvg.file(
            file,
            sceneCache: cache,
            width: 48,
            height: 48,
            onEnd: () => endCount++,
          ),
        ),
      );

      Future<void> waitForCache(int expected) async {
        for (var i = 0; i < 20 && cache.length < expected; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump();
        }
      }

      await tester.pumpWidget(buildFor(f1));
      await waitForCache(1);
      await tester.pumpAndSettle();
      expect(cache.length, 1);
      expect(endCount, 0);

      await tester.pumpWidget(buildFor(f2));
      await waitForCache(2);
      await tester.pumpAndSettle();
      expect(cache.length, 2);
      expect(endCount, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'AnimatedFastSvg.network auto-morphs, cancels stale loads, and supports retry',
      (tester) async {
        final cache = FastSvgSceneCache();
        final cancelledUrls = <String>[];
        var shouldFail = false;
        var endCount = 0;
        final slowCompleter = Completer<Uint8List>();

        Future<Uint8List> loader(
          Uri uri, {
          Map<String, String>? headers,
          FastSvgCancelToken? cancelToken,
        }) {
          cancelToken?.addCancelListener(() => cancelledUrls.add('$uri'));
          if (shouldFail) {
            return Future<Uint8List>.error(
              FastSvgNetworkException(uri, 'offline'),
            );
          }
          if (uri.path == '/slow.svg') return slowCompleter.future;
          final body = uri.path == '/play.svg' ? _playSvg : _pauseSvg;
          return Future<Uint8List>.value(Uint8List.fromList(utf8.encode(body)));
        }

        Widget buildFor(String url) => Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedFastSvg.network(
              url,
              networkLoader: loader,
              sceneCache: cache,
              width: 48,
              height: 48,
              onEnd: () => endCount++,
              errorBuilder: (_, _, retry) => GestureDetector(
                key: const Key('retry'),
                behavior: HitTestBehavior.opaque,
                onTap: retry,
                child: const SizedBox(width: 48, height: 48),
              ),
            ),
          ),
        );

        await tester.pumpWidget(buildFor('https://example.com/play.svg'));
        await tester.pumpAndSettle();
        expect(endCount, 0);

        // Start a slow request, then interrupt by switching to /pause.svg.
        await tester.pumpWidget(buildFor('https://example.com/slow.svg'));
        await tester.pump();
        await tester.pumpWidget(buildFor('https://example.com/pause.svg'));
        await tester.pumpAndSettle();
        expect(cancelledUrls, contains('https://example.com/slow.svg'));
        expect(endCount, 1);

        // Error + retry recovery.
        shouldFail = true;
        await tester.pumpWidget(buildFor('https://example.com/new.svg'));
        await tester.pump();
        expect(find.byKey(const Key('retry')), findsOneWidget);

        shouldFail = false;
        await tester.tap(find.byKey(const Key('retry')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('retry')), findsNothing);
        expect(endCount, 2);
      },
    );

    testWidgets(
      'AnimatedFastSvg.source morphs seamlessly across mixed source types',
      (tester) async {
        final bundle = _MapAssetBundle({'assets/play.svg': _playSvg});
        final cache = FastSvgSceneCache();
        var endCount = 0;

        Widget buildFor(FastSvgSource source) => Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedFastSvg.source(
              source,
              sceneCache: cache,
              width: 48,
              height: 48,
              palette: const FastSvgPalette.monochrome(Color32(0xFF00AAFF)),
              onEnd: () => endCount++,
            ),
          ),
        );

        await tester.pumpWidget(
          buildFor(FastSvgSource.asset('assets/play.svg', bundle: bundle)),
        );
        await tester.pumpAndSettle();
        expect(endCount, 0);

        await tester.pumpWidget(
          buildFor(
            FastSvgSource.network(
              'https://example.com/pause.svg',
              networkLoader: (_, {headers, cancelToken}) async =>
                  Uint8List.fromList(utf8.encode(_pauseSvg)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(endCount, 1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('FastSvgMorph.assets and FastSvgMorph.frames render cleanly', (
      tester,
    ) async {
      final bundle = _MapAssetBundle({
        'assets/play.svg': _playSvg,
        'assets/pause.svg': _pauseSvg,
      });
      final cache = FastSvgSceneCache();
      final controller = AnimationController(
        vsync: tester,
        value: 0.5,
        duration: const Duration(milliseconds: 100),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: FastSvgMorph.assets(
              from: 'assets/play.svg',
              to: 'assets/pause.svg',
              bundle: bundle,
              sceneCache: cache,
              progress: controller,
              width: 48,
              height: 48,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final plan = FastSvgMorphPlan.fromStrings(_playSvg, _pauseSvg);
      final frames = FastSvgMorphFrames(plan, const Size.square(48), const [
        0.0,
        0.5,
        1.0,
      ]);
      addTearDown(frames.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: FastSvgMorph.frames(
              frames: frames,
              progress: controller,
              width: 48,
              height: 48,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(frames.recordedCount, 1);
      expect(tester.takeException(), isNull);
    });
  });
}

final class _MapAssetBundle extends CachingAssetBundle {
  _MapAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final svg = assets[key];
    if (svg == null) {
      throw FlutterError('Missing test asset: $key');
    }
    final bytes = Uint8List.fromList(utf8.encode(svg));
    return ByteData.sublistView(bytes);
  }
}
