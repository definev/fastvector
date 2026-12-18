import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Uint32List> _captureWidget(
  WidgetTester tester,
  GlobalKey boundaryKey,
) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage());
  final byteData = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  image!.dispose();
  final bytes = byteData!.buffer.asUint8List();
  final out = Uint32List(bytes.length ~/ 4);
  for (var i = 0; i < out.length; i++) {
    final o = i * 4;
    out[i] =
        (bytes[o + 3] << 24) |
        (bytes[o] << 16) |
        (bytes[o + 1] << 8) |
        bytes[o + 2];
  }
  return out;
}

void main() {
  testWidgets(
    'onReady can safely call setState in vector mode without layout assertion',
    (tester) async {
      final scene = FastSvgDocument.parse(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        '<rect width="24" height="24" fill="#2563EB"/>'
        '</svg>',
      );
      var readyCount = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  Text('ready:$readyCount'),
                  FastSvg.scene(
                    scene,
                    width: 24,
                    height: 24,
                    renderMode: FastSvgRenderMode.vector,
                    onReady: () => setState(() => readyCount++),
                  ),
                ],
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(readyCount, 1);
      expect(find.text('ready:1'), findsOneWidget);
    },
  );

  testWidgets(
    'BoxFit.fill vector mode preserves aspect ratio across Paint #1 and Paint #2 DisplayList cache',
    (tester) async {
      // Square viewBox (xMidYMid meet by default) rendered into a 200x100 box
      // via BoxFit.fill: the circle must remain centered in the middle 100x100
      // square (x=50..150) on both Paint #1 and Paint #2+.
      final scene = FastSvgDocument.parse(
        '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">'
        '<rect x="0" y="0" width="100" height="100" fill="#FF0000"/>'
        '</svg>',
      );
      final key = GlobalKey();

      Widget buildWidget() => Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: FastSvg.scene(
              scene,
              width: 200,
              height: 100,
              fit: BoxFit.fill,
              renderMode: FastSvgRenderMode.vector,
            ),
          ),
        ),
      );

      await tester.pumpWidget(buildWidget());
      final p1 = await _captureWidget(tester, key);
      // Force Paint #2 (promotes to _VectorDisplayListCache) and Paint #3 (cache hit).
      final ro = key.currentContext!.findRenderObject()!;
      ro.markNeedsPaint();
      await tester.pump();
      ro.markNeedsPaint();
      await tester.pump();
      final p3 = await _captureWidget(tester, key);

      // Left gutter x=10, y=50 must stay transparent (not stretched to fill 0..200).
      expect(p1[50 * 200 + 10], 0);
      expect(p3[50 * 200 + 10], 0);
      // Center x=100, y=50 must be red on both Paint #1 and cached Paint #3.
      expect(p1[50 * 200 + 100], 0xFFFF0000);
      expect(p3[50 * 200 + 100], 0xFFFF0000);
    },
  );

  testWidgets(
    'widget strokeWidthScale with default FastSvgController updates cached DisplayList',
    (tester) async {
      final scene = FastSvgDocument.parse(
        '<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40">'
        '<line x1="0" y1="20" x2="40" y2="20" stroke="#FF0000" stroke-width="2"/>'
        '</svg>',
      );
      final controller = FastSvgController();
      addTearDown(controller.dispose);
      final key = GlobalKey();

      Widget buildWithScale(double scale) => Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: FastSvg.scene(
              scene,
              width: 40,
              height: 40,
              controller: controller,
              strokeWidthScale: scale,
              renderMode: FastSvgRenderMode.vector,
            ),
          ),
        ),
      );

      // Paint twice at scale=1.0 to populate DisplayList cache.
      await tester.pumpWidget(buildWithScale(1.0));
      key.currentContext!.findRenderObject()!.markNeedsPaint();
      await tester.pump();
      final thin = await _captureWidget(tester, key);

      // Update widget strokeWidthScale to 10.0 (stroke spans y=10..30).
      await tester.pumpWidget(buildWithScale(10.0));
      key.currentContext!.findRenderObject()!.markNeedsPaint();
      await tester.pump();
      final thick = await _captureWidget(tester, key);

      // At (20, 14): transparent when scale=1.0, red when scale=10.0.
      expect(thin[14 * 40 + 20], 0);
      expect(thick[14 * 40 + 20], 0xFFFF0000);
    },
  );

  testWidgets(
    'FastSvgRasterCache clear rejects in-flight prefetch, maxBytes 0 does not retain, and resolvedImages keys do not collide',
    (tester) async {
      final scene = FastSvgDocument.parse(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16">'
        '<image width="16" height="16" href="https://example.com/a.png"/>'
        '</svg>',
        options: const SvgCompileOptions(allowExternalImageRefs: true),
      );

      // 1. clear() rejects in-flight prefetch instead of hanging forever.
      final clearCache = FastSvgRasterCache();
      final pending = clearCache.prefetch(
        scene,
        logicalWidth: 16,
        logicalHeight: 16,
        devicePixelRatio: 1.0,
      );
      clearCache.clear();
      await expectLater(pending, throwsStateError);

      // 2. maxBytes <= 0 does not retain unbounded entries in cache.
      final zeroCache = FastSvgRasterCache(maxBytes: 0);
      addTearDown(zeroCache.clear);
      final h = await tester.runAsync(
        () => zeroCache.prefetch(
          scene,
          logicalWidth: 16,
          logicalHeight: 16,
          devicePixelRatio: 1.0,
        ),
      );
      expect(h, isNotNull);
      expect(zeroCache.length, 0);
      expect(zeroCache.currentBytes, 0);

      // 3. Distinct resolvedImages produce distinct cache keys.
      final imgCache = FastSvgRasterCache();
      addTearDown(imgCache.clear);
      final redPx = PixelVectorImage.fromPremultipliedBgra(
        1,
        1,
        Uint32List.fromList([0xFFFF0000]),
      );
      final bluePx = PixelVectorImage.fromPremultipliedBgra(
        1,
        1,
        Uint32List.fromList([0xFF0000FF]),
      );
      final hRed = await tester.runAsync(
        () => imgCache.prefetch(
          scene,
          logicalWidth: 16,
          logicalHeight: 16,
          devicePixelRatio: 1.0,
          resolvedImages: {0: redPx},
        ),
      );
      final hBlue = await tester.runAsync(
        () => imgCache.prefetch(
          scene,
          logicalWidth: 16,
          logicalHeight: 16,
          devicePixelRatio: 1.0,
          resolvedImages: {0: bluePx},
        ),
      );
      expect(identical(hRed, hBlue), isFalse);
      expect(imgCache.length, 2);
    },
  );

  testWidgets(
    'throwing imageResolver reports error and still paints vector content and fires onReady',
    (tester) async {
      final scene = FastSvgDocument.parse(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">'
        '<rect width="20" height="20" fill="#10B981"/>'
        '<image width="10" height="10" href="https://example.com/broken.png"/>'
        '</svg>',
        options: const SvgCompileOptions(allowExternalImageRefs: true),
      );

      final reported = <FlutterErrorDetails>[];
      final origOnError = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = origOnError);

      var ready = false;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FastSvg.scene(
            scene,
            width: 20,
            height: 20,
            renderMode: FastSvgRenderMode.vector,
            imageResolver: (_) => Future<Object?>.error(StateError('boom')),
            onReady: () => ready = true,
          ),
        ),
      );
      await tester.pump();
      expect(reported, hasLength(1));
      expect(reported.single.exception, isA<StateError>());
      expect(ready, isTrue);
    },
  );

  testWidgets('onTapNode hit-tests unsized <image> once resolved', (
    tester,
  ) async {
    final scene = FastSvgDocument.parse(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">'
      '<image id="pic" x="0" y="0" href="https://example.com/pic.png"/>'
      '</svg>',
      options: const SvgCompileOptions(allowExternalImageRefs: true),
    );
    final px = PixelVectorImage.fromPremultipliedBgra(
      16,
      16,
      Uint32List(16 * 16)..fillRange(0, 256, 0xFF00FF00),
    );
    String? tappedId;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: FastSvg.scene(
            scene,
            width: 20,
            height: 20,
            renderMode: FastSvgRenderMode.vector,
            imageResolver: (_) => px,
            onTapNode: (hit) => tappedId = hit.nodeId,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
    await tester.tapAt(const Offset(8, 8));
    await tester.pump();
    expect(tappedId, 'pic');
  });
}
