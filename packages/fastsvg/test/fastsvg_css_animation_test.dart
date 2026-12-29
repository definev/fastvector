import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Uint8List> _renderFlutterRgba(
  FastSvgScene scene,
  int size,
  FastSvgDrawContext context,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final vecCanvas = FlutterVectorCanvas(canvas);
  scene.draw(
    vecCanvas,
    viewport: Rect2D.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
    context: context,
  );
  vecCanvas.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

Uint8List _renderCpuRgba(
  FastSvgScene scene,
  int size,
  FastSvgDrawContext context,
) {
  final backend = SoftwareVectorBackend();
  final surface = scene.renderToSurface(backend, size, size, context: context);
  final bgra = surface.buffer.typedList;
  final rgba = Uint8List(size * size * 4);
  for (var i = 0; i < bgra.length; i++) {
    final p = bgra[i];
    final o = i * 4;
    // Both SoftwareVectorBackend and Flutter's ui.ImageByteFormat.rawRgba use
    // premultiplied alpha; swizzle BGRA -> RGBA directly.
    rgba[o] = (p >>> 16) & 0xFF;
    rgba[o + 1] = (p >>> 8) & 0xFF;
    rgba[o + 2] = p & 0xFF;
    rgba[o + 3] = (p >>> 24) & 0xFF;
  }
  surface.dispose();
  backend.dispose();
  return rgba;
}

double _meanChannelDiff(Uint8List a, Uint8List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum / a.length;
}

void main() {
  group('FastSvg CSS animation CPU vs Flutter parity', () {
    const sampleSvgs = <String, String>{
      'ai_scale_rotate': '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-ai" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
.vi-icon-ai .vi-part-star { transform-box: view-box; transform-origin: 45.833% 54.167%; }
[data-gesture="play"] .vi-icon-ai .vi-part-star { animation: icon-ai-pulse 550ms cubic-bezier(0.24, 1, 0.4, 1); }
.vi-icon-ai .vi-part-sparkle { transform-box: view-box; transform-origin: 79.167% 20.833%; }
[data-gesture="play"] .vi-icon-ai .vi-part-sparkle { animation: icon-ai-spin 550ms cubic-bezier(0.24, 1, 0.4, 1); }
@keyframes icon-ai-pulse { 35% { scale: 0.86; } 70% { scale: 1.06; } }
@keyframes icon-ai-spin { 60% { rotate: 90deg; scale: 1.35; } 100% { rotate: 90deg; } }
@media (prefers-reduced-motion: reduce) { .vi-icon, .vi-icon * { animation: none !important; } }
</style>
  <path class="vi-part-star" d="M10.054 5.771c0.308 -0.902 1.584 -0.902 1.892 0l0.806 2.36a5 5 0 0 0 3.116 3.117l2.36 0.806c0.903 0.308 0.903 1.584 0 1.892l-2.36 0.806a5 5 0 0 0 -3.116 3.116l-0.806 2.36c-0.308 0.903 -1.584 0.903 -1.892 0l-0.806 -2.36a5 5 0 0 0 -3.116 -3.116l-2.36 -0.806c-0.903 -0.308 -0.903 -1.584 0 -1.892l2.36 -0.806a5 5 0 0 0 3.116 -3.116z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>
  <path class="vi-part-sparkle" d="M19 3l0.51 1.49L21 5l-1.49 0.51L19 7l-0.51 -1.49L17 5l1.49 -0.51z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>
</svg>
''',
      'folder_skew_opacity': '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-folder" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
[data-gesture="play"] .vi-icon-folder .vi-part-closed { animation: icon-folder-closed 550ms cubic-bezier(0.24, 1, 0.4, 1); }
.vi-icon-folder .vi-part-back { opacity: 0; }
[data-gesture="play"] .vi-icon-folder .vi-part-back { animation: icon-folder-open 550ms cubic-bezier(0.24, 1, 0.4, 1); }
.vi-icon-folder .vi-part-flap { transform-box: view-box; transform-origin: 15% 83.333%; opacity: 0; }
[data-gesture="play"] .vi-icon-folder .vi-part-flap { animation: icon-folder-flap 550ms cubic-bezier(0.24, 1, 0.4, 1); }
@keyframes icon-folder-closed { 12%, 78% { opacity: 0; } }
@keyframes icon-folder-open { 12%, 78% { opacity: 1; } }
@keyframes icon-folder-flap { 0% { transform: skewX(14deg) scaleY(1.35); } 12% { opacity: 1; transform: skewX(14deg) scaleY(1.35); } 38% { transform: skewX(-6deg) scaleY(0.88); } 58% { transform: skewX(2deg) scaleY(1.05); } 70% { transform: none; } 78% { opacity: 1; } 100% { transform: skewX(14deg) scaleY(1.35); } }
</style>
  <path class="vi-part-closed" d="M3 5a1 1 0 0 1 1 -1h5.52a1 1 0 0 1 0.78 0.375l1.4 1.75a1 1 0 0 0 0.78 0.375H20a1 1 0 0 1 1 1V19a1 1 0 0 1 -1 1H4a1 1 0 0 1 -1 -1z" fill="none" stroke="currentColor" stroke-width="2"/>
  <path class="vi-part-back" d="M18 20H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h5.52a1 1 0 0 1 .78.375l1.4 1.75a1 1 0 0 0 .78.375H19a1 1 0 0 1 1 1V10" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="miter"/>
  <path class="vi-part-flap" d="M4.353 20h13.903a1 1 0 0 0 .958-.713l2.4-8A1 1 0 0 0 20.656 10H6.745a1 1 0 0 0-.958.713l-2.392 8A1 1 0 0 0 4.353 20Z" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="miter"/>
</svg>
''',
      'pic_clip_inset': '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-pic" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
[data-gesture="play"] .vi-icon-pic .vi-part-mountain { animation: icon-pic-reveal 975ms cubic-bezier(0.24, 1, 0.4, 1); }
.vi-icon-pic .vi-part-sun { transform-box: view-box; transform-origin: 64.583% 35.417%; }
[data-gesture="play"] .vi-icon-pic .vi-part-sun { animation: icon-pic-pop 975ms cubic-bezier(0.24, 1, 0.4, 1); }
@keyframes icon-pic-reveal { 0% { clip-path: inset(0 100% 0 0); } 55%, 100% { clip-path: inset(0 0 0 0); } }
@keyframes icon-pic-pop { 0%, 55% { scale: 0; opacity: 0; } 80% { scale: 1.25; opacity: 1; } 100% { scale: 1; } }
</style>
  <rect x="3" y="4" width="18" height="16" rx="2" fill="none" stroke="currentColor" stroke-width="2"/>
  <path class="vi-part-mountain" d="M3 17l6-6 5 5 3-3 4 4" fill="none" stroke="currentColor" stroke-width="2"/>
  <circle class="vi-part-sun" cx="15.5" cy="8.5" r="1.5" fill="currentColor"/>
</svg>
''',
      'solid_mask_dashoffset': '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-check_circle-solid" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
.vi-icon-check_circle-solid { transform-origin: 50% 50%; }
[data-gesture="play"] .vi-icon-check_circle-solid { animation: icon-pop 550ms cubic-bezier(0.24, 1, 0.4, 1) 130ms; }
.vi-icon-check_circle-solid .vi-hole-check { stroke-dasharray: 14; }
[data-gesture="play"] .vi-icon-check_circle-solid .vi-hole-check { animation: icon-check-draw 550ms cubic-bezier(0.24, 1, 0.4, 1) 130ms; }
@keyframes icon-pop { 28% { scale: 0.84; } 60% { scale: 1.07; } 82% { scale: 0.99; } }
@keyframes icon-check-draw { 0% { stroke-dashoffset: 14; } 80%, 100% { stroke-dashoffset: 0; } }
</style>
  <g class="vi-part-disc">
    <mask id="m" maskUnits="userSpaceOnUse" x="-6" y="-6" width="36" height="36">
      <rect x="-6" y="-6" width="36" height="36" fill="#fff"/>
      <g class="vi-hole-check"><path d="M7.757 11.917l2.829 2.828l5.657 -5.657" fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></g>
    </mask>
    <g mask="url(#m)">
      <path d="M12 2c5.523 0 10 4.477 10 10s-4.477 10 -10 10S2 17.523 2 12S6.477 2 12 2" fill="currentColor"/>
    </g>
  </g>
</svg>
''',
    };

    for (final entry in sampleSvgs.entries) {
      test(
        'CPU and Flutter match on animated frames for ${entry.key}',
        () async {
          final scene = FastSvgDocument.parse(entry.value);
          final dur = scene.animationDuration(triggerActive: true)!;
          for (final frac in const [0.0, 0.3, 0.6, 0.9]) {
            final ctx = FastSvgDrawContext(
              currentColor: const Color32(0xFF1A73E8),
              animationTime: Duration(
                microseconds: (dur.inMicroseconds * frac).round(),
              ),
              triggerActive: true,
            );
            final cpu = _renderCpuRgba(scene, 64, ctx);
            final gpu = await _renderFlutterRgba(scene, 64, ctx);
            final meanDiff = _meanChannelDiff(cpu, gpu);
            expect(
              meanDiff,
              lessThan(1.5),
              reason:
                  '${entry.key} @ ${(frac * 100).round()}% meanDiff=$meanDiff',
            );
          }
        },
      );
    }
  });

  group('FastSvg widget CSS animation playback', () {
    const triggeredSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-ai" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
.vi-icon-ai .vi-part-star { transform-box: view-box; transform-origin: 50% 50%; }
[data-gesture="play"] .vi-icon-ai .vi-part-star { animation: pulse 400ms linear; }
@keyframes pulse { 50% { scale: 0.5; } }
@media (prefers-reduced-motion: reduce) { .vi-icon, .vi-icon * { animation: none !important; } }
</style>
  <rect class="vi-part-star" x="4" y="4" width="16" height="16" fill="#000"/>
</svg>
''';

    testWidgets('stop keeps autoplay at rest', (tester) async {
      const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24">
<style>
rect { animation: fade 1s linear infinite; }
@keyframes fade { from { opacity: 0; } to { opacity: 1; } }
</style>
<rect width="24" height="24"/>
</svg>
''';
      final controller = FastSvgController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FastSvg.string(svg, controller: controller),
        ),
      );
      await tester.pump();
      controller.play();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      controller.stop();
      await tester.pump();
      expect(controller.animationTime, isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    test('rejects invalid playback speed', () {
      final controller = FastSvgController();
      addTearDown(controller.dispose);
      for (final speed in [0.0, -1.0, double.nan, double.infinity]) {
        expect(() => controller.setPlaybackSpeed(speed), throwsArgumentError);
      }
    });

    testWidgets(
      'shared controller advances once per frame and notifies both widgets',
      (tester) async {
        final controller = FastSvgController();
        addTearDown(controller.dispose);
        var firstCompleted = 0;
        var secondCompleted = 0;

        Widget build({bool first = true}) => Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              if (first)
                FastSvg.string(
                  triggeredSvg,
                  key: const ValueKey('first'),
                  width: 48,
                  height: 48,
                  controller: controller,
                  onAnimationComplete: () => firstCompleted++,
                ),
              FastSvg.string(
                triggeredSvg,
                key: const ValueKey('second'),
                width: 48,
                height: 48,
                controller: controller,
                onAnimationComplete: () => secondCompleted++,
              ),
            ],
          ),
        );

        await tester.pumpWidget(build());
        controller.play();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(controller.animationTime, const Duration(milliseconds: 200));
        expect(controller.isPlaying, isTrue);
        await tester.pump(const Duration(milliseconds: 200));
        expect(controller.isPlaying, isFalse);
        expect(firstCompleted, 1);
        expect(secondCompleted, 1);

        controller.play();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpWidget(build(first: false));
        await tester.pump(const Duration(milliseconds: 100));
        expect(controller.animationTime, const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 200));
        expect(controller.isPlaying, isFalse);
        expect(firstCompleted, 1);
        expect(secondCompleted, 2);
      },
    );

    testWidgets('shared controller waits for the longest active timeline', (
      tester,
    ) async {
      final controller = FastSvgController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              FastSvg.string(triggeredSvg, controller: controller),
              FastSvg.string(
                triggeredSvg.replaceAll('400ms', '800ms'),
                controller: controller,
              ),
            ],
          ),
        ),
      );
      controller.play();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.isPlaying, isTrue);
      expect(controller.animationTime, const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.isPlaying, isFalse);
    });

    testWidgets('an infinite timeline keeps a shared controller running', (
      tester,
    ) async {
      final controller = FastSvgController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              FastSvg.string(triggeredSvg, controller: controller),
              FastSvg.string(
                triggeredSvg.replaceAll(
                  '400ms linear;',
                  '400ms linear infinite;',
                ),
                controller: controller,
              ),
            ],
          ),
        ),
      );
      controller.play();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(controller.isPlaying, isTrue);
      expect(controller.animationTime, const Duration(milliseconds: 800));
      controller.stop();
      await tester.pump();
    });

    testWidgets(
      'FastSvgController.play runs animation with 0 widget rebuilds and completes',
      (tester) async {
        final controller = FastSvgController();
        addTearDown(controller.dispose);
        var builds = 0;
        var completed = 0;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (_) {
                builds++;
                return Center(
                  child: FastSvg.string(
                    triggeredSvg,
                    width: 48,
                    height: 48,
                    controller: controller,
                    onAnimationComplete: () => completed++,
                  ),
                );
              },
            ),
          ),
        );

        expect(builds, 1);
        expect(controller.isPlaying, isFalse);
        expect(completed, 0);

        controller.play();
        expect(controller.isPlaying, isTrue);
        expect(controller.isTriggerActive, isTrue);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(controller.isPlaying, isTrue);
        expect(
          controller.animationTime!.inMilliseconds,
          greaterThanOrEqualTo(150),
        );
        expect(builds, 1);

        await tester.pump(const Duration(milliseconds: 300));
        expect(controller.isPlaying, isFalse);
        expect(controller.animationTime, isNull);
        expect(completed, 1);
        expect(builds, 1);
      },
    );

    testWidgets(
      'respects MediaQuery.disableAnimations (prefers-reduced-motion)',
      (tester) async {
        final controller = FastSvgController();
        addTearDown(controller.dispose);
        var completed = 0;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: FastSvg.string(
                  triggeredSvg,
                  width: 48,
                  height: 48,
                  controller: controller,
                  onAnimationComplete: () => completed++,
                ),
              ),
            ),
          ),
        );

        controller.play();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        // Ticker stays stopped under reduced motion; animation does not advance.
        expect(controller.animationTime, Duration.zero);
        expect(completed, 0);
      },
    );

    testWidgets('autoplay infinite animation runs without controller', (
      tester,
    ) async {
      const spinnerSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
<style>
.ring { transform-box: view-box; transform-origin: 50% 50%; animation: spin 1s linear infinite; }
@keyframes spin { from { rotate: 0deg; } to { rotate: 360deg; } }
</style>
<path class="ring" d="M12 2a10 10 0 0 1 10 10" fill="none" stroke="#000" stroke-width="2"/>
</svg>
''';
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: FastSvg.string(spinnerSvg, width: 48, height: 48),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
    });
  });
}
