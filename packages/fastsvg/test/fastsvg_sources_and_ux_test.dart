import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _leftArrowSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
    '<rect id="left-half" x="0" y="0" width="40" height="100" fill="#FF0000"/>'
    '<rect id="right-half" x="60" y="0" width="40" height="100" fill="#0000FF"/>'
    '</svg>';

const _greenBoxSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">'
    '<rect id="g" width="32" height="32" fill="#00FF00"/>'
    '</svg>';

class _MemoryAssetBundle extends CachingAssetBundle {
  _MemoryAssetBundle(this.assets);

  final Map<String, String> assets;
  final Map<String, int> loadCounts = {};
  Completer<void>? gate;

  @override
  Future<ByteData> load(String key) async {
    loadCounts[key] = (loadCounts[key] ?? 0) + 1;
    if (gate != null) await gate!.future;
    final content = assets[key];
    if (content == null) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    final bytes = Uint8List.fromList(utf8.encode(content));
    return ByteData.sublistView(bytes);
  }
}

void main() {
  setUp(() {
    FastSvgSceneCache.instance.clear();
  });

  group('FastSvg.asset caching, DefaultAssetBundle, package, and precache', () {
    testWidgets(
      'works inside DefaultAssetBundle without initState assertion and '
      'shares one compiled scene across multiple widgets',
      (tester) async {
        final bundle = _MemoryAssetBundle({
          'packages/design_kit/assets/icon.svg': _greenBoxSvg,
        });
        final cache = FastSvgSceneCache();

        await tester.pumpWidget(
          DefaultAssetBundle(
            bundle: bundle,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  FastSvg.asset(
                    'assets/icon.svg',
                    package: 'design_kit',
                    width: 32,
                    height: 32,
                    renderMode: FastSvgRenderMode.vector,
                    sceneCache: cache,
                  ),
                  FastSvg.asset(
                    'assets/icon.svg',
                    package: 'design_kit',
                    width: 32,
                    height: 32,
                    renderMode: FastSvgRenderMode.vector,
                    sceneCache: cache,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(bundle.loadCounts['packages/design_kit/assets/icon.svg'], 1);
        expect(cache.length, 1);
      },
    );

    testWidgets(
      'FastSvg.precacheAsset enables frame-0 rendering without placeholder',
      (tester) async {
        final bundle = _MemoryAssetBundle({'assets/star.svg': _greenBoxSvg});
        final cache = FastSvgSceneCache();

        await FastSvg.precacheAsset(
          'assets/star.svg',
          bundle: bundle,
          sceneCache: cache,
        );
        expect(bundle.loadCounts['assets/star.svg'], 1);

        var placeholderBuilt = false;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: FastSvg.asset(
              'assets/star.svg',
              bundle: bundle,
              width: 32,
              height: 32,
              renderMode: FastSvgRenderMode.vector,
              sceneCache: cache,
              placeholderBuilder: (_) {
                placeholderBuilt = true;
                return const SizedBox(key: Key('placeholder'));
              },
            ),
          ),
        );

        // Immediately resolved on frame 0 without showing placeholder.
        expect(placeholderBuilt, isFalse);
        expect(find.byKey(const Key('placeholder')), findsNothing);
        expect(bundle.loadCounts['assets/star.svg'], 1);
      },
    );

    testWidgets('renders placeholderBuilder and errorBuilder with retry', (
      tester,
    ) async {
      final gate = Completer<void>();
      final bundle = _MemoryAssetBundle({})..gate = gate;
      final cache = FastSvgSceneCache();
      VoidCallback? capturedRetry;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FastSvg.asset(
            'assets/missing.svg',
            bundle: bundle,
            width: 32,
            height: 32,
            renderMode: FastSvgRenderMode.vector,
            sceneCache: cache,
            placeholderBuilder: (_) => const SizedBox(key: Key('loading')),
            errorBuilder: (_, error, retry) {
              capturedRetry = retry;
              return const SizedBox(key: Key('error'));
            },
          ),
        ),
      );

      expect(find.byKey(const Key('loading')), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('error')), findsOneWidget);
      expect(capturedRetry, isNotNull);

      // Populate asset and invoke retry.
      bundle
        ..gate = null
        ..assets['assets/missing.svg'] = _greenBoxSvg;
      capturedRetry!();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error')), findsNothing);
      expect(bundle.loadCounts['assets/missing.svg'], 2);
    });
  });

  group('FastSvg.network', () {
    testWidgets(
      'coalesces loads, cancels on dispose, and recovers via errorBuilder retry',
      (tester) async {
        final cache = FastSvgSceneCache();
        var calls = 0;
        var shouldFail = true;
        VoidCallback? retryFn;

        Future<Uint8List> loader(
          Uri uri, {
          Map<String, String>? headers,
          FastSvgCancelToken? cancelToken,
        }) async {
          calls++;
          if (shouldFail) {
            throw FastSvgNetworkException(
              uri,
              'Simulated failure',
              statusCode: 503,
            );
          }
          return Uint8List.fromList(utf8.encode(_greenBoxSvg));
        }

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: FastSvg.network(
              'https://example.invalid/badge.svg',
              networkLoader: loader,
              width: 32,
              height: 32,
              renderMode: FastSvgRenderMode.vector,
              sceneCache: cache,
              errorBuilder: (_, error, retry) {
                retryFn = retry;
                return const SizedBox(key: Key('net-err'));
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('net-err')), findsOneWidget);
        expect(calls, 1);

        shouldFail = false;
        retryFn!();
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('net-err')), findsNothing);
        expect(calls, 2);
        expect(cache.length, 1);

        // Second widget with same URL hits memory cache immediately (no new fetch).
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: FastSvg.network(
              'https://example.invalid/badge.svg',
              networkLoader: loader,
              width: 32,
              height: 32,
              renderMode: FastSvgRenderMode.vector,
              sceneCache: cache,
            ),
          ),
        );
        expect(calls, 2);
      },
    );

    testWidgets('aborts in-flight network token when widget is disposed', (
      tester,
    ) async {
      final cache = FastSvgSceneCache();
      FastSvgCancelToken? receivedToken;
      final never = Completer<Uint8List>();

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FastSvg.network(
            'https://example.invalid/slow.svg',
            networkLoader: (uri, {headers, cancelToken}) {
              receivedToken = cancelToken;
              return never.future;
            },
            width: 32,
            height: 32,
            sceneCache: cache,
            placeholderBuilder: (_) => const SizedBox(key: Key('pending')),
          ),
        ),
      );
      expect(find.byKey(const Key('pending')), findsOneWidget);
      expect(receivedToken?.isCancelled, isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(receivedToken?.isCancelled, isTrue);
    });
  });

  group('FastSvg.file', () {
    testWidgets(
      'loads local file, detects on-disk edits via stat, and handles missing files',
      (tester) async {
        final tmpDir = await tester.runAsync(
          () => Directory.systemTemp.createTemp('fastsvg_widget_'),
        );
        addTearDown(() async {
          if (tmpDir != null && tmpDir.existsSync()) {
            tmpDir.deleteSync(recursive: true);
          }
        });

        final file = File('${tmpDir!.path}/icon.svg');
        file.writeAsStringSync(_leftArrowSvg);
        final cache = FastSvgSceneCache();

        // Precache & verify file load.
        final precached = await tester.runAsync(
          () => FastSvg.precacheFile(file, sceneCache: cache),
        );
        expect(precached!.width, 100);
        expect(cache.length, 1);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: FastSvg.file(
              file,
              width: 64,
              height: 64,
              renderMode: FastSvgRenderMode.vector,
              sceneCache: cache,
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
        expect(cache.length, 1);

        // Overwrite file on disk with a differently sized SVG.
        file.writeAsStringSync(_greenBoxSvg);
        final reloaded = await tester.runAsync(
          () => FastSvg.precacheFile(file, sceneCache: cache),
        );
        expect(reloaded!.width, 32);
        // Stale revision evicted so cache only holds the latest revision.
        expect(cache.length, 1);

        // Missing file surfaces FastSvgFileException to errorBuilder.
        Object? capturedError;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: FastSvg.file(
              File('${tmpDir.path}/missing.svg'),
              width: 32,
              height: 32,
              sceneCache: cache,
              errorBuilder: (_, error, retry) {
                capturedError = error;
                return const SizedBox(key: Key('file-err'));
              },
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('file-err')), findsOneWidget);
        expect(capturedError, isA<FastSvgFileException>());
      },
    );
  });

  group('matchTextDirection (RTL mirroring) & sync errorBuilder', () {
    testWidgets(
      'mirrors both rendered pixels and onTapNode hit-testing in RTL',
      (tester) async {
        String? tappedId;
        final repaintKey = GlobalKey();

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.rtl,
            child: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: FastSvg.string(
                  _leftArrowSvg,
                  width: 100,
                  height: 100,
                  matchTextDirection: true,
                  renderMode: FastSvgRenderMode.vector,
                  onTapNode: (hit) => tappedId = hit.nodeId,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // In RTL with matchTextDirection: true, #left-half (x: 0..40, red)
        // is mirrored onto the RIGHT side (x: 60..100), and #right-half (blue)
        // is mirrored onto the LEFT side (x: 0..40).
        final topLeft = tester.getTopLeft(find.byKey(repaintKey));
        await tester.tapAt(topLeft + const Offset(80, 50));
        await tester.pump();
        expect(tappedId, 'left-half');

        await tester.tapAt(topLeft + const Offset(20, 50));
        await tester.pump();
        expect(tappedId, 'right-half');

        // Verify actual rendered pixels are mirrored (left is blue, right is red).
        final boundary =
            repaintKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final bytes = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.0);
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          image.dispose();
          return data!.buffer.asUint8List();
        });
        final leftIdx = (50 * 100 + 20) * 4;
        final rightIdx = (50 * 100 + 80) * 4;
        // Left pixel should be blue (#0000FF).
        expect(bytes![leftIdx], lessThan(10)); // R
        expect(bytes[leftIdx + 2], greaterThan(240)); // B
        // Right pixel should be red (#FF0000).
        expect(bytes[rightIdx], greaterThan(240)); // R
        expect(bytes[rightIdx + 2], lessThan(10)); // B
      },
    );

    testWidgets('FastSvg.string renders errorBuilder on malformed XML', (
      tester,
    ) async {
      Object? caught;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FastSvg.string(
            '<not-valid-xml',
            width: 32,
            height: 32,
            errorBuilder: (_, error, retry) {
              caught = error;
              return const SizedBox(key: Key('sync-err'));
            },
          ),
        ),
      );
      expect(find.byKey(const Key('sync-err')), findsOneWidget);
      expect(caught, isA<SvgParseException>());
    });
  });
}
